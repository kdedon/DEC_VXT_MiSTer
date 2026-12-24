//============================================================================
//  vax_cpuport.v - the CPU's memory port: a fast path to the cache beside
//  the aligner/MMU/MBox chain.
//
//        cpu --+-- fast path ----------------------------- cache fast port
//              |
//              +-- vcache (aligner) -- mmu -- vax_io (MBox) -- cache, I/O
//
//  A reference takes the fast path when it can be answered from the cache
//  without any of the chain's work: inside one longword, translated by a
//  TB hit that allows the access (or not translated: MAPEN clear, or a
//  physical microcode reference), not a probe or a console reference, and
//  its physical address PA<29:0> in a megabyte of
//  the low 32 that the PAMM maps to memory at the same array address
//  (mem_ident, from vax_io). Then
//    - a read that hits is answered in the strobe's first clock,
//    - a write goes into the cache's write buffer and is answered in the
//      strobe's first clock (the line updated if it is cached),
//  provided the cache's RAMs and the TB were read at the reference's address
//  in the clock before (the address on CPU_ADR_O a clock ahead of the strobe) and
//  the cache is not busy with DMA or a fill; otherwise the reference waits
//  a clock and tries again. Everything else - a read miss, I/O space,
//  non-existent memory, unaligned references across a longword, TB misses,
//  protection or PTE<M> to be set - goes down the chain as before (fwd),
//  where the MMU walks, faults or sets M, and stays there until
//  the CPU drops its strobe. The two never both answer one reference.
//
//  The CPU's protocol is unchanged: hold the strobe and the reference
//  stable until ACK, which may now come combinationally in the strobe's
//  first clock; drop the strobe in the clock after ACK, for at least a
//  clock. Read data is valid with ACK only.
//
//  REGACK=1 registers the fast path's answer: a clock more per reference,
//  for a build where the combinational answer does not meet timing.
//
//  Part of the MiSTer port of r-vax (VAX CPU in Verilog by Anders Magnusson).
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vax_cpuport #(
	parameter AB     = 23,          // longword address bits of the memory
	parameter IDXB   = 10,          // the cache's index bits (at most 10)
	parameter REGACK = 0,
	parameter FASTWR = 1            // writes take the fast path too
) (
	input             clk,
	input             rst,

	// the CPU
	input             stb,
	input             we,
	input      [31:0] adr,
	input      [31:0] wdat,
	input       [1:0] size,
	input             pmem,
	input             probe,
	input             con,
	output            ack,
	output     [31:0] rdat,

	// the chain (the aligner's CPU side)
	output            vc_stb,
	input             vc_ack,
	input      [31:0] vc_rdat,      // zero while vc_stb is low

	input             mapen,
	input      [31:0] mem_ident,
	// the MMU's look-up of adr (mmu.v, F_VA)
	input             xl_fresh,
	input             xl_ok,
	input      [29:0] xl_pa,
	input       [4:0] xl_pfnlo,

	// the cache's fast port
	output   [AB-1:0] f_la,
	output [IDXB+1:0] f_rix,
	output            f_stb,
	output            f_we,
	output     [31:0] f_dat,
	output      [3:0] f_sel,
	output            f_fwd,
	input      [31:0] f_rdat,
	input             f_ack,
	input             f_miss
);

	// the reference: bytes of the longword it covers (as vcache.v)
	wire [1:0] isz   = size[1] ? 2'd2 : size;
	wire [1:0] ioff  = adr[1:0];
	wire [7:0] imask = (isz == 2'd0 ? 8'b0000_0001 :
	                    isz == 2'd1 ? 8'b0000_0011 : 8'b0000_1111) << ioff;
	wire       xlw = !pmem && (|imask[7:4]);
	wire       mapped = mapen && !pmem;
	// the physical address: translated by the MMU's look-up when mapped
	wire [29:0] pa   = mapped ? xl_pa : adr[29:0];
	wire       pamem = (pa[29:25] == 5'd0) && mem_ident[pa[24:20]];
	// the parts that do not need the TB, whether the TB has answered, and
	// whether its answer (or the address itself) is a memory address
	wire       st_ok = !xlw && !probe && !con && ((FASTWR != 0) || !we);
	wire       tb_rd = !mapped || xl_fresh;
	wire       pa_ok = (!mapped || xl_ok) && pamem;
	wire       elig  = st_ok && tb_rd && pa_ok;

	// Justification: holds the routing decision for the rest of the
	// reference (the chain, once started, must finish it)
	reg        fwd;
	reg        ackq;
	wire       slow_now = stb && !fwd && (!st_ok || (tb_rd && !pa_ok));
	always @(posedge clk)
		if (rst || !stb)
			fwd <= 1'b0;
		else if (slow_now || f_miss)
			fwd <= 1'b1;

	assign vc_stb = stb && (fwd || slow_now);
	assign f_stb  = stb && !fwd && elig && !((REGACK != 0) && ackq);
	assign f_fwd  = fwd;
	assign f_la   = pa[AB+1:2];
	// the cache's RAMs are read with the page offset and PFN<4:0> from
	// the TB's combinational copy, before the TB's answer is there
	assign f_rix  = mapped ? {xl_pfnlo, adr[8:2]} : adr[IDXB+3:2];
	assign f_we   = we;
	assign f_sel  = pmem ? 4'b1111 : imask[3:0];
	assign f_dat  = pmem ? wdat : (wdat << {ioff, 3'b000});

	// the bytes of the reference at the bottom, zero above its size (pmem:
	// aligned longwords)
	wire [31:0] f_keep = { {16{isz == 2'd2}}, {8{isz != 2'd0}}, 8'hFF };
	wire [31:0] f_rd = pmem ? f_rdat : ((f_rdat >> {ioff, 3'b000}) & f_keep);

	generate if (REGACK != 0) begin : g_reg
		// Justification: the registered answer (timing fallback)
		reg [31:0] rq;
		always @(posedge clk) begin
			ackq <= f_ack && !rst;
			rq   <= f_rd;
		end
		assign ack  = vc_ack | (stb & ackq);
		assign rdat = vc_rdat | (ackq ? rq : 32'd0);
	end else begin : g_comb
		always @(posedge clk) ackq <= 1'b0;
		assign ack  = vc_ack | f_ack;
		assign rdat = vc_rdat | (f_ack ? f_rd : 32'd0);
	end endgenerate

endmodule

`default_nettype wire
