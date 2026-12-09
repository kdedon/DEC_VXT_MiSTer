// unit_top.v - unit test top: keyboard translator.
`default_nettype none
module unit_top (
	input         clk,
	input         rst,
	input  [10:0] ps2_key,
	input         kbd_es,
	output  [7:0] kbd_data,
	output        kbd_valid
);
	vax_kbd kbd (
		.clk(clk), .rst(rst), .ps2_key(ps2_key), .layout_es(kbd_es),
		.data(kbd_data), .valid(kbd_valid)
	);
endmodule
`default_nettype wire
