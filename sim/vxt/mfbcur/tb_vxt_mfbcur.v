// Test top: vxt_mfb (cursor registers) feeding vxt_video in mono mode.
`default_nettype none

module tb_vxt_mfbcur (
    input  wire        clk,
    input  wire        clk_pix,
    input  wire        reset,
    input  wire [83:0] tim,
    input  wire        cur_b3,
    input  wire [3:0]  mon_id,
    input  wire        sel,
    input  wire        wr,
    input  wire [8:2]  addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output wire [31:0] rdata,
    output wire        ack,
    output wire        dma_req,
    output wire [31:2] dma_addr,
    output wire [7:0]  dma_burst,
    input  wire [63:0] dma_rdata,
    input  wire        dma_ack,
    output wire [7:0]  pix,
    output wire        de,
    output wire        hs,
    output wire        vs
);
    wire [7:0]  fg, bg;
    wire [15:0] cur_cmd, cur_wd;
    wire [11:0] cur_x, cur_y, x, y;
    wire [4:0]  cur_wa;
    wire        cur_we, dma_wr, fetch_late;
    wire [3:0]  dma_be;
    wire [31:0] dma_wdata;

    vxt_mfb u_mfb (
        .clk(clk), .reset(reset), .sel(sel), .wr(wr), .addr(addr), .be(be),
        .wdata(wdata), .rdata(rdata), .ack(ack), .fg(fg), .bg(bg),
        .cur_cmd(cur_cmd), .cur_x(cur_x), .cur_y(cur_y),
        .cur_we(cur_we), .cur_wa(cur_wa), .cur_wd(cur_wd)
    );

    vxt_video u_video (
        .clk(clk), .reset(reset), .vmode(2'd2), .fb_base(30'h0004_0000),
        .mono(1'b1), .scaled(1'b0), .tim(tim), .fg(fg), .bg(bg),
        .cur_cmd(cur_cmd), .cur_x(cur_x), .cur_y(cur_y),
        .cur_we(cur_we), .cur_wa(cur_wa), .cur_wd(cur_wd),
        .cur_b3(cur_b3), .mon_id(mon_id),
        .ext_ok(1'b0), .ext_geom(96'd0),
        .dma_req(dma_req), .dma_wr(dma_wr), .dma_addr(dma_addr),
        .dma_be(dma_be), .dma_wdata(dma_wdata), .dma_burst(dma_burst),
        .dma_rdata(dma_rdata), .dma_ack(dma_ack), .fetch_late(fetch_late),
        .clk_pix(clk_pix), .pix(pix), .x(x), .y(y), .de(de), .hs(hs), .vs(vs)
    );
endmodule

`default_nettype wire
