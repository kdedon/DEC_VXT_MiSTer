//============================================================================
//  vxt_kbd401.v - the LK401 keyboard: its 8051 running the LK401 ROM
//  (lk201), keys from the MiSTer's PS/2 key events (ps2_lk201), serial
//  line 4800 8N1, and its beeper as audio.
//
//  The 4 KB ROM comes from an HPS download: boot2.rom (index 0x80) or the
//  OSD (index 3). The 8051 is held in reset until a ROM has been loaded,
//  and while one loads.
//
//  SPDX-License-Identifier: GPL-3.0-or-later
//============================================================================

`default_nettype none

module vxt_kbd401 #(
	parameter CLK_HZ = 50000000
) (
	input  wire        clk,
	input  wire        rst,
	input  wire        ioctl_download,
	input  wire [15:0] ioctl_index,
	input  wire        ioctl_wr,
	input  wire [26:0] ioctl_addr,
	input  wire  [7:0] ioctl_dout,
	input  wire [10:0] ps2_key,
	input  wire        osd_open,
	input  wire        rxd,
	output wire        txd,
	output wire  [3:0] leds,         // Wait, Compose, Lock, Hold
	output reg  [15:0] audio
);

	wire ld = ioctl_download && (ioctl_index[7:0] == 8'h80 || ioctl_index[5:0] == 6'd3);
	reg  rom_ok;
	initial rom_ok = 1'b0;
	always @(posedge clk)
		if (ld) rom_ok <= 1'b1;
	wire run_n = rom_ok && !ld && !rst;

	// XTAL 7.3728 MHz: INC / 2^24 of CLK_HZ
	localparam [24:0] INC = (64'd7372800 << 24) / CLK_HZ;
	reg  [23:0] nco;
	wire [24:0] sum = {1'b0, nco} + INC;
	initial nco = 24'd0;
	always @(posedge clk) nco <= sum[23:0];

	wire [143:0] matrix;
	wire   [3:0] beep;
	ps2_lk201 kmap (
		.clk(clk), .rst_n(run_n), .ps2_key(ps2_key), .osd_open(osd_open),
		.esc_ctrl3(1'b0), .fn_sel(2'd1), .lk401(1'b1), .matrix(matrix)
	);
	lk201 kbd (
		.clk(clk), .ce(1'b1), .rst_n(run_n), .osc_ce(sum[24]), .lk401(1'b1),
		.rom_we(ld && ioctl_wr && ioctl_addr[26:12] == 15'd0),
		.rom_addr(ioctl_addr[11:0]), .rom_data(ioctl_dout),
		.matrix(matrix), .rxd(rxd), .txd(txd), .leds(leds), .beep(beep)
	);

	// beeper: a 2 kHz square wave, volume 15 - beep; beep[3] set is silent. The loudest
	// is an eighth of full scale: a square wave sounds far louder than music
	localparam integer HALF = CLK_HZ / 4000;
	reg [15:0] cnt;
	reg        tone;
	wire [3:0] vol = 4'hF - beep;
	initial begin cnt = 16'd0; tone = 1'b0; audio = 16'd0; end
	always @(posedge clk) begin
		if (cnt == HALF - 1) begin cnt <= 16'd0; tone <= ~tone; end
		else cnt <= cnt + 16'd1;
		audio <= beep[3] ? 16'd0 : tone ? {4'd0, vol, 8'd0} : -{4'd0, vol, 8'd0};
	end

endmodule
