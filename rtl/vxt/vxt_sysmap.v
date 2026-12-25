//============================================================================
//  vxt_sysmap.v - VXT 2000 physical address map and the simple system
//  registers.
//
//  The CPU side is the MMU's physical bus (stb, we, adr, wdat, sel; rdat,
//  ack, io_err for a reference nothing answers: machine check). Each
//  reference goes to one region:
//
//    00000000  RAM, MEMMB megabytes                  m_* (memory port)
//    20008000  SGEC CSRs (16 longwords)              sel_sgec
//    20020000  memory option (SIMM) register         here
//    20040000  ROM, 256 KB (SIE at 20040004)         rom_* (ROM port)
//    20080000  KA48 parity control (PARCTL at 14)    here
//    20090000  NVR, MK48Z18 8 KB, a byte a longword  here (M10K)
//    200A0000  SC26C94 quad UART (64 longwords)      sel_qsc
//    200B0000  mfb video timing, 21 nibbles; ID at   here
//              200B0190 (64 KB window)
//    200B0080  mfb cursor and RAMDAC (to 200B01BF,   sel_mfb
//              except the ID)
//    200C0000  configuration register (read only;    here
//              200C0010 reads 0)
//    200C1000  diagnostic LEDs (active low)          here
//    200C2000  parallel port, two byte registers     here
//    200C3000
//    200C4000  Ethernet address ROM, 32 bytes        here
//    200C5000  status register (read only)           here
//    200C6000  I/O reset latch: io_rst pulses when   here
//              a write takes it from nonzero to 0
//    200C7000  Ethernet port select latch            here
//    200F0000  instruction trace (64 KB)           sel_trc
//    20150000  cache diagnostic tags, 128 at         here (M10K)
//              stride 8, of the selected bank
//    20150400  cache diagnostic data, 1 KB of the    here (M10K)
//              selected bank
//    20150800  cache bank mask (8 banks; the lowest  here
//              set bit selects the bank), read and
//              written back
//    20200000  KA48 cache invalidate filter, 16 KB   here (writes ignored)
//    21000000  mono framebuffer, 512 KB (256 KB      x21_* (memory port)
//              when config <3> is 0), aliased through
//              21FFFFFF: the ROM's screen clear
//              writes width x height bytes
//    38000000  framebuffer, 4 MB                     fb_* (memory port)
//    39300000  SPX engine registers (64 KB)          here (stub)
//    39B00000  SPX video registers (64 KB)           here (stub)
//    39B10000  Bt459 RAMDAC (64 KB)                  sel_bt459
//    39BC0000  monitor resolution code <19:17>       here
//
//  The SPX stub ignores writes and reads zero, except the major version
//  (39302100<31:28>) and the done value of the 39B00014 poll. With no
//  SPX (cfg_nospx) the framebuffer window is part of the stub.
//
//  Peripherals (sel_*) share pio_wr, pio_addr, pio_be and pio_wdata and
//  answer with their rdata and a one-clock ack, which may be combinational.
//  A select stays up from the start of the reference until its ack, then
//  drops until the CPU's strobe has ended, so each reference reaches a
//  device once.
//
//  Interrupts: every device requests through here; io_ipl is the highest
//  level requested (<4> set), io_vec the SCB vector for it (the QSC's IVR
//  times 4, or the SGEC's CSR0<IV>), and io_iack from the CPU goes to the
//  device chosen.
//
//  The Ethernet address ROM layout is not documented for the VXT: it
//  holds the DEC station address format (address, checksum, the address
//  reversed, a copy, the test pattern). The MK48Z18 has no clock.
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_sysmap #(
	parameter        MEMMB = 16,               // RAM, megabytes
	parameter [31:0] SIE   = 32'h08000000,     // system type 08: VXT 2000
	parameter        SIE_HERE = 1              // 0: the ROM image holds the SIE
) (
	input  wire        clk,
	input  wire        reset,
	input  wire [47:0] niaddr,                 // Ethernet station address

	// CPU side: the physical bus
	input  wire        stb,
	input  wire        we,
	input  wire [31:0] adr,
	input  wire [31:0] wdat,
	input  wire  [3:0] sel,
	output reg  [31:0] rdat,
	output reg         ack,
	output wire        io_err,

	// RAM
	output wire        m_stb,
	output wire        m_we,
	output wire [31:0] m_adr,
	output wire [31:0] m_wdat,
	output wire  [3:0] m_sel,
	input  wire [31:0] m_rdat,
	input  wire        m_ack,

	// ROM (read only; the SIE longword is supplied here)
	output wire        rom_stb,
	output wire [17:2] rom_adr,
	input  wire [31:0] rom_rdat,
	input  wire        rom_ack,

	// framebuffer memory
	output wire        fb_stb,
	output wire        fb_we,
	output wire [21:2] fb_adr,
	output wire [31:0] fb_wdat,
	output wire  [3:0] fb_sel,
	input  wire [31:0] fb_rdat,
	input  wire        fb_ack,

	// display work area memory
	output wire        x21_stb,
	output wire        x21_we,
	output wire [18:2] x21_adr,
	output wire [31:0] x21_wdat,
	output wire  [3:0] x21_sel,
	input  wire [31:0] x21_rdat,
	input  wire        x21_ack,

	// peripherals
	output wire        pio_wr,
	output wire [15:2] pio_addr,
	output wire  [3:0] pio_be,
	output wire [31:0] pio_wdata,
	output wire        sel_sgec,
	input  wire [31:0] sgec_rdata,
	input  wire        sgec_ack,
	output wire        sel_qsc,
	input  wire [31:0] qsc_rdata,
	input  wire        qsc_ack,
	output wire        sel_bt459,
	input  wire [31:0] bt459_rdata,
	input  wire        bt459_ack,
	output wire        sel_mfb,
	input  wire [31:0] mfb_rdata,
	input  wire        mfb_ack,
	output wire        sel_trc,
	input  wire [31:0] trc_rdata,
	input  wire        trc_ack,

	// interrupts
	input  wire        qsc_irq,
	input  wire  [7:0] qsc_ivec,       // IVR: SCB vector / 4
	output wire        qsc_iack,
	input  wire        sgec_irq,
	input  wire [15:0] sgec_ivec,      // CSR0<IV>
	input  wire  [1:0] sgec_ipl,       // 0..3: IPL 14..17
	output wire        sgec_iack,
	output wire  [4:0] io_ipl,
	output wire [15:0] io_vec,
	input  wire        io_iack,
	input  wire        io_ihold,       // CPU: level taken, keep the device

	// system registers
	input  wire        cfg_nospx,      // configuration <7>: no SPX (mfb)
	input  wire  [1:0] cfg_b65,        // configuration <6:5>
	input  wire        cfg_b4,         // configuration <4>: skip memory sizing
	input  wire        cfg_b3,         // configuration <3>: memory option board
	input  wire        cfg_test,       // configuration <2>: full self-test
	input  wire        cfg_gfx,        // configuration <1>: graphics console
	input  wire        cfg_b0,         // configuration <0>: 2 MB base memory
	input  wire  [5:0] simm_cfg,       // 20020000<5:0>: SIMM slots 2..0, 2 bits
	                                   // each: 3 empty, 0 4 MB, 1 or 2 2 MB
	output reg         io_rst,         // one clock: 200C6000 written to 0
	output reg   [7:0] eth_port,       // 200C7000 last write
	output wire [15:0] leds,           // 1 = lit
	input  wire  [7:0] par2_in,        // 200C2000 read
	input  wire  [7:0] par3_in,        // 200C3000 read
	output reg   [7:0] par2_out,       // 200C2000 last write
	output reg   [7:0] par3_out,       // 200C3000 last write
	input  wire  [7:0] stat_in,        // 200C5000 read

	// video
	output wire [83:0] mfb_tim,        // mfb register n in <4n+3:4n>
	input  wire  [3:0] mfb_id,         // 200B0190<3:0>, monitor ID
	input  wire  [3:0] spx_major,      // 39302100<31:28>
	input  wire  [2:0] res_code,       // 39BC0000<19:17>

	// NVR, second port (the HPS: save and restore)
	input  wire [12:0] nv_addr,
	input  wire        nv_we,
	input  wire  [7:0] nv_din,
	output reg   [7:0] nv_dout,
	output wire        nv_cpu_wr       // a CPU write to the NVR
);

	// ------------------------------------------------------------ decode
	wire [29:0] a = adr[29:0];

	localparam [3:0] R_NONE = 4'd0, R_RAM = 4'd1, R_ROM = 4'd2,
	    R_SGEC = 4'd3, R_QSC = 4'd4, R_BT = 4'd6,
	    R_FB = 4'd7, R_NVR = 4'd8, R_REG = 4'd9,
	    R_X21 = 4'd10, R_CDG = 4'd11, R_MFB = 4'd12, R_TRC = 4'd13;

	reg [3:0] rgn;
	always @* begin
		rgn = R_NONE;
		if ({ 2'b00, a } < MEMMB * 32'h100000)
			rgn = R_RAM;
		else if (a[29:6] == 24'h800200)                // 20008000
			rgn = R_SGEC;
		else if (a[29:2] == 28'h8008000)               // 20020000
			rgn = R_REG;
		else if (a[29:18] == 12'h801)                  // 20040000
			rgn = R_ROM;
		else if (a[29:6] == 24'h802000)                // 20080000
			rgn = R_REG;
		else if (a[29:15] == 15'h4012)                 // 20090000
			rgn = R_NVR;
		else if (a[29:8] == 22'h200A00)                // 200A0000
			rgn = R_QSC;
		else if (a[29:9] == 21'h100580 && a[8:7] != 2'd0 &&
		    a[8:6] != 3'd7 && a[8:2] != 7'h64)        // 200B0080-01BF
			rgn = R_MFB;
		else if (a[29:16] == 14'h200B)                 // 200B0000
			rgn = R_REG;
		else if ((a[29:15] == 15'h4018 && a[14:12] != 3'd4) ||
		    a[29:7] == 23'h401880)                     // 200C0000-7000
			rgn = R_REG;
		else if (a[29:16] == 14'h200F)                 // 200F0000
			rgn = R_TRC;
		else if (a[29:11] == 19'h402A0)                // 20150000-07FF
			rgn = R_CDG;
		else if (a[29:9] == 21'h100A84)                // 20150800
			rgn = R_REG;
		else if (a[29:14] == 16'h8080)                 // 20200000
			rgn = R_REG;
		else if (a[29:24] == 6'h21)                    // 21000000
			rgn = R_X21;
		else if (a[29:22] == 8'hE0)                    // 38000000
			rgn = cfg_nospx ? R_REG : R_FB;
		else if (a[29:16] == 14'h3930 || a[29:16] == 14'h39B0 ||
		    a[29:16] == 14'h39BC)                      // SPX
			rgn = R_REG;
		else if (a[29:16] == 14'h39B1)                 // 39B10000
			rgn = R_BT;
	end

	// ------------------------------------------------- reference control
	// IDLE: a new reference selects its region; BUSY: waiting for the
	// answer; DONE: answered, the strobe has not ended yet.
	localparam [1:0] S_IDLE = 2'd0, S_BUSY = 2'd1, S_DONE = 2'd2;
	reg  [1:0] st;
	wire       live = stb && (st == S_IDLE || st == S_BUSY);

	// the internal registers and the NVR answer a clock after the select
	reg        reg_ack, nvr_ack, cdg_ack;
	reg [31:0] reg_rdat;

	wire       sie = SIE_HERE && rgn == R_ROM && a[17:2] == 16'd1;

	reg        r_ack;
	reg [31:0] r_dat;
	always @* begin
		case (rgn)
		R_RAM:  begin r_ack = m_ack;    r_dat = m_rdat;      end
		R_ROM:  begin r_ack = (sie || we) ? reg_ack : rom_ack;
			      r_dat = sie ? SIE : rom_rdat;      end
		R_SGEC: begin r_ack = sgec_ack;  r_dat = sgec_rdata;  end
		R_QSC:  begin r_ack = qsc_ack;   r_dat = qsc_rdata;   end
		R_BT:   begin r_ack = bt459_ack; r_dat = bt459_rdata; end
		R_MFB:  begin r_ack = mfb_ack;   r_dat = mfb_rdata;   end
		R_TRC:  begin r_ack = trc_ack;   r_dat = trc_rdata;   end
		R_FB:   begin r_ack = fb_ack;    r_dat = fb_rdat;     end
		R_X21:  begin r_ack = x21_ack;   r_dat = x21_rdat;    end
		R_NVR:  begin r_ack = nvr_ack;   r_dat = { 24'd0, nv_q }; end
		R_REG:  begin r_ack = reg_ack;   r_dat = reg_rdat;    end
		R_CDG:  begin r_ack = cdg_ack;   r_dat = a[10] ? cd_dq : cd_tq; end
		default: begin r_ack = 1'b0;     r_dat = 32'd0;       end
		endcase
	end

	always @* begin
		ack = live && r_ack;
		rdat = (live && r_ack && !we) ? r_dat : 32'd0;
	end
	assign io_err = live && rgn == R_NONE;

	// any answer still up from the last reference (memories may hold
	// theirs a clock after the strobe)
	wire raw_ack = m_ack | rom_ack | fb_ack | x21_ack | sgec_ack |
	    qsc_ack | bt459_ack | mfb_ack | trc_ack | reg_ack | nvr_ack | cdg_ack;

	initial st = S_IDLE;
	always @(posedge clk)
		if (reset)
			st <= S_IDLE;
		else case (st)
		S_IDLE: if (stb && rgn != R_NONE) st <= r_ack ? S_DONE : S_BUSY;
		S_BUSY: if (!stb) st <= S_IDLE;
			else if (r_ack) st <= S_DONE;
		default: if (!stb && !raw_ack) st <= S_IDLE;
		endcase

	assign m_stb   = live && rgn == R_RAM;
	assign m_we    = we;
	assign m_adr   = { 2'b00, a };
	assign m_wdat  = wdat;
	assign m_sel   = sel;

	assign rom_stb = live && rgn == R_ROM && !sie && !we;
	assign rom_adr = a[17:2];

	assign fb_stb  = live && rgn == R_FB;
	assign fb_we   = we;
	assign fb_adr  = a[21:2];
	assign fb_wdat = wdat;
	assign fb_sel  = sel;

	assign x21_stb  = live && rgn == R_X21;
	assign x21_we   = we;
	assign x21_adr  = { a[18] & cfg_b3, a[17:2] };
	assign x21_wdat = wdat;
	assign x21_sel  = sel;

	assign pio_wr    = we;
	assign pio_addr  = a[15:2];
	assign pio_be    = sel;
	assign pio_wdata = wdat;
	assign sel_sgec  = live && rgn == R_SGEC;
	assign sel_qsc   = live && rgn == R_QSC;
	assign sel_bt459 = live && rgn == R_BT;
	assign sel_mfb   = live && rgn == R_MFB;
	assign sel_trc   = live && rgn == R_TRC;

	// ------------------------------------------------ system registers
	// a ROM write (the SIE longword included) is acknowledged and ignored
	wire rom_wr = live && rgn == R_ROM && we;
	wire reg_sel = (live && (rgn == R_REG || (rgn == R_ROM && sie))) ||
	    rom_wr;

	// Ethernet address ROM: bytes 0-5 the address, 6-7 the checksum,
	// 8-15 bytes 7-0 reversed, 16-23 bytes 0-7 again, 24-31 FF 00 55 AA
	// FF 00 55 AA (the DEC station address ROM format)
	function [15:0] ni_cksum(input [47:0] na);
		reg [17:0] k;
		integer i;
		begin
			k = 18'd0;
			for (i = 0; i < 3; i = i + 1) begin
				k = k << 1;
				if (k > 18'h0FFFF) k = k - 18'h0FFFF;
				k = k + { 2'b00, na[47 - 16*i -: 8], na[39 - 16*i -: 8] };
				if (k > 18'h0FFFF) k = k - 18'h0FFFF;
			end
			if (k == 18'h0FFFF) k = 18'd0;
			ni_cksum = k[15:0];
		end
	endfunction
	reg  [63:0] ni_lo;                             // bytes 0..7, 0 first
	always @(posedge clk)
		ni_lo <= { niaddr, ni_cksum(niaddr) };
	function [7:0] ni_byte(input [4:0] i);
		begin
			case (i[4:3])
			2'd0, 2'd2: ni_byte = ni_lo[63 - 8*i[2:0] -: 8];
			2'd1:       ni_byte = ni_lo[7 + 8*i[2:0] -: 8];
			default:    ni_byte = i[1] ? (i[0] ? 8'hAA : 8'h55) :
				            (i[0] ? 8'h00 : 8'hFF);
			endcase
		end
	endfunction

	reg [31:0] parctl, r150;
	reg  [7:0] rst_q;
	reg [15:0] led_q;
	reg  [3:0] mfb [0:20];
	assign leds = ~led_q;

	genvar g;
	generate for (g = 0; g < 21; g = g + 1) begin : g_mfb
		assign mfb_tim[4*g +: 4] = mfb[g];
	end endgenerate

	wire [7:0] cfg_q = { cfg_nospx, cfg_b65, cfg_b4, cfg_b3, cfg_test, cfg_gfx,
	    cfg_b0 };
	wire       mfb_reg = a[15:7] == 9'd0 && a[6:2] <= 5'd20;

	initial begin
		parctl = 32'd0;
		r150 = 32'd0;
		led_q = 16'hFFFF;
		par2_out = 8'd0;
		par3_out = 8'd0;
		rst_q = 8'hFF;
		eth_port = 8'd0;
		io_rst = 1'b0;
		reg_ack = 1'b0;
		nvr_ack = 1'b0;
	end

	integer m;
	always @(posedge clk) begin
		reg_ack <= 1'b0;
		reg_rdat <= 32'd0;
		io_rst <= 1'b0;
		if (reset) begin
			rst_q <= 8'hFF;
			eth_port <= 8'd0;
			parctl <= 32'd0;
			r150 <= 32'd0;
			led_q <= 16'hFFFF;
			par2_out <= 8'd0;
			par3_out <= 8'd0;
			for (m = 0; m < 21; m = m + 1)
				mfb[m] <= 4'd0;
		end else if (reg_sel && !reg_ack) begin
			reg_ack <= 1'b1;
			if (rgn == R_ROM)
				reg_rdat <= SIE;
			else if (a[29:6] == 24'h802000) begin   // 20080000
				if (a[5:2] == 4'h5) begin
					reg_rdat <= parctl;
					if (we) begin
						if (sel[0]) parctl[7:0]   <= wdat[7:0];
						if (sel[1]) parctl[15:8]  <= wdat[15:8];
						if (sel[2]) parctl[23:16] <= wdat[23:16];
						if (sel[3]) parctl[31:24] <= wdat[31:24];
					end
				end
			end else if (a[29:16] == 14'h200B) begin // mfb timing
				if (mfb_reg) begin
					reg_rdat <= { 28'd0, mfb[a[6:2]] };
					if (we && sel[0]) mfb[a[6:2]] <= wdat[3:0];
				end else if (a[15:2] == 14'h64)
					reg_rdat <= { 28'd0, mfb_id };
			end else if (a[29:2] == 28'h8008000)     // SIMMs
				reg_rdat <= { 26'd0, simm_cfg };
			else if (a[29:12] == 18'h200C0) begin    // configuration
				if (a[11:2] != 10'd4)
					reg_rdat <= { 24'd0, cfg_q };
			end
			else if (a[29:12] == 18'h200C1) begin    // LEDs
				reg_rdat <= { 16'd0, led_q };
				if (we) begin
					if (sel[0]) led_q[7:0]  <= wdat[7:0];
					if (sel[1]) led_q[15:8] <= wdat[15:8];
				end
			end else if (a[29:12] == 18'h200C2) begin
				reg_rdat <= { 24'd0, par2_in };
				if (we && sel[0]) par2_out <= wdat[7:0];
			end else if (a[29:12] == 18'h200C3) begin
				reg_rdat <= { 24'd0, par3_in };
				if (we && sel[0]) par3_out <= wdat[7:0];
			end else if (a[29:12] == 18'h200C5)      // status
				reg_rdat <= { 24'd0, stat_in };
			else if (a[29:12] == 18'h200C6) begin    // I/O reset
				reg_rdat <= { 24'd0, rst_q };
				if (we && sel[0]) begin
					rst_q <= wdat[7:0];
					io_rst <= wdat[7:0] == 8'd0 && rst_q != 8'd0;
				end
			end else if (a[29:12] == 18'h200C7) begin // Ethernet port
				reg_rdat <= { 24'd0, eth_port };
				if (we && sel[0]) eth_port <= wdat[7:0];
			end
			else if (a[29:7] == 23'h401880)          // Ethernet address
				reg_rdat <= { 24'd0, ni_byte(a[6:2]) };
			else if (a[29:9] == 21'h100A84) begin    // 20150800
				reg_rdat <= r150;
				if (we) begin
					if (sel[0]) r150[7:0]   <= wdat[7:0];
					if (sel[1]) r150[15:8]  <= wdat[15:8];
					if (sel[2]) r150[23:16] <= wdat[23:16];
					if (sel[3]) r150[31:24] <= wdat[31:24];
				end
			end else if (a[29:2] == 28'hE4C0840)     // 39302100
				reg_rdat <= { spx_major, 28'd0 };
			else if (a[29:2] == 28'hE6C0005)         // 39B00014
				reg_rdat <= 32'h00888810;
			else if (a[29:16] == 14'h39BC)           // resolution
				reg_rdat <= { 12'd0, res_code, 17'd0 };
			// 20200000 and the rest of the SPX windows read as zero
		end
	end

	// ---------------------------------------------------------- NVR
	// 8 KB, one byte in <7:0> of each longword; a true dual-port M10K,
	// port B for the HPS
	(* ramstyle = "M10K, no_rw_check" *) reg [7:0] nvr [0:8191];
	reg  [7:0] nv_q;
	wire       nvr_sel = live && rgn == R_NVR && !nvr_ack;
	wire [12:0] nvr_a = a[14:2];

	// Power-up contents: the ROM's own defaults (R:A138), as a battery-backed
	// part would hold them. A blank NVR fails the self-test with code 4
	// (byte 0x0D not 0x55), "bad battery".
	initial begin : nvr_init
`ifdef VERILATOR
		integer n;
		for (n = 0; n < 8192; n = n + 1) nvr[n] = 8'h00;
`endif
		nvr[13'h07] = 8'h77;
		nvr[13'h08] = 8'h02;
		nvr[13'h0D] = 8'h55;    // NVR valid
		nvr[13'h0E] = 8'h62;
		nvr[13'h1E] = 8'hFF;
		nvr[13'h23] = 8'h55;    // signature
		nvr[13'h24] = 8'hAA;
		nvr[13'h25] = 8'h33;
		nvr[13'h26] = 8'h0F;
		nvr[13'h30] = 8'h86;
	end

	assign nv_cpu_wr = nvr_sel && we && sel[0];

	always @(posedge clk) begin
		if (nv_cpu_wr)
			nvr[nvr_a] <= wdat[7:0];
		nv_q <= nvr[nvr_a];
	end
	always @(posedge clk)
		nvr_ack <= nvr_sel && !reset;

	always @(posedge clk) begin
		if (nv_we)
			nvr[nv_addr] <= nv_din;
		nv_dout <= nvr[nv_addr];
	end

	// ------------------------------------------- cache diagnostic space
	// 8 banks of 1 KB data and 128 tags, plain RAM: the ROM's CACHE test
	// reads back what it writes
	(* ramstyle = "M10K" *) reg [31:0] cd_data [0:2047];
	(* ramstyle = "M10K" *) reg [31:0] cd_tag [0:1023];
	reg  [31:0] cd_dq, cd_tq;
	wire        cdg_sel = live && rgn == R_CDG && !cdg_ack;
	wire  [2:0] cd_bank = r150[0] ? 3'd0 : r150[1] ? 3'd1 : r150[2] ? 3'd2 :
	    r150[3] ? 3'd3 : r150[4] ? 3'd4 : r150[5] ? 3'd5 : r150[6] ? 3'd6 :
	    r150[7] ? 3'd7 : 3'd0;
	wire [10:0] cd_da = { cd_bank, a[9:2] };
	wire  [9:0] cd_ta = { cd_bank, a[9:3] };
	wire        cd_dwe = cdg_sel && we && a[10];
	wire        cd_twe = cdg_sel && we && !a[10];

	always @(posedge clk) begin
		if (cd_dwe && sel[0]) cd_data[cd_da][7:0]   <= wdat[7:0];
		if (cd_dwe && sel[1]) cd_data[cd_da][15:8]  <= wdat[15:8];
		if (cd_dwe && sel[2]) cd_data[cd_da][23:16] <= wdat[23:16];
		if (cd_dwe && sel[3]) cd_data[cd_da][31:24] <= wdat[31:24];
		cd_dq <= cd_data[cd_da];
	end
	always @(posedge clk) begin
		if (cd_twe && sel[0]) cd_tag[cd_ta][7:0]   <= wdat[7:0];
		if (cd_twe && sel[1]) cd_tag[cd_ta][15:8]  <= wdat[15:8];
		if (cd_twe && sel[2]) cd_tag[cd_ta][23:16] <= wdat[23:16];
		if (cd_twe && sel[3]) cd_tag[cd_ta][31:24] <= wdat[31:24];
		cd_tq <= cd_tag[cd_ta];
	end
	initial cdg_ack = 1'b0;
	always @(posedge clk)
		cdg_ack <= cdg_sel && !reset;

	// ---------------------------------------------------- interrupts
	// The highest level wins; at the same level the QSC goes first. The
	// device chosen is held from when the CPU takes the level to the
	// acknowledge. The CPU registers io_ipl before choosing, so the choice
	// kept is the one a clock older, made with the level it took.
	wire [4:0] sgec_lvl = { 3'b101, sgec_ipl } ;   // 14..17
	wire       pick_now = sgec_irq && (!qsc_irq || sgec_ipl != 2'd0);
	reg        pick_d = 1'b0, pick_q = 1'b0;
	always @(posedge clk) begin
		pick_d <= pick_now;
		if (!io_ihold)
			pick_q <= pick_d;
	end
	wire       pick_sgec = io_ihold ? pick_q : pick_now;
	assign io_ipl  = pick_now ? sgec_lvl : qsc_irq ? 5'h14 : 5'h00;
	assign io_vec  = pick_sgec ? sgec_ivec : { 6'd0, qsc_ivec, 2'b00 };
	assign qsc_iack  = io_iack && !pick_sgec;
	assign sgec_iack = io_iack && pick_sgec;

endmodule

`default_nettype wire
