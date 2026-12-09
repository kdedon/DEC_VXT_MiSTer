// vxt_vtnet bench: the QSC (channel A, 38400 8N1) driven by a polling
// guest, vxt_vtnet on a DDR3 window with random BUSY and read latency, and
// vt-netd's side of the ring as a scripted host.
// Phases: vt-netd absent (no ring traffic, no hold); answer; bytes both
// ways with the host stalling TX until the ring is full (the guest waits,
// nothing is lost, RX frames at the line rate); breaks both ways; a user
// reset (new epoch); port off; vt-netd exit.
`default_nettype none

module tb_vtnet;
	localparam int S = 4096;
	localparam int CLKS = 1302;                 // 38400 at 50 MHz
	localparam int BRK_CLKS = 40000;
	localparam logic [63:0] MAGIC = 64'h4C52_4553_5254_534D;

	logic clk = 1'b0;
	always #10 clk = !clk;
	logic rst_n = 1'b0, hold = 1'b0, sel = 1'b1;
	logic [3:0] mode = 4'h3;

	logic        q_sel = 1'b0, q_wr = 1'b0, q_ack, q_irq;
	logic [5:0]  q_addr = '0;
	logic [31:0] q_wdata = '0, q_rdata;
	logic [3:0]  q_txd;
	logic        present, on, rxd, tx_hold;
	logic        ddr_busy = 1'b1, ddr_dout_ready = 1'b0, ddr_rd, ddr_we;
	logic [7:0]  ddr_burstcnt, ddr_be;
	logic [28:0] ddr_addr;
	logic [63:0] ddr_din, ddr_dout = 64'd0;

	vxt_qsc qsc (
		.clk, .reset(!rst_n), .sel(q_sel), .wr(q_wr), .addr(q_addr), .be(4'h1), .wdata(q_wdata),
		.rdata(q_rdata), .ack(q_ack), .irq(q_irq), .iack(1'b0), .ivec(),
		.rxd({3'b111, on ? rxd : 1'b1}), .txd(q_txd), .tx_hold({3'b000, tx_hold}),
		.ipr_ab(8'hFF), .ipr_cd(8'hFF), .opr_ab(), .opr_cd(), .iopcr()
	);

	vxt_vtnet #(.CLKS(CLKS), .BAUD(38400), .PASS_CLKS(2000), .BRK_CLKS(BRK_CLKS)) dut (
		.clk, .rst_n, .hold, .sel, .mode, .present, .on,
		.txd(q_txd[0]), .rxd, .tx_hold,
		.ddr_busy, .ddr_burstcnt, .ddr_addr, .ddr_dout, .ddr_dout_ready, .ddr_rd, .ddr_din, .ddr_be, .ddr_we
	);

	// ------------------------------------------------------ DDR3 window
	logic [63:0] mem [8192];
	int rn = 0, rlat = 0, ra = 0;
	initial for (int i = 0; i < 8192; i++) mem[i] = 64'd0;
	function automatic int widx(input logic [28:0] a);
		if (a < 29'h060A_0000 || a >= 29'h060A_2000) $fatal(1, "access outside the window: %h", a);
		return int'(a - 29'h060A_0000);
	endfunction
	always @(posedge clk) begin
		ddr_dout_ready <= 1'b0;
		if (ddr_we && !ddr_busy)
			for (int b = 0; b < 8; b++) if (ddr_be[b]) mem[widx(ddr_addr)][8*b +: 8] = ddr_din[8*b +: 8];
		if (ddr_rd && !ddr_busy) begin
			if (rn != 0) $fatal(1, "read while beats outstanding");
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
	bit       host_on = 1'b0, drain = 1'b1;
	int       host_epoch = -1, errors = 0, n_tx = 0, n_full = 0, rx_budget = 0, n_answers = 0;
	byte      txq [$], rxq [$];
	logic [3:0] h_mdm = 4'hC;
	logic [7:0] h_brk = 8'd0;
	function automatic int d(input int w); return 32'h20 + w; endfunction
	function automatic int ring(input bit rx, input logic [31:0] c);
		return 32'h1000 + (rx ? S : 0) + int'(c & 32'(S - 1));
	endfunction
	function automatic byte getb(input int b); return mem[b >> 3][8 * (b & 7) +: 8]; endfunction
	function automatic void putb(input int b, input byte v); mem[b >> 3][8 * (b & 7) +: 8] = v; endfunction
	task automatic err(input string s);
		errors++;
		$display("ERROR %0t: %s", $time, s);
		if (errors > 10) $fatal(1, "too many errors");
	endtask
	task automatic host_pass();
		logic [31:0] tw, tr, rw, rr;
		if (!host_on || mem[7] != MAGIC || mem[6] != 64'h201) return;
		if (int'(mem[0][7:0]) != host_epoch) begin
			host_epoch = int'(mem[0][7:0]);
			mem[d(1)] = {32'd0, mem[d(0)][31:0]};
			mem[d(2)] = {32'd0, mem[d(3)][31:0]};
			mem[d(5)] = 64'd0;
			for (int w = 10; w < 14; w++) mem[d(w)] = 64'd0;
			txq.delete(); rxq.delete();
			mem[5] = {32'h444E_5456, 24'd0, 8'(host_epoch)};
			n_answers++;
		end
		if (mem[d(6)][2:0] == 3'd0) return;
		mem[d(5)] = {48'd0, h_brk, 4'd0, h_mdm};
		tw = mem[d(0)][31:0]; tr = mem[d(1)][31:0];
		if (tw - tr > 32'(S)) begin
			if (!hold) err($sformatf("TX distance %0d", tw - tr));
			tr = tw;
		end
		if (tw - tr == 32'(S)) n_full++;
		if (drain) while (tr != tw) begin
			byte b = getb(ring(0, tr));
			if (txq.size() == 0) err($sformatf("TX byte %02x not sent", b));
			else begin
				byte e = txq.pop_front();
				if (b != e) err($sformatf("TX byte %02x, expected %02x", b, e));
			end
			n_tx++; tr++;
		end
		mem[d(1)] = {32'd0, tr};
		rw = mem[d(2)][31:0]; rr = mem[d(3)][31:0];
		if (rw - rr > 32'(S)) begin
			if (!hold) err($sformatf("RX distance %0d", rw - rr));
			return;
		end
		for (int k = $urandom_range(0, 200); k > 0 && rw - rr < 32'(S) && rx_budget > 0; k--) begin
			byte b = byte'($urandom);
			putb(ring(1, rw), b);
			rxq.push_back(b);
			rw++; rx_budget--;
		end
		mem[d(2)] = {32'd0, rw};
	endtask
	always @(negedge clk) if ($urandom_range(0, 999) == 0) host_pass();

	// ------------------------------------------------------ guest: polls channel A
	bit  traffic = 1'b0, rx_drop = 1'b0;
	byte gq [$];
	int  n_sent = 0, n_rx = 0, n_ovr = 0;
	task automatic qacc(input bit w, input int r, input byte v, output byte q);
		@(negedge clk); q_sel = 1'b1; q_wr = w; q_addr = 6'(r); q_wdata = {24'd0, v};
		do @(negedge clk); while (!q_ack);
		q = q_rdata[7:0]; q_sel = 1'b0; q_wr = 1'b0;
	endtask
	task automatic qwr(input int r, input byte v); byte q; qacc(1'b1, r, v, q); endtask
	initial begin
		byte sr, b;
		wait (rst_n);
		repeat (20) @(posedge clk);
		qwr(1, 8'hCC);                  // CSR: 38400 both ways
		qwr(2, 8'h05);                  // CR: TX and RX on
		forever begin
			qacc(1'b0, 1, 8'd0, sr);
			if (sr[4]) begin n_ovr++; qwr(2, 8'h40); end
			if (sr[0]) begin
				qacc(1'b0, 3, 8'd0, b);
				if (!rx_drop) begin
					if (rxq.size() == 0) err($sformatf("RX byte %02x not sent", b));
					else begin
						byte e = rxq.pop_front();
						if (b != e) err($sformatf("RX byte %02x, expected %02x", b, e));
					end
					n_rx++;
				end
			end
			if (sr[2] && traffic) begin
				b = byte'($urandom);
				qwr(3, b);
				gq.push_back(b);
				n_sent++;
			end
			repeat ($urandom_range(0, 40)) @(posedge clk);
		end
	end

	// no byte from the line lost, RX frames no faster than the line
	int n_hold = 0, last_start = -1000000, min_gap = 1000000, cyc = 0;
	logic rxd_q = 1'b1;
	always @(posedge clk) begin
		cyc++;
		if (dut.tx_valid) begin
			if (!dut.r_ready) err("TX byte dropped by the engine");
			if (gq.size() == 0) err($sformatf("line byte %02x not written", dut.tx_data));
			else begin byte e = gq.pop_front(); if (e != dut.tx_data) err($sformatf("line byte %02x, expected %02x", dut.tx_data, e)); end
			if (dut.ring.live[0]) txq.push_back(dut.tx_data);
		end
		if (tx_hold) n_hold++;
		rxd_q <= rxd;
		if (rxd_q && !rxd && dut.utx.nbits == 4'd10 && !rx_drop) begin
			if (cyc - last_start < min_gap) min_gap = cyc - last_start;
			last_start = cyc;
		end
	end

	task automatic passes(input int n); repeat (n * 2500) @(posedge clk); endtask
	task automatic wait_present(input bit v);
		int t = 0;
		while (present != v) begin @(posedge clk); t++; if (t > 2000000) $fatal(1, "present never %0d", v); end
	endtask
	task automatic quiet();
		traffic = 1'b0; rx_budget = 0; drain = 1'b1;
		repeat (30 * CLKS) @(posedge clk);
		while (rxq.size() != 0 || txq.size() != 0) begin
			repeat (CLKS * 10) @(posedge clk);
			if (cyc > 400_000_000) $fatal(1, "bytes left: TX %0d RX %0d", txq.size(), rxq.size());
		end
	endtask

	initial begin
		repeat (10) @(posedge clk);
		rst_n = 1'b1;

		// vt-netd absent: header only, the line stays off the ring
		passes(4);
		if (mem[7] != MAGIC || mem[6] != 64'h201) $fatal(1, "header 6/7: %h %h", mem[6], mem[7]);
		if (mem[0][7:0] == 8'd0 || mem[0][15:8] != 8'd1 || mem[0][63:32] != 32'h3254_5856) $fatal(1, "word 0 %h", mem[0]);
		if (mem[d(6)] != 64'h3 || mem[d(7)] != {24'd0, 8'h48, 32'd38400} || mem[d(9)] != 64'h3074_7876)
			$fatal(1, "descriptor %h %h %h", mem[d(6)], mem[d(7)], mem[d(9)]);
		traffic = 1'b1;
		repeat (200 * CLKS) @(posedge clk);
		traffic = 1'b0;
		if (present || on || n_hold != 0 || mem[d(0)] != 64'd0 || n_sent < 10) $fatal(1, "absent: ring used");
		$display("absent ok: %0d bytes on the UART path", n_sent);

		// answer; both ways with TX stalls
		host_on = 1'b1;
		wait_present(1'b1);
		repeat (20 * CLKS) @(posedge clk);
		if (!on) $fatal(1, "not on");
		n_sent = 0;
		traffic = 1'b1; rx_budget = S + 1500;
		drain = 1'b0;
		while (n_hold < 30 * CLKS) @(posedge clk);
		if (n_full == 0) $fatal(1, "QSC held with room in the ring");
		drain = 1'b1;
		while (n_tx < S + 1500) @(posedge clk);
		quiet();
		if (n_ovr != 0) $fatal(1, "%0d RX overruns", n_ovr);
		if (min_gap < 10 * CLKS) $fatal(1, "RX frames %0d clocks apart", min_gap);
		$display("traffic ok: TX %0d RX %0d bytes, TX ring full %0d passes, hold %0d clocks, RX gap >= %0d",
			n_tx, n_rx, n_full, n_hold, min_gap);

		// breaks: the peer's, then the guest's
		begin
			int lo = 0, t0;
			rx_drop = 1'b1;
			h_brk = 8'd1;
			t0 = cyc;
			while (cyc - t0 < 3 * BRK_CLKS + 200000) begin
				@(posedge clk);
				if (!rxd) lo++;
			end
			if (lo < BRK_CLKS || lo > BRK_CLKS + 100) $fatal(1, "peer break: RxD low %0d clocks", lo);
			qwr(2, 8'h60);
			repeat (30 * CLKS) @(posedge clk);
			qwr(2, 8'h70);
			passes(3);
			if (mem[d(4)][15:8] != 8'd1) $fatal(1, "guest break count %h", mem[d(4)]);
			repeat (20 * CLKS) @(posedge clk);
			qwr(2, 8'h40);
			rx_drop = 1'b0;
			$display("breaks ok");
		end

		// user reset: a new epoch, served again
		begin
			logic [7:0] e0 = mem[0][7:0];
			hold = 1'b1;
			repeat (300) @(posedge clk);
			if (present || on) $fatal(1, "present while held");
			hold = 1'b0;
			wait_present(1'b1);
			if (mem[0][7:0] == e0 || mem[0][7:0] == 8'd0) $fatal(1, "epoch %0d after %0d", mem[0][7:0], e0);
			n_tx = 0; n_rx = 0;
			repeat (20 * CLKS) @(posedge clk);
			traffic = 1'b1; rx_budget = 300;
			repeat (400 * CLKS) @(posedge clk);
			quiet();
			if (n_tx == 0 || n_rx != 300) $fatal(1, "after reset: TX %0d RX %0d", n_tx, n_rx);
			$display("user reset ok: epoch %0d -> %0d (answers %0d)", e0, mem[0][7:0], n_answers);
		end

		// mode change, then the port off
		mode = 4'h2;
		passes(3);
		if (mem[d(6)] != 64'h2) $fatal(1, "mode %h", mem[d(6)]);
		sel = 1'b0;
		passes(3);
		if (on || mem[d(6)] != 64'h0) $fatal(1, "port off: on %0d +6 %h", on, mem[d(6)]);
		sel = 1'b1;
		passes(3);

		// vt-netd exit
		host_on = 1'b0;
		mem[5] = 64'd0;
		wait_present(1'b0);
		if (on || tx_hold) $fatal(1, "on after exit");
		if (errors != 0) $fatal(1, "%0d errors", errors);
		$display("PASS (%0d clocks)", cyc);
		$finish;
	end
endmodule
