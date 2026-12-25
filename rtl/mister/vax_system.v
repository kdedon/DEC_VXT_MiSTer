//============================================================================
//  vax_system.v - everything of the VXT 2000 core below the emu/hps_io layer.
//
//    vax_core     r-vax CPU (SOC personality), cache, SDRAM, VXT system
//                 logic (QSC, SGEC, NVR, mono frame buffer)
//    vax_selftest power-on SDRAM test and banner (owns memory, CPU in reset)
//    ROM loader   HPS download (boot.rom, or OSD "Load ROM") of the 256 KB
//                 boot ROM into the SDRAM; the CPU runs once one is loaded.
//                 boot1.rom (index 0x40) or OSD "Load SPX ROM" (index 2):
//                 the 128 KB SPX option ROM (16 bits a longword);
//                 boot2.rom (index 0x80) or OSD "Load Keyboard ROM" (index
//                 3): the 4 KB LK401 ROM; OSD index 4 / 5: the boot ROM's
//                 low / high word EPROM dump (128 KB each)
//    DDRAM        vxt_ddr_arb: the SPX frame buffer first, then netring,
//                 then vtnet
//    NVR image    hps_io block device 0: read when mounted, written by
//                 OSD "Save NVR"
//    console      QSC channel A <-> the MiSTer UART and, with a serial
//                 console, the USB keyboard (as ASCII), at CON_BAUD
//    vxt_kbd401   QSC channel C: an LK401, its 8051 running the LK401 ROM,
//                 keys from the USB keyboard; its beeper is the audio
//    vxt_dmouse   QSC channel D: the USB mouse as a VSXXX mouse
//    netring      SGEC line side <-> Main's Ethernet ring in DDRAM
//    vtnet        channel A <-> vt-netd's serial ring in DDRAM, in place
//                 of the MiSTer UART once vt-netd answers
//
//  Video: the terminal for a serial console, the mono frame buffer or the
//  SPX board for a graphics console.
//
//  Part of the MiSTer port of r-vax (VAX CPU in Verilog by Anders Magnusson).
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vax_system #(
	parameter CLK_HZ   = 50000000,
	parameter CON_BAUD = 9600,
	parameter CACHEIDX = 10,
	parameter SPX_ROM_REQ = 1       // the CPU waits for the SPX ROM too
) (
	input             clk,
	input             rst_mem,      // power-up reset (PLL not locked)
	input             rst_sys,      // user reset (OSD / button)

	// HPS download
	input             ioctl_download,
	input      [15:0] ioctl_index,
	input             ioctl_wr,
	input      [26:0] ioctl_addr,
	input       [7:0] ioctl_dout,
	output            ioctl_wait,

	// options
	input       [2:0] mem_opt,      // see the memory table below
	input       [1:0] disp_opt,     // 0 1024x768, 1 1280x1024, 2 1024x864
	input       [1:0] gfx_opt,      // 0 mono (built-in), 1 SPX colour, 2 SPX grey
	input       [1:0] spx_speed,    // SPX engine: 0 20 MHz (VXT), 1 25 MHz, 2 full
	input             gfx_console,
	input             direct_video,  // HDMI bypasses the scaler
	input             full_test,
	input             halt_osd,     // one clock pulse: external halt
	input             nvr_save,     // one clock pulse
	input             nvr_autosave, // also save 2 s after the last CPU write
	input       [2:0] net_iface,    // 0 off, else vxt_netring's iface
	input             vtnet_sel,    // serial port on vt-netd
	input       [1:0] vtnet_mode,   // 0 raw, 1 raw + TCP, 2 dial-out, 3 answer
	output            vtnet_present,
	input             kbd_es,
	input             selftest_en,
	input       [2:0] rdphase_sel,  // 0 = calibrated, 1..4 = force phase 0..3
	input       [1:0] diag,         // fault finding: <0> cache off, <1> TB off
	input             trace_en,     // instruction trace window (200F0000)
	input      [15:0] sdram_sz,

	input      [10:0] ps2_key,
	input      [24:0] ps2_mouse,
	input             uart_rxd,
	output            uart_txd,

	// SDRAM (split data bus)
	output     [12:0] sd_a,
	output      [1:0] sd_ba,
	output            sd_ncs,
	output            sd_nras,
	output            sd_ncas,
	output            sd_nwe,
	output            sd_dqml,
	output            sd_dqmh,
	output     [15:0] sd_dq_o,
	output            sd_dq_oe,
	input      [15:0] sd_dq_i,

	// DDRAM (SPX frame buffer, Ethernet ring)
	input             ddr_busy,
	output      [7:0] ddr_burstcnt,
	output     [28:0] ddr_addr,
	input      [63:0] ddr_dout,
	input             ddr_dout_ready,
	output            ddr_rd,
	output     [63:0] ddr_din,
	output      [7:0] ddr_be,
	output            ddr_we,

	// NVR image: hps_io block device 0
	output     [31:0] nv_lba,
	output            nv_rd,
	output            nv_wr,
	input             nv_ack,
	input       [8:0] nv_buff_addr,
	input       [7:0] nv_buff_dout,
	input             nv_buff_wr,
	output      [7:0] nv_buff_din,
	input             nv_mounted,
	input      [63:0] nv_size,
	input             nv_readonly,  // valid with nv_mounted
	input             osd_open,

	// video, on clk_pix; pix_sel picks its rate: 0 1280x1024 through the
	// scaler, 1 1280x1024 direct, 2 1024x768, 3 1024x864
	input             clk_pix,
	output      [1:0] pix_sel,
	output            ce_pix,
	output            hs,
	output            vs,
	output            hblank,
	output            vblank,
	output      [7:0] r,
	output      [7:0] g,
	output      [7:0] b,

	output     [15:0] audio,
	output      [7:0] leds,         // the diagnostic LEDs, 1 = lit
	output      [3:0] kbd_leds,     // LK401: Hold, Lock, Compose, Wait; 1 = lit
	output            led_user
);

	localparam [24:0] ROM_BA = 25'h1C00000;

	wire mem_ready;

	// ------------------------------------------------------------ memory
	// 4 MB base (2 MB with <0>), option board 2 MB (<3>), SIMM slots
	// S0-S2 (3 empty, 0 4 MB)
	reg       cfg_b0, cfg_b3;
	reg [5:0] simm;
	always @* begin
		cfg_b0 = 1'b0; cfg_b3 = 1'b0; simm = 6'h3F;
		case (mem_opt)
		3'd0: begin cfg_b3 = 1'b1; simm = 6'h00; end   // 18 MB
		3'd1: simm = 6'h00;                            // 16 MB
		3'd2: simm = 6'h30;                            // 12 MB
		3'd3: simm = 6'h3C;                            //  8 MB
		3'd4: ;                                        //  4 MB
		3'd5: cfg_b0 = 1'b1;                           //  2 MB
		3'd6: cfg_b3 = 1'b1;                           //  6 MB
		default: begin cfg_b3 = 1'b1; simm = 6'h3C; end // 10 MB
		endcase
	end

	// mono display: the ID the ROM reads at 200B0190 and the raster. The
	// ROM's 1024x864 table is ID 7's; ID 5's has 867 active lines.
	wire [3:0] mfb_id = (disp_opt == 2'd1) ? 4'd1 : (disp_opt == 2'd2) ? 4'd7 : 4'd3;

	// SPX: 1280x1024 or 1024x768 (monitor codes 0/3 and 2/6; which code of
	// each pair means greyscale is not known)
	wire       spx    = gfx_opt == 2'd1 || gfx_opt == 2'd2;
	wire       spx_grey = gfx_opt == 2'd2;
	wire       spx_hi = disp_opt == 2'd1;
	wire [2:0] spx_mon = spx_hi ? (spx_grey ? 3'd3 : 3'd0) : (spx_grey ? 3'd6 : 3'd2);
	wire [1:0] vmode  = (disp_opt == 2'd1) ? (direct_video ? 2'd0 : 2'd1) :
	                    (disp_opt == 2'd2 && !spx) ? 2'd3 : 2'd2;

	// ------------------------------------------------------------ ROM loader
	// ioctl_index 0 (boot.rom) or 1 (OSD): bytes to the ROM image;
	// 0x40 (boot1.rom) or 2 (OSD): to the SPX option ROM image. An OSD or
	// MGL load carries the file's extension number in <7:6> (.BIN: 1).
	// 4 / 5: one EPROM of the boot ROM, its words to <15:0> / <31:16> of
	// each longword. Main sends these before boot.rom, which then leaves
	// the halves they loaded alone until an OSD Load ROM.
	localparam [24:0] SPXROM_BA = 25'h1C40000;
	reg   [1:0] fw_mask;        // {high, low} halves loaded from a dump
	reg   [1:0] fw_need;        // halves still due after one was loaded
	wire        ldr_spx = ioctl_index[7:0] == 8'h40 || ioctl_index[5:0] == 6'd2;
	wire        ldr_boot0 = ioctl_index[7:0] == 8'h00;
	wire        ldr_osd = ioctl_index[5:0] == 6'd1;
	wire        ldr_rom = ldr_boot0 || ldr_osd;
	wire        ldr_lo  = ioctl_index[5:0] == 6'd4;
	wire        ldr_hi  = ioctl_index[5:0] == 6'd5;
	wire        ldr_go = ioctl_download && (ldr_rom || ldr_spx || ldr_lo || ldr_hi);
	reg         ldr_stb, ldr_busy, rom_ok, ldr_go_d;
	reg  [22:0] ldr_adr;
	reg   [3:0] ldr_sel;
	reg  [31:0] ldr_dat;
	// SPX ROM byte k at SPXROM_BA + (k >> 1) * 4 + (k & 1): word i in <15:0>
	// of longword i, as the CPU sees it, so the cache index bits match
	wire [24:0] ldr_byte_addr = ldr_spx ? SPXROM_BA + {7'd0, ioctl_addr[16:1], 1'b0, ioctl_addr[0]} :
	                            (ldr_lo || ldr_hi) ? ROM_BA + {7'd0, ioctl_addr[16:1], ldr_hi, ioctl_addr[0]} :
	                                      ROM_BA + {7'd0, ioctl_addr[17:0]};
	wire        ldr_skip = ldr_boot0 && fw_mask[ioctl_addr[1]];
	reg         ldr_boot;       // a boot ROM has been downloaded
	// a real VXT has all its ROMs at power-up: the CPU waits for the
	// option and keyboard ROMs too, or one loaded later restarts it, and
	// a restart under a running ROM loses its first netboot
	wire        ldr_kbd = ioctl_index[7:0] == 8'h80 || ioctl_index[5:0] == 6'd3;
	reg         dl_d, dl_spx, dl_kbd, spx_ok, kbd_ok;

	initial begin
		ldr_stb = 1'b0; ldr_busy = 1'b0; rom_ok = 1'b0; ldr_go_d = 1'b0;
		ldr_boot = 1'b0; fw_mask = 2'b00; fw_need = 2'b00;
		dl_d = 1'b0; dl_spx = 1'b0; dl_kbd = 1'b0; spx_ok = 1'b0; kbd_ok = 1'b0;
	end

	wire st_busy, st_hold;
	// only a ROM download waits for the self test; holding HPS earlier
	// would also stall the memory-size message the test waits for
	assign ioctl_wait = ldr_busy | (st_hold & ldr_go);

	wire dma_done;
	always @(posedge clk) begin
		ldr_go_d <= ldr_go;
		dl_d <= ioctl_download;
		if (ioctl_download) begin
			dl_spx <= ldr_spx;
			dl_kbd <= ldr_kbd;
		end else if (dl_d) begin
			spx_ok <= spx_ok | dl_spx;
			kbd_ok <= kbd_ok | dl_kbd;
		end
		if (ldr_go && !ldr_spx)
			ldr_boot <= 1'b1;
		// the CPU waits for the other half, so two versions never mix
		if (ldr_go && !ldr_go_d) begin
			if (ldr_lo || ldr_hi) begin
				fw_mask <= fw_mask | {ldr_hi, ldr_lo};
				fw_need <= (fw_need == 2'b00 ? 2'b11 : fw_need) & ~{ldr_hi, ldr_lo};
			end else if (ldr_osd) begin
				fw_mask <= 2'b00;
				fw_need <= 2'b00;
			end else if (ldr_boot0)
				fw_need <= fw_need & fw_mask;
		end
		if (ldr_go_d && !ldr_go && ldr_boot)
			rom_ok <= 1'b1;
		if (ldr_stb && dma_done) begin
			ldr_stb  <= 1'b0;
			ldr_busy <= 1'b0;
		end
		if (ldr_go && ioctl_wr && !st_hold && !ldr_skip &&
		    (!ldr_busy || (ldr_stb && dma_done))) begin
			ldr_adr  <= ldr_byte_addr[24:2];
			ldr_sel  <= 4'b0001 << ldr_byte_addr[1:0];
			ldr_dat  <= {4{ioctl_dout}};
			ldr_stb  <= 1'b1;
			ldr_busy <= 1'b1;
		end
	end

	// ------------------------------------------------------------ self test
	// Runs 50 ms after the SDRAM size is known; a ROM download waits for
	// it (ioctl_wait), so the test never overwrites the ROM image.
	wire        st_fail;
	wire  [1:0] st_phase, st_best;
	wire        st_req, st_we;
	wire [22:0] st_adr;
	wire [31:0] st_dat;
	wire  [3:0] st_sel;
	wire  [7:0] st_char;
	wire        st_stb;
	wire        st_ready;

	localparam [26:0] SZ_TIMEOUT = 2 * CLK_HZ;    // 2 s
	/* verilator lint_off WIDTHTRUNC */
	localparam [22:0] RST_QUIET  = CLK_HZ / 20;   // 50 ms
	/* verilator lint_on WIDTHTRUNC */

	reg  [26:0] sz_wait;
	reg  [22:0] quiet;
	reg         st_armed, st_start, st_pending;
	initial begin
		sz_wait = 27'd0; quiet = 23'd0; st_armed = 1'b1; st_start = 1'b0;
		st_pending = 1'b1;
	end

	wire sz_known = sdram_sz[15] || (sz_wait == SZ_TIMEOUT);

	always @(posedge clk) begin
		if (rst_mem || !mem_ready)
			sz_wait <= 27'd0;
		else if (sz_wait != SZ_TIMEOUT)
			sz_wait <= sz_wait + 27'd1;
		if (rst_mem || !sz_known)
			quiet <= 23'd0;
		else if (quiet != RST_QUIET)
			quiet <= quiet + 23'd1;

		st_start <= 1'b0;
		if (rst_mem)
			st_armed <= 1'b1;
		else if (st_armed && mem_ready && quiet == RST_QUIET && !ldr_busy) begin
			st_start <= 1'b1;
			st_armed <= 1'b0;
		end

		if (rst_mem)        st_pending <= 1'b1;
		else if (st_start)  st_pending <= 1'b1;
		else if (st_busy)   st_pending <= 1'b0;
	end
	assign st_hold = st_pending | st_busy;

	vax_selftest selftest (
		.clk      (clk),
		.rst      (rst_mem),
		.start    (st_start),
		.enable   (selftest_en),
		.sdram_sz (sdram_sz),
		.busy     (st_busy),
		.fail     (st_fail),
		.phase    (st_phase),
		.best_phase (st_best),
		.req      (st_req),
		.req_we   (st_we),
		.req_adr  (st_adr),
		.req_dat  (st_dat),
		.req_sel  (st_sel),
		.req_done (dma_done),
		.rd_dat   (dma_rdat),
		.rd_idx   (dma_ridx),
		.rd_stb   (dma_rstb),
		.tx_data  (st_char),
		.tx_stb   (st_stb),
		.tx_ready (st_ready)
	);

	// ------------------------------------------------- memory port masters
	wire        dma_en = ldr_go | ldr_busy | st_busy | st_pending;
	wire [31:0] dma_rdat;
	wire  [1:0] dma_ridx;
	wire        dma_rstb;
	wire        dma_req = st_busy ? st_req : ldr_stb;
	wire        dma_we  = st_busy ? st_we  : 1'b1;
	wire [22:0] dma_adr = st_busy ? st_adr : ldr_adr;
	wire [31:0] dma_dat = st_busy ? st_dat : ldr_dat;
	wire  [3:0] dma_sel = st_busy ? st_sel : ldr_sel;

	// ----------------------------------------------- Ethernet address
	// 08-00-2B and the low three bytes of the MAC Main reports while the
	// ring is declared without one (02-4D and eth0's address; wlan0's own
	// in wlan0 mode). The ROM and the OS read it, so it is fixed before
	// the CPU first leaves reset. Main opens the ring only after it
	// releases reset, seconds after power-up, so with the network on the
	// CPU waits up to 3 s from that release, then uses 08-00-2B-00-00-00.
	localparam [27:0] MAC_TMO = 3 * CLK_HZ;
	wire        mm_ok;
	wire [47:0] mm;
	reg         mac_done;
	reg  [23:0] mac_lo;
	reg  [27:0] mac_wait;
	initial begin mac_done = 1'b0; mac_lo = 24'd0; mac_wait = 28'd0; end
	wire [47:0] niaddr = { 24'h08002B, mac_lo };
	// word 5 may be left from an earlier core in DDR3: outside wlan0 mode
	// only Main's own 02-4D address is taken, in wlan0 mode anything but
	// an 08-00-2B guest address
	wire        mm_new = mm_ok && (net_iface == 3'd3 ? mm[47:24] != 24'h08002B
	                                                 : mm[47:32] == 16'h024D);

	always @(posedge clk) begin
		if (rst_mem) begin
			mac_done <= 1'b0;
			mac_lo <= 24'd0;
			mac_wait <= 28'd0;
		end else if (!mac_done) begin
			if (net_iface != 3'd0 && mm_new) begin
				mac_lo <= mm[23:0];
				mac_done <= 1'b1;
			end else if (!rst_pre) begin
				if (net_iface == 3'd0 || mac_wait == MAC_TMO)
					mac_done <= 1'b1;
				else
					mac_wait <= mac_wait + 28'd1;
			end
		end
	end

	// ------------------------------------------------------------ resets
	// an NVR image read in under a running ROM replaces state it keeps there
	// (the context pointer its exception path builds a stack from): restart
	// the CPU after it, as a ROM download does
	wire nv_rest;
	wire rst_pre = rst_mem | rst_sys | ~mem_ready | dma_en | ~rom_ok | nv_rest |
	               ~(spx_ok | ~SPX_ROM_REQ[0]) | ~kbd_ok | (|fw_need);
	reg  rst_cpu;
	initial rst_cpu = 1'b1;
	always @(posedge clk) begin
		rst_cpu  <= rst_pre | ~mac_done;
	end

	// video mode changes reset the scan-out
	reg [1:0] vmode_q;
	reg       vid_rst;
	initial begin vmode_q = 2'd0; vid_rst = 1'b1; end
	always @(posedge clk) begin
		vmode_q <= vmode;
		vid_rst <= rst_mem | (vmode_q != vmode);
	end

	// ------------------------------------------------------------ VAX
	wire [2:0] sel_m1  = rdphase_sel - 3'd1;
	wire [1:0] rdphase = st_busy      ? st_phase
	                   : |rdphase_sel ? sel_m1[1:0]
	                                  : st_best;

	wire [12:0] nv_addr;
	wire        nv_we;
	wire  [7:0] nv_dout;
	wire        nv_cpu_wr;
	wire  [3:0] q_rxd, q_txd;
	wire        con_hold, vn_on, vn_rxd;
	wire        n_txv, n_txl, n_txr, n_rxv, n_rxl, n_rxr;
	wire  [7:0] n_txd, n_rxd;
	wire  [7:0] vr, vg, vb;
	wire        vde, vhs, vvs;
	wire        sx_busy, sx_rdy, sx_rd, sx_we;
	wire  [7:0] sx_bc, sx_be;
	wire [28:0] sx_addr;
	wire [63:0] sx_din;

	vax_core #(.CLK_HZ(CLK_HZ), .CACHEIDX(CACHEIDX), .MEMMB(18)) core (
		.clk        (clk),
		.rst_mem    (rst_mem),
		.rst_cpu    (rst_cpu),
		.niaddr     (niaddr),
		.mem_ready  (mem_ready),
		.rdphase    (rdphase),

		.dma_en     (dma_en),
		.dma_req    (dma_req),
		.dma_we     (dma_we),
		.dma_adr    (dma_adr),
		.dma_dat    (dma_dat),
		.dma_sel    (dma_sel),
		.dma_done   (dma_done),
		.dma_rdat   (dma_rdat),
		.dma_ridx   (dma_ridx),
		.dma_rstb   (dma_rstb),

		.halt_req   (halt_osd),
		.cfg_gfx    (gfx_console),
		.cfg_test   (full_test),
		.cfg_b3     (cfg_b3),
		.cfg_b0     (cfg_b0),
		.simm_cfg   (simm),
		.mfb_id     (mfb_id),
		.cfg_nospx  (!spx),
		.spx_mon    (spx_mon),
		.spx_grey   (spx_grey),
		.spx_speed  (spx_speed),
		.ddr_busy   (sx_busy),
		.ddr_burstcnt (sx_bc),
		.ddr_addr   (sx_addr),
		.ddr_dout   (ddr_dout),
		.ddr_dout_ready (sx_rdy),
		.ddr_rd     (sx_rd),
		.ddr_din    (sx_din),
		.ddr_be     (sx_be),
		.ddr_we     (sx_we),
		.leds       (leds),
		.nv_addr    (nv_addr),
		.nv_we      (nv_we),
		.nv_din     (nv_buff_dout),
		.nv_dout    (nv_dout),
		.nv_cpu_wr  (nv_cpu_wr),
		.rxd        (q_rxd),
		.txd        (q_txd),
		.con_hold   (con_hold),
		.net_tx_valid (n_txv),
		.net_tx_data  (n_txd),
		.net_tx_last  (n_txl),
		.net_tx_ready (n_txr),
		.net_rx_valid (n_rxv),
		.net_rx_data  (n_rxd),
		.net_rx_last  (n_rxl),
		.net_rx_room  (n_rxr),
		.vid_rst    (vid_rst),
		.vmode      (vmode),
		.scaled     (!direct_video),
		.clk_pix    (clk_pix),
		.vid_r      (vr),
		.vid_g      (vg),
		.vid_b      (vb),
		.vid_de     (vde),
		.vid_hs     (vhs),
		.vid_vs     (vvs),

		.diag       (diag),
		.trace_en   (trace_en),
		.stat_hit   (),
		.stat_miss  (),
		.cpu_halted (),

		.sd_a       (sd_a),
		.sd_ba      (sd_ba),
		.sd_ncs     (sd_ncs),
		.sd_nras    (sd_nras),
		.sd_ncas    (sd_ncas),
		.sd_nwe     (sd_nwe),
		.sd_dqml    (sd_dqml),
		.sd_dqmh    (sd_dqmh),
		.sd_dq_o    (sd_dq_o),
		.sd_dq_oe   (sd_dq_oe),
		.sd_dq_i    (sd_dq_i)
	);

	// ------------------------------------------------------------ NVR image
	// 8 KB = 16 blocks; read all when an image is mounted, write all on
	// nvr_save or, after a CPU write, when the OSD opens, or (nvr_autosave)
	// once the CPU has left the NVR alone for NV_IDLE clocks; only with a
	// writable image
	localparam integer NV_IDLE = CLK_HZ * 2;
	reg        nv_have, nv_busy, nv_dir, nv_req, nv_ack_d;
	reg        nv_mp, nv_mp_sz, nv_mp_ro;   // mount waiting for a transfer to stop
	reg        nv_ro, nv_dirty, osd_d;
	reg [27:0] nv_quiet;
	reg  [3:0] nv_blk;
	initial begin
		nv_have = 1'b0; nv_busy = 1'b0; nv_req = 1'b0; nv_ack_d = 1'b0;
		nv_mp = 1'b0; nv_mp_sz = 1'b0; nv_mp_ro = 1'b0;
		nv_dir = 1'b0; nv_blk = 4'd0;
		nv_ro = 1'b0; nv_dirty = 1'b0; osd_d = 1'b0; nv_quiet = 28'd0;
	end
	wire nv_auto = nv_dirty && ((nvr_autosave && nv_quiet == 28'd0) || (osd_open && !osd_d));
	always @(posedge clk) begin
		nv_ack_d <= nv_ack;
		osd_d    <= osd_open;
		if (nv_cpu_wr)
			nv_quiet <= NV_IDLE[27:0];
		else if (nv_quiet != 28'd0)
			nv_quiet <= nv_quiet - 28'd1;
		if (nv_cpu_wr)
			nv_dirty <= 1'b1;
		if (nv_mounted) begin
			nv_have  <= nv_size != 64'd0 || !nv_readonly;
			nv_ro    <= nv_readonly;
			nv_mp    <= 1'b1;
			nv_mp_sz <= nv_size != 64'd0;
			nv_mp_ro <= nv_readonly;
		end
		if (!nv_busy && !nv_mounted) begin
			if (nv_mp && nv_mp_sz) begin
				nv_busy <= 1'b1; nv_dir <= 1'b0; nv_req <= 1'b1; nv_blk <= 4'd0;
				nv_dirty <= 1'b0; nv_mp <= 1'b0;
			end else if ((nv_mp && !nv_mp_ro) ||
			             ((nvr_save || nv_auto) && nv_have && !nv_ro)) begin
				nv_busy <= 1'b1; nv_dir <= 1'b1; nv_req <= 1'b1; nv_blk <= 4'd0;
				nv_dirty <= nv_cpu_wr; nv_mp <= 1'b0;
			end else
				nv_mp <= 1'b0;
		end else if (nv_mounted && nv_req && !nv_ack) begin
			// Main would serve a request still waiting into the new image
			nv_req <= 1'b0; nv_busy <= 1'b0;
		end else begin
			if (nv_ack)
				nv_req <= 1'b0;
			if (nv_ack_d && !nv_ack) begin
				// a new mount cuts the transfer at the block boundary
				if (nv_blk == 4'd15 || nv_mp)
					nv_busy <= 1'b0;
				else begin
					nv_blk <= nv_blk + 4'd1;
					nv_req <= 1'b1;
				end
			end
		end
	end
	assign nv_lba      = {28'd0, nv_blk};
	assign nv_rd       = nv_req & ~nv_dir;
	assign nv_wr       = nv_req & nv_dir;
	assign nv_addr     = {nv_blk, nv_buff_addr};
	assign nv_we       = nv_busy & ~nv_dir & nv_ack & nv_buff_wr;
	assign nv_rest     = (nv_busy & ~nv_dir) | (nv_mp & nv_mp_sz);
	assign nv_buff_din = nv_dout;

	// ------------------------------------------------------------ console
	// QSC channel A at CON_BAUD: out to the MiSTer UART, in from the
	// MiSTer UART and the keyboard
	localparam integer CON_CLKS = CLK_HZ / CON_BAUD;

	wire [7:0] kbd_data;
	wire       kbd_valid;
	vax_kbd kbd (
		.clk(clk), .rst(rst_mem), .ps2_key(ps2_key), .layout_es(kbd_es),
		.data(kbd_data), .valid(kbd_valid)
	);

	wire kbd_con = kbd_valid && !gfx_console;

	// the keyboard sends a short sequence at once: a small FIFO
	reg  [7:0] kf [0:15];
	reg  [3:0] kf_wp, kf_rp;
	reg        ktx_start;
	reg  [7:0] ktx_byte;
	wire       ktx_busy, kbd_line;
	initial begin kf_wp = 4'd0; kf_rp = 4'd0; ktx_start = 1'b0; end
	always @(posedge clk) begin
		ktx_start <= 1'b0;
		if (kbd_con && kf_wp + 4'd1 != kf_rp) begin
			kf[kf_wp] <= kbd_data;
			kf_wp <= kf_wp + 4'd1;
		end
		if (kf_wp != kf_rp && !ktx_busy && !ktx_start) begin
			ktx_byte  <= kf[kf_rp];
			ktx_start <= 1'b1;
			kf_rp     <= kf_rp + 4'd1;
		end
	end
	vax_uart_tx #(.CLKS(CON_CLKS)) kbd_tx (
		.clk(clk), .rst(rst_mem), .data(ktx_byte), .start(ktx_start),
		.busy(ktx_busy), .txd(kbd_line)
	);

	// keyboard and mouse
	wire lk_line, ms_line;
	vxt_kbd401 #(.CLK_HZ(CLK_HZ)) lk401 (
		.clk(clk), .rst(rst_mem),
		.ioctl_download(ioctl_download), .ioctl_index(ioctl_index), .ioctl_wr(ioctl_wr),
		.ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
		.ps2_key(ps2_key), .osd_open(osd_open),
		.rxd(q_txd[2]), .txd(lk_line), .leds(kbd_leds), .audio(audio)
	);
	vxt_dmouse #(.CLK_HZ(CLK_HZ)) mouse (
		.clk(clk), .rst(rst_mem), .ps2_mouse(ps2_mouse),
		.rxd(q_txd[3]), .txd(ms_line)
	);

	assign q_rxd    = {ms_line, lk_line, 1'b1, (vn_on ? vn_rxd : uart_rxd) & kbd_line};

	// the self test's banner goes out the UART while the CPU is held
	wire st_tx_busy, st_txd;
	vax_uart_tx #(.CLKS(CON_CLKS)) st_tx (
		.clk(clk), .rst(rst_mem), .data(st_char), .start(st_stb),
		.busy(st_tx_busy), .txd(st_txd)
	);
	assign st_ready = !st_tx_busy && !st_stb;
	assign uart_txd = (st_busy | st_tx_busy) ? st_txd : q_txd[0];

	assign pix_sel = disp_opt == 2'd1 ? (direct_video ? 2'd1 : 2'd0) :
	                 (disp_opt == 2'd2 && !spx) ? 2'd3 : 2'd2;

	// the console on serial leaves the screen black
	assign ce_pix = 1'b1;
	assign hs     = vhs;
	assign vs     = vvs;
	assign hblank = ~vde;
	assign vblank = ~vde;
	assign r      = gfx_console ? vr : 8'd0;
	assign g      = gfx_console ? vg : 8'd0;
	assign b      = gfx_console ? vb : 8'd0;

	// ------------------------------------------------------------ network
	wire        nr_busy, nr_rdy, nr_rd, nr_we;
	wire  [7:0] nr_bc, nr_be;
	wire [28:0] nr_addr;
	wire [63:0] nr_din;
	wire  [3:0] a_busy, a_rdy;

	vxt_netring #(.BASE(29'h0608_0000)) netring (
		.clk(clk), .reset(rst_mem),
		.enable(net_iface != 3'd0), .iface(net_iface),
		.mac_ok(mac_done), .mac(niaddr),
		.main_mac_ok(mm_ok), .main_mac(mm),
		.tx_valid(n_txv), .tx_data(n_txd), .tx_last(n_txl), .tx_ready(n_txr), .tx_abort(rst_cpu),
		.rx_valid(n_rxv), .rx_data(n_rxd), .rx_last(n_rxl), .rx_room(n_rxr),
		.ddr_busy(nr_busy), .ddr_burstcnt(nr_bc), .ddr_addr(nr_addr),
		.ddr_dout(ddr_dout), .ddr_dout_ready(nr_rdy), .ddr_rd(nr_rd),
		.ddr_din(nr_din), .ddr_be(nr_be), .ddr_we(nr_we)
	);

	// ------------------------------------------------------------ vt-net
	wire        vn_busy, vn_rdy, vn_rd, vn_we;
	wire  [7:0] vn_bc, vn_be;
	wire [28:0] vn_addr;
	wire [63:0] vn_din;

	vxt_vtnet #(.CLKS(CON_CLKS), .BAUD(CON_BAUD), .PASS_CLKS(CLK_HZ / 4000), .BRK_CLKS(CLK_HZ / 4)) vtnet (
		.clk(clk), .rst_n(!rst_mem), .hold(rst_sys),
		.sel(vtnet_sel), .mode(vtnet_mode == 2'd0 ? 4'h3 : vtnet_mode == 2'd1 ? 4'hB : {2'b00, vtnet_mode - 2'd1}),
		.present(vtnet_present), .on(vn_on),
		.txd(q_txd[0]), .rxd(vn_rxd), .tx_hold(con_hold),
		.ddr_busy(vn_busy), .ddr_burstcnt(vn_bc), .ddr_addr(vn_addr),
		.ddr_dout(ddr_dout), .ddr_dout_ready(vn_rdy), .ddr_rd(vn_rd),
		.ddr_din(vn_din), .ddr_be(vn_be), .ddr_we(vn_we)
	);

	// DDRAM: the SPX frame buffer (scan-out) before the rings

	vxt_ddr_arb ddr_arb (
		.clk(clk), .reset(rst_mem),
		.m_rd({1'b0, vn_rd, nr_rd, sx_rd}), .m_we({1'b0, vn_we, nr_we, sx_we}),
		.m_addr({29'd0, vn_addr, nr_addr, sx_addr}), .m_burstcnt({8'd0, vn_bc, nr_bc, sx_bc}),
		.m_din({64'd0, vn_din, nr_din, sx_din}), .m_be({8'd0, vn_be, nr_be, sx_be}),
		.m_busy(a_busy), .m_dout_ready(a_rdy), .m_dout(),
		.ddr_busy(ddr_busy), .ddr_burstcnt(ddr_burstcnt), .ddr_addr(ddr_addr),
		.ddr_dout(ddr_dout), .ddr_dout_ready(ddr_dout_ready), .ddr_rd(ddr_rd),
		.ddr_din(ddr_din), .ddr_be(ddr_be), .ddr_we(ddr_we)
	);
	assign sx_busy = a_busy[0];
	assign sx_rdy  = a_rdy[0];
	assign nr_busy = a_busy[1];
	assign nr_rdy  = a_rdy[1];
	assign vn_busy = a_busy[2];
	assign vn_rdy  = a_rdy[2];

	// --------------------------------------------------------------- LEDs
	// USER: a diagnostic LED is lit (a test running or failed).
	// DISK: CPU running.
	assign led_user = |leds;

endmodule

`default_nettype wire
