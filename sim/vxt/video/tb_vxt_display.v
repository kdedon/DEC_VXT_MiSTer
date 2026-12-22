// Test top: vxt_video feeding vxt_bt459.
`default_nettype none

module tb_vxt_display (
    input  wire        clk,
    input  wire        clk_pix,
    input  wire        reset,
    input  wire [2:0]  variant,
    input  wire        rb,
    input  wire        sel,
    input  wire        wr,
    input  wire [15:2] addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output wire [31:0] rdata,
    output wire        ack,
    output wire        dma_req,
    output wire [31:2] dma_addr,
    output wire [7:0]  dma_burst,
    input  wire [63:0] dma_rdata,
    input  wire        dma_ack,
    output wire        fetch_late,
    output wire [7:0]  r,
    output wire [7:0]  g,
    output wire [7:0]  b,
    output wire        de_o,
    output wire        hs_o,
    output wire        vs_o
);
    wire [1:0]  vmode;
    wire        planes2, grey, hires;
    wire [7:0]  pix;
    wire [11:0] x, y;
    wire        de, hs, vs;
    wire        irq, dma_wr;
    wire [3:0]  dma_be;
    wire [31:0] dma_wdata;

    vxt_vid_variant u_var (
        .variant(variant), .rb(rb), .vmode(vmode), .planes2(planes2),
        .grey(grey), .hires(hires)
    );

    vxt_video u_video (
        .clk(clk), .reset(reset), .vmode(vmode), .fb_base(30'h0004_0000),
        .mono(1'b0), .scaled(1'b0), .tim(84'd0), .fg(8'hFF), .bg(8'h00),
        .cur_cmd(16'd0), .cur_x(12'd0), .cur_y(12'd0), .cur_we(1'b0),
        .cur_wa(5'd0), .cur_wd(16'd0), .cur_b3(1'b0), .mon_id(4'd3),
        .ext_ok(1'b0), .ext_geom(96'd0),
        .dma_req(dma_req), .dma_wr(dma_wr), .dma_addr(dma_addr),
        .dma_be(dma_be), .dma_wdata(dma_wdata), .dma_burst(dma_burst),
        .dma_rdata(dma_rdata), .dma_ack(dma_ack), .fetch_late(fetch_late),
        .clk_pix(clk_pix), .pix(pix), .x(x), .y(y), .de(de), .hs(hs), .vs(vs)
    );

    wire iw_ack;
    vxt_bt459 u_dac (
        .clk(clk), .reset(reset), .sel(sel), .wr(wr), .addr(addr), .be(be),
        .wdata(wdata), .rdata(rdata), .ack(ack), .irq(irq),
        .ip_we(1'b0), .ip_idx(8'd0), .ip_rgb(24'd0), .ip_en(3'd0),
        .iw_req(1'b0), .iw_port(2'd0), .iw_d(8'd0), .iw_ack(iw_ack),
        .planes2(planes2), .grey(grey),
        .clk_pix(clk_pix), .pix(pix), .px(x), .py(y), .de(de), .hs(hs),
        .vs(vs), .r(r), .g(g), .b(b), .de_o(de_o), .hs_o(hs_o), .vs_o(vs_o)
    );
endmodule

`default_nettype wire
