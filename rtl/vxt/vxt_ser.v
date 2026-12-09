//============================================================================
//  vxt_ser.v - a fixed-rate asynchronous serial port for the devices on the
//  QSC's keyboard and mouse lines: 8 data bits, optional odd parity, one
//  stop bit. CLKS clocks per bit.
//
//  The receiver samples each bit in its middle and drops characters with a
//  bad stop bit; the parity bit is not checked.
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_ser #(
	parameter CLKS = 10417,
	parameter ODD  = 0             // 1: odd parity bit after the data
) (
	input  wire       clk,
	input  wire       rst,

	input  wire [7:0] tx_data,
	input  wire       tx_start,    // ignored while tx_busy
	output wire       tx_busy,
	output reg        txd,

	input  wire       rxd,
	output reg  [7:0] rx_data,
	output reg        rx_valid     // one clock per character
);

	localparam NBITS = ODD ? 11 : 10;   // start, 8 data, parity, stop

	// ------------------------------------------------------------ transmit
	reg [15:0] t_cnt;
	reg  [3:0] t_bit;
	reg [10:0] t_sh;
	reg        t_on;
	initial begin t_on = 1'b0; txd = 1'b1; t_cnt = 16'd0; t_bit = 4'd0; t_sh = 11'h7FF; end
	assign tx_busy = t_on;

	always @(posedge clk)
		if (rst) begin
			t_on <= 1'b0;
			txd  <= 1'b1;
		end else if (!t_on) begin
			txd <= 1'b1;
			if (tx_start) begin
				t_on  <= 1'b1;
				t_cnt <= 16'd0;
				t_bit <= 4'd0;
				t_sh  <= ODD ? {1'b1, ~^tx_data, tx_data, 1'b0}
				             : {2'b11, tx_data, 1'b0};
			end
		end else begin
			txd <= t_sh[0];
			if ({16'd0, t_cnt} == CLKS - 1) begin
				t_cnt <= 16'd0;
				t_sh  <= {1'b1, t_sh[10:1]};
				if (t_bit == NBITS - 1)
					t_on <= 1'b0;
				t_bit <= t_bit + 4'd1;
			end else
				t_cnt <= t_cnt + 16'd1;
		end

	// ------------------------------------------------------------- receive
	reg  [1:0] r_sync;
	reg [15:0] r_cnt;
	reg  [3:0] r_bit;
	reg  [8:0] r_sh;
	reg        r_on;
	initial begin r_sync = 2'b11; r_on = 1'b0; rx_valid = 1'b0; r_cnt = 16'd0; r_bit = 4'd0; end
	wire r_in = r_sync[1];

	always @(posedge clk) begin
		r_sync   <= {r_sync[0], rxd};
		rx_valid <= 1'b0;
		if (rst)
			r_on <= 1'b0;
		else if (!r_on) begin
			if (!r_in) begin
				r_on  <= 1'b1;
				r_cnt <= 16'd0;
				r_bit <= 4'd0;
			end
		end else if ({16'd0, r_cnt} == (r_bit == 4'd0 ? CLKS / 2 - 1 : CLKS - 1)) begin
			r_cnt <= 16'd0;
			r_bit <= r_bit + 4'd1;
			if (r_bit == 4'd0) begin
				if (r_in)               // a glitch, not a start bit
					r_on <= 1'b0;
			end else if (r_bit == NBITS - 1) begin
				r_on <= 1'b0;
				if (r_in) begin
					rx_data  <= ODD ? r_sh[7:0] : r_sh[8:1];
					rx_valid <= 1'b1;
				end
			end else
				r_sh <= {r_in, r_sh[8:1]};
		end else
			r_cnt <= r_cnt + 16'd1;
	end

endmodule

`default_nettype wire
