// tb_ddrarb.v - vxt_ddr_arb reset recovery: a master reset in the middle
// of a write burst, and a reset on the clock a read would be taken. The
// DDR side must see whole bursts, other masters must still be served and
// the next transactions must land at their own addresses.
`timescale 1ns/1ps
`default_nettype none
module tb_ddrarb;
	reg clk = 0, reset = 0;
	always #5 clk = ~clk;

	reg         rd0 = 0, rd1 = 0, we0 = 0, we1 = 0;
	reg  [28:0] a0 = 0, a1 = 0;
	reg   [7:0] bc0 = 1;
	reg  [63:0] d0 = 0, d1 = 0;
	wire  [3:0] busy, rdy;
	wire [63:0] dout;
	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;

	vxt_ddr_arb arb (
		.clk(clk), .reset(reset), .m_rd({2'b00, rd1, rd0}), .m_we({2'b00, we1, we0}),
		.m_addr({58'd0, a1, a0}), .m_burstcnt({8'd0, 8'd0, 8'd1, bc0}),
		.m_din({128'd0, d1, d0}), .m_be({16'd0, 8'hFF, 8'hFF}),
		.m_busy(busy), .m_dout_ready(rdy), .m_dout(dout),
		.ddr_busy(d_busy), .ddr_burstcnt(d_bc), .ddr_addr(d_addr), .ddr_dout(d_dout),
		.ddr_dout_ready(d_rdy), .ddr_rd(d_rd), .ddr_din(d_din), .ddr_be(d_be), .ddr_we(d_we)
	);
	ddr_model ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	// DDR side: no command while a write burst still owes beats, no read
	// taken for a master being reset (its data would go to the next read)
	integer fails = 0, wl = 0, beats = 0;
	always @(posedge clk) begin
		if (d_we && !d_busy) begin
			beats <= beats + 1;
			wl <= (wl == 0) ? d_bc - 1 : wl - 1;
		end
		if (d_rd && !d_busy && wl != 0) begin
			$display("FAIL read command with %0d write beats owed", wl);
			fails = fails + 1;
		end
		if (d_rd && !d_busy && reset) begin
			$display("FAIL read command taken during reset");
			fails = fails + 1;
		end
	end

	task check(input ok, input [8*48-1:0] what);
		if (!ok) begin $display("FAIL %0s", what); fails = fails + 1; end
		else $display("ok   %0s", what);
	endtask

	// one beat of master m, payload held until taken
	// stimulus changes on falling edges; returns after the edge that takes the beat
	task beat0; begin
		#1; while (busy[0]) begin @(negedge clk); #1; end
		@(negedge clk);
	end endtask
	task wait1(output integer n); begin
		n = 0;
		#1; while (busy[1] && n < 1000) begin @(negedge clk); #1; n = n + 1; end
		@(negedge clk);
	end endtask

	integer i, n;
	reg [63:0] q;
	initial begin
		#200000 $display("FAIL timeout st=%0d wmid=%0d", arb.st, arb.wmid);
		$finish;
	end
	initial begin
		for (i = 0; i < 16; i = i + 1) ddr.mem[16'h100 + i] = 64'hEEEE_0000_0000_0000 | i;
		repeat (3) @(negedge clk);

		// 1: four-beat write, reset after two beats
		a0 <= 29'h100; bc0 <= 8'd4; d0 <= 64'hA0; we0 <= 1'b1;
		beat0; d0 <= 64'hA1;
		beat0; we0 <= 1'b0; reset <= 1'b1;
		repeat (20) @(negedge clk);
		reset <= 1'b0;
		repeat (2) @(negedge clk);
		check(wl == 0 && beats == 4, "burst completed on the DDR side");
		check(ddr.mem[16'h100] == 64'hA0 && ddr.mem[16'h101] == 64'hA1, "beats before reset written");
		check(ddr.mem[16'h102] == 64'hEEEE_0000_0000_0002 &&
		      ddr.mem[16'h103] == 64'hEEEE_0000_0000_0003, "padding beats leave memory alone");

		// another master is served
		a1 <= 29'h200; d1 <= 64'hB0; we1 <= 1'b1;
		wait1(n); we1 <= 1'b0;
		check(n < 1000, "master 1 granted after the reset");
		repeat (2) @(negedge clk);
		check(ddr.mem[16'h200] == 64'hB0, "master 1 write at its own address");

		// master 0's next burst lands at its own address
		a0 <= 29'h300; bc0 <= 8'd3; d0 <= 64'hC0; we0 <= 1'b1;
		beat0; d0 <= 64'hC1;
		beat0; d0 <= 64'hC2;
		beat0; we0 <= 1'b0;
		repeat (2) @(negedge clk);
		check(ddr.mem[16'h300] == 64'hC0 && ddr.mem[16'h301] == 64'hC1 &&
		      ddr.mem[16'h302] == 64'hC2, "next burst at its own address");
		check(ddr.mem[16'h104] == 64'hEEEE_0000_0000_0004, "no beat past the old burst");

		// 2: reset on the clock a read would be granted
		ddr.mem[16'h400] = 64'h5555; ddr.mem[16'h500] = 64'h6666;
		a0 <= 29'h400; bc0 <= 8'd4; rd0 <= 1'b1;
		@(negedge clk); while (arb.st != 2'd1) @(negedge clk);
		reset <= 1'b1;                  // the master drops rd a clock later
		@(negedge clk); rd0 <= 1'b0;
		repeat (40) @(negedge clk);
		reset <= 1'b0;
		a1 <= 29'h500; rd1 <= 1'b1;
		wait1(n); rd1 <= 1'b0;
		while (!rdy[1]) @(negedge clk);
		q = dout;
		check(q == 64'h6666, "read after reset returns its own data");

		if (fails == 0) $display("PASS"); else $display("FAIL %0d", fails);
		$finish;
	end
endmodule
`default_nettype wire
