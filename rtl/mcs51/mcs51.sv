// MCS-51 CPU (8031/8051, and 8032/8052 with HAS_T2 and 256 B IRAM).
//
// Machine-cycle model.  osc_ce is the oscillator clock (one pulse per XTAL
// period); 12 of them make a machine cycle (MC), numbered phase 0..11
// (S1P1..S6P2).  Every instruction takes its documented 1, 2 or 4 MCs; the
// next instruction starts exactly that many MCs later.  Inside an
// instruction all register, RAM, SFR and bus effects happen at S6 of its
// last MC (phase 10), done by a short sequencer on clk; the next opcode is
// then fetched, so a code-bank switch by a MOVX write applies to the very
// next opcode.  Timers count at S3P1, pins and interrupt flags are sampled
// at S5P2 (phase 9).
//
// Interrupts (Intel MCS-51 user's manual): flags sampled at S5P2 of each MC
// are polled in the following MC; a hardware LCALL (2 MCs) replaces the next
// instruction when the polling MC is the last MC of the instruction in
// progress, no interrupt of equal or higher level is in service, and the
// instruction in progress is not RETI or a write to IE or IP.  Two priority
// levels (IP), natural order IE0, TF0, IE1, TF1, RI|TI, TF2|EXF2 within a
// level.  RETI clears the highest in-service level.  Vectoring clears TF0,
// TF1 and edge-triggered IE0/IE1.  PCON.IDL stops execution until an
// enabled interrupt.
//
// Memory buses use req/ack: an address is held with req until ack, data
// arrives with ack.  The sequencer needs about 25 clk per instruction, so
// clk must be at least ~3x faster than osc_ce.  A slow memory (cache miss)
// may take longer: if the sequencer has not finished by S5P2 of the next
// MC, the oscillator is held there (timers, UART and phases stop) until it
// has, so instruction timing in oscillator periods never changes.
`default_nettype none

module mcs51 #(
	parameter int IRAM_AW = 7,
	parameter bit HAS_T2  = 1'b0,
	parameter bit XCH_PORT_LATCH = 1'b0,  // XCH A,Pn reads the port latch, as read-modify-write
	parameter bit NMOS_PCON = 1'b0,       // PCON has SMOD only (8031/8051): no idle or power-down
	parameter bit PIN_S5P1 = 1'b0         // P1/P3 pin reads see the pins sampled at S5P1, before the timers' S5P2 sample
) (
	input  logic        clk,
	input  logic        ce,           // registers step only when ce is high
	input  logic        rst_n,
	input  logic        osc_ce,   // must be high only on cycles where ce is high, or ticks are lost

	output logic [15:0] code_addr,
	output logic        code_req,
	input  logic        code_ack,
	input  logic [7:0]  code_data,

	output logic [15:0] xaddr,
	output logic [7:0]  xdout,
	output logic        xwr,
	output logic        xrd,
	input  logic        xack,
	input  logic [7:0]  xdin,

	input  logic [7:0]  p0_i,
	input  logic [7:0]  p1_i,
	input  logic [7:0]  p2_i,
	input  logic [7:0]  p3_i,
	output logic [7:0]  p0_o,
	output logic [7:0]  p1_o,
	output logic [7:0]  p2_o,
	output logic [7:0]  p3_o,
	output logic        p1_wr,       // pulse: P1 written
	output logic        rd_n,        // RD L / WR L pins: phases 0-5 of a MOVX's second MC
	output logic        wr_n,

	output logic        dbg_fetch,   // pulse: opcode at dbg_pc fetched
	output logic [15:0] dbg_pc,
	output logic        dbg_int,     // pulse: hardware LCALL to dbg_pc
	output logic        dbg_iram_hi, // pulse: indirect access above IRAM size
	output logic        dbg_hold     // pulse: oscillator period held for memory
);

	logic osc;   // osc_ce minus the periods held for slow memory

	// ------------------------------------------------------------ phases
	logic [3:0] ph;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) ph <= 4'd0;
		else if (osc) ph <= (ph == 4'd11) ? 4'd0 : ph + 4'd1;
	end
	wire ev_inc  = osc && ph == 4'd3;   // S3P1
	wire ev_samp = osc && ph == 4'd8;   // S5P2
	wire ev_exec = osc && ph == 4'd9;   // S6P1
	wire ev_mc   = osc && ph == 4'd11;

	// --------------------------------------------------------- registers
	localparam logic [7:0] A_P0 = 8'h80, A_SP = 8'h81, A_DPL = 8'h82, A_DPH = 8'h83, A_PCON = 8'h87,
	                       A_P1 = 8'h90, A_P2 = 8'hA0, A_IE = 8'hA8, A_P3 = 8'hB0, A_IP = 8'hB8,
	                       A_PSW = 8'hD0, A_ACC = 8'hE0, A_B = 8'hF0;

	logic [7:0]  acc, b, psw, sp, dpl, dph, pcon, ie, ip;
	logic [7:0]  p0, p1, p2, p3;
	logic [15:0] pc;
	wire  [1:0]  rs = psw[4:3];
	wire         cy = psw[7];
	wire         parity = ^acc;

	// ---------------------------------------------------------- SFR bus
	logic       sfr_we;
	logic [7:0] sfr_waddr, sfr_wdata, sfr_wmask;
	logic [7:0] sfr_raddr;
	logic [7:0] tmr_rdata, uart_rdata;
	logic       tmr_hit, uart_hit;

	function automatic logic [7:0] merge(input logic [7:0] q, input logic [7:0] d, input logic [7:0] m);
		return (q & ~m) | (d & m);
	endfunction

	// ---------------------------------------------------------- peripherals
	logic ie0_f, tf0_f, ie1_f, tf1_f, t2_f, ri_f, ti_f;
	logic t1_ovf, t2_ovf, t2_rclk, t2_tclk;
	logic ack_ie0, ack_tf0, ack_ie1, ack_tf1;
	logic txd_alt, rxd_alt;

	wire [7:0] p3_pin = (p3 & {6'b111111, txd_alt, rxd_alt}) & p3_i;
	wire [7:0] p1_pin = p1 & p1_i;
	// PIN_S5P1: an instruction reads P1/P3 after S6P1 of its last MC; on the
	// chip it samples them at S5P1, so an edge a pin read sees has also
	// reached the T0/T1/INT samplers by then.
	// Justification: (reg-a) pin samples at S5P1
	logic [7:0] p1_s5, p3_s5;
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin p1_s5 <= 8'hFF; p3_s5 <= 8'hFF; end
		else if (osc && ph == 4'd7) begin p1_s5 <= p1_pin; p3_s5 <= p3_pin; end
	end
	wire [7:0] p1_rd = PIN_S5P1 ? p1_s5 : p1_pin;
	wire [7:0] p3_rd = PIN_S5P1 ? p3_s5 : p3_pin;

	mcs51_tmr #(.HAS_T2(HAS_T2)) u_tmr (
		.clk, .ce, .rst_n, .osc_ce(osc), .ev_inc, .ev_samp,
		.sfr_we, .sfr_waddr, .sfr_wdata, .sfr_wmask, .sfr_raddr,
		.sfr_rdata(tmr_rdata), .sfr_hit(tmr_hit),
		.pin_int0(p3_pin[2]), .pin_int1(p3_pin[3]), .pin_t0(p3_pin[4]), .pin_t1(p3_pin[5]),
		.pin_t2(p1_pin[0]), .pin_t2ex(p1_pin[1]),
		.ack_ie0, .ack_tf0, .ack_ie1, .ack_tf1,
		.ie0(ie0_f), .tf0(tf0_f), .ie1(ie1_f), .tf1(tf1_f), .tf2_or_exf2(t2_f),
		.t1_ovf, .t2_ovf, .t2_rclk, .t2_tclk
	);

	mcs51_uart u_uart (
		.clk, .ce, .rst_n, .osc_ce(osc), .ev_mc, .smod(pcon[7]),
		.t1_ovf, .t2_ovf, .t2_rclk, .t2_tclk,
		.sfr_we, .sfr_waddr, .sfr_wdata, .sfr_wmask, .sfr_raddr,
		.sfr_rdata(uart_rdata), .sfr_hit(uart_hit),
		.rxd_i(p3_pin[0]), .txd_o(txd_alt), .rxd_o(rxd_alt), .ri(ri_f), .ti(ti_f)
	);

	assign p0_o = p0;
	assign p1_o = p1;
	assign p2_o = p2;
	assign p3_o = p3 & {6'b111111, txd_alt, rxd_alt};

	// --------------------------------------------------------------- IRAM
	localparam int IRAM_N = 1 << IRAM_AW;
	logic [7:0] iram [IRAM_N];
	logic             iram_we;
	logic [IRAM_AW-1:0] iram_waddr, iram_raddr;
	logic [7:0]       iram_wdata, iram_q;
	always_ff @(posedge clk) if (ce) begin
		if (iram_we) iram[iram_waddr] <= iram_wdata;
		iram_q <= iram[iram_raddr];
	end

	// --------------------------------------------------------- sequencer
	typedef enum logic [3:0] {
		StFetch, StFetchW, StWait, StRi, StRiW, StRd, StRdW, StRd2, StRd2W,
		StExt, StMulDiv, StAlu, StWr2, StDone, StIdle
	} st_e;
	st_e st;

	wire hold = ph == 4'd8 && st != StWait && st != StIdle;
	assign osc = osc_ce && !hold;
	assign dbg_hold = osc_ce && hold;

	logic [7:0]  op, b1, b2;
	logic [1:0]  nbytes, bytes_got;
	logic [2:0]  mc_cnt;
	logic        lcall_pend;          // next "instruction" is a hardware LCALL
	logic [2:0]  lcall_src;
	logic        irq_block;           // RETI or IE/IP write in this instruction
	logic [7:0]  ri_val, m1, m2;      // Ri, first and second memory operands
	logic [7:0]  ext_q;
	logic [3:0]  md_cnt;
	logic [15:0] md_acc;              // MUL product / DIV remainder:quotient
	logic        insv_hi, insv_lo;
	logic [7:0]  ret_hi;              // return address high byte for the second push

	// ------------------------------------------------------------ decode
	wire [3:0] hi = op[7:4];
	wire [3:0] lo = op[3:0];
	wire col_ri  = (lo == 4'h6 || lo == 4'h7);
	wire [7:0] rn_addr = {3'b000, rs, op[2:0]};

	function automatic logic [1:0] f_len(input logic [7:0] o);
		logic [1:0] n;
		unique casez (o)
			8'b???0_0001: n = 2'd2;           // AJMP
			8'b???1_0001: n = 2'd2;           // ACALL
			8'h02, 8'h12, 8'h10, 8'h20, 8'h30, 8'h43, 8'h53, 8'h63, 8'h75, 8'h85, 8'h90,
			8'hB4, 8'hB5, 8'hB6, 8'hB7, 8'hB8, 8'hB9, 8'hBA, 8'hBB, 8'hBC, 8'hBD, 8'hBE, 8'hBF,
			8'hD5: n = 2'd3;
			8'h05, 8'h15, 8'h24, 8'h25, 8'h34, 8'h35, 8'h40, 8'h42, 8'h44, 8'h45, 8'h50, 8'h52,
			8'h54, 8'h55, 8'h60, 8'h62, 8'h64, 8'h65, 8'h70, 8'h72, 8'h74, 8'h76, 8'h77,
			8'h78, 8'h79, 8'h7A, 8'h7B, 8'h7C, 8'h7D, 8'h7E, 8'h7F,
			8'h80, 8'h82, 8'h86, 8'h87, 8'h88, 8'h89, 8'h8A, 8'h8B, 8'h8C, 8'h8D, 8'h8E, 8'h8F,
			8'h92, 8'h94, 8'h95, 8'hA0, 8'hA2, 8'hA6, 8'hA7,
			8'hA8, 8'hA9, 8'hAA, 8'hAB, 8'hAC, 8'hAD, 8'hAE, 8'hAF,
			8'hB0, 8'hB2, 8'hC0, 8'hC2, 8'hC5, 8'hD0, 8'hD2,
			8'hD8, 8'hD9, 8'hDA, 8'hDB, 8'hDC, 8'hDD, 8'hDE, 8'hDF, 8'hE5, 8'hF5: n = 2'd2;
			default: n = 2'd1;
		endcase
		return n;
	endfunction

	function automatic logic [2:0] f_cyc(input logic [7:0] o);
		logic [2:0] c;
		unique casez (o)
			8'h84, 8'hA4: c = 3'd4;
			8'b????_0001: c = 3'd2;          // AJMP/ACALL
			8'h02, 8'h12, 8'h22, 8'h32, 8'h10, 8'h20, 8'h30, 8'h40, 8'h50, 8'h60, 8'h70, 8'h80, 8'h90,
			8'h43, 8'h53, 8'h63, 8'h72, 8'h73, 8'h75, 8'h82, 8'h83, 8'h85, 8'h92, 8'h93,
			8'hA0, 8'hA3, 8'hB0, 8'hC0, 8'hD0, 8'hD5,
			8'hE0, 8'hE2, 8'hE3, 8'hF0, 8'hF2, 8'hF3: c = 3'd2;
			8'b1000_011?, 8'b1000_1???,      // MOV dir,@Ri / MOV dir,Rn
			8'b1010_011?, 8'b1010_1???,      // MOV @Ri,dir / MOV Rn,dir
			8'b1011_01??, 8'b1011_1???,      // CJNE
			8'b1101_1???: c = 3'd2;          // DJNZ Rn
			default: c = 3'd1;
		endcase
		return c;
	endfunction

	// bit address -> byte address
	wire [7:0] bit_byte = b1[7] ? {b1[7:3], 3'b000} : {4'b0010, b1[6:3]};
	wire [7:0] bit_mask = 8'h01 << b1[2:0];

	// first memory read: needed, address, indirect space, read latch (RMW)
	logic       rd_need, rd_ind, rd_rmw, rd2_need;
	logic [7:0] rd_addr, rd2_addr;
	logic       use_ri;
	always_comb begin
		rd_need = 1'b0; rd_ind = 1'b0; rd_rmw = 1'b0; rd_addr = b1;
		rd2_need = 1'b0; rd2_addr = 8'h00;
		use_ri = col_ri || op == 8'hE2 || op == 8'hE3 || op == 8'hF2 || op == 8'hF3;
		if (lo >= 4'h5) begin
			if (lo == 4'h5) begin
				rd_addr = b1; rd_ind = 1'b0;
			end else if (col_ri) begin
				rd_addr = ri_val; rd_ind = 1'b1;
			end else begin
				rd_addr = rn_addr; rd_ind = 1'b1;
			end
			unique case (hi)
				4'h0, 4'h1, 4'hD: begin rd_need = 1'b1; rd_rmw = 1'b1; end
				4'h2, 4'h3, 4'h4, 4'h5, 4'h6, 4'h8, 4'h9, 4'hB, 4'hC, 4'hE: rd_need = 1'b1;
				4'hA: begin rd_need = (lo != 4'h5); rd_addr = b1; rd_ind = 1'b0; end   // MOV M,dir
				default: ;
			endcase
			if (op == 8'hA5) rd_need = 1'b0;
			if (XCH_PORT_LATCH && op == 8'hC5) rd_rmw = 1'b1;
		end else begin
			unique case (op)
				8'h42, 8'h43, 8'h52, 8'h53, 8'h62, 8'h63: begin rd_need = 1'b1; rd_rmw = 1'b1; end
				8'h10, 8'hB2, 8'h92, 8'hC2, 8'hD2: begin rd_need = 1'b1; rd_rmw = 1'b1; rd_addr = bit_byte; end
				8'h20, 8'h30, 8'h72, 8'h82, 8'hA0, 8'hB0, 8'hA2: begin rd_need = 1'b1; rd_addr = bit_byte; end
				8'hC0: rd_need = 1'b1;                                         // PUSH dir
				8'hD0, 8'h22, 8'h32: begin rd_need = 1'b1; rd_addr = sp; rd_ind = 1'b1; end   // POP, RET
				default: ;
			endcase
			if (op == 8'h22 || op == 8'h32) begin rd2_need = 1'b1; rd2_addr = sp - 8'd1; end
		end
	end

	wire ext_need = op == 8'hE0 || op == 8'hE2 || op == 8'hE3 || op == 8'hF0 || op == 8'hF2 ||
	                op == 8'hF3 || op == 8'h83 || op == 8'h93;
	wire ext_code = op == 8'h83 || op == 8'h93;
	wire ext_wr   = op == 8'hF0 || op == 8'hF2 || op == 8'hF3;
	wire [15:0] ext_addr = (op == 8'h83) ? pc + {8'h00, acc} :
	                       (op == 8'h93) ? {dph, dpl} + {8'h00, acc} :
	                       (op == 8'hE0 || op == 8'hF0) ? {dph, dpl} : {p2, ri_val};

	// -------------------------------------------------- memory read port
	logic       mr_go, mr_ind, mr_rmw;
	logic [7:0] mr_addr;
	logic       mr_sfr_q, mr_hi_q;
	logic [7:0] sfr_q;
	wire  mr_hi = mr_ind && IRAM_AW < 8 && mr_addr[7];

	assign sfr_raddr = mr_addr;
	assign iram_raddr = mr_addr[IRAM_AW-1:0];

	logic [7:0] sfr_rd;
	always_comb begin
		unique case (mr_addr)
			A_P0:   sfr_rd = mr_rmw ? p0 : (p0 & p0_i);
			A_SP:   sfr_rd = sp;
			A_DPL:  sfr_rd = dpl;
			A_DPH:  sfr_rd = dph;
			A_PCON: sfr_rd = pcon;
			A_P1:   sfr_rd = mr_rmw ? p1 : p1_rd;
			A_P2:   sfr_rd = mr_rmw ? p2 : (p2 & p2_i);
			A_IE:   sfr_rd = HAS_T2 ? {ie[7], 1'b0, ie[5:0]} : {ie[7], 2'b00, ie[4:0]};
			A_P3:   sfr_rd = mr_rmw ? p3 : p3_rd;
			A_IP:   sfr_rd = HAS_T2 ? {2'b00, ip[5:0]} : {3'b000, ip[4:0]};
			A_PSW:  sfr_rd = {psw[7:1], parity};
			A_ACC:  sfr_rd = acc;
			A_B:    sfr_rd = b;
			default: sfr_rd = tmr_hit ? tmr_rdata : (uart_hit ? uart_rdata : 8'hFF);
		endcase
	end
	always_ff @(posedge clk) if (ce) begin
		if (mr_go) begin
			sfr_q <= sfr_rd;
			mr_sfr_q <= !mr_ind && mr_addr[7];
			mr_hi_q <= mr_hi;
		end
	end
	wire [7:0] mr_data = mr_hi_q ? 8'hFF : (mr_sfr_q ? sfr_q : iram_q);

	// ---------------------------------------------------------- ALU stage
	// operand for arithmetic: immediate in column 4, else first memory operand
	wire [7:0] src = (lo == 4'h4) ? b1 : m1;

	logic [8:0] add_r;
	logic       add_ac, add_ov;
	wire        cin = (hi == 4'h3 || hi == 4'h9) ? cy : 1'b0;
	always_comb begin
		/* verilator lint_off UNUSEDSIGNAL */
		logic [4:0] lo_s;   // only the carry/borrow out of bit 3
		logic [7:0] s7;     // only the carry/borrow out of bit 6
		/* verilator lint_on UNUSEDSIGNAL */
		if (hi == 4'h9) begin
			add_r = {1'b0, acc} - {1'b0, src} - {8'h00, cin};
			lo_s = {1'b0, acc[3:0]} - {1'b0, src[3:0]} - {4'h0, cin};
			s7 = {1'b0, acc[6:0]} - {1'b0, src[6:0]} - {7'h00, cin};
		end else begin
			add_r = {1'b0, acc} + {1'b0, src} + {8'h00, cin};
			lo_s = {1'b0, acc[3:0]} + {1'b0, src[3:0]} + {4'h0, cin};
			s7 = {1'b0, acc[6:0]} + {1'b0, src[6:0]} + {7'h00, cin};
		end
		add_ac = lo_s[4];
		add_ov = s7[7] ^ add_r[8];
	end

	// DA A
	logic [8:0] da_r;
	always_comb begin
		da_r = {1'b0, acc};
		if (acc[3:0] > 4'd9 || psw[6]) da_r = da_r + 9'h006;
		if (da_r[7:4] > 4'd9 || da_r[8] || cy) da_r = da_r + 9'h060;
	end

	// bit operand
	wire bitv = |(m1 & bit_mask);
	// CJNE comparison
	wire [7:0] cj_a = (lo == 4'h4 || lo == 4'h5) ? acc : m1;
	wire [7:0] cj_b = (lo == 4'h5) ? m1 : b1;
	wire [15:0] rel1 = pc + {{8{b1[7]}}, b1};
	wire [15:0] rel2 = pc + {{8{b2[7]}}, b2};

	// --------------------------------------------- execution results
	logic        acc_we, psw_we, b_we, dptr_we, sp_we, pc_we;
	logic [7:0]  acc_d, psw_d, b_d, sp_d;
	logic [15:0] dptr_d, pc_d;
	logic        mw_en, mw_ind;
	logic [7:0]  mw_addr, mw_data, mw_mask;
	logic        md_start;

	always_comb begin
		acc_we = 1'b0; psw_we = 1'b0; b_we = 1'b0; dptr_we = 1'b0; sp_we = 1'b0; pc_we = 1'b0;
		acc_d = acc; psw_d = psw; b_d = b; sp_d = sp; dptr_d = {dph, dpl}; pc_d = pc;
		mw_en = 1'b0; mw_ind = 1'b0; mw_addr = b1; mw_data = 8'h00; mw_mask = 8'hFF;
		md_start = 1'b0;
		if (lcall_pend) begin
			// hardware LCALL: low byte here, high byte in StWr2
			mw_en = 1'b1; mw_ind = 1'b1; mw_addr = sp + 8'd1; mw_data = pc[7:0];
			sp_we = 1'b1; sp_d = sp + 8'd2;
			pc_we = 1'b1; pc_d = {10'h000, lcall_src, 3'b011};
		end else if (lo == 4'h1) begin
			pc_we = 1'b1; pc_d = {pc[15:11], op[7:5], b1};
			if (op[4]) begin
				mw_en = 1'b1; mw_ind = 1'b1; mw_addr = sp + 8'd1; mw_data = pc[7:0];
				sp_we = 1'b1; sp_d = sp + 8'd2;
			end
		end else if (lo >= 4'h4 && !(lo == 4'h4 && (hi == 4'h7 || hi == 4'h8 || hi == 4'hA || hi == 4'hB ||
		                                              hi == 4'hC || hi == 4'hD || hi == 4'hE || hi == 4'hF ||
		                                              hi == 4'h0 || hi == 4'h1))
		                         && !(op == 8'hA5)) begin
			// rows 0-F, columns 4-F, except the column-4 specials handled below
			// M is the memory operand (dir in column 5, @Ri, Rn)
			mw_addr = (lo == 4'h5) ? b1 : (col_ri ? ri_val : rn_addr);
			mw_ind = (lo != 4'h5);
			unique case (hi)
				4'h0: begin mw_en = 1'b1; mw_data = m1 + 8'd1; end
				4'h1: begin mw_en = 1'b1; mw_data = m1 - 8'd1; end
				4'h2, 4'h3, 4'h9: begin
					acc_we = 1'b1; acc_d = add_r[7:0];
					psw_we = 1'b1; psw_d = {add_r[8], add_ac, psw[5:3], add_ov, psw[1:0]};
				end
				4'h4: begin acc_we = 1'b1; acc_d = acc | src; end
				4'h5: begin acc_we = 1'b1; acc_d = acc & src; end
				4'h6: begin acc_we = 1'b1; acc_d = acc ^ src; end
				4'h7: begin
					mw_en = 1'b1;
					mw_data = (lo == 4'h5) ? b2 : b1;      // MOV dir,#imm / MOV M,#imm
				end
				4'h8: begin
					mw_en = 1'b1; mw_ind = 1'b0;
					mw_addr = (lo == 4'h5) ? b2 : b1;      // MOV dir,dir: src b1, dst b2
					mw_data = m1;
				end
				4'hA: begin mw_en = 1'b1; mw_data = m1; end  // MOV M,dir
				4'hB: begin
					psw_we = 1'b1; psw_d = {(cj_a < cj_b), psw[6:0]};
					if (cj_a != cj_b) begin pc_we = 1'b1; pc_d = rel2; end
				end
				4'hC: begin acc_we = 1'b1; acc_d = m1; mw_en = 1'b1; mw_data = acc; end
				4'hD: begin
					if (col_ri) begin    // XCHD A,@Ri
						acc_we = 1'b1; acc_d = {acc[7:4], m1[3:0]};
						mw_en = 1'b1; mw_data = {m1[7:4], acc[3:0]};
					end else begin       // DJNZ
						mw_en = 1'b1; mw_data = m1 - 8'd1;
						if (m1 != 8'd1) begin pc_we = 1'b1; pc_d = (lo == 4'h5) ? rel2 : rel1; end
					end
				end
				4'hE: begin acc_we = 1'b1; acc_d = m1; end
				4'hF: begin mw_en = 1'b1; mw_data = acc; end
				default: ;
			endcase
		end else begin
			unique case (op)
				8'h00, 8'hA5: ;
				8'h02: begin pc_we = 1'b1; pc_d = {b1, b2}; end
				8'h12: begin
					pc_we = 1'b1; pc_d = {b1, b2};
					mw_en = 1'b1; mw_ind = 1'b1; mw_addr = sp + 8'd1; mw_data = pc[7:0];
					sp_we = 1'b1; sp_d = sp + 8'd2;
				end
				8'h22, 8'h32: begin pc_we = 1'b1; pc_d = {m1, m2}; sp_we = 1'b1; sp_d = sp - 8'd2; end
				8'h03: begin acc_we = 1'b1; acc_d = {acc[0], acc[7:1]}; end
				8'h13: begin acc_we = 1'b1; acc_d = {cy, acc[7:1]}; psw_we = 1'b1; psw_d = {acc[0], psw[6:0]}; end
				8'h23: begin acc_we = 1'b1; acc_d = {acc[6:0], acc[7]}; end
				8'h33: begin acc_we = 1'b1; acc_d = {acc[6:0], cy}; psw_we = 1'b1; psw_d = {acc[7], psw[6:0]}; end
				8'h04: begin acc_we = 1'b1; acc_d = acc + 8'd1; end
				8'h14: begin acc_we = 1'b1; acc_d = acc - 8'd1; end
				8'h10: begin
					if (bitv) begin
						pc_we = 1'b1; pc_d = rel2;
						mw_en = 1'b1; mw_addr = bit_byte; mw_data = 8'h00; mw_mask = bit_mask;
					end
				end
				8'h20: if (bitv)  begin pc_we = 1'b1; pc_d = rel2; end
				8'h30: if (!bitv) begin pc_we = 1'b1; pc_d = rel2; end
				8'h40: if (cy)    begin pc_we = 1'b1; pc_d = rel1; end
				8'h50: if (!cy)   begin pc_we = 1'b1; pc_d = rel1; end
				8'h60: if (acc == 8'h00) begin pc_we = 1'b1; pc_d = rel1; end
				8'h70: if (acc != 8'h00) begin pc_we = 1'b1; pc_d = rel1; end
				8'h80: begin pc_we = 1'b1; pc_d = rel1; end
				8'h42: begin mw_en = 1'b1; mw_data = m1 | acc; end
				8'h43: begin mw_en = 1'b1; mw_data = m1 | b2; end
				8'h52: begin mw_en = 1'b1; mw_data = m1 & acc; end
				8'h53: begin mw_en = 1'b1; mw_data = m1 & b2; end
				8'h62: begin mw_en = 1'b1; mw_data = m1 ^ acc; end
				8'h63: begin mw_en = 1'b1; mw_data = m1 ^ b2; end
				8'h72: begin psw_we = 1'b1; psw_d = {cy | bitv, psw[6:0]}; end
				8'h82: begin psw_we = 1'b1; psw_d = {cy & bitv, psw[6:0]}; end
				8'hA0: begin psw_we = 1'b1; psw_d = {cy | !bitv, psw[6:0]}; end
				8'hB0: begin psw_we = 1'b1; psw_d = {cy & !bitv, psw[6:0]}; end
				8'hA2: begin psw_we = 1'b1; psw_d = {bitv, psw[6:0]}; end
				8'h92: begin mw_en = 1'b1; mw_addr = bit_byte; mw_data = {8{cy}}; mw_mask = bit_mask; end
				8'hB2: begin mw_en = 1'b1; mw_addr = bit_byte; mw_data = ~m1; mw_mask = bit_mask; end
				8'hC2: begin mw_en = 1'b1; mw_addr = bit_byte; mw_data = 8'h00; mw_mask = bit_mask; end
				8'hD2: begin mw_en = 1'b1; mw_addr = bit_byte; mw_data = 8'hFF; mw_mask = bit_mask; end
				8'hB3: begin psw_we = 1'b1; psw_d = {!cy, psw[6:0]}; end
				8'hC3: begin psw_we = 1'b1; psw_d = {1'b0, psw[6:0]}; end
				8'hD3: begin psw_we = 1'b1; psw_d = {1'b1, psw[6:0]}; end
				8'h73: begin pc_we = 1'b1; pc_d = {dph, dpl} + {8'h00, acc}; end
				8'h74: begin acc_we = 1'b1; acc_d = b1; end
				8'h84, 8'hA4: md_start = 1'b1;
				8'h90: begin dptr_we = 1'b1; dptr_d = {b1, b2}; end
				8'hA3: begin dptr_we = 1'b1; dptr_d = {dph, dpl} + 16'd1; end
				8'hB4: begin
					psw_we = 1'b1; psw_d = {(cj_a < cj_b), psw[6:0]};
					if (cj_a != cj_b) begin pc_we = 1'b1; pc_d = rel2; end
				end
				8'hC0: begin
					mw_en = 1'b1; mw_ind = 1'b1; mw_addr = sp + 8'd1; mw_data = m1;
					sp_we = 1'b1; sp_d = sp + 8'd1;
				end
				8'hD0: begin
					mw_en = 1'b1; mw_ind = 1'b0; mw_addr = b1; mw_data = m1;
					sp_we = 1'b1; sp_d = sp - 8'd1;
				end
				8'hC4: begin acc_we = 1'b1; acc_d = {acc[3:0], acc[7:4]}; end
				8'hD4: begin acc_we = 1'b1; acc_d = da_r[7:0]; psw_we = 1'b1; psw_d = {cy | da_r[8], psw[6:0]}; end
				8'hE4: begin acc_we = 1'b1; acc_d = 8'h00; end
				8'hF4: begin acc_we = 1'b1; acc_d = ~acc; end
				8'hE0, 8'hE2, 8'hE3, 8'h83, 8'h93: begin acc_we = 1'b1; acc_d = ext_q; end
				8'hF0, 8'hF2, 8'hF3: ;
				default: ;
			endcase
		end
	end

	// ------------------------------------------------------ sequencer FSM
	wire mw_sfr = mw_en && !mw_ind && mw_addr[7];
	logic alu_fire, wr2_fire;   // ALU results commit this clock
	assign alu_fire = (st == StAlu);
	assign wr2_fire = (st == StWr2);

	// interrupt request from the polled samples
	logic [5:0] irq_samp, irq_poll;
	wire  [5:0] irq_flags = {t2_f, ri_f | ti_f, tf1_f, ie1_f, tf0_f, ie0_f};
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			irq_samp <= 6'd0; irq_poll <= 6'd0;
		end else if (ev_samp) begin
			irq_poll <= irq_samp;
			irq_samp <= irq_flags;
		end
	end
	wire [5:0] ie_mask = {HAS_T2 & ie[5], ie[4:0]} & {6{ie[7]}};
	wire [5:0] req_all = irq_poll & ie_mask;
	wire [5:0] req_hi = req_all & ip[5:0];
	wire       sel_hi = |req_hi;
	wire [5:0] req_sel = sel_hi ? req_hi : req_all;
	logic [2:0] req_src;
	always_comb begin
		req_src = 3'd0;
		for (int i = 5; i >= 0; i--) if (req_sel[i]) req_src = 3'(i);
	end
	wire irq_ok = |req_all && !insv_hi && (sel_hi || !insv_lo);

	assign code_req = (st == StFetch) || (st == StExt && ext_code);
	assign code_addr = (st == StExt) ? ext_addr : pc;
	assign xrd = (st == StExt) && !ext_code && !ext_wr;
	assign xwr = (st == StExt) && ext_wr;
	wire movx_mc2 = st == StWait && mc_cnt == 3'd1 && !lcall_pend && ph < 4'd6 &&
	                (op == 8'hE0 || op == 8'hE2 || op == 8'hE3 || ext_wr);
	assign rd_n = !(movx_mc2 && !ext_wr);
	assign wr_n = !(movx_mc2 && ext_wr);
	assign xaddr = ext_addr;
	assign xdout = acc;

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			st <= StFetch;
			pc <= 16'h0000;
			op <= 8'h00; b1 <= 8'h00; b2 <= 8'h00;
			nbytes <= 2'd1; bytes_got <= 2'd0;
			mc_cnt <= 3'd1;
			lcall_pend <= 1'b0; lcall_src <= 3'd0;
			irq_block <= 1'b0;
			insv_hi <= 1'b0; insv_lo <= 1'b0;
			ri_val <= 8'h00; m1 <= 8'h00; m2 <= 8'h00; ext_q <= 8'h00;
			md_cnt <= 4'd0; md_acc <= 16'h0000;
			ret_hi <= 8'h00;
		end else begin
			unique case (st)
				StFetch: if (code_ack) begin
					if (bytes_got == 2'd0) begin
						op <= code_data;
						nbytes <= f_len(code_data);
						mc_cnt <= f_cyc(code_data);
						bytes_got <= 2'd1;
						pc <= pc + 16'd1;
						if (f_len(code_data) == 2'd1) st <= StFetchW;
					end else begin
						if (bytes_got == 2'd1) b1 <= code_data; else b2 <= code_data;
						bytes_got <= bytes_got + 2'd1;
						pc <= pc + 16'd1;
						if (bytes_got + 2'd1 == nbytes) st <= StFetchW;
					end
				end
				StFetchW: begin
					bytes_got <= 2'd0;
					irq_block <= 1'b0;
					st <= StWait;
				end
				StWait: if (ev_exec) begin
					if (mc_cnt == 3'd1) begin
						if (lcall_pend) st <= StAlu;
						else if (use_ri) st <= StRi;
						else if (rd_need) st <= StRd;
						else if (ext_need) st <= StExt;
						else st <= StAlu;
					end else begin
						mc_cnt <= mc_cnt - 3'd1;
					end
				end
				StRi: st <= StRiW;
				StRiW: begin
					ri_val <= iram_q;
					if (rd_need) st <= StRd;
					else if (ext_need) st <= StExt;
					else st <= StAlu;
				end
				StRd: st <= StRdW;
				StRdW: begin
					m1 <= mr_data;
					if (rd2_need) st <= StRd2;
					else st <= StAlu;
				end
				StRd2: st <= StRd2W;
				StRd2W: begin m2 <= mr_data; st <= StAlu; end
				StExt: if (ext_code ? code_ack : xack) begin
					ext_q <= ext_code ? code_data : xdin;
					st <= StAlu;
				end
				StAlu: begin
					ret_hi <= pc[15:8];
					if (md_start) begin
						st <= StMulDiv;
						md_cnt <= 4'd0;
						md_acc <= (op == 8'hA4) ? 16'h0000 : {8'h00, acc};
					end else if (lcall_pend || op == 8'h12 || (lo == 4'h1 && op[4])) begin
						st <= StWr2;
					end else begin
						st <= StDone;
					end
					if (op == 8'h32 && !lcall_pend) begin
						irq_block <= 1'b1;
						if (insv_hi) insv_hi <= 1'b0; else insv_lo <= 1'b0;
					end
					if (mw_sfr && (mw_addr == A_IE || mw_addr == A_IP)) irq_block <= 1'b1;
				end
				StMulDiv: begin
					// MUL: shift-add over the bits of B; DIV: restoring division
					md_cnt <= md_cnt + 4'd1;
					if (op == 8'hA4) begin
						if (b[md_cnt[2:0]]) md_acc <= md_acc + ({8'h00, acc} << md_cnt[2:0]);
					end else begin
						logic [8:0] trial;
						trial = {md_acc[15:8], md_acc[7]} - {1'b0, b};
						if (!trial[8]) md_acc <= {trial[7:0], md_acc[6:0], 1'b1};
						else md_acc <= {md_acc[14:0], 1'b0};
					end
					if (md_cnt == 4'd7) st <= StDone;
				end
				StWr2: st <= StDone;
				StDone: begin
					if (lcall_pend) lcall_pend <= 1'b0;
					if (irq_ok && !irq_block) begin
						lcall_pend <= 1'b1;
						lcall_src <= req_src;
						if (sel_hi) insv_hi <= 1'b1; else insv_lo <= 1'b1;
						mc_cnt <= 3'd2;
						st <= StWait;
					end else if (pcon[0] && !lcall_pend) begin
						st <= StIdle;
					end else begin
						st <= StFetch;
					end
				end
				StIdle: if (ev_exec && irq_ok) begin
					lcall_pend <= 1'b1;
					lcall_src <= req_src;
					if (sel_hi) insv_hi <= 1'b1; else insv_lo <= 1'b1;
					mc_cnt <= 3'd2;
					st <= StWait;
				end
				default: st <= StFetch;
			endcase
			if (pc_we && alu_fire) pc <= pc_d;
		end
	end

	// vectoring acknowledges
	wire take_irq = (st == StDone && irq_ok && !irq_block) || (st == StIdle && ev_exec && irq_ok);
	assign ack_ie0 = take_irq && req_src == 3'd0;
	assign ack_tf0 = take_irq && req_src == 3'd1;
	assign ack_ie1 = take_irq && req_src == 3'd2;
	assign ack_tf1 = take_irq && req_src == 3'd3;

	// memory read port drive
	always_comb begin
		mr_go = 1'b0; mr_addr = rd_addr; mr_ind = rd_ind; mr_rmw = rd_rmw;
		unique case (st)
			StRi: begin mr_go = 1'b1; mr_addr = {3'b000, rs, 2'b00, op[0]}; mr_ind = 1'b1; mr_rmw = 1'b0; end
			StRd: mr_go = 1'b1;
			StRd2: begin mr_go = 1'b1; mr_addr = rd2_addr; mr_ind = 1'b1; mr_rmw = 1'b0; end
			default: ;
		endcase
	end

	// memory write port: StAlu writes mw_*, StWr2 writes the call's high byte
	always_comb begin
		iram_we = 1'b0; iram_waddr = '0; iram_wdata = 8'h00;
		sfr_we = 1'b0; sfr_waddr = mw_addr; sfr_wdata = mw_data; sfr_wmask = mw_mask;
		if (alu_fire && mw_en) begin
			if (mw_sfr) begin
				sfr_we = 1'b1;
			end else if (!(IRAM_AW < 8 && mw_addr[7])) begin
				iram_we = 1'b1; iram_waddr = mw_addr[IRAM_AW-1:0]; iram_wdata = merge(m1, mw_data, mw_mask);
			end
		end else if (wr2_fire) begin
			iram_we = !(IRAM_AW < 8 && sp[7]);
			iram_waddr = sp[IRAM_AW-1:0];       // SP already advanced by 2
			iram_wdata = ret_hi;
		end
	end

	// ------------------------------------------------ CPU-owned SFRs
	wire wr_sfr_any = sfr_we;
	assign p1_wr = sfr_we && sfr_waddr == A_P1;
	function automatic logic hit(input logic [7:0] a);
		return wr_sfr_any && sfr_waddr == a;
	endfunction

	wire md_done = (st == StMulDiv) && md_cnt == 4'd7;
	logic [15:0] mul_fin;
	logic [15:0] div_fin;
	always_comb begin
		mul_fin = md_acc;
		if (b[7]) mul_fin = md_acc + ({8'h00, acc} << 7);
		begin
			logic [8:0] trial;
			trial = {md_acc[15:8], md_acc[7]} - {1'b0, b};
			div_fin = !trial[8] ? {trial[7:0], md_acc[6:0], 1'b1} : {md_acc[14:0], 1'b0};
		end
	end

	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) acc <= 8'h00;
		else if (hit(A_ACC)) acc <= merge(acc, sfr_wdata, sfr_wmask);
		else if (alu_fire && acc_we) acc <= acc_d;
		else if (md_done) acc <= (op == 8'hA4) ? mul_fin[7:0] : (b == 8'h00 ? acc : div_fin[7:0]);
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) b <= 8'h00;
		else if (hit(A_B)) b <= merge(b, sfr_wdata, sfr_wmask);
		else if (alu_fire && b_we) b <= b_d;
		else if (md_done) b <= (op == 8'hA4) ? mul_fin[15:8] : (b == 8'h00 ? b : div_fin[15:8]);
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) psw <= 8'h00;
		else if (hit(A_PSW)) psw <= merge(psw, sfr_wdata, sfr_wmask);
		else if (alu_fire && psw_we) psw <= psw_d;
		else if (md_done) psw <= {1'b0, psw[6:3], (op == 8'hA4) ? (mul_fin[15:8] != 8'h00) : (b == 8'h00), psw[1:0]};
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) sp <= 8'h07;
		else if (hit(A_SP)) sp <= merge(sp, sfr_wdata, sfr_wmask);
		else if (alu_fire && sp_we) sp <= sp_d;
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin dpl <= 8'h00; dph <= 8'h00; end
		else begin
			if (hit(A_DPL)) dpl <= merge(dpl, sfr_wdata, sfr_wmask);
			else if (alu_fire && dptr_we) dpl <= dptr_d[7:0];
			if (hit(A_DPH)) dph <= merge(dph, sfr_wdata, sfr_wmask);
			else if (alu_fire && dptr_we) dph <= dptr_d[15:8];
		end
	end
	always_ff @(posedge clk) if (ce) begin
		if (!rst_n) begin
			pcon <= 8'h00; ie <= 8'h00; ip <= 8'h00;
			p0 <= 8'hFF; p1 <= 8'hFF; p2 <= 8'hFF; p3 <= 8'hFF;
		end else begin
			if (hit(A_PCON)) pcon <= merge(pcon, sfr_wdata, sfr_wmask) & (NMOS_PCON ? 8'h80 : 8'hFF);
			else if (take_irq && st == StIdle) pcon[0] <= 1'b0;
			if (hit(A_IE)) ie <= merge(ie, sfr_wdata, sfr_wmask);
			if (hit(A_IP)) ip <= merge(ip, sfr_wdata, sfr_wmask);
			// external bus cycles leave P0 = FF
			if (hit(A_P0)) p0 <= merge(p0, sfr_wdata, sfr_wmask);
			else if (st == StExt && !ext_code) p0 <= 8'hFF;
			if (hit(A_P1)) p1 <= merge(p1, sfr_wdata, sfr_wmask);
			if (hit(A_P2)) p2 <= merge(p2, sfr_wdata, sfr_wmask);
			if (hit(A_P3)) p3 <= merge(p3, sfr_wdata, sfr_wmask);
		end
	end

	// ------------------------------------------------------------- debug
	assign dbg_fetch = (st == StFetch) && code_ack && bytes_got == 2'd0;
	assign dbg_pc = pc;
	assign dbg_int = (st == StWr2) && lcall_pend;
	assign dbg_iram_hi = mr_go && mr_hi;

endmodule
