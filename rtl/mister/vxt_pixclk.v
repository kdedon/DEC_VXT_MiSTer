//============================================================================
//  vxt_pixclk.v - the scan-out pixel clock, one of four rates.
//
//  A fractional PLL from the 50 MHz reference: f = 50 MHz * (M + K/2^32) / C
//  (the VCO runs at twice the numerator). sel picks a row of the table; a
//  change reprograms M, K and C through pll_cfg_hdmi. locked drops while the PLL
//  relocks.
//
//  Part of the MiSTer port of r-vax (VAX CPU in Verilog by Anders Magnusson).
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_pixclk #(
	// {M, C} and K per rate; row 0 is the power-up rate
	parameter [15:0] MC0 = {8'd10, 8'd4},  parameter [31:0] K0 = 32'd0,
	parameter [15:0] MC1 = {8'd10, 8'd4},  parameter [31:0] K1 = 32'd0,
	parameter [15:0] MC2 = {8'd10, 8'd4},  parameter [31:0] K2 = 32'd0,
	parameter [15:0] MC3 = {8'd10, 8'd4},  parameter [31:0] K3 = 32'd0,
	// row 0 again as plain integers and strings, for the PLL's power-up setting
	parameter integer M0I = 10,
	parameter integer C0I = 4,
	parameter        F0  = "130.808500 MHz",
	parameter        VCO0 = "523.234000 MHz",
	parameter        K0S  = "1995785403"
) (
	input  wire       clk_50,     // reference and reconfiguration clock
	input  wire [1:0] sel,        // any clock domain; must hold for a few us
	output wire       clk_pix,
	output wire       locked
);
	localparam integer MH = (M0I + 1) / 2, ML = M0I / 2;
	localparam integer CH = (C0I + 1) / 2, CL = C0I / 2;
	localparam        MODD = (M0I % 2) ? "true" : "false";
	localparam        CODD = (C0I % 2) ? "true" : "false";
	wire [63:0] to_pll, from_pll;

	altera_pll #(
		.fractional_vco_multiplier("true"),
		.reference_clock_frequency("50.0 MHz"),
		.pll_fractional_cout(32),
		.pll_dsm_out_sel("1st_order"),
		.operation_mode("direct"),
		.number_of_clocks(1),
		.output_clock_frequency0(F0),
		.phase_shift0("0 ps"),
		.duty_cycle0(50),
		.pll_type("Cyclone V"),
		.pll_subtype("Reconfigurable"),
		.m_cnt_hi_div(MH),
		.m_cnt_lo_div(ML),
		.n_cnt_hi_div(256),
		.n_cnt_lo_div(256),
		.m_cnt_bypass_en("false"),
		.n_cnt_bypass_en("true"),
		.m_cnt_odd_div_duty_en(MODD),
		.n_cnt_odd_div_duty_en("false"),
		.c_cnt_hi_div0(CH),
		.c_cnt_lo_div0(CL),
		.c_cnt_prst0(1),
		.c_cnt_ph_mux_prst0(0),
		.c_cnt_in_src0("ph_mux_clk"),
		.c_cnt_bypass_en0("false"),
		.c_cnt_odd_div_duty_en0(CODD),
		.pll_vco_div(2),
		.pll_cp_current(20),
		.pll_bwctrl(4000),
		.pll_output_clk_frequency(VCO0),
		.pll_fractional_division(K0S),
		.mimic_fbclk_type("gclk"),
		.pll_fbclk_mux_1("glb"),
		.pll_fbclk_mux_2("m_cnt"),
		.pll_m_cnt_in_src("ph_mux_clk"),
		.pll_slf_rst("true")
	) pll_i (
		.rst              (1'b0),
		.outclk           (clk_pix),
		.locked           (locked),
		.reconfig_to_pll  (to_pll),
		.fboutclk         (),
		.fbclk            (1'b0),
		.refclk           (clk_50),
		.reconfig_from_pll(from_pll)
	);

	wire        busy;
	reg         wr;
	reg  [5:0]  adr;
	reg  [31:0] dat;
	initial begin wr = 1'b0; adr = 6'd0; dat = 32'd0; end

	pll_cfg_hdmi cfg (
		.mgmt_clk         (clk_50),
		.mgmt_reset       (1'b0),
		.mgmt_waitrequest (busy),
		.mgmt_write       (wr),
		.mgmt_address     (adr),
		.mgmt_writedata   (dat),
		.reconfig_to_pll  (to_pll),
		.reconfig_from_pll(from_pll)
	);

	// counter register: {odd, bypass, high, low}
	function [31:0] cnt(input [7:0] n);
		cnt = {14'd0, n[0], 1'b0, {1'b0, n[7:1]} + {7'd0, n[0]}, 1'b0, n[7:1]};
	endfunction

	reg  [1:0] s1, s2, cur;
	reg  [2:0] st;
	initial begin s1 = 2'd0; s2 = 2'd0; cur = 2'd0; st = 3'd0; end
	wire [15:0] mc = s2 == 2'd0 ? MC0 : s2 == 2'd1 ? MC1 : s2 == 2'd2 ? MC2 : MC3;
	wire [31:0] k  = s2 == 2'd0 ? K0  : s2 == 2'd1 ? K1  : s2 == 2'd2 ? K2  : K3;

	// mode (waitrequest), M, K, C0, start
	always @(posedge clk_50) begin
		s1 <= sel;
		s2 <= s1;
		if (!busy) begin
			wr <= 1'b0;
			case (st)
			3'd0: if (locked && s2 == s1 && s2 != cur) begin
			          cur <= s2;
			          adr <= 6'd0; dat <= 32'd0; wr <= 1'b1; st <= 3'd1;
			      end
			3'd1: begin adr <= 6'd4; dat <= cnt(mc[15:8]); wr <= 1'b1; st <= 3'd2; end
			3'd2: begin adr <= 6'd7; dat <= k;             wr <= 1'b1; st <= 3'd3; end
			3'd3: begin adr <= 6'd5; dat <= cnt(mc[7:0]);  wr <= 1'b1; st <= 3'd4; end
			3'd4: begin adr <= 6'd2; dat <= 32'd0;         wr <= 1'b1; st <= 3'd0; end
			default: st <= 3'd0;
			endcase
		end
	end
endmodule

`default_nettype wire
