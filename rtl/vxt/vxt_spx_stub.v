// vxt_spx_stub.v - stand-in for the SPX drawing engine, with the ports of
// vxt_spx_engine (vxt_io parameter SPX_ENGINE = 0).
//
// Engine port, as vxt_spx and vxt_spx_mem drive it:
//   register bus (clk): sel, wr, addr[24:2] (offset from 0x38000000; the
//     stub sees only 0x39xxxxxx: vxt_spx_mem takes the frame buffer),
//     be, wdata; rdata, ack (sel holds until ack). It carries every SPX
//     reference except the Bt459 (0x39B1xxxx), the timing registers
//     (0x39B00100-1FF), the option ROM / board register (0x39BC0000 up)
//     and the major ID read (0x39302100 while 0x39B00010 bit 10 is set):
//     the scanproc windows 0x39000000-0x393FFFFF, TBC registers
//     0x39B00000-0FF and the FIFO RAM 0x39B20000 up.
//   tick: one clock at the start of each vertical blank.
//   busy, irq: engine state.
//   frame buffer (clk): a 64-bit Avalon master into the frame buffer
//     (fb_addr in 8-byte words), served in order.
//
// The stub stores what is written (512 longwords: 256 scanproc registers
// aliased as simh decodes them, 256 TBC registers) and reads it back,
// except: scanproc STATUS (0x100) reads 0x300 (done, ready), TBC 0x14
// reads its value masked with 0x00888810, 0x18 reads 2 (done), the FIFO
// counts read 0x4000 bytes free and the FIFO RAM reads 0. It never draws
// and is never busy.
`default_nettype none

module vxt_spx_stub (
    input  wire        clk,
    input  wire        reset,

    input  wire        sel,
    input  wire        wr,
    input  wire [24:2] addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         ack,
    output wire        busy,
    output wire        irq,
    input  wire        tick,
    input  wire [1:0]  speed,

    output wire        fb_rd,
    output wire        fb_we,
    output wire [21:0] fb_addr,
    output wire [7:0]  fb_burstcnt,
    output wire [63:0] fb_din,
    output wire [7:0]  fb_be,
    input  wire        fb_busy,
    input  wire [63:0] fb_dout,
    input  wire        fb_dout_ready,

    output wire        dbg_unk_mpc,
    output wire [15:0] dbg_mpc,
    output wire        dbg_unk_reg,
    output wire [24:2] dbg_reg_addr
);
    assign dbg_unk_mpc  = 1'b0;
    assign dbg_mpc      = 16'd0;
    assign dbg_unk_reg  = 1'b0;
    assign dbg_reg_addr = 23'd0;
    assign busy = 1'b0;
    assign irq  = 1'b0;
    assign fb_rd = 1'b0;
    assign fb_we = 1'b0;
    assign fb_addr = 22'd0;
    assign fb_burstcnt = 8'd1;
    assign fb_din = 64'd0;
    assign fb_be = 8'd0;

    wire        tbc  = addr[23:16] == 8'hB0;
    wire        fram = addr[23:20] == 4'hB && !tbc;
    wire [8:0]  ra   = {tbc, addr[9:2]};

    (* ramstyle = "M10K" *) reg [31:0] r [0:511];
    reg  [31:0] q;
    wire        go = sel && !ack;
    always @(posedge clk) begin
        if (go && wr && !fram) begin
            if (be[0]) r[ra][7:0]   <= wdata[7:0];
            if (be[1]) r[ra][15:8]  <= wdata[15:8];
            if (be[2]) r[ra][23:16] <= wdata[23:16];
            if (be[3]) r[ra][31:24] <= wdata[31:24];
        end
        q <= r[ra];
    end

    reg [8:0] ra_q;
    reg       fram_q;
    always @(posedge clk) begin
        ack    <= go && !reset;
        ra_q   <= ra;
        fram_q <= fram;
    end

    always @* begin
        rdata = q;
        if (fram_q)
            rdata = 32'd0;
        else if (ra_q == 9'h040)
            rdata = 32'h00000300;
        else if (ra_q == 9'h105)
            rdata = q & 32'h00888810;
        else if (ra_q == 9'h106)
            rdata = 32'h00000002;
        else if (ra_q[8] && ra_q[7:3] >= 5'h02 && ra_q[7:3] <= 5'h05 && ra_q[2:0] == 3'd3)
            rdata = 32'h00004000;
    end
endmodule

`default_nettype wire
