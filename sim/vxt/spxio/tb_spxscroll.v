// tb_spxscroll.v - the SPX ROM console scroll (R:A9C) through vxt_io's CPU
// bus: one copy up a text row, BISB2 #2 on TBC+0x18, then up to 0x1FFFE polls.
`timescale 1ns/1ps
`default_nettype none
module tb_spxscroll;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;

	reg         stb = 0, we = 0;
	reg   [3:0] sel = 4'hF;
	reg   [1:0] speed = 2'd0;
	reg  [31:0] adr = 0, wdat = 0;
	wire [31:0] rdat;
	wire        ack;
	reg         m_ack = 0;
	wire        m_stb;
	always @(posedge clk) m_ack <= m_stb && !m_ack;
	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;

	vxt_io #(.SPX_DEBUG(1)) io (
		.clk(clk), .rst(rst), .stb(stb), .we(we), .adr(adr), .wdat(wdat), .sel(sel),
		.niaddr(48'h08002B000000),
		.rdat(rdat), .ack(ack), .mem_ident(), .m_stb(m_stb), .m_we(), .m_adr(), .m_pre(),
		.m_wdat(), .m_sel(), .m_rdat(32'd0), .m_ack(m_ack), .io_err(), .io_ipl(), .io_vec(),
		.io_iack(1'b0), .io_ihold(1'b0), .cfg_nospx(1'b0), .spx_mon(3'd0), .spx_grey(1'b0), .spx_speed(speed),
		.cfg_gfx(1'b1), .cfg_test(1'b0), .cfg_b3(1'b0), .cfg_b0(1'b0), .simm_cfg(6'd0),
		.mfb_id(4'd0), .leds(), .nv_addr(13'd0), .nv_we(1'b0), .nv_din(8'd0), .nv_dout(),
		.nv_cpu_wr(), .rxd(4'hF), .txd(), .con_hold(1'b0), .tx_valid(), .tx_data(), .tx_last(), .tx_ready(1'b1),
		.rx_valid(1'b0), .rx_data(8'd0), .rx_last(1'b0),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we),
		.vid_rst(1'b0), .vmode(2'd0), .scaled(1'b0), .clk_pix(clk), .vid_r(), .vid_g(), .vid_b(), .vid_de(),
		.vid_hs(), .vid_vs(), .trc_en(1'b0), .trc_istart(1'b0), .trc_halt(1'b0), .trc_intr(1'b0),
		.trc_oldpc(32'd0), .trc_oldpsl(32'd0), .trc_pc(32'd0), .trc_psl(32'd0), .trc_op(9'd0),
		.trc_haltcode(8'd0), .trc_stb(1'b0), .trc_we(1'b0), .trc_pmem(1'b0), .trc_adr(32'd0),
		.trc_ipr_we(1'b0), .trc_ipr_adr(7'd0), .trc_ipr_dat(32'd0)
	);
	ddr_model ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	integer n;
	reg [31:0] q;
	task bus(input w, input [31:0] a, input [31:0] d);
		begin
			@(posedge clk); stb <= 1; we <= w; adr <= a; wdat <= d;
			n = 0;
			@(posedge clk); while (!ack) begin @(posedge clk); n = n + 1;
				if (n > 100000) begin $display("FAIL bus hang %08x", a); $finish; end end
			q = rdat; stb <= 0; we <= 0;
			@(posedge clk); @(posedge clk);
		end
	endtask
	localparam [31:0] TBC = 32'h39B00000, RAM = 32'h39B20000;
	integer i, fails = 0;
	reg [31:0] p, put, get, cnt;
	function [31:0] tw(input integer k);      // overlay table at X:525C, 129 longwords
		tw = k == 0 ? 32'h008123C0 : k == 128 ? 32'h00005191 :
		     (k & 1) ? 32'h03C00000 + ((k >> 1) << 16) : 32'h80808080;
	endfunction
	// X:BD359-BD3A3: COMMAND, masks, XS..YEND (516 x 1 at 8 bits = 129
	// longwords), overlay MPC, then 0x39200004 (VA 80066218+204, next page)
	task start(input [31:0] mpc, input [31:0] xend);
		begin
			bus(1, 32'h390021EC, 32'h848B4208); bus(1, 32'h390001BC, 32'hA010E010);
			bus(1, 32'h390023E8, 32'h05000500); bus(1, 32'h390021F0, 32'hFFFFFFFF);
			bus(1, 32'h3900E7B8, 32'h00100000);
			bus(1, 32'h390023D0, 0); bus(1, 32'h390023D4, 0);
			bus(1, 32'h390023D8, xend); bus(1, 32'h390023DC, 0);
			bus(1, 32'h391001FC, mpc); bus(1, 32'h39200004, 32'h40000000);
		end
	endtask
	// X:BDB94-BDBC0: wait for CSR<11> clear, then get != 0 or put == 0
	task finish(input [8*16-1:0] name);
		begin
			for (i = 0; i < 1000; i = i + 1) begin
				bus(0, TBC + 32'h48, 0); get = q; bus(0, TBC + 32'h44, 0); put = q;
				if (put == 0) i = 1000;
			end
			repeat (100) @(posedge clk);
			bus(0, TBC + 32'h48, 0); get = q; bus(0, TBC + 32'h44, 0); put = q;
			bus(0, TBC + 32'h4C, 0); cnt = q;
			bus(0, TBC + 32'hFF10, 0); p = q;
			bus(0, TBC + 32'hFF18, 0);
			$display("%0s: put %x get %x count %x engine %x starts/MPC %x", name, put, get, cnt, q, p);
			if (put != 0 || get != 0 || cnt != 32'h4000 || (q & 32'h7FFFFFFF) != 0) begin
				$display("FAIL %0s", name); fails = fails + 1;
			end
		end
	endtask
	integer polls, c0, cyc = 0, nw = 0;
	always @(posedge clk) if (d_we && !d_busy) begin
		if (nw < 6 || (nw % 20000) == 0)
			$display("ddr wr %07x be %02x din %016x @%0d", d_addr, d_be, d_din, cyc);
		nw <= nw + 1;
	end
	always @(posedge clk) cyc <= cyc + 1;
	localparam [31:0] SP = 32'h39002000;
	initial begin
		if ($value$plusargs("speed=%d", speed)) ;
		repeat (20) @(posedge clk);
		// plane 0 of each pixel is set on every third row; the rest hold 0xFE
		for (i = 0; i < 1024 * 1280 / 8; i = i + 1)
			ddr.mem[i] = {8{7'h7F, 1'(((i * 8) / 1280) % 3 == 0)}};
		rst <= 0; repeat (20) @(posedge clk);
		bus(1, SP + 32'h1EC, 32'h848A4648);
		bus(1, SP + 32'h1D0, 0); bus(1, SP + 32'h1D4, 0);
		bus(1, SP + 32'h1D8, 32'd1272 << 16); bus(1, SP + 32'h1DC, (32'd22 * 45) << 16);
		bus(1, SP + 32'h1E8, 32'h05000500);
		bus(1, SP + 32'h270, 32'h20112003);
		bus(1, SP + 32'h1E0, 32'hFF000000);
		bus(1, SP + 32'h0E0, 32'hFF000000);
		bus(1, SP + 32'h1F0, 32'h01010101);
		bus(1, SP + 32'h1E4, 32'hFF000000 + 22 * 1280);
		bus(1, SP + 32'h0E4, 32'hFF000000);
		c0 = cyc;
		bus(1, SP + 32'h1FC, 32'h0000201A);
		$display("MPC write took %0d clk", cyc - c0);
		repeat (40) @(posedge clk);
		$display("latched: dst %08x src %08x stride %08x dloop %08x cmd %08x o_dp %x o_sp %x o_sbase %x o_cls %0d",
			io.g_eng.engine.r_dst, io.g_eng.engine.r_src, io.g_eng.engine.r_stride, io.g_eng.engine.r_dloop,
			io.g_eng.engine.r_cmd, io.g_eng.engine.o_dp, io.g_eng.engine.o_sp, io.g_eng.engine.o_sbase, io.g_eng.engine.o_cls);
		c0 = cyc;
		bus(0, TBC + 32'h18, 0);
		$display("status read took %0d clk, value %08x", cyc - c0, q);
		sel <= 4'h1; bus(1, TBC + 32'h18, (q & 32'hFF) | 2); sel <= 4'hF;
		polls = 0;
		while (polls < 32'h1FFFE) begin
			bus(0, TBC + 32'h18, 0);
			if (q & 2) polls = 32'h7FFFFFFF; else polls = polls + 1;
		end
		$display("%s after %0d clk", polls == 32'h7FFFFFFF ? "done seen" : "TIMEOUT, done not seen", cyc - c0);
		// plane 0 of rows 0-989 now holds rows 22-1011 (x 0-1271)
		for (i = 0; i < 1024 * 1280; i = i + 1)
			if (fails < 8 && ddr.mem[i / 8][(i % 8) * 8 +: 8] !=
			    {7'h7F, 1'(((i / 1280) + ((i / 1280) < 990 && (i % 1280) < 1272 ? 22 : 0)) % 3 == 0)}) begin
				$display("FAIL fb x %0d y %0d: %02x", i % 1280, i / 1280, ddr.mem[i / 8][(i % 8) * 8 +: 8]);
				fails = fails + 1;
			end
		$display("%s, %0d ddr writes", fails ? "FAIL scroll" : "PASS scroll", nw);
		$finish;
	end
endmodule
`default_nettype wire
