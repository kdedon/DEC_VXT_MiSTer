// PS/2 key events (hps_io ps2_key) to the LK201 or (lk401) LK401 key matrix.
// ps2_key[10] toggles per event, [9] pressed, [8] E0 prefix, [7:0] code.
// Esc presses F11 (VT ESC key) or Ctrl+3 (esc_ctrl3).  fn_sel makes Right
// Ctrl (1) or Right Win (2) an Fn key instead of its usual LK key: Fn+F3, F4,
// F7-F10 press F13, F14, F17-F20.  Releasing an F key releases both its
// cells, so the order Fn and the F key come up in does not matter.  Opening
// the OSD releases every key.  On the LK201 the Win keys send nothing.
// Pause has no break code (hps_io gives E0 77 down only), so it taps Do.
// LK401: Alt is Compose and Win is Alt Function, both held like any key;
// changing lk401 releases every key.
`default_nettype none

module ps2_lk201 (
	input  logic         clk,
	input  logic         rst_n,
	input  logic [10:0]  ps2_key,
	input  logic         osd_open,
	input  logic         esc_ctrl3,
	input  logic [1:0]   fn_sel,
	input  logic         lk401,
	output logic [143:0] matrix
);
`include "ps2_lk201_tab.svh"

	logic tog_q;
	wire  ev = ps2_key[10] != tog_q;
	wire  dn = ps2_key[9];
	wire  esc = !ps2_key[8] && ps2_key[7:0] == 8'h76;
	wire [8:0] hit = lk401 ? ps2_cell401(ps2_key[8], ps2_key[7:0]) : ps2_cell(ps2_key[8], ps2_key[7:0]);
	wire [8:0] lay = ps2_key[8] ? 9'h000 : lk401 ? fn_cell401(ps2_key[7:0]) : fn_cell(ps2_key[7:0]);
	wire [7:0] cell_f11 = lk401 ? CELL401_F11 : CELL_F11;
	wire [7:0] cell_ctrl = lk401 ? CELL401_CTRL : CELL_CTRL;
	wire [7:0] cell_3 = lk401 ? CELL401_3 : CELL_3;
	wire [7:0] cell_do = lk401 ? CELL401_DO : CELL_DO;
	wire  fn_key = ps2_key[8] && ((fn_sel == 2'd1 && ps2_key[7:0] == 8'h14) ||
	                              (fn_sel == 2'd2 && ps2_key[7:0] == 8'h27));
	wire  pause = ps2_key[8] && ps2_key[7:0] == 8'h77;
	// Justification: (reg-a) lk401 last clock, to see it change.
	logic lk401_q;
	// Justification: (reg-a) Fn held.
	logic fn_q;
	// Justification: (reg-a) Tap length, 2^21 clocks (24 ms at 86.7 MHz).
	logic [20:0] tap_q;
	// Justification: (reg-a) Cell the running tap releases.
	logic [7:0]  tap_cell_q;

	always_ff @(posedge clk) begin
		if (!rst_n) begin
			tog_q <= 1'b0; lk401_q <= 1'b0; matrix <= '0; fn_q <= 1'b0; tap_q <= '0;
			tap_cell_q <= CELL_DO;
		end else begin
			tog_q <= ps2_key[10];
			lk401_q <= lk401;
			if (tap_q != '0) begin
				tap_q <= tap_q + 1'b1;
				if (&tap_q) matrix[tap_cell_q] <= 1'b0;
			end
			if (osd_open || lk401 != lk401_q) begin
				matrix <= '0; fn_q <= 1'b0; tap_q <= '0;
			end else if (ev) begin
				if (fn_key) begin
					fn_q <= dn;
				end else if (pause) begin
					if (dn) begin
						if (tap_q != '0) matrix[tap_cell_q] <= 1'b0;
						matrix[cell_do] <= 1'b1;
						tap_cell_q <= cell_do;
						tap_q <= 21'd1;
					end
				end else if (lay[8] && (!dn || fn_q)) begin
					matrix[lay[7:0]] <= dn;
					if (!dn) matrix[hit[7:0]] <= 1'b0;
				end else if (esc) begin
					if (esc_ctrl3) begin
						matrix[cell_ctrl] <= dn;
						matrix[cell_3] <= dn;
					end else begin
						matrix[cell_f11] <= dn;
					end
				end else if (hit[8]) begin
					matrix[hit[7:0]] <= dn;
				end
			end
		end
	end
endmodule
