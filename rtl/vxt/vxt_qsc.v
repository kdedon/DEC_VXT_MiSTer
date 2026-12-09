//============================================================================
//  vxt_qsc.v - Philips SC26C94 quad UART (QUART) of the VXT 2000, at 0x200A0000.
//
//  Register model from the SC26C94 data sheet and the OpenBSD qsc driver. Registers are bytes,
//  one per longword: register r is at byte offset 4*r, data in bits 7:0.
//
//  Line assignment on the VXT 2000 (qscvar.h):
//    channel A (0)  serial port; the console when the workstation console
//                   is not selected (vax_confdata bit 1 clear). 9600 8N1.
//    channel B (1)  not wired.
//    channel C (2)  LK401 keyboard, 4800 8N1.
//    channel D (3)  mouse, 4800 8O1.
//
//  Implemented: MR0/MR1/MR2 with the MR pointer, CSR (both BRG sets, BRG rate
//  low/high), CR commands, SR, 8-byte RX and TX FIFOs, parity, 5-8 data bits,
//  programmable stop length, break send/receive, local loop, auto echo and
//  remote loop (echo is a plain wire, not re-clocked), ISR/IMR, BCR, ICR,
//  IVR, CIR (Update CIR or iack), GICR, GIBCR, GRxFIFO, GTxFIFO, the IRQN
//  bid arbitration against the ICR threshold, OPR, I/OPCR, IPR.
//  Counter/timers ab and cd: ACR[6:4] modes and clock sources (I/O1a / I/O1c
//  rising edges, TxC1X of either channel, X1 = 3.6864 MHz, each optionally
//  /16), start/stop by reads of 0Eh/0Fh (ab) and 1Eh/1Fh (cd), ISR[3], CTU/CTL
//  read the running count, bid {BCRb/d[1:0], 0101, b/d}. In timer mode ISR[3]
//  sets every 2*CTR clocks after start (each falling output edge).
//  Change-of-state detectors on I/O0 and I/O1 of every channel: the pins are
//  sampled at X1/96 (38.4 kHz); a level differing from the last confirmed one
//  on two samples sets its IPCR[7:4] bit. Reading IPCR clears them. ISR[7] is
//  IPCR[7:4] & ACR[3:0]; the bid is {BCRa/c[4:2], 001, a/c}.
//  Not implemented (unused by the driver): RX watchdog, C/T timeout mode,
//  C/T output on I/O pins, C/T as a baud clock, wake-up address filtering,
//  RTS/CTS flow control, external I/O clocks, power down, X1 divide.
//  ACR and MR0 reset to 0 (BRG set 1), MR1/MR2/CSR to 8N1 9600; the data
//  sheet leaves them undefined.
//  CR command D is reserved (block error mode is MR1[5] only).
//  Reserved read addresses return FF (the ROM's QDZ reset test reads 02h of
//  channel c and expects FF).
//
//  Baud clocks: each receiver and transmitter has a 24-bit phase accumulator
//  stepped at 50 MHz giving the 16x clock enable of the programmed rate.
//
//  Bus: one clock. An access is sel && !ack; ack is registered one cycle
//  later with rdata. Read side effects (FIFO pop, MR pointer) happen once.
//  iack: a one-cycle pulse latches the CIR as an IACKN cycle would;
//  ivec is the IACK vector (IVR modified per ICR[1:0]) valid in that cycle.
//============================================================================

