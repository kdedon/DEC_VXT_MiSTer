//============================================================================
//  vxt_vtnet.v - QSC channel A on vt-netd's serial-bridge ring in DDRAM.
//
//  One port (label "vxt0", 8N1 at the console rate). The port is on while
//  `sel` is set; vt-netd serves it once it answers the epoch (`present`).
//  Until then the line stays on the MiSTer UART.
//
//    TxD -> rx at CLKS -> ring TX      hold: TX FIFO nearly full
//    RxD <- tx at CLKS <- ring RX      (paced at the line rate)
//
//  A TxD low for two frames counts as one break; each peer break holds
//  RxD low for BRK_CLKS.
//
//  Part of the MiSTer port of r-vax (VAX CPU in Verilog by Anders Magnusson).
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_vtnet #(
	parameter        CLKS      = 5208,       // bit period in clocks
	parameter [31:0] BAUD      = 9600,
	parameter        PASS_CLKS = 12500,      // 250 us at 50 MHz
	parameter        BRK_CLKS  = 12500000,   // 250 ms at 50 MHz
	parameter        SZ        = 2,          // 4 KB per direction
	parameter [28:0] BASE      = 29'h060A_0000
) (
	input  wire        clk,
	input  wire        rst_n,      // power-up
	input  wire        hold,       // user reset: a new epoch on release
	input  wire        sel,        // port on
	input  wire  [3:0] mode,       // descriptor +6
	output wire        present,    // vt-netd answers
	output wire        on,         // the line is on the ring

	input  wire        txd,        // QSC TxD
	output wire        rxd,        // to QSC RxD
	output wire        tx_hold,    // to the QSC transmitter

	input  wire        ddr_busy,
	output wire  [7:0] ddr_burstcnt,
	output wire [28:0] ddr_addr,
	input  wire [63:0] ddr_dout,
	input  wire        ddr_dout_ready,
	output wire        ddr_rd,
	output wire [63:0] ddr_din,
	output wire  [7:0] ddr_be,
	output wire        ddr_we
);
	assign on = sel && present;

	// a break sent by the guest: counted once, and the receiver sees mark
	// from 9.75 bits on so the break's end is not taken for a byte
	localparam integer BRK_DET = 20 * CLKS;
	localparam integer BRK_MRK = 39 * CLKS / 4;
	reg [31:0] lo_t;
	reg        tx_brk;
	always @(posedge clk) begin
		tx_brk <= 1'b0;
		if (!rst_n || txd) lo_t <= 32'd0;
		else if (lo_t != BRK_DET) begin
			lo_t <= lo_t + 32'd1;
			tx_brk <= lo_t == BRK_DET - 1;
		end
	end

	wire [7:0] tx_data, rx_data;
	wire       tx_valid, tx_space, rx_valid, rx_brk;
	vax_uart_rx #(.CLKS(CLKS)) urx (
		.clk(clk), .rst(!rst_n), .rxd(txd || lo_t >= BRK_MRK), .data(tx_data), .valid(tx_valid)
	);

	// the rx above cannot wait: hold the QSC with room for the frame in flight
	assign tx_hold = !tx_space;

	// RX: a frame per byte, a break after the current frame
	reg        rtx_start, brk_req;
	reg [31:0] brk_t;
	wire       rtx_busy, rtx_line;
	wire       brk_on   = brk_t != 32'd0;
	wire       rx_ready = !rtx_busy && !rtx_start && !brk_on && !brk_req;
	always @(posedge clk) begin
		rtx_start <= rx_valid && rx_ready;
		if (!rst_n) begin
			brk_req <= 1'b0; brk_t <= 32'd0;
		end else begin
			if (rx_brk) brk_req <= 1'b1;
			if (brk_on) brk_t <= brk_t - 32'd1;
			else if (brk_req && !rtx_busy && !rtx_start) begin
				brk_req <= 1'b0; brk_t <= BRK_CLKS;
			end
		end
	end
	reg [7:0] rtx_byte;
	always @(posedge clk) if (rx_valid && rx_ready) rtx_byte <= rx_data;
	vax_uart_tx #(.CLKS(CLKS)) utx (
		.clk(clk), .rst(!rst_n), .data(rtx_byte), .start(rtx_start),
		.busy(rtx_busy), .txd(rtx_line)
	);
	assign rxd = rtx_line && !brk_on;

	wire       r_ready, r_dcd, r_ri, r_cts, r_dsr;
	wire [7:0] r_epoch, r_state;
	wire [15:0] r_listen;
	mstr_serial_ring #(
		.N(1), .SZ(SZ), .PASS_CLKS(PASS_CLKS), .TAG(32'h3254_5856), .BASE(BASE)   // "VXT2"
	) ring (
		.clk(clk), .rst_n(rst_n), .hold(hold), .present(present), .epoch(r_epoch),
		.model(64'h0000_0030_3031_5456),                                          // "VT100"
		.nports(5'd1),
		.dtr(1'b1), .rts(1'b1), .tx_brk(tx_brk), .mode(sel ? mode : 4'd0),
		.rate(BAUD), .framing(8'h48), .geom(32'd0), .noscr(1'b0), .sgeom(128'd0),
		.label(64'h0000_0000_3074_7876),                                          // "vxt0"
		.tx_valid(tx_valid), .tx_data(tx_data), .tx_ready(r_ready), .tx_space(tx_space),
		.rx_valid(rx_valid), .rx_data(rx_data), .rx_ready(rx_ready), .rx_brk(rx_brk),
		.dcd(r_dcd), .ri(r_ri), .cts(r_cts), .dsr(r_dsr), .state(r_state), .listen_port(r_listen),
		.ddr_busy(ddr_busy), .ddr_burstcnt(ddr_burstcnt), .ddr_addr(ddr_addr),
		.ddr_dout(ddr_dout), .ddr_dout_ready(ddr_dout_ready), .ddr_rd(ddr_rd),
		.ddr_din(ddr_din), .ddr_be(ddr_be), .ddr_we(ddr_we)
	);

endmodule

`default_nettype wire
