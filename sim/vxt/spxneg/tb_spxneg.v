// tb_spxneg.v - vxt_io with the SPX engine: drawing that starts above
// row 0 of a pitch-100 pixmap (a fill at y = -2, a glyph from row -2) is
// clipped, not misplaced or dropped; in mono mode (no SPX) the frame
// buffer window answers and reads zero.
`timescale 1ns/1ps
`default_nettype none
module tb_spxneg;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;

	reg         stb = 0, we = 0, nospx = 0;
	reg  [3:0]  sel = 4'hF;
	reg  [31:0] adr = 0, wdat = 0;
	wire [31:0] rdat;
	wire        ack, err;
	reg         m_ack = 0;
	wire        m_stb;
	always @(posedge clk) m_ack <= m_stb && !m_ack;
	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;

	vxt_io io (
		.clk(clk), .rst(rst), .stb(stb), .we(we), .adr(adr), .wdat(wdat), .sel(sel),
		.niaddr(48'h08002B000000),
		.rdat(rdat), .ack(ack), .mem_ident(), .m_stb(m_stb), .m_we(), .m_adr(), .m_pre(),
		.m_wdat(), .m_sel(), .m_rdat(32'd0), .m_ack(m_ack), .io_err(err), .io_ipl(), .io_vec(),
		.io_iack(1'b0), .io_ihold(1'b0), .cfg_nospx(nospx), .spx_mon(3'd0), .spx_grey(1'b0), .spx_speed(2'd2),
		.cfg_gfx(1'b1), .cfg_test(1'b0), .cfg_b3(1'b0), .cfg_b0(1'b0), .simm_cfg(6'd0),
		.mfb_id(4'd1), .leds(), .nv_addr(13'd0), .nv_we(1'b0), .nv_din(8'd0), .nv_dout(),
		.nv_cpu_wr(), .rxd(4'hF), .txd(), .con_hold(1'b0), .tx_valid(), .tx_data(), .tx_last(), .tx_ready(1'b1),
		.rx_valid(1'b0), .rx_data(8'd0), .rx_last(1'b0),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we),
		.vid_rst(1'b0), .vmode(2'd1), .scaled(1'b0), .clk_pix(clk), .vid_r(), .vid_g(), .vid_b(),
		.vid_de(), .vid_hs(), .vid_vs(), .trc_en(1'b0), .trc_istart(1'b0),
		.trc_halt(1'b0), .trc_intr(1'b0),
		.trc_oldpc(32'd0), .trc_oldpsl(32'd0), .trc_pc(32'd0), .trc_psl(32'd0), .trc_op(9'd0),
		.trc_haltcode(8'd0), .trc_stb(1'b0), .trc_we(1'b0), .trc_pmem(1'b0), .trc_adr(32'd0),
		.trc_ipr_we(1'b0), .trc_ipr_adr(7'd0), .trc_ipr_dat(32'd0)
	);
	ddr_model ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	integer n, fails = 0;
	reg [31:0] q;
	reg        q_err;
	task bus(input w, input [3:0] s, input [31:0] a, input [31:0] d);
		begin
			@(posedge clk); stb <= 1; we <= w; adr <= a; wdat <= d; sel <= s;
			n = 0; q_err = 0;
			@(posedge clk); while (!ack && !err && n < 100000) begin @(posedge clk); n = n + 1; end
			q = rdat; q_err = err; stb <= 0; we <= 0;
			@(posedge clk); @(posedge clk);
		end
	endtask
	task idle; begin
		repeat (20) @(posedge clk);
		while (io.g_eng.engine.busy || io.pw_v) @(posedge clk);
		repeat (20) @(posedge clk);
	end endtask
	task check(input ok, input [8*56-1:0] what);
		if (!ok) begin $display("FAIL %0s", what); fails = fails + 1; end
		else $display("ok   %0s", what);
	endtask

	// pixmap: 100 x 50 at frame buffer byte PM, pitch 100
	localparam integer PM = 32'h180000, PW = 100, PH = 50;
	function [7:0] px(input integer x, input integer y);
		reg [63:0] qw;
		begin
			qw = ddr.mem[(PM + y * PW + x) >> 3];
			px = qw[8 * ((PM + y * PW + x) & 7) +: 8];
		end
	endfunction
	// pixels in the pixmap other than v inside [x0, x1) x [y0, y1), and
	// written beats around it
	integer bad, stray;
	task scan(input integer x0, input integer x1, input integer y0, input integer y1, input [7:0] v);
		integer x, y, k;
		begin
			bad = 0; stray = 0;
			for (y = 0; y < PH; y = y + 1)
				for (x = 0; x < PW; x = x + 1)
					if ((px(x, y) == v) != (x >= x0 && x < x1 && y >= y0 && y < y1)) bad = bad + 1;
			for (k = 0; k < 524288; k = k + 1)
				if (ddr.mem[k] != 0 && (k < PM / 8 || k >= (PM + PW * PH + 7) / 8) &&
				    !(k >= 32'h14A940 / 8 && k < 32'h14A9C0 / 8)) stray = stray + 1;
			$display("     %0d wrong pixels, %0d beats written outside", bad, stray);
		end
	endtask
	task clear; integer k; begin
		for (k = PM / 8; k < (PM + PW * PH + 7) / 8; k = k + 1) ddr.mem[k] = 64'd0;
	end endtask

	integer k;
	initial begin
		repeat (10) @(posedge clk); rst = 0;

		// X fill: GC fg 0x5A, depth 8, clip 100 x 50, then box (20, -2) 10 x 6
		bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 0);
		bus(1, 4'hF, 32'h39002270, 32'h00272003); bus(1, 4'hF, 32'h39002274, 32'h6010200F);
		bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
		bus(1, 4'hF, 32'h390011EC, 32'h848B4628);
		bus(1, 4'hF, 32'h39001260, 32'h5A5A5A5A); bus(1, 4'hF, 32'h39002264, 32'h01010101);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000 | PM);
		bus(1, 4'hF, 32'h390023E8, PW);
		bus(1, 4'hF, 32'h39002208, 0);
		bus(1, 4'hF, 32'h390023C0, 0);
		bus(1, 4'hF, 32'h390023C4, (PH << 16) | PW);
		bus(1, 4'hF, 32'h390011FC, 32'h6000); bus(1, 4'hF, 32'h3900D7A4, 32'h0004);
		bus(1, 4'hF, 32'h3900D330, (32'hFFFE << 16) | 20);
		bus(1, 4'hF, 32'h3900E324, (6 << 16) | 10);
		idle;
		scan(20, 30, 0, 4, 8'h5A);
		check(bad == 0 && stray == 0, "fill at y=-2 clipped to rows 0..3");

		// glyph: cell of all ones, advance 9, rows -2 .. 17, clip 100 x 50
		clear;
		for (k = 32'h14A940 / 8; k < 32'h14A9C0 / 8; k = k + 1) ddr.mem[k] = 64'hFFFFFFFF_FFFFFFFF;
		bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 0);
		bus(1, 4'hF, 32'h39002270, 32'h01D021D1); bus(1, 4'hF, 32'h39002274, 32'h601021CB);
		bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
		bus(1, 4'hF, 32'h390011EC, 32'h848B4620);
		bus(1, 4'hF, 32'h39001260, 32'h77777777); bus(1, 4'hF, 32'h39002264, 0);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
		bus(1, 4'hF, 32'h39002208, 0);
		bus(1, 4'hF, 32'h390023C0, 0); bus(1, 4'hF, 32'h390023C4, (PH << 16) | PW);
		bus(1, 4'hF, 32'h390023E8, (32'h20 << 16) | PW);
		bus(1, 4'hF, 32'h390023D8, 0);
		bus(1, 4'hF, 32'h390023D4, 32'hFFFE << 16);
		bus(1, 4'hF, 32'h390023D0, 18 << 16);
		bus(1, 4'hF, 32'h390023DC, 32'h00030000);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000 | PM); bus(1, 4'hF, 32'h3900D7C0, 32'h3F147E40);
		bus(1, 4'hF, 32'h390011FC, 32'h21B0);
		bus(1, 4'hF, 32'h3900CEB0, 0); bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
		idle;
		bus(1, 4'hF, 32'h390021FC, 32'h03B7);
		idle;
		scan(0, 9, 0, 18, 8'h77);
		check(bad == 0 && stray == 0, "glyph rows -2..17 clipped to rows 0..17");

		// mono: the frame buffer window answers, reads zero
		rst = 1; nospx = 1; repeat (10) @(posedge clk); rst = 0;
		repeat (10) @(posedge clk);
		bus(0, 4'hF, 32'h38000000, 0);
		check(n < 100000 && !q_err && q == 0, "mono: read of 38000000 answered with 0");
		bus(1, 4'hF, 32'h383FFFFC, 32'h12345678);
		check(n < 100000 && !q_err, "mono: write to 383FFFFC answered");
		bus(0, 4'hF, 32'h383FFFFC, 0);
		check(n < 100000 && !q_err && q == 0, "mono: write ignored");

		if (fails == 0) $display("PASS"); else $display("FAIL %0d", fails);
		$finish;
	end
endmodule
`default_nettype wire
