// tb_spxio.v - the VXT X server's overlay stream
// through vxt_io's CPU bus: vxt_spx, the engine, FIFO 0. Ends with put =
// get = 0, as the X server's final wait needs.
`timescale 1ns/1ps
`default_nettype none
module tb_spxio;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;

	reg         stb = 0, we = 0;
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
		.clk(clk), .rst(rst), .stb(stb), .we(we), .adr(adr), .wdat(wdat), .sel(4'hF),
		.niaddr(48'h08002B000000),
		.rdat(rdat), .ack(ack), .mem_ident(), .m_stb(m_stb), .m_we(), .m_adr(), .m_pre(),
		.m_wdat(), .m_sel(), .m_rdat(32'd0), .m_ack(m_ack), .io_err(), .io_ipl(), .io_vec(),
		.io_iack(1'b0), .io_ihold(1'b0), .cfg_nospx(1'b0), .spx_mon(3'd0), .spx_grey(1'b0), .spx_speed(2'd2),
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
	// driven and sampled on the falling edge, so the rising edge that ends a
	// reference sees both strobe and ack, as with a clocked master
	task bus(input w, input [31:0] a, input [31:0] d);
		begin
			@(negedge clk); stb <= 1; we <= w; adr <= a; wdat <= d;
			n = 0;
			@(negedge clk); while (!ack) begin @(negedge clk); n = n + 1;
				if (n > 100000) begin $display("FAIL bus hang %08x", a); $finish; end end
			q = rdat;
			@(negedge clk); stb <= 0; we <= 0;
			@(posedge clk); @(posedge clk);
		end
	endtask
	localparam [31:0] TBC = 32'h39B00000, RAM = 32'h39B20000;
	integer i, fails = 0;
	integer cyc = 0, t0;
	always @(posedge clk) cyc <= cyc + 1;
	reg [31:0] p, put, get, cnt;
	function [31:0] tw(input integer k);      // X server overlay table, 129 longwords
		tw = k == 0 ? 32'h008123C0 : k == 128 ? 32'h00005191 :
		     (k & 1) ? 32'h03C00000 + ((k >> 1) << 16) : 32'h80808080;
	endfunction
	// as the X server: COMMAND, masks, XS..YEND (516 x 1 at 8 bits = 129
	// longwords), overlay MPC, then 0x39200004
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
	// wait for CSR<11> clear, then get != 0 or put == 0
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
	initial begin
		repeat (20) @(posedge clk); rst <= 0; repeat (20) @(posedge clk);
		// kernel: FIFO reset, mask; FIFO 0 enabled (CSR 002F0100 on the board)
		bus(1, TBC + 32'h0C, 32'h1F); bus(1, TBC + 32'h0C, 32'h0);
		bus(1, TBC + 32'h04, 32'h00010421);

		// case 1, as the X server's commit: 0x200 bytes, wait for the count, then the
		// last longword and the TBC reset packet in one put write
		start(32'h391, 32'h02030000);
		bus(0, TBC + 32'h44, 0); p = q;
		for (i = 0; i < 128; i = i + 1) bus(1, RAM + p + 4*i, tw(i));
		bus(1, TBC + 32'h44, p + 32'h200);
		bus(0, TBC + 32'h4C, 0);
		for (i = 0; i < 1000 && q != 32'h4000; i = i + 1) bus(0, TBC + 32'h4C, 0);
		if (q != 32'h4000) begin $display("FAIL count after chunk %x", q); fails = fails + 1; end
		// TBC 0x0C <- 3 (clear FIFOs 0 and 1), wait for get != 0 or
		// put == 0, then the tail at put, put += 12
		bus(1, TBC + 32'h0C, 32'h3);
		for (i = 0; i < 1000; i = i + 1) begin
			bus(0, TBC + 32'h48, 0); get = q; bus(0, TBC + 32'h44, 0); put = q;
			if (get != 0 || put == 0) i = 1000;
		end
		bus(0, TBC + 32'h44, 0); p = q;
		bus(1, RAM + p, tw(128)); bus(1, RAM + p + 4, 32'h0120000C); bus(1, RAM + p + 8, 32'hF);
		bus(1, TBC + 32'h44, p + 12);
		finish("chunked");
		bus(0, TBC + 32'hFF10, 0);
		if (q != 32'h00010391) begin $display("FAIL debug FF10 %x", q); fails = fails + 1; end
		bus(0, TBC + 32'hFF14, 0);
		if (q != 32'h40000000) begin $display("FAIL debug FF14 %x", q); fails = fails + 1; end

		// case 2: put advanced one longword per write, across the ring wrap,
		// ending at put C. Move the pointers to 0x3E00 with MAIN3 packets.
		for (i = 0; i < 1984; i = i + 1) begin
			bus(1, RAM + 8*i, 32'h0000019C); bus(1, RAM + 8*i + 4, 0);
		end
		bus(1, TBC + 32'h44, 32'h3E00);
		q = 0;
		for (i = 0; i < 100000 && q != 32'h3E00; i = i + 1) bus(0, TBC + 32'h48, 0);
		if (q != 32'h3E00) begin $display("FAIL prefill get %x", q); fails = fails + 1; end
		start(32'h391, 32'h02030000);
		bus(0, TBC + 32'h44, 0); p = q;
		for (i = 0; i < 131; i = i + 1) begin
			bus(1, RAM + ((p + 4*i) & 32'h3FFC), i < 129 ? tw(i) : i == 129 ? 32'h0120000C : 32'hF);
			bus(1, TBC + 32'h44, p + 4*i + 4);
		end
		bus(0, TBC + 32'hFF10, 0);
		if (q != 32'h00020391) begin $display("FAIL debug FF10 %x", q); fails = fails + 1; end
		bus(0, TBC + 32'h44, 0);
		$display("word by word: put after the last write %x", q);
		finish("word by word");

		// case 3, the board's R6 = 551C stream: MPC 0x239C (an X server
		// overlay and a stream entry), 100 x 1 at 8 bpp = 25 longwords:
		// a 0x40-byte chunk, the FIFO clear, then 9 words and the reset packet
		start(32'h239C, 32'h00630000);
		bus(0, TBC + 32'h44, 0); p = q;
		for (i = 0; i < 16; i = i + 1) bus(1, RAM + p + 4*i, 32'h03C00000 + i);
		bus(1, TBC + 32'h44, p + 32'h40);
		q = 0;
		for (i = 0; i < 1000 && q != 32'h4000; i = i + 1) bus(0, TBC + 32'h4C, 0);
		if (q != 32'h4000) begin $display("FAIL short: count after chunk %x", q); fails = fails + 1; end
		bus(1, TBC + 32'h0C, 32'h3);
		for (i = 0; i < 1000; i = i + 1) begin
			bus(0, TBC + 32'h48, 0); get = q; bus(0, TBC + 32'h44, 0); put = q;
			if (get != 0 || put == 0) i = 1000;
		end
		bus(0, TBC + 32'h44, 0); p = q;
		bus(1, RAM + p,      32'h05300005); bus(1, RAM + p + 4,  32'h000883E6);
		bus(1, RAM + p + 8,  32'h75F00005); bus(1, RAM + p + 12, 32'h0009C965);
		bus(1, RAM + p + 16, 32'h59450007); bus(1, RAM + p + 20, 32'h000A201F);
		bus(1, RAM + p + 24, 32'h00002025); bus(1, RAM + p + 28, 32'h000B001F);
		bus(1, RAM + p + 32, 32'h00006010); bus(1, RAM + p + 36, 32'h0120000C);
		bus(1, RAM + p + 40, 32'h0000000F);
		bus(1, TBC + 32'h44, p + 44);
		finish("short 239C");

		// write log: re-arm, three writes, the span trigger, read back
		bus(1, TBC + 32'h8000, 0);
		bus(1, 32'h39002260, 32'h11111111); bus(1, 32'h39002264, 32'h22);
		bus(1, 32'h3900D324, 32'h00010040); bus(1, 32'h3900D330, 32'h00200010);
		bus(0, TBC + 32'h8000, 0);
		if (q != 32'h40030004) begin $display("FAIL wlog status %x", q); fails = fails + 1; end
		bus(0, TBC + 32'h4000, 0); p = q; bus(0, TBC + 32'h4004, 0);
		if (p != 32'h39002260 || q != 32'h11111111) begin
			$display("FAIL wlog entry 0 %x %x", p, q); fails = fails + 1; end
		bus(0, TBC + 32'h4018, 0); p = q; bus(0, TBC + 32'h401C, 0);
		if (p != 32'h3900D330 || q != 32'h00200010) begin
			$display("FAIL wlog entry 3 %x %x", p, q); fails = fails + 1; end
		for (i = 0; i < 1536; i = i + 1) bus(1, 32'h39002264, i);
		bus(1, 32'h39002264, 32'hDEAD);
		bus(0, TBC + 32'h8000, 0);
		if (q != 32'hC0030404) begin $display("FAIL wlog frozen status %x", q); fails = fails + 1; end
		bus(0, TBC + 32'h4004 + 8*1027, 0);
		if (q != 1023) begin $display("FAIL wlog last entry %x", q); fails = fails + 1; end
		// scanproc reset held 600 clocks: board <31> stays 0 while it is
		// set and returns about 256 clocks after it is cleared
		bus(1, TBC + 32'h0C, 32'h10);
		repeat (600) @(posedge clk);
		bus(0, 32'h39BC0000, 0);
		if (q[31]) begin $display("FAIL scanproc: <31> set during reset"); fails = fails + 1; end
		bus(1, TBC + 32'h0C, 32'h0);
		t0 = cyc;
		bus(0, 32'h39BC0000, 0);
		while (!q[31] && cyc - t0 < 2000) bus(0, 32'h39BC0000, 0);
		$display("scanproc: <31> back %0d clocks after reset cleared", cyc - t0);
		if (cyc - t0 < 250 || cyc - t0 > 300) begin
			$display("FAIL scanproc: <31> back after %0d clocks", cyc - t0); fails = fails + 1; end
		// a write without bit 4 and no reset pending leaves <31> set
		bus(1, TBC + 32'h0C, 32'h0);
		bus(0, 32'h39BC0000, 0);
		if (!q[31]) begin $display("FAIL scanproc: <31> cleared by a write without bit 4"); fails = fails + 1; end
		// a second reset during the countdown restarts it
		bus(1, TBC + 32'h0C, 32'h10); bus(1, TBC + 32'h0C, 32'h0);
		repeat (100) @(posedge clk);
		bus(1, TBC + 32'h0C, 32'h10);
		bus(0, 32'h39BC0000, 0);
		if (q[31]) begin $display("FAIL scanproc: <31> set after a second reset"); fails = fails + 1; end
		bus(1, TBC + 32'h0C, 32'h0);
		t0 = cyc;
		bus(0, 32'h39BC0000, 0);
		while (!q[31] && cyc - t0 < 2000) bus(0, 32'h39BC0000, 0);
		$display("scanproc: <31> back %0d clocks after a second reset cleared", cyc - t0);
		if (cyc - t0 < 250 || cyc - t0 > 300) begin
			$display("FAIL scanproc: <31> back after %0d clocks (second reset)", cyc - t0); fails = fails + 1; end
		// the reset release held behind a fill: the 256 clocks count from
		// when the engine takes the write
		bus(1, TBC + 32'h0C, 32'h10);
		bus(1, 32'h39001268, 0); bus(1, 32'h3900226C, 0);
		bus(1, 32'h39002270, 32'h00272003); bus(1, 32'h39002274, 32'h601023AB);
		bus(1, 32'h39002278, 0); bus(1, 32'h3900227C, 32'hA010E010);
		bus(1, 32'h390023CC, 32'h012C012C); bus(1, 32'h390011EC, 32'h848B4628);
		bus(1, 32'h39001260, 32'h03030303); bus(1, 32'h39002264, 32'h01010101);
		bus(1, 32'h390021F0, 32'hFFFFFFFF); bus(1, 32'h3900E7B8, 32'h3F000000);
		bus(1, 32'h390023E8, 32'h00000500); bus(1, 32'h39002208, 0);
		bus(1, 32'h390023C0, 0); bus(1, 32'h390023C4, 32'h04000500);
		bus(1, 32'h390011FC, 32'h0000639C); bus(1, 32'h3900D7A4, 32'h000003A0);
		bus(1, 32'h3900D330, 0); bus(1, 32'h3900E324, 32'h00400500);
		bus(1, TBC + 32'h0C, 32'h0);
		$display("scanproc: reset release held %0d clocks", n);
		if (n < 300) begin $display("FAIL scanproc: release held only %0d clocks", n); fails = fails + 1; end
		t0 = cyc;
		bus(0, 32'h39BC0000, 0);
		if (q[31]) begin $display("FAIL scanproc: <31> set right after a held release"); fails = fails + 1; end
		while (!q[31] && cyc - t0 < 2000) bus(0, 32'h39BC0000, 0);
		$display("scanproc: <31> back %0d clocks after a held release", cyc - t0);
		if (cyc - t0 < 250 || cyc - t0 > 300) begin
			$display("FAIL scanproc: <31> back after %0d clocks (held release)", cyc - t0); fails = fails + 1; end
		$display("%s (%0d failures)", fails ? "FAIL" : "PASS", fails);
		$finish;
	end
endmodule
`default_nettype wire
