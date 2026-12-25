//============================================================================
//  vax_core.v - the VXT 2000 system: r-vax CPU (SOC personality), memory
//  path to the SDRAM, and the system logic (rtl/vxt/vxt_io.v).
//
//      cpu -+- vax_cpuport (fast path) --------------+
//           |                                        |
//           +- vcache (aligner) --- mmu --- vxt_io --+-- vax_cache (M10K) --- vax_sdram
//                                             |
//                                             +-- QSC, SGEC, Bt459, NVR, mono video
//
//  A second master (the HPS ROM loader or the power-on memory test) can
//  take the SDRAM over while the CPU is held in reset; dma_en switches the
//  controller between the two. The cache is reset with the CPU, so whatever
//  that master writes is visible afterwards.
//
//  Part of the MiSTer port of r-vax (VAX CPU in Verilog by Anders Magnusson).
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vax_core #(
	parameter CLK_HZ   = 50000000,
	parameter CACHEIDX = 10,         // 2^CACHEIDX lines of 16 bytes
	parameter MEMMB    = 18
) (
	input             clk,
	input             rst_mem,       // SDRAM controller reset (power-up only)
	input             rst_cpu,       // CPU and cache reset
	input      [47:0] niaddr,        // Ethernet station address
	output            mem_ready,
	input       [1:0] rdphase,      // SDRAM read capture phase

	// second bus master (loader / memory test), active while rst_cpu is held
	input             dma_en,
	input             dma_req,
	input             dma_we,
	input      [22:0] dma_adr,
	input      [31:0] dma_dat,
	input       [3:0] dma_sel,
	output            dma_done,
	output     [31:0] dma_rdat,
	output      [1:0] dma_ridx,
	output            dma_rstb,

	input             halt_req,      // external halt (OSD): one clock

	// VXT system
	input             cfg_gfx,
	input             cfg_test,
	input             cfg_b3,
	input             cfg_b0,
	input       [5:0] simm_cfg,
	input       [3:0] mfb_id,
	input             cfg_nospx,     // configuration <7>: no SPX board
	input       [2:0] spx_mon,       // SPX monitor code
	input             spx_grey,      // SPX greyscale monitor
	input       [1:0] spx_speed,     // SPX engine: 20 MHz, 25 MHz, full
	// SPX frame buffer (DDRAM master)
	input             ddr_busy,
	output      [7:0] ddr_burstcnt,
	output     [28:0] ddr_addr,
	input      [63:0] ddr_dout,
	input             ddr_dout_ready,
	output            ddr_rd,
	output     [63:0] ddr_din,
	output      [7:0] ddr_be,
	output            ddr_we,
	output      [7:0] leds,
	input      [12:0] nv_addr,
	input             nv_we,
	input       [7:0] nv_din,
	output      [7:0] nv_dout,
	output            nv_cpu_wr,
	input       [3:0] rxd,
	output      [3:0] txd,
	input             con_hold,
	output            net_tx_valid,
	output      [7:0] net_tx_data,
	output            net_tx_last,
	input             net_tx_ready,
	input             net_rx_valid,
	input       [7:0] net_rx_data,
	input             net_rx_last,
	output            net_rx_room,
	input             vid_rst,
	input       [1:0] vmode,
	input             scaled,
	input             clk_pix,
	output      [7:0] vid_r,
	output      [7:0] vid_g,
	output      [7:0] vid_b,
	output            vid_de,
	output            vid_hs,
	output            vid_vs,

	// fault finding (OSD), taken at processor initialization:
	// <0> cache off, <1> translation buffer off
	input       [1:0] diag,
	input             trace_en,      // instruction trace at 200F0000

	// performance counters
	output            stat_hit,
	output            stat_miss,
	output            cpu_halted,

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
	input      [15:0] sd_dq_i
);

	/* CPU */
	wire        mcheck;
	wire        io_err;
	wire  [4:0] io_ipl;
	wire [15:0] io_vec;
	wire        io_iack;
	wire        io_ihold;
	wire        tto_tx;
	wire [31:0] cpu_addr, cpu_wdata, cpu_rdata;
	wire        cpu_write, cpu_stb, cpu_ack;
	wire        cpu_pmem;
	wire  [1:0] cpu_size;
	wire        cpu_wint, cpu_probe, cpu_con;
	wire  [1:0] cpu_mode;
	wire        mmu_flt, mmu_tnv, mmu_prog;
	wire [31:0] mmu_va;
	wire  [2:0] mmu_par;
	wire        ipr_we;
	wire  [6:0] ipr_adr;
	wire [31:0] ipr_dat;
	wire        dbg_istart, dbg_halt, dbg_intr;
	wire [31:0] dbg_oldpc, dbg_oldpsl, dbg_pc, dbg_psl;
	wire  [8:0] dbg_op;
	wire  [7:0] dbg_haltcode;

	cpu #(.CLK_HZ(CLK_HZ)) cpu (
		.clk        (clk),
		.rst        (rst_cpu),

		.CPU_ADR_O  (cpu_addr),
		.CPU_DAT_O  (cpu_wdata),
		.CPU_WE_O   (cpu_write),
		.CPU_STB_O  (cpu_stb),
		.CPU_DAT_I  (cpu_rdata),
		.CPU_ACK_I  (cpu_ack),

		.CPU_SIZE_O (cpu_size),
		.CPU_PMEM_O (cpu_pmem),

		.CPU_WINT_O (cpu_wint),
		.CPU_PROBE_O(cpu_probe),
		.CPU_MODE_O (cpu_mode),
		.CPU_CON_O  (cpu_con),
		.CPU_MMF_I  (mmu_flt),
		.MMU_VA_I   (mmu_va),
		.MMU_PAR_I  (mmu_par),
		.MMU_TNV_I  (mmu_tnv),
		.MMU_PROG_I (mmu_prog),
		.IPR_WE_O   (ipr_we),
		.IPR_ADR_O  (ipr_adr),
		.IPR_DAT_O  (ipr_dat),

		.tto_tx     (tto_tx),
		.tti_rx     (1'b1),
		.halt_req   (halt_req),
		.con_boot   (1'b0),
		.CON_ROM_I  (1'b1),
		.cpu_halted (cpu_halted),
		.cpu_mcheck (mcheck),
		.dbg_istart (dbg_istart),
		.dbg_halt   (dbg_halt),
		.dbg_intr   (dbg_intr),
		.dbg_oldpc  (dbg_oldpc),
		.dbg_oldpsl (dbg_oldpsl),
		.dbg_pc     (dbg_pc),
		.dbg_psl    (dbg_psl),
		.dbg_op     (dbg_op),
		.dbg_haltcode(dbg_haltcode),

		.IO_ERR_I   (io_err),
		.IO_IPL_I   (io_ipl),
		.IO_VEC_I   (io_vec),
		.IO_IACK_O  (io_iack),
		.IO_IHOLD_O (io_ihold)
	);

	/*
	 * the CPU's port: the fast path to the cache, or the chain below
	 * (vax_cpuport.v)
	 */
	wire        vc_stb, vc_ack;
	wire [31:0] vc_rdata;
	wire        mapen;
	wire [31:0] mem_ident;
	wire [22:0] f_la;
	wire [CACHEIDX+1:0] f_rix;
	wire        xl_fresh, xl_ok;
	wire [29:0] xl_pa;
	wire  [4:0] xl_pfnlo;
	wire        f_stb, f_we, f_fwd, f_ack, f_miss;
	wire [31:0] f_dat, f_rdat;
	wire  [3:0] f_sel;

	vax_cpuport #(.AB(23), .IDXB(CACHEIDX)) cport (
		.clk       (clk),
		.rst       (rst_cpu),
		.stb       (cpu_stb),
		.we        (cpu_write),
		.adr       (cpu_addr),
		.wdat      (cpu_wdata),
		.size      (cpu_size),
		.pmem      (cpu_pmem),
		.probe     (cpu_probe),
		.con       (cpu_con),
		.ack       (cpu_ack),
		.rdat      (cpu_rdata),
		.vc_stb    (vc_stb),
		.vc_ack    (vc_ack),
		.vc_rdat   (vc_rdata),
		.mapen     (mapen),
		.mem_ident (mem_ident),
		.xl_fresh  (xl_fresh),
		.xl_ok     (xl_ok),
		.xl_pa     (xl_pa),
		.xl_pfnlo  (xl_pfnlo),
		.f_la      (f_la),
		.f_rix     (f_rix),
		.f_stb     (f_stb),
		.f_we      (f_we),
		.f_dat     (f_dat),
		.f_sel     (f_sel),
		.f_fwd     (f_fwd),
		.f_rdat    (f_rdat),
		.f_ack     (f_ack),
		.f_miss    (f_miss)
	);

	/* alignment unit: splits unaligned/partial accesses into longwords */
	wire        va_write, va_stb, va_ack;
	wire [31:0] va_addr, va_wdata, va_rdata;
	wire  [3:0] va_sel;

	vcache vcache (
		.clk        (clk),
		.rst        (rst_cpu),

		.IN_STB_I   (vc_stb),
		.IN_ADR_I   (cpu_addr),
		.IN_DAT_I   (cpu_wdata),
		.IN_WE_I    (cpu_write),
		.IN_DAT_O   (vc_rdata),
		.IN_ACK_O   (vc_ack),

		.in_passthru(cpu_pmem),
		.in_sz      (cpu_size),
		.in_mcheck  (mcheck),
		.in_flt     (mmu_flt),

		.UT_STB_O   (va_stb),
		.UT_ADR_O   (va_addr),
		.UT_DAT_O   (va_wdata),
		.UT_SEL_O   (va_sel),
		.UT_WE_O    (va_write),
		.UT_DAT_I   (va_rdata),
		.UT_ACK_I   (va_ack)
	);

	/* memory management: translation buffer, page table walks, faults */
	wire        bus_write, bus_stb, bus_ack;
	wire [31:0] bus_addr, bus_wdata, bus_rdata;
	wire  [3:0] bus_sel;

	mmu mmu (
		.clk        (clk),
		.rst        (rst_cpu),

		.IN_STB_I   (va_stb),
		.IN_WE_I    (va_write),
		.IN_ADR_I   (va_addr),
		.IN_DAT_I   (va_wdata),
		.IN_SEL_I   (va_sel),
		.IN_DAT_O   (va_rdata),
		.IN_ACK_O   (va_ack),

		.cpu_stb    (cpu_stb),
		.in_pmem    (cpu_pmem),
		.in_wint    (cpu_wint),
		.in_probe   (cpu_probe),
		.in_mode    (cpu_mode),
		.in_con     (cpu_con),
		.in_mcheck  (mcheck),
		.tb_off     (diag[1]),

		.ipr_we     (ipr_we),
		.ipr_adr    (ipr_adr),
		.ipr_dat    (ipr_dat),

		.flt        (mmu_flt),
		.flt_va     (mmu_va),
		.flt_par    (mmu_par),
		.flt_tnv    (mmu_tnv),
		.progress   (mmu_prog),
		.mapen_o    (mapen),
		.F_VA       (cpu_addr),
		.f_wr       (cpu_wint),
		.f_mode     (cpu_mode),
		.f_fresh    (xl_fresh),
		.f_ok       (xl_ok),
		.f_pa       (xl_pa),
		.f_pfnlo    (xl_pfnlo),

		.UT_STB_O   (bus_stb),
		.UT_WE_O    (bus_write),
		.UT_ADR_O   (bus_addr),
		.UT_DAT_O   (bus_wdata),
		.UT_SEL_O   (bus_sel),
		.UT_DAT_I   (bus_rdata),
		.UT_ACK_I   (bus_ack)
	);

	/* behind the MMU: the VXT system logic and the memory port */
	wire        mem_stb, mem_we, mem_ack;
	wire [31:0] mem_adr, mem_wdat, mem_rdat;
	wire [21:0] mem_pre;
	wire  [3:0] mem_sel;

	vxt_io #(.CLK_HZ(CLK_HZ), .MEMMB(MEMMB)) io (
		.clk      (clk),
		.rst      (rst_cpu),
		.niaddr   (niaddr),

		.stb      (bus_stb),
		.we       (bus_write),
		.adr      (bus_addr),
		.wdat     (bus_wdata),
		.sel      (bus_sel),
		.rdat     (bus_rdata),
		.ack      (bus_ack),
		.mem_ident(mem_ident),

		.m_stb    (mem_stb),
		.m_we     (mem_we),
		.m_adr    (mem_adr),
		.m_pre    (mem_pre),
		.m_wdat   (mem_wdat),
		.m_sel    (mem_sel),
		.m_rdat   (mem_rdat),
		.m_ack    (mem_ack),

		.io_err   (io_err),
		.io_ipl   (io_ipl),
		.io_vec   (io_vec),
		.io_iack  (io_iack),
		.io_ihold (io_ihold),

		.cfg_nospx(cfg_nospx),
		.spx_mon  (spx_mon),
		.spx_grey (spx_grey),
		.spx_speed(spx_speed),
		.ddr_busy (ddr_busy),
		.ddr_burstcnt(ddr_burstcnt),
		.ddr_addr (ddr_addr),
		.ddr_dout (ddr_dout),
		.ddr_dout_ready(ddr_dout_ready),
		.ddr_rd   (ddr_rd),
		.ddr_din  (ddr_din),
		.ddr_be   (ddr_be),
		.ddr_we   (ddr_we),
		.cfg_gfx  (cfg_gfx),
		.cfg_test (cfg_test),
		.cfg_b3   (cfg_b3),
		.cfg_b0   (cfg_b0),
		.simm_cfg (simm_cfg),
		.mfb_id   (mfb_id),
		.leds     (leds),
		.nv_addr  (nv_addr),
		.nv_we    (nv_we),
		.nv_din   (nv_din),
		.nv_dout  (nv_dout),
		.nv_cpu_wr(nv_cpu_wr),
		.rxd      (rxd),
		.txd      (txd),
		.con_hold (con_hold),
		.tx_valid (net_tx_valid),
		.tx_data  (net_tx_data),
		.tx_last  (net_tx_last),
		.tx_ready (net_tx_ready),
		.rx_valid (net_rx_valid),
		.rx_data  (net_rx_data),
		.rx_last  (net_rx_last),
		.rx_room  (net_rx_room),
		.vid_rst  (vid_rst),
		.vmode    (vmode),
		.scaled   (scaled),
		.clk_pix  (clk_pix),
		.vid_r    (vid_r),
		.vid_g    (vid_g),
		.vid_b    (vid_b),
		.vid_de   (vid_de),
		.vid_hs   (vid_hs),
		.vid_vs   (vid_vs),

		.trc_en       (trace_en),
		.trc_istart   (dbg_istart),
		.trc_halt     (dbg_halt),
		.trc_intr     (dbg_intr),
		.trc_oldpc    (dbg_oldpc),
		.trc_oldpsl   (dbg_oldpsl),
		.trc_pc       (dbg_pc),
		.trc_psl      (dbg_psl),
		.trc_op       (dbg_op),
		.trc_haltcode (dbg_haltcode),
		.trc_stb      (cpu_stb),
		.trc_we       (cpu_write),
		.trc_pmem     (cpu_pmem),
		.trc_adr      (cpu_addr),
		.trc_ipr_we   (ipr_we),
		.trc_ipr_adr  (ipr_adr),
		.trc_ipr_dat  (ipr_dat)
	);

	/* memory: the SDRAM (RAM and the ROM image, vxt_io.v) */

	wire        c_req, c_we;
	wire [22:0] c_adr;
	wire [31:0] c_dat;
	wire  [3:0] c_sel;

	/* SDRAM port arbitration nets (driven below) */
	wire        m_busy;
	wire        cache_done, cache_rstb;
	wire        m_done;
	wire [31:0] m_rdat;
	wire  [1:0] m_ridx;
	wire        m_rstb;
	wire        c_nxt_v;
	wire [22:0] c_nxt_adr;
	wire [31:0] c_nxt_dat;
	wire  [3:0] c_nxt_sel;

	vax_cache #(.IDXB(CACHEIDX), .AB(23)) cache (
		.clk      (clk),
		.rst      (rst_cpu),

		.STB_I    (mem_stb),
		.ADR_I    (mem_adr),
		.PRE_I    (mem_pre),
		.DIS_I    (diag[0]),
		.DAT_I    (mem_wdat),
		.SEL_I    (mem_sel),
		.WE_I     (mem_we),
		.DAT_O    (mem_rdat),
		.ACK_O    (mem_ack),

		.F_LA     (f_la),
		.F_RIX    (f_rix),
		.F_STB    (f_stb),
		.F_FWD    (f_fwd),
		.F_WE     (f_we),
		.F_DAT    (f_dat),
		.F_SEL    (f_sel),
		.F_DAT_O  (f_rdat),
		.F_ACK    (f_ack),
		.F_MISS   (f_miss),

		.req      (c_req),
		.req_we   (c_we),
		.req_adr  (c_adr),
		.req_dat  (c_dat),
		.req_sel  (c_sel),
		.req_done (cache_done),
		.nxt_v    (c_nxt_v),
		.nxt_adr  (c_nxt_adr),
		.nxt_dat  (c_nxt_dat),
		.nxt_sel  (c_nxt_sel),
		.rd_dat   (m_rdat),
		.rd_idx   (m_ridx),
		.rd_stb   (cache_rstb),

		.stat_hit (stat_hit),
		.stat_miss(stat_miss)
	);

	/*
	 * SDRAM port arbitration: the loader/memory test or the cache.
	 * The owner is latched when the controller accepts the request, so a
	 * transaction that was already in flight when dma_en changed still
	 * acknowledges the master that started it instead of the new one.
	 */
	wire        m_req = dma_en ? dma_req : c_req;
	wire        m_we  = dma_en ? dma_we  : c_we;
	wire [22:0] m_adr = dma_en ? dma_adr : c_adr;
	wire [31:0] m_dat = dma_en ? dma_dat : c_dat;
	wire  [3:0] m_sel = dma_en ? dma_sel : c_sel;

	reg         own_dma;
	initial     own_dma = 1'b0;
	always @(posedge clk)
		if (!m_busy) own_dma <= dma_en;      // latched with the request

	assign dma_done = own_dma & m_done;
	assign dma_rdat = m_rdat;
	assign dma_ridx = m_ridx;
	assign dma_rstb = own_dma & m_rstb;

	assign cache_done = ~own_dma & m_done;
	assign cache_rstb = ~own_dma & m_rstb;

	vax_sdram #(.CLK_HZ(CLK_HZ)) sdram (
		.clk      (clk),
		.rst      (rst_mem),
		.ready    (mem_ready),
		.rdphase  (rdphase),
		.busy     (m_busy),

		.req      (m_req),
		.req_we   (m_we),
		.req_adr  (m_adr),
		.req_dat  (m_dat),
		.req_sel  (m_sel),
		.req_done (m_done),
		.nxt_v    (c_nxt_v & ~own_dma),     // only the cache's writes follow
		.nxt_adr  (c_nxt_adr),
		.nxt_dat  (c_nxt_dat),
		.nxt_sel  (c_nxt_sel),
		.rd_dat   (m_rdat),
		.rd_idx   (m_ridx),
		.rd_stb   (m_rstb),

		.sd_a     (sd_a),
		.sd_ba    (sd_ba),
		.sd_ncs   (sd_ncs),
		.sd_nras  (sd_nras),
		.sd_ncas  (sd_ncas),
		.sd_nwe   (sd_nwe),
		.sd_dqml  (sd_dqml),
		.sd_dqmh  (sd_dqmh),
		.sd_dq_o  (sd_dq_o),
		.sd_dq_oe (sd_dq_oe),
		.sd_dq_i  (sd_dq_i)
	);


endmodule

`default_nettype wire
