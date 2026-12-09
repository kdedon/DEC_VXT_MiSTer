//============================================================================
//  vxt_dmouse.v - a VSXXX-AA mouse on a serial line (4800, 8 bits, odd
//  parity) fed by the MiSTer's PS/2 mouse packets (hps_io ps2_mouse).
//
//  Commands from the host:  T self-test, R incremental mode, D prompt
//  mode, P one report (prompt mode). Others are ignored.
//  Self-test report, ST_MS after T and after reset (4 bytes):
//    A0 (revision 0: the ROM's QDZ mouse test wants A0), 12 (mouse, location 1), 00 (no error), the buttons
//  Position report (3 bytes):
//    80 | X sign 10 (right) | Y sign 08 (up) | L 04 | M 02 | R 01,
//    |dx| (0-126), |dy| (0-126)
//  In incremental mode a report goes out when the line is free and the
//  mouse has moved or a button changed; motion beyond 126 is left for
//  the next report. The VXT kernel adds 1 to a magnitude in a signed byte,
//  so 127 would move the pointer backwards. A button that changes twice
//  between reports (a click shorter than a report) is sent as two reports.
//  The self-test leaves the mouse in prompt mode.
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_dmouse #(
	parameter CLK_HZ = 50000000,
	parameter BAUD   = 4800,
	parameter ST_MS  = 20
) (
	input  wire        clk,
	input  wire        rst,

	input  wire [24:0] ps2_mouse,   // [24] toggle, [23:16] dy, [15:8] dx, [7:0] status

	input  wire        rxd,         // from the host (QSC TxD)
	output wire        txd          // to the host (QSC RxD)
);

	// ------------------------------------------------------------ line
	wire [7:0] rx_data;
	wire       rx_valid, tx_busy;
	reg  [7:0] tx_data;
	reg        tx_start;

	vxt_ser #(.CLKS(CLK_HZ / BAUD), .ODD(1)) ser (
		.clk(clk), .rst(rst),
		.tx_data(tx_data), .tx_start(tx_start), .tx_busy(tx_busy), .txd(txd),
		.rxd(rxd), .rx_data(rx_data), .rx_valid(rx_valid)
	);

	// ------------------------------------------------------------ timing
	localparam integer MS_CLKS = CLK_HZ / 1000;
	reg [16:0] ms_div;
	reg        ms;
	initial begin ms_div = 17'd0; ms = 1'b0; end
	always @(posedge clk) begin
		ms <= 1'b0;
		if ({15'd0, ms_div} == MS_CLKS - 1) begin
			ms_div <= 17'd0;
			ms     <= 1'b1;
		end else
			ms_div <= ms_div + 17'd1;
	end

	// ------------------------------------------------------------ motion
	// accumulated motion, right and up positive
	reg  signed [11:0] ax, ay;
	reg          [2:0] btn, btn_sent;     // L M R
	reg          [2:0] chg;               // changed since the last report
	reg                m_tog;
	wire signed [11:0] pdx = {{4{ps2_mouse[4]}}, ps2_mouse[15:8]};
	wire signed [11:0] pdy = {{4{ps2_mouse[5]}}, ps2_mouse[23:16]};

	function signed [11:0] sat_add;
		input signed [11:0] a, b;
		reg   signed [12:0] s;
		begin
			s = a + b;
			sat_add = (s > 13'sd2047) ? 12'sd2047 : (s < -13'sd2047) ? -12'sd2047 : s[11:0];
		end
	endfunction

	// the next report's movement, at most 126 each way
	wire signed [11:0] rx_mv = (ax > 12'sd126) ? 12'sd126 : (ax < -12'sd126) ? -12'sd126 : ax;
	wire signed [11:0] ry_mv = (ay > 12'sd126) ? 12'sd126 : (ay < -12'sd126) ? -12'sd126 : ay;
	// each changed button's first change
	wire        [2:0]  btn_rep = btn_sent ^ chg;
	wire        [6:0]  mag_x = rx_mv[11] ? -rx_mv[6:0] : rx_mv[6:0];
	wire        [6:0]  mag_y = ry_mv[11] ? -ry_mv[6:0] : ry_mv[6:0];

	// ------------------------------------------------------------ state
	reg        incr;                // incremental mode
	reg        st_go, prompt;
	reg  [7:0] st_t;
	reg  [2:0] n;                   // bytes left of the report being sent
	reg  [7:0] b1, b2;

	wire tx_free = !tx_busy && !tx_start;
	wire rep_go  = n == 3'd0 && tx_free && !st_go &&
	              (prompt || incr && (ax != 12'sd0 || ay != 12'sd0 || chg != 3'd0));

	initial begin
		ax = 12'sd0; ay = 12'sd0; btn = 3'd0; btn_sent = 3'd0; chg = 3'd0; m_tog = 1'b0;
		incr = 1'b1; st_go = 1'b1; st_t = ST_MS - 1; prompt = 1'b0; n = 3'd0;
		tx_start = 1'b0;
	end

	always @(posedge clk) begin
		tx_start <= 1'b0;

		if (st_go && ms && st_t != 8'd0)
			st_t <= st_t - 8'd1;

		if (rx_valid)
			case (rx_data)
			8'h54: begin st_go <= 1'b1; st_t <= ST_MS - 1; end      // T
			8'h52: incr <= 1'b1;                                     // R
			8'h44: incr <= 1'b0;                                     // D
			8'h50: prompt <= 1'b1;                                   // P
			default: ;
			endcase

		// a report: start it, then its next bytes as the line frees
		if (n == 3'd0) begin
			if (st_go && st_t == 8'd0 && tx_free) begin
				st_go   <= 1'b0;
				incr    <= 1'b0;
				n       <= 3'd3;
				tx_data <= 8'hA0;
				tx_start <= 1'b1;
				b1 <= 8'h12;
				b2 <= 8'h00;
			end else if (rep_go) begin
				prompt   <= 1'b0;
				n        <= 3'd2;
				tx_data  <= {3'b100, !rx_mv[11], !ry_mv[11], btn_rep};
				tx_start <= 1'b1;
				b1       <= {1'b0, mag_x};
				b2       <= {1'b0, mag_y};
				btn_sent <= btn_rep;
			end
		end else if (tx_free) begin
			n        <= n - 3'd1;
			tx_start <= 1'b1;
			tx_data  <= b1;
			b1       <= b2;
			b2       <= {5'd0, btn};
		end

		// motion in, less what a report just took
		m_tog <= ps2_mouse[24];
		begin : acc
			reg signed [11:0] tx_x, tx_y;
			reg        [2:0]  bn;
			tx_x = 12'sd0; tx_y = 12'sd0;
			bn = (ps2_mouse[24] != m_tog) ? {ps2_mouse[0], ps2_mouse[2], ps2_mouse[1]} : btn;
			chg <= rep_go ? bn ^ btn_rep : chg | (bn ^ btn);
			if (rep_go) begin
				tx_x = rx_mv;
				tx_y = ry_mv;
			end
			if (ps2_mouse[24] != m_tog) begin
				ax  <= sat_add(ax - tx_x, pdx);
				ay  <= sat_add(ay - tx_y, pdy);
				btn <= bn;
			end else begin
				ax <= ax - tx_x;
				ay <= ay - tx_y;
			end
		end

		if (rst) begin
			ax <= 12'sd0; ay <= 12'sd0; btn <= 3'd0; btn_sent <= 3'd0; chg <= 3'd0;
			incr <= 1'b1; st_go <= 1'b1; st_t <= ST_MS - 1; prompt <= 1'b0;
			n <= 3'd0; tx_start <= 1'b0;
		end
	end

endmodule

`default_nettype wire
