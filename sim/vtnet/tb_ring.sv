// SPDX-License-Identifier: MIT
// mstr_serial_ring bench: a DDR3 window with random BUSY and read latency,
// and vt-netd's side of the layout as a scripted host (epoch answer,
// resync, ring draining and filling, modem words).  Ports 0..N-2 are on in
// modes dial-out / answer / raw (+listen) in turn, port N-1 is off (N > 1).
// Phases: header before an answer; answer -> present; 3 S of random bytes
// each way per live port with the host stalling TX at times (the ring
// fills); modem lines and breaks both ways; a mode change; a vt-netd
// restart (words 5 and 7 cleared, the core restores 7, the host answers
// again); a core restart (hold) with a new epoch; vt-netd exit.
`default_nettype none

module tb_ring;
	parameter int N = 4;
	parameter int SZ = 2;
	localparam int S = 1024 << SZ;
	localparam int REFRESH = 20;

	logic clk = 1'b0;
	always #5 clk = !clk;
	logic rst_n = 1'b0, hold = 1'b0;

	logic [N-1:0]    dtr = '0, rts = '0, tx_brk = '0, tx_valid = '0, rx_ready = '0;
	logic [4*N-1:0]  mode;
	logic [32*N-1:0] rate, geom;
	logic [N-1:0]    noscr;
	logic [128*N-1:0] sgeom;
	logic [8*N-1:0]  framing, tx_data = '0, rx_data, state;
	logic [64*N-1:0] label;
	logic [16*N-1:0] listen_port;
	logic [N-1:0]    tx_ready, tx_space, rx_valid, rx_brk, dcd, ri, cts, dsr;
	logic            present;
	logic [7:0]      epoch;
	logic            ddr_busy = 1'b1, ddr_dout_ready = 1'b0, ddr_rd, ddr_we;
	logic [7:0]      ddr_burstcnt, ddr_be;
	logic [28:0]     ddr_addr;
	logic [63:0]     ddr_din, ddr_dout = 64'd0;

	mstr_serial_ring #(.N(N), .SZ(SZ), .PASS_CLKS(300), .REFRESH(REFRESH), .TAG(32'h5453_4554)) dut (
		.clk, .rst_n, .hold, .present, .epoch, .model(64'h0000_0030_3235_5456), .nports(5'(N)),
		.dtr, .rts, .tx_brk, .mode, .rate, .framing, .geom, .noscr, .sgeom, .label,
		.tx_valid, .tx_data, .tx_ready, .tx_space, .rx_valid, .rx_data, .rx_ready, .rx_brk,
		.dcd, .ri, .cts, .dsr, .state, .listen_port,
		.ddr_busy, .ddr_burstcnt, .ddr_addr, .ddr_dout, .ddr_dout_ready, .ddr_rd, .ddr_din, .ddr_be, .ddr_we
	);

	logic [3:0] pmode [N];
	logic [7:0] pfrm [N];
	initial for (int p = 0; p < N; p++) pfrm[p] = 8'h48;
	initial for (int p = 0; p < N; p++) pmode[p] = (N > 1 && p == N - 1) ? 4'd0 : (p % 3 == 2) ? 4'hB : 4'(1 + p % 3);
	always @(posedge clk) for (int p = 0; p < N; p++) begin
		mode[4*p +: 4] <= pmode[p];
		framing[8*p +: 8] <= pfrm[p];
	end
	always_comb for (int p = 0; p < N; p++) begin
		rate[32*p +: 32] = 32'(9600 * (p + 1));
		geom[32*p +: 32] = {16'(24 + p), 16'(80 + p)};
		noscr[p] = p % 2 == 1;
		for (int k = 0; k < 4; k++) sgeom[128*p + 32*k +: 32] = {16'(36 + k), 16'(132 + p)};
		label[64*p +: 64] = {32'd0, 8'(8'h30 + p), 24'h79_7474};
	end

	// ------------------------------------------------------ DDR3 window
	logic [63:0] mem [8192];
	int rn = 0, rlat = 0, ra = 0, n_wr = 0, n_cfg = 0;
	initial for (int i = 0; i < 8192; i++) mem[i] = 64'd0;
	function automatic int widx(input logic [28:0] a);
		if (a < 29'h060A_0000 || a >= 29'h060A_2000) $fatal(1, "access outside the window: %h", a);
		return int'(a - 29'h060A_0000);
	endfunction
	always @(posedge clk) begin
		ddr_dout_ready <= 1'b0;
		if (ddr_we && !ddr_busy) begin
			if (ddr_burstcnt != 8'd1) $fatal(1, "write burst");
			for (int b = 0; b < 8; b++) if (ddr_be[b]) mem[widx(ddr_addr)][8*b +: 8] = ddr_din[8*b +: 8];
			n_wr++;
			if (widx(ddr_addr) >= 'h20 && widx(ddr_addr) < 'h20 + 16 * N &&
				widx(ddr_addr) % 16 inside {4, 6, 7, 8, 9, 14, 15}) n_cfg++;
		end
		if (ddr_rd && !ddr_busy) begin
			if (rn != 0) $fatal(1, "read while beats outstanding");
			if (ddr_we) $fatal(1, "read and write together");
			ra <= widx(ddr_addr); rn <= int'(ddr_burstcnt); rlat <= 2 + int'($urandom_range(0, 20));
		end else if (rn != 0) begin
			if (rlat != 0) rlat <= rlat - 1;
			else if ($urandom_range(0, 3) != 0) begin
				ddr_dout_ready <= 1'b1; ddr_dout <= mem[ra]; ra <= ra + 1; rn <= rn - 1;
			end
		end
		ddr_busy <= $urandom_range(0, 3) == 0;
	end

	// ------------------------------------------------------ host (vt-netd)
	localparam logic [63:0] MAGIC = 64'h4C52_4553_5254_534D;
	bit       host_on = 1'b0, host_hold = 1'b0;
	int       host_epoch = -1, n_answers = 0, errors = 0;
	bit       drain [N];
	logic [3:0] h_mdm [N];
	logic [7:0] h_brk [N];
	byte      txq [32][$], rxq [32][$];   // 32: index range of the host loop
	int       n_tx [N], n_rx [N], n_full [N];
	int       rx_budget = 0;
	function automatic int d(input int p, input int w); return 32'h20 + 16 * p + w; endfunction
	function automatic int ring(input int p, input bit rx, input logic [31:0] c);
		return 32'h1000 + 2 * S * p + (rx ? S : 0) + int'(c & 32'(S - 1));
	endfunction
	function automatic byte getb(input int b); return mem[b >> 3][8 * (b & 7) +: 8]; endfunction
	function automatic void putb(input int b, input byte v); mem[b >> 3][8 * (b & 7) +: 8] = v; endfunction
	task automatic err(input string s);
		errors++;
		$display("ERROR %0t: %s", $time, s);
		if (errors > 10) $fatal(1, "too many errors");
	endtask
	task automatic host_pass();
		if (!host_on || host_hold) return;
		if (mem[7] != MAGIC || mem[6][7:0] != 8'd1) return;
		if (mem[6][9:8] != 2'(SZ)) err("ring size");
		if (int'(mem[0][7:0]) != host_epoch) begin
			host_epoch = int'(mem[0][7:0]);
			for (int p = 0; p < 30; p++) begin
				mem[d(p, 1)] = {32'd0, mem[d(p, 0)][31:0]};
				mem[d(p, 2)] = {32'd0, mem[d(p, 3)][31:0]};
				mem[d(p, 5)] = 64'd0;
				for (int w = 10; w < 14; w++) mem[d(p, w)] = 64'd0;
			end
			for (int p = 0; p < N; p++) begin txq[p].delete(); rxq[p].delete(); h_mdm[p] = 4'hC; h_brk[p] = 8'd0; end
			mem[5] = {32'h444E_5456, 24'd0, 8'(host_epoch)};
			n_answers++;
		end
		for (int p = 0; p < int'(mem[0][15:8]); p++) begin
			logic [31:0] tw, tr, rw, rr;
			if (mem[d(p, 6)][2:0] == 3'd0) continue;
			mem[d(p, 5)] = {48'd0, h_brk[p], 4'd0, h_mdm[p]};
			mem[d(p, 10)] = {32'd0, 16'd0, 8'd0, 8'(mem[d(p, 6)][2:0] == 3'd2 ? 5 : 1)};
			mem[d(p, 11)] = (mem[d(p, 6)][2:0] == 3'd2) ? 64'(2300 + p) : 64'd0;
			tw = mem[d(p, 0)][31:0]; tr = mem[d(p, 1)][31:0];
			// a core restarting zeroes its counters before the new epoch:
			// the reader takes the writer's counter
			if (tw - tr > 32'(S)) begin
				if (dut.epoch == 8'(host_epoch) && !hold) err($sformatf("port %0d TX distance %0d", p, tw - tr));
				tr = tw;
			end
			if (tw - tr == 32'(S)) n_full[p]++;
			if (drain[p]) while (tr != tw) begin
				byte b = getb(ring(p, 0, tr));
				if (txq[p].size() == 0) err($sformatf("port %0d TX byte %02x not sent", p, b));
				else begin
					byte e = txq[p].pop_front();
					if (b != e) err($sformatf("port %0d TX byte %02x, expected %02x", p, b, e));
				end
				n_tx[p]++; tr++;
			end
			mem[d(p, 1)] = {32'd0, tr};
			rw = mem[d(p, 2)][31:0]; rr = mem[d(p, 3)][31:0];
			if (rw - rr > 32'(S)) begin
				if (dut.epoch == 8'(host_epoch) && !hold) err($sformatf("port %0d RX distance %0d", p, rw - rr));
				continue;
			end
			for (int k = $urandom_range(0, 200); k > 0 && rw - rr < 32'(S) && rx_budget > 0; k--) begin
				byte b = byte'($urandom);
				putb(ring(p, 1, rw), b);
				rxq[p].push_back(b);
				rw++;
			end
			mem[d(p, 2)] = {32'd0, rw};
		end
	endtask
	always @(negedge clk) if ($urandom_range(0, 999) == 0) host_pass();

	// ------------------------------------------------------ core side streams
	bit traffic = 1'b0;
	always @(posedge clk) begin
		for (int p = 0; p < N; p++) begin
			if (tx_valid[p] && tx_ready[p] && dut.live[p]) txq[p].push_back(byte'(tx_data[8*p +: 8]));
			if (rx_valid[p] && rx_ready[p]) begin
				if (rxq[p].size() == 0) err($sformatf("port %0d RX byte %02x not sent", p, rx_data[8*p +: 8]));
				else begin
					byte e = rxq[p].pop_front();
					if (rx_data[8*p +: 8] != e) err($sformatf("port %0d RX byte %02x, expected %02x", p, rx_data[8*p +: 8], e));
				end
				n_rx[p]++;
			end
			if (!tx_valid[p] || tx_ready[p]) begin
				tx_valid[p] <= traffic && $urandom_range(0, 3) != 0;
				tx_data[8*p +: 8] <= 8'($urandom);
			end
			rx_ready[p] <= $urandom_range(0, 2) != 0;
		end
	end
	int n_rxbrk [N];
	always @(posedge clk) for (int p = 0; p < N; p++) if (rx_brk[p]) n_rxbrk[p]++;

	// passes seen by the engine (one cycle in the shadow read of port 0),
	// and those rewriting every descriptor word
	localparam logic [4:0] ST_PSH = 5'd5;
	int n_pass = 0, n_fpass = 0;
	always @(posedge clk) if (dut.st == ST_PSH && dut.pp == '0) begin
		n_pass++;
		if (dut.fpass) n_fpass++;
	end
	// wait for the next pass to start and finish
	task automatic pass_end();
		int p0 = n_pass;
		while (n_pass == p0) @(posedge clk);
		while (dut.st != 5'd0 || ddr_we) @(posedge clk);
	endtask
	task automatic passes(input int n); repeat (n * 1500 * N) @(posedge clk); endtask
	task automatic wait_present(input bit v);
		int t = 0;
		while (present != v) begin @(posedge clk); t++; if (t > 400000 * N) $fatal(1, "present never %0d", v); end
	endtask
	function automatic bit is_live(input int p); return pmode[p][2:0] != 3'd0; endfunction

	initial begin
		for (int p = 0; p < N; p++) drain[p] = 1'b1;
		repeat (10) @(posedge clk);
		rst_n = 1'b1;
		// header before an answer
		passes(4);
		if (mem[7] != MAGIC) $fatal(1, "magic");
		if (mem[6] != {54'd0, 2'(SZ), 8'd1}) $fatal(1, "word 6 %h", mem[6]);
		if (mem[0][7:0] == 8'd0 || mem[0][15:8] != 8'(N) || mem[0][63:32] != 32'h5453_4554) $fatal(1, "word 0 %h", mem[0]);
		if (mem[1] != 64'h0000_0030_3235_5456) $fatal(1, "word 1");
		for (int p = 0; p < N; p++) begin
			if (mem[d(p, 6)] != 64'(pmode[p])) $fatal(1, "port %0d +6 %h", p, mem[d(p, 6)]);
			if (mem[d(p, 7)] != {24'd0, 8'h48, 32'(9600 * (p + 1))}) $fatal(1, "port %0d +7", p);
			if (mem[d(p, 8)] != {31'd0, p % 2 == 1, 16'(24 + p), 16'(80 + p)}) $fatal(1, "port %0d +8", p);
			if (mem[d(p, 14)] != {16'd37, 16'(132 + p), 16'd36, 16'(132 + p)}) $fatal(1, "port %0d +14", p);
			if (mem[d(p, 15)] != {16'd39, 16'(132 + p), 16'd38, 16'(132 + p)}) $fatal(1, "port %0d +15", p);
			if (mem[d(p, 9)][7:0] != 8'h74) $fatal(1, "port %0d +9", p);
		end
		if (present || dcd != '0 || cts != '0) $fatal(1, "present or modem lines before an answer");
		$display("header ok: epoch %0d, %0d ports, S %0d", mem[0][7:0], N, S);

		// answer, then traffic both ways with TX stalls
		host_on = 1'b1;
		wait_present(1'b1);
		traffic = 1'b1; rx_budget = 1;
		for (int it = 0; it < 100000; it++) begin
			bit done = 1'b1;
			repeat (2000) @(posedge clk);
			for (int p = 0; p < N; p++) begin
				drain[p] = (p == 0) ? (n_full[0] > 3 && $urandom_range(0, 9) < 3) : $urandom_range(0, 9) != 0;
				if (is_live(p) && (n_tx[p] < 3 * S || n_rx[p] < 3 * S)) done = 1'b0;
			end
			if (done) break;
		end
		rx_budget = 0;
		traffic = 1'b0;
		for (int p = 0; p < N; p++) drain[p] = 1'b1;
		passes(20);
		for (int p = 0; p < N; p++) begin
			if (is_live(p) && (txq[p].size() != 0 || rxq[p].size() != 0)) $fatal(1, "port %0d bytes left: TX %0d RX %0d", p, txq[p].size(), rxq[p].size());
			if (!is_live(p) && (n_tx[p] != 0 || n_rx[p] != 0 || mem[d(p, 0)] != 64'd0)) $fatal(1, "off port %0d moved bytes", p);
			$display("port %0d mode %h: TX %0d RX %0d bytes, TX ring full %0d times", p, pmode[p], n_tx[p], n_rx[p], n_full[p]);
		end
		if (n_full[0] == 0) $fatal(1, "TX ring never full");

		// modem lines and breaks
		for (int p = 0; p < N; p++) h_mdm[p] = 4'h0;
		passes(3);
		if (dcd != '0 || cts != '0 || dsr != '0) $fatal(1, "modem lines not dropped");
		h_mdm[0] = 4'hF; h_brk[0] = 8'd1;
		dtr[0] = 1'b1; rts[0] = 1'b1;
		@(posedge clk) tx_brk[0] = 1'b1;
		@(posedge clk) tx_brk[0] = 1'b0;
		passes(3);
		if (!dcd[0] || !ri[0] || !cts[0] || !dsr[0]) $fatal(1, "port 0 modem lines not raised");
		if (n_rxbrk[0] != 1) $fatal(1, "port 0 breaks from the peer: %0d", n_rxbrk[0]);
		if (mem[d(0, 4)] != 64'h0103) $fatal(1, "port 0 +4 %h", mem[d(0, 4)]);
		if (state[7:0] != 8'd1 || (N > 2 && listen_port[16 +: 16] != 16'd2301)) $fatal(1, "state or listen port");
		dtr[0] = 1'b0;
		passes(3);
		if (mem[d(0, 4)][0] != 1'b0) $fatal(1, "DTR drop not written");
		$display("modem lines ok");

		// a mode change reaches +6
		pmode[0] = 4'hB;
		passes(6);
		if (mem[d(0, 6)] != 64'hB) $fatal(1, "mode change not written: %h mode %h", mem[d(0, 6)], mode);

		// idle: descriptor words only on refresh passes, 7 per port
		begin
			int w0, c0, p0, f0, np, nf;
			pass_end();
			w0 = n_wr; c0 = n_cfg; p0 = n_pass; f0 = n_fpass;
			repeat (2 * REFRESH + 3) pass_end();
			np = n_pass - p0; nf = n_fpass - f0;
			if (nf < 2 || n_cfg - c0 != 7 * N * nf) $fatal(1, "idle: %0d descriptor writes in %0d passes, %0d refresh", n_cfg - c0, np, nf);
			$display("idle: %0d passes (%0d refresh): %0d DDR writes, %0d descriptor writes (%0d per refresh pass, 0 otherwise)",
				np, nf, n_wr - w0, n_cfg - c0, 7 * N);
		end
		// changes land within one pass
		for (int p = 0; p < N; p++) begin
			dtr[p] = !dtr[p]; pfrm[p] = 8'h53; if (pmode[p] != 4'd0) pmode[p] = 4'h3;
		end
		repeat (2) @(posedge clk);
		pass_end();
		for (int p = 0; p < N; p++) begin
			if (mem[d(p, 4)][0] != dtr[p]) $fatal(1, "port %0d DTR not written in one pass", p);
			if (mem[d(p, 7)][39:32] != 8'h53) $fatal(1, "port %0d framing not written in one pass: %h in %h", p, framing[8*p +: 8], mem[d(p, 7)]);
			if (mem[d(p, 6)] != 64'(pmode[p])) $fatal(1, "port %0d mode not written in one pass", p);
		end
		for (int p = 0; p < N; p++) begin
			dtr[p] = 1'b0; pfrm[p] = 8'h48; pmode[p] = (p == 0) ? 4'hB : (N > 1 && p == N - 1) ? 4'd0 : (p % 3 == 2) ? 4'hB : 4'(1 + p % 3);
		end
		repeat (2) @(posedge clk);
		pass_end();
		for (int p = 0; p < N; p++) if (mem[d(p, 6)] != 64'(pmode[p]) || mem[d(p, 7)][39:32] != 8'h48) $fatal(1, "port %0d restore", p);
		$display("changes within one pass ok");

		// vt-netd restart: words 5 and 7 cleared, served again once 7 is back
		host_hold = 1'b1;
		mem[5] = 64'd0; mem[7] = 64'd0; host_epoch = -1;
		wait_present(1'b0);
		host_hold = 1'b0;
		wait_present(1'b1);
		$display("vt-netd restart ok (answers %0d)", n_answers);

		// core restart: a new epoch
		begin
			logic [7:0] e0 = epoch;
			traffic = 1'b1; rx_budget = 1;
			passes(10);
			hold = 1'b1;
			repeat (200) @(posedge clk);
			if (present) $fatal(1, "present while held");
			hold = 1'b0;
			wait_present(1'b1);
			if (epoch == e0 || epoch == 8'd0) $fatal(1, "epoch %0d after %0d", epoch, e0);
			for (int p = 0; p < N; p++) begin n_tx[p] = 0; n_rx[p] = 0; end
			passes(30);
			rx_budget = 0; traffic = 1'b0;
			passes(20);
			if (n_tx[0] == 0 || n_rx[0] == 0) $fatal(1, "no traffic after the restart");
			for (int p = 0; p < N; p++) if (txq[p].size() != 0 || rxq[p].size() != 0) $fatal(1, "port %0d bytes left after restart", p);
			$display("core restart ok: epoch %0d -> %0d, %0d/%0d bytes", e0, epoch, n_tx[0], n_rx[0]);
		end

		// vt-netd exit
		host_on = 1'b0;
		mem[5] = 64'd0;
		wait_present(1'b0);
		if (dcd != '0) $fatal(1, "DCD after exit");
		if (errors != 0) $fatal(1, "%0d errors", errors);
		$display("PASS N=%0d SZ=%0d (%0d DDR writes)", N, SZ, n_wr);
		$finish;
	end
endmodule
