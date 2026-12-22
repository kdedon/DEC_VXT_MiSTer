// tb_spxmem.v - vxt_spx_engine through vxt_spx_mem into the DDRAM model:
// a 16x4 fill (placed at DSTPIX, the engine's semantics), then the frame
// buffer is checked: the 4 rows of 16 pixels and nothing else.
`timescale 1ns/1ps
`default_nettype none
module tb_spxmem;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;

	reg         sel = 0, wr = 0;
	reg  [24:2] addr = 0;
	reg  [31:0] wdata = 0;
	wire [31:0] rdata;
	wire        ack;
	wire        f_rd, f_we, f_busy, f_rdy;
	wire [21:0] f_addr;
	wire  [7:0] f_bc, f_be;
	wire [63:0] f_din, f_dout;
	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;

	vxt_spx_engine eng (
		.clk(clk), .reset(rst), .sel(sel), .wr(wr), .addr(addr), .be(4'hF),
		.wdata(wdata), .rdata(rdata), .ack(ack), .hcap(1'b0), .irq(), .tick(1'b0), .vbs(1'b0),
		.lego(1'b0), .lg_adr(22'd0), .lg_n(11'd0), .iw_req(), .iw_port(), .iw_d(), .iw_ack(1'b0),
		.speed(2'd2),
		.fb_busy(f_busy), .fb_burstcnt(f_bc), .fb_addr(f_addr), .fb_dout(f_dout),
		.fb_dout_ready(f_rdy), .fb_rd(f_rd), .fb_din(f_din), .fb_be(f_be), .fb_we(f_we),
		.cmap_we(), .cmap_adr(), .cmap_dat(),
		.busy(), .dbg_unk_mpc(), .dbg_mpc(), .dbg_unk_reg(), .dbg_reg_addr()
	);
	vxt_spx_mem mem (
		.clk(clk), .reset(rst),
		.vd_req(1'b0), .vd_addr(20'd0), .vd_burst(8'd0), .vd_rdata(), .vd_ack(),
		.fb_stb(1'b0), .fb_we(1'b0), .fb_adr(20'd0), .fb_wdat(32'd0), .fb_sel(4'd0),
		.fb_rdat(), .fb_ack(),
		.eng_rd(f_rd), .eng_we(f_we), .eng_addr(f_addr[18:0]), .eng_burstcnt(f_bc),
		.eng_din(f_din), .eng_be(f_be), .eng_busy(f_busy), .eng_dout(f_dout),
		.eng_dout_ready(f_rdy),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we)
	);
	ddr_model ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	// pa is the physical address (0x38000000 window base)
	task w(input [31:0] pa, input [31:0] d);
		begin
			@(posedge clk); sel <= 1; wr <= 1; addr <= pa[24:2]; wdata <= d;
			@(posedge clk); while (!ack) @(posedge clk);
			sel <= 0; wr <= 0; @(posedge clk);
		end
	endtask
	reg [31:0] q;
	task r(input [31:0] pa);
		begin
			@(posedge clk); sel <= 1; wr <= 0; addr <= pa[24:2];
			@(posedge clk); while (!ack) @(posedge clk);
			q = rdata; sel <= 0; @(posedge clk);
		end
	endtask
	task waitdone;
		integer n;
		begin
			q = 0; n = 0;
			while (!q[8] && n < 100000) begin r(32'h39302100); n = n + 1; end
			$display("done after %0d polls (STATUS %08x)", n, q);
			w(32'h39302100, 32'h100);
		end
	endtask
	function [7:0] px(input integer x, input integer y);
		reg [63:0] qw;
		begin
			qw = ddr.mem[(y * 1280 + x) >> 3];
			px = qw[8 * ((y * 1280 + x) & 7) +: 8];
		end
	endfunction

	integer x, y, bad;
	initial begin
		repeat (5) @(posedge clk); rst <= 0;
		// fill 16x4 at (100,10) with 0xFF, as the ROM's clear (MPC 0x2019)
		w(32'h393021ec, 32'h848a4608);
		w(32'h393021d0, 32'h00640000); w(32'h393021d4, 32'h000a0000);
		w(32'h393021d8, 32'h00740000); w(32'h393021dc, 32'h000e0000);
		w(32'h393021e8, 32'h05000500); w(32'h39302270, 32'h20102003);
		w(32'h393021e0, 32'h3f000000); w(32'h393020e0, 32'hff000000);
		w(32'h39302260, 32'hffffffff); w(32'h393021f0, 32'hffffffff);
		w(32'h393021fc, 32'h00002019);
		waitdone;
		bad = 0;
		for (y = 0; y < 6; y = y + 1)
			for (x = 0; x < 24; x = x + 1)
				if ((px(x, y) == 8'hFF) != (x < 16 && y < 4)) bad = bad + 1;
		for (x = 0; x < 524288; x = x + 1)
			if (ddr.mem[x] != 64'd0 && !((x % 160) < 2 && x / 160 < 4)) bad = bad + 1;
		$display("%s: %0d wrong", bad == 0 ? "PASS" : "FAIL", bad);
		$finish;
	end
endmodule
`default_nettype wire
