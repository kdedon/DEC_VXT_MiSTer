// SPDX-License-Identifier: MIT
// Copyright (c) 2026 the VT420_MiSTer authors
//
// MiSTer serial bridge, core side: N byte-stream ports on the shared stream
// ring at DDRAM byte 0x30500000 (64 KB), served on the HPS by vt-netd.
// Layout: S8000_MiSTer docs/serial-bridge.md (header words 0-15,
// descriptors at word 0x20 + 0x10*p, rings of S = 1 KB << SZ per direction
// at byte 0x1000 + 2*S*p).
//
// One DDRAM command at a time, in order, single words except the
// descriptor read (a burst of 12), so ring data and descriptors land
// before the counter that publishes them.
//
// Start (rst_n, and each fall of hold): read word 0, epoch = old + 1
// (never 0); write every descriptor's +0, +3, +4, +6..+9, then words 1-4,
// 6, 7 and finally word 0 (epoch, N, tag).
// A pass every PASS_CLKS:
//   word 5 read: present = {'VTND', .., epoch};
//   every REFRESH passes: words 6, 7, 0 rewritten (repairs a purge);
//   per port: each of +4 (DTR, RTS, break count), +6..+9, +14 and +15 that
//   differs from the value last written (a shadow per port), all of them on
//   the first pass of an epoch and every REFRESH passes;
//   if present and the port is on: +0..+11 read in one burst (the core's
//   own counters come back as written), TX FIFO bytes into the ring a
//   word at a time while it has room, then +0; RX ring bytes into the RX
//   FIFO while it has room, then +3.
// A port is live while present, not held, p < nports and mode != 0.  While
// not live its FIFOs are flushed, tx_ready is high (bytes are dropped) and
// DCD/RI/CTS/DSR read 0.
// tx_space is high with at least two free TX FIFO entries: a CTS term for
// a producer that cannot stall within a character.
// rx_brk pulses once per step of vt-netd's break count; tx_brk pulses add
// one to the core's break count.
`default_nettype none

module mstr_serial_ring #(
	parameter int          N = 4,                 // ports, 1..30
	parameter int          SZ = 2,                // ring size S = 1 KB << SZ, 0..2
	parameter int          FD = 8,                // FIFO bytes per direction, power of two
	parameter int          PASS_CLKS = 21667,     // 250 us at 86.67 MHz
	parameter int          REFRESH = 400,         // passes between header rewrites (<= 250 ms)
	parameter logic [31:0] TAG = 32'h3235_5456,   // core tag, 4 ASCII, byte 0 first
	parameter logic [28:0] BASE = 29'h060A_0000   // DDRAM word address of the window
) (
	input  logic           clk,
	input  logic           rst_n,                 // power-up
	input  logic           hold,                  // core in reset: idle, a new epoch on release
	output logic           present,               // vt-netd answers this epoch
	output logic [7:0]     epoch,

	input  logic [63:0]    model,                 // TTYPE answer, ASCII, byte 0 first
	input  logic [4:0]     nports,                // ports in use (header N), <= N

	input  logic [N-1:0]   dtr,
	input  logic [N-1:0]   rts,
	input  logic [N-1:0]   tx_brk,                // pulse: a break sent by the core's line
	input  logic [4*N-1:0] mode,                  // [2:0] 0 off, 1 dial-out, 2 answer, 3 raw; [3] raw TCP listen
	input  logic [32*N-1:0] rate,                 // bit/s, 0 unknown
	input  logic [8*N-1:0] framing,               // {stop[1:0], parity[1:0], data bits[3:0]}
	input  logic [32*N-1:0] geom,                 // {rows, columns}, 0 = 24 / 80
	input  logic [N-1:0]   noscr,                 // +8 bit 32: no session on the port
	input  logic [128*N-1:0] sgeom,               // +14, +15: TD/SMP session 1-4 {rows, columns}
	input  logic [64*N-1:0] label,                // ASCII, byte 0 first

	input  logic [N-1:0]   tx_valid,
	input  logic [8*N-1:0] tx_data,
	output logic [N-1:0]   tx_ready,
	output logic [N-1:0]   tx_space,
	output logic [N-1:0]   rx_valid,
	output logic [8*N-1:0] rx_data,
	input  logic [N-1:0]   rx_ready,
	output logic [N-1:0]   rx_brk,
	output logic [N-1:0]   dcd,
	output logic [N-1:0]   ri,
	output logic [N-1:0]   cts,
	output logic [N-1:0]   dsr,
	output logic [8*N-1:0] state,                 // vt-netd +10[7:0]
	output logic [16*N-1:0] listen_port,          // vt-netd +11[15:0]

	input  logic           ddr_busy,
	output logic [7:0]     ddr_burstcnt,
	output logic [28:0]    ddr_addr,
	input  logic [63:0]    ddr_dout,
	input  logic           ddr_dout_ready,
	output logic           ddr_rd,
	output logic [63:0]    ddr_din,
	output logic [7:0]     ddr_be,
	output logic           ddr_we
);
	localparam logic [31:0] VTND = 32'h444E_5456;
	localparam logic [63:0] MAGIC = 64'h4C52_4553_5254_534D;   // "MSTRSERL"
	localparam int          S = 1024 << SZ;
	localparam int          SW = 10 + SZ;                      // ring offset bits
	localparam int          PW = (N > 1) ? $clog2(N) : 1;
	localparam int          FW = $clog2(FD);
	localparam int          RW = $clog2(REFRESH + 1);
	localparam int          TW = $clog2(PASS_CLKS + 1);
	localparam int          HW = 279;                         // +4 10, +6 4, +7 40, +8 33, +9 64, +14 64, +15 64 bits

	initial begin
		if (N < 1 || N > 30 || SZ < 0 || SZ > 2 || 4096 + 2 * S * N > 65536)
			$error("mstr_serial_ring: N=%0d SZ=%0d does not fit the window", N, SZ);
	end

	// ------------------------------------------------------ live ports
	logic [N-1:0] live;
	always_comb
		for (int p = 0; p < N; p++)
			live[p] = present && !hold && 5'(p) < nports && mode[4*p +: 3] != 3'd0;

	// ------------------------------------------------------ sequencer state
	typedef enum logic [4:0] {
		StIdle, StEpRd, StInit, StHdrChk, StHdrWr, StPSh, StPCmp, StPw, StPWb, StPRd, StPChk,
		StTx, StTxWr, StTxCnt, StRx, StRxPush, StRxCnt, StNext
	} st_e;
	st_e st;

	// Justification: command held until accepted, read beats outstanding,
	// read beats kept for the current step.
	logic [7:0]  rd_left;
	logic [3:0]  beat;
	logic [63:0] rb0;
	logic [31:0] rb1, rb2, rb3;
	logic [3:0]  rb5m;
	logic [7:0]  rb5b;
	logic [15:0] rb11;
	logic [7:0]  rb10;
	wire cmd_idle = !ddr_rd && !ddr_we && rd_left == 8'd0;

	// Justification: restart pending, pass timer, header refresh count,
	// init/step indices, current port and its counters, TX staging word,
	// moved/pushed flags, per-port vt-netd words and break sync.
	logic          restart;
	logic [TW-1:0] pass_t;
	logic          pass_due;
	logic [RW-1:0] ref_n;
	logic          ref_due;
	logic          fpass;
	logic [HW-1:0] snap;
	logic [6:0]    dk;
	logic [2:0]    ik;
	logic          ihdr;
	logic [PW-1:0] pp;
	logic [31:0]   tx_wr_c, tx_rd_c, rx_wr_c, rx_rd_c;
	logic [63:0]   wb;
	logic [7:0]    wb_be;
	logic [SW-4:0] wb_w;
	logic          moved, pushed;
	logic [3:0]    mdm [N];
	logic [7:0]    brk_seen [N];
	logic [N-1:0]  brk_ok;
	logic [7:0]    st_q [N];
	logic [15:0]   lp_q [N];

	// ------------------------------------------------------ FIFOs (one per port and direction)
	logic [7:0]    tx_head [N];
	logic [FW:0]   tx_cnt [N], rx_cnt [N];
	logic [7:0]    brk_cnt [N];
	logic          tx_take, rx_put;
	logic [7:0]    rx_byte;

	genvar gp;
	generate
	for (gp = 0; gp < N; gp++) begin : g_port
		// Justification: FIFO storage and pointers, core-side break count.
		(* ramstyle = "MLAB, no_rw_check" *) logic [7:0] tf [FD];
		(* ramstyle = "MLAB, no_rw_check" *) logic [7:0] rf [FD];
		logic [FW:0] tw, tr, rw, rr;
		wire tpop = tx_take && pp == PW'(gp);
		wire rpush = rx_put && pp == PW'(gp);
		wire tfull = (tw - tr) == (FW + 1)'(FD);
		always_ff @(posedge clk) begin
			if (!rst_n) begin
				tw <= '0; tr <= '0;
			end else if (!live[gp]) begin
				tr <= tw;
			end else begin
				if (tx_valid[gp] && !tfull) tw <= tw + 1'b1;
				if (tpop) tr <= tr + 1'b1;
			end
		end
		always_ff @(posedge clk) if (live[gp] && tx_valid[gp] && !tfull) tf[tw[FW-1:0]] <= tx_data[8*gp +: 8];
		always_ff @(posedge clk) begin
			if (!rst_n) begin
				rw <= '0; rr <= '0;
			end else if (!live[gp]) begin
				rw <= rr;
			end else begin
				if (rpush) rw <= rw + 1'b1;
				if (rx_valid[gp] && rx_ready[gp]) rr <= rr + 1'b1;
			end
		end
		always_ff @(posedge clk) if (rpush) rf[rw[FW-1:0]] <= rx_byte;
		always_ff @(posedge clk) begin
			if (!rst_n) brk_cnt[gp] <= 8'd0;
			else if (tx_brk[gp]) brk_cnt[gp] <= brk_cnt[gp] + 8'd1;
		end
		assign tx_head[gp] = tf[tr[FW-1:0]];
		assign tx_cnt[gp] = tw - tr;
		assign rx_cnt[gp] = rw - rr;
		assign tx_ready[gp] = !live[gp] || !tfull;
		assign tx_space[gp] = !live[gp] || (tw - tr) < (FW + 1)'(FD - 1);
		assign rx_valid[gp] = rw != rr;
		assign rx_data[8*gp +: 8] = rf[rr[FW-1:0]];
		assign dcd[gp] = live[gp] && mdm[gp][0];
		assign ri[gp]  = live[gp] && mdm[gp][1];
		assign cts[gp] = live[gp] && mdm[gp][2];
		assign dsr[gp] = live[gp] && mdm[gp][3];
		assign state[8*gp +: 8] = st_q[gp];
		assign listen_port[16*gp +: 16] = lp_q[gp];
	end
	endgenerate

	// ------------------------------------------------------ current port views
	logic [7:0]  head_c;
	logic [FW:0] txn_c, rxn_c;
	logic        live_c;
	logic [63:0] pw_d [9];        // +0, +3, +4, +6, +7, +8, +9, +14, +15 of the current port
	always_comb begin
		head_c = 8'h00; txn_c = '0; rxn_c = '0; live_c = 1'b0;
		for (int k = 0; k < 9; k++) pw_d[k] = 64'd0;
		for (int p = 0; p < N; p++) if (PW'(p) == pp) begin
			head_c = tx_head[p]; txn_c = tx_cnt[p]; rxn_c = rx_cnt[p]; live_c = live[p];
			pw_d[2] = {48'd0, brk_cnt[p], 6'd0, rts[p], dtr[p]};
			pw_d[3] = {60'd0, (5'(p) < nports) ? mode[4*p +: 4] : 4'd0};
			pw_d[4] = {24'd0, framing[8*p +: 8], rate[32*p +: 32]};
			pw_d[5] = {31'd0, noscr[p], geom[32*p +: 32]};
			pw_d[6] = label[64*p +: 64];
			pw_d[7] = sgeom[128*p +: 64];
			pw_d[8] = sgeom[128*p+64 +: 64];
		end
		pw_d[0] = {32'd0, tx_wr_c};
		pw_d[1] = {32'd0, rx_rd_c};
	end
	function automatic logic [12:0] pw_a(input logic [2:0] k);
		unique case (k)
			3'd0: return 13'd0;
			3'd1: return 13'd3;
			3'd2: return 13'd4;
			3'd3: return 13'd6;
			3'd4: return 13'd7;
			3'd5: return 13'd8;
			default: return 13'd9;
		endcase
	endfunction
	// +4, +6..+9, +14, +15 of the current port as kept in the shadow
	wire [HW-1:0] cfg_c = {pw_d[8], pw_d[7], pw_d[6], pw_d[5][32:0], pw_d[4][39:0], pw_d[3][3:0], pw_d[2][15:8],
		pw_d[2][1:0]};

	// Justification: value of +4, +6..+9, +14, +15 last written, per port.
	// At least two words: a one-word RAM does not synthesize.
	localparam int NR = (N < 2) ? 2 : N;
	(* ramstyle = "MLAB, no_rw_check" *) logic [HW-1:0] shm [NR];
	logic [HW-1:0] sh_q;
	always_ff @(posedge clk) begin
		if (st == StPWb) shm[pp] <= snap;
		sh_q <= shm[pp];
	end
	wire [6:0] cfg_ne = {
		cfg_c[278:215] != sh_q[278:215], cfg_c[214:151] != sh_q[214:151],
		cfg_c[150:87] != sh_q[150:87], cfg_c[86:54] != sh_q[86:54], cfg_c[53:14] != sh_q[53:14],
		cfg_c[13:10] != sh_q[13:10], cfg_c[9:0] != sh_q[9:0]};

	// next shadowed word to write: its offset and data
	logic [12:0] cw_a;
	logic [63:0] cw_d;
	logic [6:0]  dk_n;
	always_comb begin
		cw_a = 13'd15; cw_d = snap[278:215]; dk_n = 7'd0;
		if (dk[0])      begin cw_a = 13'd4;  cw_d = {48'd0, snap[9:2], 6'd0, snap[1:0]}; dk_n = dk & 7'b1111110; end
		else if (dk[1]) begin cw_a = 13'd6;  cw_d = {60'd0, snap[13:10]};            dk_n = dk & 7'b1111100; end
		else if (dk[2]) begin cw_a = 13'd7;  cw_d = {24'd0, snap[53:14]};            dk_n = dk & 7'b1111000; end
		else if (dk[3]) begin cw_a = 13'd8;  cw_d = {31'd0, snap[86:54]};            dk_n = dk & 7'b1110000; end
		else if (dk[4]) begin cw_a = 13'd9;  cw_d = snap[150:87];                    dk_n = dk & 7'b1100000; end
		else if (dk[5]) begin cw_a = 13'd14; cw_d = snap[214:151];                   dk_n = dk & 7'b1000000; end
	end

	wire [12:0] desc_c = 13'h020 + {4'd0, 5'(pp), 4'd0};
	wire [12:0] ring_c = 13'h200 + (13'(pp) << (8 + SZ));
	wire [12:0] txa_c = ring_c + 13'(wb_w);
	wire [12:0] rxa_c = ring_c + 13'(S / 8) + 13'(rx_rd_c[SW-1:3]);

	// header items in init order: words 1, 2, 3, 4, 6, 7, 0
	logic [12:0] hd_a;
	logic [63:0] hd_d;
	always_comb begin
		hd_a = 13'd0; hd_d = 64'd0;
		unique case (ik)
			3'd0: begin hd_a = 13'd1; hd_d = model; end
			3'd1: hd_a = 13'd2;
			3'd2: hd_a = 13'd3;
			3'd3: hd_a = 13'd4;
			3'd4: begin hd_a = 13'd6; hd_d = {54'd0, 2'(SZ), 8'd1}; end
			3'd5: begin hd_a = 13'd7; hd_d = MAGIC; end
			default: begin hd_a = 13'd0; hd_d = {TAG, 16'd0, 3'd0, nports, epoch}; end
		endcase
	end

	wire [31:0] tx_used = tx_wr_c - tx_rd_c;
	wire [31:0] rx_avail = rx_wr_c - rx_rd_c;
	assign tx_take = st == StTx && txn_c != '0 && tx_used < 32'(S) && !(wb_be != 8'd0 && tx_wr_c[2:0] == 3'd0);
	assign rx_put = st == StRxPush && cmd_idle && rx_avail != 32'd0 && rxn_c != (FW + 1)'(FD) &&
		!(pushed && rx_rd_c[2:0] == 3'd0);
	assign rx_byte = rb0[8 * rx_rd_c[2:0] +: 8];

	always_ff @(posedge clk) begin
		if (!rst_n) begin
			st <= StIdle; ddr_rd <= 1'b0; ddr_we <= 1'b0; ddr_addr <= BASE; ddr_din <= 64'd0;
			ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1; rd_left <= 8'd0; beat <= 4'd0;
			rb0 <= 64'd0; rb1 <= 32'd0; rb2 <= 32'd0; rb3 <= 32'd0; rb5m <= 4'd0; rb5b <= 8'd0; rb10 <= 8'd0; rb11 <= 16'd0;
			present <= 1'b0; epoch <= 8'd0; restart <= 1'b1; pass_t <= '0; pass_due <= 1'b0;
			ref_n <= '0; ref_due <= 1'b0; fpass <= 1'b1; snap <= '0; dk <= 7'd0; ik <= 3'd0; ihdr <= 1'b0; pp <= '0;
			tx_wr_c <= 32'd0; tx_rd_c <= 32'd0; rx_wr_c <= 32'd0; rx_rd_c <= 32'd0;
			wb <= 64'd0; wb_be <= 8'd0; wb_w <= '0; moved <= 1'b0; pushed <= 1'b0;
			brk_ok <= '0; rx_brk <= '0;
			for (int p = 0; p < N; p++) begin mdm[p] <= 4'd0; brk_seen[p] <= 8'd0; st_q[p] <= 8'd0; lp_q[p] <= 16'd0; end
		end else begin
			rx_brk <= '0;
			// command acceptance and read beats
			if ((ddr_rd || ddr_we) && !ddr_busy) begin
				if (ddr_rd) begin rd_left <= ddr_burstcnt; beat <= 4'd0; end
				ddr_rd <= 1'b0; ddr_we <= 1'b0;
			end
			if (ddr_dout_ready && rd_left != 8'd0) begin
				rd_left <= rd_left - 8'd1;
				beat <= beat + 4'd1;
				unique case (beat)
					4'd0: rb0 <= ddr_dout;
					4'd1: rb1 <= ddr_dout[31:0];
					4'd2: rb2 <= ddr_dout[31:0];
					4'd3: rb3 <= ddr_dout[31:0];
					4'd5: begin rb5m <= ddr_dout[3:0]; rb5b <= ddr_dout[15:8]; end
					4'd10: rb10 <= ddr_dout[7:0];
					4'd11: rb11 <= ddr_dout[15:0];
					default: ;
				endcase
			end

			// pass timer
			if (pass_t == TW'(PASS_CLKS - 1)) begin pass_t <= '0; pass_due <= 1'b1; end
			else pass_t <= pass_t + 1'b1;

			unique case (st)
				StIdle: if (cmd_idle && !hold) begin
					if (restart) begin
						restart <= 1'b0; present <= 1'b0; brk_ok <= '0; fpass <= 1'b1;
						ddr_rd <= 1'b1; ddr_addr <= BASE; ddr_burstcnt <= 8'd1; ddr_be <= 8'hFF;
						st <= StEpRd;
					end else if (pass_due) begin
						pass_due <= 1'b0;
						if (ref_n == RW'(REFRESH - 1)) begin ref_n <= '0; ref_due <= 1'b1; fpass <= 1'b1; end
						else ref_n <= ref_n + 1'b1;
						ddr_rd <= 1'b1; ddr_addr <= BASE | 29'd5; ddr_burstcnt <= 8'd1; ddr_be <= 8'hFF;
						st <= StHdrChk;
					end
				end
				StEpRd: if (cmd_idle) begin
					epoch <= (rb0[7:0] == 8'hFF) ? 8'd1 : rb0[7:0] + 8'd1;
					tx_wr_c <= 32'd0; rx_rd_c <= 32'd0;
					pp <= '0; ik <= 3'd0; ihdr <= 1'b0;
					st <= StInit;
				end
				StInit: if (cmd_idle) begin
					ddr_we <= 1'b1; ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1;
					if (!ihdr) begin
						ddr_addr <= BASE | {16'd0, desc_c + pw_a(ik)}; ddr_din <= pw_d[{1'b0, ik}];
						if (ik == 3'd6) begin
							ik <= 3'd0;
							if (pp == PW'(N - 1)) begin pp <= '0; ihdr <= 1'b1; end
							else pp <= pp + 1'b1;
						end else ik <= ik + 3'd1;
					end else begin
						ddr_addr <= BASE | {16'd0, hd_a}; ddr_din <= hd_d;
						ik <= ik + 3'd1;
						if (ik == 3'd6) st <= StIdle;
					end
				end
				StHdrChk: if (cmd_idle) begin
					present <= rb0[63:32] == VTND && rb0[7:0] == epoch;
					if (!(rb0[63:32] == VTND && rb0[7:0] == epoch)) brk_ok <= '0;
					ik <= 3'd4; pp <= '0;
					st <= ref_due ? StHdrWr : StPSh;
				end
				StHdrWr: if (cmd_idle) begin   // words 6, 7, 0
					ddr_we <= 1'b1; ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1;
					ddr_addr <= BASE | {16'd0, hd_a}; ddr_din <= hd_d;
					ik <= ik + 3'd1;
					if (ik == 3'd6) begin ref_due <= 1'b0; st <= StPSh; end
				end
				StPSh: st <= StPCmp;   // shadow read of this port
				StPCmp: begin
					snap <= cfg_c;
					dk <= cfg_ne | {7{fpass}};
					st <= StPw;
				end
				StPw: if (cmd_idle) begin
					if (dk != 7'd0) begin
						ddr_we <= 1'b1; ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1;
						ddr_addr <= BASE | {16'd0, desc_c + cw_a}; ddr_din <= cw_d;
						dk <= dk_n;
					end else st <= StPWb;
				end
				StPWb: st <= live_c ? StPRd : StNext;
				StPRd: if (cmd_idle) begin
					ddr_rd <= 1'b1; ddr_addr <= BASE | {16'd0, desc_c}; ddr_burstcnt <= 8'd12; ddr_be <= 8'hFF;
					st <= StPChk;
				end
				StPChk: if (cmd_idle) begin
					tx_wr_c <= rb0[31:0]; tx_rd_c <= rb1; rx_wr_c <= rb2; rx_rd_c <= rb3;
					for (int p = 0; p < N; p++) if (PW'(p) == pp) begin
						mdm[p] <= rb5m;
						brk_seen[p] <= rb5b;
						brk_ok[p] <= 1'b1;
						if (brk_ok[p] && rb5b != brk_seen[p]) rx_brk[p] <= 1'b1;
						st_q[p] <= rb10;
						lp_q[p] <= rb11;
					end
					moved <= 1'b0; wb_be <= 8'd0;
					st <= StTx;
				end
				StTx: begin
					if (tx_take) begin
						wb[8 * tx_wr_c[2:0] +: 8] <= head_c;
						wb_be[tx_wr_c[2:0]] <= 1'b1;
						if (wb_be == 8'd0) wb_w <= tx_wr_c[SW-1:3];
						tx_wr_c <= tx_wr_c + 32'd1;
						moved <= 1'b1;
					end else if (wb_be != 8'd0) st <= StTxWr;
					else st <= StTxCnt;
				end
				StTxWr: if (cmd_idle) begin
					ddr_we <= 1'b1; ddr_burstcnt <= 8'd1;
					ddr_addr <= BASE | {16'd0, txa_c}; ddr_din <= wb; ddr_be <= wb_be;
					wb_be <= 8'd0;
					st <= StTx;
				end
				StTxCnt: if (cmd_idle) begin
					if (moved) begin
						ddr_we <= 1'b1; ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1;
						ddr_addr <= BASE | {16'd0, desc_c}; ddr_din <= pw_d[0];
					end
					moved <= 1'b0;
					st <= StRx;
				end
				StRx: if (cmd_idle) begin
					pushed <= 1'b0;
					if (rx_avail > 32'(S)) begin
						rx_rd_c <= rx_wr_c; moved <= 1'b1;   // a counter over a ring ahead: take the writer's
					end else if (rx_avail != 32'd0 && rxn_c != (FW + 1)'(FD)) begin
						ddr_rd <= 1'b1; ddr_addr <= BASE | {16'd0, rxa_c}; ddr_burstcnt <= 8'd1; ddr_be <= 8'hFF;
						st <= StRxPush;
					end else st <= StRxCnt;
				end
				StRxPush: if (cmd_idle) begin
					if (rx_put) begin
						rx_rd_c <= rx_rd_c + 32'd1; moved <= 1'b1; pushed <= 1'b1;
					end else st <= StRx;
				end
				StRxCnt: if (cmd_idle) begin
					if (moved) begin
						ddr_we <= 1'b1; ddr_be <= 8'hFF; ddr_burstcnt <= 8'd1;
						ddr_addr <= BASE | {16'd0, desc_c + 13'd3}; ddr_din <= pw_d[1];
					end
					moved <= 1'b0;
					st <= StNext;
				end
				StNext: begin
					if (pp == PW'(N - 1)) begin pp <= '0; fpass <= 1'b0; st <= StIdle; end
					else begin pp <= pp + 1'b1; st <= StPSh; end
				end
				default: st <= StIdle;
			endcase
			if (hold) begin
				restart <= 1'b1; present <= 1'b0;
				if (cmd_idle && st != StIdle) st <= StIdle;
			end
		end
	end

endmodule
