// tb_spxvid.v - SPX colour scan-out through vxt_io: the VXT kernel's
// graphics start (TBC timing, Bt459 init, cursor RAM, video and cursor on,
// cursor colours and position) replayed as byte writes on the CPU bus and
// a frame buffer pattern written through 0x38000000. With the palette as
// the kernel leaves it (all black) only the cursor shows; after the X
// server's StoreColors sequence (X:B5AA4) for pixels 1-3 the pattern shows.
`timescale 1ns/1ps
`default_nettype none
module tb_spxvid;
	reg clk = 0, rst = 1;
	always #10 clk = ~clk;
	// pixel clock: the system clock, or with PIXFAST the real 130.81 MHz
`ifdef PIXFAST
	reg cpx = 0;
	always #3.822 cpx = ~cpx;
`else
	wire cpx = clk;
`endif

	reg         stb = 0, we = 0;
	reg  [3:0]  sel = 4'hF;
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
	wire  [7:0] vr, vg, vb;
	wire        vde, vhs, vvs;

	vxt_io io (
		.clk(clk), .rst(rst), .stb(stb), .we(we), .adr(adr), .wdat(wdat), .sel(sel),
		.niaddr(48'h08002B000000),
		.rdat(rdat), .ack(ack), .mem_ident(), .m_stb(m_stb), .m_we(), .m_adr(), .m_pre(),
		.m_wdat(), .m_sel(), .m_rdat(32'd0), .m_ack(m_ack), .io_err(), .io_ipl(), .io_vec(),
		.io_iack(1'b0), .io_ihold(1'b0), .cfg_nospx(1'b0), .spx_mon(3'd0), .spx_grey(1'b0), .spx_speed(2'd2),
		.cfg_gfx(1'b1), .cfg_test(1'b0), .cfg_b3(1'b0), .cfg_b0(1'b0), .simm_cfg(6'd0),
		.mfb_id(4'd1), .leds(), .nv_addr(13'd0), .nv_we(1'b0), .nv_din(8'd0), .nv_dout(),
		.nv_cpu_wr(), .rxd(4'hF), .txd(), .con_hold(1'b0), .tx_valid(), .tx_data(), .tx_last(), .tx_ready(1'b1),
		.rx_valid(1'b0), .rx_data(8'd0), .rx_last(1'b0),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we),
		.vid_rst(1'b0), .vmode(2'd1), .scaled(1'b0), .clk_pix(cpx), .vid_r(vr), .vid_g(vg), .vid_b(vb),
		.vid_de(vde), .vid_hs(vhs), .vid_vs(vvs), .trc_en(1'b0), .trc_istart(1'b0),
		.trc_halt(1'b0), .trc_intr(1'b0),
		.trc_oldpc(32'd0), .trc_oldpsl(32'd0), .trc_pc(32'd0), .trc_psl(32'd0), .trc_op(9'd0),
		.trc_haltcode(8'd0), .trc_stb(1'b0), .trc_we(1'b0), .trc_pmem(1'b0), .trc_adr(32'd0),
		.trc_ipr_we(1'b0), .trc_ipr_adr(7'd0), .trc_ipr_dat(32'd0)
	);
`ifndef DDR_LAT
`define DDR_LAT 12
`endif
	ddr_model #(.LAT(`DDR_LAT)) ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	integer n;
	reg [31:0] q;
	// worst line fetch (request to last longword) and the shortest line
	// period, in clocks; a line still fetching at the next request counts
	// as one period long
	integer f_t = 0, f_max = 0, f_per = 0, f_last = 0;
	reg f_on = 0;
	always @(posedge clk) begin
		if (io.video.new_req) begin
			f_on <= 1; f_t <= 0;
			if (f_last != 0 && (f_per == 0 || f_last < f_per)) f_per <= f_last;
			if (f_on && f_last > f_max) f_max <= f_last;
			f_last <= 1;
		end else begin
			if (f_last != 0) f_last <= f_last + 1;
			if (f_on) f_t <= f_t + 1;
		end
		if (f_on && !io.video.new_req && io.video.st == 2'd1 && io.video.dma_ack &&
		    io.video.bleft == 8'd1 && {1'b0, io.video.widx} + 10'd1 == io.video.wpl) begin
			f_on <= 0;
			if (f_t > f_max) f_max <= f_t;
		end
	end
	task bus(input w, input [3:0] s, input [31:0] a, input [31:0] d);
		begin
			@(posedge clk); stb <= 1; we <= w; adr <= a; wdat <= d; sel <= s;
			n = 0;
			@(posedge clk); while (!ack) begin @(posedge clk); n = n + 1;
				if (n > 100000) begin $display("FAIL bus hang %08x", a); $finish; end end
			q = rdat; stb <= 0; we <= 0;
			@(posedge clk); @(posedge clk);
		end
	endtask
	localparam [31:0] TBC = 32'h39B00000, SCN = 32'h39302000, SCN3 = 32'h39303000;
	localparam [31:0] BLO = 32'h39B10000, BHI = 32'h39B14000, BRG = 32'h39B18000,
	                  BPL = 32'h39B1C000;
	// Bt459 ports, as the kernel's movb/clrb
	// GetImage of a pixmap (X:BD6DD-BD8D5): read w x h bytes at 0x180000
	// into FIFO 1 and drain it in chunks of up to 1 KB as the X server
	// does: wait for the FIFO 1 count to cover the chunk, copy it from
	// FIFO 1 RAM at the get offset, write get. dly clocks per longword
	// stand for the server's work on each (the depth-1 bit packing).
	function [7:0] gip(input integer k);
		gip = k * 37 + k / 256;
	endfunction
	task gi1(input integer w, input integer h, input integer dly, input [8*24-1:0] what);
		integer k, tot, got, chunk, g, polls, bad, hung;
		begin
			for (k = 0; k < w * h; k = k + 4)
				bus(1, 4'hF, 32'h38180000 + k, {gip(k + 3), gip(k + 2), gip(k + 1), gip(k)});
			bus(1, 4'hF, 32'h390011EC, 32'h84874208);
			bus(1, 4'hF, 32'h390001BC, 32'hA010E010);
			bus(1, 4'hF, 32'h390013E8, w);
			bus(1, 4'hF, 32'h390021F0, 32'h01010101);
			bus(1, 4'hF, 32'h3900E7B8, 32'h3E180000);
			bus(1, 4'hF, 32'h39002208, 32'h00000000);
			bus(1, 4'hF, 32'h3900E330, 32'h00000000);
			bus(1, 4'hF, 32'h3900E300, ((h - 1) << 16) | (w - 1));
			bus(1, 4'hF, 32'h391001FC, 32'h0000214D);
			bus(1, 4'hF, 32'h39200004, 32'h000000A0);
			bus(1, 4'hF, 32'h39200004, 32'h05000000);
			bus(1, 4'hF, 32'h39200004, 32'h80000000);
			tot = w * h / 4;  got = 0;  bad = 0;  hung = 0;
			while (got < tot && !hung) begin
				chunk = (tot - got > 256) ? 256 : tot - got;
				polls = 0;
				bus(0, 4'hF, TBC + 32'h6C, 0);
				while (q < 4 * chunk && polls < 20000) begin
					bus(0, 4'hF, TBC + 32'h6C, 0);
					polls = polls + 1;
				end
				if (q < 4 * chunk) hung = 1;
				else begin
					bus(0, 4'hF, TBC + 32'h68, 0);
					g = q;
					for (k = 0; k < chunk; k = k + 1) begin
						bus(0, 4'hF, 32'h39B28000 + ((g + 4 * k) & 32'h7FFF), 0);
						if (q != {gip(4 * (got + k) + 3), gip(4 * (got + k) + 2),
						          gip(4 * (got + k) + 1), gip(4 * (got + k))})
							bad = bad + 1;
						repeat (dly) @(posedge clk);
					end
					bus(1, 4'hF, TBC + 32'h68, g + 4 * chunk);
					got = got + chunk;
				end
			end
			$display("GetImage %0s: %0s at %0d of %0d longwords, %0d wrong",
			         what, hung ? "HUNG" : "done", got, tot, bad);
			if (hung | (bad != 0)) fails = fails + 1;
			if (hung) begin
				// abort the read: clear FIFO 1, then a new MPC write
				bus(1, 4'hF, TBC + 32'h0C, 32'h00000002);
				bus(1, 4'hF, 32'h391001FC, 32'h00000000);
			end
		end
	endtask
	task bt_a(input [11:0] a);
		begin bus(1, 4'h1, BLO, {24'd0, a[7:0]}); bus(1, 4'h1, BHI, {28'd0, a[11:8]}); end
	endtask
	task bt_r(input [7:0] d); bus(1, 4'h1, BRG, {24'd0, d}); endtask
	task bt_p(input [7:0] d); bus(1, 4'h1, BPL, {24'd0, d}); endtask

	localparam W = 1280, H = 1024;
	integer i, j, b, nbad, fails = 0;
	reg [7:0] pre [0:639];
	// overlay ALU tests: 0x2270 for text and lines, GX of the line model,
	// text glyphs XORed, destination before the tile fill
	reg [31:0] xt_dl = 32'h01D021D1, ldl = 32'h00002003;
	integer lgx = 3, xt_x = 0;
	reg [7:0] tpre [0:4095];
	// overlay load as X:BD488 does it: the image (uploaded at init) at
	// off-screen pixel a, CMAP_A, CMAP_D = base << 16, MPC 0x23FA (written
	// through wide-decode 0x324), CMAP_D again
	task xovl(input [23:0] a, input [9:0] base, input integer nw, input [32*13-1:0] img);
		integer k;
		begin
			for (k = 0; k < nw; k = k + 1)
				bus(1, 4'hF, 32'h38000000 + a + 4 * k, img[32 * k +: 32]);
			bus(1, 4'hF, 32'h39000234, 32'hBF000000 | (a >> 2));
			bus(1, 4'hF, 32'h39000238, {6'd0, base, 16'd0});
			bus(1, 4'hF, 32'h391001FC, 32'h000023FA);
			bus(1, 4'hF, 32'h39000238, {6'd0, base, 16'd0});
		end
	endtask
	localparam [255:0] CMSK = 256'h6080F0C0F9C07FE03FE01FF01FF03FF8FFF87FFC1FFC07FE01FE007F001F0007, CSRC = 256'h00002000700038401C400EE007E003F007F01FF807F801FC007C001E00060000;
	function integer cbit(input [255:0] bm, input integer row, input integer col);
		cbit = (row < 16 && col < 16) ? bm[row * 16 + col] : 0;
	endfunction
	// glyph cell rows for the text test
	function [31:0] gl(input integer r);
		gl = (32'h000001A5 << (r % 3)) ^ (r << 4);
	endfunction
	// test pattern for the 1-bit source, by byte offset (pitch 0x20)
	function wv(input integer o);          // weave bits, pitch 0x20
		wv = ((o % 32) + (o / 32)) % 2 == 0 || (o % 32) == 3;
	endfunction
	function pat(input integer o);
		pat = (((o % 32) * 3 + (o / 32) * 5) & 4) != 0;
	endfunction

	// pattern for the copy tests
	function [7:0] cp(input integer x, input integer y);
		cp = x * 7 + y * 13 + 1;
	endfunction
	// screen copy of a w x h box from (sx, sy) to (dx, dy) as the X server's
	// CopyArea/CopyWindow hook does it for one box (X:C2534): direction bits
	// from the sign of src - dst, start corner in 0x330, end in 0x310,
	// SRCPIX at the source's start corner.  The box is relative to the
	// destination's origin {coy, cox} in 0x1208 (X:C264F); SRCPIX is absolute
	integer cox = 0, coy = 0;
	task xcopy(input integer sx, input integer sy, input integer dx, input integer dy,
	           input integer w, input integer h);
		integer xd, yd;
		begin
			xd = sx < dx; yd = sy < dy;
			bus(1, 4'hF, 32'h39001268, 32'h20220011);
			bus(1, 4'hF, 32'h39002270, 32'h00272003);
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
			bus(1, 4'hF, 32'h390011FC, 32'h00006010);
			bus(1, 4'hF, 32'h3900D7A4, 32'h000020A8);
			bus(1, 4'hF, 32'h390011EC, 32'h848B4640 | (yd << 1) | xd);
			bus(1, 4'hF, 32'h39000100, 32'hDEADDEAF);
			bus(1, 4'hF, 32'h39001208, (coy << 16) | cox);
			bus(1, 4'hF, 32'h3900D7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, (W << 16) | W);
			bus(1, 4'hF, 32'h3900D7C0, 32'h3F000000 + (sy + (yd ? h : 0)) * W + sx + (xd ? w : 0));
			bus(1, 4'hF, 32'h3900E330, ((dy - coy + (yd ? h : 0)) << 16) | (dx - cox + (xd ? w : 0)));
			bus(1, 4'hF, 32'h3900E310, ((dy - coy + (yd ? 0 : h)) << 16) | (dx - cox + (xd ? 0 : w)));
		end
	endtask
	// paint 96..175 x 296..319 with the pattern, copy, check it
	task tcopy(input integer sx, input integer sy, input integer dx, input integer dy,
	           input integer w, input integer h, input [8*24-1:0] what);
		integer x, y, k;
		begin
			for (y = 296; y < 320; y = y + 1)
				for (x = 96; x < 176; x = x + 4)
					bus(1, 4'hF, 32'h38000000 + y * W + x,
					    {cp(x + 3, y), cp(x + 2, y), cp(x + 1, y), cp(x, y)});
			xcopy(sx, sy, dx, dy, w, h);
			nbad = 0;
			for (y = 296; y < 320; y = y + 1)
				for (x = 96; x < 176; x = x + 4) begin
					bus(0, 4'hF, 32'h38000000 + y * W + x, 0);
					for (k = 0; k < 4; k = k + 1)
						if (q[8*k +: 8] != ((x + k >= dx && x + k < dx + w && y >= dy && y < dy + h) ?
						    cp(x + k - dx + sx, y - dy + sy) : cp(x + k, y))) nbad = nbad + 1;
				end
			$display("copy %0s: %0d wrong pixels", what, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask

	// paint x0..x1-1 (multiples of 4) x y0..y1-1 with the copy pattern
	task ppaint(input integer x0, input integer y0, input integer x1, input integer y1);
		integer x, y;
		begin
			for (y = y0; y < y1; y = y + 1)
				for (x = x0; x < x1; x = x + 4)
					bus(1, 4'hF, 32'h38000000 + y * W + x,
					    {cp(x + 3, y), cp(x + 2, y), cp(x + 1, y), cp(x, y)});
		end
	endtask
	// clip list (X:B6AB0): 16-byte entries {x1, y1, x2, y2} (screen, max
	// exclusive), pitch delta, address delta; x1 = 0x7FFF ends it.  Boxes
	// for the text, line and fill areas; 7 and 10 redirect to another
	// surface (non-zero deltas) and are not drawn
	localparam NCB = 13;
	localparam [31:0] CLA = 32'h001A0004, CLB = 32'h001A0200;
	function [63:0] cbox(input integer k);         // {y2, x2, y1, x1}
		case (k)
		0:  cbox = {16'd50,  16'd605, 16'd36,  16'd596};
		1:  cbox = {16'd50,  16'd700, 16'd36,  16'd608};
		2:  cbox = {16'd64,  16'd700, 16'd50,  16'd596};
		3:  cbox = {16'd440, 16'd660, 16'd400, 16'd600};
		4:  cbox = {16'd440, 16'd728, 16'd400, 16'd680};
		5:  cbox = {16'd480, 16'd728, 16'd440, 16'd600};
		6:  cbox = {16'd700, 16'd780, 16'd650, 16'd700};
		7:  cbox = {16'd700, 16'd860, 16'd650, 16'd780};
		8:  cbox = {16'd720, 16'd860, 16'd700, 16'd700};
		9:  cbox = {16'd740, 16'd720, 16'd720, 16'd700};
		10: cbox = {16'd740, 16'd740, 16'd720, 16'd720};
		11: cbox = {16'd740, 16'd860, 16'd720, 16'd740};
		default: cbox = {16'd760, 16'd860, 16'd740, 16'd700};
		endcase
	endfunction
	function clin(input integer x, input integer y);
		integer k;
		reg [63:0] bx;
		begin
			clin = 0;
			for (k = 0; k < NCB; k = k + 1) begin
				bx = cbox(k);
				if (k != 7 && k != 10 && x >= bx[15:0] && x < bx[47:32] && y >= bx[31:16] && y < bx[63:48])
					clin = 1;
			end
		end
	endfunction
	task cload(input [31:0] a);
		integer k;
		begin
			for (k = 0; k < NCB; k = k + 1) begin
				bus(1, 4'hF, 32'h38000000 + a + 16 * k, cbox(k) & 32'hFFFFFFFF);
				bus(1, 4'hF, 32'h38000000 + a + 16 * k + 4, cbox(k) >> 32);
				bus(1, 4'hF, 32'h38000000 + a + 16 * k + 8, k == 10 ? 32'h100 : 0);
				bus(1, 4'hF, 32'h38000000 + a + 16 * k + 12, k == 7 ? 32'h1000 : 0);
			end
			bus(1, 4'hF, 32'h38000000 + a + 16 * NCB, 32'h7FFF7FFF);
			bus(1, 4'hF, 32'h38000000 + a + 16 * NCB + 4, 32'h7FFF7FFF);
			bus(1, 4'hF, 32'h38000000 + a + 16 * NCB + 8, 0);
			bus(1, 4'hF, 32'h38000000 + a + 16 * NCB + 12, 0);
		end
	endtask
	// flush of a GC with a multi-box clip (Clip List table, X:B8D68):
	// r9D high 0x005F, r9E = {real +0x16, real +4 routine}, r9F A040E040,
	// 0x23CC 0xFC, clip box at no-clip (X:B6A31), then 0x400C
	reg kcl = 0, xt_cl = 0;
	reg [31:0] xt_cla = CLA;
	reg [15:0] tzm = 16'h2090;
	task cflush(input [15:0] r9dl, input [31:0] r9e, input [31:0] a);
		begin
			bus(1, 4'hF, 32'h39002274, {16'h005F, r9dl});
			bus(1, 4'hF, 32'h39002278, r9e);
			bus(1, 4'hF, 32'h3900227C, 32'hA040E040);
			bus(1, 4'hF, 32'h390023CC, 32'h00FC00FC);
			bus(1, 4'hF, 32'h390023C0, 32'h80008000);
			bus(1, 4'hF, 32'h390023C4, 32'h7FFF7FFF);
			bus(1, 4'hF, 32'h3900400C, 32'hBF000000 | (a >> 2));
		end
	endtask
	// window move: a 96 x 40 window at x, y over a window filling the
	// model area.  The covered window's clip list is its area minus the
	// moved one; it redraws with a 0x608F fill of its whole area
	localparam [31:0] CLM = 32'h001A0400;
	function [63:0] mvbox(input integer k, input integer x, input integer y);
		integer x1, y1, x2, y2;
		begin
			case (k)
			0: begin x1 = MX;     y1 = MY;     x2 = MX + MW; y2 = y;       end
			1: begin x1 = MX;     y1 = y;      x2 = x;       y2 = y + 40;  end
			2: begin x1 = x + 96; y1 = y;      x2 = MX + MW; y2 = y + 40;  end
			3: begin x1 = MX;     y1 = y + 40; x2 = MX + MW; y2 = MY + MH; end
			default: begin x1 = 32'h7FFF; y1 = 32'h7FFF; x2 = 32'h7FFF; y2 = 32'h7FFF; end
			endcase
			mvbox = {y2[15:0], x2[15:0], y1[15:0], x1[15:0]};
		end
	endfunction
	task mvredraw(input integer x, input integer y, input [7:0] fg);
		integer k, i, j;
		begin
			for (k = 0; k < 5; k = k + 1) begin
				bus(1, 4'hF, 32'h38000000 + CLM + 16 * k, mvbox(k, x, y) & 32'hFFFFFFFF);
				bus(1, 4'hF, 32'h38000000 + CLM + 16 * k + 4, mvbox(k, x, y) >> 32);
				bus(1, 4'hF, 32'h38000000 + CLM + 16 * k + 8, 0);
				bus(1, 4'hF, 32'h38000000 + CLM + 16 * k + 12, 0);
			end
			kox = MX; koy = MY;
			xgc(32'h00272003, 32'h60102097, 32'h848B4628, fg, 8'hFF);
			cflush(16'h2097, 32'h60102090, CLM);
			bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
			bus(1, 4'hF, 32'h3900D330, 0);
			bus(1, 4'hF, 32'h3900E324, (MH << 16) | MW);
			kox = 0; koy = 0;
			for (j = MY; j < MY + MH; j = j + 1)
				for (i = MX; i < MX + MW; i = i + 1)
					if (i < x || i >= x + 96 || j < y || j >= y + 40) mdl[(j - MY) * MW + i - MX] = fg;
		end
	endtask
	// clip list with deltas: pixel (x, y) of box k goes to DSTPIX +
	// dad(k) + x + y * (W + dpd(k)).  Boxes 1 and 3 redirect off screen
	// (pitch 64 at DB + 0x100, pitch 128 at DB + 0x900), box 4 onto the
	// screen 40 rows down, 3 right; 0 and 2 have no deltas.  Set 1 (dsel)
	// for text: box 1 off screen (pitch 32 at DB + 0x1400), box 2 onto
	// the screen at (690, 650)
	localparam [31:0] CLD = 32'h001A0800, DB = 32'h00300000;
	localparam DN = 6144;
	integer dsel = 0;
	reg [7:0] dmm [0:DN-1];
	function [63:0] dbox(input integer k);         // {y2, x2, y1, x1}
		if (dsel) case (k)
		0: dbox = {16'd64, 16'd606, 16'd36, 16'd596};
		1: dbox = {16'd50, 16'd620, 16'd36, 16'd606};
		default: dbox = {16'd64, 16'd620, 16'd50, 16'd606};
		endcase
		else case (k)
		0: dbox = {16'd680, 16'd760, 16'd650, 16'd700};
		1: dbox = {16'd680, 16'd820, 16'd650, 16'd760};
		2: dbox = {16'd700, 16'd860, 16'd650, 16'd820};
		3: dbox = {16'd700, 16'd820, 16'd680, 16'd700};
		default: dbox = {16'd710, 16'd820, 16'd700, 16'd700};
		endcase
	endfunction
	function integer dpd(input integer k);
		dpd = dsel ? (k == 1 ? 32 - W : 0) : k == 1 ? 64 - W : k == 3 ? 128 - W : 0;
	endfunction
	function integer dad(input integer k);
		dad = dsel ? (k == 1 ? DB + 32'h1400 - 606 - 36 * 32 : k == 2 ? (MY + 10 - 50) * W + MX + 10 - 606 : 0) :
		      k == 1 ? DB + 32'h100 - 760 - 650 * 64 :
		      k == 3 ? DB + 32'h900 - 700 - 680 * 128 : k == 4 ? 40 * W + 3 : 0;
	endfunction
	function integer dn(input integer d);
		dn = dsel ? 3 : 5;
	endfunction
	task dinit;
		integer k, a;
		begin
			for (k = 0; k <= dn(0); k = k + 1) begin
				bus(1, 4'hF, 32'h38000000 + CLD + 16 * k, k == dn(0) ? 32'h7FFF7FFF : dbox(k) & 32'hFFFFFFFF);
				bus(1, 4'hF, 32'h38000000 + CLD + 16 * k + 4, k == dn(0) ? 32'h7FFF7FFF : dbox(k) >> 32);
				bus(1, 4'hF, 32'h38000000 + CLD + 16 * k + 8, k == dn(0) ? 0 : dpd(k) & 32'hFFFF);
				bus(1, 4'hF, 32'h38000000 + CLD + 16 * k + 12, k == dn(0) ? 0 : dad(k));
			end
			for (a = 0; a < DN; a = a + 4) begin
				bus(1, 4'hF, 32'h38000000 + DB + a, {tl(a + 3, 5), tl(a + 2, 5), tl(a + 1, 5), tl(a, 5)});
				for (k = 0; k < 4; k = k + 1) dmm[a + k] = tl(a + k, 5);
			end
			mload;
		end
	endtask
	// model: pixel (x, y) of the op becomes gxf(alu, v, d) under mask m
	task dpix(input integer x, input integer y, input [7:0] v, input [7:0] m, input [3:0] alu);
		integer k, a, hit;
		reg [63:0] bx;
		begin
			hit = -1;
			for (k = 0; k < dn(0); k = k + 1) begin
				bx = dbox(k);
				if (x >= bx[15:0] && x < bx[47:32] && y >= bx[31:16] && y < bx[63:48]) hit = k;
			end
			if (hit >= 0) begin
				a = dad(hit) + x + y * (W + dpd(hit));
				if (a >= DB && a < DB + DN)
					dmm[a - DB] = (dmm[a - DB] & ~m) | (gxf(alu, v, dmm[a - DB]) & m);
				else if (a % W >= MX && a % W < MX + MW && a / W >= MY && a / W < MY + MH) begin
					a = (a / W - MY) * MW + a % W - MX;
					mdl[a] = (mdl[a] & ~m) | (gxf(alu, v, mdl[a]) & m);
				end
				else if (dad(hit) != 0 || dpd(hit) != 0) $display("  dpix %0d,%0d: address %x outside the models", x, y, a);
			end
		end
	endtask
	task dcheck(input [8*24-1:0] what);
		integer a, k;
		begin
			mcheck(what);
			nbad = 0;
			for (a = 0; a < DN; a = a + 4) begin
				bus(0, 4'hF, 32'h38000000 + DB + a, 0);
				for (k = 0; k < 4; k = k + 1)
					if (q[8*k +: 8] != dmm[a + k]) begin
						nbad = nbad + 1;
						if (nbad < 10) $display("  %0s off-screen bad at +%x: %02x want %02x", what,
						    a + k, q[8*k +: 8], dmm[a + k]);
					end
			end
			$display("%0s, off screen: %0d wrong pixels", what, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask
	// X line (6000 / 2001) through the list, screen x0, y0 to x1, y1
	task dline(input integer x0, input integer y0, input integer x1, input integer y1);
		integer x, y, dx, dy, sx, sy, mj, mn, xch, e, k;
		begin
			lw(32'h3900D330, y0 - 645, x0 - 690); lw(32'h3900E310, y1 - 645, x1 - 690);
			x = x0; y = y0;
			dx = x1 - x0; dy = y1 - y0;
			sx = dx < 0 ? -1 : 1; sy = dy < 0 ? -1 : 1;
			dx = dx * sx; dy = dy * sy;
			xch = dy > dx; mj = xch ? dy : dx; mn = xch ? dx : dy;
			e = 2 * mn - mj - 1;
			for (k = 0; k <= mj; k = k + 1) begin
				dpix(x, y, 8'h4E, 8'hFF, lgx);
				if (e < 0) begin
					e = e + 2 * mn;
					if (xch) y = y + sy; else x = x + sx;
				end else begin
					e = e + 2 * mn - 2 * mj;
					x = x + sx; y = y + sy;
				end
			end
		end
	endtask
	// X server text (X:C30D0 PolyText / X:C338C ImageText): glyph cell
	// 0x2B0 at x, rows 40 .. 59, advances 9 then 5 in two chunks, each
	// ended by MPC cend (0x03B7 or 0x03C7)
	// glyph rows from xt_ys (the font's maximum ascent); the ImageText box
	// (r9A at the chunk end) is rows 40 .. 59
	integer xt_ys = 40;
	task xtext(input integer x, input [15:0] cend);
		begin
			bus(1, 4'hF, 32'h39002270, xt_dl);
			bus(1, 4'hF, 32'h39002274, 32'h601021CB);
			if (xt_cl) cflush(16'h21CB, {16'h61B6, cend}, xt_cla);
			bus(1, 4'hF, 32'h390011EC, 32'h848F4620);
			bus(1, 4'hF, 32'h39001260, 32'h09090909);
			bus(1, 4'hF, 32'h39002264, 32'h04040404);
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
			bus(1, 4'hF, 32'h3900126C, 32'h00640064);
			bus(1, 4'hF, 32'h390023E8, 32'h00200500);
			bus(1, 4'hF, 32'h390023D8, x << 16);
			bus(1, 4'hF, 32'h390023D4, xt_ys << 16);
			bus(1, 4'hF, 32'h390023D0, 32'h003C0000);
			bus(1, 4'hF, 32'h390023DC, 32'h002B0000);
			bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000 + x);
			bus(1, 4'hF, 32'h3900D7C0, 32'h3F147E40);
			bus(1, 4'hF, 32'h390011FC, 32'h000021B0);
			bus(1, 4'hF, 32'h3900CEB0, 32'h00000000);
			bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
			bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
			bus(1, 4'hF, 32'h390011F4, 32'h00000000);
			if (cend == 16'h03C7) begin
				bus(1, 4'hF, 32'h39001268, 32'h0028003C);
				bus(1, 4'hF, 32'h3900D7B8, 32'h3F000000);
			end
			bus(1, 4'hF, 32'h390021FC, {16'd0, xt_cl ? 16'h0050 : cend});
			bus(1, 4'hF, 32'h3900CEB0, 32'h00000000);
			bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
			bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
			bus(1, 4'hF, 32'h390011F4, 32'h00000000);
			bus(1, 4'hF, 32'h390021FC, {16'd0, xt_cl ? 16'h0050 : cend});
			bus(1, 4'hF, 32'h39000100, cend == 16'h03C7 ? 32'hFFEE0001 : 32'hFFEE0000);
		end
	endtask
	// check x .. x+19, rows 38 .. 61 after xtext: glyph bits 0x09, the
	// cells' other pixels 0x04 when opaque, the pattern elsewhere
	task xtchk(input integer x, input integer opq, input [8*24-1:0] what);
		integer i, j;
		reg [7:0] e;
		begin
			nbad = 0;
			for (j = 38; j < 62; j = j + 1)
				for (i = x; i < x + 20; i = i + 1) begin
					bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
					e = cp(i, j);
					if (j >= xt_ys && j < 60 && i < x + 14) begin
						if ((gl(j - xt_ys) >> (i < x + 9 ? i - x : i - x - 9)) & 1) e = xt_x ? e ^ 8'h09 : 8'h09;
						else if (opq && j >= 40) e = 8'h04;
					end
					if (xt_cl && !clin(i, j)) e = cp(i, j);
					if (q[8 * (i % 4) +: 8] != e) begin
						nbad = nbad + 1;
						if (nbad < 10) $display("  %0s bad at %0d,%0d: %02x want %02x", what, i, j, q[8 * (i % 4) +: 8], e);
					end
				end
			$display("%0s: %0d wrong pixels", what, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask
	task xstore(input [7:0] pix, input [15:0] r, input [15:0] g, input [15:0] b,
	            input [7:0] fl);
		begin
			bus(1, 4'hF, 32'h39000238, {fl, b[15:8], g[15:8], r[15:8]});
			bus(1, 4'hF, 32'h39000234, 32'h3F000000 + W*H + 32'h20 + 32'h30*pix);
			bus(1, 4'hF, 32'h390021FC, 32'h239C);
		end
	endtask

	// kernel K:3C473-3C9CF, 1280x1024 (resolution code 0), major 0
	task k_init;
		begin
			bus(1, 4'hF, TBC + 32'h100, 0); bus(1, 4'hF, TBC + 32'h00, 0);
			bus(1, 4'hF, TBC + 32'h04, 0);
			bus(1, 4'hF, TBC + 32'h0C, 32'h1F); bus(1, 4'hF, TBC + 32'h0C, 0);
			bus(1, 4'hF, SCN3 + 32'h16C, 32'h0E0E0000);
			bus(1, 4'hF, SCN3 + 32'h170, 32'h01010101);
			bus(1, 4'hF, SCN3 + 32'h174, 32'h01010101);
			bus(1, 4'hF, SCN + 32'h208, 1);
			bus(1, 4'hF, TBC + 32'h10, 32'h73F); bus(1, 4'hF, TBC + 32'h10, 32'h73F);
			bus(1, 4'h3, TBC + 32'h11C, 32'h3D0);
			bus(1, 4'hF, SCN + 32'h200, 0); bus(1, 4'hF, SCN + 32'h000, 32'h00FF0000);
			bus(1, 4'hF, SCN + 32'h190, 32'h08000667); bus(1, 4'hF, SCN + 32'h090, 32'h00FF0000);
			bus(1, 4'hF, SCN + 32'h208, 3);
			bus(1, 4'hF, TBC + 32'h104, 32'h0172014A); bus(1, 4'hF, TBC + 32'h108, 32'h00000136);
			bus(1, 4'hF, TBC + 32'h10C, 32'h01A7013F); bus(1, 4'hF, TBC + 32'h110, 32'h04050402);
			bus(1, 4'hF, TBC + 32'h114, 32'h042603FF);
			bus(1, 4'h3, TBC + 32'h100, 32'h438);
			bus(1, 4'hF, TBC + 32'h14, 0); bus(1, 4'hF, TBC + 32'h18, 32'h00FFFF1F);
			bus(1, 4'hF, TBC + 32'h14, 32'h00888810);
			bus(1, 4'hF, TBC + 32'h04, 32'h80); bus(1, 4'hF, TBC + 32'h04, 32'h8);
			// cursor command and position/window registers
			bt_a(12'h300); for (i = 0; i < 13; i = i + 1) bt_r(8'h00);
			// command 0-2, pixel read mask, blink mask
			bt_a(12'h201); bt_r(8'h40); bt_r(8'h00); bt_r(8'hC0); bt_r(8'hFF);
			bt_r(8'h00); bt_r(8'h00);
			// cursor colours 1-3
			bt_a(12'h181); bt_r(8'hFF); bt_r(8'h00); bt_r(8'h00); bt_r(8'h00);
			bt_r(8'hFF); bt_r(8'h00); bt_r(8'hFF); bt_r(8'hFF); bt_r(8'hFF);
			// overlay colours, palette: black
			bt_a(12'h100); for (i = 0; i < 48; i = i + 1) bt_r(8'h00);
			bt_a(12'h000); for (i = 0; i < 768; i = i + 1) bt_p(8'h00);
		end
	endtask

	// frame capture
	reg [23:0] fr [0:W*H-1];
	integer cx, cy, frames;
	reg vs_q, de_q;
	task capture;
		begin
			frames = 0; cx = 0; cy = 0; vs_q = vvs; de_q = 0;
			while (frames < 2) begin
				@(posedge cpx);
				if (vvs && !vs_q) frames = frames + 1;
				if (frames == 1) begin
					if (vde) begin
						if (cx < W && cy < H) fr[cy*W + cx] = {vr, vg, vb};
						cx = cx + 1;
					end else if (de_q) begin cx = 0; cy = cy + 1; end
				end
				vs_q = vvs; de_q = vde;
			end
		end
	endtask
	task chk(input integer x, input integer y, input [23:0] c, input [8*24-1:0] what);
		if (fr[y*W + x] !== c) begin
			$display("FAIL %0s at %0d,%0d: %06x, want %06x", what, x, y, fr[y*W + x], c);
			fails = fails + 1;
		end
	endtask
	integer lit;

	// zero-width lines: a 128 x 80 box at (600, 400), expected pixels in lx,
	// reference Bresenham from the start point, err = 2 min - maj - 1
	localparam LBX = 600, LBY = 400, LBW = 128, LBH = 80;
	reg [7:0] lx [0:LBW*LBH-1];
	integer lox, loy, lc0x, lc0y, lc1x, lc1y, lph, llen, ldsh, ldbl;
	reg [7:0] lfg, lbg;
	reg [31:0] lmsk;
	task lclear;
		integer x, y;
		begin
			for (y = 0; y < LBH; y = y + 1)
				for (x = 0; x < LBW; x = x + 4)
					bus(1, 4'hF, 32'h38000000 + (LBY + y) * W + LBX + x, 32'h03030303);
			for (x = 0; x < LBW*LBH; x = x + 1) lx[x] = 8'h03;
			ldsh = 0; ldbl = 0; lph = 0; llen = 0;
		end
	endtask
	// GC flush as b8128 / ValidateGC leave it, then MPC and 0x7A4
	task lgc(input [31:0] cmd, input [7:0] fg, input [7:0] bg, input integer ox, input integer oy,
	         input integer c0x, input integer c0y, input integer c1x, input integer c1y,
	         input [15:0] mpc, input [15:0] l2);
		begin
			lfg = fg; lbg = bg; lox = ox; loy = oy;
			lc0x = c0x; lc0y = c0y; lc1x = c1x; lc1y = c1y;
			bus(1, 4'hF, 32'h39002270, ldl);
			bus(1, 4'hF, 32'h390011EC, cmd);
			bus(1, 4'hF, 32'h39001260, {4{fg}});
			bus(1, 4'hF, 32'h39002264, {4{bg}});
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
			bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, 32'h00000500);
			bus(1, 4'hF, 32'h39002208, (oy << 16) | ox);
			bus(1, 4'hF, 32'h390023C0, (c0y << 16) | c0x);
			bus(1, 4'hF, 32'h390023C4, (c1y << 16) | c1x);
			if (mpc != 16'd0) begin
				bus(1, 4'hF, 32'h390011FC, {16'd0, mpc});
				bus(1, 4'hF, 32'h3900D7A4, {16'd0, l2});
			end
		end
	endtask
	// dash pattern load (X:B8418): offset, chain, mask, length, MPC 0x03AC
	task ldash(input integer off, input [31:0] msk, input integer len, input dbl);
		begin
			ldsh = 1; ldbl = dbl; lmsk = msk; llen = len;
			bus(1, 4'hF, 32'h3900226C, ((off * 4) << 16) | (off * 4));
			bus(1, 4'hF, 32'h3900127C, 32'hA0102010);
			bus(1, 4'hF, 32'h39002268, dbl ? 32'h2024239F : 32'h2024239C);
			bus(1, 4'hF, 32'h39000234, msk);
			bus(1, 4'hF, 32'h39000238, len);
			bus(1, 4'hF, 32'h390021FC, 32'h000003AC);
		end
	endtask
	task lw(input [31:0] a, input integer y, input integer x);
		bus(1, 4'hF, a, ((y & 16'hFFFF) << 16) | (x & 16'hFFFF));
	endtask
	task lref(input integer x0, input integer y0, input integer x1, input integer y1, input skl);
		integer x, y, dx, dy, sx, sy, mj, mn, xch, e, k, np, on;
		begin
			x = x0 + lox; y = y0 + loy;
			dx = x1 - x0; dy = y1 - y0;
			sx = dx < 0 ? -1 : 1; sy = dy < 0 ? -1 : 1;
			dx = dx * sx; dy = dy * sy;
			xch = dy > dx; mj = xch ? dy : dx; mn = xch ? dx : dy;
			e = 2 * mn - mj - 1;
			np = (skl && mj == 0) ? 0 : mj - skl + 1;
			for (k = 0; k < np; k = k + 1) begin
				on = !ldsh || lmsk[lph];
				if (x >= lc0x && x < lc1x && y >= lc0y && y < lc1y && (on || ldbl) && (!kcl || clin(x, y)) &&
				    x >= LBX && x < LBX + LBW && y >= LBY && y < LBY + LBH)
					lx[(y - LBY) * LBW + x - LBX] = gxf(lgx, on ? lfg : lbg, lx[(y - LBY) * LBW + x - LBX]);
				lph = (lph + 1 == llen) ? 0 : lph + 1;
				if (e < 0) begin
					e = e + 2 * mn;
					if (xch) y = y + sy; else x = x + sx;
				end else begin
					e = e + 2 * mn - 2 * mj;
					x = x + sx; y = y + sy;
				end
			end
		end
	endtask
	task lchk(input [8*24-1:0] what);
		integer x, y, k, nfg, nbg;
		begin
			nbad = 0; nfg = 0; nbg = 0;
			for (x = 0; x < LBW*LBH; x = x + 1) begin
				if (lx[x] == lfg) nfg = nfg + 1;
				if (lx[x] == lbg) nbg = nbg + 1;
			end
			for (y = 0; y < LBH; y = y + 1)
				for (x = 0; x < LBW; x = x + 4) begin
					bus(0, 4'hF, 32'h38000000 + (LBY + y) * W + LBX + x, 0);
					for (k = 0; k < 4; k = k + 1)
						if (q[8*k +: 8] != lx[y * LBW + x + k]) begin
							nbad = nbad + 1;
							if (nbad < 6) $display("  %0s bad at %0d,%0d: %02x want %02x", what,
							    LBX + x + k, LBY + y, q[8*k +: 8], lx[y * LBW + x + k]);
						end
				end
			$display("lines %0s (%0d FG, %0d BG): %0d wrong pixels", what, nfg, nbg, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask


	// X server solid fills: model of 680..919 x 640..767
	localparam MX = 680, MY = 640, MW = 240, MH = 128;
	reg [7:0] mdl [0:MW*MH-1];
	// GC clip box 0x23C0 .. 0x23C4-1 and origin 0x2208 as xgc writes them;
	// rectangles land at {y, x} + origin, drawn where that is inside the box
	integer kc0x = 0, kc0y = 0, kc1x = W, kc1y = H, kox = 0, koy = 0;
	function kin(input integer x, input integer y);
		kin = x >= kc0x && x < kc1x && y >= kc0y && y < kc1y && (!kcl || clin(x, y));
	endfunction
	function [7:0] gxf(input [3:0] f, input [7:0] s, input [7:0] d);
		gxf = ({8{f[0]}} & s & d) | ({8{f[1]}} & s & ~d) | ({8{f[2]}} & ~s & d) | ({8{f[3]}} & ~s & ~d);
	endfunction
	task mspan(input integer x0, input integer x1, input integer y, input [7:0] fg,
	           input [7:0] m, input [3:0] alu);
		integer x;
		for (x = x0; x < x1; x = x + 1)
			if (kin(x, y))
				mdl[(y - MY) * MW + x - MX] = (mdl[(y - MY) * MW + x - MX] & ~m) |
				                              (gxf(alu, fg, mdl[(y - MY) * MW + x - MX]) & m);
	endtask
	function integer fceil(input integer a, input integer b);
		fceil = (a >= 0) ? (a + b - 1) / b : -((-a) / b);
	endfunction
	// edge slope as X:C5DC0 / X:C4D6C: {floor(dx / dy), dx mod dy}, and
	// the weight |r - dy|
	function [31:0] xslope(input integer dx, input integer dy);
		integer q, r;
		begin
			if (dy == 0) begin q = 0; r = 0; end
			else if (dx >= 0) begin q = dx / dy; r = dx - q * dy; end
			else if (dx >= -dy) begin q = -1; r = dx + dy; end
			else begin q = (dx - dy + 1) / dy; r = dx - q * dy; end
			xslope = {q[15:0], r[15:0]};
		end
	endfunction
	function [15:0] xwt(input integer dx, input integer dy);
		integer r;
		begin
			r = xslope(dx, dy) & 32'hFFFF;
			xwt = (r >= dy) ? r - dy : dy - r;
		end
	endfunction
	// ValidateGC register list and op setup (X:B8128) for one descriptor
	task xgc(input [31:0] l70, input [31:0] l74, input [31:0] cmd, input [7:0] fg,
	         input [7:0] m);
		begin
			bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 0);
			bus(1, 4'hF, 32'h39002270, l70); bus(1, 4'hF, 32'h39002274, l74);
			bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
			bus(1, 4'hF, 32'h390011EC, cmd);
			bus(1, 4'hF, 32'h39001260, {4{fg}}); bus(1, 4'hF, 32'h39002264, 32'h01010101);
			bus(1, 4'hF, 32'h390021F0, {4{m}}); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, 32'h00000500);
			bus(1, 4'hF, 32'h39002208, ((koy & 16'hFFFF) << 16) | (kox & 16'hFFFF));
			bus(1, 4'hF, 32'h390023C0, ((kc0y & 16'hFFFF) << 16) | (kc0x & 16'hFFFF));
			bus(1, 4'hF, 32'h390023C4, ((kc1y & 16'hFFFF) << 16) | (kc1x & 16'hFFFF));
		end
	endtask
	// shaped window (xeyes): two ellipse-like eyes in a 300 x 300 window
	// at ESX, ESY; clip list of 2-row bands, two boxes each (300 boxes)
	localparam ESX = 200, ESY = 560, ESN = 300;
	localparam [31:0] CLE = 32'h001B0004;
	reg [7:0] emd [0:ESN*ESN-1];
	integer eclk;
	function integer ehw(input integer y);           // eye half width at row y
		ehw = 10 + ((y & ~1) * (299 - (y & ~1)) * 60) / 22350;
	endfunction
	function ein(input integer x, input integer y);  // screen x, y
		integer rx, ry;
		begin
			rx = x - ESX; ry = y - ESY;
			ein = ry >= 0 && ry < ESN && rx >= 0 && rx < ESN &&
			      ((rx >= 75 - ehw(ry) && rx < 75 + ehw(ry)) || (rx >= 225 - ehw(ry) && rx < 225 + ehw(ry)));
		end
	endfunction
	task eload;
		integer k, b, y, x1, a;
		begin
			for (k = 0; k <= ESN; k = k + 1) begin
				b = k / 2; y = 2 * b;
				x1 = ESX + ((k & 1) ? 225 : 75) - ehw(y);
				a = 32'h38000000 + CLE + 16 * k;
				if (k == ESN) begin
					bus(1, 4'hF, a, 32'h7FFF7FFF); bus(1, 4'hF, a + 4, 32'h7FFF7FFF);
				end else begin
					bus(1, 4'hF, a, ((ESY + y) << 16) | x1);
					bus(1, 4'hF, a + 4, ((ESY + y + 2) << 16) | (x1 + 2 * ehw(y)));
				end
				bus(1, 4'hF, a + 8, 0); bus(1, 4'hF, a + 12, 0);
			end
		end
	endtask
	// clocks until the engine is idle
	task ewait;
		begin
			eclk = 0;
			@(posedge clk);
			while (io.g_eng.engine.busy) begin @(posedge clk); eclk = eclk + 1; end
		end
	endtask
	// X line from x0, y0 to x1, y1 (window relative), model as lref
	task eline(input integer x0, input integer y0, input integer x1, input integer y1);
		integer x, y, dx, dy, sx, sy, mj, mn, xch, e, k;
		begin
			lw(32'h3900D330, y0, x0); lw(32'h3900E310, y1, x1);
			ewait;
			$display("  shaped line %0d,%0d - %0d,%0d: %0d clocks", x0, y0, x1, y1, eclk);
			x = x0 + ESX; y = y0 + ESY;
			dx = x1 - x0; dy = y1 - y0;
			sx = dx < 0 ? -1 : 1; sy = dy < 0 ? -1 : 1;
			dx = dx * sx; dy = dy * sy;
			xch = dy > dx; mj = xch ? dy : dx; mn = xch ? dx : dy;
			e = 2 * mn - mj - 1;
			for (k = 0; k <= mj; k = k + 1) begin
				if (ein(x, y)) emd[(y - ESY) * ESN + x - ESX] = 8'h0F;
				if (e < 0) begin
					e = e + 2 * mn;
					if (xch) y = y + sy; else x = x + sx;
				end else begin
					e = e + 2 * mn - 2 * mj;
					x = x + sx; y = y + sy;
				end
			end
		end
	endtask
	task echeck(input [8*24-1:0] what);
		integer x, y, k, rows, rf;
		begin
			nbad = 0; rows = 0;
			for (y = 0; y < ESN; y = y + 1) begin
				rf = 0;
				for (x = 0; x < ESN; x = x + 4) begin
					bus(0, 4'hF, 32'h38000000 + (ESY + y) * W + ESX + x, 0);
					for (k = 0; k < 4; k = k + 1) begin
						if (q[8*k +: 8] == 8'h61) rf = 1;
						if (q[8*k +: 8] != emd[y * ESN + x + k]) begin
							nbad = nbad + 1;
							if (nbad < 6) $display("  %0s bad at %0d,%0d: %02x want %02x", what,
							    ESX + x + k, ESY + y, q[8*k +: 8], emd[y * ESN + x + k]);
						end
					end
				end
				rows = rows + rf;
			end
			$display("%0s (%0d rows filled): %0d wrong pixels", what, rows, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask
	task eyes;
		integer x, y;
		begin
			for (y = ESY; y < ESY + ESN; y = y + 1)
				for (x = ESX; x < ESX + ESN; x = x + 4)
					bus(1, 4'hF, 32'h38000000 + y * W + x, 32'h03030303);
			eload;
			kc0x = -32768; kc0y = -32768; kc1x = 32767; kc1y = 32767;
			kox = ESX; koy = ESY;
			xgc(32'h00272003, 32'h60102097, 32'h848B4628, 8'h61, 8'hFF);
			cflush(16'h2097, 32'h60102090, CLE);
			ewait;
			$display("  shaped: clip list load %0d clocks", eclk);
			bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
			bus(1, 4'hF, 32'h3900D330, 0);
			bus(1, 4'hF, 32'h3900E324, (ESN << 16) | ESN);
			ewait;
			$display("  shaped: 300 x 300 fill %0d clocks", eclk);
			for (y = 0; y < ESN; y = y + 1)
				for (x = 0; x < ESN; x = x + 1)
					emd[y * ESN + x] = ein(ESX + x, ESY + y) ? 8'h61 : 8'h03;
			echeck("shaped: fill (608F)");
			kox = 0; koy = 0;
			kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
			lclear;
			ldl = 32'h00002003; lgx = 3;
			lgc(32'h848F0420, 8'h0F, 8'h04, ESX, ESY, 0, 0, W, H, 16'h0000, 16'h0000);
			cflush(16'h2098, 32'h60102001, CLE);
			bus(1, 4'hF, 32'h390011FC, 32'h6000); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
			bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
			eline(0, 0, 299, 299);
			eline(10, 298, 290, 3);
			eline(150, 0, 158, 299);
			eline(0, 150, 299, 153);
			eline(299, 40, 2, 260);
			echeck("shaped: lines");
		end
	endtask
	// PolyFillRect (X:C5144) / FillSpans (X:C56F8), descriptor 3: MPC
	// 0x6000, 0x7A4 = 0x0004, then 0x330 = {y, x}, 0x324 = {h, w} per box
	task xsolid(input [7:0] fg, input [7:0] m, input [3:0] alu);
		begin
			xgc({16'h0027, 12'h200, alu}, 32'h6010200F,
			    (alu == 0 || alu == 3 || alu == 12 || alu == 15) ? 32'h848B4628 : 32'h848F4628, fg, m);
			bus(1, 4'hF, 32'h390011FC, 32'h6000); bus(1, 4'hF, 32'h3900D7A4, 32'h0004);
		end
	endtask
	task xbox(input integer x, input integer y, input integer w, input integer h,
	          input [7:0] fg, input [7:0] m, input [3:0] alu);
		integer k;
		begin
			bus(1, 4'hF, 32'h3900D330, (y << 16) | x);
			bus(1, 4'hF, 32'h3900E324, (h << 16) | w);
			for (k = y + koy; k < y + h + koy; k = k + 1) mspan(x + kox, x + w + kox, k, fg, m, alu);
		end
	endtask
	// a reference with g idle clocks after it (the CPU's work between
	// writes); cyc counts the clocks of a run of them
	integer cyc;
	task fbus(input w, input [31:0] a, input [31:0] d, input integer g);
		begin
			stb <= 1; we <= w; adr <= a; wdat <= d; sel <= 4'hF;
			n = 0;
			@(posedge clk); cyc = cyc + 1;
			while (!ack) begin @(posedge clk); n = n + 1; cyc = cyc + 1;
				if (n > 100000) begin $display("FAIL bus hang %08x", a); $finish; end end
			q = rdat; stb <= 0; we <= 0;
			repeat (g) begin @(posedge clk); cyc = cyc + 1; end
		end
	endtask
	// x11perf-style 10 x 10 fills: 0x330 / 0x324 pairs back to back, g
	// clocks of CPU work after each write; every rd-th box reads the
	// position back, a frame buffer pixel inside the box and the status
	task xburst(input integer g, input integer rd, input [7:0] fg, input [8*24-1:0] what);
		integer k, x, y, bad, r;
		begin
			xsolid(fg, 8'hFF, 4'd3);
			@(posedge clk);
			cyc = 0; bad = 0;
			for (k = 0; k < 96; k = k + 1) begin
				x = 682 + (k % 16) * 14; y = 642 + (k / 16) * 12;
				fbus(1, 32'h3900D330, (y << 16) | x, g);
				fbus(1, 32'h3900E324, (10 << 16) | 10, g);
				mspan(x, x + 10, y, fg, 8'hFF, 4'd3);
				for (r = y + 1; r < y + 10; r = r + 1) mspan(x, x + 10, r, fg, 8'hFF, 4'd3);
				if (rd != 0 && k % rd == rd - 1) begin
					fbus(0, 32'h3900D330, 0, g);
					if (q != ((y << 16) | x)) bad = bad + 1;
					fbus(0, 32'h38000000 + (y + 9) * W + x + 8, 0, g);
					if (q[15:0] != {fg, fg}) bad = bad + 1;
					fbus(0, TBC + 32'h18, 0, g);
				end
			end
			$display("10x10 %0s: 96 boxes %0d clocks (%0d per box), %0d wrong reads",
			         what, cyc, cyc / 96, bad);
			if (bad != 0) fails = fails + 1;
			mcheck(what);
		end
	endtask
	// FillPolygon trapezoid (X:C5CF0, descriptor 0xB, after MPC 0x608F):
	// edges from xl / xr at ytop with slopes dx / dy, error term 0
	task xtrap(input integer xl, input integer dxl, input integer dyl, input integer xr,
	           input integer dxr, input integer dyr, input integer yt, input integer yb,
	           input [7:0] fg, input [7:0] m, input [3:0] alu);
		integer k;
		begin
			bus(1, 4'hF, 32'h390013C8, xslope(dxl, dyl));
			bus(1, 4'hF, 32'h390023CC, xslope(dxr, dyr));
			bus(1, 4'hF, 32'h390023D4, (yt << 16) | xwt(dxl, dyl));
			bus(1, 4'hF, 32'h390023DC, (yb << 16) | xwt(dxr, dyr));
			bus(1, 4'hF, 32'h390023D0, (xl << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h390023D8, (xr << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h390011FC, tzm);
			for (k = yt; k < yb; k = k + 1)
				mspan(xl + fceil((k - yt) * dxl, dyl), xr + fceil((k - yt) * dxr, dyr), k, fg, m, alu);
		end
	endtask
	// filled triangle (X:C4B74, descriptor 0xD), points sorted by y; with
	// tri_ob set, ALU entry 0x2000 + tri_ob, whose overlay (GX tri_gx) is
	// loaded right before MPC 0x639C with no gap
	reg [9:0] tri_ob = 0;
	reg [3:0] tri_gx = 3;
	task xtri(input integer x0, input integer y0, input integer x1, input integer y1,
	          input integer x2, input integer y2, input [7:0] fg);
		integer k, a, c, sl, xs, xe;
		reg [31:0] cmd;
		begin
			xgc({16'h03A6, tri_ob ? {6'b001000, tri_ob} : 16'h2003}, 32'h601023A4, 32'h848B8610, fg, 8'hFF);
			if (tri_ob)
				xovl(24'h143A70, tri_ob, 9, {32'hDB0E70C0 | tri_gx, 32'h0003CBED, 32'hDB0D70C6, 32'h00028BED,
				     32'hDB0C70C6, 32'h00018BED, 32'hDB0B70C6, 32'h00008BED, 32'h00096010});
			bus(1, 4'hF, 32'h390011FC, 32'h639C);
			cmd = 32'h848B8610;
			if (y1 != y0) begin
				if ($signed(xslope(x1 - x0, y1 - y0)) < $signed(xslope(x2 - x0, y2 - y0)) &&
				    xslope(x1 - x0, y1 - y0) >> 16 != xslope(x2 - x0, y2 - y0) >> 16) cmd[0] = 1;
				else if (xslope(x1 - x0, y1 - y0) >> 16 == xslope(x2 - x0, y2 - y0) >> 16 &&
				    (y2 - y0) * (x1 - x0) < (x2 - x0) * (y1 - y0)) cmd[0] = 1;
				bus(1, 4'hF, 32'h390013C8, xslope(x2 - x0, y2 - y0));
				bus(1, 4'hF, 32'h390013D4, (y0 << 16) | xwt(x2 - x0, y2 - y0));
				bus(1, 4'hF, 32'h390013CC, xslope(x1 - x0, y1 - y0));
				bus(1, 4'hF, 32'h390013DC, (y1 << 16) | xwt(x1 - x0, y1 - y0));
				bus(1, 4'hF, 32'h390011EC, cmd);
				bus(1, 4'hF, 32'h39002270, xslope(x2 - x1, y2 - y1));
				bus(1, 4'hF, 32'h3900226C, (y2 << 16) | xwt(x2 - x1, y2 - y1));
			end else begin
				if (x0 >= x1) cmd[0] = 1;
				bus(1, 4'hF, 32'h390013C8, xslope(x2 - x0, y2 - y0));
				bus(1, 4'hF, 32'h390013D4, (y0 << 16) | xwt(x2 - x0, y2 - y0));
				bus(1, 4'hF, 32'h390011EC, cmd);
				bus(1, 4'hF, 32'h39002270, xslope(x2 - x1, y2 - y1));
				bus(1, 4'hF, 32'h390023CC, xslope(x2 - x1, y2 - y1));
				bus(1, 4'hF, 32'h3900226C, (y2 << 16) | xwt(x2 - x1, y2 - y1));
				bus(1, 4'hF, 32'h390013DC, (y2 << 16) | xwt(x2 - x1, y2 - y1));
			end
			bus(1, 4'hF, 32'h390023D0, (x0 << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h390023D8, (((y1 != y0) ? x0 : x1) << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h390021FC, 32'h239D);
			for (k = y0; k < y2; k = k + 1) begin
				a = x0 + fceil((k - y0) * (x2 - x0), y2 - y0);
				c = (k < y1) ? x0 + fceil((k - y0) * (x1 - x0), y1 - y0) :
				               x1 + fceil((k - y1) * (x2 - x1), y2 - y1);
				if (cmd[0]) mspan(c, a, k, fg, 8'hFF, tri_ob ? tri_gx : 4'd3);
				else        mspan(a, c, k, fg, 8'hFF, tri_ob ? tri_gx : 4'd3);
			end
		end
	endtask
	// transparent (0x2012) or opaque (0x2014) stipple 0x6010 rectangle
	// from plane 7 of the copy pattern at sx, sy, as X:C537C issues it
	task xtilec(input integer sx, input integer sy, input integer x, input integer y,
	            input integer w, input integer h, input stip, input [7:0] fg);
		integer i, j;
		reg [7:0] c;
		begin
			xgc(32'h00272003, 32'h601020AF, stip ? 32'h848B4640 : 32'h848B4660, fg, 8'hFF);
			bus(1, 4'hF, 32'h39001268, stip ? 32'h20222014 : 32'h20222012);
			bus(1, 4'hF, 32'h390011FC, 32'h6010); bus(1, 4'hF, 32'h3900D7A4, 32'h20A8);
			bus(1, 4'hF, 32'h3900D7C0, 32'h3F000000 + sy * W + sx);
			bus(1, 4'hF, 32'h390023E8, (W << 16) | W);
			bus(1, 4'hF, 32'h3900D330, (y << 16) | x);
			bus(1, 4'hF, 32'h3900E324, (h << 16) | w);
			for (j = y; j < y + h; j = j + 1)
				for (i = x; i < x + w; i = i + 1) begin
					c = cp(sx + i - x, sy + j - y);
					if (kin(i + kox, j + koy) && (stip || c[7]))
						mdl[(j + koy - MY) * MW + i + kox - MX] = c[7] ? fg : 8'h01;
				end
		end
	endtask
	// patterns: 16 x 16 at 0x190000, pitch 16; bit 6 is the stipple
	localparam [31:0] PAT = 32'h00190000;
	function [7:0] tp(input integer c, input integer r);
		tp = (c * 37) ^ (r * 11) ^ 8'h5A;
	endfunction
	task ppix(input integer x, input integer y, input integer c, input integer r,
	          input [15:0] lab, input [7:0] fg, input [7:0] bg);
		reg [7:0] p;
		begin
			p = tp(c & 15, r & 15);
			if (lab == 16'h0011) mdl[(y - MY) * MW + x - MX] = p;
			else if (p[6])       mdl[(y - MY) * MW + x - MX] = fg;
			else if (lab == 16'h2014) mdl[(y - MY) * MW + x - MX] = bg;
		end
	endtask
	// op setup (X:B8128) for descriptor 4 or 0xC, then X:B8634: the fill
	// style's routine in 0x268 and the pattern load (X:B854C, ROM 0x2147)
	task xpat(input [15:0] lab, input [31:0] cmd, input [7:0] fg, input [7:0] bg,
	          input [31:0] src);
		begin
			bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 0);
			bus(1, 4'hF, 32'h39002270, 32'h00272130); bus(1, 4'hF, 32'h39002274, 32'h601023BD);
			bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
			bus(1, 4'hF, 32'h390023CC, 32'h012C012C); bus(1, 4'hF, 32'h390011EC, cmd);
			bus(1, 4'hF, 32'h39001260, {4{fg}}); bus(1, 4'hF, 32'h39002264, {4{bg}});
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, 32'h00000500); bus(1, 4'hF, 32'h39002208, 0);
			bus(1, 4'hF, 32'h390023C0, 0); bus(1, 4'hF, 32'h390023C4, 32'h04000500);
			bus(1, 4'hF, 32'h39000100, 32'h0D0C0FFE); bus(1, 4'hF, 32'h3900D7C0, src);
			bus(1, 4'hF, 32'h3900227C, 32'hA040E040); bus(1, 4'hF, 32'h39002268, {16'h6010, lab});
			bus(1, 4'hF, 32'h390011EC, 32'h84804648); bus(1, 4'hF, 32'h390023D0, 0);
			bus(1, 4'hF, 32'h390023D8, 32'h01000000); bus(1, 4'hF, 32'h390023D4, 0);
			bus(1, 4'hF, 32'h390023DC, 32'h00010000); bus(1, 4'hF, 32'h390023E8, 32'h00100000);
			bus(1, 4'hF, 32'h3900E7C0, src); bus(1, 4'hF, 32'h390021FC, 32'h2147);
			bus(1, 4'hF, 32'h390013E8, 32'h00000500); bus(1, 4'hF, 32'h390011EC, cmd);
		end
	endtask
	// PolyFillRect (X:C52AC) / FillSpans (X:C58A8) box: pattern at the
	// box's screen position
	task pbox(input integer x, input integer y, input integer w, input integer h,
	          input [15:0] lab, input [7:0] fg, input [7:0] bg);
		integer i, j;
		begin
			bus(1, 4'hF, 32'h3900D330, (y << 16) | x);
			bus(1, 4'hF, 32'h3900E324, (h << 16) | w);
			for (j = y; j < y + h; j = j + 1)
				for (i = x; i < x + w; i = i + 1) if (!kcl || clin(i, j)) ppix(i, j, i, j, lab, fg, bg);
		end
	endtask
	// tiled trapezoid (X:C5F14): as X:C5CF0 plus the phase, 0x268 = x & 15,
	// 0x26C = y & 15, then MPC 0x239F
	task ptrap(input integer xl, input integer dxl, input integer dyl, input integer xr,
	           input integer dxr, input integer dyr, input integer yt, input integer yb);
		integer i, k;
		begin
			bus(1, 4'hF, 32'h390013C8, xslope(dxl, dyl));
			bus(1, 4'hF, 32'h390023CC, xslope(dxr, dyr));
			bus(1, 4'hF, 32'h390023D4, (yt << 16) | xwt(dxl, dyl));
			bus(1, 4'hF, 32'h3900226C, yt & 15);
			bus(1, 4'hF, 32'h390023DC, (yb << 16) | xwt(dxr, dyr));
			bus(1, 4'hF, 32'h390023D0, (xl << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h39002268, xl & 15);
			bus(1, 4'hF, 32'h390023D8, (xr << 16) | 16'hFFFF);
			bus(1, 4'hF, 32'h390011FC, 32'h239F);
			for (k = yt; k < yb; k = k + 1)
				for (i = xl + fceil((k - yt) * dxl, dyl); i < xr + fceil((k - yt) * dxr, dyr); i = i + 1)
					ppix(i, k, i, k, 16'h0011, 0, 0);
		end
	endtask
	// 32 x 32 tile at 0x194000 (pitch 32) for the large-tile path
	function [7:0] tl(input integer c, input integer r);
		tl = c * 3 + r * 17 + 8'h11;
	endfunction
	task mload;
		integer x, y, k;
		for (y = MY; y < MY + MH; y = y + 1)
			for (x = MX; x < MX + MW; x = x + 4) begin
				bus(0, 4'hF, 32'h38000000 + y * W + x, 0);
				for (k = 0; k < 4; k = k + 1) mdl[(y - MY) * MW + x + k - MX] = q[8*k +: 8];
			end
	endtask
	task mcheck(input [8*24-1:0] what);
		integer x, y, k;
		begin
			nbad = 0;
			for (y = MY; y < MY + MH; y = y + 1)
				for (x = MX; x < MX + MW; x = x + 4) begin
					bus(0, 4'hF, 32'h38000000 + y * W + x, 0);
					for (k = 0; k < 4; k = k + 1)
						if (q[8*k +: 8] != mdl[(y - MY) * MW + x + k - MX]) begin
							nbad = nbad + 1;
							if (nbad < 10) $display("  %0s bad at %0d,%0d: %02x want %02x", what,
							    x + k, y, q[8*k +: 8], mdl[(y - MY) * MW + x + k - MX]);
						end
				end
			$display("%0s: %0d wrong pixels", what, nbad);
			if (nbad != 0) fails = fails + 1;
		end
	endtask

	// stippled / tiled PolyText (X:C3688): the string goes as ImageText into
	// a 1-bit scratch pixmap (plane 5), then X:C6BF0 fills the text box tile
	// by tile through it: MPC 0x639C, 0x7A4 = 0x239E, per tile SRCPIX, mask
	// address 0x1270, 0x330, 0x324.  Stipple 2 x 2 checkerboard (plane 6),
	// tile 3 x 2; text drawable-relative at tx, top ty, 14 x 20
	localparam [31:0] SMK = 32'h001B0000, SST = 32'h001B8000, STL = 32'h001B8100, SMP = 32'h400;
	function sbit(input integer c, input integer r);
		sbit = ((c + r) & 1) == 0;
	endfunction
	function [7:0] stl(input integer c, input integer r);
		stl = 8'h30 + c * 5 + r * 7;
	endfunction
	function integer ffl(input integer a, input integer b);
		ffl = (a >= 0) ? a / b : -((-a + b - 1) / b);
	endfunction
	task xstext(input [15:0] lab, input [7:0] fg, input [7:0] bg, input integer ox, input integer oy,
	            input integer tx, input integer ty, input integer c0x, input integer c0y,
	            input integer c1x, input integer c1y, input cl);
		integer i, j, tw, ax, at, x1, y1, x2, y2, rx2, ry2, band, nb, c, m, sc, sr;
		begin
			tw = (lab == 16'h0011) ? 3 : 2;
			ax = ox + tx; at = oy + ty;
			for (j = 0; j < 2; j = j + 1)
				for (i = 0; i < 8; i = i + 4) begin
					bus(1, 4'hF, 32'h38000000 + SST + j * 8 + i,
					    i < 4 ? {16'h5555, 1'b0, sbit(1, j), 6'h15, 1'b0, sbit(0, j), 6'h15} : 32'h55555555);
					bus(1, 4'hF, 32'h38000000 + STL + j * 8 + i,
					    i < 4 ? {8'h99, stl(2, j), stl(1, j), stl(0, j)} : 32'h99999999);
				end
			// mask pixmap: stale bits in every plane
			for (j = 0; j < 20; j = j + 1)
				for (i = 0; i < 16; i = i + 4) bus(1, 4'hF, 32'h38000000 + SMK + j * SMP + i, 32'hFFFFFFFF);
			// scratch GC (depth 1, fg 0xFF, bg 0): op setup for slot 0x39C, flush
			bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 0);
			bus(1, 4'hF, 32'h39002270, 32'h01D021D1); bus(1, 4'hF, 32'h39002274, 32'h601021CB);
			bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
			bus(1, 4'hF, 32'h390023CC, 32'h012C012C); bus(1, 4'hF, 32'h390011EC, 32'h848B4620);
			bus(1, 4'hF, 32'h39001260, 32'hFFFFFFFF); bus(1, 4'hF, 32'h39002264, 0);
			bus(1, 4'hF, 32'h390021F0, 32'h20202020); bus(1, 4'hF, 32'h3900E7B8, 32'h3D000000 | SMK);
			bus(1, 4'hF, 32'h390023E8, SMP); bus(1, 4'hF, 32'h39002208, 0);
			bus(1, 4'hF, 32'h390023C0, 0); bus(1, 4'hF, 32'h390023C4, 32'h002003C0);
			// X:C384A..C38F7: glyphs at x 0, rows 0 .. 19 of the pixmap
			bus(1, 4'hF, 32'h3900126C, 32'h00640064); bus(1, 4'hF, 32'h390021F0, 32'h20202020);
			bus(1, 4'hF, 32'h390023E8, (32'h20 << 16) | SMP);
			bus(1, 4'hF, 32'h390023D8, 0); bus(1, 4'hF, 32'h390023D4, 0);
			bus(1, 4'hF, 32'h390023D0, 32'h00140000); bus(1, 4'hF, 32'h390023DC, 32'h00030000);
			bus(1, 4'hF, 32'h3900E7B8, 32'h3D000000 | SMK); bus(1, 4'hF, 32'h3900D7C0, 32'h3F147E40);
			bus(1, 4'hF, 32'h390011FC, 32'h21B0);
			bus(1, 4'hF, 32'h3900CEB0, 0); bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
			bus(1, 4'hF, 32'h3900CEB0, 0); bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
			// chunk end as ImageText (X:C39C5..C39EB), end marker, plane mask back
			bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE); bus(1, 4'hF, 32'h390011F4, 0);
			bus(1, 4'hF, 32'h39001268, 32'h00000014); bus(1, 4'hF, 32'h3900D7B8, 32'h3D000000 | SMK);
			bus(1, 4'hF, 32'h390011FC, 32'h03C7); bus(1, 4'hF, 32'h39000100, 32'hFFEE0002);
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
			// X:C6BF0: clip = GC clip box and text box
			x1 = (c0x > ax) ? c0x : ax;  y1 = (c0y > at) ? c0y : at;
			x2 = (c1x < ax + 14) ? c1x : ax + 14;  y2 = (c1y < at + 20) ? c1y : at + 20;
			rx2 = x2 - ox;  ry2 = y2 - oy;
			bus(1, 4'hF, 32'h390013C0, (y1 << 16) | x1); bus(1, 4'hF, 32'h390023C4, (y2 << 16) | x2);
			// op setup for slot 0x344 (X:B88F8), GC flush (X:B8249)
			bus(1, 4'hF, 32'h39001268, 32'h20230011); bus(1, 4'hF, 32'h3900226C, 32'h23CE23AD);
			bus(1, 4'hF, 32'h39002270, 32'h03C02003);
			if (cl) begin
				bus(1, 4'hF, 32'h39002274, 32'h005F23AD); bus(1, 4'hF, 32'h39002278, 32'h6010239E);
				bus(1, 4'hF, 32'h3900227C, 32'hA040E040); bus(1, 4'hF, 32'h390023CC, 32'h00FC00FC);
			end else begin
				bus(1, 4'hF, 32'h39002274, 32'h601023AD); bus(1, 4'hF, 32'h39002278, 0);
				bus(1, 4'hF, 32'h3900227C, 32'hA010E010); bus(1, 4'hF, 32'h390023CC, 32'h012C012C);
			end
			bus(1, 4'hF, 32'h390011EC, 32'h848B46E0);
			bus(1, 4'hF, 32'h39001260, {4{fg}}); bus(1, 4'hF, 32'h39002264, {4{bg}});
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, 32'h00000500); bus(1, 4'hF, 32'h39002208, (oy << 16) | ox);
			if (cl) begin
				bus(1, 4'hF, 32'h390023C0, 32'h80008000); bus(1, 4'hF, 32'h390023C4, 32'h7FFF7FFF);
				bus(1, 4'hF, 32'h3900400C, 32'hBF000000 | (CLA >> 2));
			end else begin
				bus(1, 4'hF, 32'h390023C0, (c0y << 16) | c0x); bus(1, 4'hF, 32'h390023C4, (c1y << 16) | c1x);
			end
			bus(1, 4'hF, 32'h390021EC, 32'h848F46D0);
			// fill style routine (X:B82B8), MPC, then the strides and mask pitch
			bus(1, 4'hF, 32'h39002268, {16'h2023, lab}); bus(1, 4'hF, 32'h390021F4, {16'h2023, lab});
			bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, cl ? 32'h0050 : 32'h239E);
			bus(1, 4'hF, 32'h390013C0, (y1 << 16) | x1); bus(1, 4'hF, 32'h390023C4, (y2 << 16) | x2);
			bus(1, 4'hF, 32'h390013E8, 32'h00080500); bus(1, 4'hF, 32'h39002070, 32'hFF000000);
			bus(1, 4'hF, 32'h39002274, (SMP << 16) | 32'h500);
			// tiles from the drawable's tile grid, one row band of the tile at a time
			for (band = ffl(y1 - oy, 2) * 2; band < ry2; band = band + 2) begin
				nb = (ry2 < band + 2) ? ry2 - band : 2;
				bus(1, 4'hF, 32'h3900D7C0, (lab == 16'h0011) ? (32'h3F000000 | STL) : (32'h3E000000 | SST));
				for (c = ffl(x1 - ox, tw) * tw; c < rx2; c = c + tw) begin
					bus(1, 4'hF, 32'h39001270, (32'h3D000000 | SMK) + (band - ty) * SMP + c - tx);
					bus(1, 4'hF, 32'h3900E330, ((band & 16'hFFFF) << 16) | (c & 16'hFFFF));
					bus(1, 4'hF, 32'h3900E324, (nb << 16) | tw);
				end
			end
			// the next call's clip (X:C6D1C) arrives while the last op runs
			bus(1, 4'hF, 32'h390013C0, 0); bus(1, 4'hF, 32'h390023C4, 0);
			for (j = y1; j < y2; j = j + 1)
				for (i = x1; i < x2; i = i + 1) begin
					m = (gl(j - at) >> (i - ax < 9 ? i - ax : i - ax - 9)) & 1;
					sc = (i - ox) % tw;  sr = (j - oy) % 2;
					if (m && (!cl || clin(i, j))) begin
						if (lab == 16'h0011) mdl[(j - MY) * MW + i - MX] = stl(sc, sr);
						else if (sbit(sc, sr)) mdl[(j - MY) * MW + i - MX] = fg;
						else if (lab == 16'h2014) mdl[(j - MY) * MW + i - MX] = bg;
					end
				end
		end
	endtask

	// large-font glyph (X:C8F0C → X:C6BF0): the glyph's own 1-bit pixmap
	// (plane 5, pitch GMP) is the mask; the 16 x 16 fill pixmap (pitch FTP)
	// is drawn tile by tile on the grid anchored at the drawable origin
	// (X:C6DDD..C6E0C).  A 16 x 16 fill pixmap is kept rotated by the
	// drawable origin (X:B637C), so it is screen-aligned.  The first rectangle of a band starts at the band
	// row and is taller by the rows above the glyph (X:C6EFF..C6F27), so it
	// reads fill rows past 16: those hold FGB.
	localparam [31:0] GMK = 32'h001C0000, FTL = 32'h001D0000, GMP = 32'h400, FTP = 32'h40;
	localparam [7:0] FGB = 8'h80;
	function gmb(input integer c, input integer r);
		gmb = ((c + 2 * r) % 7) != 3;
	endfunction
	function [7:0] ftl(input integer c, input integer r);
		ftl = 8'h20 + c * 3 + r * 11;
	endfunction
	function fsb(input integer c, input integer r);
		fsb = ((c * 5 + r * 3) % 7) < 3;
	endfunction
	task xgtext(input [15:0] lab, input [3:0] alu, input [7:0] fg, input [7:0] bg,
	            input integer ox, input integer oy, input integer gx, input integer gy,
	            input integer gw, input integer gh, input integer tsx, input integer tsy,
	            input integer c0x, input integer c0y, input integer c1x, input integer c1y);
		integer i, j, k, x1, y1, x2, y2, rx1, ry1, rx2, ry2, band, bend, row, n, d, tx, sc, sr;
		reg [31:0] wd;
		reg [7:0] s;
		begin
			// fill pixmap rows 0 .. 47, the rotated pattern in rows 0 .. 15
			for (j = 0; j < 48; j = j + 1)
				for (i = 0; i < 16; i = i + 4) begin
					for (k = 0; k < 4; k = k + 1) begin
						sc = (i + k - ox - tsx) & 15;  sr = (j - oy - tsy) & 15;
						if (j >= 16) s = FGB;
						else if (lab == 16'h0011) s = ftl(sc, sr);
						else s = {1'b1, fsb(sc, sr), 6'h2A};
						wd[8*k +: 8] = s;
					end
					bus(1, 4'hF, 32'h38000000 + FTL + j * FTP + i, wd);
				end
			// glyph pixmap, width rounded up to 32, stale bits in other planes
			for (j = 0; j < gh; j = j + 1)
				for (i = 0; i < ((gw + 31) & ~31); i = i + 4) begin
					for (k = 0; k < 4; k = k + 1)
						wd[8*k +: 8] = {2'b11, (i + k < gw) && gmb(i + k, j), 5'h1F};
					bus(1, 4'hF, 32'h38000000 + GMK + j * GMP + i, wd);
				end
			// clip: GC clip box and glyph box, absolute (X:C6C28..C6D2D)
			x1 = (c0x > ox + gx) ? c0x : ox + gx;  y1 = (c0y > oy + gy) ? c0y : oy + gy;
			x2 = (c1x < ox + gx + gw) ? c1x : ox + gx + gw;  y2 = (c1y < oy + gy + gh) ? c1y : oy + gy + gh;
			rx1 = x1 - ox;  ry1 = y1 - oy;  rx2 = x2 - ox;  ry2 = y2 - oy;
			bus(1, 4'hF, 32'h390013C0, (y1 << 16) | x1); bus(1, 4'hF, 32'h390023C4, (y2 << 16) | x2);
			// op setup for slot 0x344 and GC flush (X:C6F4A), as in xstext
			bus(1, 4'hF, 32'h39001268, 32'h20230011); bus(1, 4'hF, 32'h3900226C, 32'h23CE23AD);
			bus(1, 4'hF, 32'h39002270, {16'h03C0, 12'h200, alu});
			bus(1, 4'hF, 32'h39002274, 32'h601023AD); bus(1, 4'hF, 32'h39002278, 0);
			bus(1, 4'hF, 32'h3900227C, 32'hA010E010); bus(1, 4'hF, 32'h390023CC, 32'h012C012C);
			bus(1, 4'hF, 32'h390011EC, 32'h848B46E0);
			bus(1, 4'hF, 32'h39001260, {4{fg}}); bus(1, 4'hF, 32'h39002264, {4{bg}});
			bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
			bus(1, 4'hF, 32'h390023E8, 32'h00000500); bus(1, 4'hF, 32'h39002208, (oy << 16) | ox);
			bus(1, 4'hF, 32'h390023C0, (c0y << 16) | c0x); bus(1, 4'hF, 32'h390023C4, (c1y << 16) | c1x);
			bus(1, 4'hF, 32'h390021EC, 32'h848F46D0);
			bus(1, 4'hF, 32'h39002268, {16'h2023, lab}); bus(1, 4'hF, 32'h390021F4, {16'h2023, lab});
			bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h239E);
			bus(1, 4'hF, 32'h390013C0, (y1 << 16) | x1); bus(1, 4'hF, 32'h390023C4, (y2 << 16) | x2);
			bus(1, 4'hF, 32'h390013E8, (FTP << 16) | 32'h500); bus(1, 4'hF, 32'h39002070, 32'hFF000000);
			bus(1, 4'hF, 32'h39002274, (GMP << 16) | 32'h500);
			// bands of the drawable's tile grid (X:C6DDD..C709E)
			for (band = ffl(ry1, 16) * 16; band < ry2; band = band + 16) begin
				bend = (ry2 < band + 16) ? ry2 : band + 16;
				row = band;
				while (row < bend) begin
					n = bend - row;  d = row - gy;
					if (d < 0) n = n - d;
					bus(1, 4'hF, 32'h3900D7C0, ((lab == 16'h0011) ? 32'h3F000000 : 32'h3E000000) |
					    (FTL + (row - band) * FTP));
					for (tx = ffl(rx1, 16) * 16; tx < rx2; tx = tx + 16) begin
						bus(1, 4'hF, 32'h39001270, (32'h3D000000 | GMK) + (row - gy) * GMP + tx - gx);
						bus(1, 4'hF, 32'h3900E330, ((row & 16'hFFFF) << 16) | (tx & 16'hFFFF));
						bus(1, 4'hF, 32'h3900E324, (n << 16) | 16);
					end
					row = row + n;
				end
			end
			bus(1, 4'hF, 32'h390013C0, 0); bus(1, 4'hF, 32'h390023C4, 0);
			for (j = y1; j < y2; j = j + 1)
				for (i = x1; i < x2; i = i + 1)
					if (gmb(i - ox - gx, j - oy - gy) && i >= MX && i < MX + MW && j >= MY && j < MY + MH) begin
						sc = (i - ox - tsx) & 15;  sr = (j - oy - tsy) & 15;
						k = (j - MY) * MW + i - MX;
						if (lab == 16'h0011) mdl[k] = gxf(alu, ftl(sc, sr), mdl[k]);
						else if (fsb(sc, sr)) mdl[k] = gxf(alu, fg, mdl[k]);
						else if (lab == 16'h2014) mdl[k] = gxf(alu, bg, mdl[k]);
					end
		end
	endtask

	// tiled / stippled PolyFillRect with a tile of any size (X:C537C,
	// descriptor 0): the tile pixmap (pitch tw, rotated by the server, so
	// drawn on the drawable's grid) is copied tile-sized piece by piece
	// from the grid point left of the rectangle; the clip box (rectangle
	// and GC clip, absolute) keeps the pieces inside.  Per band of tile
	// rows: SRCPIX at the band's tile row, pieces {th - row, tw}
	localparam [31:0] TTL = 32'h001E0000;
	function [7:0] ttv(input integer c, input integer r);
		ttv = 8'h41 + c * 7 + r * 29;
	endfunction
	function ttb(input integer c, input integer r);
		ttb = ((c * 3 + r * 5) % 7) < 3;
	endfunction
	task xtt(input [15:0] lab, input integer tw, input integer th, input [7:0] fg, input [7:0] bg,
	         input integer ox, input integer oy, input integer x, input integer y, input integer w,
	         input integer h);
		integer i, j, k, x1, y1, x2, y2, yy, ph, xx;
		reg [7:0] s;
		begin
			for (j = 0; j < th; j = j + 1)
				for (i = 0; i < tw; i = i + 1) begin
					s = (lab == 16'h0011) ? ttv(i, j) : {2'b11, ttb(i, j), 5'h1F};
					bus(1, 4'h1 << ((TTL + j * tw + i) & 3), 32'h38000000 + ((TTL + j * tw + i) & ~3),
					    {4{s}});
				end
			xgc(32'h00272003, 32'h601020AF, 32'h848B4660, fg, 8'hFF);
			bus(1, 4'hF, 32'h39002208, (oy << 16) | ox);
			bus(1, 4'hF, 32'h39001268, 32'h20220011); bus(1, 4'hF, 32'h3900226C, 32'h00B620AE);
			bus(1, 4'hF, 32'h39002264, {4{bg}});
			bus(1, 4'hF, 32'h39002268, {16'h2023, lab}); bus(1, 4'hF, 32'h390021F4, {16'h2023, lab});
			bus(1, 4'hF, 32'h390011FC, 32'h6010); bus(1, 4'hF, 32'h3900D7A4, 32'h20A8);
			x1 = x + ox; y1 = y + oy; x2 = x1 + w; y2 = y1 + h;
			if (x1 < kc0x) x1 = kc0x; if (y1 < kc0y) y1 = kc0y;
			if (x2 > kc1x) x2 = kc1x; if (y2 > kc1y) y2 = kc1y;
			bus(1, 4'hF, 32'h390013C0, (y1 << 16) | x1); bus(1, 4'hF, 32'h390023C4, (y2 << 16) | x2);
			bus(1, 4'hF, 32'h390023E8, (tw << 16) | 32'h500);
			yy = y;
			while (yy < y + h) begin
				ph = yy % th;
				bus(1, 4'hF, 32'h3900E7C0, ((lab == 16'h0011) ? 32'h3F000000 : 32'h3D000000) | (TTL + ph * tw));
				for (xx = x - x % tw; xx < x + w; xx = xx + tw) begin
					bus(1, 4'hF, 32'h3900D330, ((yy & 16'hFFFF) << 16) | (xx & 16'hFFFF));
					bus(1, 4'hF, 32'h3900E324, ((th - ph) << 16) | tw);
				end
				yy = yy + th - ph;
			end
			for (j = y1; j < y2; j = j + 1)
				for (i = x1; i < x2; i = i + 1)
					if (i >= MX && i < MX + MW && j >= MY && j < MY + MH) begin
						k = (j - MY) * MW + i - MX;
						if (lab == 16'h0011) mdl[k] = ttv((i - ox) % tw, (j - oy) % th);
						else if (ttb((i - ox) % tw, (j - oy) % th)) mdl[k] = fg;
						else if (lab == 16'h2014) mdl[k] = bg;
					end
		end
	endtask

	// PutImage upload (X:BD1A8): w x h at DSTPIX dst, pitch 64, data from
	// pw(); then X:BDA00 copies it into FIFO 0 RAM at put in chunks of
	// min(len & ~63, 1024) bytes, writing put after each.  The copy is a
	// MOVC3 from a source at page offset soff: a longword whose source
	// crosses a page goes as four byte writes.
	function [31:0] pw(input bm, input integer k);
		pw = bm ? {k[7:0] ^ 8'hA5, 8'h3C, ~k[7:0], 8'h81}
		        : {k[5:0], 2'b11, k[5:0], 2'b10, k[5:0], 2'b01, k[6:0], 1'b1};
	endfunction
	integer up_put, up_ck, up_k, up_b;
	task xput(input bm, input [31:0] dst, input [31:0] sm, input integer w, input integer h,
	          input integer soff, input [8*24-1:0] what);
		integer len, done, nb, pix, pl;
		reg [31:0] d, e;
		begin
			len = bm ? w * h / 8 : w * h;
			bus(1, 4'hF, 32'h390021EC, bm ? 32'h040A4248 : 32'h848B4208);
			if (bm) bus(1, 4'hF, 32'h3900227C, 32'h2040E040);
			bus(1, 4'hF, 32'h390001BC, 32'hA010E010);
			bus(1, 4'hF, 32'h390023E8, 32'h00000040);
			bus(1, 4'hF, 32'h390021F0, sm);
			bus(1, 4'hF, 32'h3900E7B8, dst);
			bus(1, 4'hF, 32'h390023D0, 0);
			bus(1, 4'hF, 32'h390023D4, 0);
			bus(1, 4'hF, 32'h390023D8, (w - 1) << 16);
			bus(1, 4'hF, 32'h390023DC, (h - 1) << 16);
			bus(1, 4'hF, 32'h391001FC, 32'h0000239C);
			bus(1, 4'hF, 32'h39200004, 32'h40000000);
			done = 0;
			while (done < len) begin
				up_ck = (len - done) & ~63;
				if (up_ck > 1024) up_ck = 1024;
				bus(0, 4'hF, TBC + 32'h44, 0); up_put = q;
				q = 0;
				while (q < up_ck) bus(0, 4'hF, TBC + 32'h4C, 0);
				for (up_k = 0; up_k < up_ck; up_k = up_k + 4) begin
					d = pw(bm, (done + up_k) / 4);
					if ((soff + done + up_k) % 512 > 508)
						for (up_b = 0; up_b < 4; up_b = up_b + 1)
							bus(1, 4'h1 << up_b, 32'h39B20000 + up_put + up_k, d & (32'hFF << 8 * up_b));
					else
						bus(1, 4'hF, 32'h39B20000 + up_put + up_k, d);
				end
				bus(1, 4'hF, TBC + 32'h44, up_put + up_ck);
				done = done + up_ck;
			end
			bus(1, 4'hF, 32'h39000100, 32'hDEADDEAD);
			ewait;
			nb = 0;
			pl = sm[7:0];
			for (pix = 0; pix < w * h; pix = pix + 4) begin
				bus(0, 4'hF, 32'h38000000 + dst[23:0] + pix, 0);
				for (up_b = 0; up_b < 4; up_b = up_b + 1) begin
					if (bm) begin
						d = pw(1, (pix + up_b) / 32);
						e = d[(pix + up_b) % 32] ? pl : 0;
						if ((q[8 * up_b +: 8] & pl) != e[7:0]) nb = nb + 1;
					end else begin
						d = pw(0, pix / 4);
						if (q[8 * up_b +: 8] != d[8 * up_b +: 8]) nb = nb + 1;
					end
				end
			end
			$display("%0s: %0d wrong pixels", what, nb);
			if (nb != 0) fails = fails + 1;
		end
	endtask

	initial begin
		repeat (20) @(posedge clk); rst <= 0; repeat (20) @(posedge clk);
		k_init;
		// frame buffer (write mask opened; the kernel leaves 0x01010101):
		// 64 x 8 of pixel 1 at 0,0, a row of pixel 2 at y = 20
		bus(1, 4'hF, SCN3 + 32'h170, 32'hFFFFFFFF);
		for (j = 0; j < 8; j = j + 1)
			for (i = 0; i < 16; i = i + 1) bus(1, 4'hF, 32'h38000000 + j*W + 4*i, 32'h01010101);
		for (i = 0; i < 16; i = i + 1) bus(1, 4'hF, 32'h38000000 + 20*W + 4*i, 32'h02020202);
		// cursor RAM (K:3BF3A): top 16 rows, left 16 pixels code 3
		bt_a(12'h400);
		for (i = 0; i < 1024; i = i + 1) bt_r((i[3:0] < 4 && i < 256) ? 8'hFF : 8'h00);
		// video on (K:3C24C), cursor on (K:3C1B1)
		bt_a(12'h300); bt_r(8'hC0); bt_a(12'h201); bt_r(8'h40);
		bt_a(12'h300); bt_r(8'hC0);
		// cursor colours (K:3C3C8): 1 = background, 2 = 0, 3 = foreground
		bt_a(12'h181); bt_r(8'h20); bt_r(8'h40); bt_r(8'h60);
		bt_r(8'h00); bt_r(8'h00); bt_r(8'h00); bt_r(8'hF0); bt_r(8'h0F); bt_r(8'h80);
		// cursor position (K:3C06B): x 360 + 300, y 37 + 100
		bt_a(12'h301); bt_r(8'h94); bt_r(8'h02); bt_r(8'h89); bt_r(8'h00);
		// before any palette load: only the cursor is lit
		capture;
		capture;
		lit = 0;
		for (i = 0; i < W*H; i = i + 1) if (fr[i] != 24'd0) lit = lit + 1;
		$display("palette as the kernel leaves it: %0d non-black pixels", lit);
		if (lit != 256) begin $display("FAIL want 256 (the cursor)"); fails = fails + 1; end
		chk(300, 100, 24'hF00F80, "cursor");
		chk(0, 0, 24'h000000, "pixel 1, black palette");
		// X server StoreColors (X:B5AA4): per entry, 0x39000238 <- R,G,B,
		// flags; 0x39000234 <- 0x3F000000 + W*H + 0x20 + 0x30*pixel; MPC <-
		// 0x239C (label 0x77). Then the load sequence (label 0xA0 = 0x21E2).
		xstore(1, 16'h1100, 16'h2200, 16'h3300, 8'h7);
		xstore(2, 16'hAA00, 16'hBB00, 16'hCC00, 8'h7);
		xstore(3, 16'h4400, 16'h5500, 16'h6600, 8'h7);
		xstore(3, 16'h7700, 16'h0000, 16'h0000, 8'h1);   // DoRed only
		bus(1, 4'hF, 32'h39000100, 0); bus(1, 4'hF, 32'h39200118, 32'h302);
		bus(1, 4'hF, 32'h39001268, 32'h624); bus(1, 4'hF, 32'h3900226C, 32'h639);
		bus(1, 4'hF, 32'h390021FC, 32'h21E2);
		bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 32'h16);
		bus(1, 4'hF, 32'h390021FC, 32'h21E2);
		bus(1, 4'hF, 32'h39200100, 32'h43A);
		bus(1, 4'hF, 32'h39001268, 32'h624); bus(1, 4'hF, 32'h3900226C, 32'h639);
		bus(1, 4'hF, 32'h390021FC, 32'h21E2);
		bus(1, 4'hF, 32'h39001268, 0); bus(1, 4'hF, 32'h3900226C, 32'h16);
		bus(1, 4'hF, 32'h390021FC, 32'h21E2);
		bus(1, 4'hF, 32'h39200118, 0);
		// palette read back through the CPU port
		bt_a(12'h003); bus(0, 4'h1, BPL, 0); i = q[7:0];
		bus(0, 4'h1, BPL, 0); j = q[7:0]; bus(0, 4'h1, BPL, 0);
		if (i != 8'h77 || j != 8'h55 || q[7:0] != 8'h66) begin
			$display("FAIL palette 3 reads %02x %02x %02x, want 77 55 66", i, j, q[7:0]);
			fails = fails + 1;
		end
		for (i = 0; i < 16; i = i + 1) bus(1, 4'hF, 32'h38000000 + 30*W + 4*i, 32'h03030303);
		capture;
		lit = 0;
		for (i = 0; i < W*H; i = i + 1) if (fr[i] != 24'd0) lit = lit + 1;
		$display("after StoreColors: %0d non-black pixels", lit);
		chk(0, 0, 24'h112233, "pixel 1");
		chk(63, 7, 24'h112233, "pixel 1");
		chk(64, 0, 24'h000000, "pixel 0");
		chk(10, 20, 24'hAABBCC, "pixel 2");
		chk(10, 30, 24'h775566, "pixel 3");
		chk(300, 100, 24'hF00F80, "cursor");
		chk(315, 115, 24'hF00F80, "cursor");
		chk(316, 100, 24'h000000, "beside cursor");
		// X server operations replayed from the board's write log
		// (build f7a5056, scripts/spx_wlog.py indices in the files)
		bus(1, 4'hF, SCN3 + 32'h174, 32'hFFFFFFFF);         // READ_MASK
		// 1-bit source in plane 6: 32 x 16 at 0x1813F0, pitch 0x20
		for (i = 0; i < 512; i = i + 4)
			bus(1, 4'hF, 32'h381813F0 + i,
			    {pat(i + 3) ? 8'h41 : 8'h01, pat(i + 2) ? 8'h41 : 8'h01,
			     pat(i + 1) ? 8'h41 : 8'h01, pat(i) ? 8'h41 : 8'h01});
		for (i = 0; i < 256; i = i + 4) bus(1, 4'hF, 32'h38180FE0 + i, 0);
`include "replay_clear7.vh"
`include "replay_tile.vh"
		// tile: plane 7 at pitch 0x10 <- plane 6 at pitch 0x20
		nbad = 0;
		for (i = 0; i < 256; i = i + 4) begin
			bus(0, 4'hF, 32'h381813F0 + i, 0);
			for (j = 0; j < 4; j = j + 1)
				if (q[8*j+7] != pat(((i + j) / 16) * 32 + (i + j) % 16)) nbad = nbad + 1;
		end
		$display("tile (plane 6 -> 7, 16 x 16): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
`include "replay_stip.vh"
		// stipple: plane 6 at 0x180FE0 set where plane 7 of the tile is set
		nbad = 0;
		for (i = 0; i < 256; i = i + 4) begin
			bus(0, 4'hF, 32'h38180FE0 + i, 0);
			for (j = 0; j < 4; j = j + 1)
				if (q[8*j+6] != pat(((i + j) / 16) * 32 + (i + j) % 16)) nbad = nbad + 1;
		end
		$display("stipple (plane 7 -> 6, 16 x 16): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// root weave: 4 x 4 stipple from a 1-bit image in plane 7 at
		// 0x182000 (pitch 0x20; uploaded by a stream on the board), tiled
		// to 16 x 16 at 0x1805D0, loaded by ROM 0x2147, then the screen
		// filled with it by 0x639C/0x03B2
		for (i = 0; i < 128; i = i + 4)
			bus(1, 4'hF, 32'h38182000 + i,
			    {wv(i + 3) ? 8'h80 : 8'h00, wv(i + 2) ? 8'h80 : 8'h00,
			     wv(i + 1) ? 8'h80 : 8'h00, wv(i) ? 8'h80 : 8'h00});
`include "replay_weave.vh"
		capture;
		nbad = 0;
		for (i = 0; i < W*H; i = i + 1)
			if (fr[i] != (wv(((i / W) % 4) * 32 + (i % W) % 4) ? 24'h112233 : 24'h000000) &&
			    !((i % W) >= 300 && (i % W) < 316 && (i / W) >= 100 && (i / W) < 116))
				nbad = nbad + 1;
		$display("root weave (1280 x 1024): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// full-screen solid fill, colour 3
`include "replay_fill.vh"
		// the fill runs for ms; a status poll meanwhile is answered at once
		bus(0, 4'hF, TBC + 32'h18, 0);
		$display("status read during fill: %0d clocks", n);
		if (n > 64) fails = fails + 1;
		capture;
		nbad = 0;
		for (i = 0; i < W*H; i = i + 1)
			if (fr[i] != 24'h775566 && !((i % W) >= 300 && (i % W) < 316 &&
			    (i / W) >= 100 && (i / W) < 116)) nbad = nbad + 1;
		$display("solid fill (1280 x 1024, colour 3): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// 1-bit upload (cursor, board log 21b4bbf): 32 x 16 into plane 7 at
		// 0x180FE0, pitch 0x20, LSB = leftmost pixel
		for (i = 0; i < 512; i = i + 4) bus(1, 4'hF, 32'h38180FE0 + i, 32'h01010101);
		bus(1, 4'hF, TBC + 32'h0C, 32'h1);
		for (i = 0; i < 16; i = i + 1) bus(1, 4'hF, 32'h39B20000 + 4 * i, 32'hA5C30001 | (i << 4));
		bus(1, 4'hF, 32'h390021EC, 32'h040A4248);
		bus(1, 4'hF, 32'h3900227C, 32'h2040E040);
		bus(1, 4'hF, 32'h390001BC, 32'hA010E010);
		bus(1, 4'hF, 32'h390023E8, 32'h00000020);
		bus(1, 4'hF, 32'h390021F0, 32'h80808080);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F180FE0);
		bus(1, 4'hF, 32'h390023D0, 32'h00000000);
		bus(1, 4'hF, 32'h390023D4, 32'h00000000);
		bus(1, 4'hF, 32'h390023D8, 32'h001F0000);
		bus(1, 4'hF, 32'h390023DC, 32'h000F0000);
		bus(1, 4'hF, 32'h391001FC, 32'h0000239C);
		bus(1, 4'hF, 32'h39200004, 32'h40000000);
		bus(1, 4'hF, TBC + 32'h44, 32'h00000040);
		bus(0, 4'hF, 32'h39000100, 0);
		nbad = 0;
		for (i = 0; i < 512; i = i + 4) begin
			bus(0, 4'hF, 32'h38180FE0 + i, 0);
			for (j = 0; j < 4; j = j + 1)
				if (q[8*j +: 8] != ((((32'hA5C30001 | ((i / 32) << 4)) >> ((i + j) % 32)) & 1) ? 8'h81 : 8'h01)) begin
					nbad = nbad + 1;
					if (nbad < 20) $display("  upload bad at %0d: %02x", i + j, q[8*j +: 8]);
				end
		end
		$display("1-bit upload (32 x 16, plane 7): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// text (board log e9d3514): an 8-bit upload sized by 0x300 puts a
		// glyph cell (32 rows of 32 bits) at 0x14A940, then MPC 0x21B0 draws
		// it twice, advances 9 and 5, opaque, at x 350, rows 10 .. 29
		bus(1, 4'hF, TBC + 32'h0C, 32'h1);
		for (i = 0; i < 32; i = i + 1) bus(1, 4'hF, 32'h39B20000 + 4 * i, gl(i));
		bus(1, 4'hF, 32'h390011EC, 32'h848B4208);
		bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
		bus(1, 4'hF, 32'h390013E8, 32'h00000020);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F14A940);
		bus(1, 4'hF, 32'h39002208, 32'h00000000);
		bus(1, 4'hF, 32'h3900E330, 32'h00000000);
		bus(1, 4'hF, 32'h3900E300, 32'h0003001F);
		bus(1, 4'hF, 32'h391001FC, 32'h0000239C);
		bus(1, 4'hF, 32'h39200004, 32'h40000000);
		bus(1, 4'hF, TBC + 32'h44, 32'h00000080);
		bus(1, 4'hF, 32'h39000100, 32'hDEADDEAD);
		bus(1, 4'hF, 32'h390011EC, 32'h848B4620);
		bus(1, 4'hF, 32'h39001260, 32'h09090909);
		bus(1, 4'hF, 32'h39002264, 32'h04040404);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
		bus(1, 4'hF, 32'h390023E8, 32'h00200500);
		bus(1, 4'hF, 32'h390023D8, 32'h015E0000);
		bus(1, 4'hF, 32'h390023D4, 32'h000A0000);
		bus(1, 4'hF, 32'h390023D0, 32'h001E0000);
		bus(1, 4'hF, 32'h390023DC, 32'h000D0000);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F00015E);
		bus(1, 4'hF, 32'h3900D7C0, 32'h3F147E40);
		bus(1, 4'hF, 32'h390023C0, 32'h000C0000);
		bus(1, 4'hF, 32'h390023C4, 32'h001C016A);
		bus(1, 4'hF, 32'h390011FC, 32'h000021B0);
		bus(1, 4'hF, 32'h3900CEB0, 32'h00000000);
		bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
		bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
		bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
		nbad = 0;
		for (j = 8; j < 32; j = j + 1)
			for (i = 348; i < 366; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				b = (j < 12 || j >= 28 || i < 350 || i >= 362) ? 8'h03 :
				    ((gl(j - 10) >> (i < 359 ? i - 350 : i - 359)) & 1) ? 8'h09 : 8'h04;
				if (q[8 * (i % 4) +: 8] != b) begin
					nbad = nbad + 1;
					if (nbad < 10) $display("  text bad at %0d,%0d: %02x want %02x", i, j, q[8 * (i % 4) +: 8], b);
				end
			end
		bus(1, 4'hF, 32'h390013C0, 32'h80008000);
		bus(1, 4'hF, 32'h390023C4, 32'h7FFF7FFF);
		$display("text (2 glyphs, clipped): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// same glyphs at x 400 under the X server's "no clip" values
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F000190);
		bus(1, 4'hF, 32'h390011FC, 32'h000021B0);
		bus(1, 4'hF, 32'h3900CEB0, 32'h00000000);
		bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
		// a mid-string break (X:C335D) resets DSTPIX before the rest
		bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
		bus(1, 4'hF, 32'h390011F4, 32'h00000000);
		bus(1, 4'hF, 32'h3900D7B8, 32'h3F000000);
		bus(1, 4'hF, 32'h390011FC, 32'h000003C7);
		bus(1, 4'hF, 32'h3900CEB0, 32'h00000000);
		bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
		bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
		nbad = 0;
		for (j = 10; j < 30; j = j + 1)
			for (i = 400; i < 414; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				b = ((gl(j - 10) >> (i < 409 ? i - 400 : i - 409)) & 1) ? 8'h09 : 8'h04;
				if (q[8 * (i % 4) +: 8] != b) nbad = nbad + 1;
			end
		$display("text (2 glyphs, no clip, split): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// 0xCEB0 steps x before a run: -2 (left bearing), then +3; the
		// third glyph follows its run with no step
		for (j = 10; j < 30; j = j + 1)
			for (i = 444; i < 476; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				pre[(j - 10) * 32 + i - 444] = q[8 * (i % 4) +: 8];
			end
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F0001C2);
		bus(1, 4'hF, 32'h390011FC, 32'h000021B0);
		bus(1, 4'hF, 32'h3900CEB0, 32'hFFFFFFFE);
		bus(1, 4'hF, 32'h3900CE70, 32'h000902B0);
		bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
		bus(1, 4'hF, 32'h3900CEB0, 32'h00000003);
		bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
		bus(1, 4'hF, 32'h3900CE70, 32'h000502B0);
		bus(1, 4'hF, 32'h39000100, 32'hD0C0FFEE);
		nbad = 0;
		for (j = 10; j < 30; j = j + 1)
			for (i = 444; i < 476; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				b = (i >= 448 && i < 457) ? (((gl(j - 10) >> (i - 448)) & 1) ? 8'h09 : 8'h04) :
				    (i >= 460 && i < 465) ? (((gl(j - 10) >> (i - 460)) & 1) ? 8'h09 : 8'h04) :
				    (i >= 465 && i < 470) ? (((gl(j - 10) >> (i - 465)) & 1) ? 8'h09 : 8'h04) :
				    pre[(j - 10) * 32 + i - 444];
				if (q[8 * (i % 4) +: 8] != b) begin
					nbad = nbad + 1;
					if (nbad < 10) $display("  ceb0 bad at %0d,%0d: %02x want %02x", i, j, q[8 * (i % 4) +: 8], b);
				end
			end
		$display("text (0xCEB0 x steps): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// PolyText (chunk ends 0x03B7) leaves the background; ImageText
		// (0x03C7) paints it
		ppaint(596, 36, 664, 64);
		xtext(600, 16'h03B7);
		xtchk(600, 0, "PolyText over a pattern");
		xtext(640, 16'h03C7);
		xtchk(640, 1, "ImageText over a pattern");
		// glyphs taller than the font box (X:C35A3): the row above the
		// box keeps what is under it, as a title bar's highlight does
		ppaint(596, 36, 664, 64);
		xt_ys = 38;
		xtext(600, 16'h03C7);
		xtchk(600, 1, "ImageText, tall glyphs");
		xtext(640, 16'h03B7);
		xtchk(640, 0, "PolyText, tall glyphs");
		xt_ys = 40;
		// PolyText GXxor: label 0xE7 + 6 is overlay record 67 (X:B7FB8)
		ppaint(676, 36, 712, 64);
		xovl(24'h143524, 10'h3E3, 7, {32'd0, 32'd0, 32'hDB0570C6, 32'h0002CBED, 32'h01502143,
		     32'h00018140, 32'h0BA527C1, 32'h00008940, 32'h00076010});
		xt_dl = 32'h01D023E3;  xt_x = 1;
		xtext(680, 16'h03B7);
		xtchk(680, 0, "PolyText GXxor (overlay)");
		xt_dl = 32'h01D021D1;  xt_x = 0;
		// GXxor fill (r9C low 0x2006 from X:B8800) over a pattern
		ppaint(96, 330, 176, 346);
		bus(1, 4'hF, 32'h39002270, 32'h00272006);
		bus(1, 4'hF, 32'h390011EC, 32'h848F4628);
		bus(1, 4'hF, 32'h39001260, 32'h5A5A5A5A);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
		bus(1, 4'hF, 32'h390023E8, W);
		bus(1, 4'hF, 32'h390011FC, 32'h0000608F);
		bus(1, 4'hF, 32'h3900D330, (32'd332 << 16) | 32'd101);
		bus(1, 4'hF, 32'h3900E324, (32'd8 << 16) | 32'd40);
		nbad = 0;
		for (j = 330; j < 346; j = j + 1)
			for (i = 96; i < 176; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				b = (i >= 101 && i < 141 && j >= 332 && j < 340) ? cp(i, j) ^ 8'h5A : cp(i, j);
				if (q[8 * (i % 4) +: 8] != b[7:0]) nbad = nbad + 1;
			end
		$display("xor fill over a pattern: %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// read back 32 x 16 at pitch 0x10 into FIFO 1 (MPC 0x214D), twice,
		// FIFO 1 enabled as the kernel's graphics start leaves it
		bus(1, 4'hF, TBC + 32'h04, 32'h05810421);
		for (b = 0; b < 2; b = b + 1) begin
		bus(1, 4'hF, 32'h390011EC, 32'h84874208);
		bus(1, 4'hF, 32'h390001BC, 32'hA010E010);
		bus(1, 4'hF, 32'h390013E8, 32'h00000010);
		bus(1, 4'hF, 32'h390021F0, 32'h40404040);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3E180FE0);
		bus(1, 4'hF, 32'h39002208, 32'h00000000);
		bus(1, 4'hF, 32'h3900E330, 32'h00000000);
		bus(1, 4'hF, 32'h3900E300, 32'h000F001F);
		bus(1, 4'hF, 32'h391001FC, 32'h0000214D);
		bus(1, 4'hF, 32'h39200004, 32'h000000A0);
		bus(1, 4'hF, 32'h39200004, 32'h05000000);
		bus(1, 4'hF, 32'h39200004, 32'h80000000);
		// the read runs beside the host: poll the count of bytes queued, as
		// the X server does
		q = 0;
		for (i = 0; i < 2000 && q != 32'h200; i = i + 1) bus(0, 4'hF, TBC + 32'h6C, 0);
		$display("FIFO 1 count after read %0d: %08x", b, q);
		if (q != 32'h200) fails = fails + 1;
		nbad = 0;
		for (i = 0; i < 128; i = i + 1) begin
			bus(0, 4'hF, 32'h39B28000 + 512 * b + 4 * i, 0);
			for (j = 0; j < 4; j = j + 1)
				if (q[8*j +: 8] != ((((32'hA5C30001 | (((4*i+j) / 32 + (4*i+j) % 32 / 16) / 2 << 4))
				    >> (((4*i+j) / 32 * 16 + (4*i+j) % 32) % 32)) & 1) ? 8'h81 : 8'h01))
					nbad = nbad + 1;
		end
		$display("FIFO 1 read %0d (32 x 16, pitch 0x10): %0d wrong pixels", b, nbad);
		if (nbad != 0) fails = fails + 1;
		bus(1, 4'hF, TBC + 32'h68, 512 * (b + 1));
		end
		// overlapping screen copies, each direction and both at once
		tcopy(101, 300, 106, 300, 61, 13, "right 5");
		tcopy(106, 300, 101, 300, 61, 13, "left 5");
		tcopy(101, 300, 101, 303, 61, 13, "down 3");
		tcopy(101, 303, 101, 300, 61, 13, "up 3");
		tcopy(101, 300, 103, 302, 61, 13, "right 2, down 2");
		tcopy(103, 302, 101, 300, 61, 13, "left 2, up 2");
`include "replay_lines.vh"
		// GXxor lines: label 0x107 + 6 is overlay record 38 (X:B8844),
		// loaded at control store 0x3DB; PolySegment, crossing segments
		xovl(24'h143404, 10'h3DB, 5, {32'd0, 32'd0, 32'd0, 32'd0, 32'hD16E00C6, 32'h0001C3ED,
		     32'h0B307005, 32'h00008940, 32'h00056010});
		lclear;
		ldl = 32'h000023DB;  lgx = 6;
		lgc(32'h848F0428, 8'h0F, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h03B3);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0028);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lw(32'h3900D330, 60, 5);   lw(32'h3900E310, 5, 120);   lref(5, 60, 120, 5, 0);
		lw(32'h3900D330, 2, 60);   lw(32'h3900E310, 70, 60);   lref(60, 2, 60, 70, 0);
		lchk("GXxor (overlay)");
		ldl = 32'h00002003;  lgx = 3;
		// the overlay entry is replaced by a load without an ALU write at
		// the same base (record 3's tail): GX is 0x2270[3:0] again
		xovl(24'h143404, 10'h3DB, 3, {32'd0, 32'd0, 32'd0, 32'd0, 32'd0, 32'd0,
		     32'h00006010, 32'h000B001F, 32'h00036010});
		lclear;
		ldl = 32'h000023DB;  lgx = 4'hB;
		lgc(32'h848F0428, 8'h0F, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h03B3);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0028);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lchk("overlay entry cleared");
		ldl = 32'h00002003;  lgx = 3;
		// patterned-line overlays (label 0xD7 + alu, X:B7F58) at control
		// store 0: records 48 (alu 2, operand 4) and 50 (alu 4, operand 2)
		xovl(24'h143404, 10'h000, 13, {32'h56480001, 32'h0005C965, 32'hDB85F144, 32'h00048BED,
		     32'h0B307005, 32'h00038940, 32'h07CA0004, 32'h00028BDF, 32'h79459010, 32'h0001896F,
		     32'h01661010, 32'h00008140, 32'h000D6010});
		lclear;
		ldl = 32'h00002000;  lgx = 2;
		lgc(32'h848F0420, 8'h0F, 8'h04, 600, 400, 600, 400, 728, 480, 16'h6000, 16'h2001);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lw(32'h3900D330, 60, 5);   lw(32'h3900E310, 5, 120);   lref(5, 60, 120, 5, 0);
		lchk("D7 alu 2 (overlay)");
		xovl(24'h143404, 10'h000, 13, {32'h56480001, 32'h0005C965, 32'hDB85F142, 32'h00048BED,
		     32'h0B307005, 32'h00038940, 32'h07CA0004, 32'h00028BDF, 32'h79459010, 32'h0001896F,
		     32'h01661010, 32'h00008140, 32'h000D6010});
		lclear;
		lgx = 4;
		lgc(32'h848F0420, 8'h01, 8'h04, 600, 400, 600, 400, 728, 480, 16'h6000, 16'h2001);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lw(32'h3900D330, 60, 5);   lw(32'h3900E310, 5, 120);   lref(5, 60, 120, 5, 0);
		lchk("D7 alu 4 (overlay)");
		xovl(24'h143404, 10'h000, 3, {32'h00006010, 32'h000B001F, 32'h00036010});
		ldl = 32'h00002003;  lgx = 3;
		// GXxor pattern fill (0x639C / 0x03B2, weave tile at 0x1805D0):
		// label 0xC7 + 6 is overlay record 24 (X:B7EFC); 90 x 37 at 1000, 100
		ppaint(1000, 100, 1096, 140);
		for (j = 0; j < 16; j = j + 1)
			for (i = 0; i < 16; i = i + 4) begin
				bus(0, 4'hF, 32'h381805D0 + j * 16 + i, 0);
				for (b = 0; b < 4; b = b + 1) pre[j * 16 + i + b] = q[8*b +: 8];
			end
		for (j = 0; j < 40; j = j + 1)
			for (i = 0; i < 96; i = i + 4) begin
				bus(0, 4'hF, 32'h38000000 + (100 + j) * W + 1000 + i, 0);
				for (b = 0; b < 4; b = b + 1) tpre[j * 96 + i + b] = q[8*b +: 8];
			end
		xovl(24'h143A70, 10'h3EC, 9, {32'hDB0E70C6, 32'h0003CBED, 32'hDB0D70C6, 32'h00028BED,
		     32'hDB0C70C6, 32'h00018BED, 32'hDB0B70C6, 32'h00008BED, 32'h00096010});
		bus(1, 4'hF, 32'h39002270, 32'h002723EC);
		bus(1, 4'hF, 32'h390011EC, 32'h848F4620);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF);
		bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
		bus(1, 4'hF, 32'h390013E8, 32'h00000500);
		bus(1, 4'hF, 32'h39002208, 0);
		bus(1, 4'hF, 32'h390011FC, 32'h0000639C);
		bus(1, 4'hF, 32'h3900D7A4, 32'h000003B2);
		bus(1, 4'hF, 32'h3900D330, 32'h006403E8);
		bus(1, 4'hF, 32'h3900E324, 32'h0025005A);
		nbad = 0;
		for (j = 0; j < 40; j = j + 1)
			for (i = 0; i < 96; i = i + 4) begin
				bus(0, 4'hF, 32'h38000000 + (100 + j) * W + 1000 + i, 0);
				for (b = 0; b < 4; b = b + 1)
					if (q[8*b +: 8] != ((i + b < 90 && j < 37) ?
					    tpre[j * 96 + i + b] ^ pre[(j % 16) * 16 + (i + b) % 16] : tpre[j * 96 + i + b])) begin
						nbad = nbad + 1;
						if (nbad < 6) $display("  tile xor bad at %0d,%0d: %02x", 1000 + i + b, 100 + j, q[8*b +: 8]);
					end
			end
		$display("pattern fill GXxor (overlay, 90 x 37): %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// X server solid fills, trapezoids and triangles
		for (j = MY; j < MY + MH; j = j + 1)
			for (i = MX; i < MX + MW; i = i + 4) begin
				bus(0, 4'hF, 32'h38000000 + j * W + i, 0);
				for (b = 0; b < 4; b = b + 1) mdl[(j - MY) * MW + i + b - MX] = q[8*b +: 8];
			end
		xsolid(8'h05, 8'hFF, 4'd3);
		xbox(690, 650, 40, 10, 8'h05, 8'hFF, 4'd3);
		xsolid(8'h0C, 8'h0F, 4'd6);
		xbox(700, 655, 30, 12, 8'h0C, 8'h0F, 4'd6);
		xsolid(8'h06, 8'hFF, 4'd3);
		for (i = 0; i < 6; i = i + 1) xbox(740 + i, 650 + i, 5 + 7 * i, 1, 8'h06, 8'hFF, 4'd3);
		xbox(745, 660, 0, 1, 8'h06, 8'hFF, 4'd3);
		mcheck("rects, spans (0x6000)");
		xburst(20, 0, 8'h21, "burst, gap 20");
		xburst(1, 0, 8'h22, "burst, back to back");
		xburst(1, 3, 8'h23, "burst, reads");
		xburst(20, 1, 8'h24, "burst, gap 20, reads");
		xgc(32'h00272003, 32'h60102023, 32'h848B8620, 8'h07, 8'hFF);
		bus(1, 4'hF, 32'h390011FC, 32'h608F);
		xtrap(700, -13, 20, 720, 37, 20, 680, 700, 8'h07, 8'hFF, 4'd3);
		xtrap(760, 45, 7, 800, -5, 11, 680, 690, 8'h07, 8'hFF, 4'd3);
		xtrap(840, -3, 50, 845, 64, 30, 670, 690, 8'h07, 8'hFF, 4'd3);
		xgc(32'h00272006, 32'h60102023, 32'h848F8620, 8'h0F, 8'hFF);
		xtrap(705, 0, 1, 730, -10, 20, 690, 710, 8'h0F, 8'hFF, 4'd6);
		mcheck("trapezoids (0x2090)");
		xtri(780, 700, 820, 715, 760, 740, 8'h08);
		xtri(860, 700, 830, 720, 880, 745, 8'h09);
		xtri(700, 720, 740, 720, 725, 750, 8'h0A);
		xtri(900, 720, 870, 720, 890, 750, 8'h0B);
		xtri(700, 745, 710, 755, 725, 765, 8'h0D);
		mcheck("triangles (0x239D)");
		// GX from an overlay loaded just before MPC 0x639C
		tri_ob = 10'h3F0;  tri_gx = 4'd6;
		xtri(790, 742, 805, 750, 830, 766, 8'h3C);
		tri_ob = 10'h3F1;  tri_gx = 4'd7;
		xtri(840, 700, 830, 712, 870, 730, 8'h21);
		tri_ob = 0;  tri_gx = 3;
		mcheck("triangles, overlay GX at once");
		// the same ops clipped to the GC clip box (X:B6907 / X:B6927), in
		// the frame 0x330 + 0x2208 for rectangles (X:C5144 writes the
		// request's boxes) and absolute for trapezoids and triangles
		// (X:C5DAC, X:C4BE9 add the origin themselves)
		kc0x = 700; kc0y = 650; kc1x = 780; kc1y = 700;
		xsolid(8'h11, 8'hFF, 4'd3);
		xbox(690, 645, 40, 20, 8'h11, 8'hFF, 4'd3);
		xbox(770, 690, 30, 30, 8'h11, 8'hFF, 4'd3);
		xbox(800, 650, 10, 10, 8'h11, 8'hFF, 4'd3);
		xbox(720, 660, 20, 5, 8'h11, 8'hFF, 4'd3);
		xbox(681, 641, 15, 100, 8'h11, 8'hFF, 4'd3);
		mcheck("clipped rects (0x6000)");
		kox = 30; koy = 20; kc0x = 740; kc0y = 670; kc1x = 800; kc1y = 690;
		xsolid(8'h12, 8'hFF, 4'd3);
		xbox(700, 645, 80, 40, 8'h12, 8'hFF, 4'd3);
		mcheck("clipped rects, origin");
		kox = 0; koy = 0; kc0x = 712; kc0y = 684; kc1x = 850; kc1y = 695;
		xgc(32'h00272003, 32'h60102023, 32'h848B8620, 8'h13, 8'hFF);
		bus(1, 4'hF, 32'h390011FC, 32'h608F);
		xtrap(700, -13, 20, 720, 37, 20, 680, 700, 8'h13, 8'hFF, 4'd3);
		xtrap(840, -3, 50, 845, 64, 30, 670, 690, 8'h13, 8'hFF, 4'd3);
		mcheck("clipped trapezoids");
		kc0x = 790; kc0y = 705; kc1x = 870; kc1y = 735;
		xtri(780, 700, 820, 715, 760, 740, 8'h14);
		xtri(860, 700, 830, 720, 880, 745, 8'h15);
		mcheck("clipped triangles");
		ppaint(400, 640, 480, 680);
		kox = 5; koy = 3; kc0x = 705; kc0y = 723; kc1x = 745; kc1y = 740;
		xtilec(400, 640, 690, 715, 70, 30, 0, 8'h00);
		kox = 0; koy = 0; kc0x = 800; kc0y = 742; kc1x = 900; kc1y = 760;
		xtilec(403, 641, 790, 735, 60, 30, 1, 8'h16);
		mcheck("clipped tile, stipple");
		kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
		// tile and stipple fills from a 16 x 16 pattern
		for (i = 0; i < 256; i = i + 4)
			bus(1, 4'hF, 32'h38000000 + PAT + i, {tp((i + 3) % 16, i / 16), tp((i + 2) % 16, i / 16),
			                                       tp((i + 1) % 16, i / 16), tp(i % 16, i / 16)});
		mload;
		xpat(16'h0011, 32'h848B4620, 8'h00, 8'h01, 32'h3F000000 | PAT);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h03B2);
		pbox(683, 645, 37, 11, 16'h0011, 0, 0);
		pbox(700, 660, 50, 20, 16'h0011, 0, 0);
		for (i = 0; i < 5; i = i + 1) pbox(690 + 3 * i, 690 + i, 9 + 5 * i, 1, 16'h0011, 0, 0);
		mcheck("tile fill (0x03B2)");
		xpat(16'h2012, 32'h848B4620, 8'h21, 8'h00, 32'h3E000000 | PAT);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h03B2);
		pbox(760, 645, 40, 20, 16'h2012, 8'h21, 8'h00);
		xpat(16'h2014, 32'h848B4620, 8'h31, 8'h42, 32'h3E000000 | PAT);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h03B2);
		pbox(801, 679, 30, 15, 16'h2014, 8'h31, 8'h42);
		mcheck("stipples (2012, 2014)");
		// window background (X:C6424): boxes in screen coordinates, the
		// pattern at the window's origin (704, 709) via 0x268 / 0x26C, each
		// box ended by page E 0x310 = {y2, x2}
		bus(1, 4'hF, 32'h3900D7C0, 32'h3F000000 | PAT);
		bus(1, 4'hF, 32'h3900227C, 32'hA040E040); bus(1, 4'hF, 32'h39002268, 32'h60100011);
		bus(1, 4'hF, 32'h390011EC, 32'h84804648); bus(1, 4'hF, 32'h390023D0, 0);
		bus(1, 4'hF, 32'h390023D8, 32'h01000000); bus(1, 4'hF, 32'h390023D4, 0);
		bus(1, 4'hF, 32'h390023DC, 32'h00010000); bus(1, 4'hF, 32'h390023E8, 32'h00100000);
		bus(1, 4'hF, 32'h3900E7C0, 32'h3F000000 | PAT); bus(1, 4'hF, 32'h390021FC, 32'h2147);
		bus(1, 4'hF, 32'h39001270, 32'h00272130); bus(1, 4'hF, 32'h39002274, 32'h601023BD);
		bus(1, 4'hF, 32'h390021FC, 32'h639C);
		bus(1, 4'hF, 32'h390011F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h390023C0, 32'h80008000);
		bus(1, 4'hF, 32'h390023C4, 32'h7FFF7FFF); bus(1, 4'hF, 32'h390021EC, 32'h848F4620);
		bus(1, 4'hF, 32'h3900E7A4, 32'h03B2);
		bus(1, 4'hF, 32'h3900D7B8, 32'h3F000000); bus(1, 4'hF, 32'h390023E8, 32'h00000500);
		bus(1, 4'hF, 32'h39002208, 0);
		for (b = 0; b < 2; b = b + 1) begin
			bus(1, 4'hF, 32'h3900D330, ((712 + 14 * b) << 16) | (705 + 3 * b));
			bus(1, 4'hF, 32'h39002268, (705 + 3 * b - 704) & 15);
			bus(1, 4'hF, 32'h3900226C, (712 + 14 * b - 709) & 15);
			bus(1, 4'hF, 32'h3900E310, ((726 + 14 * b) << 16) | (745 + 9 * b));
			for (j = 712 + 14 * b; j < 726 + 14 * b; j = j + 1)
				for (i = 705 + 3 * b; i < 745 + 9 * b; i = i + 1)
					ppix(i, j, i - 704, j - 709, 16'h0011, 0, 0);
		end
		mcheck("window background tile");
		// tiled FillPolygon (X:C5F14, descriptor 0xC: 0x639C, 0x239F)
		xpat(16'h0011, 32'h848B8620, 8'h00, 8'h01, 32'h3F000000 | PAT);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h239F);
		ptrap(850, -7, 20, 880, 12, 20, 650, 670);
		ptrap(861, 9, 13, 890, -4, 17, 676, 699);
		mcheck("tiled traps (0x239F)");
		// GXxor fill with a 32 x 32 tile (X:C537C, descriptor 0: 0x6010
		// copies of the tile from SRCPIX, 0x2000 + alu): a 64 x 32 box at
		// (768, 704), tile-aligned
		for (i = 0; i < 1024; i = i + 4)
			bus(1, 4'hF, 32'h38194000 + i, {tl((i + 3) % 32, i / 32), tl((i + 2) % 32, i / 32),
			                                tl((i + 1) % 32, i / 32), tl(i % 32, i / 32)});
		bus(1, 4'hF, 32'h39001268, 32'h20220011); bus(1, 4'hF, 32'h3900226C, 32'h03F620AD);
		bus(1, 4'hF, 32'h39002270, 32'h00272006); bus(1, 4'hF, 32'h39002274, 32'h601020AF);
		bus(1, 4'hF, 32'h39002278, 0); bus(1, 4'hF, 32'h3900227C, 32'hA010E010);
		bus(1, 4'hF, 32'h390023CC, 32'h012C012C); bus(1, 4'hF, 32'h390011EC, 32'h848F4640);
		bus(1, 4'hF, 32'h39001260, 32'hFFFFFFFF); bus(1, 4'hF, 32'h39002264, 0);
		bus(1, 4'hF, 32'h390021F0, 32'hFFFFFFFF); bus(1, 4'hF, 32'h3900E7B8, 32'h3F000000);
		bus(1, 4'hF, 32'h390023E8, 32'h00000500); bus(1, 4'hF, 32'h39002208, 0);
		bus(1, 4'hF, 32'h390023C0, 0); bus(1, 4'hF, 32'h390023C4, 32'h04000500);
		bus(1, 4'hF, 32'h39002268, 32'h20220011); bus(1, 4'hF, 32'h390021F4, 32'h20220011);
		bus(1, 4'hF, 32'h390011FC, 32'h6010); bus(1, 4'hF, 32'h3900D7A4, 32'h20A8);
		bus(1, 4'hF, 32'h390013C0, (704 << 16) | 768); bus(1, 4'hF, 32'h390023C4, (736 << 16) | 832);
		bus(1, 4'hF, 32'h390023E8, 32'h00200500);
		bus(1, 4'hF, 32'h3900E7C0, 32'h3F194000);
		for (b = 0; b < 2; b = b + 1) begin
			bus(1, 4'hF, 32'h3900D330, (704 << 16) | (768 + 32 * b));
			bus(1, 4'hF, 32'h3900E324, (32 << 16) | 32);
		end
		for (j = 704; j < 736; j = j + 1)
			for (i = 768; i < 832; i = i + 1)
				mdl[(j - MY) * MW + i - MX] = mdl[(j - MY) * MW + i - MX] ^ tl(i % 32, j % 32);
		mcheck("xor tile (6010, 32x32)");
		// a window at (600, 400): requests relative to it, 0x2208 = its
		// origin (X:B68E8), clip = the window (X:B6907 / X:B6927)
		kox = 600; koy = 400; kc0x = 600; kc0y = 400; kc1x = 920; kc1y = 768;
		xsolid(8'h51, 8'hFF, 4'd3);
		xbox(90, 245, 50, 20, 8'h51, 8'hFF, 4'd3);
		xbox(85, 241, 30, 30, 8'h51, 8'hFF, 4'd3);
		mcheck("window rects (0x6000)");
		xsolid(8'h52, 8'hFF, 4'd6);
		for (i = 0; i < 6; i = i + 1) xbox(150 + 2 * i, 250 + i, 40 + 7 * i, 1, 8'h52, 8'hFF, 4'd6);
		mcheck("window spans, xor");
		xtilec(400, 640, 220, 300, 60, 20, 0, 8'h53);
		xtilec(403, 641, 250, 330, 50, 25, 1, 8'h54);
		mcheck("window tile, stipple (6010)");
		xpat(16'h0011, 32'h848B4620, 8'h00, 8'h01, 32'h3F000000 | PAT);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h03B2);
		bus(1, 4'hF, 32'h39002208, (koy << 16) | kox);
		for (b = 0; b < 2; b = b + 1) begin
			bus(1, 4'hF, 32'h3900D330, ((300 + 20 * b) << 16) | (100 + 13 * b));
			bus(1, 4'hF, 32'h3900E324, ((15 + b) << 16) | (37 + 20 * b));
			for (j = 700 + 20 * b; j < 715 + 21 * b; j = j + 1)
				for (i = 700 + 13 * b; i < 737 + 33 * b; i = i + 1) ppix(i, j, i, j, 16'h0011, 0, 0);
		end
		mcheck("window pattern fill");
		kox = 0; koy = 0; kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
		// CopyArea inside the window: overlapping, both directions
		cox = 600; coy = 400;
		mload;
		xcopy(700, 650, 707, 655, 90, 40);
		for (j = 655 + 39; j >= 655; j = j - 1)
			for (i = 707 + 89; i >= 707; i = i - 1)
				mdl[(j - MY) * MW + i - MX] = mdl[(j - 5 - MY) * MW + i - 7 - MX];
		mcheck("window copy right, down");
		xcopy(760, 700, 751, 693, 100, 50);
		for (j = 693; j < 743; j = j + 1)
			for (i = 751; i < 851; i = i + 1)
				mdl[(j - MY) * MW + i - MX] = mdl[(j + 7 - MY) * MW + i + 9 - MX];
		mcheck("window copy left, up");
		cox = 0; coy = 0;
		// a window partly covered: its GC's clip is a list of boxes, ops
		// write 0x0050 in place of their own routine (in r9E low)
		cload(CLA); cload(CLB);
		kcl = 1; kc0x = -32768; kc0y = -32768; kc1x = 32767; kc1y = 32767;
		kox = 690; koy = 645;
		mload;
		xgc(32'h00272003, 32'h60102097, 32'h848B4628, 8'h61, 8'hFF);
		cflush(16'h2097, 32'h60102090, CLA);
		bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		xbox(0, 0, 190, 120, 8'h61, 8'hFF, 4'd3);
		bus(1, 4'hF, 32'h39001260, 32'h65656565);
		xbox(30, 70, 20, 30, 8'h65, 8'hFF, 4'd3);
		mcheck("clip list: fill (608F)");
		kox = 0; koy = 0;
		xgc(32'h00272006, 32'h60102097, 32'h848F8620, 8'h62, 8'hFF);
		cflush(16'h2097, 32'h60102090, CLB);
		bus(1, 4'hF, 32'h390011FC, 32'h608F);
		tzm = 16'h0050;
		xtrap(705, 30, 40, 760, 60, 40, 660, 750, 8'h62, 8'hFF, 4'd6);
		tzm = 16'h2090;
		mcheck("clip list: trapezoid (2090)");
		xpat(16'h0011, 32'h848B4620, 8'h00, 8'h01, 32'h3F000000 | PAT);
		cflush(16'h23BD, 32'h601003B2, CLA);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		pbox(695, 655, 180, 100, 16'h0011, 0, 0);
		mcheck("clip list: tile fill (03B2)");
		lclear;
		lgc(32'h848F0420, 8'h0F, 8'h04, 600, 400, 0, 0, W, H, 16'h0000, 16'h0000);
		cflush(16'h2098, 32'h60102001, CLA);
		bus(1, 4'hF, 32'h390011FC, 32'h6000); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lw(32'h3900D330, 60, 5);   lw(32'h3900E310, 5, 120);   lref(5, 60, 120, 5, 0);
		lw(32'h3900D330, 2, 70);   lw(32'h3900E310, 70, 70);   lref(70, 2, 70, 70, 0);
		lw(32'h3900D330, 30, 2);   lw(32'h3900E310, 35, 125);  lref(2, 30, 125, 35, 0);
		lchk("clip list (6000/2001)");
		ppaint(596, 36, 664, 64);
		xt_cl = 1;
		xtext(600, 16'h03B7);
		xtchk(600, 0, "clip list: PolyText");
		xt_cla = CLB;
		xtext(640, 16'h03C7);
		xtchk(640, 1, "clip list: ImageText");
		xt_cl = 0; kcl = 0;
		kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
		// a single-box GC afterwards (0x400C stale) is not clipped by the list
		xsolid(8'h66, 8'hFF, 4'd3);
		xbox(770, 645, 100, 60, 8'h66, 8'hFF, 4'd3);
		mcheck("after clip list: one box");
		// ConfigureWindow move by (+12, +8) and back: CopyWindow (X:C72EC)
		// hands X:C2534 absolute boxes and source points with the boxes'
		// owner as both descriptors (X:C73B7), origin 0 on screen.  The
		// uncovered strip gets the background, then the window below
		// redraws through its clip list
		xsolid(8'h71, 8'hFF, 4'd3);
		xbox(MX, MY, MW, MH, 8'h71, 8'hFF, 4'd3);
		ppaint(700, 660, 796, 700);
		mload;
		xcopy(700, 660, 712, 668, 96, 40);
		for (j = 668 + 39; j >= 668; j = j - 1)
			for (i = 712 + 95; i >= 712; i = i - 1)
				mdl[(j - MY) * MW + i - MX] = mdl[(j - 8 - MY) * MW + i - 12 - MX];
		xsolid(8'h71, 8'hFF, 4'd3);
		xbox(700, 660, 96, 8, 8'h71, 8'hFF, 4'd3);
		xbox(700, 668, 12, 32, 8'h71, 8'hFF, 4'd3);
		mvredraw(712, 668, 8'h72);
		mcheck("window move +12, +8");
		xcopy(712, 668, 700, 660, 96, 40);
		for (j = 660; j < 700; j = j + 1)
			for (i = 700; i < 796; i = i + 1)
				mdl[(j - MY) * MW + i - MX] = mdl[(j + 8 - MY) * MW + i + 12 - MX];
		xsolid(8'h71, 8'hFF, 4'd3);
		xbox(796, 668, 12, 40, 8'h71, 8'hFF, 4'd3);
		xbox(712, 700, 84, 8, 8'h71, 8'hFF, 4'd3);
		mvredraw(700, 660, 8'h73);
		mcheck("window move back");
		nbad = 0;
		for (j = 660; j < 700; j = j + 1)
			for (i = 700; i < 796; i = i + 1)
				if (mdl[(j - MY) * MW + i - MX] != cp(i, j)) nbad = nbad + 1;
		$display("window move: %0d pixels differ from the original", nbad);
		if (nbad != 0) fails = fails + 1;
		// window background and border (X:C61C0): 0x608F boxes started by
		// the corner pair 0x330 / 0xE310
		xgc(32'h00272003, 32'h60102090, 32'h848B4620, 8'h74, 8'hFF);
		bus(1, 4'hF, 32'h390021FC, 32'h608F); bus(1, 4'hF, 32'h3900E7A4, 32'h2090);
		bus(1, 4'hF, 32'h3900D330, (650 << 16) | 690);
		bus(1, 4'hF, 32'h3900E310, (750 << 16) | 900);
		bus(1, 4'hF, 32'h3900D330, (700 << 16) | 760);
		bus(1, 4'hF, 32'h3900E310, (706 << 16) | 766);
		for (j = 650; j < 750; j = j + 1) mspan(690, 900, j, 8'h74, 8'hFF, 4'd3);
		for (j = 700; j < 706; j = j + 1) mspan(760, 766, j, 8'h74, 8'hFF, 4'd3);
		mcheck("window background, corner start");
		// stippled and tiled PolyText (X:C3688 / X:C6BF0)
		mload;
		xstext(16'h2012, 8'h5A, 8'h00, 700, 650, 13, 10, MX, MY, MX + MW, MY + MH, 0);
		mcheck("stippled text (2012)");
		xstext(16'h2014, 8'h3C, 8'h21, 701, 651, 20, 31, 690, 655, 727, 690, 0);
		mcheck("opaque stippled text, clip");
		xstext(16'h0011, 8'h00, 8'h00, 705, 653, 140, 3, MX, MY, MX + MW, MY + MH, 0);
		mcheck("tiled text (0011)");
		cload(CLA);
		xstext(16'h2012, 8'h6B, 8'h00, 760, 680, 10, 10, 0, 0, W, H, 1);
		mcheck("stippled text, clip list");
		// large-font glyphs (X:C6BF0 per glyph), ts-origin not 0, and a
		// 14-row text box as X:C3688 sends it
		mload;
		xgtext(16'h2012, 4'd3, 8'h5A, 8'h00, 691, 645, 23, 7, 25, 46, 5, 3, MX, MY, MX + MW, MY + MH);
		mcheck("large glyph stippled");
		xgtext(16'h0011, 4'd3, 8'h00, 8'h00, 693, 641, 37, 21, 40, 37, 9, 14, MX, MY, MX + MW, MY + MH);
		mcheck("large glyph tiled");
		xgtext(16'h2014, 4'd3, 8'h3C, 8'h21, 702, 650, -3, 2, 30, 50, 11, 6, 705, 660, 760, 690);
		mcheck("large glyph opaque, clip");
		xgtext(16'h2012, 4'd3, 8'h6B, 8'h00, 750, 700, 33, 13, 70, 14, 0, 0, MX, MY, MX + MW, MY + MH);
		mcheck("stippled text box 16x16");
		// the kernel's default cursor (K:3F804 mask, K:3F824 source,
		// 16 x 16, LSB first), converted as K:3BE52 does (plane 0 = mask,
		// plane 1 = source, pixel 0 in D7:D6), loaded as K:3BF3A, colours
		// as K:3C3C8 for X's black-on-white cursor, on (K:3C1B1) and at
		// pointer 640, 512 (K:3C06B: 360 + x, 37 + y)
		bt_a(12'h400);
		for (i = 0; i < 1024; i = i + 1) begin
			// RAM byte i: row i / 16, pixels 4 * (i % 16) ..
			j = 0;
			if (i % 16 < 4) begin
				for (b = 0; b < 4; b = b + 1) begin
					j = j | (cbit(CSRC, i / 16, 4 * (i % 16) + b) << (7 - 2 * b));
					j = j | (cbit(CMSK, i / 16, 4 * (i % 16) + b) << (6 - 2 * b));
				end
			end
			bt_r(j[7:0]);
		end
		bt_a(12'h300); bt_r(8'hC0);
		bt_a(12'h181); bt_r(8'hFF); bt_r(8'hFF); bt_r(8'hFF);
		bt_r(8'h00); bt_r(8'h00); bt_r(8'h00); bt_r(8'h00); bt_r(8'h00); bt_r(8'h00);
		bt_a(12'h301); bt_r(8'hE8); bt_r(8'h03); bt_r(8'h25); bt_r(8'h02);
		capture; capture;
		nbad = 0;
		for (j = 0; j < 20; j = j + 1)
			for (i = 0; i < 20; i = i + 1)
				if (fr[(512 + j) * W + 640 + i] !=
				    (!cbit(CMSK, j, i) ? 24'h775566 : cbit(CSRC, j, i) ? 24'h000000 : 24'hFFFFFF))
					nbad = nbad + 1;
		$display("kernel cursor at 640, 512: %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		// PutImage uploads (board xexercise getimage): ZPixmap 64 x 48, and
		// XYBitmap 64 x 48 into plane 2, sources not longword aligned
		xput(0, 32'h3F1B0000, 32'hFFFFFFFF, 64, 48, 49, "PutImage Z 64x48");
		xput(1, 32'h3A1B1000, 32'h04040404, 64, 48, 281, "PutImage bitmap 64x48");
		// clip list mixing boxes with and without pitch / address deltas
		kox = 690; koy = 645; kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
		dinit;
		xgc(32'h00272003, 32'h60102097, 32'h848B4628, 8'h5D, 8'hFF);
		cflush(16'h2097, 32'h60102090, CLD);
		bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h3900D330, (2 << 16) | 5);
		bus(1, 4'hF, 32'h3900E324, (66 << 16) | 175);
		for (j = 647; j < 713; j = j + 1) for (i = 695; i < 870; i = i + 1) dpix(i, j, 8'h5D, 8'hFF, 4'd3);
		dcheck("deltas: fill (608F)");
		xgc(32'h00272003, 32'h60102097, 32'h848F4628, 8'hA3, 8'h3C);
		cflush(16'h2097, 32'h60102090, CLD);
		bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h3900D330, (15 << 16) | 13);
		bus(1, 4'hF, 32'h3900E324, (45 << 16) | 93);
		for (j = 660; j < 705; j = j + 1) for (i = 703; i < 796; i = i + 1) dpix(i, j, 8'hA3, 8'h3C, 4'd3);
		dcheck("deltas: fill, plane mask");
		// GXxor while the engine is busy loading the list: MPC and 0x324
		// both pend, the op must run once
		xgc(32'h00272006, 32'h60102097, 32'h848F4628, 8'hA3, 8'hFF);
		cflush(16'h2097, 32'h60102090, CLD);
		bus(1, 4'hF, 32'h390011FC, 32'h608F); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h3900D330, (15 << 16) | 13);
		bus(1, 4'hF, 32'h3900E324, (45 << 16) | 93);
		for (j = 660; j < 705; j = j + 1) for (i = 703; i < 796; i = i + 1) dpix(i, j, 8'hA3, 8'hFF, 4'd6);
		dcheck("deltas: xor fill (busy)");
		ppaint(100, 500, 276, 570);
		xgc(32'h00272003, 32'h601020AF, 32'h848B4640, 8'h00, 8'hFF);
		cflush(16'h20AF, 32'h601020A8, CLD);
		bus(1, 4'hF, 32'h39001268, 32'h20220011);
		bus(1, 4'hF, 32'h390011FC, 32'h6010); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h3900D7C0, 32'h3F000000 + 502 * W + 104);
		bus(1, 4'hF, 32'h390023E8, (W << 16) | W);
		bus(1, 4'hF, 32'h3900D330, (3 << 16) | 8);
		bus(1, 4'hF, 32'h3900E324, (64 << 16) | 170);
		for (j = 648; j < 712; j = j + 1)
			for (i = 698; i < 868; i = i + 1) dpix(i, j, cp(104 + i - 698, 502 + j - 648), 8'hFF, 4'd3);
		dcheck("deltas: copy (6010)");
		lgc(32'h848F0420, 8'h4E, 8'h04, 690, 645, -32768 & 16'hFFFF, -32768 & 16'hFFFF, 32767, 32767, 16'h0000, 16'h0000);
		cflush(16'h2098, 32'h60102001, CLD);
		bus(1, 4'hF, 32'h390011FC, 32'h6000); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
		dline(702, 653, 850, 707);
		dline(705, 708, 790, 652);
		dline(765, 651, 772, 705);
		dcheck("deltas: lines (2001)");
		// PolyText across the text set's boxes
		dsel = 1;
		ppaint(596, 36, 664, 64);
		dinit;
		xt_cl = 1; xt_cla = CLD;
		xtext(600, 16'h03B7);
		xt_cl = 0; xt_cla = CLA;
		for (j = 40; j < 60; j = j + 1)
			for (i = 600; i < 614; i = i + 1)
				if ((gl(j - 40) >> (i < 609 ? i - 600 : i - 609)) & 1) dpix(i, j, 8'h09, 8'hFF, 4'd3);
		nbad = 0;
		for (j = 36; j < 64; j = j + 1)
			for (i = 596; i < 620; i = i + 1) begin
				bus(0, 4'hF, 32'h38000000 + j * W + (i & ~3), 0);
				if (q[8 * (i % 4) +: 8] != ((i < 606 && i < 614 && j >= 40 && j < 60 &&
				    ((gl(j - 40) >> (i - 600)) & 1)) ? 8'h09 : cp(i, j))) nbad = nbad + 1;
			end
		$display("deltas: PolyText, boxes on screen: %0d wrong pixels", nbad);
		if (nbad != 0) fails = fails + 1;
		dcheck("deltas: PolyText");
		dsel = 0;
		kox = 0; koy = 0;
		// tiles and stipples of any size (X:C537C), pieces clipped
		mload;
		kc0x = MX + 3; kc0y = MY + 2; kc1x = MX + MW - 5; kc1y = MY + MH - 4;
		xtt(16'h0011, 7, 5, 8'h00, 8'h00, 683, 641, 5, 5, 70, 45);
		xtt(16'h0011, 13, 11, 8'h00, 8'h00, 683, 641, 83, 5, 70, 45);
		xtt(16'h0011, 3, 17, 8'h00, 8'h00, 683, 641, 161, 5, 53, 45);
		xtt(16'h0011, 1, 1, 8'h00, 8'h00, 683, 641, 8, 55, 33, 40);
		xtt(16'h0011, 33, 2, 8'h00, 8'h00, 683, 641, 50, 55, 34, 40);
		xtt(16'h2012, 7, 5, 8'h6E, 8'h00, 683, 641, 90, 55, 70, 30);
		xtt(16'h2014, 13, 11, 8'h6E, 8'h31, 683, 641, 165, 50, 70, 75);
		xtt(16'h0011, 7, 5, 8'h00, 8'h00, 683, 641, 0, 90, 60, 1);
		xtt(16'h0011, 7, 5, 8'h00, 8'h00, 683, 641, 2, 93, 1, 1);
		kc0x = 0; kc0y = 0; kc1x = W; kc1y = H;
		mcheck("tiles any size (6010)");
		// lines of descriptor 7 (other pitch, or a clip list): record 4
		// binds 6000 / 2001 plus its load address 0x39C (X:BE824)
		lclear;
		lgc(32'h848F0420, 8'h2B, 8'h04, 600, 400, 600, 400, 728, 480, 16'h639C, 16'h239D);
		lw(32'h3900D300, 3, 4);    lw(32'h3900D308, 50, 90);   lref(4, 3, 90, 50, 1);
		lw(32'h3900D31C, 20, -60); lref(90, 50, 30, 70, 1);
		lw(32'h3900D338, 7, 100);  lref(100, 7, 100, 7, 0);
		lw(32'h3900D330, 60, 120); lw(32'h3900E310, 10, 110);  lref(120, 60, 110, 10, 1);
		lchk("desc 7 (639C/239D)");
		lclear;
		lgc(32'h848F0420, 8'h0F, 8'h04, 600, 400, 0, 0, W, H, 16'h0000, 16'h0000);
		cload(CLA);
		kcl = 1;
		// slot 7 keeps 0x005F in 0x2270 high (X:B91FA), r9D = 0
		cflush(16'h0000, 32'h6010239D, CLA);
		bus(1, 4'hF, 32'h39002274, 0); bus(1, 4'hF, 32'h39002270, 32'h005F2003);
		bus(1, 4'hF, 32'h390011FC, 32'h639C); bus(1, 4'hF, 32'h3900D7A4, 32'h0050);
		bus(1, 4'hF, 32'h390011EC, 32'h848F0020);
		lw(32'h3900D330, 5, 5);    lw(32'h3900E310, 60, 120);  lref(5, 5, 120, 60, 0);
		lw(32'h3900D330, 2, 70);   lw(32'h3900E310, 70, 70);   lref(70, 2, 70, 70, 0);
		lchk("desc 7 clip list (639C/239D)");
		kcl = 0;
		eyes;
		// FIFO 1 reads larger than FIFO 1, host slower than the engine
		gi1(200, 100, 100, "200x100, slow host");
		gi1(128, 128, 100, "128x128, slow host");
		gi1(256, 72, 100, "256x72, slow host");
		gi1(200, 150, 0, "200x150, fast host");
		// scan-out keeps up while the engine copies large areas back to back
		if (io.video.fetch_late) begin
			$display("FAIL scan-out fell behind before the stress"); fails = fails + 1;
		end
		f_max = 0; f_per = 0;
		cox = 0; coy = 0;
		for (j = 0; j < 3; j = j + 1) begin
			for (i = 0; i < 4; i = i + 1) begin
				xcopy(0, 0, 0, 512, W, 400); ewait;
				xcopy(0, 512, 0, 0, W, 400); ewait;
			end
			$display("stress %0d: %0d clocks per copy, fetch_late %0d, worst line fetch %0d of %0d",
			         j, eclk, io.video.fetch_late, f_max, f_per);
		end
		if (f_max * 4 > f_per * 3) begin
			$display("FAIL line fetch uses over 3/4 of the line"); fails = fails + 1;
		end
		if (io.video.fetch_late) begin
			$display("FAIL scan-out fell behind during engine copies"); fails = fails + 1;
		end
		$display("%s (%0d failures)", fails ? "FAIL" : "PASS", fails);
		$finish;
	end
endmodule
`default_nettype wire
