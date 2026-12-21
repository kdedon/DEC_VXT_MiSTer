// MCS-51 timers 0/1 (all four modes, GATE, counter input), external
// interrupt flags, and the 8052 Timer 2 (capture, auto-reload, baud
// generator).  Owns TCON, TMOD, TL0/TH0/TL1/TH1, T2CON, T2MOD, RCAP2, TL2/TH2.
//
// Timing, in oscillator phases of a 12-phase machine cycle:
//   ev_inc   (S3P1)  timer registers increment
//   ev_samp  (S5P2)  T0/T1/T2/T2EX/INT pins sampled; edge flags set
// A counter input counts a 1-to-0 change between two consecutive samples;
// the count lands at the next ev_inc.  SFR writes from the CPU take
// precedence over a hardware update in the same clock.
`default_nettype none

module mcs51_tmr #(
	parameter bit HAS_T2 = 1'b0
) (
	input  logic       clk,
	input  logic       ce,            // registers step only when ce is high
	input  logic       rst_n,
	input  logic       osc_ce,   // must be high only on cycles where ce is high, or ticks are lost
	input  logic       ev_inc,
	input  logic       ev_samp,

	input  logic       sfr_we,
	input  logic [7:0] sfr_waddr,
	input  logic [7:0] sfr_wdata,
	input  logic [7:0] sfr_wmask,
	input  logic [7:0] sfr_raddr,
	output logic [7:0] sfr_rdata,
	output logic       sfr_hit,

	input  logic       pin_int0,
	input  logic       pin_int1,
	input  logic       pin_t0,
	input  logic       pin_t1,
	input  logic       pin_t2,
	input  logic       pin_t2ex,

	// interrupt vectoring clears TF0/TF1 and edge-mode IE0/IE1
	input  logic       ack_ie0,
	input  logic       ack_tf0,
	input  logic       ack_ie1,
	input  logic       ack_tf1,

	output logic       ie0,
	output logic       tf0,
	output logic       ie1,
	output logic       tf1,
	output logic       tf2_or_exf2,
	output logic       t1_ovf,     // baud clock: Timer 1 overflow pulse
	output logic       t2_ovf,     // baud clock: Timer 2 overflow pulse (baud mode)
	output logic       t2_rclk,
	output logic       t2_tclk
);

	localparam logic [7:0] A_TCON = 8'h88, A_TMOD = 8'h89, A_TL0 = 8'h8A, A_TL1 = 8'h8B,
	                       A_TH0 = 8'h8C, A_TH1 = 8'h8D, A_T2CON = 8'hC8, A_T2MOD = 8'hC9,
	                       A_RCAP2L = 8'hCA, A_RCAP2H = 8'hCB, A_TL2 = 8'hCC, A_TH2 = 8'hCD;

	logic [7:0] tcon, tmod, tl0, th0, tl1, th1;
	logic [7:0] t2con, t2mod, rcap2l, rcap2h, tl2, th2;

	function automatic logic [7:0] mrg(input logic [7:0] q, input logic [7:0] d, input logic [7:0] m);
		return (q & ~m) | (d & m);
	endfunction

	wire wr_tcon  = sfr_we && sfr_waddr == A_TCON;
	wire wr_tmod  = sfr_we && sfr_waddr == A_TMOD;
	wire wr_tl0   = sfr_we && sfr_waddr == A_TL0;
	wire wr_th0   = sfr_we && sfr_waddr == A_TH0;
	wire wr_tl1   = sfr_we && sfr_waddr == A_TL1;
	wire wr_th1   = sfr_we && sfr_waddr == A_TH1;
	wire wr_t2con = HAS_T2 && sfr_we && sfr_waddr == A_T2CON;
	wire wr_t2mod = HAS_T2 && sfr_we && sfr_waddr == A_T2MOD;
	wire wr_rc2l  = HAS_T2 && sfr_we && sfr_waddr == A_RCAP2L;
	wire wr_rc2h  = HAS_T2 && sfr_we && sfr_waddr == A_RCAP2H;
	wire wr_tl2   = HAS_T2 && sfr_we && sfr_waddr == A_TL2;
	wire wr_th2   = HAS_T2 && sfr_we && sfr_waddr == A_TH2;

	// ---------------------------------------------------------------- pins
	// Justification: (reg-a) previous pin samples for 1-to-0 detection
	logic s_int0, s_int1, s_t0, s_t1, s_t2, s_t2ex;
	logic t0_edge, t1_edge, t2_edge;   // pending count, consumed at ev_inc
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			{s_int0, s_int1, s_t0, s_t1, s_t2, s_t2ex} <= 6'b111111;
		end else if (ev_samp) begin
			{s_int0, s_int1, s_t0, s_t1, s_t2, s_t2ex} <= {pin_int0, pin_int1, pin_t0, pin_t1, pin_t2, pin_t2ex};
		end
	end
	wire fall_int0 = ev_samp && s_int0 && !pin_int0;
	wire fall_int1 = ev_samp && s_int1 && !pin_int1;
	wire fall_t2ex = ev_samp && s_t2ex && !pin_t2ex;

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			t0_edge <= 1'b0; t1_edge <= 1'b0; t2_edge <= 1'b0;
		end else begin
			if (ev_samp && s_t0 && !pin_t0) t0_edge <= 1'b1; else if (ev_inc) t0_edge <= 1'b0;
			if (ev_samp && s_t1 && !pin_t1) t1_edge <= 1'b1; else if (ev_inc) t1_edge <= 1'b0;
			if (ev_samp && s_t2 && !pin_t2) t2_edge <= 1'b1; else if (ev_inc) t2_edge <= 1'b0;
		end
	end

	// ---------------------------------------------------------- timer 0/1
	wire [1:0] m0 = tmod[1:0];
	wire [1:0] m1 = tmod[5:4];
	wire tr0 = tcon[4];
	wire tr1 = tcon[6];
	wire run0 = tr0 && (!tmod[3] || pin_int0);
	wire run1 = tr1 && (!tmod[7] || pin_int1);
	wire cnt0 = ev_inc && run0 && (tmod[2] ? t0_edge : 1'b1);
	// In mode 3 TH0 is a plain timer gated by TR1 and owns TF1.
	wire cnt0h = ev_inc && (m0 == 2'd3) && tr1;
	// Timer 1 in mode 3 holds.  With Timer 0 in mode 3 it runs without TR1.
	wire run1_eff = (m0 == 2'd3) ? (!tmod[7] || pin_int1) : run1;
	wire cnt1 = ev_inc && (m1 != 2'd3) && run1_eff && (tmod[6] ? t1_edge : 1'b1);

	logic [7:0] tl0_d, th0_d, tl1_d, th1_d;
	logic ovf0, ovf0h, ovf1;
	always_comb begin
		tl0_d = tl0; th0_d = th0; ovf0 = 1'b0; ovf0h = 1'b0;
		if (cnt0) begin
			unique case (m0)
				2'd0: begin
					tl0_d[4:0] = tl0[4:0] + 5'd1;
					if (tl0[4:0] == 5'h1F) begin
						th0_d = th0 + 8'd1;
						ovf0 = (th0 == 8'hFF);
					end
				end
				2'd1: begin
					{th0_d, tl0_d} = {th0, tl0} + 16'd1;
					ovf0 = ({th0, tl0} == 16'hFFFF);
				end
				2'd2: begin
					tl0_d = (tl0 == 8'hFF) ? th0 : tl0 + 8'd1;
					ovf0 = (tl0 == 8'hFF);
				end
				default: begin
					tl0_d = tl0 + 8'd1;
					ovf0 = (tl0 == 8'hFF);
				end
			endcase
		end
		if (cnt0h) begin
			th0_d = th0 + 8'd1;
			ovf0h = (th0 == 8'hFF);
		end
	end

	always_comb begin
		tl1_d = tl1; th1_d = th1; ovf1 = 1'b0;
		if (cnt1) begin
			unique case (m1)
				2'd0: begin
					tl1_d[4:0] = tl1[4:0] + 5'd1;
					if (tl1[4:0] == 5'h1F) begin
						th1_d = th1 + 8'd1;
						ovf1 = (th1 == 8'hFF);
					end
				end
				2'd1: begin
					{th1_d, tl1_d} = {th1, tl1} + 16'd1;
					ovf1 = ({th1, tl1} == 16'hFFFF);
				end
				2'd2: begin
					tl1_d = (tl1 == 8'hFF) ? th1 : tl1 + 8'd1;
					ovf1 = (tl1 == 8'hFF);
				end
				default: ;
			endcase
		end
	end
	assign t1_ovf = ovf1;

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			tl0 <= 8'h00; th0 <= 8'h00; tl1 <= 8'h00; th1 <= 8'h00; tmod <= 8'h00;
		end else begin
			tl0 <= wr_tl0 ? mrg(tl0, sfr_wdata, sfr_wmask) : tl0_d;
			th0 <= wr_th0 ? mrg(th0, sfr_wdata, sfr_wmask) : th0_d;
			tl1 <= wr_tl1 ? mrg(tl1, sfr_wdata, sfr_wmask) : tl1_d;
			th1 <= wr_th1 ? mrg(th1, sfr_wdata, sfr_wmask) : th1_d;
			if (wr_tmod) tmod <= mrg(tmod, sfr_wdata, sfr_wmask);
		end
	end

	// TCON: TF1 TR1 TF0 TR0 IE1 IT1 IE0 IT0
	logic [7:0] tcon_hw;
	always_comb begin
		tcon_hw = tcon;
		if (ovf0) tcon_hw[5] = 1'b1;
		else if (ack_tf0) tcon_hw[5] = 1'b0;
		if ((m0 == 2'd3) ? ovf0h : ovf1) tcon_hw[7] = 1'b1;
		else if (ack_tf1) tcon_hw[7] = 1'b0;
		// external interrupts: level mode follows the sampled pin
		if (tcon[0]) begin
			if (fall_int0) tcon_hw[1] = 1'b1;
			else if (ack_ie0) tcon_hw[1] = 1'b0;
		end else if (ev_samp) begin
			tcon_hw[1] = !pin_int0;
		end
		if (tcon[2]) begin
			if (fall_int1) tcon_hw[3] = 1'b1;
			else if (ack_ie1) tcon_hw[3] = 1'b0;
		end else if (ev_samp) begin
			tcon_hw[3] = !pin_int1;
		end
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) tcon <= 8'h00;
		else if (wr_tcon) tcon <= mrg(tcon_hw, sfr_wdata, sfr_wmask);
		else tcon <= tcon_hw;
	end

	assign ie0 = tcon[1];
	assign tf0 = tcon[5];
	assign ie1 = tcon[3];
	assign tf1 = tcon[7];

	// ------------------------------------------------------------- timer 2
	// T2CON: TF2 EXF2 RCLK TCLK EXEN2 TR2 C/T2 CP/RL2
	wire t2_baud = t2con[5] || t2con[4];
	// Justification: (reg-a) fosc/2 prescaler for baud-generator mode
	logic t2_half;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) t2_half <= 1'b0;
		else if (osc_ce) t2_half <= !t2_half;
	end
	wire cnt2 = HAS_T2 && t2con[2] && (t2con[1] ? (ev_inc && t2_edge)
	                                            : (t2_baud ? (osc_ce && t2_half) : ev_inc));
	wire ovf2 = cnt2 && {th2, tl2} == 16'hFFFF;
	wire exen_ev = HAS_T2 && t2con[3] && fall_t2ex;
	assign t2_ovf = ovf2 && t2_baud;
	assign t2_rclk = HAS_T2 && t2con[5];
	assign t2_tclk = HAS_T2 && t2con[4];

	logic [15:0] t2_d;
	logic [7:0] t2con_hw;
	logic [15:0] rcap_d;
	always_comb begin
		t2_d = {th2, tl2};
		rcap_d = {rcap2h, rcap2l};
		t2con_hw = t2con;
		if (cnt2) t2_d = ovf2 ? ((t2_baud || !t2con[0]) ? {rcap2h, rcap2l} : 16'h0000) : {th2, tl2} + 16'd1;
		if (ovf2 && !t2_baud) t2con_hw[7] = 1'b1;
		if (exen_ev) begin
			t2con_hw[6] = 1'b1;
			if (!t2_baud) begin
				if (t2con[0]) rcap_d = {th2, tl2};
				else t2_d = {rcap2h, rcap2l};
			end
		end
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			t2con <= 8'h00; t2mod <= 8'h00; rcap2l <= 8'h00; rcap2h <= 8'h00; tl2 <= 8'h00; th2 <= 8'h00;
		end else if (HAS_T2) begin
			t2con  <= wr_t2con ? mrg(t2con_hw, sfr_wdata, sfr_wmask) : t2con_hw;
			if (wr_t2mod) t2mod <= mrg(t2mod, sfr_wdata, sfr_wmask);
			rcap2l <= wr_rc2l ? mrg(rcap2l, sfr_wdata, sfr_wmask) : rcap_d[7:0];
			rcap2h <= wr_rc2h ? mrg(rcap2h, sfr_wdata, sfr_wmask) : rcap_d[15:8];
			tl2    <= wr_tl2  ? mrg(tl2, sfr_wdata, sfr_wmask) : t2_d[7:0];
			th2    <= wr_th2  ? mrg(th2, sfr_wdata, sfr_wmask) : t2_d[15:8];
		end
	end
	assign tf2_or_exf2 = HAS_T2 && (t2con[7] || t2con[6]);

	// ------------------------------------------------------------ readback
	always_comb begin
		sfr_hit = 1'b1;
		unique case (sfr_raddr)
			A_TCON: sfr_rdata = tcon;
			A_TMOD: sfr_rdata = tmod;
			A_TL0:  sfr_rdata = tl0;
			A_TH0:  sfr_rdata = th0;
			A_TL1:  sfr_rdata = tl1;
			A_TH1:  sfr_rdata = th1;
			default: begin sfr_rdata = 8'h00; sfr_hit = 1'b0; end
		endcase
		if (HAS_T2) begin
			unique case (sfr_raddr)
				A_T2CON:  begin sfr_rdata = t2con;  sfr_hit = 1'b1; end
				A_T2MOD:  begin sfr_rdata = t2mod;  sfr_hit = 1'b1; end
				A_RCAP2L: begin sfr_rdata = rcap2l; sfr_hit = 1'b1; end
				A_RCAP2H: begin sfr_rdata = rcap2h; sfr_hit = 1'b1; end
				A_TL2:    begin sfr_rdata = tl2;    sfr_hit = 1'b1; end
				A_TH2:    begin sfr_rdata = th2;    sfr_hit = 1'b1; end
				default: ;
			endcase
		end
	end

endmodule
