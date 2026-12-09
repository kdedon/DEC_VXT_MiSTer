/*
 * Copyright (c) 2021 Anders Magnusson (ragge@tethuvudet.se).
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
 * IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 * OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
 * IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
 * NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 * THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

`timescale 1ns / 1ps
`default_nettype none
/*
 * Interval timer, the SOC's subset ICCS (KA660 TM 7.2): IE <6> is the only
 * bit; NICR and ICR do not exist. While IE is set an interrupt is requested
 * at IPL 16 (SCB C0) every 10 ms. The request is cleared when the
 * processor takes the interrupt (ack), when IE is written 0, and by
 * processor initialization, which also clears IE.
 */
module intclk #(
	parameter TICKS = 500000	/* clocks in 10 ms (50 MHz) */
) (
	input		clk,
	input		rst,
	input		wriccs,
	input [31:0]	iprdb,
	input		ack,
	output reg	ie,
	output reg	intrq
);
	reg [19:0]	cnt;
	wire		tick = cnt == TICKS - 1;

	initial begin
		cnt = 20'd0;
		ie = 1'b0;
		intrq = 1'b0;
	end

	always @(posedge clk)
		cnt <= tick ? 20'd0 : cnt + 20'd1;

	always @(posedge clk)
		if (rst) begin
			ie <= 1'b0;
			intrq <= 1'b0;
		end else if (wriccs) begin
			ie <= iprdb[6];
			if (!iprdb[6])
				intrq <= 1'b0;
		end else if (ack)
			intrq <= 1'b0;
		else if (tick && ie)
			intrq <= 1'b1;
endmodule
