// Bench top: the Ethernet block behind the DMA arbiter, another device on
// slot 0. bad: a RAM entry was used that was read while, or in the clock
// after, it was written; bit 7: a DMA request dropped before its answer.
`default_nettype none
module net_tb (
	input  wire        clk, rst_pwr, rst, iorst,
	input  wire        go, we,
	input  wire  [5:2] a,
	input  wire  [3:0] be,
	input  wire [31:0] d,
	output wire [31:0] rdat,
	output wire        irq,
	output wire [15:0] vec,
	input  wire        o_stb, o_we,
	input  wire [29:0] o_adr,
	input  wire [31:0] o_dat,
	input  wire  [3:0] o_sel,
	output wire        o_ack,
	output wire        m_err,
	output wire [31:0] m_rdat,
	output wire        d_stb, d_we,
	output wire [29:0] d_adr,
	output wire [31:0] d_dat,
	output wire  [3:0] d_sel,
	input  wire        d_ack, d_err,
	input  wire [31:0] d_rdat,
	input  wire  [2:0] iface,
	input  wire        mac_ok,
	input  wire [47:0] mac,
	output wire        main_mac_ok,
	output wire [47:0] main_mac,
	input  wire        nt_busy,
	output wire  [7:0] nt_burstcnt,
	output wire [28:0] nt_addr,
	input  wire [63:0] ddr_dout,
	input  wire        nt_dout_ready,
	output wire        nt_rd, nt_we,
	output wire [63:0] nt_din,
	output wire  [7:0] nt_be,
	output reg   [7:0] bad
);
	wire  [1:0] m_ack;
	wire        s_stb, s_we;
	wire [29:0] s_adr;
	wire [31:0] s_dat;
	wire  [3:0] s_sel;
	assign o_ack = m_ack[0];
	ka49_dma #(.N(2)) dma (.clk(clk), .rst(rst), .m_stb({s_stb, o_stb}), .m_we({s_we, o_we}), .m_adr({s_adr, o_adr}), .m_dat({s_dat, o_dat}),
		.m_sel({s_sel, o_sel}), .m_ack(m_ack), .m_err(m_err), .m_rdat(m_rdat), .d_stb(d_stb), .d_we(d_we), .d_adr(d_adr), .d_dat(d_dat),
		.d_sel(d_sel), .d_ack(d_ack), .d_err(d_err), .d_rdat(d_rdat));
	ka49_net u (.clk(clk), .rst_pwr(rst_pwr), .rst(rst), .iorst(iorst), .go(go), .we(we), .a(a), .be(be), .d(d), .rdat(rdat),
		.irq(irq), .vec(vec), .d_stb(s_stb), .d_we(s_we), .d_adr(s_adr), .d_dat(s_dat), .d_sel(s_sel), .d_ack(m_ack[1]), .d_err(m_err),
		.d_rdat(m_rdat), .iface(iface), .mac_ok(mac_ok), .mac(mac), .main_mac_ok(main_mac_ok), .main_mac(main_mac),
		.nt_busy(nt_busy), .nt_burstcnt(nt_burstcnt), .nt_addr(nt_addr), .ddr_dout(ddr_dout), .nt_dout_ready(nt_dout_ready),
		.nt_rd(nt_rd), .nt_we(nt_we), .nt_din(nt_din), .nt_be(nt_be));

	// w: written now, at wa; hit(ra): that entry now or a clock ago
	reg        h2, held;
	reg  [6:0] w1, q;
	reg [11:0] a0, a1, a2, a3, a4, a5, a6;
	wire       wl = u.sgec.state == 5'd8 && u.sgec.dma_ack && !u.sgec.tx_setup && !u.sgec.tx_le && u.sgec.td1[9];
	wire       wr = u.sgec.ri_end && u.sgec.ri_accept;
	wire [6:0] w = {u.ring.rxb_we, u.ring.txb_we, u.sgec.flt_we, wr, wl, u.sgec.rf_we, u.sgec.tf_we};
	wire [11:0] r0 = {1'b0, u.sgec.tf_rptr_d[10:0]}, r1 = {1'b0, u.sgec.rf_rptr_d[10:0]}, r2 = {8'd0, u.sgec.txl_rptr[3:0]}, r3 = {8'd0, u.sgec.rxl_rptr[3:0]},
	            r4 = {8'd0, u.sgec.cmp_idx}, r5 = {4'd0, u.ring.txb_ra}, r6 = {4'd0, u.ring.rs_j[10:3]};
	wire [11:0] n0 = {1'b0, u.sgec.tf_wptr[10:0]}, n1 = {1'b0, u.sgec.rf_wptr[10:0]}, n2 = {8'd0, u.sgec.txl_wptr[3:0]}, n3 = {8'd0, u.sgec.rxl_wptr[3:0]},
	            n4 = {8'd0, u.sgec.flt_waddr}, n5 = {4'd0, u.ring.cap_cnt[10:3]}, n6 = {4'd0, u.ring.k};
	wire [6:0] h = {w[6] && n6 == r6 || w1[6] && a6 == r6, w[5] && n5 == r5 || w1[5] && a5 == r5, w[4] && n4 == r4 || w1[4] && a4 == r4,
	                w[3] && n3 == r3 || w1[3] && a3 == r3, w[2] && n2 == r2 || w1[2] && a2 == r2, w[1] && n1 == r1 || w1[1] && a1 == r1,
	                w[0] && n0 == r0 || w1[0] && a0 == r0};
	always @(posedge clk) begin
		w1 <= w; q <= h;
		held <= s_stb && !m_ack[1] && !rst;
		bad[7] <= held && !s_stb && !rst;
		a0 <= n0; a1 <= n1; a2 <= n2; a3 <= n3; a4 <= n4; a5 <= n5; a6 <= n6;
		bad[0] <= q[0] && u.sgec.dr_xfer && u.sgec.dr_data_ph;
		bad[1] <= q[1] && u.sgec.rx_pop;
		h2 <= h[2] && !u.sgec.dr_act;
		bad[2] <= h2 && u.sgec.dr_act;
		bad[3] <= h[3] && (u.sgec.state == 5'd12 && !u.sgec.r_ca || u.sgec.state == 5'd9 && !u.sgec.dma_rdata[31]) && u.sgec.dma_ack && !u.sgec.rx_in_frame && u.sgec.rxl_rdy;
		bad[4] <= q[4] && u.sgec.cmp_v && u.sgec.rs == 2'd1;
		bad[5] <= q[5] && u.ring.state == 4'd5 && u.ring.acc;
		bad[6] <= q[6] && u.ring.s1_v && u.ring.rs_len > 11'd19;
	end
endmodule
`default_nettype wire
