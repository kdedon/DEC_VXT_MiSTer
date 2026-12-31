// The machine's Ethernet address: 08-00-2B and the low three bytes of the address
// MiSTer's Main uses. Main tells it only seconds after the core has started, and the
// ROM and VMS read ours early: the CPU waits in reset for it, 3 s at most (then
// 08-00-2B-00-00-00). It then stays the same until the core is loaded again; without
// one, because Network was off or Main was late, a Reset with Network on asks again.
`default_nettype none
module net_mac #(
	parameter CLK_HZ = 50000000
) (
	input  wire        clk,
	input  wire        rst,                 // power-up
	input  wire        run,                 // nothing else holds the CPU: count
	input  wire        hold,                // Reset
	input  wire  [2:0] iface,               // 0 off, 3 wlan0
	input  wire        main_mac_ok,
	input  wire [47:0] main_mac,
	output wire [47:0] mac,
	output reg         ok
);
	localparam [27:0] TMO = 3 * CLK_HZ;
	reg  [23:0] lo;
	reg  [27:0] n;
	initial begin ok = 1'b0; lo = 24'd0; n = 28'd0; end
	assign mac = {24'h08002B, lo};

	// The store in DDR3 may hold an address from an earlier core. Main's own starts
	// with 02-4D; that of wlan0 with anything but ours
	wire        good = main_mac_ok && (iface == 3'd3 ? main_mac[47:24] != 24'h08002B : main_mac[47:32] == 16'h024D);
	always @(posedge clk)
		if (rst) begin
			ok <= 1'b0; lo <= 24'd0; n <= 28'd0;
		end else if (!ok) begin
			if (iface != 3'd0 && good) begin
				lo <= main_mac[23:0];
				ok <= 1'b1;
			end else if (run) begin
				n <= n + 28'd1;
				if (iface == 3'd0 || n == TMO) ok <= 1'b1;
			end
		end else if (hold && iface != 3'd0 && lo == 24'd0) begin
			ok <= 1'b0; n <= 28'd0;             // Main then gives its own address again
		end
endmodule
`default_nettype wire
