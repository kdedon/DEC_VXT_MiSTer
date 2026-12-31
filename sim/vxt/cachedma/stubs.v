// Stand-ins for vxt_sgec and vxt_video with the same ports: their DMA
// masters are driven by tb_cd.cpp through tb_cd's ports (upward
// references), so vxt_io's real arbitration sees random traffic.

`default_nettype none

module vxt_sgec (
	input  wire        clk,
	input  wire        reset,
	input  wire        sel,
	input  wire        wr,
	input  wire [5:2]  addr,
	input  wire [3:0]  be,
	input  wire [31:0] wdata,
	output wire [31:0] rdata,
	output wire        ack,
	output wire        irq,
	output wire [15:0] ivec,
	output wire [1:0]  ipl,
	output wire        dma_req,
	output wire        dma_wr,
	output wire [31:2] dma_addr,
	output wire [3:0]  dma_be,
	output wire [31:0] dma_wdata,
	input  wire [31:0] dma_rdata,
	input  wire        dma_ack,
	input  wire        dma_err,
	output wire        tx_valid,
	output wire [7:0]  tx_data,
	output wire        tx_last,
	input  wire        tx_ready,
	input  wire        rx_valid,
	input  wire [7:0]  rx_data,
	input  wire        rx_last,
	output wire        rx_room
);
	assign rdata = 32'd0;
	assign ack = 1'b0;
	assign irq = 1'b0;
	assign ivec = 16'd0;
	assign ipl = 2'd0;
	assign dma_req   = tb_cd.sg_req_i;
	assign dma_wr    = tb_cd.sg_wr_i;
	assign dma_addr  = tb_cd.sg_addr_i;
	assign dma_be    = tb_cd.sg_be_i;
	assign dma_wdata = tb_cd.sg_wdata_i;
	assign tx_valid = 1'b0;
	assign tx_data = 8'd0;
	assign tx_last = 1'b0;
	assign rx_room = 1'b1;
endmodule

module vxt_video #(
	parameter BURST = 255,
	parameter CUR_DX = 35,
	parameter CUR_DY = 3
) (
	input  wire        clk,
	input  wire        reset,
	input  wire [1:0]  vmode,
	input  wire [31:2] fb_base,
	input  wire        mono,
	input  wire        scaled,
	input  wire [83:0] tim,
	input  wire [7:0]  fg,
	input  wire [7:0]  bg,
	input  wire [15:0] cur_cmd,
	input  wire [11:0] cur_x,
	input  wire [11:0] cur_y,
	input  wire        cur_we,
	input  wire [4:0]  cur_wa,
	input  wire [15:0] cur_wd,
	input  wire        cur_b3,
	input  wire [3:0]  mon_id,
	input  wire        ext_ok,
	input  wire [95:0] ext_geom,
	output wire        dma_req,
	output wire        dma_wr,
	output wire [31:2] dma_addr,
	output wire [3:0]  dma_be,
	output wire [31:0] dma_wdata,
	output wire [7:0]  dma_burst,
	input  wire [63:0] dma_rdata,
	input  wire        dma_ack,
	output wire        fetch_late,
	input  wire        clk_pix,
	output wire [7:0]  pix,
	output wire [11:0] x,
	output wire [11:0] y,
	output wire        de,
	output wire        hs,
	output wire        vs
);
	assign dma_req   = tb_cd.vd_req_i;
	assign dma_addr  = tb_cd.vd_addr_i;
	assign dma_burst = tb_cd.vd_burst_i;
	assign dma_wr = 1'b0;
	assign dma_be = 4'hF;
	assign dma_wdata = 32'd0;
	assign fetch_late = 1'b0;
	assign pix = 8'd0;
	assign x = 12'd0;
	assign y = 12'd0;
	assign de = 1'b0;
	assign hs = 1'b0;
	assign vs = 1'b0;
endmodule

`default_nettype wire
