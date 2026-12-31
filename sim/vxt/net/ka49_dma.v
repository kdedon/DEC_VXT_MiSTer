// The devices' DMA ports onto the CPU side's one: a longword each in turn.
`default_nettype none
module ka49_dma #(
	parameter N = 2
) (
	input  wire         clk, rst,
	input  wire [N-1:0] m_stb, m_we,
	input  wire [30*N-1:0] m_adr,
	input  wire [32*N-1:0] m_dat,
	input  wire [4*N-1:0] m_sel,
	output reg  [N-1:0] m_ack,
	output reg          m_err,              // with ack, as is rdat
	output reg   [31:0] m_rdat,

	output reg          d_stb, d_we,
	output reg   [29:0] d_adr,
	output reg   [31:0] d_dat,
	output reg    [3:0] d_sel,
	input  wire         d_ack, d_err,
	input  wire  [31:0] d_rdat
);
	localparam W = N > 1 ? $clog2(N) : 1;
	reg  [W-1:0] g, nx;
	reg          busy, any;
	integer      i, j;
	// the next one after g that asks; one just answered still shows its strobe
	always @* begin
		any = 1'b0; nx = g; j = 0;
		for (i = N; i >= 1; i = i - 1) begin
			j = (g + i) % N;
			if (m_stb[j] && !m_ack[j]) begin any = 1'b1; nx = j[W-1:0]; end
		end
	end
	always @(posedge clk) begin
		m_ack <= {N{1'b0}};
		if (!busy) begin
			if (any) begin
				busy <= 1'b1; g <= nx; d_stb <= 1'b1;
				d_we <= m_we[nx]; d_adr <= m_adr[30*nx +: 30]; d_dat <= m_dat[32*nx +: 32]; d_sel <= m_sel[4*nx +: 4];
			end
		end else if (d_stb) begin
			if (d_ack) begin
				d_stb <= 1'b0; m_ack[g] <= 1'b1; m_err <= d_err; m_rdat <= d_rdat;
			end
		end else if (!d_ack) busy <= 1'b0;
		if (rst) begin busy <= 1'b0; d_stb <= 1'b0; m_ack <= {N{1'b0}}; g <= {W{1'b0}}; end
	end
endmodule
`default_nettype wire
