// MCS-51 serial port: SCON, SBUF, modes 0-3.
//
// Modes 1 and 3 take their 16x clock from Timer 1 overflows (halved unless
// PCON.SMOD) or, on the 8052, Timer 2 overflows (RCLK/TCLK).  Mode 2 runs at
// fosc/64 (fosc/32 with SMOD).  Mode 0 shifts one bit per machine cycle.
//
// Transmit: a free-running divide-by-16 counter; a byte written to SBUF
// starts at the next rollover and each later rollover shifts a bit.  TI is
// set as the stop bit starts (as the 9th data bit ends in modes 2/3 the stop
// bit follows it).  Receive: RXD is sampled at the 16x rate; a 1-to-0 change
// restarts the receive counter, and each bit is the majority of samples
// 7, 8 and 9.  A start bit that samples high is a false start.
`default_nettype none

module mcs51_uart (
	input  logic       clk,
	input  logic       ce,            // registers step only when ce is high
	input  logic       rst_n,
	input  logic       osc_ce,   // must be high only on cycles where ce is high, or ticks are lost
	input  logic       ev_mc,      // once per machine cycle
	input  logic       smod,
	input  logic       t1_ovf,
	input  logic       t2_ovf,
	input  logic       t2_rclk,
	input  logic       t2_tclk,

	input  logic       sfr_we,
	input  logic [7:0] sfr_waddr,
	input  logic [7:0] sfr_wdata,
	input  logic [7:0] sfr_wmask,
	input  logic [7:0] sfr_raddr,
	output logic [7:0] sfr_rdata,
	output logic       sfr_hit,

	input  logic       rxd_i,
	output logic       txd_o,      // P3.1 alternate output
	output logic       rxd_o,      // P3.0 alternate output (mode 0 data)
	output logic       ri,
	output logic       ti
);

	localparam logic [7:0] A_SCON = 8'h98, A_SBUF = 8'h99;

	logic [7:0] scon, sbuf_rx;
	wire [1:0] mode = scon[7:6];
	wire sm2 = scon[5];
	wire ren = scon[4];
	wire tb8 = scon[3];

	wire wr_scon = sfr_we && sfr_waddr == A_SCON;
	wire wr_sbuf = sfr_we && sfr_waddr == A_SBUF;

	// ------------------------------------------------------- 16x clocks
	// Justification: (reg-a) T1 overflow halver and mode-2 prescaler
	logic t1_half;
	logic [1:0] m2_pre;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) t1_half <= 1'b0;
		else if (t1_ovf) t1_half <= !t1_half;
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) m2_pre <= 2'd0;
		else if (osc_ce) m2_pre <= m2_pre + 2'd1;
	end
	wire t1_tick = t1_ovf && (smod || t1_half);
	wire m2_tick = osc_ce && (smod ? m2_pre[0] : m2_pre == 2'd3);
	wire tick_tx = (mode == 2'd2) ? m2_tick : (t2_tclk ? t2_ovf : t1_tick);
	wire tick_rx = (mode == 2'd2) ? m2_tick : (t2_rclk ? t2_ovf : t1_tick);

	// ------------------------------------------------------------- transmit
	// Justification: (reg-a) free-running /16, shift register, bit count
	logic [3:0] tx_div;
	logic       tx_pend, tx_busy;
	logic [9:0] tx_sh;          // bits still to send, LSB first
	logic [3:0] tx_cnt;         // bits remaining including stop
	logic       txd_q;
	logic       ti_set;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) tx_div <= 4'd0;
		else if (tick_tx) tx_div <= tx_div + 4'd1;
	end
	wire tx_roll = tick_tx && tx_div == 4'd15;

	// mode 0: one bit per machine cycle
	logic [7:0] m0_sh;
	logic [3:0] m0_cnt;
	logic       m0_tx, m0_rx;

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			tx_pend <= 1'b0; tx_busy <= 1'b0; tx_sh <= 10'h3FF; tx_cnt <= 4'd0; txd_q <= 1'b1;
		end else begin
			if (wr_sbuf && mode != 2'd0) begin
				tx_pend <= 1'b1;
				// start, 8 data, (TB8 in modes 2/3), stop
				tx_sh <= (mode == 2'd1) ? {1'b1, sfr_wdata, 1'b0} : {tb8, sfr_wdata, 1'b0};
			end else if (tx_roll) begin
				if (tx_pend) begin
					tx_pend <= 1'b0;
					tx_busy <= 1'b1;
					txd_q <= tx_sh[0];
					tx_sh <= {1'b1, tx_sh[9:1]};
					tx_cnt <= (mode == 2'd1) ? 4'd9 : 4'd10;
				end else if (tx_busy) begin
					if (tx_cnt == 4'd0) begin
						tx_busy <= 1'b0;
						txd_q <= 1'b1;
					end else begin
						txd_q <= tx_sh[0];
						tx_sh <= {1'b1, tx_sh[9:1]};
						tx_cnt <= tx_cnt - 4'd1;
					end
				end
			end
		end
	end
	// TI as the stop bit goes out: the rollover that shifts the last data bit
	// (tx_cnt == 1 before it) moves the stop bit onto the line.
	assign ti_set = (tx_roll && tx_busy && tx_cnt == 4'd1) || (m0_tx && ev_mc && m0_cnt == 4'd1);

	// -------------------------------------------------------------- receive
	logic [3:0] rx_div;
	logic       rx_busy;
	logic [3:0] rx_bit;         // 0 = start, 1..8 data, 9 = (TB8 or stop), 10 = stop
	logic [8:0] rx_sh;
	logic [2:0] rx_smp;
	logic       rxd_prev;
	logic       ri_set;
	logic [7:0] rx_data;
	logic       rb8_d;
	wire  maj = (rx_smp[0] & rx_smp[1]) | (rx_smp[0] & rx_smp[2]) | (rx_smp[1] & rx_smp[2]);
	wire [3:0] rx_last = (mode == 2'd1) ? 4'd9 : 4'd10;

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			rx_div <= 4'd0; rx_busy <= 1'b0; rx_bit <= 4'd0; rx_sh <= 9'h000; rx_smp <= 3'b111;
			rxd_prev <= 1'b1; ri_set <= 1'b0; rx_data <= 8'h00; rb8_d <= 1'b0;
		end else begin
			ri_set <= 1'b0;
			if (mode == 2'd0) begin
				rx_busy <= 1'b0;
			end else if (tick_rx) begin
				rxd_prev <= rxd_i;
				if (!rx_busy) begin
					if (ren && rxd_prev && !rxd_i) begin
						rx_busy <= 1'b1;
						rx_div <= 4'd1;
						rx_bit <= 4'd0;
					end
				end else begin
					rx_div <= rx_div + 4'd1;
					if (rx_div == 4'd7 || rx_div == 4'd8 || rx_div == 4'd9)
						rx_smp <= {rxd_i, rx_smp[2:1]};
					if (rx_div == 4'd10) begin
						if (rx_bit == 4'd0) begin
							if (maj) rx_busy <= 1'b0;   // false start
							else rx_bit <= 4'd1;
						end else if (rx_bit == rx_last) begin
							rx_busy <= 1'b0;
							// mode 1: last bit is stop; modes 2/3: 9th bit then stop
							if (mode == 2'd1) begin
								if (!ri && (!sm2 || maj)) begin
									ri_set <= 1'b1;
									rx_data <= rx_sh[8:1];
									rb8_d <= maj;
								end
							end else begin
								if (!ri && (!sm2 || rx_sh[8])) begin
									ri_set <= 1'b1;
									rx_data <= rx_sh[7:0];
									rb8_d <= rx_sh[8];
								end
							end
						end else begin
							rx_sh <= {maj, rx_sh[8:1]};
							rx_bit <= rx_bit + 4'd1;
						end
					end
				end
			end
		end
	end

	// ------------------------------------------------------------- mode 0
	logic m0_clk;    // TXD shift clock
	logic m0_d;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			m0_sh <= 8'h00; m0_cnt <= 4'd0; m0_tx <= 1'b0; m0_rx <= 1'b0; m0_clk <= 1'b1; m0_d <= 1'b1;
		end else if (mode != 2'd0) begin
			m0_tx <= 1'b0; m0_rx <= 1'b0; m0_clk <= 1'b1; m0_d <= 1'b1;
		end else begin
			if (wr_sbuf) begin
				m0_sh <= sfr_wdata; m0_cnt <= 4'd8; m0_tx <= 1'b1; m0_rx <= 1'b0;
			end else if (!m0_tx && !m0_rx && ren && !ri) begin
				m0_cnt <= 4'd8; m0_rx <= 1'b1;
			end else if (ev_mc && (m0_tx || m0_rx)) begin
				if (m0_tx) begin
					m0_d <= m0_sh[0];
					m0_sh <= {1'b1, m0_sh[7:1]};
				end else begin
					m0_sh <= {rxd_i, m0_sh[7:1]};
				end
				m0_clk <= 1'b0;
				m0_cnt <= m0_cnt - 4'd1;
				if (m0_cnt == 4'd1) begin
					m0_tx <= 1'b0; m0_rx <= 1'b0;
				end
			end else begin
				m0_clk <= 1'b1;
			end
		end
	end
	wire m0_ri_set = m0_rx && ev_mc && m0_cnt == 4'd1;

	// SBUF (receive side) and SCON
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) sbuf_rx <= 8'h00;
		else if (ri_set) sbuf_rx <= rx_data;
		else if (m0_ri_set) sbuf_rx <= {rxd_i, m0_sh[7:1]};
	end

	logic [7:0] scon_hw;
	always_comb begin
		scon_hw = scon;
		if (ti_set) scon_hw[1] = 1'b1;
		if (ri_set || m0_ri_set) scon_hw[0] = 1'b1;
		if (ri_set) scon_hw[2] = rb8_d;
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) scon <= 8'h00;
		else if (wr_scon) scon <= (scon_hw & ~sfr_wmask) | (sfr_wdata & sfr_wmask);
		else scon <= scon_hw;
	end

	assign ri = scon[0];
	assign ti = scon[1];
	assign txd_o = (mode == 2'd0) ? m0_clk : txd_q;
	assign rxd_o = (mode == 2'd0) ? m0_d : 1'b1;

	always_comb begin
		sfr_hit = 1'b1;
		unique case (sfr_raddr)
			A_SCON: sfr_rdata = scon;
			A_SBUF: sfr_rdata = sbuf_rx;
			default: begin sfr_rdata = 8'h00; sfr_hit = 1'b0; end
		endcase
	end

endmodule
