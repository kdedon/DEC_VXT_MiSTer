//============================================================================
//  vxt_lpt.v - the VXT 2000 parallel printer port, with a loopback
//  connector fitted.
//
//  The address map (vxt_sysmap) holds the two byte latches; this module is
//  the pin side behind them:
//    200C3000  data: written to D7-D0, read back from the pins.
//    200C2000  write: control outputs, bits 3:0 = SELECTIN, INIT, AUTOFD,
//              STROBE as register bits; bits 0, 1 and 3 are inverted at
//              the pins.
//              read: bits 3:0 the control pin levels, bits 7:4 the status
//              inputs.
//  ACK goes to the QSC's I/O0c pin; the ROM takes the port interrupt as a
//  change of state there.
//
//  Loopback connector: D3-D0 drive the status inputs (read bits 7:4), D4
//  drives ACK, inverted (ACK is high while the data latch is 0 after
//  reset). The ROM's test only needs ACK to change when the data goes
//  FF, 00, FF, so the ACK line and its polarity are a choice.
//
//  SPDX-License-Identifier: BSD-2-Clause
//============================================================================

`default_nettype none

module vxt_lpt (
	input  wire [7:0] data_q,       // 200C3000 latch
	input  wire [7:0] ctl_q,        // 200C2000 latch
	output wire [7:0] data_rd,      // 200C3000 read
	output wire [7:0] ctl_rd,       // 200C2000 read
	output wire       ack           // to QSC I/O0c
);

	wire [3:0] ctl_pin = ctl_q[3:0] ^ 4'b1011;

	assign data_rd = data_q;
	assign ctl_rd  = { data_q[3:0], ctl_pin };
	assign ack     = ~data_q[4];

endmodule

`default_nettype wire
