// VXT 2000 video: raster timing and framebuffer fetch.
//
// Framebuffer: 8 bits per pixel, linear, one byte per pixel, stride equal
// to the active width; pixel (x,y) at byte fb_base + y*width + x,
// little-endian within a longword (pixel 4n in bits 7:0).
//
// vmode selects the raster (pixel clock supplied on clk_pix):
//   0  1280x1024 72 Hz  130.808 MHz  h 1280/32/160/224  v 1024/3/3/33
//   1  1280x1024 72 Hz  109.28 MHz   h 1280/48/32/80    v 1024/3/7/20
//      (reduced blanking, same active area, for <=110 MHz pixel clocks)
//   2  1024x768  72 Hz   74.37 MHz   h 1024/16/128/128  v 768/1/6/22
//   3  1024x864  60 Hz   69.20 MHz   h 1024/12/128/116  v 864/0/3/34
// (active/front porch/sync/back porch). hs/vs are active high.
// vmode is sampled while reset is high; change it only under reset.
//
// Fetch (clk): at the start of line n the raster asks for line n+1; the
// fetch engine reads it into the other half of a two-line buffer in
// bursts of up to BURST acks, so a whole line time is available.
// DMA port: dma_req, dma_addr and dma_burst are held until the
// dma_burst-th dma_ack; each dma_ack returns, in order, one longword in
// dma_rdata[31:0] (mono) or two (colour, the lower address in bits 31:0;
// dma_addr is then even); dma_req then drops for at least one cycle
// before the next burst.
// fetch_late is set (sticky) when a line request arrives before the
// previous line was fetched.
//
// mono (sampled with vmode): the VXT's built-in mono frame buffer, 1 bit
// per pixel, pixel x in bit x[4:0] of longword x[10:5] of the line (least
// significant bit leftmost), lines 128 bytes apart (256 bytes when tim
// register 0x50 bit 0 says 1280 wide); pix is fg for a 1, bg for a 0, and
// 00 while tim register 0x4C bit 1 (video on) is clear.
//
// Mono cursor (DC503 logic): 16x16, planes A and B, pixel bit =
// (frame buffer bit & ~B) ^ A, where A = force A | (enable A & plane A
// bit), B likewise; not drawn while the load bit is set. cur_wa 0-15 are
// the rows of plane B, 16-31 plane A; bit 0 leftmost. cur_x/cur_y count
// pixels/lines from the start of hsync/vsync: the cursor's top left pixel
// is at active (cur_x - hsync-to-active - CUR_DX, cur_y - vsync-to-active -
// CUR_DY), one pixel further left for ID 1 (kernel bias 372 at hsync-to-
// active 336, 243 at 208 for ID 3). That holds for monitor IDs 1 and 3
// with configuration <3> = 0, the only boards whose kernel cursor bias (K:3AC20) follows the timing
// registers (it adds the NVR centring the ROM applies to the raster).
// For the others the kernel's bias does not depend on the timing, so the
// cursor sits at a fixed offset from the active area: with <3> = 1
// (K:3ACAC, NVR byte 0x134 not 'U')
//   ID 1: 204,37  3/B: 276,29  5: 112,33  7: 92,30  9: 192,37
//   D: 96,33  F: 80,30
// and 0,0 for any other ID (the kernel leaves the bias at 0).
//
// tim (clk) is the mono timing block, register n (offset 4n) in nibble n.
// Values are split into 4-bit nibbles, low first. Horizontal unit 16
// pixels, vertical unit one line, counted from the start of sync:
//   0x00-08 VT   lines - 2           0x0C-14 VE   active end line
//   0x18    VS   vsync lines         0x1C-20 VB   active start line
//   0x2C-30 HT   units - 2           0x34-38 HE   active end unit
//   0x3C-40 HS   hsync units         0x44-48 HB   active start unit
//   0x4C    bit 0 timing on, bit 1 video on;  0x50 bit 0 1280 wide
// While timing is off or the values are inconsistent, the vmode table
// below applies. The raster takes new values at the end of a frame.
//
// ext_geom (clk; not mono) gives the eight compare points of the raster
// (h active, hsync start, hsync end, h total - 1, then the same in lines)
// when ext_ok is set; the line stride is then the active width.
//
// Outputs (clk_pix): pix, x, y, de, hs, vs, aligned, for vxt_bt459.
//
// CDC: line requests cross as a toggle (2FF) with the line number held
// stable until the next request (one line later). The line buffer is a
// dual-clock M10K (write clk, read clk_pix). vmode is quasi-static. The
// geometry and colours derived from tim, fg and bg cross as one word
// through a toggle req/ack handshake (held until the ack returns).
`default_nettype none

module vxt_video #(
    parameter BURST    = 255,   // acks per burst, 1-255
    parameter CUR_DX   = 35,
    parameter CUR_DY   = 3
) (
    input  wire        clk,
    input  wire        reset,
    input  wire [1:0]  vmode,
    input  wire [31:2] fb_base,
    input  wire        mono,
    input  wire        scaled,      // output goes through the scaler: short h blanking at 1280
    input  wire [83:0] tim,
    input  wire [7:0]  fg,
    input  wire [7:0]  bg,
    input  wire [15:0] cur_cmd,
    input  wire [11:0] cur_x,
    input  wire [11:0] cur_y,
    input  wire        cur_we,
    input  wire [4:0]  cur_wa,
    input  wire [15:0] cur_wd,
    input  wire        cur_b3,      // configuration <3>, static
    input  wire [3:0]  mon_id,      // monitor ID (200B0190), static
    input  wire        ext_ok,
    input  wire [95:0] ext_geom,

    output reg         dma_req,
    output wire        dma_wr,
    output reg  [31:2] dma_addr,
    output wire [3:0]  dma_be,
    output wire [31:0] dma_wdata,
    output reg  [7:0]  dma_burst,
    input  wire [63:0] dma_rdata,
    input  wire        dma_ack,
    output reg         fetch_late,

    input  wire        clk_pix,
    output reg  [7:0]  pix,
    output reg  [11:0] x,
    output reg  [11:0] y,
    output reg         de,
    output reg         hs,
    output reg         vs
);
    assign dma_wr    = 1'b0;
    assign dma_be    = 4'hF;
    assign dma_wdata = 32'h0;

    // line buffer: even longwords in lb0, odd in lb1
    (* ramstyle = "M10K" *) reg [31:0] lb0 [0:511];
    (* ramstyle = "M10K" *) reg [31:0] lb1 [0:511];
    (* ramstyle = "M10K" *) reg [15:0] cram [0:31];

    always @(posedge clk) if (cur_we) cram[cur_wa] <= cur_wd;

    // ------------------------------------------------------------------
    // Mono geometry from tim (clk), as compare points from the first
    // active pixel/line: active end, sync start, sync end, total-1.
    // ------------------------------------------------------------------
    function [11:0] nib3(input integer n);
        nib3 = {tim[4*n+11 -: 4], tim[4*n+7 -: 4], tim[4*n+3 -: 4]};
    endfunction
    function [7:0] nib2(input integer n);
        nib2 = {tim[4*n+7 -: 4], tim[4*n+3 -: 4]};
    endfunction
    wire [11:0] r_vt = nib3(0),  r_ve = nib3(3);
    wire [3:0]  r_vs = tim[27:24];
    wire [7:0]  r_vb = nib2(7),  r_ht = nib2(11), r_he = nib2(13);
    wire [7:0]  r_hs = nib2(15), r_hb = nib2(17);
    wire [3:0]  r_ctl = tim[79:76];
    wire        r_wide = tim[80];

    wire [7:0]  m_hu   = r_he - r_hb;                 // active units
    wire [11:0] m_htot = {r_ht + 8'd2, 4'd0};
    wire [11:0] m_hss  = m_htot - {r_hb, 4'd0};
    wire [11:0] m_vtot = r_vt + 12'd2;
    wire [11:0] m_vss  = m_vtot - {4'd0, r_vb};
    wire        m_ok   = r_ctl[0] && r_he > r_hb && m_hu <= 8'd128 &&
                         r_ht < 8'hFD && r_ht + 8'd2 >= r_he && r_hs < r_hb &&
                         r_ve > {4'd0, r_vb} && r_vt + 12'd2 >= r_ve &&
                         {4'd0, r_vs} < r_vb && r_ve - {4'd0, r_vb} < 12'd2048;

    // geometry word: cursor (load, force/enable B/A, x, y), ok, video on,
    // fg, bg, 8 compare points
    wire [113:0] g_ras = !mono ? {ext_ok, 1'b1, 16'd0, ext_geom} :
                          {m_ok, r_ctl[1], fg, bg,
                          {m_hu, 4'd0}, m_hss, m_hss + {r_hs, 4'd0}, m_htot - 12'd1,
                          r_ve - {4'd0, r_vb}, m_vss, m_vss + {8'd0, r_vs}, m_vtot - 12'd1};
    // the scaler's input can't take 1280x1024 at its real clock: a 1360
    // clock line (16/32/32 blanking) keeps the refresh up at a lower one
    wire         g_rb  = scaled && g_ras[95:84] == 12'd1280;
    wire [142:0] g_cur = {cur_cmd[12], cur_cmd[3:0], cur_x, cur_y, g_ras[113:84],
                          g_rb ? {12'd1296, 12'd1328, 12'd1359} : g_ras[83:48],
                          g_ras[47:0]};
    reg [142:0] g_held;
    reg         g_req, g_busy;
    wire        g_ack_s;
    always @(posedge clk) begin
        if (reset) begin
            g_held <= 143'd0;
            g_req  <= 1'b0;
            g_busy <= 1'b0;
        end else if (g_busy) begin
            if (g_ack_s == g_req) g_busy <= 1'b0;
        end else if (g_cur != g_held) begin
            g_held <= g_cur;
            g_req  <= ~g_req;
            g_busy <= 1'b1;
        end
    end

    // ------------------------------------------------------------------
    // Raster (clk_pix)
    // ------------------------------------------------------------------
    wire rst_p;
    wire [1:0] vmode_p;
    vxt_vid_sync u_rst (.clk(clk_pix), .d(reset), .q(rst_p));
    vxt_vid_sync u_vm0 (.clk(clk_pix), .d(vmode[0]), .q(vmode_p[0]));
    vxt_vid_sync u_vm1 (.clk(clk_pix), .d(vmode[1]), .q(vmode_p[1]));
    wire mono_p;
    vxt_vid_sync u_mono (.clk(clk_pix), .d(mono), .q(mono_p));

    wire g_req_p;
    reg  g_ack;
    reg [142:0] g_p;
    vxt_vid_sync u_greq (.clk(clk_pix), .d(g_req), .q(g_req_p));
    vxt_vid_sync u_gack (.clk(clk), .d(g_ack), .q(g_ack_s));
    always @(posedge clk_pix) begin
        if (rst_p) begin
            g_ack <= 1'b0;
            g_p   <= 143'd0;
        end else if (g_req_p != g_ack) begin
            g_ack <= g_req_p;
            g_p   <= g_held;
        end
    end
    wire       g_ok  = g_p[113];
    wire       von_p = !mono_p || g_p[112];
    wire [7:0] fg_p  = mono_p ? g_p[111:104] : 8'hFF;
    wire [7:0] bg_p  = mono_p ? g_p[103:96]  : 8'h00;
    wire       c_load = g_p[142];
    wire [3:0] c_en   = g_p[141:138];     // force B, enable B, force A, enable A
    wire [11:0] c_x   = g_p[137:126];
    wire [11:0] c_y   = g_p[125:114];

    // the fixed modes (active/front porch/sync/back porch in the header)
    reg [11:0] t_ha, t_hss, t_hse, t_he, t_va, t_vss, t_vse, t_ve;
    always @* begin
        case (vmode_p)
        2'd0: begin
            t_ha = 12'd1280; t_hss = 12'd1312; t_hse = 12'd1472; t_he = 12'd1695;
            t_va = 12'd1024; t_vss = 12'd1027; t_vse = 12'd1030; t_ve = 12'd1062;
        end
        2'd1: begin
            t_ha = 12'd1280; t_hss = 12'd1328; t_hse = 12'd1360; t_he = 12'd1439;
            t_va = 12'd1024; t_vss = 12'd1027; t_vse = 12'd1034; t_ve = 12'd1053;
        end
        2'd2: begin
            t_ha = 12'd1024; t_hss = 12'd1040; t_hse = 12'd1168; t_he = 12'd1295;
            t_va = 12'd768;  t_vss = 12'd769;  t_vse = 12'd775;  t_ve = 12'd796;
        end
        default: begin
            t_ha = 12'd1024; t_hss = 12'd1036; t_hse = 12'd1164; t_he = 12'd1279;
            t_va = 12'd864;  t_vss = 12'd864;  t_vse = 12'd867;  t_ve = 12'd900;
        end
        endcase
    end

    reg [11:0] h_act, h_ss, h_se, h_end, v_act, v_ss, v_se, v_end;
    reg [11:0] hc, vc;
    wire frame_end = (hc >= h_end) && (vc >= v_end);

    always @(posedge clk_pix) begin
        if (rst_p || frame_end) begin
            if (!rst_p && g_ok)
                {h_act, h_ss, h_se, h_end, v_act, v_ss, v_se, v_end} <= g_p[95:0];
            else
                {h_act, h_ss, h_se, h_end, v_act, v_ss, v_se, v_end} <=
                    {t_ha, t_hss, t_hse, t_he, t_va, t_vss, t_vse, t_ve};
        end
    end

    reg        req_tg;
    reg [10:0] req_line;

    always @(posedge clk_pix) begin
        if (rst_p) begin
            hc <= 12'd0;
            vc <= 12'd0;
        end else if (hc >= h_end) begin
            hc <= 12'd0;
            vc <= (vc >= v_end) ? 12'd0 : vc + 12'd1;
        end else begin
            hc <= hc + 12'd1;
        end
    end

    wire [11:0] next_line = (vc >= v_end) ? 12'd0 : vc + 12'd1;

    // registered a clock early; the request goes out at hc 1
    reg [10:0] nl_r;
    reg        nl_ok;
    always @(posedge clk_pix) begin
        nl_r  <= next_line[10:0];
        nl_ok <= next_line < v_act;
        if (!rst_p && hc == 12'd1 && nl_ok) begin
            req_tg   <= ~req_tg;
            req_line <= nl_r;
        end
    end

    wire de0 = (hc < h_act) && (vc < v_act);
    wire hs0 = (hc >= h_ss) && (hc < h_se);
    wire vs0 = (vc >= v_ss) && (vc < v_se);

    // Cursor: in the blanking of each line, fetch the next line's plane
    // rows (B, then A) and its left edge; swap them in at the line start.
    localparam signed [13:0] C_DX = CUR_DX, C_DY = CUR_DY;
    wire       b3_p;
    wire [3:0] id_p;
    vxt_vid_sync u_b3  (.clk(clk_pix), .d(cur_b3),    .q(b3_p));
    vxt_vid_sync u_id0 (.clk(clk_pix), .d(mon_id[0]), .q(id_p[0]));
    vxt_vid_sync u_id1 (.clk(clk_pix), .d(mon_id[1]), .q(id_p[1]));
    vxt_vid_sync u_id2 (.clk(clk_pix), .d(mon_id[2]), .q(id_p[2]));
    vxt_vid_sync u_id3 (.clk(clk_pix), .d(mon_id[3]), .q(id_p[3]));
    reg        c_fix;
    reg [8:0]  c_fx;
    reg [5:0]  c_fy;
    always @* begin
        c_fix = 1'b1; c_fx = 9'd0; c_fy = 6'd0;
        if (!b3_p) begin
            if (id_p == 4'd1 || id_p == 4'd3) c_fix = 1'b0;
        end else case (id_p)
        4'h1: begin c_fx = 9'd204; c_fy = 6'd37; end
        4'h3, 4'hB: begin c_fx = 9'd276; c_fy = 6'd29; end
        4'h5: begin c_fx = 9'd112; c_fy = 6'd33; end
        4'h7: begin c_fx = 9'd92;  c_fy = 6'd30; end
        4'h9: begin c_fx = 9'd192; c_fy = 6'd37; end
        4'hD: begin c_fx = 9'd96;  c_fy = 6'd33; end
        4'hF: begin c_fx = 9'd80;  c_fy = 6'd30; end
        default: ;
        endcase
    end
    reg  signed [13:0] c_sx, c_sy, c_x0n, c_y0, c_dx;
    reg  [15:0] c_ra, c_rb, c_ran, c_rbn, cq;
    reg  [11:0] c_nl;
    reg         c_yin, c_yinn;
    reg  [3:0]  c_row;
    reg  [4:0]  c_rda;
    reg  [2:0]  c_st;
    wire signed [13:0] c_dyn = $signed({2'b0, c_nl}) - c_y0;

    always @(posedge clk_pix) cq <= cram[c_rda];

    // sync start to the next active edge; static within a frame
    reg [11:0] c_hb, c_vb;
    always @(posedge clk_pix) begin
        c_hb <= h_end + 12'd1 - h_ss;
        c_vb <= v_end + 12'd1 - v_ss;
    end

    always @(posedge clk_pix) begin
        if (rst_p) begin
            c_st  <= 3'd0;
            c_yin <= 1'b0;
            c_yinn <= 1'b0;
        end else begin
            if (c_fix) begin
                c_sx <= $signed({5'b0, c_fx});
                c_sy <= $signed({8'b0, c_fy});
            end else begin
                c_sx <= $signed({2'b0, c_hb}) + C_DX +
                        ((id_p == 4'd1) ? 14'sd1 : 14'sd0);
                c_sy <= $signed({2'b0, c_vb}) + C_DY;
            end
            if (hc == h_act) begin
                c_y0  <= $signed({2'b0, c_y}) - c_sy;
                c_x0n <= $signed({2'b0, c_x}) - c_sx;
                c_nl  <= next_line;
                c_st  <= 3'd1;
            end
            case (c_st)
            3'd1: begin
                c_yinn <= mono_p && !c_load && c_dyn >= 0 && c_dyn < 16;
                c_row  <= c_dyn[3:0];
                c_st   <= 3'd2;
            end
            3'd2: begin c_rda <= {1'b0, c_row}; c_st <= 3'd3; end
            3'd3: begin c_rda <= {1'b1, c_row}; c_st <= 3'd4; end
            3'd4: begin c_rbn <= cq;            c_st <= 3'd5; end
            3'd5: begin c_ran <= cq;            c_st <= 3'd0; end
            default: ;
            endcase
            // c_dx = hc - left edge
            if (hc >= h_end) begin
                c_yin <= c_yinn;
                c_ra  <= c_ran;
                c_rb  <= c_rbn;
                c_dx  <= -c_x0n;
            end else
                c_dx  <= c_dx + 14'sd1;
        end
    end

    wire c_in = c_yin && c_dx[13:4] == 10'd0;
    reg  ca1, cb1;
    always @(posedge clk_pix) begin
        ca1 <= c_in && (c_en[1] || (c_en[0] && c_ra[c_dx[3:0]]));
        cb1 <= c_in && (c_en[3] || (c_en[2] && c_rb[c_dx[3:0]]));
    end

    wire [8:0] lb_lw = mono_p ? {3'd0, hc[10:5]} : hc[10:2];
    wire [8:0] lb_ra = {vc[0], lb_lw[8:1]};
    reg [31:0] lb_q0, lb_q1;
    reg        lb_odd;
    wire [31:0] lb_q = lb_odd ? lb_q1 : lb_q0;
    reg [4:0]  sub1;
    reg [11:0] x1, y1;
    reg        de1, hs1, vs1;

    always @(posedge clk_pix) begin
        lb_q0  <= lb0[lb_ra];
        lb_q1  <= lb1[lb_ra];
        lb_odd <= lb_lw[0];
    end

    always @(posedge clk_pix) begin
        sub1 <= hc[4:0];
        x1   <= hc;
        y1   <= vc;
        de1  <= de0;
        hs1  <= hs0;
        vs1  <= vs0;
    end

    // the RAM output gets a clock of its own at 130.8 MHz
    reg [31:0] lb_r;
    reg [4:0]  sub2;
    reg [11:0] x2, y2;
    reg        de2, hs2, vs2, ca2, cb2;
    always @(posedge clk_pix) begin
        lb_r <= lb_q;
        sub2 <= sub1;
        x2   <= x1;
        y2   <= y1;
        de2  <= de1;
        hs2  <= hs1;
        vs2  <= vs1;
        ca2  <= ca1;
        cb2  <= cb1;
    end

    always @(posedge clk_pix) begin
        if (!von_p)
            pix <= 8'h00;
        else if (mono_p)
            pix <= ((lb_r[sub2] & ~cb2) ^ ca2) ? fg_p : bg_p;
        else case (sub2[1:0])
        2'd0:    pix <= lb_r[7:0];
        2'd1:    pix <= lb_r[15:8];
        2'd2:    pix <= lb_r[23:16];
        default: pix <= lb_r[31:24];
        endcase
        x  <= x2;
        y  <= y2;
        de <= de2;
        hs <= hs2;
        vs <= vs2;
    end

    // ------------------------------------------------------------------
    // Fetch (clk)
    // ------------------------------------------------------------------
    localparam ST_IDLE  = 2'd0;
    localparam ST_BURST = 2'd1;
    localparam ST_GAP   = 2'd2;

    wire req_s;
    vxt_vid_sync u_req (.clk(clk), .d(req_tg), .q(req_s));

    reg        req_seen;
    reg        pend;
    reg [10:0] pend_line;
    reg [1:0]  st;
    reg        buf_sel;
    reg [8:0]  widx;        // next ack of the line
    reg [7:0]  bleft;       // acks left in this burst

    // Acks per line and line stride (mono): from tim when it holds a
    // valid timing, else from vmode. Taken at the start of each line.
    reg w1280, mono_q;
    always @(posedge clk) if (reset) begin
        w1280 <= (vmode[1] == 1'b0);
        mono_q <= mono;
    end
    wire       e1280 = ext_ok ? ext_geom[95:84] == 12'd1280 : w1280;
    wire [9:0] wpl_n = !mono_q ? (e1280 ? 10'd160 : 10'd128) :
                       m_ok    ? {3'd0, m_hu[7:1]} :
                                 (w1280 ? 10'd40 : 10'd32);
    wire       wide_n = m_ok ? r_wide : w1280;
    reg  [9:0] wpl;
    wire [21:0] line_off = mono_q ? (wide_n ? {5'd0, pend_line, 6'd0} :
                                              {6'd0, pend_line, 5'd0}) :
                           {3'd0, pend_line, 8'd0} +
                           (e1280 ? {5'd0, pend_line, 6'd0} : 22'd0);

    wire new_req = (req_s != req_seen);
    wire [9:0] words_left = wpl - {1'b0, widx};
    wire [7:0] next_blen  = (words_left > BURST) ? BURST[7:0] : words_left[7:0];
    wire       lb_we      = (st == ST_BURST) && dma_ack;

    // colour: ack n is longwords 2n, 2n+1; mono: ack n is longword n
    wire [7:0] lb_wa = mono_q ? widx[8:1] : widx[7:0];
    always @(posedge clk) begin
        if (lb_we && (!mono_q || !widx[0])) lb0[{buf_sel, lb_wa}] <= dma_rdata[31:0];
        if (lb_we && (!mono_q || widx[0]))
            lb1[{buf_sel, lb_wa}] <= mono_q ? dma_rdata[31:0] : dma_rdata[63:32];
    end

    always @(posedge clk) begin
        if (reset) begin
            req_seen   <= req_s;
            pend       <= 1'b0;
            st         <= ST_IDLE;
            dma_req    <= 1'b0;
            fetch_late <= 1'b0;
        end else begin
            if (new_req) begin
                req_seen  <= req_s;
                pend_line <= req_line;
                pend      <= 1'b1;
                if (pend || st != ST_IDLE) fetch_late <= 1'b1;
            end

            case (st)
            ST_IDLE: begin
                if (pend && !new_req) begin
                    pend      <= 1'b0;
                    buf_sel   <= pend_line[0];
                    widx      <= 9'd0;
                    wpl       <= wpl_n;
                    dma_addr  <= fb_base + {8'd0, line_off};
                    dma_burst <= (wpl_n > BURST) ? BURST[7:0] : wpl_n[7:0];
                    bleft     <= (wpl_n > BURST) ? BURST[7:0] : wpl_n[7:0];
                    dma_req   <= 1'b1;
                    st        <= ST_BURST;
                end
            end
            ST_BURST: begin
                if (dma_ack) begin
                    widx  <= widx + 9'd1;
                    bleft <= bleft - 8'd1;
                    if (bleft == 8'd1) begin
                        dma_req  <= 1'b0;
                        dma_addr <= dma_addr + (mono_q ? {22'd0, dma_burst} :
                                                         {21'd0, dma_burst, 1'b0});
                        st <= ({1'b0, widx} + 10'd1 == wpl) ? ST_IDLE : ST_GAP;
                    end
                end
            end
            ST_GAP: begin
                dma_burst <= next_blen;
                bleft     <= next_blen;
                dma_req   <= 1'b1;
                st        <= ST_BURST;
            end
            default: st <= ST_IDLE;
            endcase
        end
    end
endmodule

`default_nettype wire
