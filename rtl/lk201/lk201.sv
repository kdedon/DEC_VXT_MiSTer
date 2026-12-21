// LK201 or LK401 keyboard: the keyboard's 8051 running its 4 KB ROM, the key
// matrix, LEDs and the beeper control.  lk401 picks the board; it must only
// change while rst_n is low.  XTAL 7.3728 MHz (osc_ce); P3.0/P3.1 serial.
//
// LK201: P1 drives the row select: low nibble 0..9 selects rows 1,2,3,4,5,0,
// 6,7,8,9; otherwise the high nibble 0..7 selects rows 10..17.  P0 reads the
// selected row, active low.  P2[7:4] LEDs (1 = lit), P2[3:0] beeper: sounds
// while P2.3 is low, P2[2:0] level (0 loudest).  matrix bit = row * 8 + column.
//
// LK401: a key counter, cleared while P2.1 is high, counts P2.0 rising
// edges; P2.2 reads the key at the count (1 = down).  matrix bit = count.
// An 8-bit shift register, data P2.6 shifted in MSB first on P2.7 rising,
// copied to its outputs on P2.5 rising: [3:0] LEDs, [7:4] sound level.
// The ROM's level table (F0 D0 C0 60 B0 A0 30 90 for volume 0-7) is
// decoded back to the LK201's beeper code (F when silent).
`default_nettype none

module lk201 (
	input  logic         clk,
	input  logic         ce,           // registers step only when ce is high
	input  logic         rst_n,
	input  logic         osc_ce,   // must be high only on cycles where ce is high, or ticks are lost
	input  logic         lk401,
	input  logic         rom_we,
	input  logic [11:0]  rom_addr,
	input  logic [7:0]   rom_data,
	input  logic [143:0] matrix,       // bit row*8+col, 1 = key down
	input  logic         rxd,
	output logic         txd,
	output logic [3:0]   leds,         // Wait, Compose, Lock, Hold (1 = lit)
	output logic [3:0]   beep          // LK201 P2[3:0] code
);

	logic [7:0] rom [4096];
	logic [7:0] rom_q;
	logic [15:0] code_addr;
	logic        code_req, code_ack, hi_q;
	logic [7:0]  p0_o, p1_o, p2_o, p3_o, p0_i;

	always_ff @(posedge clk) if (ce) begin
		if (rom_we) rom[rom_addr] <= rom_data;
		rom_q <= rom[code_addr[11:0]];
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin code_ack <= 1'b0; hi_q <= 1'b0; end
		else begin
			code_ack <= code_req && !code_ack;
			hi_q <= code_addr[15:12] != 4'h0;
		end
	end

	logic [4:0] row;
	logic       row_ok;
	always_comb begin
		row_ok = 1'b1;
		unique case (p1_o[3:0])
			4'd0: row = 5'd1;
			4'd1: row = 5'd2;
			4'd2: row = 5'd3;
			4'd3: row = 5'd4;
			4'd4: row = 5'd5;
			4'd5: row = 5'd0;
			4'd6: row = 5'd6;
			4'd7: row = 5'd7;
			4'd8: row = 5'd8;
			4'd9: row = 5'd9;
			default: begin
				row = 5'd10 + {2'b00, p1_o[6:4]};
				row_ok = !p1_o[7];
			end
		endcase
	end
	assign p0_i = row_ok ? ~matrix[{row, 3'b000} +: 8] : 8'hFF;

	// Justification: (reg-a) P2.7, P2.5, P2.0 last clock, for the LK401 strobe edges.
	logic [2:0] p2_q;
	// Justification: (reg-a) LK401 key counter.
	logic [6:0] kcnt_q;
	// Justification: (reg-a) LK401 shift register and its output latch.
	logic [7:0] sr_q, sro_q;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			p2_q <= 3'b111; kcnt_q <= 7'd0; sr_q <= 8'h00; sro_q <= 8'h00;
		end else begin
			p2_q <= {p2_o[7], p2_o[5], p2_o[0]};
			if (p2_o[1]) kcnt_q <= 7'd0;
			else if (p2_o[0] && !p2_q[0]) kcnt_q <= kcnt_q + 7'd1;
			if (p2_o[7] && !p2_q[2]) sr_q <= {sr_q[6:0], p2_o[6]};
			if (p2_o[5] && !p2_q[1]) sro_q <= sr_q;
		end
	end
	wire [7:0] p2_i = lk401 ? {5'b11111, matrix[{1'b0, kcnt_q}], 2'b11} : 8'hFF;

	logic [3:0] lvl;
	always_comb begin
		unique case (sro_q[7:4])
			4'hF: lvl = 4'h0;
			4'hD: lvl = 4'h1;
			4'hC: lvl = 4'h2;
			4'h6: lvl = 4'h3;
			4'hB: lvl = 4'h4;
			4'hA: lvl = 4'h5;
			4'h3: lvl = 4'h6;
			4'h9: lvl = 4'h7;
			default: lvl = 4'hF;
		endcase
	end

	mcs51 #(.IRAM_AW(7), .HAS_T2(1'b0)) u_cpu (
		.clk, .ce, .rst_n, .osc_ce,
		.code_addr, .code_req, .code_ack, .code_data(hi_q ? 8'hFF : rom_q),
		.xaddr(), .xdout(), .xwr(), .xrd(), .xack(1'b0), .xdin(8'hFF),
		.p0_i, .p1_i(8'hFF), .p2_i, .p3_i({6'b000000, 1'b1, rxd}),   // P3.7-2: ID jumpers, LK201 = 0
		.p0_o, .p1_o, .p2_o, .p3_o, .p1_wr(), .rd_n(), .wr_n(),
		.dbg_fetch(), .dbg_pc(), .dbg_int(), .dbg_iram_hi(), .dbg_hold()
	);
	assign txd = p3_o[1];
	assign leds = lk401 ? sro_q[3:0] : p2_o[7:4];
	assign beep = lk401 ? lvl : p2_o[3:0];

	logic unused;
	assign unused = ^{p0_o, p3_o[7:2], p3_o[0]};
endmodule
