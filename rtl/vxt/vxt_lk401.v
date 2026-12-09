//============================================================================
//  vxt_lk401.v - an LK401 keyboard on a serial line (4800 8N1) fed by the
//  MiSTer's PS/2 key events (hps_io ps2_key, scan code set 2, US layout).
//
//  To the host:
//    power-up        01 00 00 00 (ID, hardware ID, no error, no key), PWR_MS
//                    after reset and after the power-up command FD
//    keys            the keycode on press; on release, in down/up mode, the
//                    keycode again while other down/up keys are held, B3
//                    (all up) for the last; B4 (metronome) while an
//                    autorepeat key is held: after 500 ms, 30 per second
//    command replies BA mode change and defaults, B7 locked (inhibit), B5 keys lost
//                    while inhibited (on resume), B8 test mode, ID_TYPE 00 to
//                    request ID, B6 for an unknown command
//
//  From the host: a command with bit 7 clear takes parameters up to one
//  with bit 7 set. Bit 0 clear: mode set, division bits 6:3 (1-14; 15 sets
//  the autorepeat rates and is only acknowledged), mode bits 2:1 (0 down
//  only, 1 autorepeat, 3 down/up). Bit 0 set: 11/13 LEDs off/on (param
//  bits 3:0), 99/1B keyclick off/on, B9/BB control-key click off/on,
//  9F click, A1/23 bell off/on, A7 bell, 89/8B inhibit/resume, C1 stop
//  this autorepeat, E1/E3 autorepeat off/on, D9 autorepeat keys to down
//  only, D3 defaults, E9 LK401 codes, AB ID, FD power-up, CB test mode
//  (80 leaves it).
//
//  Default divisions (keycode ranges) and modes: 1 BF-FF, 2 91-A5, 3 BC-BE,
//  7 6F-7A, 10 A6-A8, 11 A9-AA autorepeat; 4 8A-90, 5 56-62, 6 63-6E,
//  8 7B-7D, 9 7E-87 down only; 12 AB-AF, 13 B0-B2 down/up.
//
//  Key map: the main array by position (` = BF, Esc = F11, the 102nd key
//  = C9); F1-F12 = F1-F12; Print Screen = Help, Scroll Lock = Do; Insert,
//  Home, Page Up, Delete, End, Page Down = Insert Here, Find, Prev,
//  Remove, Select, Next; Num Lock / * - = PF1-PF4, keypad + = keypad -,
//  keypad Enter, digits and point as such; Ctrl = Ctrl, Caps Lock = Lock,
//  the GUI keys = Compose. With LK401 codes on, right Shift = AB, left
//  Alt = AC (Alt Function), right Alt = B2, right GUI = AD; else Shift = AE
//  and both Alts = Compose (B1).
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_lk401 #(
	parameter CLK_HZ = 50000000,
	parameter BAUD   = 4800,
	parameter PWR_MS = 10,
	parameter RPT_MS = 500,         // autorepeat delay
	parameter MET_MS = 33,          // metronome period
	parameter [7:0] ID_TYPE = 8'h01 // first byte of the reply to request ID
) (
	input  wire        clk,
	input  wire        rst,

	input  wire [10:0] ps2_key,     // [10] toggle, [9] pressed, [8] E0, [7:0] code

	input  wire        rxd,         // from the host (QSC TxD)
	output wire        txd,         // to the host (QSC RxD)

	output reg   [3:0] leds,        // 0 Wait, 1 Compose, 2 Lock, 3 Hold
	output reg         bell,        // one clock per bell
	output reg         click        // one clock per keyclick
);

	// ------------------------------------------------------------ line
	wire [7:0] rx_data;
	wire       rx_valid, tx_busy;
	reg  [7:0] tx_data;
	reg        tx_start;

	vxt_ser #(.CLKS(CLK_HZ / BAUD), .ODD(0)) ser (
		.clk(clk), .rst(rst),
		.tx_data(tx_data), .tx_start(tx_start), .tx_busy(tx_busy), .txd(txd),
		.rxd(rxd), .rx_data(rx_data), .rx_valid(rx_valid)
	);

	// output queue
	reg  [7:0] oq [0:15];
	reg  [3:0] oq_wp, oq_rp;
	reg        q_push;
	reg  [7:0] q_byte;
	initial begin oq_wp = 4'd0; oq_rp = 4'd0; tx_start = 1'b0; end
	always @(posedge clk) begin
		tx_start <= 1'b0;
		if (q_push && oq_wp + 4'd1 != oq_rp) begin
			oq[oq_wp] <= q_byte;
			oq_wp <= oq_wp + 4'd1;
		end
		if (oq_wp != oq_rp && !tx_busy && !tx_start) begin
			tx_data  <= oq[oq_rp];
			tx_start <= 1'b1;
			oq_rp    <= oq_rp + 4'd1;
		end
		if (rst) begin
			oq_wp <= 4'd0;
			oq_rp <= 4'd0;
		end
	end

	// ------------------------------------------------------------ key map
	reg lk401;                      // LK401 codes on

	function [7:0] lk_code;
		input       ext;
		input [7:0] sc;
		input       l4;
		begin
			lk_code = 8'h00;
			if (!ext)
				case (sc)
				8'h0E: lk_code = 8'hBF; 8'h16: lk_code = 8'hC0; 8'h1E: lk_code = 8'hC5;
				8'h26: lk_code = 8'hCB; 8'h25: lk_code = 8'hD0; 8'h2E: lk_code = 8'hD6;
				8'h36: lk_code = 8'hDB; 8'h3D: lk_code = 8'hE0; 8'h3E: lk_code = 8'hE5;
				8'h46: lk_code = 8'hEA; 8'h45: lk_code = 8'hEF; 8'h4E: lk_code = 8'hF9;
				8'h55: lk_code = 8'hF5; 8'h66: lk_code = 8'hBC; 8'h0D: lk_code = 8'hBE;
				8'h15: lk_code = 8'hC1; 8'h1D: lk_code = 8'hC6; 8'h24: lk_code = 8'hCC;
				8'h2D: lk_code = 8'hD1; 8'h2C: lk_code = 8'hD7; 8'h35: lk_code = 8'hDC;
				8'h3C: lk_code = 8'hE1; 8'h43: lk_code = 8'hE6; 8'h44: lk_code = 8'hEB;
				8'h4D: lk_code = 8'hF0; 8'h54: lk_code = 8'hFA; 8'h5B: lk_code = 8'hF6;
				8'h5A: lk_code = 8'hBD; 8'h1C: lk_code = 8'hC2; 8'h1B: lk_code = 8'hC7;
				8'h23: lk_code = 8'hCD; 8'h2B: lk_code = 8'hD2; 8'h34: lk_code = 8'hD8;
				8'h33: lk_code = 8'hDD; 8'h3B: lk_code = 8'hE2; 8'h42: lk_code = 8'hE7;
				8'h4B: lk_code = 8'hEC; 8'h4C: lk_code = 8'hF2; 8'h52: lk_code = 8'hFB;
				8'h5D: lk_code = 8'hF7; 8'h1A: lk_code = 8'hC3; 8'h22: lk_code = 8'hC8;
				8'h21: lk_code = 8'hCE; 8'h2A: lk_code = 8'hD3; 8'h32: lk_code = 8'hD9;
				8'h31: lk_code = 8'hDE; 8'h3A: lk_code = 8'hE3; 8'h41: lk_code = 8'hE8;
				8'h49: lk_code = 8'hED; 8'h4A: lk_code = 8'hF3; 8'h29: lk_code = 8'hD4;
				8'h61: lk_code = 8'hC9; 8'h76: lk_code = 8'h71;
				8'h05: lk_code = 8'h56; 8'h06: lk_code = 8'h57; 8'h04: lk_code = 8'h58;
				8'h0C: lk_code = 8'h59; 8'h03: lk_code = 8'h5A; 8'h0B: lk_code = 8'h64;
				8'h83: lk_code = 8'h65; 8'h0A: lk_code = 8'h66; 8'h01: lk_code = 8'h67;
				8'h09: lk_code = 8'h68; 8'h78: lk_code = 8'h71; 8'h07: lk_code = 8'h72;
				8'h7E: lk_code = 8'h7D;
				8'h77: lk_code = 8'hA1; 8'h7C: lk_code = 8'hA3; 8'h7B: lk_code = 8'hA4;
				8'h79: lk_code = 8'hA0;
				8'h70: lk_code = 8'h92; 8'h71: lk_code = 8'h94; 8'h69: lk_code = 8'h96;
				8'h72: lk_code = 8'h97; 8'h7A: lk_code = 8'h98; 8'h6B: lk_code = 8'h99;
				8'h73: lk_code = 8'h9A; 8'h74: lk_code = 8'h9B; 8'h6C: lk_code = 8'h9D;
				8'h75: lk_code = 8'h9E; 8'h7D: lk_code = 8'h9F;
				8'h12: lk_code = 8'hAE; 8'h59: lk_code = l4 ? 8'hAB : 8'hAE;
				8'h14: lk_code = 8'hAF; 8'h58: lk_code = 8'hB0;
				8'h11: lk_code = l4 ? 8'hAC : 8'hB1;
				default: lk_code = 8'h00;
				endcase
			else
				case (sc)
				8'h7C: lk_code = 8'h7C; 8'h2F: lk_code = 8'h7D;
				8'h70: lk_code = 8'h8B; 8'h6C: lk_code = 8'h8A; 8'h7D: lk_code = 8'h8E;
				8'h71: lk_code = 8'h8C; 8'h69: lk_code = 8'h8D; 8'h7A: lk_code = 8'h8F;
				8'h6B: lk_code = 8'hA7; 8'h74: lk_code = 8'hA8; 8'h72: lk_code = 8'hA9;
				8'h75: lk_code = 8'hAA;
				8'h4A: lk_code = 8'hA2; 8'h5A: lk_code = 8'h95;
				8'h14: lk_code = 8'hAF;
				8'h11: lk_code = l4 ? 8'hB2 : 8'hB1;
				8'h1F: lk_code = 8'hB1; 8'h27: lk_code = l4 ? 8'hAD : 8'hB1;
				default: lk_code = 8'h00;
				endcase
		end
	endfunction

	function [3:0] division;
		input [7:0] k;
		begin
			if      (k >= 8'hBF) division = 4'd1;
			else if (k >= 8'hBC) division = 4'd3;
			else if (k >= 8'hB0) division = 4'd13;
			else if (k >= 8'hAB) division = 4'd12;
			else if (k >= 8'hA9) division = 4'd11;
			else if (k >= 8'hA6) division = 4'd10;
			else if (k >= 8'h91) division = 4'd2;
			else if (k >= 8'h8A) division = 4'd4;
			else if (k >= 8'h7E) division = 4'd9;
			else if (k >= 8'h7B) division = 4'd8;
			else if (k >= 8'h6F) division = 4'd7;
			else if (k >= 8'h63) division = 4'd6;
			else                 division = 4'd5;
		end
	endfunction

	// division modes: 0 down, 1 autorepeat, 3 down/up
	// (division 14 first)
	localparam [29:0] MODES_DEF = {2'd0, 2'd3, 2'd3, 2'd1, 2'd1, 2'd0, 2'd0,
	                               2'd1, 2'd0, 2'd0, 2'd0, 2'd1, 2'd1, 2'd1, 2'd0};
	reg [29:0] modes;               // 2 bits per division 0-14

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

	// ------------------------------------------------------------ state
	// held keys: {held, down/up}
	reg  [1:0] hk [0:255];
	reg  [7:0] hk_a;
	reg  [1:0] hk_q, hk_d;
	reg        hk_we;
	always @(posedge clk) begin
		if (hk_we)
			hk[hk_a] <= hk_d;
		hk_q <= hk[hk_a];
	end

	localparam S_CLR = 3'd0, S_IDLE = 3'd1, S_LOOK = 3'd2, S_DEC = 3'd3,
	           S_PWR = 3'd4;

	reg  [2:0] st;
	reg  [8:0] ucnt;               // down/up keys held
	reg        k_tog, ev, ev_dn;
	reg  [7:0] ev_code;
	reg        inh, lost, testm, ar_en, bell_en, click_en;
	reg  [7:0] cmd;
	reg        in_par;
	reg  [7:0] rpt_code;
	reg        rpt_on, rpt_met;
	reg  [9:0] rpt_t;
	reg  [9:0] pwr_t;
	reg  [1:0] pwr_n;
	reg        pwr_go;
	reg        resp_v, id_req, clr_req;
	reg  [7:0] resp_b;

	initial begin
		st = S_CLR; hk_a = 8'd0; hk_we = 1'b0; ucnt = 9'd0; k_tog = 1'b0; ev = 1'b0;
		inh = 1'b0; lost = 1'b0; testm = 1'b0; ar_en = 1'b1; bell_en = 1'b1;
		click_en = 1'b1; in_par = 1'b0; rpt_on = 1'b0; rpt_met = 1'b0; rpt_t = 10'd0;
		pwr_t = 10'd0; pwr_n = 2'd0; pwr_go = 1'b1; lk401 = 1'b0; leds = 4'd0;
		bell = 1'b0; click = 1'b0; modes = MODES_DEF; cmd = 8'd0; q_push = 1'b0;
		resp_v = 1'b0; id_req = 1'b0; clr_req = 1'b0;
	end

	wire [7:0] kc   = lk_code(ps2_key[8], ps2_key[7:0], lk401);
	wire [3:0] cdiv = rx_data[6:3];

	always @(posedge clk) begin
		q_push <= 1'b0;
		hk_we  <= 1'b0;
		bell   <= 1'b0;
		click  <= 1'b0;

		// PS/2 events
		k_tog <= ps2_key[10];
		if (ps2_key[10] != k_tog && kc != 8'd0) begin
			ev      <= 1'b1;
			ev_dn   <= ps2_key[9];
			ev_code <= kc;
		end

		// autorepeat
		if (rpt_on && ms) begin
			if (rpt_t != 10'd0)
				rpt_t <= rpt_t - 10'd1;
			else begin
				rpt_t   <= MET_MS - 1;
				rpt_met <= 1'b1;
			end
		end

		// power-up report
		if (pwr_go && ms && pwr_t != 10'd0)
			pwr_t <= pwr_t - 10'd1;

		case (st)
		S_CLR: begin
			hk_we <= 1'b1;
			hk_d  <= 2'b00;
			if (hk_we)
				hk_a <= hk_a + 8'd1;
			if (hk_we && hk_a == 8'hFF) begin
				hk_we <= 1'b0;
				st    <= S_IDLE;
			end
		end
		S_IDLE:
			if (clr_req) begin
				clr_req <= 1'b0;
				hk_a    <= 8'd0;
				st      <= S_CLR;
			end else if (resp_v) begin
				resp_v <= 1'b0;
				q_push <= 1'b1;
				q_byte <= resp_b;
			end else if (id_req) begin
				id_req <= 1'b0;
				pwr_n  <= 2'd3;
				q_push <= 1'b1;
				q_byte <= ID_TYPE;
				st     <= S_PWR;
			end else if (pwr_go && pwr_t == 10'd0) begin
				pwr_go <= 1'b0;
				pwr_n  <= 2'd0;
				st     <= S_PWR;
			end else if (rpt_met) begin
				rpt_met <= 1'b0;
				if (!inh && !testm) begin
					q_push <= 1'b1;
					q_byte <= 8'hB4;
				end
			end else if (ev) begin
				ev   <= 1'b0;
				hk_a <= ev_code;
				st   <= S_LOOK;
			end
		S_LOOK:
			st <= S_DEC;
		S_DEC: begin
			st <= S_IDLE;
			if (ev_dn && !hk_q[1]) begin
				hk_we <= 1'b1;
				hk_d  <= {1'b1, modes[2 * division(hk_a) +: 2] == 2'd3};
				if (modes[2 * division(hk_a) +: 2] == 2'd3)
					ucnt <= ucnt + 9'd1;
				if (inh)
					lost <= 1'b1;
				else if (!testm) begin
					q_push <= 1'b1;
					q_byte <= hk_a;
					if (click_en)
						click <= 1'b1;
				end
				rpt_on  <= ar_en && modes[2 * division(hk_a) +: 2] == 2'd1;
				rpt_met <= 1'b0;
				rpt_t   <= RPT_MS - 1;
				rpt_code <= hk_a;
			end else if (!ev_dn && hk_q[1]) begin
				hk_we <= 1'b1;
				hk_d  <= 2'b00;
				if (hk_a == rpt_code) begin
					rpt_on  <= 1'b0;
					rpt_met <= 1'b0;
				end
				if (hk_q[0]) begin
					ucnt <= ucnt - 9'd1;
					if (inh)
						lost <= 1'b1;
					else if (!testm) begin
						q_push <= 1'b1;
						q_byte <= ucnt == 9'd1 ? 8'hB3 : hk_a;
					end
				end
			end
		end
		S_PWR: begin
			// 01 00 00 00 from pwr_n 0, the ID's second byte from 3
			q_push <= 1'b1;
			q_byte <= pwr_n == 2'd0 ? 8'h01 : 8'h00;
			pwr_n  <= pwr_n + 2'd1;
			if (pwr_n == 2'd3)
				st <= S_IDLE;
		end
		default: st <= S_IDLE;
		endcase

		// host commands
		if (rx_valid) begin
			if (!in_par)
				cmd <= rx_data;
			in_par <= !rx_data[7];
			if (in_par) begin
				// a parameter of cmd
				case (cmd)
				8'h11: leds     <= leds & ~rx_data[3:0];
				8'h13: leds     <= leds | rx_data[3:0];
				8'h1B: click_en <= 1'b1;
				8'h23: bell_en  <= 1'b1;
				default: ;
				endcase
			end
			if (rx_data[7]) begin
				// the command is complete: cmd, or rx_data without parameters
				if (in_par ? !cmd[0] : !rx_data[0]) begin
					// mode set
					if (testm && !in_par && rx_data == 8'h80)
						testm <= 1'b0;
					else if ((in_par ? cmd[6:3] : cdiv) == 4'd0) begin
						resp_v <= 1'b1;
						resp_b <= 8'hB6;
					end else begin
						if ((in_par ? cmd[6:3] : cdiv) != 4'd15)
							modes[2 * (in_par ? cmd[6:3] : cdiv) +: 2] <= in_par ? cmd[2:1] : rx_data[2:1];
						resp_v <= 1'b1;
						resp_b <= 8'hBA;
					end
				end else if (!in_par)
					case (rx_data)
					8'h99: click_en <= 1'b0;
					8'hB9, 8'hBB: ;
					8'h9F: click <= 1'b1;
					8'hA1: bell_en <= 1'b0;
					8'hA7: bell <= bell_en;
					8'h89: begin inh <= 1'b1; resp_v <= 1'b1; resp_b <= 8'hB7; end
					8'h8B: begin
						inh  <= 1'b0;
						lost <= 1'b0;
						if (lost) begin resp_v <= 1'b1; resp_b <= 8'hB5; end
					end
					8'hC1: begin rpt_on <= 1'b0; rpt_met <= 1'b0; end
					8'hE1: begin ar_en <= 1'b0; rpt_on <= 1'b0; rpt_met <= 1'b0; end
					8'hE3: ar_en <= 1'b1;
					8'hD9: begin : d9
						integer i;
						for (i = 0; i < 15; i = i + 1)
							if (modes[2 * i +: 2] == 2'd1)
								modes[2 * i +: 2] <= 2'd0;
						rpt_on <= 1'b0;
						rpt_met <= 1'b0;
					end
					8'hD3: begin
						resp_v   <= 1'b1;
						resp_b   <= 8'hBA;
						modes    <= MODES_DEF;
						ar_en    <= 1'b1;
						bell_en  <= 1'b1;
						click_en <= 1'b1;
					end
					8'hE9: begin lk401 <= 1'b1; resp_v <= 1'b1; resp_b <= 8'hBA; end
					8'hAB: id_req <= 1'b1;
					8'hFD: begin
						pwr_go <= 1'b1; pwr_t <= PWR_MS - 1; pwr_n <= 2'd0;
						leds <= 4'd0; modes <= MODES_DEF; ar_en <= 1'b1; inh <= 1'b0;
						lost <= 1'b0; testm <= 1'b0; lk401 <= 1'b0; bell_en <= 1'b1;
						click_en <= 1'b1; rpt_on <= 1'b0; rpt_met <= 1'b0; ucnt <= 9'd0;
						clr_req <= 1'b1; resp_v <= 1'b0; id_req <= 1'b0;
					end
					8'hCB: begin testm <= 1'b1; resp_v <= 1'b1; resp_b <= 8'hB8; end
					default: begin resp_v <= 1'b1; resp_b <= 8'hB6; end
					endcase
				else if (cmd == 8'h23 || cmd == 8'h1B || cmd == 8'h11 || cmd == 8'h13)
					;
				else begin
					resp_v <= 1'b1;
					resp_b <= 8'hB6;
				end
			end
		end

		if (rst) begin
			st <= S_CLR; hk_a <= 8'd0; ucnt <= 9'd0; ev <= 1'b0;
			resp_v <= 1'b0; id_req <= 1'b0; clr_req <= 1'b0;
			inh <= 1'b0; lost <= 1'b0; testm <= 1'b0; ar_en <= 1'b1;
			bell_en <= 1'b1; click_en <= 1'b1; in_par <= 1'b0;
			rpt_on <= 1'b0; rpt_met <= 1'b0; lk401 <= 1'b0; leds <= 4'd0;
			modes <= MODES_DEF; pwr_go <= 1'b1; pwr_t <= PWR_MS - 1; pwr_n <= 2'd0;
		end
	end

endmodule

`default_nettype wire
