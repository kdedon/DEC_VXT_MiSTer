// tb_vdrop.v - vxt_spx_mem video fetch: a burst abandoned by dropping
// vd_req (a scan-out reset) before its data is in, then a new burst at
// another address must return that address's data.
`timescale 1ns/1ps
`default_nettype none
module tb_vdrop;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;

	reg         vd_req = 0;
	reg  [21:2] vd_addr = 0;
	wire [63:0] vd_rdata;
	wire        vd_ack;
	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;

	vxt_spx_mem #(.FB_BASE(29'h0)) mem (
		.clk(clk), .reset(rst),
		.vd_req(vd_req), .vd_addr(vd_addr), .vd_burst(8'd200), .vd_rdata(vd_rdata), .vd_ack(vd_ack),
		.fb_stb(1'b0), .fb_we(1'b0), .fb_adr(20'd0), .fb_wdat(32'd0), .fb_sel(4'd0),
		.fb_rdat(), .fb_ack(),
		.eng_rd(1'b0), .eng_we(1'b0), .eng_addr(19'd0), .eng_burstcnt(8'd0),
		.eng_din(64'd0), .eng_be(8'd0), .eng_busy(), .eng_dout(), .eng_dout_ready(),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we)
	);
	ddr_model #(.LAT(30)) ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	// longword k of the frame buffer
	function [31:0] lw(input integer k);
		lw = 32'h5A00_0000 + k;
	endfunction
	integer i, n, bad = 0;
	initial begin
		for (i = 0; i < 512; i = i + 1)
			ddr.mem[i] = {lw(2 * i + 1), lw(2 * i)};
		repeat (4) @(negedge clk); rst = 0;
		// burst at qword 0, dropped while its read is still in flight
		vd_addr = 20'd0; vd_req = 1;
		repeat (8) @(negedge clk);
		vd_req = 0;
		@(negedge clk);
		// burst at qword 64
		vd_addr = 20'd128; vd_req = 1;
		n = 0;
		for (i = 0; i < 200 && n < 2000; ) begin
			@(posedge clk); #1;
			if (vd_ack) begin
				if (vd_rdata !== {lw(129 + 2 * i), lw(128 + 2 * i)}) begin
					if (bad < 4) $display("FAIL word %0d = %016x, want %08x%08x", i, vd_rdata,
					                      lw(129 + 2 * i), lw(128 + 2 * i));
					bad = bad + 1;
				end
				i = i + 1;
			end
			n = n + 1;
		end
		if (i < 200) begin $display("FAIL only %0d acks", i); bad = bad + 1; end
		if (bad == 0) $display("PASS"); else $display("FAIL %0d", bad);
		$finish;
	end
endmodule
`default_nettype wire
