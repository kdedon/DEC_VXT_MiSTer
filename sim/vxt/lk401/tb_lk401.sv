// tb_lk401.sv - vxt_lk401 against the LK201/LK401 driver sequences
// (power-up, request ID, the 14 mode sets, LK401 enable, LEDs, down/up
// and autorepeat keys, inhibit, bell, errors, power-up command).
// The clock is 100 clocks per bit (480 kHz) and a "ms" is 480 clocks.

`timescale 1ns/1ns
`default_nettype none

module tb_lk401;
	localparam CLK_HZ = 480000, CLKS = 100;

	reg         clk = 0, rst = 1;
	reg  [10:0] ps2_key = 0;
	reg         hrx = 1;            // host -> keyboard
	wire        ktx;
	wire  [3:0] leds;
	wire        bell, click;

	always #1 clk = ~clk;

	vxt_lk401 #(.CLK_HZ(CLK_HZ), .PWR_MS(20)) dut (
		.clk(clk), .rst(rst), .ps2_key(ps2_key), .rxd(hrx), .txd(ktx),
		.leds(leds), .bell(bell), .click(click)
	);

	integer errors = 0, bells = 0;
	always @(posedge clk) if (bell) bells = bells + 1;

	// host receiver: bytes into q
	reg [7:0] q [0:255];
	integer qw = 0, qr = 0;
	initial begin : rxp
		integer i;
		reg [7:0] b;
		forever begin
			@(negedge ktx);
			repeat (CLKS / 2) @(posedge clk);
			for (i = 0; i < 8; i = i + 1) begin
				repeat (CLKS) @(posedge clk);
				b[i] = ktx;
			end
			repeat (CLKS) @(posedge clk);
			if (!ktx) begin $display("FAIL: framing"); errors = errors + 1; end
			q[qw[7:0]] = b;
			qw = qw + 1;
		end
	end

	task send(input [7:0] b);
		integer i;
		begin
			hrx = 0; repeat (CLKS) @(posedge clk);
			for (i = 0; i < 8; i = i + 1) begin hrx = b[i]; repeat (CLKS) @(posedge clk); end
			hrx = 1; repeat (CLKS) @(posedge clk);
		end
	endtask

	// the next byte within ms "milliseconds"
	task expect_b(input [7:0] e, input integer ms);
		integer t;
		begin
			t = 0;
			while (qr == qw && t < ms * 480) begin @(posedge clk); t = t + 1; end
			if (qr == qw) begin
				$display("FAIL: expected %02x, nothing", e); errors = errors + 1;
			end else begin
				if (q[qr[7:0]] !== e) begin
					$display("FAIL: expected %02x, got %02x", e, q[qr[7:0]]); errors = errors + 1;
				end
				qr = qr + 1;
			end
		end
	endtask

	task expect_none(input integer ms);
		begin
			repeat (ms * 480) @(posedge clk);
			while (qr != qw) begin
				$display("FAIL: unexpected %02x", q[qr[7:0]]); errors = errors + 1; qr = qr + 1;
			end
		end
	endtask

	task key(input ext, input [7:0] code, input down);
		begin
			ps2_key = {~ps2_key[10], down, ext, code};
			repeat (2000) @(posedge clk);
		end
	endtask

	integer i, n;
	initial begin
		repeat (10) @(posedge clk);
		rst = 0;

		// power-up report
		expect_b(8'h01, 40); expect_b(8'h00, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);

		// request ID
		send(8'hAB);
		expect_b(8'h01, 5); expect_b(8'h00, 5);

		// default mode: 'A' (division 1) autorepeats, no up code
		key(0, 8'h1C, 1);
		expect_b(8'hC2, 5);
		expect_none(400);
		expect_b(8'hB4, 200);                   // 500 ms after the press
		n = 0;
		for (i = 0; i < 300; i = i + 1) begin
			repeat (480) @(posedge clk);
			while (qr != qw) begin
				if (q[qr[7:0]] == 8'hB4) n = n + 1;
				qr = qr + 1;
			end
		end
		if (n < 8 || n > 10) begin $display("FAIL: %0d metronomes in 300 ms", n); errors = errors + 1; end
		key(0, 8'h1C, 1);                       // a typematic repeat: ignored
		key(0, 8'h1C, 0);
		while (qr != qw) qr = qr + 1;           // metronomes before the release
		expect_none(100);
		// F1 is down only
		key(0, 8'h05, 1); expect_b(8'h56, 5);
		key(0, 8'h05, 0); expect_none(600);
		// shift is down/up
		key(0, 8'h12, 1); expect_b(8'hAE, 5);
		key(0, 8'h12, 0); expect_b(8'hB3, 5);

		// the driver's lk201_init: LEDs, 14 mode sets, click, enable
		send(8'h13); send(8'h8F);
		if (leds !== 4'hF) begin $display("FAIL: LEDs %h", leds); errors = errors + 1; end
		for (i = 1; i <= 14; i = i + 1) send(8'h86 | (i << 3));
		send(8'h1B); send(8'h83);
		send(8'h8B);
		send(8'h11); send(8'h8F);
		if (leds !== 4'h0) begin $display("FAIL: LEDs %h", leds); errors = errors + 1; end
		for (i = 1; i <= 14; i = i + 1) expect_b(8'hBA, 5);
		expect_none(10);
		// LK401 enable: acknowledged
		send(8'hE9); expect_b(8'hBA, 5);

		// down/up everywhere: shift, a, release a, release shift
		key(0, 8'h12, 1); expect_b(8'hAE, 5);
		key(0, 8'h1C, 1); expect_b(8'hC2, 5);
		key(0, 8'h1C, 0); expect_b(8'hC2, 5);
		key(0, 8'h12, 0); expect_b(8'hB3, 5);
		expect_none(700);                       // no autorepeat
		// LK401 codes
		key(0, 8'h59, 1); expect_b(8'hAB, 5);   // right shift
		key(0, 8'h59, 0); expect_b(8'hB3, 5);
		key(1, 8'h11, 1); expect_b(8'hB2, 5);   // right alt
		key(1, 8'h11, 0); expect_b(8'hB3, 5);
		key(1, 8'h75, 1); expect_b(8'hAA, 5);   // up arrow
		key(1, 8'h75, 0); expect_b(8'hB3, 5);
		key(1, 8'h12, 1); expect_none(5);       // fake shift: no key

		// LEDs: lk201_set_leds(caps)
		send(8'h11); send(8'h8B); send(8'h13); send(8'h84);
		if (leds !== 4'h4) begin $display("FAIL: LEDs %h", leds); errors = errors + 1; end

		// bell: enable with volume, ring
		send(8'h23); send(8'h83); send(8'hA7);
		repeat (10) @(posedge clk);
		if (bells != 1) begin $display("FAIL: %0d bells", bells); errors = errors + 1; end
		send(8'hA1); send(8'hA7);
		if (bells != 1) begin $display("FAIL: bell while disabled"); errors = errors + 1; end
		expect_none(5);

		// inhibit: locked ack, keys lost, output error on resume
		send(8'h89); expect_b(8'hB7, 5);
		key(0, 8'h1C, 1); key(0, 8'h1C, 0); expect_none(5);
		send(8'h8B); expect_b(8'hB5, 5);

		// unknown command, test mode
		send(8'hF1); expect_b(8'hB6, 5);
		send(8'hCB); expect_b(8'hB8, 5);
		key(0, 8'h1C, 1); key(0, 8'h1C, 0); expect_none(5);
		send(8'h80); expect_none(5);
		key(0, 8'h1C, 1); expect_b(8'hC2, 5);
		key(0, 8'h1C, 0); expect_b(8'hB3, 5);

		// defaults: 'A' autorepeats again
		send(8'hD3); expect_b(8'hBA, 5);
		key(0, 8'h1C, 1); expect_b(8'hC2, 5);
		key(0, 8'h1C, 0); expect_none(600);
		// autorepeat off globally
		send(8'hE1);
		key(0, 8'h1C, 1); expect_b(8'hC2, 5);
		expect_none(600);
		key(0, 8'h1C, 0);
		send(8'hE3);

		// power-up command
		send(8'hFD);
		expect_b(8'h01, 40); expect_b(8'h00, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		if (leds !== 4'h0) begin $display("FAIL: LEDs after power-up %h", leds); errors = errors + 1; end
		key(0, 8'h59, 1); expect_b(8'hAE, 5);   // LK201 codes again
		key(0, 8'h59, 0); expect_b(8'hB3, 5);

		if (errors == 0) $display("PASS");
		else $display("%0d errors", errors);
		$finish;
	end
endmodule

`default_nettype wire
