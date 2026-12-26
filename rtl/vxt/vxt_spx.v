// vxt_spx.v - SPX colour board registers (all of 0x39000000-0x39FFFFFF
// except the Bt459 at 0x39B10000).
//
// Here:
//   0x39BC0000-0x39BFFFFF  option ROM, word i at +4i in <15:0> (read from
//                          the ROM image through rom_*), board register in
//                          <31:16>: <31> scanproc test output, <30> 1,
//                          <29:20> 0, <19:17> monitor code
//   0x39B00100-0x39B001FF  timing (TBC 0x100-0x11C stored, the rest read
//                          0); 0x100 reads with bits 14 and 16 inverted on
//                          every read (raster status)
//   0x39302100 (read)      major ID in <31:28> while TBC 0x10 holds 0x400
//                          (the probe value; other values with bit 10 set
//                          are normal formats and STATUS reads through)
// Everything else goes to the engine port (see vxt_spx_stub). Writes to
// TBC 0x10 and 0x0C are also seen here: 0x10 for the ID, 0x0C bit
// 4 (scanproc reset) drops <31> of the board register while it is set and
// 256 clocks longer.
//
// The timing registers hold H/V pairs (hi << 16 | lo):
//   0x104 hsync end + 2, hsync start + 2 (4-pixel units, from the first
//         active pixel)       0x10C h total - 1, h active - 1 (units)
//   0x110 vsync end - 1, vsync start - 1 (lines)
//   0x114 v total - 1, v active - 1
// geom gives vxt_video's compare points (h active, hsync start, hsync end,
// h total - 1, the same in lines), geom_ok when they are consistent.
//
// LCSPX = 1 (VAXstation 4000 board): no ID probe; 0x100 has no raster
// status bits but <5> run, <17> line counter bit 0, <18> in vertical sync,
// <2:0> requests, cleared at vertical blank finish while <3> is set.  The
// counter steps on line, from 0 when run is set; 0x110 holds vsync start
// and finish, 0x114 vblank start and finish (the last line), as lines.
// vbs and vbf pulse as the vblank start line ends and as the counter
// wraps.  lego pulses with vbs while requests <1:0> are pending: the LEGO
// table (0x118: <10:0> entries, <23:16> pixels to skip) starts at pixel
// lg_adr, below the active display.
//
// CPU side: stb is the latched strobe for this window; ack is one clock
// per reference. The CPU's strobe is low for at least two clocks between
// references (vxt_io latches it), longer than the cache's acknowledge
// outlasts its strobe, so a new reference never sees the last one's ack;
// the other masters' acknowledges on rom_ack must not hold it off.
`default_nettype none

module vxt_spx #(
    parameter [3:0] MAJOR = 4'd0,
    parameter       LCSPX = 0
) (
    input  wire        clk,
    input  wire        reset,

    input  wire        stb,
    input  wire        we,
    input  wire [23:2] adr,
    input  wire [3:0]  sel,
    input  wire [31:0] wdat,
    output reg  [31:0] rdat,
    output reg         ack,

    input  wire [2:0]  mon,

    // option ROM image (16-bit words)
    output wire        rom_stb,
    output wire [15:0] rom_adr,
    input  wire [15:0] rom_rdat,
    input  wire        rom_ack,

    // engine register bus
    output wire        eng_sel,
    output wire        eng_wr,
    output wire [23:2] eng_addr,
    output wire [3:0]  eng_be,
    output wire [31:0] eng_wdata,
    input  wire [31:0] eng_rdata,
    input  wire        eng_ack,

    input  wire        line,
    output reg         vbs,
    output reg         vbf,
    output reg         lego,
    output reg  [21:0] lg_adr,
    output wire [10:0] lg_n,

    output reg         geom_ok,
    output reg  [95:0] geom
);
    // ------------------------------------------------------------ decode
    localparam [1:0] R_ENG = 2'd0, R_ROM = 2'd1, R_TIM = 2'd2, R_ID = 2'd3;

    reg         fb_id;              // TBC 0x10 holds exactly 0x400 (the ID probe)
    reg  [1:0]  rgn;
    always @* begin
        if (adr[23:18] == 6'b101111)
            rgn = R_ROM;
        else if (adr[23:8] == 16'hB001)
            rgn = R_TIM;
        else if (adr[23:2] == 22'h0C0840 && !we && fb_id && LCSPX == 0)
            rgn = R_ID;
        else
            rgn = R_ENG;
    end

    reg         done;               // answered, strobe still up
    reg         reg_ack;
    reg  [31:0] reg_rdat;
    wire        live = stb && !done;

    assign rom_stb   = live && rgn == R_ROM && !we;
    assign rom_adr   = adr[17:2];
    assign eng_sel   = live && rgn == R_ENG;
    assign eng_wr    = we;
    assign eng_addr  = adr;
    assign eng_be    = sel;
    assign eng_wdata = wdat;

    reg         sp_out, sp_rst;
    reg  [7:0]  sp_cnt;
    wire [15:0] board = {sp_out, 1'b1, 10'd0, mon, 1'b0};

    always @* begin
        case (rgn)
        R_ENG:   begin ack = live && eng_ack; rdat = eng_rdata; end
        R_ROM:   begin ack = live && (we ? reg_ack : rom_ack);
                       rdat = {board, rom_rdat}; end
        default: begin ack = live && reg_ack; rdat = reg_rdat; end
        endcase
        if (we) rdat = 32'd0;
    end

    initial done = 1'b0;
    always @(posedge clk)
        if (reset)
            done <= 1'b0;
        else if (ack)
            done <= 1'b1;
        else if (!stb)
            done <= 1'b0;

    // --------------------------------------------------------- registers
    reg  [31:0] t [0:7];            // 0x100-0x11C
    reg         tog;
    reg  [10:0] ln;                 // line counter
    wire [10:0] ln_n  = (ln >= t[5][26:16]) ? 11'd0 : ln + 11'd1;
    wire        in_vs = t[0][5] && ln >= t[4][10:0] && ln < t[4][26:16];
    wire [31:0] t0_rd = (LCSPX != 0) ? {t[0][31:19], in_vs, ln[0], t[0][16:0]}
                                     : t[0] ^ {15'd0, tog, 1'b0, tog, 14'd0};
    wire        loc = live && !reg_ack && (rgn == R_TIM || rgn == R_ID ||
                      (rgn == R_ROM && we));
    wire        eng_w = eng_sel && we && adr[23:8] == 16'hB000;
    integer i;

    always @(posedge clk) begin
        reg_ack <= 1'b0;
        vbs     <= 1'b0;
        vbf     <= 1'b0;
        lego    <= 1'b0;
        if (reset) begin
            for (i = 0; i < 8; i = i + 1) t[i] <= 32'd0;
            tog    <= 1'b0;
            ln     <= 11'd0;
            fb_id  <= 1'b0;
            sp_out <= 1'b1;
            sp_cnt <= 8'd0;
            sp_rst <= 1'b0;
        end else begin
            if (sp_cnt != 8'd0 && !sp_rst) begin
                sp_cnt <= sp_cnt - 8'd1;
                if (sp_cnt == 8'd1) sp_out <= 1'b1;
            end
            if (eng_w && !eng_ack) begin
                if (adr[7:2] == 6'h04 && sel[1:0] == 2'b11) fb_id <= wdat[15:0] == 16'h0400;
                if (adr[7:2] == 6'h03 && sel[0]) begin
                    sp_rst <= wdat[4];
                    if (wdat[4]) sp_out <= 1'b0;
                    if (wdat[4] || sp_rst) sp_cnt <= 8'hFF;
                end
            end
            if (LCSPX != 0 && line && t[0][5]) begin
                ln  <= ln_n;
                vbs <= ln == t[5][10:0];
                lego <= ln == t[5][10:0] && t[0][3] && t[0][1:0] != 2'd0;
                if (ln >= t[5][26:16]) begin
                    vbf <= 1'b1;
                    if (t[0][3]) t[0][2:0] <= 3'd0;
                end
            end
            if (loc) begin
                reg_ack <= 1'b1;
                if (rgn == R_ID)
                    reg_rdat <= {MAJOR, 28'd0};
                else if (adr[7:5] == 3'd0) begin
                    reg_rdat <= (adr[4:2] == 3'd0) ? t0_rd : t[adr[4:2]];
                    if (adr[4:2] == 3'd0 && !we) tog <= ~tog;
                    if (we) begin
                        if (sel[0]) t[adr[4:2]][7:0]   <= wdat[7:0];
                        if (sel[1]) t[adr[4:2]][15:8]  <= wdat[15:8];
                        if (sel[2]) t[adr[4:2]][23:16] <= wdat[23:16];
                        if (sel[3]) t[adr[4:2]][31:24] <= wdat[31:24];
                        // run set: the frame starts over
                        if (adr[4:2] == 3'd0 && sel[0] && wdat[5] && !t[0][5]) ln <= 11'd0;
                    end
                end else
                    reg_rdat <= 32'd0;
            end
        end
    end

    // ---------------------------------------------------------- geometry
    wire [11:0] hss = {t[1][9:0], 2'b00} - 12'd8;
    wire [11:0] hse = {t[1][25:16], 2'b00} - 12'd8;
    wire [11:0] hte = {t[3][25:16], 2'b00} + 12'd3;
    wire [11:0] ha  = {t[3][9:0], 2'b00} + 12'd4;
    wire [11:0] vss = t[4][11:0] + 12'd1;
    wire [11:0] vse = t[4][27:16] + 12'd1;
    wire [11:0] vte = t[5][27:16];
    wire [11:0] va  = t[5][11:0] + 12'd1;

    // expect: 1 DSP (12 x 12) with LCSPX, none without
    wire [23:0] lg_p = ha * va;
    assign lg_n = t[6][10:0];
    always @(posedge clk)
        lg_adr <= (LCSPX != 0) ? lg_p[21:0] + {14'd0, t[6][23:16]} : 22'd0;

    always @(posedge clk) begin
        geom    <= {ha, hss, hse, hte, va, vss, vse, vte};
        geom_ok <= (ha == 12'd1024 || ha == 12'd1280) &&
                   hss > ha && hse > hss && hte >= hse &&
                   va > 12'd0 && va <= 12'd1024 && vss >= va && vse > vss && vte >= vse;
    end
endmodule

`default_nettype wire
