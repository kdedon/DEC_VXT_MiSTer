// Two-flop synchronizer for one level signal. The source must be a register.
`default_nettype none

module vxt_vid_sync (
    input  wire clk,
    input  wire d,
    output wire q
);
    (* useioff = 0 *) (* PRESERVE *)
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION \"FORCED IF ASYNCHRONOUS\"" *)
    reg [1:0] s;
    always @(posedge clk) s <= {s[0], d};
    assign q = s[1];
endmodule

`default_nettype wire
