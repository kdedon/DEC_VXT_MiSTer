// vxt_kbd401 at 50 MHz: the LK401 ROM downloaded as boot2.rom, then the
// power-up report, ID, LK401 mode, a few keys through ps2_lk201, the bell
// and keyclick on the audio. The line is received as the QSC does (16x
// clock from its 4800 baud increment) and checked.
//   +rom=<23-LK401.BIN>
`default_nettype none
`timescale 1ns/1ps
module tb_kbd401;
	logic clk = 1'b0;
	always #10 clk = ~clk;

	logic        dl = 1'b0, wr = 1'b0;
	logic [15:0] idx = 16'h0;
	logic [26:0] addr = '0;
	logic  [7:0] dout = '0;
	logic [10:0] ps2_key = '0;
	logic        rxd = 1'b1;
	wire         txd;
	wire   [3:0] leds;
	wire  [15:0] audio;
	vxt_kbd401 #(.CLK_HZ(50000000)) dut (
		.clk, .rst(1'b0), .ioctl_download(dl), .ioctl_index(idx), .ioctl_wr(wr),
		.ioctl_addr(addr), .ioctl_dout(dout), .ps2_key, .osd_open(1'b0),
		.rxd, .txd, .leds, .audio
	);

	// QSC receiver: 16x tick = 25770 / 2^24 of 50 MHz, mid-bit samples
	logic [23:0] acc = '0;
	wire  [24:0] asum = {1'b0, acc} + 25'd25770;
	always_ff @(posedge clk) acc <= asum[23:0];
	wire tick = asum[24];
	int st = 0, tc = 0, ferr = 0;
	logic [7:0] sh;
	logic [7:0] got [$];
	always_ff @(posedge clk) if (tick) begin
		if (st == 0) begin
			if (!txd) begin st <= 1; tc <= 0; end
		end else begin
			tc <= tc + 1;
			if (st == 1 && tc == 7) begin
				if (txd) st <= 0; else begin st <= 2; tc <= 0; end
			end else if (st >= 2 && st <= 9 && tc == 15) begin
				sh <= {txd, sh[7:1]}; st <= st + 1; tc <= 0;
			end else if (st == 10 && tc == 15) begin
				if (!txd) ferr <= ferr + 1;
				got.push_back(sh);
				st <= 0;
			end
		end
	end

	// bit cell width: line edges, each interval over its whole bit count
	real t_last = 0, cells = 0, span = 0;
	always @(txd) begin
		real dt;
		int n;
		dt = $realtime - t_last;
		n = $rtoi(dt / 208333.3 + 0.5);
		if (t_last > 0 && n >= 1 && n <= 9) begin cells += n; span += dt; end
		t_last = $realtime;
	end

	// audio activity
	int snd = 0;
	always_ff @(posedge clk) if (audio != 16'd0) snd <= snd + 1;

	task automatic send(input logic [7:0] b);
		logic [9:0] f;
		f = {1'b1, b, 1'b0};
		for (int i = 0; i < 10; i++) begin
			rxd = f[i];
			repeat (10417) @(posedge clk);
		end
	endtask

	task automatic wait_ms(input int n);
		repeat (n) repeat (50000) @(posedge clk);
	endtask

	function automatic string dump();
		string s = "";
		while (got.size() > 0) s = {s, $sformatf(" %02X", got.pop_front())};
		return s;
	endfunction

	int fails = 0;
	task automatic expect_rx(input string what, input string want);
		string s = dump().toupper();
		$display("%-22s ->%s", what, s);
		if (s != want) begin
			$display("  FAIL: want%s", want);
			fails++;
		end
	endtask

	task automatic key(input logic e0, input logic [7:0] code, input logic dn);
		ps2_key = {~ps2_key[10], dn, e0, code};
		wait_ms(40);
	endtask

	initial begin
		string fn;
		int f, c, n, s0;
		if (!$value$plusargs("rom=%s", fn)) begin $display("+rom= needed"); $finish; end
		f = $fopen(fn, "rb");
		if (f == 0) begin $display("cannot open the ROM"); $finish; end
		repeat (100) @(posedge clk);
		if (txd !== 1'b1) begin $display("FAIL: line not idle before the ROM"); fails++; end
		idx = 16'h80; dl = 1'b1;
		repeat (4) @(posedge clk);
		n = 0;
		while ((c = $fgetc(f)) != -1) begin
			addr = n; dout = c[7:0]; wr = 1'b1;
			@(posedge clk); wr = 1'b0; @(posedge clk);
			n++;
		end
		$fclose(f);
		@(posedge clk); dl = 1'b0;
		$display("ROM %0d bytes", n);

		wait_ms(1500);
		expect_rx("power-up", " 01 00 00 00");
		send(8'hFD); wait_ms(1500);
		expect_rx("FD (power-up)", " 01 00 00 00");
		send(8'hAB); wait_ms(30);
		expect_rx("AB (ID)", " 02 00");

		// LK201 mode
		key(1'b0, 8'h1C, 1'b1); key(1'b0, 8'h1C, 1'b0);
		expect_rx("a", " C2");
		key(1'b0, 8'h59, 1'b1); key(1'b0, 8'h59, 1'b0);
		expect_rx("right Shift", " AE B3");
		key(1'b0, 8'h05, 1'b1); key(1'b0, 8'h05, 1'b0);
		expect_rx("F1", " 56");
		key(1'b0, 8'h76, 1'b1); key(1'b0, 8'h76, 1'b0);
		expect_rx("Esc (F11)", " 71");
		key(1'b1, 8'h14, 1'b1); key(1'b0, 8'h04, 1'b1);
		key(1'b0, 8'h04, 1'b0); key(1'b1, 8'h14, 1'b0);
		expect_rx("Fn+F3 (F13)", " 73");

		// LK401 codes
		send(8'hE9); wait_ms(30);
		expect_rx("E9", " BA");
		key(1'b0, 8'h59, 1'b1); key(1'b0, 8'h59, 1'b0);
		expect_rx("right Shift", " AB B3");
		key(1'b1, 8'h11, 1'b1); key(1'b1, 8'h11, 1'b0);
		expect_rx("right Alt", " AD");
		key(1'b1, 8'h1F, 1'b1); key(1'b1, 8'h1F, 1'b0);
		expect_rx("left Win", " AC B3");

		// bell and keyclick
		s0 = snd; send(8'hA7); wait_ms(200);
		$display("bell: audio active %0d clocks", snd - s0);
		if (snd - s0 < 50000) begin $display("  FAIL: no bell"); fails++; end
		s0 = snd; key(1'b0, 8'h1C, 1'b1); key(1'b0, 8'h1C, 1'b0); void'(dump());
		$display("keyclick: audio active %0d clocks", snd - s0);
		if (snd - s0 == 0) begin $display("  FAIL: no keyclick"); fails++; end

		$display("bit cell %.2f us (4800 baud: 208.33 us), framing errors %0d",
		         span / cells / 1000.0, ferr);
		if (ferr != 0) fails++;
		if (fails == 0) $display("PASS");
		else $display("FAIL %0d", fails);
		$finish;
	end
endmodule
