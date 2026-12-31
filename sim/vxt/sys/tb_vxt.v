// tb_vxt.v - Verilator top for the VXT 2000 system: vax_system and the
// SDRAM model. tb_vxt.cpp plays hps_io (clock, resets, the ROM download).
// Logged here: the diagnostic LEDs and channel A's line output.

`default_nettype none

module tb_vxt (
	input         clk,
	input         rst_mem,
	input         rst_sys,

	input         ioctl_download,
	input  [15:0] ioctl_index,
	input         ioctl_wr,
	input  [26:0] ioctl_addr,
	input   [7:0] ioctl_dout,
	output        ioctl_wait,
	output        cpu_held,

	input   [2:0] mem_opt,
	input   [1:0] disp_opt,
	input   [1:0] gfx_opt,
	input   [1:0] spx_speed,
	input         gfx_console,
	input         full_test,
	input         halt_osd,
	input         trace_en,
	input  [15:0] sdram_sz,

	// the NVR image slot (tb_vxt.cpp plays Main's side)
	input         nv_mounted,
	input         nv_ack,
	input   [8:0] nv_buff_addr,
	input         nv_buff_wr,
	output        nv_rd,
	input         uart_rxd,
	output        uart_txd,
	output  [7:0] leds,

	// the network ring's DDRAM port (tb_vxt.cpp plays Main's side)
	input   [2:0] net_iface,
	input         ddr_busy,
	output  [7:0] ddr_burstcnt,
	output [28:0] ddr_addr,
	input  [63:0] ddr_dout,
	input         ddr_dout_ready,
	output        ddr_rd,
	output [63:0] ddr_din,
	output        ddr_we
);

	wire [12:0] sd_a;
	wire  [1:0] sd_ba;
	wire        sd_ncs, sd_nras, sd_ncas, sd_nwe, sd_dqml, sd_dqmh;
	wire [15:0] sd_dq_o, m_dq;
	wire        sd_dq_oe, m_drive;
	wire [15:0] dq_bus = m_drive ? m_dq : sd_dq_oe ? sd_dq_o : 16'h0000;

	wire        d_busy, d_rdy, d_rd, d_we;
	wire  [7:0] d_bc, d_be;
	wire [28:0] d_addr;
	wire [63:0] d_dout, d_din;
	ddr_model ddr (
		.clk(clk), .busy(d_busy), .burstcnt(d_bc), .addr(d_addr), .dout(d_dout),
		.dout_ready(d_rdy), .rd(d_rd), .din(d_din), .be(d_be), .we(d_we)
	);

	// the DDRAM port: the model, or with +net all of it to tb_vxt.cpp
	wire        s_busy, s_rdy, s_rd, s_we;
	wire  [7:0] s_bc, s_be;
	wire [28:0] s_addr;
	wire [63:0] s_dout, s_din;
	wire        ext = net_iface != 3'd0;
	assign s_busy = ext ? ddr_busy : d_busy;
	assign s_rdy  = ext ? ddr_dout_ready : d_rdy;
	assign s_dout = ext ? ddr_dout : d_dout;
	assign d_bc = s_bc;  assign d_addr = s_addr; assign d_din = s_din; assign d_be = s_be;
	assign d_rd = s_rd && !ext;  assign d_we = s_we && !ext;
	assign ddr_burstcnt = s_bc; assign ddr_addr = s_addr; assign ddr_din = s_din;
	assign ddr_rd = s_rd && ext; assign ddr_we = s_we && ext;

	vax_system #(.CLK_HZ(50000000), .CON_BAUD(9600), .CACHEIDX(`CACHEIDX)) sys (
		.clk(clk), .rst_mem(rst_mem), .rst_sys(rst_sys),
		.ioctl_download(ioctl_download), .ioctl_index(ioctl_index),
		.ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
		.ioctl_wait(ioctl_wait), .cpu_held(cpu_held),
		.mem_opt(mem_opt), .disp_opt(disp_opt), .gfx_opt(gfx_opt), .spx_speed(spx_speed),
		.gfx_console(gfx_console),
		.full_test(full_test), .halt_osd(halt_osd), .nvr_save(1'b0), .nvr_autosave(1'b0),
		.net_iface(net_iface), .vtnet_sel(1'b0), .vtnet_mode(2'd0), .vtnet_present(),
		.kbd_es(1'b0), .selftest_en(1'b0),
		.rdphase_sel(3'd0), .diag(2'd0), .trace_en(trace_en), .sdram_sz(sdram_sz),
		.ps2_key(11'd0), .ps2_mouse(25'd0), .uart_rxd(uart_rxd), .uart_txd(uart_txd),
		.sd_a(sd_a), .sd_ba(sd_ba), .sd_ncs(sd_ncs), .sd_nras(sd_nras),
		.sd_ncas(sd_ncas), .sd_nwe(sd_nwe), .sd_dqml(sd_dqml), .sd_dqmh(sd_dqmh),
		.sd_dq_o(sd_dq_o), .sd_dq_oe(sd_dq_oe), .sd_dq_i(dq_bus),
		.ddr_busy(s_busy), .ddr_burstcnt(s_bc), .ddr_addr(s_addr), .ddr_dout(s_dout),
		.ddr_dout_ready(s_rdy), .ddr_rd(s_rd), .ddr_din(s_din), .ddr_be(s_be),
		.ddr_we(s_we),
		.nv_lba(), .nv_rd(nv_rd), .nv_wr(), .nv_ack(nv_ack), .nv_buff_addr(nv_buff_addr),
		.nv_buff_dout(8'd0), .nv_buff_wr(nv_buff_wr), .nv_buff_din(),
		.nv_mounted(nv_mounted), .nv_size(64'd8192),
		.clk_pix(clk), .pix_sel(),
		.ce_pix(), .hs(), .vs(), .hblank(), .vblank(), .r(), .g(), .b(),
		.audio(), .leds(leds), .led_user()
	);

	sdram_model sdram (
		.clk(clk), .a(sd_a), .ba(sd_ba), .ncs(sd_ncs), .nras(sd_nras),
		.ncas(sd_ncas), .nwe(sd_nwe), .dqml(sd_dqml), .dqmh(sd_dqmh),
		.dq_in(sd_dq_o), .dq_oe(sd_dq_oe), .dq_out(m_dq), .dq_drive(m_drive)
	);

	reg [63:0] cyc;
	reg  [7:0] leds_q;
	reg [23:0] tail;           // the last three characters
	reg        prompt;         // ">>>" seen
	reg [63:0] last_out;       // the cycle of the last LED change or character
	initial begin cyc = 0; leds_q = 8'h00; tail = 0; prompt = 0; last_out = 0; end

	// reference trace (tb_vxt.cpp +trace=N: the first N references)
	reg [31:0] trace;
	reg        trace_arm;          // +pcwatch: trace 200 references from there
	initial begin trace = 0; trace_arm = 0; end
	wire io_stb = sys.core.io.map.stb;
	reg  io_stb_q;
	always @(posedge clk) begin
		io_stb_q <= io_stb && !sys.core.io.ack && !sys.core.io.io_err;
		if (trace_arm && trace == 0)
			trace <= 200;
		else if (trace != 0 && (sys.core.io.ack || sys.core.io.io_err)) begin
			trace <= trace - 1;
			$display("[%0d] %s %08x %08x %s", cyc, sys.core.io.we_r ? "W" : "R",
			    sys.core.io.adr_r, sys.core.io.we_r ? sys.core.io.wdat_r : sys.core.io.rdat,
			    sys.core.io.io_err ? "ERR" : "");
		end
	end

	// references nothing answers (machine checks)
	always @(posedge clk)
		if (sys.core.io.io_err && !io_stb_q)
			$display("[%0d ms] no answer: %s %08x PC %08x SP %08x", cyc / 50000,
			    sys.core.io.we_r ? "W" : "R", sys.core.io.adr_r,
			    sys.core.cpu.curpc, sys.core.cpu.general_reg[14]);

	// the last 64 PCs, printed when the CPU comes back to the ROM's
	// reset entry
	reg [31:0] pcr [0:63];
	reg  [5:0] pci;
	reg [31:0] pc_q;
	integer k;
	initial begin pci = 0; pc_q = 0; end
	always @(posedge clk) begin
		pc_q <= sys.core.cpu.curpc;
		if (sys.core.cpu.curpc != pc_q) begin
			pcr[pci] <= pc_q;
			pci <= pci + 1;
			if (sys.core.cpu.curpc == 32'h20040000 && cyc > 64'd10000000) begin
				$display("[%0d ms] reset entry; last PCs:", cyc / 50000);
				for (k = 0; k < 64; k = k + 1)
					$write(" %08x", pcr[(pci + k) & 63]);
				$display("");
			end
		end
	end

	// reference for the instruction trace: the PC and PSL of each
	// instruction decoded and each halt, from the CPU's own state, until
	// the first halt other than the reset one
	reg  [31:0] ref_pc  [0:4095];
	reg  [31:0] ref_psl [0:4095];
	reg  [31:0] ref_tag [0:4095];
	reg  [31:0] ref_n;
	reg         ref_stop, ref_hq;
	initial begin ref_n = 0; ref_stop = 0; ref_hq = 1; end
	wire [7:0] cst = sys.core.cpu.state;
	always @(posedge clk) begin
		ref_hq <= cst == 8'd0;
		if (trace_en && !ref_stop) begin
			if (cst == 8'd0 && !ref_hq) begin
				ref_pc[ref_n[11:0]]  <= sys.core.cpu.curpc;
				ref_psl[ref_n[11:0]] <= sys.core.cpu.psl;
				ref_tag[ref_n[11:0]] <= { 4'd3, 20'd0, sys.core.cpu.haltpos };
				ref_n <= ref_n + 1;
				if (sys.core.cpu.haltpos != 8'd3) ref_stop <= 1;
			end else if (cst == 8'd10) begin
				ref_pc[ref_n[11:0]]  <= sys.core.cpu.oldpc;
				ref_psl[ref_n[11:0]] <= sys.core.cpu.oldpsl;
				ref_tag[ref_n[11:0]] <= { 4'd1, 19'd0, sys.core.cpu.ext_op, sys.core.cpu.cur_inst };
				ref_n <= ref_n + 1;
			end
		end
	end

	// +qscw: every write to the QSC
	reg qscw;
	initial qscw = 0;
	always @(posedge clk)
		if (qscw && sys.core.io.qsc.wstb)
			$display("[%0d ms] QSC %02x <- %02x", cyc / 50000,
			    {sys.core.io.pio_addr[7:2], 2'b00}, sys.core.io.pio_wdata[7:0]);

	// +qscr: QSC reads, except the C/T and ISR polls
	reg qscr;
	initial qscr = 0;
	always @(posedge clk)
		if (qscr && sys.core.io.qsc_ack && !sys.core.io.pio_wr &&
		    !(sys.core.io.pio_addr[7:2] inside {6'h06, 6'h07, 6'h15, 6'h1E, 6'h1F, 6'h0E, 6'h0F}))
			$display("[%0d ms] QSC %02x -> %02x", cyc / 50000,
			    {sys.core.io.pio_addr[7:2], 2'b00}, sys.core.io.qsc_rdata[7:0]);

	// +spxlog: the SPX references (not the ROM)
	reg spxlog;
	initial spxlog = 0;
	always @(posedge clk)
		if (spxlog && sys.core.io.spx_ack && sys.core.io.adr_r[23:18] != 6'h2F)
			$display("[%0d ms] SPX %s %08x %08x", cyc / 50000,
			    sys.core.io.we_r ? "W" : "R", sys.core.io.adr_r,
			    sys.core.io.we_r ? sys.core.io.wdat_r : sys.core.io.spx_rdat);

	// +pcwatch=A: the registers each time the PC reaches A (the first 8)
	reg [31:0] pcwatch;
	reg  [3:0] pcw_n;
	integer rr;
	initial begin pcwatch = 0; pcw_n = 0; end
	always @(posedge clk)
		if (trace_arm) trace_arm <= 0;
		else if (pcwatch != 0 && sys.core.cpu.curpc == pcwatch && pc_q != pcwatch && pcw_n != 8) begin
			pcw_n <= pcw_n + 1;
			trace_arm <= pcw_n == 0;
			$write("[%0d ms] at %08x:", cyc / 50000, pcwatch);
			for (rr = 0; rr < 15; rr = rr + 1)
				$write(" %08x", sys.core.cpu.general_reg[rr]);
			$display("");
		end

	// +spxlog also: the first 400 option ROM reads, then every 1024th
	reg [31:0] rom_refs;
	initial rom_refs = 0;
	always @(posedge clk)
		if (sys.core.io.spx_ack && sys.core.io.adr_r[23:18] == 6'h2F) begin
			rom_refs <= rom_refs + 1;
			if (spxlog && (rom_refs < 400 || (rom_refs & 32'h3FF) == 0))
				$display("[%0d ms] ROM#%0d %s %08x %08x PC %08x", cyc / 50000, rom_refs,
				    sys.core.io.we_r ? "W" : "R", sys.core.io.adr_r,
				    sys.core.io.spx_rdat, sys.core.cpu.curpc);
		end

	// +spxlog also: Bt459 references, and the frame buffer reference count
	reg [31:0] fb_refs;
	initial fb_refs = 0;
	always @(posedge clk) begin
		if (spxlog && sys.core.io.bt_ack)
			$display("[%0d ms] BT %s %08x %08x", cyc / 50000,
			    sys.core.io.we_r ? "W" : "R", sys.core.io.adr_r,
			    sys.core.io.we_r ? sys.core.io.wdat_r : sys.core.io.bt_rdata);
		if (sys.core.io.fb_ack) begin
			fb_refs <= fb_refs + 1;
			if (spxlog && (fb_refs & 32'hFFFF) == 0)
				$display("[%0d ms] FB refs %0d: %s %08x %08x", cyc / 50000, fb_refs,
				    sys.core.io.we_r ? "W" : "R", sys.core.io.adr_r, sys.core.io.wdat_r);
		end
	end

	// the shortest low pulse on channel A's line, in clocks
	reg [31:0] lo_len, lo_min;
	initial begin lo_len = 0; lo_min = 32'hFFFFFFFF; end
	always @(posedge clk)
		if (!sys.q_txd[0])
			lo_len <= lo_len + 1;
		else begin
			if (lo_len != 0 && lo_len < lo_min) lo_min <= lo_len;
			lo_len <= 0;
		end

	// +tap: the characters written to channel A's transmitter, as <hh>
	reg tap;
	initial tap = 0;
	always @(posedge clk)
		if (tap && sys.core.io.qsc.g_ch[0].u_ch.tx_push)
			$write("<%02x>", sys.core.io.qsc.g_ch[0].u_ch.wdata);

	// +kbdtap: host writes to channels C and D, keyboard and mouse bytes
	reg kbdtap;
	initial kbdtap = 0;
	always @(posedge clk) if (kbdtap) begin
		if (sys.core.io.qsc.g_ch[2].u_ch.tx_push)
			$display("[%0d ms] C> %02x", cyc / 50000, sys.core.io.qsc.g_ch[2].u_ch.wdata);
		if (sys.core.io.qsc.g_ch[3].u_ch.tx_push)
			$display("[%0d ms] D> %02x", cyc / 50000, sys.core.io.qsc.g_ch[3].u_ch.wdata);
		if (sys.core.io.qsc.g_ch[2].u_ch.rx_done)
			$display("[%0d ms] <C %02x", cyc / 50000, sys.core.io.qsc.g_ch[2].u_ch.rx_new[7:0]);
		if (sys.mouse.tx_start)
			$display("[%0d ms] <D %02x", cyc / 50000, sys.mouse.tx_data);
	end

	// the console as it leaves on the UART
	wire [7:0] con_data;
	wire       con_valid;
	vax_uart_rx #(.CLKS(50000000 / 9600)) con_rx (
		.clk(clk), .rst(1'b0), .rxd(uart_txd), .data(con_data), .valid(con_valid)
	);

	always @(posedge clk) begin
		cyc <= cyc + 1;
		if (leds != leds_q) begin
			leds_q <= leds;
			last_out <= cyc;
			$display("\n[%0d.%03d ms] LED %02x", cyc / 50000, (cyc / 50) % 1000, leds);
		end
		if (con_valid) begin
			$write("%c", con_data);
			$fflush;
			tail <= {tail[15:0], con_data};
			last_out <= cyc;
			if ({tail[15:0], con_data} == ">>>")
				prompt <= 1'b1;
		end
	end

endmodule

`default_nettype wire
