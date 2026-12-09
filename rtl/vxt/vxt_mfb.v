// VXT 2000 built-in mono video (VMONO, "mfb"): RAMDAC and cursor registers
// at 200B0080-200B01BF. The timing registers (200B0000-0050) and the ID
// (200B0190) are in vxt_sysmap.
//
// CPU side (longword registers, data in bits 7:0 unless noted):
//   +080-0BC cursor chip, DC503 (PCC) register layout:
//   +080 command (15:0): 1000 load, 0008 force B, 0004 enable B,
//        0002 force A, 0001 enable A; the other bits are stored only
//   +084 cursor X, +088 cursor Y (11:0)
//   +0BC pattern port (15:0, write only), 32 words: 16 rows of plane B,
//        then 16 rows of plane A (the reverse of the DC503 order), bit 0
//        leftmost; the index restarts at every command write
// The 16x16 cursor is drawn by vxt_video from cur_* (image written through
// cur_we/cur_wa/cur_wd).
//   +180 RAMDAC address
//   +184 colour palette: R, G, B cycles, then the address advances
//   +188 control registers at address 4-7: read mask, blink mask, command,
//        test (Bt458 layout)
//   +18C overlay colours 0-3, R, G, B cycles like the palette
//   +194 (1:0) and +198 (7:0): written from the NVR, stored only
// Writing the address resets the R, G, B cycle. The palette holds 16
// entries (address bits 3:0).
//
// Pixel colours (green, the mono monitor's input): fg for a 1 bit, bg for a
// 0 bit, after the read mask. Power-up palette: entry 0 black, 1-15 white,
// read mask FF, so the frame buffer shows white on black even when the
// ROM leaves the RAMDAC alone (it does on a 1024x768 display without the
// option board).
//
// Not modelled: cursor regions and crosshair, blink, overlays on the screen.
`default_nettype none

module vxt_mfb (
    input  wire        clk,
    input  wire        reset,
    input  wire        sel,
    input  wire        wr,
    input  wire [8:2]  addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         ack,

    output wire [7:0]  fg,
    output wire [7:0]  bg,
    output reg  [15:0] cur_cmd,
    output reg  [11:0] cur_x,
    output reg  [11:0] cur_y,
    output wire        cur_we,
    output wire [4:0]  cur_wa,
    output wire [15:0] cur_wd
);
    localparam [6:0] A_CCMD = 7'h20, A_CX = 7'h21, A_CY = 7'h22, A_CDAT = 7'h2F,
                     A_ADDR = 7'h60, A_PAL = 7'h61, A_CTL = 7'h62, A_OVL = 7'h63,
                     A_194 = 7'h65, A_198 = 7'h66;

    wire acc = sel & ~ack;
    wire wb  = acc & wr & be[0];
    wire rd  = acc & ~wr;
    wire [7:0] d = wdata[7:0];

    reg [23:0] pal [0:15];
    reg [23:0] ovl [0:3];
    reg  [7:0] ra, rmask, bmask, cmd, test;
    reg  [1:0] cyc;
    reg [15:0] r_t;             // R, G of an entry being written
    reg  [4:0] cidx;
    reg  [1:0] r194;
    reg  [7:0] r198;

    assign cur_we = acc && wr && addr == A_CDAT;
    assign cur_wa = cidx;
    assign cur_wd = wdata[15:0];

    wire pal_acc = acc && (addr == A_PAL || addr == A_OVL);
    wire [23:0] ent = (addr == A_OVL) ? ovl[ra[1:0]] : pal[ra[3:0]];
    wire [7:0] comp = (cyc == 2'd0) ? ent[23:16] : (cyc == 2'd1) ? ent[15:8] : ent[7:0];

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1)
                pal[i] <= (i == 0) ? 24'h000000 : 24'hFFFFFF;
            for (i = 0; i < 4; i = i + 1)
                ovl[i] <= 24'h000000;
            ra <= 8'd0; cyc <= 2'd0;
            rmask <= 8'hFF; bmask <= 8'h00; cmd <= 8'h40; test <= 8'h00;
            cur_cmd <= 16'd0; cur_x <= 12'd0; cur_y <= 12'd0; cidx <= 5'd0;
            r194 <= 2'd0; r198 <= 8'd0;
        end else begin
            if (pal_acc && (wr ? be[0] : 1'b1)) begin
                if (wr && cyc == 2'd0) r_t[15:8] <= d;
                if (wr && cyc == 2'd1) r_t[7:0]  <= d;
                if (wr && cyc == 2'd2) begin
                    if (addr == A_OVL) ovl[ra[1:0]] <= {r_t, d};
                    else               pal[ra[3:0]] <= {r_t, d};
                end
                if (cyc == 2'd2) begin
                    cyc <= 2'd0;
                    ra  <= ra + 8'd1;
                end else
                    cyc <= cyc + 2'd1;
            end
            if (wb && addr == A_ADDR) begin
                ra  <= d;
                cyc <= 2'd0;
            end
            if (wb && addr == A_CTL)
                case (ra[2:0])
                3'd4:    rmask <= d;
                3'd5:    bmask <= d;
                3'd6:    cmd   <= d;
                3'd7:    test  <= d;
                default: ;
                endcase
            if (acc && wr && addr == A_CCMD) begin
                cur_cmd <= wdata[15:0];
                cidx    <= 5'd0;
            end
            if (acc && wr && addr == A_CX) cur_x <= wdata[11:0];
            if (acc && wr && addr == A_CY) cur_y <= wdata[11:0];
            if (cur_we) cidx <= cidx + 5'd1;
            if (wb && addr == A_194) r194 <= d[1:0];
            if (wb && addr == A_198) r198 <= d;
        end
    end

    always @(posedge clk) begin
        ack <= reset ? 1'b0 : acc;
        if (rd)
            case (addr)
            A_CCMD:  rdata <= {16'd0, cur_cmd};
            A_CX:    rdata <= {20'd0, cur_x};
            A_CY:    rdata <= {20'd0, cur_y};
            A_ADDR:  rdata <= {24'd0, ra};
            A_PAL,
            A_OVL:   rdata <= {24'd0, comp};
            A_CTL:   rdata <= {24'd0, (ra[2:0] == 3'd4) ? rmask :
                                      (ra[2:0] == 3'd5) ? bmask :
                                      (ra[2:0] == 3'd6) ? cmd :
                                      (ra[2:0] == 3'd7) ? test : 8'd0};
            A_194:   rdata <= {30'd0, r194};
            A_198:   rdata <= {24'd0, r198};
            default: rdata <= 32'd0;
            endcase
    end

    wire [23:0] e0 = pal[0];
    wire [23:0] e1 = pal[{3'd0, rmask[0]}];
    assign bg = e0[15:8];
    assign fg = e1[15:8];
endmodule

`default_nettype wire
