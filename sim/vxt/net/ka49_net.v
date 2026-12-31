// Ethernet of the KA49: the SGEC and its way to the network.
//
//    registers --+                          +-- frame ring in DDRAM -- MiSTer Main
//                +-- vxt_sgec -- bytes -- vxt_netring
//    DMA slot ---+
//
// rdat is combinational and valid with go, as the address stands before it.
`default_nettype none
module ka49_net (
	input  wire        clk,
	input  wire        rst_pwr,             // power-up: the ring
	input  wire        rst, iorst,          // the CPU's; the board's IORESET, a level

	// registers, 20008000-2000803F
	input  wire        go, we,
	input  wire  [5:2] a,
	input  wire  [3:0] be,
	input  wire [31:0] d,
	output wire [31:0] rdat,
	output wire        irq,                 // level
	output wire [15:0] vec,

	// DMA slot
	output wire        d_stb, d_we,
	output wire [29:0] d_adr,
	output wire [31:0] d_dat,
	output wire  [3:0] d_sel,
	input  wire        d_ack, d_err,
	input  wire [31:0] d_rdat,

	// network: 0 off, 1 eth0, 2 eth1, 3 wlan0, 4 tap0, 5 macvlan
	input  wire  [2:0] iface,
	input  wire        mac_ok,              // mac is settled
	input  wire [47:0] mac,
	output wire        main_mac_ok,
	output wire [47:0] main_mac,            // the address Main uses

	// DDRAM, a master of vxt_ddr_arb
	input  wire        nt_busy,
	output wire  [7:0] nt_burstcnt,
	output wire [28:0] nt_addr,
	input  wire [63:0] ddr_dout,
	input  wire        nt_dout_ready,
	output wire        nt_rd, nt_we,
	output wire [63:0] nt_din,
	output wire  [7:0] nt_be
);
	wire        tx_v, tx_l, tx_r, rx_v, rx_l, rx_room, dma_req;
	wire  [7:0] tx_d, rx_d;
	wire [31:2] adr;

	// a reference under way when the SGEC is reset still gets its answer
	reg         old;
	initial old = 1'b0;
	always @(posedge clk) old <= !rst && (old || iorst && dma_req) && !d_ack;
	assign d_stb = dma_req || old;
	assign d_adr = {adr[29:2], 2'b00};

	wire        sg_rst = rst || iorst;
	vxt_sgec sgec (.clk(clk), .reset(sg_rst), .sel(go), .wr(we), .addr(a), .be(be), .wdata(d), .rdata(rdat), .ack(),
		.irq(irq), .ivec(vec), .ipl(),
		.dma_req(dma_req), .dma_wr(d_we), .dma_addr(adr), .dma_be(d_sel), .dma_wdata(d_dat), .dma_rdata(d_rdat),
		.dma_ack(d_ack && !old), .dma_err(d_err),
		.tx_valid(tx_v), .tx_data(tx_d), .tx_last(tx_l), .tx_ready(tx_r), .rx_valid(rx_v), .rx_data(rx_d), .rx_last(rx_l), .rx_room(rx_room));

	vxt_netring #(.BASE(29'h0608_0000)) ring (.clk(clk), .reset(rst_pwr), .enable(iface != 3'd0), .iface(iface),
		.mac_ok(mac_ok), .mac(mac), .main_mac_ok(main_mac_ok), .main_mac(main_mac),
		.tx_valid(tx_v), .tx_data(tx_d), .tx_last(tx_l), .tx_abort(sg_rst), .tx_ready(tx_r),
		.rx_valid(rx_v), .rx_data(rx_d), .rx_last(rx_l), .rx_room(rx_room),
		.ddr_busy(nt_busy), .ddr_burstcnt(nt_burstcnt), .ddr_addr(nt_addr), .ddr_dout(ddr_dout), .ddr_dout_ready(nt_dout_ready),
		.ddr_rd(nt_rd), .ddr_din(nt_din), .ddr_be(nt_be), .ddr_we(nt_we));
endmodule
`default_nettype wire
