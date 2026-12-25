//============================================================================
//  vxt_io.v - the VXT 2000 system logic behind the MMU: the address map
//  (vxt_sysmap), the SC26C94 (vxt_qsc), the SGEC (vxt_sgec), the Bt459
//  (vxt_bt459), the mono RAMDAC and cursor registers (vxt_mfb), the frame
//  buffer scan-out (vxt_video), the SPX board (vxt_spx, its drawing engine
//  and its frame buffer in DDRAM, vxt_spx_mem), the parallel port pins
//  (vxt_lpt) and the memory port to the cache and SDRAM.
//
//        MMU --- latch --- vxt_sysmap --+-- RAM, ROM, 21000000 window --+
//                                       +-- QSC, SGEC CSRs, Bt459       |
//                                       +-- instruction trace (CPU)    |
//        SGEC DMA ----------------------------------------------------+-+-- cache
//        video fetch -------------------------------------------------+
//
//  Array (SDRAM) layout, byte addresses:
//    0000000-11FFFFF  RAM, MEMMB megabytes, at its physical address
//    1C00000-1C3FFFF  the boot ROM (loaded by the HPS)
//    1C40000-1C7FFFF  the SPX option ROM (loaded by the HPS), word i in
//                     <15:0> of longword i: the cache is indexed with the
//                     CPU's address a clock early (m_pre), so a window's
//                     array address must keep the CPU address's low bits
//    1C80000-1CFFFFF  the mono frame buffer (window 21000000; 256 KB, 512
//                     KB with configuration <3>), scanned out by vxt_video
//  The frame buffer is not main memory: the ROM keeps its work area and
//  stack in the top 256 KB of RAM, which a 4 MB machine's graphics console
//  would otherwise clear.
//
//  The CPU reference is latched as vax_io.v does it, so the cache reads
//  its RAMs with the address a clock ahead (m_pre). The memory port goes
//  to the CPU, the SGEC or the video fetch, a reference at a time, in turn
//  when more than one wants it. A DMA strobe drops for two clocks after
//  each answer: the cache's acknowledge outlasts its strobe.
//
//  SGEC DMA outside RAM reads zero and drops writes.
//
//  With the SPX (configuration <7> = 0) the CPU's references to 0x39xxxxxx
//  other than the Bt459 go to vxt_spx, 0x38000000 to the DDRAM frame
//  buffer through the drawing engine (it applies the plane masks), and the
//  scan-out reads that buffer at 8 bits per pixel through the Bt459.
//  Without it the SPX space is vxt_sysmap's stub.
//
//  QSC pins: I/O1a is a 100 Hz square wave (C/T ab counts it: the boot
//  code's clock adds 10 ms per count), I/O0c is the parallel port's ACK,
//  the other inputs are high. Channel B receives nothing.
//
//  Bus cycle lengths: the ROM runs uncached from the EPROMs and times its
//  speed checks with QSC reads, so ROM and QSC references are slowed to
//  the real cycle (ROM_WS, QSC_WS clocks before the reference starts).
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_io #(
	parameter          CLK_HZ = 50000000,
	parameter          MEMMB  = 18,
	parameter   [24:0] ROM_BA = 25'h1C00000,
	parameter          CT_HZ  = 100,
	parameter          ROM_WS = 16,
	parameter          QSC_WS = 18,
	parameter          SPX_RD_WS = 44,     // extra clocks per CPU read of SPX registers
	parameter   [24:0] SPXROM_BA = 25'h1C40000,
	parameter    [3:0] SPX_MAJOR = 4'd0,
	parameter          SPX_ENGINE = 1,     // 0: engine stub
	parameter          SPX_DEBUG  = 0      // engine debug registers at 0x39B0FF00
) (
	input  wire        clk,
	input  wire        rst,
	input  wire [47:0] niaddr,         // Ethernet station address

	// the MMU's physical bus
	input  wire        stb,
	input  wire        we,
	input  wire [31:0] adr,
	input  wire [31:0] wdat,
	input  wire  [3:0] sel,
	output wire [31:0] rdat,
	output wire        ack,
	output wire [31:0] mem_ident,

	// to the cache
	output wire        m_stb,
	output wire        m_we,
	output wire [31:0] m_adr,
	output wire [21:0] m_pre,
	output wire [31:0] m_wdat,
	output wire  [3:0] m_sel,
	input  wire [31:0] m_rdat,
	input  wire        m_ack,

	// CPU interrupts and errors
	output wire        io_err,
	output wire  [4:0] io_ipl,
	output wire [15:0] io_vec,
	input  wire        io_iack,
	input  wire        io_ihold,       // CPU: level taken, keep the device

	// configuration
	input  wire        cfg_nospx,      // configuration <7>: no SPX
	input  wire  [2:0] spx_mon,        // SPX monitor code
	input  wire        spx_grey,       // SPX greyscale monitor
	input  wire  [1:0] spx_speed,      // SPX engine: 20 MHz, 25 MHz, full
	input  wire        cfg_gfx,
	input  wire        cfg_test,       // configuration <2>: full self-test
	input  wire        cfg_b3,
	input  wire        cfg_b0,
	input  wire  [5:0] simm_cfg,
	input  wire  [3:0] mfb_id,
	output wire  [7:0] leds,

	// NVR, HPS side
	input  wire [12:0] nv_addr,
	input  wire        nv_we,
	input  wire  [7:0] nv_din,
	output wire  [7:0] nv_dout,
	output wire        nv_cpu_wr,

	// serial lines (A console, B, C keyboard, D mouse)
	input  wire  [3:0] rxd,
	output wire  [3:0] txd,
	input  wire        con_hold,    // hold channel A's transmitter

	// SGEC line side
	output wire        tx_valid,
	output wire  [7:0] tx_data,
	output wire        tx_last,
	input  wire        tx_ready,
	input  wire        rx_valid,
	input  wire  [7:0] rx_data,
	input  wire        rx_last,
	output wire        rx_room,

	// SPX frame buffer: DDRAM master
	input  wire        ddr_busy,
	output wire  [7:0] ddr_burstcnt,
	output wire [28:0] ddr_addr,
	input  wire [63:0] ddr_dout,
	input  wire        ddr_dout_ready,
	output wire        ddr_rd,
	output wire [63:0] ddr_din,
	output wire  [7:0] ddr_be,
	output wire        ddr_we,

	// video, pixel clock domain
	input  wire        vid_rst,        // while the mode changes
	input  wire  [1:0] vmode,
	input  wire        scaled,
	input  wire        clk_pix,
	output wire  [7:0] vid_r,
	output wire  [7:0] vid_g,
	output wire  [7:0] vid_b,
	output wire        vid_de,
	output wire        vid_hs,
	output wire        vid_vs,

	// instruction trace (vxt_trace): the CPU's observation outputs
	input  wire        trc_en,
	input  wire        trc_istart,
	input  wire        trc_halt,
	input  wire        trc_intr,
	input  wire [31:0] trc_oldpc,
	input  wire [31:0] trc_oldpsl,
	input  wire [31:0] trc_pc,
	input  wire [31:0] trc_psl,
	input  wire  [8:0] trc_op,
	input  wire  [7:0] trc_haltcode,
	input  wire        trc_stb,
	input  wire        trc_we,
	input  wire        trc_pmem,
	input  wire [31:0] trc_adr,
	input  wire        trc_ipr_we,
	input  wire  [6:0] trc_ipr_adr,
	input  wire [31:0] trc_ipr_dat
);

	// ----------------------------------------------------- CPU latch
	reg         stb_r, we_r;
	reg  [31:0] adr_r, wdat_r;
	reg   [3:0] sel_r;
	initial stb_r = 1'b0;
	always @(posedge clk) begin
		stb_r  <= stb && !rst;
		we_r   <= we;
		adr_r  <= adr;
		wdat_r <= wdat;
		sel_r  <= sel;
	end

	assign mem_ident = (MEMMB >= 32) ? 32'hFFFFFFFF : ((32'd1 << MEMMB) - 32'd1);

	// --------------------------------------------------- address map
	wire        sm_mstb, sm_mwe, sm_rstb, sm_xstb, sm_xwe;
	wire [31:0] sm_madr, sm_mwdat, sm_xwdat;
	wire  [3:0] sm_msel, sm_xsel;
	wire [17:2] sm_radr;
	wire [18:2] sm_xadr;
	wire        cpu_ack;

	wire        pio_wr;
	wire [15:2] pio_addr;
	wire  [3:0] pio_be;
	wire [31:0] pio_wdata;
	wire        sel_sgec, sel_qsc, sel_bt;
	wire [31:0] sgec_rdata, qsc_rdata, bt_rdata;
	wire        sgec_ack, qsc_ack, bt_ack;
	wire        sel_mfb, mfb_ack;
	wire        sel_trc, trc_ack;
	wire [31:0] trc_rdata;
	wire [31:0] mfb_rdata;
	wire [83:0] mfb_tim;
	wire  [7:0] mfb_fg, mfb_bg;
	wire [15:0] cur_cmd, cur_wd;
	wire [11:0] cur_x, cur_y;
	wire  [4:0] cur_wa;
	wire        cur_we;
	wire        qsc_irq, qsc_iack, sgec_irq, sgec_iack;
	wire  [7:0] qsc_ivec;
	wire [15:0] sgec_ivec;
	wire  [1:0] sgec_ipl;
	wire [15:0] led16;
	assign leds = led16[7:0];
	wire  [7:0] par2_out, par3_out, par2_in, par3_in;
	wire        lpt_ack;
	wire        spx_irq;           // SPX TBC interrupt: cp_int_status & cp_int_mask

	// the SPX board's space, except the Bt459
	wire        spx_any = !cfg_nospx && adr_r[31:24] == 8'h39 &&
	                      adr_r[23:16] != 8'hB1;
	// SPX and Bt459 write log (SPX_DEBUG only), read at 39B04000-39B07FFF (entry i:
	// +8i address, +8i+4 data) and 39B08000 (status; a write re-arms)
	wire        wl_win  = SPX_DEBUG != 0 && spx_any && adr_r[23:16] == 8'hB0 &&
	                      (adr_r[15:14] == 2'b01 || adr_r[15:2] == 14'h2000);
	wire        spx_hit = spx_any && !wl_win;
	wire [31:0] map_rdat, spx_rdat, wl_rdat;
	wire        map_ack, spx_ack, wl_ack;

	// Posted SPX writes: a write to the scanproc registers (39000000-
	// 39AFFFFF) or FIFO RAM (39B20000) is answered at once and kept here
	// until the SPX takes it. Every other reference except to RAM waits
	// until it has, so writes land in order and before any later read.
	// TBC registers (interrupt status and mask) are not posted.
	wire        cpu_spx = stb && stb_r && spx_hit;
	wire        pw_ok   = we_r && (adr_r[23:20] < 4'hB || adr_r[23:16] == 8'hB2);
	wire        ram_r   = adr_r[31:20] < MEMMB;
	reg         pw_v, pw_gap, pw_done, pw_ack;
	reg  [23:2] pw_adr;
	reg  [31:0] pw_dat;
	reg   [3:0] pw_sel;
	wire        pw_take = cpu_spx && pw_ok && !pw_v && !pw_done;
	initial begin pw_v = 1'b0; pw_gap = 1'b0; pw_done = 1'b0; pw_ack = 1'b0; end
	always @(posedge clk) begin
		// the SPX strobe drops for a clock after each answer
		pw_gap  <= pw_v && spx_ack;
		pw_done <= stb && (pw_done || pw_take);
		pw_ack  <= pw_take && !rst;
		if (rst)
			pw_v <= 1'b0;
		else if (pw_take)
			pw_v <= 1'b1;
		else if (spx_ack)
			pw_v <= 1'b0;
		if (pw_take) begin
			pw_adr <= adr_r[23:2];
			pw_dat <= wdat_r;
			pw_sel <= sel_r;
		end
	end
	// CPU reads of the scanproc and TBC registers take about 1 us, as on
	// the real bus: the ROM and the X server time engine waits in polls
	// (the console scroll allows 0x1FFFE status reads for a screen copy).
	wire        rd_slow = cpu_spx && !we_r &&
	                      (adr_r[23:20] < 4'hB || adr_r[23:16] == 8'hB0);
	reg   [5:0] rd_ws;
	initial rd_ws = 6'd0;
	always @(posedge clk)
		rd_ws <= !rd_slow ? 6'd0 : (rd_ws == SPX_RD_WS[5:0]) ? rd_ws : rd_ws + 6'd1;
	wire        rd_go   = !rd_slow || rd_ws == SPX_RD_WS[5:0];
	wire        spx_stb = pw_v || (cpu_spx && !pw_ok && !pw_gap && rd_go);

	assign rdat = wl_win ? wl_rdat : spx_hit ? spx_rdat : map_rdat;
	assign ack  = wl_win ? wl_ack : spx_hit ? (pw_ok ? pw_ack : spx_ack && !pw_v) : map_ack;

	wire        fb_stb, fb_we, fb_ack;
	wire [21:2] fb_adr;
	wire [31:0] fb_wdat, fb_rdat;
	wire  [3:0] fb_sel;

	vxt_sysmap #(.MEMMB(MEMMB), .SIE_HERE(0)) map (
		.clk(clk), .reset(rst), .niaddr(niaddr),
		.stb(stb && stb_r && !spx_hit && (ram_r || !pw_v)), .we(we_r), .adr(adr_r), .wdat(wdat_r),
		.sel(sel_r), .rdat(map_rdat), .ack(map_ack), .io_err(io_err),
		.m_stb(sm_mstb), .m_we(sm_mwe), .m_adr(sm_madr), .m_wdat(sm_mwdat),
		.m_sel(sm_msel), .m_rdat(m_rdat), .m_ack(cpu_ack),
		.rom_stb(sm_rstb), .rom_adr(sm_radr), .rom_rdat(m_rdat), .rom_ack(cpu_ack),
		.fb_stb(fb_stb), .fb_we(fb_we), .fb_adr(fb_adr), .fb_wdat(fb_wdat),
		.fb_sel(fb_sel), .fb_rdat(fb_rdat), .fb_ack(fb_ack && !cfg_nospx),
		.x21_stb(sm_xstb), .x21_we(sm_xwe), .x21_adr(sm_xadr),
		.x21_wdat(sm_xwdat), .x21_sel(sm_xsel), .x21_rdat(m_rdat),
		.x21_ack(cpu_ack),
		.pio_wr(pio_wr), .pio_addr(pio_addr), .pio_be(pio_be),
		.pio_wdata(pio_wdata),
		.sel_sgec(sel_sgec), .sgec_rdata(sgec_rdata), .sgec_ack(sgec_ack),
		.sel_qsc(sel_qsc), .qsc_rdata(qsc_rdata), .qsc_ack(qsc_ack),
		.sel_bt459(sel_bt), .bt459_rdata(bt_rdata), .bt459_ack(bt_ack),
		.sel_mfb(sel_mfb), .mfb_rdata(mfb_rdata), .mfb_ack(mfb_ack),
		.sel_trc(sel_trc), .trc_rdata(trc_rdata), .trc_ack(trc_ack),
		.qsc_irq(qsc_irq), .qsc_ivec(qsc_ivec), .qsc_iack(qsc_iack),
		.sgec_irq(sgec_irq), .sgec_ivec(sgec_ivec), .sgec_ipl(sgec_ipl),
		.sgec_iack(sgec_iack),
		.io_ipl(io_ipl), .io_vec(io_vec), .io_iack(io_iack),
		.io_ihold(io_ihold),
		.cfg_nospx(cfg_nospx), .cfg_b65(2'b10), .cfg_b4(1'b0), .cfg_b3(cfg_b3),
		.cfg_test(cfg_test), .cfg_gfx(cfg_gfx), .cfg_b0(cfg_b0),
		.simm_cfg(simm_cfg),
		.io_rst(), .eth_port(), .leds(led16),
		.par2_in(par2_in), .par3_in(par3_in), .par2_out(par2_out), .par3_out(par3_out),
		.stat_in(8'd0),
		.mfb_tim(mfb_tim), .mfb_id(mfb_id), .spx_major(4'd0), .res_code(3'd0),
		.nv_addr(nv_addr), .nv_we(nv_we), .nv_din(nv_din), .nv_dout(nv_dout),
		.nv_cpu_wr(nv_cpu_wr)
	);

	// the frame buffer window's place in RAM
	localparam [24:0] fb_ba = 25'h1C80000;

	// the SPX option ROM: 16-bit word i in longword i
	wire        sp_rstb;
	wire [15:0] sp_radr;

	// ROM reference delayed to the EPROM cycle
	reg [4:0] rom_ws;
	initial rom_ws = 5'd0;
	always @(posedge clk)
		rom_ws <= (!sm_rstb || cpu_ack) ? 5'd0 : (rom_ws == ROM_WS) ? rom_ws : rom_ws + 5'd1;

	wire        cm_stb = sm_mstb | (sm_rstb && rom_ws == ROM_WS) | sm_xstb | sp_rstb;
	wire        cm_we  = (sm_rstb | sp_rstb) ? 1'b0 : sm_xstb ? sm_xwe : sm_mwe;
	wire [24:0] cm_adr = sp_rstb ? SPXROM_BA + {7'd0, sp_radr, 2'b00} :
	                     sm_rstb ? ROM_BA + {7'd0, sm_radr, 2'b00} :
	                     sm_xstb ? fb_ba + {6'd0, sm_xadr, 2'b00} :
	                               sm_madr[24:0];
	wire [31:0] cm_wdat = sm_xstb ? sm_xwdat : sm_mwdat;
	wire  [3:0] cm_sel  = sm_xstb ? sm_xsel : sp_rstb ? 4'hF : sm_msel;

	// --------------------------------------------------- DMA masters
	wire        sg_req, sg_wr;
	wire [31:2] sg_addr;
	wire  [3:0] sg_be;
	wire [31:0] sg_wdata;
	wire        sg_ack;

	wire        vd_req;
	wire [31:2] vd_addr;
	wire  [7:0] vd_burst;
	wire        vd_ack;

	// the SGEC: inside RAM through the cache, elsewhere answered here
	wire        sg_ram = sg_addr[31:20] < MEMMB;
	reg   [1:0] sg_hold, vd_hold;
	reg         sg_nx;
	wire        sg_want = sg_req && !sg_hold[0] && sg_ram;
	// the video: dma_burst longwords from dma_addr, one reference each
	reg   [7:0] vd_n;
	wire        vd_want = vd_req && !vd_hold[0] && cfg_nospx;
	wire [24:0] vd_badr = {vd_addr[24:2] + {15'd0, vd_n}, 2'b00};

	localparam [1:0] G_CPU = 2'd0, G_SG = 2'd1, G_VD = 2'd2;
	reg   [1:0] g;
	initial g = G_CPU;

	wire c_stb = (g == G_CPU) ? cm_stb : (g == G_SG) ? sg_want : vd_want;

	always @(posedge clk)
		if (rst)
			g <= G_CPU;
		else if (!c_stb && !m_ack)
			case (g)
			G_CPU:   g <= sg_want ? G_SG : vd_want ? G_VD : G_CPU;
			G_SG:    g <= cm_stb ? G_CPU : vd_want ? G_VD : sg_want ? G_SG : G_CPU;
			// the video keeps the port for its whole burst: interleaved
			// with CPU cache misses a mono line took longer than a line
			default: g <= (vd_req && cfg_nospx) ? G_VD : cm_stb ? G_CPU :
			              sg_want ? G_SG : G_CPU;
			endcase

	assign cpu_ack = (g == G_CPU) && m_ack;
	wire   sgm_ack = (g == G_SG) && sg_want && m_ack;
	wire   vdm_ack = (g == G_VD) && vd_want && m_ack;

	assign m_stb  = c_stb;
	assign m_we   = (g == G_CPU) ? cm_we : (g == G_SG) ? sg_wr : 1'b0;
	assign m_adr  = (g == G_CPU) ? {7'd0, cm_adr} :
	                (g == G_SG)  ? {7'd0, sg_addr[24:2], 2'b00} : {7'd0, vd_badr};
	assign m_pre  = (g == G_CPU) ? adr[21:0] :
	                (g == G_SG)  ? {sg_addr[21:2], 2'b00} : vd_badr[21:0];
	assign m_wdat = (g == G_CPU) ? cm_wdat : sg_wdata;
	assign m_sel  = (g == G_CPU) ? cm_sel : (g == G_SG) ? sg_be : 4'hF;

	initial begin sg_hold = 2'd0; vd_hold = 2'd0; sg_nx = 1'b0; vd_n = 8'd0; end
	always @(posedge clk) begin
		sg_nx   <= sg_req && !sg_ram && !sg_nx && !sg_hold[0];
		sg_hold <= (sgm_ack || sg_nx) ? 2'b11 : {1'b0, sg_hold[1]};
		vd_hold <= vdm_ack ? 2'b11 : {1'b0, vd_hold[1]};
		if (rst || !vd_req)
			vd_n <= 8'd0;
		else if (vdm_ack)
			vd_n <= vd_n + 8'd1;
	end
	assign sg_ack = sgm_ack | sg_nx;
	wire        spx_vd_ack;
	wire [63:0] spx_vd_rdata;
	assign vd_ack = cfg_nospx ? vdm_ack : spx_vd_ack;
	wire [63:0] vd_rdata = cfg_nospx ? {32'd0, m_rdat} : spx_vd_rdata;
	wire [31:0] sg_rdata = sg_nx ? 32'd0 : m_rdat;

	// ------------------------------------------------------- QSC
	// C/T ab count input: a CT_HZ square wave on I/O1a
	localparam integer CT_HALF = CLK_HZ / CT_HZ / 2;
	reg [23:0] ct_div;
	reg        ct_pin;
	initial begin ct_div = 24'd0; ct_pin = 1'b0; end
	always @(posedge clk)
		if (ct_div == CT_HALF - 1) begin
			ct_div <= 24'd0;
			ct_pin <= ~ct_pin;
		end else
			ct_div <= ct_div + 24'd1;

	// QSC bus cycle: the QSC answers (DACKN) two X1 edges plus 70 ns after
	// the strobe
	reg [6:0] qsc_ws;
	initial qsc_ws = 7'd0;
	always @(posedge clk)
		qsc_ws <= (!sel_qsc || qsc_ack) ? 7'd0 : (qsc_ws == QSC_WS) ? qsc_ws : qsc_ws + 7'd1;

	// The SPX interrupt reaches the CPU as a change of state on I/O0d (IPCR
	// bit 6, vector 0x218), the parallel port's ACK on I/O0c.
	vxt_qsc qsc (
		.clk(clk), .reset(rst),
		.sel(sel_qsc && qsc_ws == QSC_WS), .wr(pio_wr), .addr(pio_addr[7:2]), .be(pio_be),
		.wdata(pio_wdata), .rdata(qsc_rdata), .ack(qsc_ack),
		.irq(qsc_irq), .iack(qsc_iack), .ivec(qsc_ivec),
		.rxd(rxd), .txd(txd), .tx_hold({3'b000, con_hold}),
		.ipr_ab({6'h3F, ct_pin, 1'b1}), .ipr_cd({5'h1F, ~(spx_irq && !cfg_nospx), 1'b1, lpt_ack}),
		.opr_ab(), .opr_cd(), .iopcr()
	);

	// ------------------------------------------------------ parallel port
	vxt_lpt lpt (
		.data_q(par3_out), .ctl_q(par2_out),
		.data_rd(par3_in), .ctl_rd(par2_in), .ack(lpt_ack)
	);

	// ------------------------------------------------------ SGEC
	vxt_sgec sgec (
		.clk(clk), .reset(rst),
		.sel(sel_sgec), .wr(pio_wr), .addr(pio_addr[5:2]), .be(pio_be),
		.wdata(pio_wdata), .rdata(sgec_rdata), .ack(sgec_ack),
		.irq(sgec_irq), .ivec(sgec_ivec), .ipl(sgec_ipl),
		.dma_req(sg_req), .dma_wr(sg_wr), .dma_addr(sg_addr), .dma_be(sg_be),
		.dma_wdata(sg_wdata), .dma_rdata(sg_rdata), .dma_ack(sg_ack),
		.tx_valid(tx_valid), .tx_data(tx_data), .tx_last(tx_last),
		.tx_ready(tx_ready),
		.rx_valid(rx_valid), .rx_data(rx_data), .rx_last(rx_last), .rx_room(rx_room)
	);

	// --------------------------------------------- video: Bt459, mono
	// The Bt459 answers at its SPX address; the mono frame buffer is
	// shown black and white without it.
	wire  [7:0] pix;
	wire [11:0] px, py;
	wire        de, hs, vs;

	wire  [7:0] bt_r, bt_g, bt_b;
	reg         cp_ok;          // X server colormap store, below
	reg   [7:0] cp_idx;
	reg  [23:0] cp_rgb;
	reg   [2:0] cp_en;
	wire        bt_de, bt_hs, bt_vs;

	vxt_bt459 bt (
		.clk(clk), .reset(rst),
		.sel(sel_bt), .wr(pio_wr), .addr(pio_addr), .be(pio_be),
		.wdata(pio_wdata), .rdata(bt_rdata), .ack(bt_ack), .irq(),
		.ip_we(cp_ok), .ip_idx(cp_idx), .ip_rgb(cp_rgb), .ip_en(cp_en),
		.iw_req(1'b0), .iw_port(2'd0), .iw_d(8'd0), .iw_ack(),
		.planes2(1'b0), .grey(spx_grey),
		.clk_pix(clk_pix), .pix(pix), .px(px), .py(py), .de(de),
		.hs(hs), .vs(vs), .r(bt_r), .g(bt_g), .b(bt_b), .de_o(bt_de),
		.hs_o(bt_hs), .vs_o(bt_vs)
	);

	vxt_mfb mfb (
		.clk(clk), .reset(rst),
		.sel(sel_mfb), .wr(pio_wr), .addr(pio_addr[8:2]), .be(pio_be),
		.wdata(pio_wdata), .rdata(mfb_rdata), .ack(mfb_ack),
		.fg(mfb_fg), .bg(mfb_bg),
		.cur_cmd(cur_cmd), .cur_x(cur_x), .cur_y(cur_y),
		.cur_we(cur_we), .cur_wa(cur_wa), .cur_wd(cur_wd)
	);

	vxt_trace trace (
		.clk(clk), .en(trc_en),
		.sel(sel_trc), .wr(pio_wr), .addr(pio_addr), .be(pio_be),
		.wdata(pio_wdata), .rdata(trc_rdata), .ack(trc_ack),
		.istart(trc_istart), .halt(trc_halt), .intr(trc_intr),
		.oldpc(trc_oldpc), .oldpsl(trc_oldpsl), .pc(trc_pc), .psl(trc_psl),
		.op(trc_op), .haltcode(trc_haltcode),
		.cpu_stb(trc_stb), .cpu_we(trc_we), .cpu_pmem(trc_pmem),
		.cpu_adr(trc_adr), .ipr_we(trc_ipr_we), .ipr_adr(trc_ipr_adr),
		.ipr_dat(trc_ipr_dat)
	);

	vxt_video video (
		.clk(clk), .reset(rst | vid_rst), .vmode(vmode),
		.fb_base(cfg_nospx ? {7'd0, fb_ba[24:2]} : 30'd0),
		.mono(cfg_nospx), .scaled(scaled), .tim(mfb_tim), .fg(mfb_fg), .bg(mfb_bg),
		.cur_cmd(cur_cmd), .cur_x(cur_x), .cur_y(cur_y),
		.cur_we(cur_we), .cur_wa(cur_wa), .cur_wd(cur_wd),
		.cur_b3(cfg_b3), .mon_id(mfb_id),
		.ext_ok(geom_ok), .ext_geom(geom),
		.dma_req(vd_req), .dma_wr(), .dma_addr(vd_addr), .dma_be(),
		.dma_wdata(), .dma_burst(vd_burst), .dma_rdata(vd_rdata),
		.dma_ack(vd_ack), .fetch_late(),
		.clk_pix(clk_pix), .pix(pix), .x(px), .y(py), .de(de), .hs(hs), .vs(vs)
	);

	assign vid_r  = !cfg_nospx ? bt_r : de ? pix : 8'd0;
	assign vid_g  = !cfg_nospx ? bt_g : de ? pix : 8'd0;
	assign vid_b  = !cfg_nospx ? bt_b : de ? pix : 8'd0;
	assign vid_de = !cfg_nospx ? bt_de : de;
	assign vid_hs = !cfg_nospx ? bt_hs : hs;
	assign vid_vs = !cfg_nospx ? bt_vs : vs;

	// ------------------------------------------------------------ SPX
	wire        geom_ok;
	wire [95:0] geom;
	wire        e_sel, e_wr, e_ack, e_busy;
	wire [23:2] e_addr;
	wire  [3:0] e_be;
	wire [31:0] e_wdata, e_rdata;
	wire        ef_rd, ef_we, ef_busy, ef_rdy;
	wire [18:0] ef_addr;
	wire  [7:0] ef_bc, ef_be;
	wire [63:0] ef_din, ef_dout;

	vxt_spx #(.MAJOR(SPX_MAJOR)) spx (
		.clk(clk), .reset(rst),
		.stb(spx_stb), .we(pw_v || we_r), .adr(pw_v ? pw_adr : adr_r[23:2]),
		.sel(pw_v ? pw_sel : sel_r), .wdat(pw_v ? pw_dat : wdat_r),
		.rdat(spx_rdat), .ack(spx_ack),
		.mon(spx_mon),
		.rom_stb(sp_rstb), .rom_adr(sp_radr),
		.rom_rdat(m_rdat[15:0]),
		.rom_ack(cpu_ack),
		.eng_sel(e_sel), .eng_wr(e_wr), .eng_addr(e_addr), .eng_be(e_be),
		.eng_wdata(e_wdata), .eng_rdata(e_rdata), .eng_ack(e_ack),
		.line(1'b0), .vbs(), .vbf(), .lego(), .lg_adr(), .lg_n(),
		.geom_ok(geom_ok), .geom(geom)
	);

	// the drawing engine: its register windows, and the frame buffer
	// window when it is there (one CPU reference at a time)
	wire        fb_eng = SPX_ENGINE != 0;
	wire        fb_go  = fb_stb && !cfg_nospx;
	wire        x_sel  = e_sel | (fb_eng && fb_go);
	wire [24:2] x_addr = e_sel ? {1'b1, e_addr} : {3'b000, fb_adr};
	wire        x_wr   = e_sel ? e_wr : fb_we;
	wire  [3:0] x_be   = e_sel ? e_be : fb_sel;
	wire [31:0] x_wd   = e_sel ? e_wdata : fb_wdat;
	wire [31:0] x_rd;
	wire        x_ack;
	assign e_rdata = x_rd;
	assign e_ack   = x_ack && e_sel;
	wire        m_fb_ack;
	wire [31:0] m_fb_rdat;
	assign fb_ack  = fb_eng ? x_ack && !e_sel : m_fb_ack;
	assign fb_rdat = fb_eng ? x_rd : m_fb_rdat;
	wire [21:0] ef_addr22;
	assign ef_addr = ef_addr22[18:0];      // the 4 MB buffer, wrapped

	// the X server's colormap store: palette entry n sits at pixel
	// W*H + 0x20 + 0x30*n of the frame buffer; the entry goes straight to
	// the Bt459 palette (R, G, B in bytes 0-2, DoRed/Green/Blue in 3)
	wire        cp_we;
	wire [23:0] cp_adr;
	wire [31:0] cp_dat;
	// three register stages: W*H, the offset, then the index
	reg  [23:0] cp_wh, cp_off;
	reg         cp_we1;
	reg  [31:0] cp_dat1;
	always @(posedge clk) begin
		cp_wh   <= geom_ok ? geom[95:84] * geom[47:36] : 24'h140000;
		cp_we1  <= cp_we;
		cp_off  <= cp_adr - cp_wh - 24'h20;
		cp_dat1 <= cp_dat;
	end
	wire  [9:0] cp_u   = cp_off[13:4];             // 16-pixel units, 3 per entry
	wire  [9:0] cp_q   = cp_u / 10'd3;
	always @(posedge clk) begin
		cp_ok  <= cp_we1 && cp_off < 24'h3000 && cp_off[3:0] == 4'd0 &&
		          cp_q * 10'd3 == cp_u;
		cp_idx <= cp_q[7:0];
		cp_rgb <= {cp_dat1[7:0], cp_dat1[15:8], cp_dat1[23:16]};
		cp_en  <= {cp_dat1[24], cp_dat1[25], cp_dat1[26]};
	end

	// a clock at the start of each vertical blank
	wire        vs_s;
	reg         vs_q;
	vxt_vid_sync u_vs (.clk(clk), .d(bt_vs), .q(vs_s));
	always @(posedge clk) vs_q <= vs_s;
	wire        tick = vs_s && !vs_q;

	generate if (SPX_ENGINE) begin : g_eng
		vxt_spx_engine #(.SPX_DEBUG(SPX_DEBUG), .FIFO_EMPTY_BITS(0)) engine (
			.clk(clk), .reset(rst),
			.sel(x_sel), .wr(x_wr), .addr(x_addr), .be(x_be), .wdata(x_wd),
			.rdata(x_rd), .ack(x_ack), .hcap(pw_v), .irq(spx_irq), .tick(tick), .vbs(1'b0),
			.lego(1'b0), .lg_adr(22'd0), .lg_n(11'd0),
			.iw_req(), .iw_port(), .iw_d(), .iw_ack(1'b0),
			.speed(spx_speed), .fb_busy(ef_busy), .fb_burstcnt(ef_bc), .fb_addr(ef_addr22),
			.fb_dout(ef_dout), .fb_dout_ready(ef_rdy), .fb_rd(ef_rd),
			.fb_din(ef_din), .fb_be(ef_be), .fb_we(ef_we),
			.cmap_we(cp_we), .cmap_adr(cp_adr), .cmap_dat(cp_dat),
			.busy(e_busy), .dbg_unk_mpc(), .dbg_mpc(), .dbg_unk_reg(),
			.dbg_reg_addr()
		);
	end else begin : g_stub
		assign cp_we  = 1'b0;
		assign cp_adr = 24'd0;
		assign cp_dat = 32'd0;
		vxt_spx_stub engine (
			.clk(clk), .reset(rst),
			.sel(x_sel), .wr(x_wr), .addr(x_addr), .be(x_be), .wdata(x_wd),
			.rdata(x_rd), .ack(x_ack), .busy(e_busy), .irq(spx_irq), .tick(tick),
			.speed(spx_speed),
			.fb_rd(ef_rd), .fb_we(ef_we), .fb_addr(ef_addr22),
			.fb_burstcnt(ef_bc), .fb_din(ef_din), .fb_be(ef_be),
			.fb_busy(ef_busy), .fb_dout(ef_dout), .fb_dout_ready(ef_rdy),
			.dbg_unk_mpc(), .dbg_mpc(), .dbg_unk_reg(), .dbg_reg_addr()
		);
	end endgenerate

	vxt_spx_mem spx_mem (
		.clk(clk), .reset(rst),
		.vd_req(vd_req && !cfg_nospx), .vd_addr(vd_addr[21:2]),
		.vd_burst(vd_burst), .vd_rdata(spx_vd_rdata), .vd_ack(spx_vd_ack),
		.fb_stb(fb_go && !fb_eng), .fb_we(fb_we), .fb_adr(fb_adr),
		.fb_wdat(fb_wdat), .fb_sel(fb_sel), .fb_rdat(m_fb_rdat), .fb_ack(m_fb_ack),
		.eng_rd(ef_rd), .eng_we(ef_we), .eng_addr(ef_addr),
		.eng_burstcnt(ef_bc), .eng_din(ef_din), .eng_be(ef_be),
		.eng_busy(ef_busy), .eng_dout(ef_dout), .eng_dout_ready(ef_rdy),
		.ddr_busy(ddr_busy), .ddr_burstcnt(ddr_burstcnt), .ddr_addr(ddr_addr),
		.ddr_dout(ddr_dout), .ddr_dout_ready(ddr_dout_ready), .ddr_rd(ddr_rd),
		.ddr_din(ddr_din), .ddr_be(ddr_be), .ddr_we(ddr_we)
	);

	generate if (SPX_DEBUG != 0) begin : g_wlog
		// one entry per write reference, at its first clock (Bt459
		// writes included)
		wire wl_bt  = !cfg_nospx && adr_r[31:16] == 16'h39B1;
		wire wl_ref = stb && stb_r && (spx_hit || wl_bt) && we_r;
		reg  wl_seen;
		always @(posedge clk) wl_seen <= wl_ref;
		// reads logged with address bit 25 set, repeats of the last read
		// dropped (polling loops)
		wire        wl_rd  = stb && stb_r && spx_hit && !we_r && spx_ack && !pw_v;
		wire [55:0] wl_ent = wl_rd ? {1'b1, adr_r[24:2], spx_rdat} : {adr_r[25:2], wdat_r};
		wire        wl_w   = wl_ref && !wl_seen &&
		                     (adr_r[23:20] < 4'hB || adr_r[23:16] == 8'hB0 || wl_bt);
		reg  [55:0] wl_last;
		always @(posedge clk)
			if (wl_w || wl_rd) wl_last <= wl_ent;
		// not logged: TBC interrupt mask/status, FIFO pointer reads and
		// microcode loads (UCODE_HI/LO)
		wire        wl_tbc = adr_r[31:16] == 16'h39B0 && adr_r[15:10] == 6'd0;
		wire        wl_q   = wl_tbc && (adr_r[9:2] == 8'h05 || adr_r[9:2] == 8'h06 ||
		                     (!we_r && adr_r[9:2] >= 8'h11 && adr_r[9:2] <= 8'h13)) ||
		                     adr_r[31:20] == 12'h390 && adr_r[15:12] <= 4'd2 &&
		                     (adr_r[9:2] == 8'h4B || adr_r[9:2] == 8'hFE);
		vxt_spx_wlog wlog (
			.clk(clk), .reset(rst),
			.log(!wl_q && (wl_w || (wl_rd && wl_ent != wl_last))),
			.adr(wl_ent[55:32]), .dat(wl_ent[31:0]),
			.stb(stb && stb_r && wl_win), .we(we_r), .radr(adr_r[15:2]),
			.rdat(wl_rdat), .ack(wl_ack)
		);
	end else begin : g_nowlog
		assign wl_rdat = 32'd0;
		assign wl_ack  = 1'b0;
	end endgenerate
endmodule

`default_nettype wire
