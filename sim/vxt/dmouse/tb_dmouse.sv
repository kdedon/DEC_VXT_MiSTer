// tb_dmouse.sv - vxt_dmouse against the VSXXX driver sequences: the
// power-up self-test report, T then R (qscms_enable), incremental
// reports with signs, buttons and large moves split, prompt mode.
// 100 clocks per bit (480 kHz), a "ms" is 480 clocks; 8 bits, odd parity.

`timescale 1ns/1ns
`default_nettype none

module tb_dmouse;
	localparam CLK_HZ = 480000, CLKS = 100;

	reg         clk = 0, rst = 1;
	reg  [24:0] ps2_mouse = 0;
	reg         hrx = 1;
	wire        mtx;

	always #1 clk = ~clk;

	vxt_dmouse #(.CLK_HZ(CLK_HZ), .ST_MS(20)) dut (
		.clk(clk), .rst(rst), .ps2_mouse(ps2_mouse), .rxd(hrx), .txd(mtx)
	);

	integer errors = 0;
	reg [7:0] q [0:255];
	integer qw = 0, qr = 0;
	initial begin : rxp
		integer i;
		reg [8:0] b;
		forever begin
			@(negedge mtx);
			repeat (CLKS / 2) @(posedge clk);
			for (i = 0; i < 9; i = i + 1) begin
				repeat (CLKS) @(posedge clk);
				b[i] = mtx;
			end
			repeat (CLKS) @(posedge clk);
			if (!mtx) begin $display("FAIL: framing"); errors = errors + 1; end
			if (^b !== 1'b1) begin $display("FAIL: parity %03x", b); errors = errors + 1; end
			if ($test$plusargs("v")) $display("rx %02x @%0t", b[7:0], $time);
			q[qw[7:0]] = b[7:0];
			qw = qw + 1;
		end
	end

	task send(input [7:0] b);
		integer i;
		begin
			hrx = 0; repeat (CLKS) @(posedge clk);
			for (i = 0; i < 8; i = i + 1) begin hrx = b[i]; repeat (CLKS) @(posedge clk); end
			hrx = ~^b; repeat (CLKS) @(posedge clk);
			hrx = 1; repeat (CLKS) @(posedge clk);
		end
	endtask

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

	// a PS/2 packet: buttons {M, R, L}, dx, dy (up positive)
	task move(input [2:0] mrl, input integer dx, input integer dy);
		reg [8:0] x, y;
		begin
			x = dx; y = dy;
			ps2_mouse = {~ps2_mouse[24], y[7:0], x[7:0], 2'b00, y[8], x[8], 1'b1, mrl};
			@(posedge clk);
		end
	endtask

	initial begin
		repeat (10) @(posedge clk);
		rst = 0;
		// power-up self-test report
		expect_b(8'hA0, 40); expect_b(8'h12, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		// qscms_enable: T, report within 500 ms, R
		send(8'h54);
		expect_b(8'hA0, 40); expect_b(8'h12, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		send(8'h52);
		expect_none(5);
		// right 5, down 3, left button
		move(3'b001, 5, -3);
		expect_b(8'h94, 5); expect_b(8'h05, 5); expect_b(8'h03, 5);
		expect_none(5);
		// release: a report with no motion
		move(3'b000, 0, 0);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		// each button alone, no motion: press then release (PS/2 L=1, R=2, M=4)
		move(3'b001, 0, 0);
		expect_b(8'h9C, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		move(3'b000, 0, 0);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		move(3'b100, 0, 0);
		expect_b(8'h9A, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		move(3'b000, 0, 0);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		move(3'b010, 0, 0);
		expect_b(8'h99, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		move(3'b000, 0, 0);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		// a click shorter than a report: press and release both sent
		move(3'b000, 3, 0);
		repeat (300) @(posedge clk);
		move(3'b001, 0, 0);
		repeat (300) @(posedge clk);
		move(3'b000, 0, 0);
		expect_b(8'h98, 5); expect_b(8'h03, 5); expect_b(8'h00, 5);
		expect_b(8'h9C, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		expect_none(5);
		// left 200 and up 100, right and middle buttons: 126 then 74
		move(3'b110, -200, 100);
		expect_b(8'h8B, 5); expect_b(8'h7E, 5); expect_b(8'h64, 5);
		expect_b(8'h8B, 5); expect_b(8'h4A, 5); expect_b(8'h00, 5);
		expect_none(5);
		// motion arriving during a report is accumulated
		move(3'b000, 10, 10);
		repeat (300) @(posedge clk);
		move(3'b000, 20, 20);
		expect_b(8'h98, 5); expect_b(8'h0A, 5); expect_b(8'h0A, 5);
		expect_b(8'h98, 5); expect_b(8'h14, 5); expect_b(8'h14, 5);
		expect_none(5);
		// prompt mode: nothing until P
		send(8'h44);
		move(3'b001, 7, 0);
		expect_none(10);
		send(8'h50);
		expect_b(8'h9C, 5); expect_b(8'h07, 5); expect_b(8'h00, 5);
		expect_none(5);
		send(8'h50);
		expect_b(8'h9C, 5); expect_b(8'h00, 5); expect_b(8'h00, 5);
		// back to incremental
		send(8'h52);
		move(3'b000, 0, 1);
		expect_b(8'h98, 5); expect_b(8'h00, 5); expect_b(8'h01, 5);
		expect_none(5);

		if (errors == 0) $display("PASS");
		else $display("%0d errors", errors);
		$finish;
	end
endmodule

`default_nettype wire