`default_nettype none

module vxt_qsc (
	input  wire        clk,
	input  wire        reset,
	input  wire        sel,
	input  wire        wr,
	input  wire [7:2]  addr,
	input  wire [3:0]  be,
	input  wire [31:0] wdata,
	output reg  [31:0] rdata,
	output reg         ack,
	output reg         irq,
	input  wire        iack,
	output wire [7:0]  ivec,
	input  wire [3:0]  rxd,
	output wire [3:0]  txd,
	input  wire [3:0]  tx_hold,     // no new character starts while set
	input  wire [7:0]  ipr_ab,      // I/O pin levels (IPR bit order)
	input  wire [7:0]  ipr_cd,
	output reg  [7:0]  opr_ab,      // pins drive the complement
	output reg  [7:0]  opr_cd,
	output wire [31:0] iopcr        // {d, c, b, a}
);

	localparam [13:0] X1_NUM = 14'd1152;   // 3.6864 MHz / 50 MHz = 1152 / 15625
	localparam [13:0] X1_DEN = 14'd15625;

	// ---------------------------------------------------------------- decode
	wire       acc   = sel & ~ack;
	wire       wstb  = acc & wr & be[0];
	wire       rstb  = acc & ~wr;
	wire [5:0] r     = addr[7:2];
	wire [7:0] wd    = wdata[7:0];
	wire       glob  = r[5];
	wire       blk   = r[4];                 // 0: channels a/b, 1: c/d
	wire [1:0] lch   = {r[4], r[3]};         // channel of a per-channel register
	wire [2:0] creg  = r[2:0];
	wire       chreg = ~glob & (creg[2:0] <= 3'd3);

	// global registers
	reg  [7:0] bcr [0:3];
	reg  [7:0] icr, ivr, cir;
	reg        cir_valid;
	reg        brg_hi;
	reg  [7:0] acr [0:1];
	reg  [7:0] imr [0:1];
	reg  [7:0] ctur [0:1], ctlr [0:1];
	reg  [7:0] iopcr_r [0:3];
	assign iopcr = {iopcr_r[3], iopcr_r[2], iopcr_r[1], iopcr_r[0]};

	// global RX/TX holding registers address the channel latched in the CIR
	wire cir_rx = cir_valid & (cir[3:2] == 2'b11);
	wire cir_tx = cir_valid & (cir[3:2] == 2'b10);
	wire g_rx   = rstb & glob & (r[4:0] == 5'h0B) & cir_rx;
	wire g_tx   = wstb & glob & (r[4:0] == 5'h0B) & cir_tx;

	// per-channel strobes
	wire [3:0] c_wr_mr, c_rd_mr, c_wr_csr, c_wr_cr, c_wr_thr, c_rd_rhr;
	genvar gi;
	generate for (gi = 0; gi < 4; gi = gi + 1) begin : g_strb
		wire me = chreg & (lch == gi);
		assign c_wr_mr[gi]  = wstb & me & (creg == 3'd0);
		assign c_rd_mr[gi]  = rstb & me & (creg == 3'd0);
		assign c_wr_csr[gi] = wstb & me & (creg == 3'd1);
		assign c_wr_cr[gi]  = wstb & me & (creg == 3'd2);
		assign c_wr_thr[gi] = (wstb & me & (creg == 3'd3)) | (g_tx & (cir[1:0] == gi));
		assign c_rd_rhr[gi] = (rstb & me & (creg == 3'd3)) | (g_rx & (cir[1:0] == gi));
	end endgenerate

	// ---------------------------------------------------------------- channels
	wire [7:0] mr_q [0:3];
	wire [7:0] sr   [0:3];
	wire [7:0] rhr  [0:3];
	wire [3:0] isr_tx, isr_rx, isr_brk, rer, tx1x;
	wire [2:0] rx_n [0:3];
	wire [2:0] tx_n [0:3];

	generate for (gi = 0; gi < 4; gi = gi + 1) begin : g_ch
		vxt_qsc_chan u_ch (
			.clk(clk), .reset(reset),
			.acr7(acr[gi >> 1][7]), .brg_hi(brg_hi),
			.wr_mr(c_wr_mr[gi]), .rd_mr(c_rd_mr[gi]), .wr_csr(c_wr_csr[gi]),
			.wr_cr(c_wr_cr[gi]), .wr_thr(c_wr_thr[gi]), .rd_rhr(c_rd_rhr[gi]),
			.wdata(wd),
			.mr_q(mr_q[gi]), .sr(sr[gi]), .rhr(rhr[gi]),
			.isr_tx(isr_tx[gi]), .isr_rx(isr_rx[gi]), .isr_brk(isr_brk[gi]),
			.rer(rer[gi]), .rx_n(rx_n[gi]), .tx_n(tx_n[gi]), .tx1x(tx1x[gi]),
			.rxd(rxd[gi]), .txd(txd[gi]), .tx_hold(tx_hold[gi])
		);
	end endgenerate

	// ---------------------------------------------------------------- counter/timers
	reg  [13:0] x1_acc;
	reg         x1_tick;
	wire [14:0] x1_sum = {1'b0, x1_acc} + {1'b0, X1_NUM};
	always @(posedge clk) begin
		if (reset) begin
			x1_acc  <= 14'd0;
			x1_tick <= 1'b0;
		end else if (x1_sum >= {1'b0, X1_DEN}) begin
			x1_acc  <= x1_sum[13:0] - X1_DEN;
			x1_tick <= 1'b1;
		end else begin
			x1_acc  <= x1_sum[13:0];
			x1_tick <= 1'b0;
		end
	end

	wire [1:0]  ct_rdy;
	wire [15:0] ct_cnt [0:1];
	generate for (gi = 0; gi < 2; gi = gi + 1) begin : g_ct
		wire       start = rstb & ~glob & (blk == gi) & (r[3:0] == 4'hE);
		wire       stop  = rstb & ~glob & (blk == gi) & (r[3:0] == 4'hF);
		wire [2:0] mode  = acr[gi][6:4];
		wire       pin   = gi ? ipr_cd[1] : ipr_ab[1];
		reg  [2:0] pin_s;
		always @(posedge clk) pin_s <= {pin_s[1:0], pin};
		wire       pin_rise = pin_s[1] & ~pin_s[2];
		wire       raw = (mode[2:1] == 2'b11) ? x1_tick :
		                 (mode[2:1] == 2'b01) ? (mode[0] ? tx1x[2*gi+1] : tx1x[2*gi]) : pin_rise;
		wire       div16 = mode[0] & (mode[2:1] != 2'b01);
		reg  [3:0] pre;
		wire       ce = raw & (~div16 | (pre == 4'hF));
		wire [15:0] n = {ctur[gi], ctlr[gi]};
		reg  [15:0] cnt;
		reg         run, half, rdy;
		always @(posedge clk) begin
			if (reset) begin
				pre <= 4'h0; cnt <= 16'h0000; run <= 1'b0; half <= 1'b0; rdy <= 1'b0;
			end else if (start) begin
				pre <= 4'h0; cnt <= n; run <= 1'b1; half <= 1'b0;
			end else begin
				if (raw) pre <= pre + 4'h1;
				if (ce && run) begin
					if (!mode[2]) begin
						cnt <= cnt - 16'h0001;
						if (cnt == 16'h0001) rdy <= 1'b1;
					end else if (cnt <= 16'h0001) begin
						cnt  <= n;
						half <= ~half;
						if (half) rdy <= 1'b1;
					end else
						cnt <= cnt - 16'h0001;
				end
				if (stop) begin
					rdy <= 1'b0;
					if (!mode[2]) run <= 1'b0;
				end
			end
		end
		assign ct_rdy[gi] = rdy;
		assign ct_cnt[gi] = cnt;
	end endgenerate

	// ---------------------------------------------------------------- change of state
	// pins in IPCR[3:0] order {I/O1b, I/O0b, I/O1a, I/O0a}, likewise for cd
	reg  [6:0] cos_div;
	wire       cos_tick = x1_tick & (cos_div == 7'd95);
	always @(posedge clk) begin
		if (reset)        cos_div <= 7'd0;
		else if (x1_tick) cos_div <= cos_tick ? 7'd0 : cos_div + 7'd1;
	end

	wire [1:0] ipcr_rd;
	wire [3:0] delta [0:1];
	generate for (gi = 0; gi < 2; gi = gi + 1) begin : g_cos
		wire [3:0] pin = gi ? ipr_cd[3:0] : ipr_ab[3:0];
		reg  [3:0] pin_s, samp, lvl, d;
		wire [3:0] conf = cos_tick ? ~(pin_s ^ samp) : 4'h0;   // stable for two samples
		assign ipcr_rd[gi] = rstb & ~glob & (blk == gi) & (r[3:0] == 4'h4);
		always @(posedge clk) begin
			pin_s <= pin;
			if (reset) begin
				samp <= pin_s; lvl <= pin_s; d <= 4'h0;
			end else begin
				if (cos_tick) samp <= pin_s;
				lvl <= (lvl & ~conf) | (pin_s & conf);
				d   <= (ipcr_rd[gi] ? 4'h0 : d) | (conf & (pin_s ^ lvl));
			end
		end
		assign delta[gi] = d;
	end endgenerate
	wire [1:0] isr_cos = {|(delta[1] & acr[1][3:0]), |(delta[0] & acr[0][3:0])};

	wire [7:0] isr_ab = {isr_cos[0], isr_brk[1], isr_rx[1], isr_tx[1], ct_rdy[0], isr_brk[0], isr_rx[0], isr_tx[0]};
	wire [7:0] isr_cd = {isr_cos[1], isr_brk[3], isr_rx[3], isr_tx[3], ct_rdy[1], isr_brk[2], isr_rx[2], isr_tx[2]};

	// ---------------------------------------------------------------- bidding
	// Bid formats (data sheet): receiver {#rcvd, RER, 11, ch}, transmitter
	// {0, #avail, 10, ch}, break {BCR[7:5], 100, ch}, C/T {BCR[1:0], 0101, ch}
	// with ch = b or d, change of state {BCR[4:2], 001, ch} with ch = a or c.
	// A zero bid is no bid.
	// Two register stages; IRQ follows a status change by three cycles.
	wire [7:0] masked [0:1];
	assign masked[0] = isr_ab & imr[0];
	assign masked[1] = isr_cd & imr[1];

	wire [7:0] bid [0:15];
	assign bid[12] = masked[0][3] ? {bcr[1][1:0], 4'b0101, 2'b01} : 8'h00;
	assign bid[13] = masked[1][3] ? {bcr[3][1:0], 4'b0101, 2'b11} : 8'h00;
	assign bid[14] = masked[0][7] ? {bcr[0][4:2], 3'b001, 2'b00}  : 8'h00;
	assign bid[15] = masked[1][7] ? {bcr[2][4:2], 3'b001, 2'b10}  : 8'h00;
	generate for (gi = 0; gi < 4; gi = gi + 1) begin : g_bid
		wire [1:0] ch = gi;
		wire       b  = (gi % 2) == 1;
		wire [7:0] m  = masked[gi >> 1];
		assign bid[gi]     = (b ? m[5] : m[1]) ? {rx_n[gi], rer[gi], 2'b11, ch}  : 8'h00;
		assign bid[gi + 4] = (b ? m[4] : m[0]) ? {1'b0, tx_n[gi], 2'b10, ch}     : 8'h00;
		assign bid[gi + 8] = (b ? m[6] : m[2]) ? {bcr[gi][7:5], 3'b100, ch}      : 8'h00;
	end endgenerate

	function [7:0] max2(input [7:0] a, input [7:0] b);
		max2 = (a > b) ? a : b;
	endfunction

	reg [7:0] bmax [0:2];
	reg [7:0] win;
	always @(posedge clk) begin
		bmax[0] <= max2(max2(bid[0], bid[1]), max2(bid[2],  bid[3]));
		bmax[1] <= max2(max2(bid[4], bid[5]), max2(bid[6],  bid[7]));
		bmax[2] <= max2(max2(max2(bid[8], bid[9]), max2(bid[10], bid[11])),
		                max2(max2(bid[12], bid[13]), max2(bid[14], bid[15])));
		win     <= max2(max2(bmax[0], bmax[1]), bmax[2]);
		irq     <= ~reset & (win[7:2] > icr[7:2]);
	end

	// CIR contents of the current winner: a transmitter's count moves to 7:5,
	// its type is 010 (the ROM's QDZ interrupt test has vectors for 010 only).
	// No winner reads as type 000 (the data sheet says all ones, but the ROM's
	// QDZ reset test expects type 0 after Update CIR with nothing pending).
	wire       win_ok  = win[7:2] > icr[7:2];
	wire [7:0] cir_nxt = !win_ok ? 8'h00 :
	                     (win[3:2] == 2'b10) ? {win[6:4], 3'b010, win[1:0]} : win;
	wire       upd_cir = iack | (wstb & glob & (r[4:0] == 5'h0A));

	assign ivec   = (icr[1:0] == 2'b00) ? ivr :
	                (icr[1:0] == 2'b01) ? {ivr[7:2], cir_nxt[1:0]} :
	                (icr[1:0] == 2'b10) ? {ivr[7:5], cir_nxt[4:0]} : 8'hFF;

	// ---------------------------------------------------------------- registers
	integer i;
	always @(posedge clk) begin
		if (reset) begin
			for (i = 0; i < 4; i = i + 1) begin
				bcr[i]     <= 8'h00;
				iopcr_r[i] <= 8'h00;
			end
			for (i = 0; i < 2; i = i + 1) begin
				acr[i]  <= 8'h00;
				imr[i]  <= 8'h00;
				ctur[i] <= 8'h00;
				ctlr[i] <= 8'h00;
			end
			icr       <= 8'h00;
			ivr       <= 8'h0F;
			cir       <= 8'h00;
			cir_valid <= 1'b0;
			brg_hi    <= 1'b0;
			opr_ab    <= 8'h00;
			opr_cd    <= 8'h00;
		end else begin
			if (upd_cir) begin
				cir       <= cir_nxt;
				cir_valid <= win_ok;
			end
			if (wstb) begin
				if (!glob) begin
					case (r[3:0])
					4'h4: acr[blk]  <= wd;
					4'h5: imr[blk]  <= wd;
					4'h6: ctur[blk] <= wd;
					4'h7: ctlr[blk] <= wd;
					4'hC: if (blk) opr_cd <= wd; else opr_ab <= wd;
					4'hD: iopcr_r[{blk, 1'b0}] <= wd;
					4'hE: iopcr_r[{blk, 1'b1}] <= wd;
					default: ;
					endcase
				end else begin
					case (r[4:0])
					5'h00, 5'h01, 5'h02, 5'h03: bcr[r[1:0]] <= wd;
					5'h09: ivr    <= wd;
					5'h0C: icr    <= wd;
					5'h0D: brg_hi <= wd[0];
					default: ;
					endcase
				end
			end
		end
	end

	// ---------------------------------------------------------------- read mux
	reg [7:0] rd;
	always @(*) begin
		rd = 8'h00;
		if (!glob) begin
			case (r[3:0])
			4'h0, 4'h8: rd = mr_q[lch];
			4'h1, 4'h9: rd = sr[lch];
			4'h3, 4'hB: rd = rhr[lch];
			4'h4: rd = {delta[blk], (blk ? ipr_cd[3:0] : ipr_ab[3:0])};
			4'h5: rd = blk ? isr_cd : isr_ab;
			4'h6: rd = ct_cnt[blk][15:8];
			4'h7: rd = ct_cnt[blk][7:0];
			4'hC: rd = blk ? opr_cd : opr_ab;
			4'hD: rd = blk ? ipr_cd : ipr_ab;
			default: rd = 8'hFF;              // reserved, start/stop: bus pulled up
			endcase
		end else begin
			case (r[4:0])
			5'h00, 5'h01, 5'h02, 5'h03: rd = bcr[r[1:0]];
			5'h08: rd = cir;
			5'h09: rd = {6'b000000, cir[1:0]};
			5'h0A: rd = {5'b00000, cir[7:5]};
			5'h0B: rd = cir_rx ? rhr[cir[1:0]] : 8'hFF;
			5'h0C: rd = icr;
			default: rd = 8'hFF;
			endcase
		end
	end

	always @(posedge clk) begin
		if (reset) begin
			ack   <= 1'b0;
			rdata <= 32'h0;
		end else begin
			ack   <= acc;
			if (rstb)
				rdata <= {24'h0, rd};
		end
	end

endmodule

//============================================================================
//  One UART channel: mode/clock/command registers, status, FIFOs, shifters.
//============================================================================

module vxt_qsc_chan (
	input  wire       clk,
	input  wire       reset,
	input  wire       acr7,
	input  wire       brg_hi,
	input  wire       wr_mr,
	input  wire       rd_mr,
	input  wire       wr_csr,
	input  wire       wr_cr,
	input  wire       wr_thr,
	input  wire       rd_rhr,
	input  wire [7:0] wdata,
	output wire [7:0] mr_q,
	output wire [7:0] sr,
	output wire [7:0] rhr,
	output wire       isr_tx,
	output wire       isr_rx,
	output reg        isr_brk,
	output wire       rer,
	output wire [2:0] rx_n,       // bytes in RX FIFO, 8 reads as 7
	output wire [2:0] tx_n,       // free TX FIFO bytes, 8 reads as 7
	output wire       tx1x,       // 1x transmitter clock enable
	input  wire       rxd,
	output wire       txd,
	input  wire       tx_hold
);

	// ---------------------------------------------------------------- mode regs
	reg  [7:0] mr0, mr1, mr2, csr;
	reg  [1:0] mr_ptr;
	assign mr_q = (mr_ptr == 2'd0) ? {mr0[7:4], 4'hF} : (mr_ptr == 2'd1) ? mr1 : mr2;

	wire [3:0] cmd     = wdata[7:4];
	wire       c_rxrst = wr_cr & (cmd == 4'h2);
	wire       c_txrst = wr_cr & (cmd == 4'h3);
	wire       c_errst = wr_cr & (cmd == 4'h4);
	wire       c_brkrs = wr_cr & (cmd == 4'h5);
	wire       c_brkon = wr_cr & (cmd == 4'h6);
	wire       c_brkof = wr_cr & (cmd == 4'h7);

	wire       blk_err = mr1[5];
	wire [1:0] cmode   = mr2[7:6];         // 00 normal, 01 echo, 10 local loop, 11 remote loop
	wire [3:0] dlen    = {2'b00, mr1[1:0]} + 4'd5;
	wire       par_en  = mr1[4:3] != 2'b10;

	always @(posedge clk) begin
		if (reset) begin
			// 8N1 at 9600: the boot ROM prints its self-test lines
			// before it programs the console line
			mr0 <= 8'h00; mr1 <= 8'h13; mr2 <= 8'h0F; csr <= 8'hBB;
			mr_ptr <= 2'd1;
		end else begin
			if (wr_mr) begin
				case (mr_ptr)
				2'd0:    mr0 <= wdata;
				2'd1:    mr1 <= wdata;
				default: mr2 <= wdata;
				endcase
			end
			if ((wr_mr | rd_mr) && mr_ptr != 2'd2)
				mr_ptr <= mr_ptr + 2'd1;
			if (wr_cr && cmd == 4'h1) mr_ptr <= 2'd1;
			if (wr_cr && cmd == 4'hB) mr_ptr <= 2'd0;
			if (wr_csr) csr <= wdata;
		end
	end

	// ---------------------------------------------------------------- baud clocks
	function [20:0] baud_inc(input [5:0] k);   // 16 * baud * 2^24 / 50 MHz
		case (k)
		6'b000000: baud_inc = 21'd268;     // 50
		6'b000001: baud_inc = 21'd591;     // 110
		6'b000010: baud_inc = 21'd722;     // 134.5
		6'b000011: baud_inc = 21'd1074;    // 200
		6'b000100: baud_inc = 21'd1611;    // 300
		6'b000101: baud_inc = 21'd3221;    // 600
		6'b000110: baud_inc = 21'd6442;    // 1200
		6'b000111: baud_inc = 21'd5637;    // 1050
		6'b001000: baud_inc = 21'd12885;   // 2400
		6'b001001: baud_inc = 21'd25770;   // 4800
		6'b001010: baud_inc = 21'd38655;   // 7200
		6'b001011: baud_inc = 21'd51540;   // 9600
		6'b001100: baud_inc = 21'd206158;  // 38400
		6'b010000: baud_inc = 21'd403;     // 75
		6'b010001: baud_inc = 21'd591;     // 110
		6'b010010: baud_inc = 21'd206158;  // 38400
		6'b010011: baud_inc = 21'd805;     // 150
		6'b010100: baud_inc = 21'd1611;    // 300
		6'b010101: baud_inc = 21'd3221;    // 600
		6'b010110: baud_inc = 21'd6442;    // 1200
		6'b010111: baud_inc = 21'd10737;   // 2000
		6'b011000: baud_inc = 21'd12885;   // 2400
		6'b011001: baud_inc = 21'd25770;   // 4800
		6'b011010: baud_inc = 21'd9664;    // 1800
		6'b011011: baud_inc = 21'd51540;   // 9600
		6'b011100: baud_inc = 21'd103079;  // 19200
		6'b100000: baud_inc = 21'd1611;    // 300
		6'b100001: baud_inc = 21'd591;     // 110
		6'b100010: baud_inc = 21'd722;     // 134.5
		6'b100011: baud_inc = 21'd6442;    // 1200
		6'b100100: baud_inc = 21'd9664;    // 1800
		6'b100101: baud_inc = 21'd19327;   // 3600
		6'b100110: baud_inc = 21'd38655;   // 7200
		6'b100111: baud_inc = 21'd5637;    // 1050
		6'b101000: baud_inc = 21'd77309;   // 14400
		6'b101001: baud_inc = 21'd154619;  // 28800
		6'b101010: baud_inc = 21'd38655;   // 7200
		6'b101011: baud_inc = 21'd309238;  // 57600
		6'b101100: baud_inc = 21'd1236951; // 230400
		6'b110000: baud_inc = 21'd2416;    // 450
		6'b110001: baud_inc = 21'd591;     // 110
		6'b110010: baud_inc = 21'd722;     // 134.5
		6'b110011: baud_inc = 21'd4832;    // 900
		6'b110100: baud_inc = 21'd9664;    // 1800
		6'b110101: baud_inc = 21'd19327;   // 3600
		6'b110110: baud_inc = 21'd38655;   // 7200
		6'b110111: baud_inc = 21'd10737;   // 2000
		6'b111000: baud_inc = 21'd77309;   // 14400
		6'b111001: baud_inc = 21'd154619;  // 28800
		6'b111010: baud_inc = 21'd9664;    // 1800
		6'b111011: baud_inc = 21'd309238;  // 57600
		6'b111100: baud_inc = 21'd618475;  // 115200
		default:   baud_inc = 21'd0;       // timer, external clocks
		endcase
	endfunction

	reg  [20:0] rx_inc, tx_inc;
	reg  [23:0] rx_acc, tx_acc;
	reg         rx_tick_r, tx_tick_r;
	wire [24:0] rx_sum = {1'b0, rx_acc} + {4'h0, rx_inc};
	wire [24:0] tx_sum = {1'b0, tx_acc} + {4'h0, tx_inc};
	always @(posedge clk) begin
		rx_inc    <= baud_inc({brg_hi, acr7, csr[7:4]});
		tx_inc    <= baud_inc({brg_hi, acr7, csr[3:0]});
		rx_acc    <= reset ? 24'h0 : rx_sum[23:0];
		tx_acc    <= reset ? 24'h0 : tx_sum[23:0];
		rx_tick_r <= ~reset & rx_sum[24];
		tx_tick_r <= ~reset & tx_sum[24];
	end
	wire tx_tick = tx_tick_r;
	reg  [3:0] tx_div;
	always @(posedge clk) tx_div <= reset ? 4'h0 : tx_div + {3'b000, tx_tick};
	assign tx1x = tx_tick & (tx_div == 4'hF);
	wire rx_tick = (cmode == 2'b10) ? tx_tick_r : rx_tick_r;

	// ---------------------------------------------------------------- transmitter
	localparam [2:0] T_IDLE = 3'd0, T_START = 3'd1, T_DATA = 3'd2, T_PAR = 3'd3,
	                 T_STOP = 3'd4, T_BRK = 3'd5, T_MARK = 3'd6;

	reg  [7:0] txf [0:7];
	reg  [2:0] tx_wp, tx_rp;
	reg  [3:0] tx_cnt;
	reg        tx_en, brk_req;
	reg  [2:0] tx_st;
	reg  [5:0] tx_tc;
	reg  [2:0] tx_bit;
	reg  [7:0] tx_sh;
	reg        tx_out;

	wire       tx_push = wr_thr & tx_en & (tx_cnt != 4'd8);
	wire       tx_load = (tx_st == T_IDLE) & tx_tick & (tx_cnt != 4'd0) & ~brk_req & ~c_txrst & ~tx_hold;
	wire [7:0] tx_mask = 8'hFF >> (4'd8 - dlen);
	wire [7:0] tx_dat  = txf[tx_rp] & tx_mask;
	wire       tx_pbit = mr1[4] ? mr1[2] : (^tx_sh ^ mr1[2]);
	wire [5:0] stop_n  = (mr2[3] ? 6'd17 : 6'd9) + {2'b00, mr2[3:0]} +
	                     ((mr1[1:0] == 2'b00 && !mr2[3]) ? 6'd8 : 6'd0);

	always @(posedge clk) begin
		if (wr_thr && tx_en && tx_cnt != 4'd8)
			txf[tx_wp] <= wdata;
	end

	always @(posedge clk) begin
		if (reset || c_txrst) begin
			tx_wp <= 3'd0; tx_rp <= 3'd0; tx_cnt <= 4'd0;
			tx_st <= T_IDLE; tx_out <= 1'b1; brk_req <= 1'b0;
			tx_tc <= 6'd0; tx_bit <= 3'd0; tx_sh <= 8'h00;
			if (reset) tx_en <= 1'b0;
			else       tx_en <= wdata[2] & ~wdata[3];
		end else begin
			if (wr_cr) begin
				if (wdata[2]) tx_en <= 1'b1;
				if (wdata[3]) tx_en <= 1'b0;
			end
			if (c_brkon && (tx_en || wdata[2])) brk_req <= 1'b1;
			if (c_brkof) brk_req <= 1'b0;

			if (tx_push) tx_wp <= tx_wp + 3'd1;
			if (tx_load) tx_rp <= tx_rp + 3'd1;
			tx_cnt <= tx_cnt + {3'b000, tx_push} - {3'b000, tx_load};

			case (tx_st)
			T_IDLE: begin
				tx_out <= 1'b1;
				if (tx_load) begin
					tx_sh <= tx_dat; tx_st <= T_START; tx_tc <= 6'd0; tx_out <= 1'b0;
				end else if (brk_req && tx_cnt == 4'd0) begin
					tx_st <= T_BRK; tx_out <= 1'b0;
				end
			end
			T_BRK: begin
				tx_out <= 1'b0;
				if (!brk_req) begin
					tx_st <= T_MARK; tx_tc <= 6'd0; tx_out <= 1'b1;
				end
			end
			default: if (tx_tick) begin
				if ((tx_st == T_STOP) ? (tx_tc == stop_n - 6'd1) : (tx_tc == 6'd15)) begin
					tx_tc <= 6'd0;
					case (tx_st)
					T_START: begin
						tx_st <= T_DATA; tx_bit <= 3'd0; tx_out <= tx_sh[0];
					end
					T_DATA: if ({1'b0, tx_bit} == dlen - 4'd1) begin
						if (par_en) begin tx_st <= T_PAR;  tx_out <= tx_pbit; end
						else        begin tx_st <= T_STOP; tx_out <= 1'b1;    end
					end else begin
						tx_bit <= tx_bit + 3'd1; tx_out <= tx_sh[tx_bit + 3'd1];
					end
					T_PAR: begin tx_st <= T_STOP; tx_out <= 1'b1; end
					default: begin tx_st <= T_IDLE; tx_out <= 1'b1; end  // T_STOP, T_MARK
					endcase
				end else
					tx_tc <= tx_tc + 6'd1;
			end
			endcase
		end
	end

	wire tx_idle  = (tx_st == T_IDLE) & ~tx_load;
	wire txrdy    = tx_en & (tx_cnt != 4'd8);
	wire txemt    = tx_en & (tx_cnt == 4'd0) & tx_idle;
	wire [3:0] tx_free = 4'd8 - tx_cnt;
	assign tx_n   = tx_free[3] ? 3'd7 : tx_free[2:0];
	assign isr_tx = tx_en & ((mr0[5:4] == 2'b00) ? (tx_free == 4'd8) :
	                         (mr0[5:4] == 2'b01) ? (tx_free >= 4'd4) :
	                         (mr0[5:4] == 2'b10) ? (tx_free >= 4'd6) : (tx_free != 4'd0));

	// ---------------------------------------------------------------- line
	reg [1:0] rxd_s;                       // rxd is asynchronous
	always @(posedge clk) rxd_s <= {rxd_s[0], rxd};
	wire rx_line = (cmode == 2'b10) ? tx_out : rxd_s[1];
	assign txd   = (cmode == 2'b10) ? 1'b1 : cmode[0] ? rxd_s[1] : tx_out;

	// ---------------------------------------------------------------- receiver
	localparam [2:0] R_IDLE = 3'd0, R_START = 3'd1, R_DATA = 3'd2, R_PAR = 3'd3,
	                 R_STOP = 3'd4, R_BRK = 3'd5;

	reg  [10:0] rxf [0:7];                 // {break, framing, parity, data}
	reg  [2:0]  rx_wp, rx_rp;
	reg  [3:0]  rx_cnt;
	reg         rx_en;
	reg  [2:0]  rx_st;
	reg  [3:0]  rx_tc;
	reg  [2:0]  rx_bit;
	reg  [7:0]  rx_sh;
	reg         rx_pb;
	reg         hold_v;                    // character waiting in the shift register
	reg  [10:0] hold_d;
	reg  [2:0]  err_st;                    // sticky RB/FE/PE (popped or block mode)
	reg         ovr;

	// a character completes at the stop-bit sample
	wire        rx_samp  = rx_tick & (rx_tc == 4'd15);
	wire        rx_done  = rx_en & (rx_st == R_STOP) & rx_samp & (cmode != 2'b11);
	wire        rx_brk   = (rx_sh == 8'h00) & ~(par_en & rx_pb) & ~rx_line;
	reg         rx_perr;
	always @(*) begin
		case (mr1[4:3])
		2'b00:   rx_perr = rx_pb != (^rx_sh ^ mr1[2]);
		2'b01:   rx_perr = rx_pb != mr1[2];
		2'b11:   rx_perr = rx_pb;
		default: rx_perr = 1'b0;
		endcase
	end
	wire [10:0] rx_new = rx_brk ? 11'h400 : {1'b0, ~rx_line, rx_perr, rx_sh};

	wire        rx_pop   = rd_rhr & (rx_cnt != 4'd0);
	wire        rx_space = (rx_cnt != 4'd8) | rx_pop;
	wire        rx_push  = rx_space & (hold_v | rx_done);
	wire [10:0] rx_pushd = hold_v ? hold_d : rx_new;
	wire [10:0] rx_top   = rxf[rx_rp];

	always @(posedge clk) begin
		if (rx_push && !reset && !c_rxrst)
			rxf[rx_wp] <= rx_pushd;
	end

	always @(posedge clk) begin
		if (reset || c_rxrst) begin
			rx_wp <= 3'd0; rx_rp <= 3'd0; rx_cnt <= 4'd0;
			rx_st <= R_IDLE; rx_tc <= 4'd0; rx_bit <= 3'd0; rx_sh <= 8'h00; rx_pb <= 1'b0;
			hold_v <= 1'b0; hold_d <= 11'h000; err_st <= 3'b000; ovr <= 1'b0;
			if (reset) rx_en <= 1'b0;
			else       rx_en <= wdata[0] & ~wdata[1];
		end else begin
			if (wr_cr) begin
				if (wdata[0]) rx_en <= 1'b1;
				if (wdata[1]) rx_en <= 1'b0;
			end

			// FIFO
			if (rx_push) rx_wp <= rx_wp + 3'd1;
			if (rx_pop)  rx_rp <= rx_rp + 3'd1;
			rx_cnt <= rx_cnt + {3'b000, rx_push} - {3'b000, rx_pop};
			if (hold_v) begin
				if (rx_space) begin
					hold_v <= rx_done;
					hold_d <= rx_new;
				end else if (rx_done) begin
					ovr    <= 1'b1;
					hold_d <= rx_new;
				end
			end else if (rx_done && !rx_space) begin
				hold_v <= 1'b1;
				hold_d <= rx_new;
			end

			// error status
			if (c_errst) begin
				err_st <= 3'b000;
				ovr    <= 1'b0;
			end else if (blk_err) begin
				if (rx_push) err_st <= err_st | rx_pushd[10:8];
			end else if (rx_pop)
				err_st <= err_st | rx_top[10:8];

			// shifter
			if (!rx_en) begin
				rx_st <= R_IDLE;
			end else if (rx_tick) begin
				case (rx_st)
				R_IDLE: if (!rx_line) begin rx_st <= R_START; rx_tc <= 4'd0; end
				R_START: if (rx_tc == 4'd6) begin
					rx_tc <= 4'd0;
					rx_st <= rx_line ? R_IDLE : R_DATA;
					rx_bit <= 3'd0; rx_sh <= 8'h00;
				end else rx_tc <= rx_tc + 4'd1;
				R_DATA: if (rx_tc == 4'd15) begin
					rx_tc <= 4'd0;
					rx_sh[rx_bit] <= rx_line;
					if ({1'b0, rx_bit} == dlen - 4'd1) rx_st <= par_en ? R_PAR : R_STOP;
					rx_bit <= rx_bit + 3'd1;
				end else rx_tc <= rx_tc + 4'd1;
				R_PAR: if (rx_tc == 4'd15) begin
					rx_tc <= 4'd0; rx_pb <= rx_line; rx_st <= R_STOP;
				end else rx_tc <= rx_tc + 4'd1;
				R_STOP: if (rx_tc == 4'd15) begin
					rx_tc <= 4'd0;
					rx_st <= rx_brk ? R_BRK : R_IDLE;
				end else rx_tc <= rx_tc + 4'd1;
				R_BRK: if (rx_line) rx_st <= R_IDLE;
				default: rx_st <= R_IDLE;
				endcase
			end
		end
	end

	// change of break: set at the start and the end of a received break
	wire brk_beg = rx_done & rx_brk;
	wire brk_end = rx_en & rx_tick & (rx_st == R_BRK) & rx_line;
	always @(posedge clk) begin
		if (reset)                     isr_brk <= 1'b0;
		else if (brk_beg || brk_end)   isr_brk <= 1'b1;
		else if (c_brkrs)              isr_brk <= 1'b0;
	end

	// ---------------------------------------------------------------- status
	wire [2:0] top_err = (blk_err || rx_cnt == 4'd0) ? 3'b000 : rx_top[10:8];
	wire [2:0] st_err  = err_st | top_err;
	assign sr   = {st_err, ovr, txemt, txrdy, rx_cnt == 4'd8, rx_cnt != 4'd0};
	assign rhr  = rx_top[7:0];
	assign rer  = |sr[6:4];
	assign rx_n = rx_cnt[3] ? 3'd7 : rx_cnt[2:0];
	assign isr_rx = ({mr0[6], mr1[6]} == 2'b00) ? (rx_cnt != 4'd0) :
	                ({mr0[6], mr1[6]} == 2'b01) ? (rx_cnt >= 4'd3) :
	                ({mr0[6], mr1[6]} == 2'b10) ? (rx_cnt >= 4'd6) : (rx_cnt == 4'd8);

endmodule

`default_nettype wire
