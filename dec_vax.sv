//============================================================================
//
//  VXT 2000 (r-vax) for MiSTer - emu top level.
//
//  r-vax VAX CPU (c) 2021 Anders Magnusson, BSD 2-Clause.
//  MiSTer glue based on Template_MiSTer.
//
//  This program is free software; you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation; either version 2 of the License, or (at your option)
//  any later version.
//
//  This program is distributed in the hope that it will be useful, but WITHOUT
//  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
//  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
//  more details.
//
//  You should have received a copy of the GNU General Public License along
//  with this program; if not, write to the Free Software Foundation, Inc.,
//  51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
//
//============================================================================

module emu
(
	`include "sys/emu_ports.vh"
);

///////// Default values for ports not used in this core /////////

assign ADC_BUS  = 'Z;
assign USER_OUT = '1;
assign {UART_RTS, UART_DTR} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;

assign VGA_SL = 0;
assign VGA_F1 = 0;
assign VGA_SCALER  = 0;
assign VGA_DISABLE = 0;
assign HDMI_FREEZE = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;

assign AUDIO_MIX = 0;

assign LED_POWER = 0;
assign BUTTONS = 0;

//////////////////////////////////////////////////////////////////

wire [1:0] ar = status[122:121];

// Square pixels: the original aspect is the active width:height.
wire [11:0] arx_orig = (status[5:4] == 2'd1) ? 12'd5 : (status[5:4] == 2'd2) ? 12'd32 : 12'd4;
wire [11:0] ary_orig = (status[5:4] == 2'd1) ? 12'd4 : (status[5:4] == 2'd2) ? 12'd27 : 12'd3;

// Status bits
//  0       reset
//  3:1     memory: 18, 16, 12, 8, 4, 2, 6, 10 MB
//  5:4     display: 1024x768 (VX225), 1280x1024, 1024x864 (mono only)
//  7       power-up self-test: 0 = banner only, 1 = full (configuration <2>)
//  10:8    network interface (Main's Ethernet ring): off, eth0, eth1,
//          wlan0, tap0, macvlan
//  11      save the NVR image (trigger)
//  12      halt (trigger): the halt button, into the ROM console
//  15:14   scale: normal, V-integer, narrower/wider HV-integer
//  16      power-on SDRAM test (0 = on)
//  19:17   SDRAM read phase: 0 = calibrated, 1..4 = force phase 0..3
//  21:20   fault finding: 1 = cache off, 2 = translation buffer off, 3 = both
//  22      debug trace (instruction trace at 200F0000)
//  24:23   graphics: mono (built-in), SPX colour, SPX greyscale
//  26:25   SPX engine speed: 20 MHz (VXT), 25 MHz (LCSPX), full
//  27      NVR autosave
//  122:121 aspect ratio

`include "build_id.v"

// RELEASE 1: debug options hidden and forced off. 0: debug options live.
// SPX_GREY 1: SPX options greyed and forced off (mono-only build).
localparam [0:0] RELEASE  = 1'b1;
localparam [0:0] SPX_GREY = 1'b0;

localparam CONF_STR = {
	"VXT2000;NET;",
	"O[3:1],Memory,18 MB,16 MB,12 MB,8 MB,4 MB,2 MB,6 MB,10 MB;",
	"-;",
	"SC0,NVR,NVRAM;",
	"FS1,ROMBIN,Load ROM;",
	"D0F2,ROMBIN,Load SPX ROM;",
	"F3,ROMBIN,Load Keyboard ROM;",
	"O[10:8],Network interface,Off,eth0,eth1,wlan0,tap0,macvlan;",
	"-;",
	"P2,System;",
	"P2T[11],Save NVR;",
	"P2O[27],NVR autosave,Off,On;",
	"P2-;",
	"P2O[7],Self-test,Banner only,Full;",
	"H1P2-;",
	"H1P2O[16],Power-on SDRAM test,On,Off;",
	"H1P2O[19:17],SDRAM read phase,Calibrated,Force 0,Force 1,Force 2,Force 3;",
	"H1P2O[21:20],Fault finding,Off,Cache off,TB off,Both off;",
	"H1P2O[22],Debug trace,Off,On;",
	"P3,Serial ports;",
	"D2P3O[28],Serial port,UART,Network;",
	"D2P3O[30:29],Net lines,Raw,Raw+TCP,Dial-out,Answer;",
	"P4,Audio & Video;",
	"D0P4O[24:23],Graphics,Mono (built-in),SPX colour,SPX greyscale;",
	"D0P4O[26:25],SPX speed,20 MHz (VXT),25 MHz (LCSPX),Full;",
	"P4O[5:4],Display,1024x768,1280x1024,1024x864 (mono);",
	"P4-;",
	"P4O[122:121],Aspect ratio,Original,Full Screen,[ARC1],[ARC2];",
	"P4O[15:14],Scale,Normal,V-Integer,Narrower HV-Integer,Wider HV-Integer;",
	"P4O[31],Keyboard LEDs,Off,On;",
	"P1,BIOS;",
	"P1FC4,E35,Firmware Low (23-249E8);",
	"P1FC5,E36,Firmware High (23-250E8);",
	"T[12],HALT;",
	"HFR[0],Reset;",
	"hFR[0],Apply and reset;",
	"v,2;",
	"V,v",`BUILD_DATE
};

// O bits the guest reads only while the ROM starts: memory, display,
// self-test, graphics. A change shows "Apply and reset" until the next reset.
localparam [127:0] RESET_MASK = (128'h7 << 1) | (128'h3 << 4) | (128'h1 << 7) | (128'h3 << 23);

wire         forced_scandoubler;
wire   [1:0] buttons;
wire [127:0] status;
wire  [10:0] ps2_key;
wire  [24:0] ps2_mouse;

wire         ioctl_download;
wire  [15:0] ioctl_index;
wire         ioctl_wr;
wire  [26:0] ioctl_addr;
wire   [7:0] ioctl_dout;
wire         ioctl_wait;
wire  [15:0] sdram_sz;

wire  [31:0] nv_lba;
wire         nv_rd, nv_wr, nv_ack;
wire  [13:0] nv_buff_addr;
wire   [7:0] nv_buff_dout, nv_buff_din;
wire         nv_buff_wr;
wire         img_mounted;
wire         img_readonly;
wire  [63:0] img_size;
wire         vtnet_present;
wire         cpu_held;
wire   [3:0] kbd_leds;      // LK401 lights: Hold, Lock, Compose, Wait
wire         opt_pending;   // a reset-only option changed

hps_io #(.CONF_STR(CONF_STR), .VDNUM(1)) hps_io
(
	.clk_sys(clk_sys),
	.HPS_BUS(HPS_BUS),
	.EXT_BUS(),
	.gamma_bus(),

	.forced_scandoubler(forced_scandoubler),

	.buttons(buttons),
	.status(status),
	.direct_video(direct_video),
	.status_menumask({opt_pending, 12'd0, ~vtnet_present, RELEASE, SPX_GREY}),	// bit 0 greys D0, bit 1 hides H1, bit 2 greys D2, bit 15 picks the Reset row

	.ps2_key(ps2_key),
	.ps2_mouse(ps2_mouse),
	// LK401 Lock, Compose, Hold on the USB keyboard's Caps, Num, Scroll
	.ps2_kbd_led_use(3'b111),
	.ps2_kbd_led_status({kbd_leds[3], kbd_leds[1], kbd_leds[2]}),

	.ioctl_download(ioctl_download),
	.ioctl_index(ioctl_index),
	.ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr),
	.ioctl_dout(ioctl_dout),
	.ioctl_wait(ioctl_wait),

	.img_mounted(img_mounted),
	.img_readonly(img_readonly),
	.img_size(img_size),
	.sd_lba('{nv_lba}),
	.sd_blk_cnt('{6'd0}),
	.sd_rd(nv_rd),
	.sd_wr(nv_wr),
	.sd_ack(nv_ack),
	.sd_buff_addr(nv_buff_addr),
	.sd_buff_dout(nv_buff_dout),
	.sd_buff_din('{nv_buff_din}),
	.sd_buff_wr(nv_buff_wr),

	.sdram_sz(sdram_sz)
);

//////////////////////////////////////////////////////////////////

wire clk_sys;      // 50 MHz
wire pll_locked;

pll pll
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(clk_sys),
	.locked(pll_locked)
);

// scan-out pixel clock, per display mode: 1280x1024 130.8085 MHz (72.56 Hz)
// with direct video, else 95 MHz (65.7 Hz, short h blanking; the scaler's
// input fails timing above about 100 MHz), 1024x768 74.369664 MHz (72.00 Hz), 1024x864 mono
// 67.09248 MHz (60 Hz, from the monitor's 54 kHz / 60 Hz; no timing document)
wire clk_vid;
wire [1:0] pix_sel;
wire       direct_video;

vxt_pixclk #(
	.MC0({8'd9,  8'd5}),  .K0(32'd2147483648),
	.MC1({8'd10, 8'd4}),  .K1(32'd1995785403),
	.MC2({8'd10, 8'd7}),  .K2(32'd1768465497),
	.MC3({8'd10, 8'd8}),  .K3(32'd3155928225),
	.M0I(9), .C0I(5), .F0("95.000000 MHz"), .VCO0("475.000000 MHz"), .K0S("2147483648")
) pixclk (
	.clk_50 (CLK_50M),
	.sel    (pix_sel),
	.clk_pix(clk_vid),
	.locked ()
);

// power-up reset for the SDRAM controller: PLL lock plus a few cycles
reg [7:0] rst_cnt = 0;
reg       rst_mem = 1;
always @(posedge clk_sys) begin
	if (!pll_locked) begin
		rst_cnt <= 0;
		rst_mem <= 1;
	end else if (rst_cnt != 8'hFF) begin
		rst_cnt <= rst_cnt + 1'd1;
	end else
		rst_mem <= 0;
end

reg rst_sys = 1;
always @(posedge clk_sys)
	rst_sys <= RESET | status[0] | buttons[1];

// options are taken while the CPU is held in reset
osd_apply #(.MASK(RESET_MASK)) osd_apply (
	.clk(clk_sys), .take(cpu_held), .status(status), .pending(opt_pending)
);

// the OSD "trigger" bits arrive as a level that flips; make them pulses
reg hl_go = 0, hl_d = 0, sv_go = 0, sv_d = 0;
always @(posedge clk_sys) begin
	hl_d  <= status[12];
	hl_go <= status[12] & ~hl_d;
	sv_d  <= status[11];
	sv_go <= status[11] & ~sv_d;
end

///////////////////////   SDRAM   ///////////////////////////////

wire [15:0] sd_dq_o;
wire        sd_dq_oe;

assign SDRAM_DQ  = sd_dq_oe ? sd_dq_o : 16'hZZZZ;
assign SDRAM_CKE = 1'b1;

// SDRAM clock = inverted clk_sys, forwarded through a DDR output register
altddio_out
#(
	.extend_oe_disable("OFF"),
	.intended_device_family("Cyclone V"),
	.invert_output("OFF"),
	.lpm_hint("UNUSED"),
	.lpm_type("altddio_out"),
	.oe_reg("UNREGISTERED"),
	.power_up_high("OFF"),
	.width(1)
)
sdramclk_ddr
(
	.datain_h(1'b0),
	.datain_l(1'b1),
	.outclock(clk_sys),
	.dataout(SDRAM_CLK),
	.aclr(1'b0),
	.aset(1'b0),
	.oe(1'b1),
	.outclocken(1'b1),
	.sclr(1'b0),
	.sset(1'b0)
);

///////////////////////   VAX   ///////////////////////////////

wire        ce_pix, hs, vs, hblank, vblank;
wire  [7:0] vr, vg, vb;
wire [15:0] audio;
wire  [7:0] diag_leds;
wire        led;

assign DDRAM_CLK = clk_sys;

vax_system #(.CLK_HZ(50000000), .CON_BAUD(9600), .CACHEIDX(`CACHEIDX), .SPX_ROM_REQ(!SPX_GREY)) vax
(
	.clk            (clk_sys),
	.rst_mem        (rst_mem),
	.rst_sys        (rst_sys),

	.ioctl_download (ioctl_download),
	.ioctl_index    (ioctl_index),
	.ioctl_wr       (ioctl_wr),
	.ioctl_addr     (ioctl_addr),
	.ioctl_dout     (ioctl_dout),
	.ioctl_wait     (ioctl_wait),

	.mem_opt        (status[3:1]),
	.disp_opt       (status[5:4]),
	.gfx_opt        (SPX_GREY ? 2'd0 : status[24:23]),
	.spx_speed      (SPX_GREY ? 2'd0 : status[26:25]),
	.gfx_console    (1'b1),
	.direct_video   (direct_video),
	.full_test      (status[7]),
	.halt_osd       (hl_go),
	.nvr_save       (sv_go),
	.nvr_autosave   (status[27]),
	.net_iface      (status[10:8]),
	.vtnet_sel      (status[28]),
	.vtnet_mode     (status[30:29]),
	.vtnet_present  (vtnet_present),
	.cpu_held       (cpu_held),
	.kbd_es         (1'b0),
	.selftest_en    (RELEASE ? 1'b1 : ~status[16]),
	.rdphase_sel    (RELEASE ? 3'd0 : status[19:17]),
	.diag           (RELEASE ? 2'd0 : status[21:20]),
	.trace_en       (RELEASE ? 1'b0 : status[22]),
	.sdram_sz       (sdram_sz),

	.ps2_key        (ps2_key),
	.ps2_mouse      (ps2_mouse),
	.uart_rxd       (UART_RXD),
	.uart_txd       (UART_TXD),

	.sd_a           (SDRAM_A),
	.sd_ba          (SDRAM_BA),
	.sd_ncs         (SDRAM_nCS),
	.sd_nras        (SDRAM_nRAS),
	.sd_ncas        (SDRAM_nCAS),
	.sd_nwe         (SDRAM_nWE),
	.sd_dqml        (SDRAM_DQML),
	.sd_dqmh        (SDRAM_DQMH),
	.sd_dq_o        (sd_dq_o),
	.sd_dq_oe       (sd_dq_oe),
	.sd_dq_i        (SDRAM_DQ),

	.ddr_busy       (DDRAM_BUSY),
	.ddr_burstcnt   (DDRAM_BURSTCNT),
	.ddr_addr       (DDRAM_ADDR),
	.ddr_dout       (DDRAM_DOUT),
	.ddr_dout_ready (DDRAM_DOUT_READY),
	.ddr_rd         (DDRAM_RD),
	.ddr_din        (DDRAM_DIN),
	.ddr_be         (DDRAM_BE),
	.ddr_we         (DDRAM_WE),

	.nv_lba         (nv_lba),
	.nv_rd          (nv_rd),
	.nv_wr          (nv_wr),
	.nv_ack         (nv_ack),
	.nv_buff_addr   (nv_buff_addr[8:0]),
	.nv_buff_dout   (nv_buff_dout),
	.nv_buff_wr     (nv_buff_wr),
	.nv_buff_din    (nv_buff_din),
	.nv_mounted     (img_mounted),
	.nv_size        (img_size),
	.nv_readonly    (img_readonly),
	.osd_open       (OSD_STATUS),

	.clk_pix        (clk_vid),
	.pix_sel        (pix_sel),
	.ce_pix         (ce_pix),
	.hs             (hs),
	.vs             (vs),
	.hblank         (hblank),
	.vblank         (vblank),
	.r              (vr),
	.g              (vg),
	.b              (vb),

	.audio          (audio),
	.leds           (diag_leds),
	.kbd_leds       (kbd_leds),
	.led_user       (led)
);

assign CLK_VIDEO = clk_vid;
assign CE_PIXEL  = ce_pix;

// keyboard lights over the picture (OSD Keyboard LEDs)
reg  [4:0] ovl_s1, ovl_s2;
always @(posedge clk_vid) begin
	ovl_s1 <= {status[31], kbd_leds};
	ovl_s2 <= ovl_s1;
end
wire hblank_o, vblank_o;
lk_led_ovl kbd_ovl (
	.clk(clk_vid), .ce_pix(ce_pix), .en(ovl_s2[4]), .pc(1'b0), .leds(ovl_s2[3:0]),
	.r(vr), .g(vg), .b(vb), .hs(hs), .vs(vs), .hblank(hblank), .vblank(vblank),
	.r_o(VGA_R), .g_o(VGA_G), .b_o(VGA_B), .hs_o(VGA_HS), .vs_o(VGA_VS),
	.hblank_o(hblank_o), .vblank_o(vblank_o)
);
video_freak video_freak (
	.*,
	.VGA_DE_IN(~(hblank_o | vblank_o)),
	.ARX((!ar) ? arx_orig : (ar - 1'd1)),
	.ARY((!ar) ? ary_orig : 12'd0),
	.CROP_SIZE(12'd0),
	.CROP_OFF(5'd0),
	.SCALE({1'b0, status[15:14]})
);

assign AUDIO_S = 1;
assign AUDIO_L = audio;
assign AUDIO_R = audio;

// USER: a diagnostic LED lit (self-test running or failed);
// DISK: the CPU running
assign LED_USER = led;
assign LED_DISK = 0;

endmodule

// pending: a RESET_MASK bit differs from its value at the last take
module osd_apply #(parameter [127:0] MASK = 128'd0)
(
	input  wire         clk,
	input  wire         take,
	input  wire [127:0] status,
	output reg          pending
);

reg [127:0] applied = 128'd0;
always @(posedge clk) begin
	if (take) applied <= status & MASK;
	pending <= ~take & ((status & MASK) != applied);
end

endmodule
