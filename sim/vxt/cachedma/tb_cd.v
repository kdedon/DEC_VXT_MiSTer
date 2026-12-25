// tb_cd.v - the memory path under test: vax_cpuport (the CPU's fast
// path), vxt_io (CPU latch, vxt_sysmap, the grant g and the muxes of the
// memory port) and vax_cache, as vax_core.v connects them. The SGEC and
// video DMA masters are stubs (stubs.v) driven from tb_cd.cpp; the chain
// vcache/mmu is a delay of chain_dly clocks with vcache's byte lanes.
// The SDRAM side of the cache is modelled in tb_cd.cpp.

`default_nettype none

module tb_cd (
	input  wire        clk,
	input  wire        rst,

	// the CPU (vax_cpuport's CPU side)
	input  wire        cpu_stb,
	input  wire        cpu_we,
	input  wire [31:0] cpu_adr,
	input  wire [31:0] cpu_wdat,
	input  wire  [1:0] cpu_size,
	input  wire        cpu_pmem,
	input  wire        cpu_con,
	input  wire        mapen,
	input  wire        xl_fresh,
	input  wire  [4:0] xl_pfnlo,
	input  wire  [2:0] chain_dly,
	output wire        cpu_ack,
	output wire [31:0] cpu_rdat,

	// SGEC DMA (to stubs.v)
	input  wire        sg_req_i,
	input  wire        sg_wr_i,
	input  wire [31:2] sg_addr_i,
	input  wire  [3:0] sg_be_i,
	input  wire [31:0] sg_wdata_i,
	output wire        sg_ack_o,
	output wire [31:0] sg_rdata_o,

	// video DMA
	input  wire        vd_req_i,
	input  wire [31:2] vd_addr_i,
	input  wire  [7:0] vd_burst_i,
	output wire        vd_ack_o,
	output wire [31:0] vd_rdata_o,

	// the cache's SDRAM side
	output wire        c_req,
	output wire        c_we,
	output wire [22:0] c_adr,
	output wire [31:0] c_dat,
	output wire  [3:0] c_sel,
	input  wire        c_done,
	output wire        c_nxt_v,
	output wire [22:0] c_nxt_adr,
	output wire [31:0] c_nxt_dat,
	output wire  [3:0] c_nxt_sel,
	input  wire [31:0] c_rdat,
	input  wire  [1:0] c_ridx,
	input  wire        c_rstb,

	input  wire        dis,

	// observation
	output wire  [1:0] d_g,
	output wire        d_mstb,
	output wire        d_mwe,
	output wire [31:0] d_madr,
	output wire [21:0] d_mpre,
	output wire [31:0] d_mwdat,
	output wire  [3:0] d_msel,
	output wire        d_mack,
	output wire [31:0] d_mrdat,
	output wire  [2:0] d_cstate,
	output wire [11:0] d_ixq,
	output wire        d_fstb,
	output wire        d_ffwd,
	output wire        d_fack,
	output wire        d_fmiss,
	output wire        d_fwe,
	output wire [22:0] d_fla,
	output wire [11:0] d_frix,
	output wire        d_iostb,
	output wire [31:0] d_ioadr,
	output wire        d_ioack,
	output wire        d_wbv,
	output wire        d_dw
);

	// --------------------------------------------------- CPU port
	wire        vc_stb, vc_ack;
	wire [31:0] vc_rdat;
	wire [31:0] mem_ident;
	wire [22:0] f_la;
	wire [11:0] f_rix;
	wire        f_stb, f_we, f_fwd, f_ack, f_miss;
	wire [31:0] f_dat, f_rdat;
	wire  [3:0] f_sel;

	vax_cpuport #(.AB(23), .IDXB(10)) cport (
		.clk(clk), .rst(rst),
		.stb(cpu_stb), .we(cpu_we), .adr(cpu_adr), .wdat(cpu_wdat),
		.size(cpu_size), .pmem(cpu_pmem), .probe(1'b0), .con(cpu_con),
		.ack(cpu_ack), .rdat(cpu_rdat),
		.vc_stb(vc_stb), .vc_ack(vc_ack), .vc_rdat(vc_rdat),
		.mapen(mapen), .mem_ident(mem_ident),
		.xl_fresh(xl_fresh), .xl_ok(1'b1), .xl_pa(cpu_adr[29:0]), .xl_pfnlo(xl_pfnlo),
		.f_la(f_la), .f_rix(f_rix), .f_stb(f_stb), .f_we(f_we), .f_dat(f_dat),
		.f_sel(f_sel), .f_fwd(f_fwd), .f_rdat(f_rdat), .f_ack(f_ack), .f_miss(f_miss)
	);

	// the chain (vcache + mmu): a delay, the byte lanes of a reference
	// inside one longword, identity translation
	reg [2:0] ccnt;
	initial ccnt = 3'd0;
	always @(posedge clk)
		ccnt <= !vc_stb ? 3'd0 : (ccnt == 3'd7) ? ccnt : ccnt + 3'd1;
	wire  [1:0] ioff  = cpu_pmem ? 2'd0 : cpu_adr[1:0];
	wire  [1:0] isz   = cpu_size[1] ? 2'd2 : cpu_size;
	wire  [3:0] imask = cpu_pmem ? 4'hF : ((isz == 2'd0 ? 4'b0001 : isz == 2'd1 ? 4'b0011 : 4'b1111) << ioff);
	wire        io_stb = vc_stb && ccnt >= chain_dly;
	wire [31:0] io_rdat;
	wire        io_ack;
	assign vc_ack  = io_ack;
	assign vc_rdat = io_ack ? (io_rdat >> {ioff, 3'b000}) : 32'd0;

	// --------------------------------------------------- vxt_io
	wire        mem_stb, mem_we, mem_ack;
	wire [31:0] mem_adr, mem_wdat, mem_rdat;
	wire [21:0] mem_pre;
	wire  [3:0] mem_sel;

	vxt_io #(.MEMMB(18), .SPX_ENGINE(0)) io (
		.clk(clk), .rst(rst), .niaddr(48'h08002B000001),
		.stb(io_stb), .we(cpu_we), .adr({cpu_adr[31:2], 2'b00}),
		.wdat(cpu_wdat << {ioff, 3'b000}), .sel(imask),
		.rdat(io_rdat), .ack(io_ack), .mem_ident(mem_ident),
		.m_stb(mem_stb), .m_we(mem_we), .m_adr(mem_adr), .m_pre(mem_pre),
		.m_wdat(mem_wdat), .m_sel(mem_sel), .m_rdat(mem_rdat), .m_ack(mem_ack),
		.io_err(), .io_ipl(), .io_vec(), .io_iack(1'b0), .io_ihold(1'b0),
		.cfg_nospx(1'b1), .spx_mon(3'd0), .spx_grey(1'b0), .spx_speed(2'd0),
		.cfg_gfx(1'b1), .cfg_test(1'b0), .cfg_b3(1'b0), .cfg_b0(1'b0),
		.simm_cfg(6'd0), .mfb_id(4'd0), .leds(),
		.nv_addr(13'd0), .nv_we(1'b0), .nv_din(8'd0), .nv_dout(), .nv_cpu_wr(),
		.rxd(4'hF), .txd(), .con_hold(1'b0),
		.tx_valid(), .tx_data(), .tx_last(), .tx_ready(1'b1),
		.rx_valid(1'b0), .rx_data(8'd0), .rx_last(1'b0), .rx_room(),
		.ddr_busy(1'b0), .ddr_burstcnt(), .ddr_addr(), .ddr_dout(64'd0),
		.ddr_dout_ready(1'b0), .ddr_rd(), .ddr_din(), .ddr_be(), .ddr_we(),
		.vid_rst(1'b0), .vmode(2'd0), .scaled(1'b0), .clk_pix(clk),
		.vid_r(), .vid_g(), .vid_b(), .vid_de(), .vid_hs(), .vid_vs(),
		.trc_en(1'b0), .trc_istart(1'b0), .trc_halt(1'b0), .trc_intr(1'b0),
		.trc_oldpc(32'd0), .trc_oldpsl(32'd0), .trc_pc(32'd0), .trc_psl(32'd0),
		.trc_op(9'd0), .trc_haltcode(8'd0), .trc_stb(1'b0), .trc_we(1'b0),
		.trc_pmem(1'b0), .trc_adr(32'd0), .trc_ipr_we(1'b0), .trc_ipr_adr(7'd0),
		.trc_ipr_dat(32'd0)
	);

	assign sg_ack_o   = io.sg_ack;
	assign sg_rdata_o = io.sg_rdata;
	assign vd_ack_o   = io.vd_ack;
	assign vd_rdata_o = io.vd_rdata[31:0];

	// --------------------------------------------------- cache
	vax_cache #(.IDXB(10), .AB(23)) cache (
		.clk(clk), .rst(rst),
		.STB_I(mem_stb), .ADR_I(mem_adr), .PRE_I(mem_pre), .DIS_I(dis),
		.DAT_I(mem_wdat), .SEL_I(mem_sel), .WE_I(mem_we),
		.DAT_O(mem_rdat), .ACK_O(mem_ack),
		.F_LA(f_la), .F_RIX(f_rix), .F_STB(f_stb), .F_FWD(f_fwd), .F_WE(f_we),
		.F_DAT(f_dat), .F_SEL(f_sel), .F_DAT_O(f_rdat), .F_ACK(f_ack), .F_MISS(f_miss),
		.req(c_req), .req_we(c_we), .req_adr(c_adr), .req_dat(c_dat), .req_sel(c_sel),
		.req_done(c_done), .nxt_v(c_nxt_v), .nxt_adr(c_nxt_adr), .nxt_dat(c_nxt_dat),
		.nxt_sel(c_nxt_sel), .rd_dat(c_rdat), .rd_idx(c_ridx), .rd_stb(c_rstb),
		.stat_hit(), .stat_miss()
	);

	assign d_g      = io.g;
	assign d_mstb   = mem_stb;
	assign d_mwe    = mem_we;
	assign d_madr   = mem_adr;
	assign d_mpre   = mem_pre;
	assign d_mwdat  = mem_wdat;
	assign d_msel   = mem_sel;
	assign d_mack   = mem_ack;
	assign d_mrdat  = mem_rdat;
	assign d_cstate = cache.state;
	assign d_ixq    = cache.ix_q;
	assign d_fstb   = f_stb;
	assign d_ffwd   = f_fwd;
	assign d_fack   = f_ack;
	assign d_fmiss  = f_miss;
	assign d_fwe    = f_we;
	assign d_fla    = f_la;
	assign d_frix   = f_rix;
	assign d_iostb  = io_stb;
	assign d_ioadr  = {cpu_adr[31:2], 2'b00};
	assign d_ioack  = io_ack;
	assign d_wbv    = cache.wb_v;
	assign d_dw     = cache.dw;
endmodule

`default_nettype wire
