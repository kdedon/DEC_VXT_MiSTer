// LK201/LK401 keyboard lights drawn over the picture: a dark panel in the
// bottom-right corner with four lamps, left to right Hold Screen, Lock,
// Compose, Wait, each labelled in a 3x5 font.
//
//   +----------------------------------------------------------------+
//   | [=============] [=============] [=============] [=============] |
//   |  H O L D         L O C K         C O M P         W A I T       |
//   +----------------------------------------------------------------+
//
// With pc set it shows a PC keyboard's three lights instead: Num, Caps,
// Scroll, labelled NUM CAPS SCRL.
//
// The active size is measured from hblank/vblank every frame and taken at
// the end of vsync (after a size change the panel settles in two frames);
// the panel doubles in width when the width is 1000 or more, and in
// height when the height is 700 lines or more.
// DE-only sources: hblank = ~de, vblank = 0 (rows are lines holding DE).
// Everything advances on ce_pix only; en switches the drawing, not the delay.
`default_nettype none

module lk_led_ovl (
	input  wire        clk,
	input  wire        ce_pix,
	input  wire        en,
	input  wire        pc,
	// pc = 0: [3] Hold Screen, [2] Lock, [1] Compose, [0] Wait
	// pc = 1: [2] Scroll, [1] Num, [0] Caps; [3] unused
	// 1 = lit
	input  wire  [3:0] leds,

	input  wire  [7:0] r,
	input  wire  [7:0] g,
	input  wire  [7:0] b,
	input  wire        hs,
	input  wire        vs,
	input  wire        hblank,
	input  wire        vblank,

	// all outputs are the inputs 6 ce_pix later
	output logic [7:0] r_o,
	output logic [7:0] g_o,
	output logic [7:0] b_o,
	output logic       hs_o,
	output logic       vs_o,
	output logic       hblank_o,
	output logic       vblank_o
);
	// Panel in units (1 unit = 1 or 2 pixels): 3 margin, four 15-wide
	// cells 3 apart, 3 margin; rows: 3 margin, lamp 3..6, label 9..13, 3 margin
	localparam int PW = 75;
	localparam int PWP = 57;             // three cells
	localparam int PH = 17;
	localparam int MX = 6;               // to the right edge of the picture
	localparam int MY = 4;               // to the bottom edge
	localparam logic [11:0] WIDE = 12'd1000;
	localparam logic [11:0] TALL = 12'd700;

	localparam logic [23:0] C_PANEL = 24'h141414;
	localparam logic [23:0] C_TEXT  = 24'hC8C8C8;
	localparam logic [23:0] C_ON    = 24'h30FF40;
	localparam logic [23:0] C_OFF   = 24'h404040;

	// ---- stage 1: inputs, active position, size measurement
	// Justification: (reg-d) pixel pipeline
	logic [23:0] d1;
	logic        hs1, vs1, hb1, vb1;
	// Justification: (reg-b) static mode, off the module boundary
	logic        pc_q;
	wire         act_i = ~(hblank | vblank);
	wire         act1  = ~(hb1 | vb1);
	always_ff @(posedge clk) if (ce_pix) begin
		d1  <= {r, g, b};
		hs1 <= hs;
		vs1 <= vs;
		hb1 <= hblank;
		vb1 <= vblank;
		pc_q <= pc;
	end

	// Justification: (reg-a) pixel index in the line, line index in the frame,
	// last line width, last frame height
	logic [11:0] hx, vy, wm, hm;
	always_ff @(posedge clk) if (ce_pix) begin
		if (act_i) hx <= act1 ? hx + 12'd1 : 12'd0;
		if (vs && !vs1) begin
			hm <= vy;
			vy <= 12'd0;
		end else if (act1 && !act_i) begin
			wm <= hx + 12'd1;
			vy <= vy + 12'd1;
		end
	end

	// Placement from the measured size, taken at the end of vsync so it holds
	// for a whole frame
	// Justification: (reg-b) placement, two steps off the pixel path; (reg-a) per frame
	logic        sx_c, sy_c, ok_c, sx_f, sy_f, ok_f;
	logic [11:0] x0_c, y0_c, x0_f, y0_f;
	always_ff @(posedge clk) if (ce_pix) begin
		sx_c <= wm >= WIDE;
		sy_c <= hm >= TALL;
		ok_c <= wm >= 12'd256 && hm >= 12'd64;
		x0_c <= wm - (pc_q ? (sx_c ? 12'(2 * (PWP + MX)) : 12'(PWP + MX))
		                   : (sx_c ? 12'(2 * (PW + MX)) : 12'(PW + MX)));
		y0_c <= hm - (sy_c ? 12'(2 * (PH + MY)) : 12'(PH + MY));
		if (!vs && vs1) begin
			sx_f <= sx_c;
			sy_f <= sy_c;
			ok_f <= ok_c;
			x0_f <= x0_c;
			y0_f <= y0_c;
		end
	end

	// Rows: the walker steps at each line start; the row decode is registered
	// and stable long before the panel columns arrive
	// Justification: (reg-a) panel row walker; (reg-b) row decode
	logic       line_hit, pv, vsub, v_lamp, v_text;
	logic [4:0] vrow;
	logic [2:0] trow;
	always_ff @(posedge clk) if (ce_pix) begin
		line_hit <= vy == y0_f;
		if (vs && !vs1)
			pv <= 1'b0;
		else if (act_i && !act1) begin
			if (line_hit && ok_f) begin
				pv   <= 1'b1;
				vrow <= 5'd0;
				vsub <= 1'b0;
			end else if (pv) begin
				if (sy_f && !vsub)
					vsub <= 1'b1;
				else begin
					vsub <= 1'b0;
					if (vrow == 5'(PH - 1)) pv <= 1'b0;
					else vrow <= vrow + 5'd1;
				end
			end
		end
		v_lamp <= pv && vrow >= 5'd3 && vrow <= 5'd6;
		v_text <= pv && vrow >= 5'd9 && vrow <= 5'd13;
		trow   <= 3'(vrow - 5'd9);
	end

	// ---- stage 2: panel start column
	// Justification: (reg-d) pixel pipeline; (reg-b) start compare
	logic [23:0] d2;
	logic        hs2, vs2, hb2, vb2, hst2;
	always_ff @(posedge clk) if (ce_pix) begin
		{d2, hs2, vs2, hb2, vb2} <= {d1, hs1, vs1, hb1, vb1};
		hst2 <= act1 && ok_f && hx == x0_f;
	end

	// ---- stage 3: column walker, describing the pixel in stage 3
	typedef enum logic [1:0] {SgLeft, SgCell, SgGap, SgRight} seg_e;
	// Justification: (reg-d) pixel pipeline; (reg-a) column walker
	logic [23:0] d3;
	logic        hs3, vs3, hb3, vb3;
	logic        ph, hsub;
	seg_e        seg;
	logic [1:0]  cnt, lmp, chr, ccol;
	always_ff @(posedge clk) if (ce_pix) begin
		{d3, hs3, vs3, hb3, vb3} <= {d2, hs2, vs2, hb2, vb2};
		if (hst2) begin
			ph   <= 1'b1;
			hsub <= 1'b0;
			seg  <= SgLeft;
			cnt  <= 2'd0;
			lmp  <= 2'd0;
			chr  <= 2'd0;
			ccol <= 2'd0;
		end else if (hb2 || vb2)
			ph <= 1'b0;
		else if (ph) begin
			if (sx_f && !hsub)
				hsub <= 1'b1;
			else begin
				hsub <= 1'b0;
				unique case (seg)
					SgLeft, SgGap: begin
						cnt <= cnt + 2'd1;
						if (cnt == 2'd2) begin
							seg <= SgCell;
							cnt <= 2'd0;
							if (seg == SgGap) lmp <= lmp + 2'd1;
						end
					end
					SgCell: begin
						ccol <= ccol + 2'd1;
						if (ccol == 2'd3) chr <= chr + 2'd1;
						if (chr == 2'd3 && ccol == 2'd2) begin
							seg  <= (lmp == (pc_q ? 2'd2 : 2'd3)) ? SgRight : SgGap;
							chr  <= 2'd0;
							ccol <= 2'd0;
						end
					end
					SgRight: begin
						cnt <= cnt + 2'd1;
						if (cnt == 2'd2) ph <= 1'b0;
					end
					default: ;
				endcase
			end
		end
	end

	// ---- stage 4: region, lamp state, glyph
	// Justification: (reg-d) pixel pipeline; (reg-b) region and glyph decode
	logic [23:0] d4;
	logic        hs4, vs4, hb4, vb4;
	logic        in4, lamp4, txt4, lit4;
	logic [3:0]  glyph4;
	logic [2:0]  trow4;
	logic [1:0]  ccol4;
	logic [3:0]  leds_q;
	always_ff @(posedge clk) if (ce_pix) begin
		{d4, hs4, vs4, hb4, vb4} <= {d3, hs3, vs3, hb3, vb3};
		leds_q <= leds;
		in4    <= ph && pv;
		lamp4  <= ph && v_lamp && seg == SgCell;
		txt4   <= ph && v_text && seg == SgCell && ccol != 2'd3 && !(pc_q && lmp == 2'd0 && chr == 2'd3);
		lit4   <= pc_q ? leds_q[pc_bit(lmp)] : leds_q[~lmp];
		glyph4 <= label(pc_q, lmp, chr);
		trow4  <= trow;
		ccol4  <= ccol;
	end

	// ---- stage 5: font row
	// Justification: (reg-d) pixel pipeline; (reg-b) font lookup
	logic [23:0] d5;
	logic        hs5, vs5, hb5, vb5;
	logic        in5, lamp5, txt5, lit5, en5;
	logic [2:0]  font5;
	logic [1:0]  ccol5;
	always_ff @(posedge clk) if (ce_pix) begin
		{d5, hs5, vs5, hb5, vb5} <= {d4, hs4, vs4, hb4, vb4};
		{in5, lamp5, txt5, lit5, ccol5} <= {in4, lamp4, txt4, lit4, ccol4};
		font5 <= font(glyph4, trow4);
		en5   <= en;
	end

	// ---- stage 6: colour
	wire        dot = txt5 && (ccol5 == 2'd0 ? font5[2] : ccol5 == 2'd1 ? font5[1] : font5[0]);
	wire [23:0] col = dot ? C_TEXT : lamp5 ? (lit5 ? C_ON : C_OFF) : C_PANEL;
	always_ff @(posedge clk) if (ce_pix) begin
		{r_o, g_o, b_o} <= (en5 && in5) ? col : d5;
		{hs_o, vs_o, hblank_o, vblank_o} <= {hs5, vs5, hb5, vb5};
	end

	// PC lamp to leds bit: Num, Caps, Scroll
	function automatic logic [1:0] pc_bit(input logic [1:0] c);
		unique case (c)
			2'd0:    pc_bit = 2'd1;
			2'd1:    pc_bit = 2'd0;
			default: pc_bit = 2'd2;
		endcase
	endfunction

	// Glyphs: H O L D C K M P W A I T N U S R
	function automatic logic [3:0] label(input logic p, input logic [1:0] c, input logic [1:0] k);
		unique case ({p, c, k})
			5'h00: label = 4'd0;  5'h01: label = 4'd1;  5'h02: label = 4'd2;  5'h03: label = 4'd3;    // HOLD
			5'h04: label = 4'd2;  5'h05: label = 4'd1;  5'h06: label = 4'd4;  5'h07: label = 4'd5;    // LOCK
			5'h08: label = 4'd4;  5'h09: label = 4'd1;  5'h0A: label = 4'd6;  5'h0B: label = 4'd7;    // COMP
			5'h0C: label = 4'd8;  5'h0D: label = 4'd9;  5'h0E: label = 4'd10; 5'h0F: label = 4'd11;   // WAIT
			5'h10: label = 4'd12; 5'h11: label = 4'd13; 5'h12: label = 4'd6;                          // NUM
			5'h14: label = 4'd4;  5'h15: label = 4'd9;  5'h16: label = 4'd7;  5'h17: label = 4'd14;   // CAPS
			5'h18: label = 4'd14; 5'h19: label = 4'd4;  5'h1A: label = 4'd15; 5'h1B: label = 4'd2;    // SCRL
			default: label = 4'd0;
		endcase
	endfunction

	function automatic logic [2:0] font(input logic [3:0] gl, input logic [2:0] row);
		logic [14:0] bits;
		unique case (gl)
			4'd0:    bits = 15'b101_101_111_101_101;   // H
			4'd1:    bits = 15'b111_101_101_101_111;   // O
			4'd2:    bits = 15'b100_100_100_100_111;   // L
			4'd3:    bits = 15'b110_101_101_101_110;   // D
			4'd4:    bits = 15'b011_100_100_100_011;   // C
			4'd5:    bits = 15'b101_101_110_101_101;   // K
			4'd6:    bits = 15'b101_111_111_101_101;   // M
			4'd7:    bits = 15'b110_101_110_100_100;   // P
			4'd8:    bits = 15'b101_101_111_111_101;   // W
			4'd9:    bits = 15'b010_101_111_101_101;   // A
			4'd10:   bits = 15'b111_010_010_010_111;   // I
			4'd11:   bits = 15'b111_010_010_010_010;   // T
			4'd12:   bits = 15'b110_101_101_101_101;   // N
			4'd13:   bits = 15'b101_101_101_101_111;   // U
			4'd14:   bits = 15'b011_100_010_001_110;   // S
			4'd15:   bits = 15'b110_101_110_101_101;   // R
			default: bits = 15'd0;
		endcase
		unique case (row)
			3'd0:    font = bits[14:12];
			3'd1:    font = bits[11:9];
			3'd2:    font = bits[8:6];
			3'd3:    font = bits[5:3];
			3'd4:    font = bits[2:0];
			default: font = 3'd0;
		endcase
	endfunction
endmodule

`default_nettype wire
