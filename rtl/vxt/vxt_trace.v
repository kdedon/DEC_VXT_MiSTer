//============================================================================
//  vxt_trace.v - CPU instruction trace: a ring of the last DEPTH events,
//  readable by the console ROM (EXAMINE /P /L) at 200F0000.
//
//  Events, one entry each (four longwords):
//    instruction  an instruction is decoded: its PC and PSL at the start
//    exception    an exception or interrupt is dispatched (the SCB vector
//                 read): PC and PSL to be saved, the SCB offset
//    halt         the CPU enters the halt state: PC, PSL, halt code
//    mcheck       an exception through SCB 04
//  Entry: +0 PC, +4 PSL, +8 tag, +C instruction count at the event.
//  Tag <31:28> type (1 instruction, 2 exception, 3 halt, 4 machine
//  check), <15:0> { FD prefix, opcode }, the SCB offset or the halt code.
//
//  Window (64 KB; longword n at 200F0000 + 4n):
//    +0  control and status (read):
//          <0> frozen, <1> ring wrapped, <8> freeze on halt, <9> freeze
//          on machine check, <10> freeze on the trigger vector, <11>
//          freeze on the trigger PC, <12> the vector trigger only at
//          IPL > 0, <23:16> log2 DEPTH, <31:24> 54 ('T')
//        write: <0> frozen (0 re-arms, 1 freezes), <2> 1 empties the ring
//        and zeroes the count, <8>-<12> as read
//    +4  write index (the next entry written); write: trigger vector,
//        an SCB offset
//    +8  instruction count (counts while enabled); write: trigger PC
//    +C  entries held
//    +10 the entries, oldest first: entry i at +10 + 16i; past the
//        entries held reads 0
//  A halt with a code other than 3 (reset) freezes the ring when <8> is
//  set (the default); so does a machine check with <9>. Frozen survives
//  the CPU reset; nothing is recorded while frozen, the count still runs.
//  With <10>, an exception through the trigger vector (with <12>, taken
//  at a nonzero IPL in the saved PSL) freezes the ring; with <11>, an
//  instruction decoded at the trigger PC does. The triggering event is
//  the last entry.
//  With en low nothing is recorded and the window reads 0.
//
//  The SCB base is taken from the CPU's IPR writes; the vector read is
//  the first physical read while the exception microcode runs.
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_trace #(
	parameter AW = 10                 // log2 of the entries
) (
	input  wire        clk,
	input  wire        en,

	// bus (window 200F0000)
	input  wire        sel,
	input  wire        wr,
	input  wire [15:2] addr,
	input  wire  [3:0] be,
	input  wire [31:0] wdata,
	output reg  [31:0] rdata,
	output reg         ack,

	// CPU
	input  wire        istart,
	input  wire        halt,
	input  wire        intr,
	input  wire [31:0] oldpc,
	input  wire [31:0] oldpsl,
	input  wire [31:0] pc,
	input  wire [31:0] psl,
	input  wire  [8:0] op,
	input  wire  [7:0] haltcode,
	input  wire        cpu_stb,
	input  wire        cpu_we,
	input  wire        cpu_pmem,
	input  wire [31:0] cpu_adr,
	input  wire        ipr_we,
	input  wire  [6:0] ipr_adr,
	input  wire [31:0] ipr_dat
);

	localparam [3:0] T_INSN = 4'd1, T_EXC = 4'd2, T_HALT = 4'd3,
	    T_MCHK = 4'd4;
	localparam [6:0] IPR_SCBB = 7'h11;
	localparam [7:0] HALT_RESET = 8'd3;
	localparam DEPTH = 1 << AW;

	// ------------------------------------------------------ CPU events
	reg  [31:0] scbb;
	reg         halt_q, vec_seen;
	initial begin scbb = 32'd0; halt_q = 1'b1; vec_seen = 1'b0; end

	always @(posedge clk)
		if (ipr_we && ipr_adr == IPR_SCBB)
			scbb <= ipr_dat;

	wire [31:0] vec_off = cpu_adr - scbb;
	wire        vf = intr && !vec_seen && cpu_stb && cpu_pmem && !cpu_we &&
	    vec_off < 32'h400;
	always @(posedge clk) begin
		halt_q <= halt;
		vec_seen <= intr && (vec_seen || vf);
	end

	// stage 1: the event
	reg          e_v, e_fz;
	reg  [127:0] e_dat;
	reg   [31:0] count;
	reg          frozen, wrapped, fz_halt, fz_mchk, fz_vec, fz_pc, fz_ipl;
	reg    [9:0] trig_vec;
	reg   [31:0] trig_pc;
	reg [AW-1:0] wp;
	initial begin
		e_v = 1'b0; e_fz = 1'b0; count = 32'd0;
		frozen = 1'b0; wrapped = 1'b0; fz_halt = 1'b1; fz_mchk = 1'b0;
		fz_vec = 1'b0; fz_pc = 1'b0; fz_ipl = 1'b0;
		trig_vec = 10'd0; trig_pc = 32'd0;
		wp = {AW{1'b0}};
	end

	wire csr_wr = sel && wr && !ack && addr[15:2] == 14'd0 && be[0];
	wire clr    = csr_wr && wdata[2];
	wire tv_wr  = sel && wr && !ack && addr[15:2] == 14'd1 && be[0];
	wire tp_wr  = sel && wr && !ack && addr[15:2] == 14'd2 && &be;

	always @(posedge clk) begin
		if (tv_wr) trig_vec <= wdata[9:0];
		if (tp_wr) trig_pc <= wdata;
	end

	wire vec_trig = fz_vec && vec_off[9:0] == trig_vec &&
	    (!fz_ipl || psl[20:16] != 5'd0);
	wire pc_trig  = fz_pc && oldpc == trig_pc;

	always @(posedge clk) begin
		e_v <= 1'b0;
		e_fz <= 1'b0;
		if (halt && !halt_q) begin
			e_v <= 1'b1;
			e_fz <= fz_halt && haltcode != HALT_RESET;
			e_dat <= { count, T_HALT, 20'd0, haltcode, psl, pc };
		end else if (vf) begin
			e_v <= 1'b1;
			e_fz <= (fz_mchk && vec_off[15:0] == 16'h0004) || vec_trig;
			e_dat <= { count, (vec_off[15:0] == 16'h0004) ? T_MCHK : T_EXC,
			    12'd0, vec_off[15:0], psl, pc };
		end else if (istart) begin
			e_v <= 1'b1;
			e_fz <= pc_trig;
			e_dat <= { count, T_INSN, 19'd0, op, oldpsl, oldpc };
		end
	end

	always @(posedge clk)
		if (clr)
			count <= 32'd0;
		else if (istart && en)
			count <= count + 32'd1;

	// stage 2: into the ring
	(* ramstyle = "M10K, no_rw_check" *) reg [127:0] ring [0:DEPTH-1];
	wire rec = e_v && en && !frozen;

`ifdef VERILATOR
	integer n;
	initial for (n = 0; n < DEPTH; n = n + 1) ring[n] = 128'd0;
`endif

	always @(posedge clk) begin
		if (rec)
			ring[wp] <= e_dat;
	end

	always @(posedge clk) begin
		if (clr) begin
			wp <= {AW{1'b0}};
			wrapped <= 1'b0;
		end else if (rec) begin
			wp <= wp + 1'b1;
			if (&wp) wrapped <= 1'b1;
		end
		if (csr_wr) begin
			frozen <= wdata[0];
			fz_halt <= wdata[8];
			fz_mchk <= wdata[9];
			fz_vec <= wdata[10];
			fz_pc <= wdata[11];
			fz_ipl <= wdata[12];
		end else if (rec && e_fz)
			frozen <= 1'b1;
	end

	// ------------------------------------------------------------ reads
	// a clock after the select: the ring's registered read
	wire   [AW:0] held = wrapped ? DEPTH[AW:0] : { 1'b0, wp };
	wire   [11:0] ent = addr[15:4] - 12'd1;      // entry, oldest first
	wire [AW-1:0] ridx = (wrapped ? wp : {AW{1'b0}}) + ent[AW-1:0];
	wire          ent_ok = addr[15:4] != 12'd0 && { 1'b0, ent } < { {(12-AW){1'b0}}, held };

	reg  [127:0] rq;
	reg   [31:0] hdr;
	reg          r_hdr, r_ok;
	reg    [1:0] r_w;
	initial ack = 1'b0;

	always @(posedge clk)
		rq <= ring[ridx];

	always @(posedge clk) begin
		ack <= sel && !ack;
		r_hdr <= addr[15:4] == 12'd0;
		r_ok <= ent_ok;
		r_w <= addr[3:2];
		case (addr[3:2])
		2'd0:    hdr <= { 8'h54, 8'd0 | AW[7:0], 3'd0, fz_ipl, fz_pc, fz_vec,
			      fz_mchk, fz_halt,
			      6'd0, wrapped, frozen };
		2'd1:    hdr <= { {(32-AW){1'b0}}, wp };
		2'd2:    hdr <= count;
		default: hdr <= { {(31-AW){1'b0}}, held };
		endcase
	end

	always @* begin
		rdata = 32'd0;
		if (ack && en) begin
			if (r_hdr)
				rdata = hdr;
			else if (r_ok)
				rdata = rq[32*r_w +: 32];
		end
	end

endmodule

`default_nettype wire
