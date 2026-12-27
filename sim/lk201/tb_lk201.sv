// LK201 / LK401 bench: power-up report, a host command, then every matrix
// cell pressed and released; prints the bytes the keyboard sends.
//   +rom=<hex>  +lk401 (the ROM is an LK401's)
//   +cells  sweep all cells (LK401: 128 counts, after E9 when +e9)
//   +fn  PS/2 events through ps2_lk201: F12, Pause, and the Fn layer with each
//        Fn key setting (checked: first byte after each press)
//   +common  LEDs, keyclick and bell levels and lengths (checked)
//   +ext  LK401: ID, the extra keys before E9, after E9 and after EB (checked)
`default_nettype none
`timescale 1ps/1ps
module tb_lk201;
	logic clk = 1'b0;
	always #5769 clk = ~clk;
	logic rst_n = 1'b0;
	logic [23:0] nco = 24'd0;
	wire [24:0] sum = {1'b0, nco} + 25'd1427254;
	always_ff @(posedge clk) nco <= sum[23:0];
	wire osc_ce = sum[24];

	logic rom_we = 1'b0;
	logic [11:0] rom_addr = 12'd0;
	logic [7:0] rom_data = 8'd0;
	logic [143:0] tmatrix = '0, kmatrix;
	wire  [143:0] matrix = tmatrix | kmatrix;
	logic rxd = 1'b1, txd;
	logic [3:0] leds, beep;
	logic lk401 = 1'b0;
	lk201 dut (.clk, .ce(1'b1), .rst_n, .osc_ce, .lk401, .rom_we, .rom_addr, .rom_data, .matrix, .rxd, .txd, .leds, .beep);

	logic [10:0] ps2_key = '0;
	logic [1:0]  fn_sel = 2'd0;
	logic        osd = 1'b0;
	ps2_lk201 kbd (.clk, .rst_n, .ps2_key, .osd_open(osd), .esc_ctrl3(1'b0), .fn_sel, .lk401, .matrix(kmatrix));

	// receive at 4800 baud: 18056 clocks per bit
	localparam int BIT = 18056;
	int rx_st = 0, rx_cnt = 0;
	logic [7:0] rx_sh;
	logic [7:0] got [$];
	always_ff @(posedge clk) begin
		if (rx_st == 0) begin
			if (!txd) begin rx_st <= 1; rx_cnt <= BIT / 2; end
		end else if (rx_cnt == BIT) begin
			rx_cnt <= 0;
			if (rx_st == 1) rx_st <= 2;
			else if (rx_st <= 9) begin rx_sh <= {txd, rx_sh[7:1]}; rx_st <= rx_st + 1; end
			else begin
				got.push_back(rx_sh);
				if (!txd) $display("framing error");
				rx_st <= 0;
			end
		end else rx_cnt <= rx_cnt + 1;
	end

	// send at the terminal's 4701 baud: 18432 clocks per bit
	task automatic send(input logic [7:0] b);
		logic [9:0] f;
		f = {1'b1, b, 1'b0};
		for (int i = 0; i < 10; i++) begin
			rxd = f[i];
			repeat (18432) @(posedge clk);
		end
	endtask

	task automatic wait_ms(input int n);
		repeat (n) repeat (86667) @(posedge clk);
	endtask

	function automatic string dump();
		string s = "";
		while (got.size() > 0) s = {s, $sformatf(" %02X", got.pop_front())};
		return s;
	endfunction

	// one PS/2 event, then 30 ms for the keyboard to answer
	task automatic key(input logic e0, input logic [7:0] code, input logic dn);
		ps2_key = {~ps2_key[10], dn, e0, code};
		wait_ms(30);
	endtask

	int nerr = 0;
	// press a key; the first byte it sends must be want (8'h00: none)
	task automatic press(input string what, input logic e0, input logic [7:0] code, input logic [7:0] want);
		logic [7:0] b;
		void'(dump());
		key(e0, code, 1'b1);
		b = got.size() > 0 ? got[0] : 8'h00;
		$display("FN %-18s fn_sel %0d -> %02X%s", what, fn_sel, b, b == want ? "" : $sformatf("  want %02X", want));
		if (b != want) nerr++;
		void'(dump());
	endtask

	// release a key; the first byte sent after must be want (8'h00: none)
	task automatic unpress(input string what, input logic e0, input logic [7:0] code, input logic [7:0] want);
		logic [7:0] b;
		void'(dump());
		key(e0, code, 1'b0);
		b = got.size() > 0 ? got[0] : 8'h00;
		$display("FN %-18s fn_sel %0d -> %02X%s", what, fn_sel, b, b == want ? "" : $sformatf("  want %02X", want));
		if (b != want) nerr++;
		void'(dump());
	endtask

	// beeper: clocks on and the loudest code since the last clear
	int beep_clk = 0;
	logic [3:0] beep_min = 4'hF;
	always_ff @(posedge clk) if (!beep[3]) begin
		beep_clk <= beep_clk + 1;
		if (beep < beep_min) beep_min <= beep;
	end

	// tap a matrix cell: the first byte sent after the press must be want
	task automatic tap(input string what, input int cn, input logic [7:0] want);
		logic [7:0] b;
		void'(dump());
		tmatrix[cn] = 1'b1;
		wait_ms(30);
		b = got.size() > 0 ? got[0] : 8'h00;
		$display("EXT %-22s -> %02X%s", what, b, b == want ? "" : $sformatf("  want %02X", want));
		if (b != want) nerr++;
		tmatrix[cn] = 1'b0;
		wait_ms(30);
		void'(dump());
	endtask

	task automatic want_rx(input string what, input string want);
		string g;
		g = dump();
		$display("EXT %-22s ->%s%s", what, g, g.toupper() == want ? "" : {"  want", want});
		if (g.toupper() != want) nerr++;
	endtask

	// LK401 cells (count values): Shift L/R, Alt Function L/R, Compose L/R
	localparam int C_LSH = 23, C_RSH = 66, C_LAF = 45, C_RAF = 55, C_LCO = 34, C_RCO = 67;
	task automatic ext_test();
		nerr = 0;
		send(8'hAB); wait_ms(60); want_rx("AB (ID)", " 02 00");
		tap("right Shift", C_RSH, 8'hAE);
		tap("left Shift", C_LSH, 8'hAE);
		tap("left Alt Function", C_LAF, 8'h00);
		tap("right Alt Function", C_RAF, 8'h00);
		tap("left Compose", C_LCO, 8'hB1);
		tap("right Compose", C_RCO, 8'h00);
		send(8'hE9); wait_ms(60); want_rx("E9", " BA");
		tap("right Shift", C_RSH, 8'hAB);
		tap("left Shift", C_LSH, 8'hAE);
		tap("left Alt Function", C_LAF, 8'hAC);
		tap("right Alt Function", C_RAF, 8'hB2);
		tap("left Compose", C_LCO, 8'hB1);
		tap("right Compose", C_RCO, 8'hAD);
		send(8'hEB); wait_ms(60); want_rx("EB", " BA");
		tap("right Shift", C_RSH, 8'hAE);
		tap("left Alt Function", C_LAF, 8'h00);
		$display("EXT %s (%0d errors)", nerr == 0 ? "PASS" : "FAIL", nerr);
	endtask

	// one sound: level code and length in ms must match
	task automatic sound(input string what, input logic [3:0] lvl, input int lo, input int hi);
		int ms;
		ms = beep_clk / 86667;
		$display("COMMON %-20s level %h, %0d ms%s", what, beep_min, ms,
			(beep_min == lvl && ms >= lo && ms <= hi) ? "" : $sformatf("  want %h, %0d-%0d ms", lvl, lo, hi));
		if (beep_min != lvl || ms < lo || ms > hi) nerr++;
		beep_clk = 0; beep_min = 4'hF;
	endtask

	task automatic common_test();
		int ca;
		nerr = 0;
		ca = lk401 ? 20 : 3 * 8 + 1;   // 'a'
		send(8'h13); send(8'h88); wait_ms(20);
		$display("COMMON LED 13 88 -> %b%s", leds, leds == 4'b1000 ? "" : "  want 1000");
		if (leds != 4'b1000) nerr++;
		send(8'h13); send(8'h83); send(8'h11); send(8'h88); wait_ms(20);
		$display("COMMON LED +3 -8 -> %b%s", leds, leds == 4'b0011 ? "" : "  want 0011");
		if (leds != 4'b0011) nerr++;
		beep_clk = 0; beep_min = 4'hF;
		tmatrix[ca] = 1'b1; wait_ms(30); tmatrix[ca] = 1'b0; wait_ms(30); void'(dump());
		sound("click (default)", 4'h2, 1, 4);
		send(8'h1B); send(8'h85); wait_ms(10); beep_clk = 0; beep_min = 4'hF;
		tmatrix[ca] = 1'b1; wait_ms(30); tmatrix[ca] = 1'b0; wait_ms(30); void'(dump());
		sound("click volume 5", 4'h5, 1, 4);
		send(8'h99); wait_ms(10); beep_clk = 0; beep_min = 4'hF;
		tmatrix[ca] = 1'b1; wait_ms(30); tmatrix[ca] = 1'b0; wait_ms(30); void'(dump());
		sound("click off (99)", 4'hF, 0, 0);
		send(8'h9F); wait_ms(30);
		sound("9F while off", 4'hF, 0, 0);
		send(8'hA7); wait_ms(300);
		sound("bell (default)", 4'h2, 80, 200);
		send(8'h23); send(8'h80); wait_ms(10); beep_clk = 0; beep_min = 4'hF;
		send(8'hA7); wait_ms(300);
		sound("bell volume 0", 4'h0, 80, 200);
		$display("COMMON %s (%0d errors)", nerr == 0 ? "PASS" : "FAIL", nerr);
	endtask

	localparam logic [7:0] FK [10] = '{8'h05, 8'h06, 8'h04, 8'h0C, 8'h03, 8'h0B, 8'h83, 8'h0A, 8'h01, 8'h09};
	localparam logic [7:0] LK [10] = '{8'h56, 8'h57, 8'h58, 8'h59, 8'h5A, 8'h64, 8'h65, 8'h66, 8'h67, 8'h68};
	// Fn+F1, F2, F5, F6 stay plain
	localparam logic [7:0] LY [10] = '{8'h56, 8'h57, 8'h73, 8'h74, 8'h5A, 8'h64, 8'h80, 8'h81, 8'h82, 8'h83};

	task automatic fn_test();
		// Fn off: F12 reaches the keyboard; F1-F10 plain; Right Ctrl is Ctrl
		fn_sel = 2'd0;
		press("F12", 1'b0, 8'h07, 8'h72); key(1'b0, 8'h07, 1'b0);
		for (int i = 0; i < 10; i++) begin
			press($sformatf("F%0d", i + 1), 1'b0, FK[i], LK[i]); key(1'b0, FK[i], 1'b0);
		end
		press("RCtrl", 1'b1, 8'h14, 8'hAF);
		press("RCtrl+F1", 1'b0, 8'h05, 8'h56); key(1'b0, 8'h05, 1'b0); key(1'b1, 8'h14, 1'b0);
		if (lk401) begin
			// after E9: Win = Alt Function, Alt = Compose, right Shift AB
			press("LWin", 1'b1, 8'h1F, 8'hAC); key(1'b1, 8'h1F, 1'b0);
			press("RWin", 1'b1, 8'h27, 8'hB2); key(1'b1, 8'h27, 1'b0);
			press("LAlt", 1'b0, 8'h11, 8'hB1); key(1'b0, 8'h11, 1'b0);
			press("RAlt", 1'b1, 8'h11, 8'hAD); key(1'b1, 8'h11, 1'b0);
			press("RShift", 1'b0, 8'h59, 8'hAB); key(1'b0, 8'h59, 1'b0);
			press("LShift", 1'b0, 8'h12, 8'hAE); key(1'b0, 8'h12, 1'b0);
			press("RWin, OSD", 1'b1, 8'h27, 8'hB2);
			osd = 1'b1; wait_ms(5); osd = 1'b0;
			unpress("RWin up after OSD", 1'b1, 8'h27, 8'h00);
		end else begin
			// Win keys send nothing
			press("RWin down", 1'b1, 8'h27, 8'h00); unpress("RWin up", 1'b1, 8'h27, 8'h00);
			press("LWin down", 1'b1, 8'h1F, 8'h00); unpress("LWin up", 1'b1, 8'h1F, 8'h00);
			press("LWin+F12", 1'b1, 8'h1F, 8'h00); press("LWin+F12", 1'b0, 8'h07, 8'h72);
			key(1'b0, 8'h07, 1'b0); unpress("LWin up after F12", 1'b1, 8'h1F, 8'h00);
			press("RWin, OSD", 1'b1, 8'h27, 8'h00);
			osd = 1'b1; wait_ms(5); osd = 1'b0;
			unpress("RWin up after OSD", 1'b1, 8'h27, 8'h00);
		end
		press("a after", 1'b0, 8'h1C, 8'hC2); key(1'b0, 8'h1C, 1'b0);
		// Pause (E0 77, no break): Do, released by itself; Num Lock stays PF1
		press("Pause", 1'b1, 8'h77, 8'h7D);
		if (kmatrix != '0) begin $display("FN Pause left a key down"); nerr++; end
		press("Num Lock", 1'b0, 8'h77, 8'hA1); key(1'b0, 8'h77, 1'b0);
		// Fn = Right Ctrl
		fn_sel = 2'd1;
		press("Fn(RCtrl)", 1'b1, 8'h14, 8'h00);
		for (int i = 0; i < 10; i++) begin
			press($sformatf("Fn+F%0d", i + 1), 1'b0, FK[i], LY[i]); key(1'b0, FK[i], 1'b0);
		end
		// Fn released before the F key: nothing stays down
		press("Fn+F7, Fn up first", 1'b0, 8'h83, 8'h80); key(1'b1, 8'h14, 1'b0); key(1'b0, 8'h83, 1'b0);
		press("F7 after", 1'b0, 8'h83, 8'h65); key(1'b0, 8'h83, 1'b0);
		press("F12", 1'b0, 8'h07, 8'h72); key(1'b0, 8'h07, 1'b0);
		press("LCtrl", 1'b0, 8'h14, 8'hAF); key(1'b0, 8'h14, 1'b0);
		// Fn = Right Win; Right Ctrl back to Ctrl
		fn_sel = 2'd2;
		press("Fn(RWin)", 1'b1, 8'h27, 8'h00);
		press("Fn+F4", 1'b0, 8'h0C, 8'h74); key(1'b0, 8'h0C, 1'b0);
		press("Fn+F10", 1'b0, 8'h09, 8'h83); key(1'b0, 8'h09, 1'b0);
		key(1'b1, 8'h27, 1'b0);
		press("RCtrl", 1'b1, 8'h14, 8'hAF); key(1'b1, 8'h14, 1'b0);
		$display("FN %s (%0d errors)", nerr == 0 ? "PASS" : "FAIL", nerr);
	endtask

	logic [7:0] img [4096];
	string romf;
	initial begin
		if (!$value$plusargs("rom=%s", romf)) $fatal(1, "+rom");
		lk401 = $test$plusargs("lk401");
		$readmemh(romf, img);
		@(posedge clk);
		for (int i = 0; i < 4096; i++) begin
			rom_we <= 1'b1; rom_addr <= 12'(i); rom_data <= img[i]; @(posedge clk);
		end
		rom_we <= 1'b0;
		repeat (10) @(posedge clk);
		rst_n = 1'b1;
		wait_ms(400);
		$display("POWERUP%s", dump());
		send(8'hFD);
		wait_ms(400);
		$display("FD ->%s", dump());
		send(8'hAB);
		wait_ms(60);
		$display("AB ->%s", dump());
		if ($test$plusargs("e9")) begin send(8'hE9); wait_ms(60); $display("E9 ->%s", dump()); end
		if ($test$plusargs("cells")) begin
			for (int r = 0; r < (lk401 ? 16 : 18); r++)
				for (int c = 0; c < 8; c++) begin
					tmatrix[r * 8 + c] = 1'b1;
					wait_ms(30);
					$display("CELL %0d %0d DOWN%s", r, c, dump());
					tmatrix[r * 8 + c] = 1'b0;
					wait_ms(30);
					$display("CELL %0d %0d UP%s", r, c, dump());
				end
		end
		if ($test$plusargs("fn")) fn_test();
		if ($test$plusargs("ext")) ext_test();
		if ($test$plusargs("common")) common_test();
		$display("LEDS %h BEEP %h", leds, beep);
		$finish;
	end
endmodule
