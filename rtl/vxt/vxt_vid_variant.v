// VXT 2000 display variant decode (OSD selection to video options).
//
// variant:
//   0  VX20A-AA  8-plane colour     1280x1024 72 Hz  (54-20470-01, VR320)
//   1  VX20A-AA  8-plane greyscale  1280x1024 72 Hz  (54-20470-01, VRM17/VR319)
//   2  VX20A-AB  8-plane colour     1024x768  72 Hz  (54-20470-02, VR326/VRC16)
//   3  VX20A-AC  2-plane mono       1280x1024 72 Hz  (54-20532-03, VRM17/VR319; VX227)
//   4  VX20A-AD  2-plane mono       1024x864  60 Hz  (54-20532-04, VR315)
//   5  VX225     2-plane mono       1024x768  72 Hz
//   6-7 as 0
// rb selects reduced blanking for the 1280x1024 modes (pixel clock
// 109.28 MHz instead of 130.808 MHz). vmode is also the pixel clock
// select: 0 130.808, 1 109.28, 2 74.37, 3 69.20 MHz.
`default_nettype none

module vxt_vid_variant (
    input  wire [2:0] variant,
    input  wire       rb,
    output reg  [1:0] vmode,
    output reg        planes2,
    output reg        grey,
    output reg        hires     // 1280x1024
);
    always @(*) begin
        case (variant)
        3'd1:    {hires, planes2, grey} = 3'b101;
        3'd2:    {hires, planes2, grey} = 3'b000;
        3'd3:    {hires, planes2, grey} = 3'b111;
        3'd4:    {hires, planes2, grey} = 3'b011;
        3'd5:    {hires, planes2, grey} = 3'b011;
        default: {hires, planes2, grey} = 3'b100;
        endcase
        if (hires)
            vmode = rb ? 2'd1 : 2'd0;
        else
            vmode = (variant == 3'd4) ? 2'd3 : 2'd2;
    end
endmodule

`default_nettype wire
