// vxt_spx_wlog.v - debug log of CPU references to the SPX and its Bt459 (2048
// entries).
//
// Records {address[25:2], data} for every log pulse into a ring (reads
// have address bit 25 set). The index of the first write to 0x3900D330 (the
// X server's solid span) is kept. After reset the ring keeps running. A write
// to the status register clears the log; with data bit 0 clear the ring stops
// 1024 entries after the span.
//
// Reads (radr = address[15:2] in the 0x39B0xxxx window):
//   0x4000 + 8i   entry i address, 0x4000 + 8i + 4  entry i data
//   0x8000        status: <31> frozen, <30> triggered, <29> running, <26:16> trigger
//                 index, <10:0> write pointer (next entry)
// ack one clock per reference, two clocks after stb.
`default_nettype none

module vxt_spx_wlog (
	input  wire        clk,
	input  wire        reset,
	input  wire        log,
	input  wire [25:2] adr,
	input  wire [31:0] dat,
	input  wire        stb,
	input  wire        we,
	input  wire [15:2] radr,
	output reg  [31:0] rdat,
	output reg         ack
);
	(* ramstyle = "M10K" *) reg [55:0] mem [0:2047];
	reg [10:0] wp, tidx;
	reg [10:0] left;
	reg        trig, frozen, run;
	reg [55:0] q;
	reg        busy, rd1;

	wire stat = radr == 14'h2000;
	wire clr  = stb && !busy && we && stat;
	wire wr   = log && !frozen && !clr;

	always @(posedge clk) begin
		if (wr) mem[wp] <= {adr, dat};
		q <= mem[radr[13:3]];
	end

	always @(posedge clk) begin
		if (reset || clr) begin
			wp <= 11'd0; tidx <= 11'd0; left <= 11'd0;
			trig <= 1'b0; frozen <= 1'b0;
			run <= reset | dat[0];
		end else if (wr) begin
			wp <= wp + 11'd1;
			if (trig) begin
				left <= left - 11'd1;
				if (left == 11'd1 && !run) frozen <= 1'b1;
			end else if ({adr, 2'b00} == 26'h100D330) begin
				trig <= 1'b1; tidx <= wp; left <= 11'd1024;
			end
		end
	end

	// reference: busy from stb until it drops; read data two clocks in
	always @(posedge clk) begin
		ack <= 1'b0;
		rd1 <= 1'b0;
		if (reset)
			busy <= 1'b0;
		else if (!stb)
			busy <= 1'b0;
		else if (!busy) begin
			busy <= 1'b1;
			rd1  <= 1'b1;
		end
		if (rd1) begin
			ack  <= 1'b1;
			rdat <= we ? 32'd0 :
			        stat ? {frozen, trig, run, 2'd0, tidx, 5'd0, wp} :
			        radr[2] ? q[31:0] : {6'b001110, q[55:32], 2'b00};
		end
	end
endmodule

`default_nettype wire
