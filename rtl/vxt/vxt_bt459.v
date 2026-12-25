// Bt459 RAMDAC as used on the VXT 2000 colour video module.
//
// Board options (quasi-static, change under reset):
//   planes2  only pixel bits 1:0 reach the palette (2-plane monochrome)
//   grey     green drives all three outputs (single-input mono/grey monitor)
//
// CPU side (clk): four byte ports, one per 0x4000 of a 64 KB window
// (0x39B10000 on the VXT): addr[15:14] = C1:C0.
//   0 address low, 1 address high, 2 indirect register, 3 colour palette.
// The byte travels in lane 0 (wdata[7:0]); reads return it in all lanes.
// Writes ack one cycle after sel, reads two cycles after sel (RAM latency).
//
// Indirect space (port 2) per the Bt459 data sheet:
//   $0100-$010F overlay colours, $0181-$0183 cursor colours (R,G,B cycles)
//   $0200 ID ($4A), $0201-$020F command/mask/test registers, $0220 revision
//   $0300 cursor command, $0301-$030C cursor and window position/size
//   $0400-$07FF cursor RAM, 64x64x2, four pixels per byte, leftmost in D7:D6
// The address register auto-increments; palette/overlay/cursor colours use
// a modulo-3 R,G,B counter that writing or reading ports 0/1 resets.
//
// Pixel side (clk_pix): pix/px/py/de/hs/vs in, R/G/B and delayed de/hs/vs
// out, four clk_pix cycles later. Supported: pixel read mask, pixel blink mask,
// overlay colour 0 (CR05) as a background, 64x64 cursor in normal and
// X Windows mode, cross-hair cursor with window, OR/XOR combine and blink.
// Not modelled: overlay inputs (tied to 0), zoom, pan, interleave, block
// mode, signature/test logic (those registers only store their values).
//
// SIG = 1 adds the signature analysis register ($020C-$020E: a 24-bit LFSR,
// red in <7:0>, taps 23, 22, 20, 18 ... 2; it takes the inverted palette
// output of the pixel whose px<1:0> equals test register <1:0>) and the
// output comparator (test register <3> = red <7> or green <6> above blue
// <5> or the 145 mV reference <4>, sampled left of the cursor's first column).  The
// comparator works on codes, for doubly terminated outputs: sync on green
// counts as 111 codes, the reference as 35 with pedestal, 55 without.
// Both are copied to clk at the end of each line.
//
// iw_*: a write cycle from inside the board (port, data), carried out
// between CPU cycles; iw_req is held until iw_ack.
//
// Cursor placement: a cursor (x) register value of CUR_XBIAS puts cursor
// column 0 at active pixel 0; likewise CUR_YBIAS for rows. The defaults are
// the SPX values from the NetBSD driver (360/37).
//
// CDC: palette, overlay and cursor RAMs are dual-clock M10K (write on clk,
// read on clk_pix), each with a second copy on clk for CPU reads. The
// control registers cross as one word through a toggle req/ack handshake
// started at every rising vs, so they take effect during vertical retrace.
`default_nettype none

module vxt_bt459 #(
    parameter CUR_XBIAS = 360,
    parameter CUR_YBIAS = 37,
    parameter SIG       = 0
) (
    input  wire        clk,
    input  wire        reset,
    input  wire        sel,
    input  wire        wr,
    input  wire [15:2] addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         ack,
    output wire        irq,

    // internal palette write (clk): entry ip_idx, R,G,B in ip_rgb[23:0],
    // ip_en[2:0] = which of R, G, B; taken when no CPU access is in progress,
    // a second one is kept meanwhile
    input  wire        ip_we,
    input  wire [7:0]  ip_idx,
    input  wire [23:0] ip_rgb,
    input  wire [2:0]  ip_en,

    input  wire        iw_req,
    input  wire [1:0]  iw_port,
    input  wire [7:0]  iw_d,
    output reg         iw_ack,

    input  wire        planes2,
    input  wire        grey,

    input  wire        clk_pix,
    input  wire [7:0]  pix,
    input  wire [11:0] px,
    input  wire [11:0] py,
    input  wire        de,
    input  wire        hs,
    input  wire        vs,
    output reg  [7:0]  r,
    output reg  [7:0]  g,
    output reg  [7:0]  b,
    output reg         de_o,
    output reg         hs_o,
    output reg         vs_o
);
    assign irq = 1'b0;

    // ------------------------------------------------------------------
    // CPU side
    // ------------------------------------------------------------------
    wire       iw_go;
    wire [1:0] port = iw_go ? iw_port : addr[15:14];
    wire [7:0] d    = iw_go ? iw_d : wdata[7:0];

    reg [11:0] a;           // address register ADDR0-11
    reg [1:0]  cnt;         // R,G,B cycle counter
    reg [7:0]  red_q, grn_q;
    reg        rd_pend;
    reg [7:0]  ctl [0:15];  // $0200-$020F
    reg [23:0] sar_c;       // signature and comparator, as of the last line end
    reg        cmp_c;
    reg [7:0]  crs [0:15];  // $0300-$030F

    wire is_ovl  = (a[11:4] == 8'h10);
    wire is_ccol = (a[11:2] == 10'h060) && (a[1:0] != 2'd0);
    wire is_rgbr = is_ovl | is_ccol;
    wire is_ctl  = (a[11:4] == 8'h20);
    wire is_rev  = (a == 12'h220);
    wire is_crs  = (a[11:4] == 8'h30);
    wire is_cram = (a[11:10] == 2'b01);

    wire ip_busy;
    wire acc    = sel & ~ack & ~ip_busy;
    assign iw_go = iw_req & ~iw_ack & ~sel & ~ip_busy;
    wire do_wr  = (acc & wr) | iw_go;
    wire do_rd  = acc & ~wr & rd_pend;
    wire fin    = do_wr | do_rd;
    wire wen    = do_wr & (be[0] | iw_go);
    wire last   = (cnt == 2'd2);

    wire pal_we = wen & (port == 2'd3) & last;
    wire aux_we = wen & (port == 2'd2) & is_rgbr & last;
    wire cur_we = wen & (port == 2'd2) & is_cram;
    wire ctl_we = wen & (port == 2'd2) & is_ctl;
    wire crs_we = wen & (port == 2'd2) & is_crs;

    wire [23:0] rgb_wd  = {red_q, grn_q, d};
    wire [4:0]  aux_idx = {a[7], a[3:0]};

    // Palette 256x24, overlay+cursor colours 32x24 (0-15 overlay,
    // 17-19 cursor colours 1-3), cursor RAM 1024x8. One copy per clock.
    (* ramstyle = "M10K" *) reg [23:0] pal_pix [0:255];
    (* ramstyle = "M10K" *) reg [23:0] pal_cpu [0:255];
    (* ramstyle = "no_rw_check, mlab" *) reg [23:0] aux_pix [0:31];
    (* ramstyle = "no_rw_check, mlab" *) reg [23:0] aux_cpu [0:31];
    (* ramstyle = "M10K" *) reg [7:0]  cur_pix [0:1023];
    (* ramstyle = "M10K" *) reg [7:0]  cur_cpu [0:1023];

    reg [23:0] pal_cq, aux_cq;
    reg [7:0]  cur_cq;

    // internal write: read the old entry, then write it merged
    reg        ip_pend, ip2_pend;
    reg [1:0]  ip_st;
    reg [7:0]  ip_i;
    reg [23:0] ip_d;
    reg [2:0]  ip_e;
    reg [34:0] ip2;         // the one behind it
    wire       ip_rd = ip_pend && ip_st == 2'd0 && !sel;
    wire       ip_wr = ip_st == 2'd2;
    assign     ip_busy = ip_st != 2'd0;
    wire [7:0] pal_wa = ip_wr ? ip_i : a[7:0];
    wire [7:0] pal_cra = (ip_rd || ip_st == 2'd1) ? ip_i : a[7:0];
    wire [23:0] ip_m = {ip_e[2] ? ip_d[23:16] : pal_cq[23:16],
                        ip_e[1] ? ip_d[15:8]  : pal_cq[15:8],
                        ip_e[0] ? ip_d[7:0]   : pal_cq[7:0]};
    reg  [23:0] ip_w;
    wire [23:0] pal_wd = ip_wr ? ip_w : rgb_wd;
    wire        pal_wen = pal_we | ip_wr;

    always @(posedge clk) begin
        if (reset) begin
            ip_pend  <= 1'b0;
            ip2_pend <= 1'b0;
            ip_st    <= 2'd0;
        end else begin
            if (ip_we) begin
                ip2 <= {ip_idx, ip_rgb, ip_en};
                ip2_pend <= 1'b1;
            end else if (!ip_pend || ip_wr)
                ip2_pend <= 1'b0;
            if (!ip_pend || ip_wr) begin
                ip_pend <= ip2_pend;
                {ip_i, ip_d, ip_e} <= ip2;
            end
            case (ip_st)
            2'd0: if (ip_rd) ip_st <= 2'd1;
            2'd1: begin ip_w <= ip_m; ip_st <= 2'd2; end
            default: ip_st <= 2'd0;
            endcase
        end
    end

    always @(posedge clk) begin
        if (pal_wen) pal_cpu[pal_wa] <= pal_wd;
        pal_cq <= pal_cpu[pal_cra];
    end
    always @(posedge clk) if (pal_wen) pal_pix[pal_wa] <= pal_wd;

    always @(posedge clk) begin
        if (aux_we) aux_cpu[aux_idx] <= rgb_wd;
        aux_cq <= aux_cpu[aux_idx];
    end
    always @(posedge clk) if (aux_we) aux_pix[aux_idx] <= rgb_wd;

    always @(posedge clk) begin
        if (cur_we) cur_cpu[a[9:0]] <= d;
        cur_cq <= cur_cpu[a[9:0]];
    end
    always @(posedge clk) if (cur_we) cur_pix[a[9:0]] <= d;

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1) begin
                ctl[i] <= 8'h00;
                crs[i] <= 8'h00;
            end
            ctl[1] <= 8'h40;    // 4:1 mux, 8 bpp
            ctl[3] <= 8'hC0;    // sync and pedestal on
            ctl[4] <= 8'hFF;    // all planes read
        end else begin
            if (ctl_we && a[3:0] != 4'd0) ctl[a[3:0]] <= d;
            if (crs_we) crs[a[3:0]] <= d;
        end
    end

    // Address register and R,G,B counter.
    always @(posedge clk) begin
        if (reset) begin
            a   <= 12'h000;
            cnt <= 2'd0;
        end else if (fin) begin
            case (port)
            2'd0: begin
                if (wen) a[7:0] <= d;
                cnt <= 2'd0;
            end
            2'd1: begin
                if (wen) a[11:8] <= d[3:0];
                cnt <= 2'd0;
            end
            2'd2: begin
                if (!is_rgbr) begin
                    a <= a + 12'd1;
                end else if (last) begin
                    a   <= a + 12'd1;
                    cnt <= 2'd0;
                end else begin
                    cnt <= cnt + 2'd1;
                end
            end
            default: begin
                if (last) begin
                    a[7:0] <= a[7:0] + 8'd1;
                    cnt    <= 2'd0;
                end else begin
                    cnt <= cnt + 2'd1;
                end
            end
            endcase
        end
    end

    always @(posedge clk) begin
        if (wen && cnt == 2'd0) red_q <= d;
        if (wen && cnt == 2'd1) grn_q <= d;
    end

    // Read data.
    reg [7:0] rbyte;
    always @(*) begin
        rbyte = 8'h00;
        case (port)
        2'd0: rbyte = a[7:0];
        2'd1: rbyte = {4'h0, a[11:8]};
        2'd2: begin
            if (is_rgbr)
                rbyte = (cnt == 2'd0) ? aux_cq[23:16] :
                        (cnt == 2'd1) ? aux_cq[15:8] : aux_cq[7:0];
            else if (is_cram)
                rbyte = cur_cq;
            else if (is_ctl)
                rbyte = (a[3:0] == 4'h0) ? 8'h4A :
                        (a[3:1] == 3'b100) ? {4'h0, ctl[a[3:0]][3:0]} :
                        (SIG != 0 && a[3:0] == 4'd11) ? {ctl[11][7:4], cmp_c, ctl[11][2:0]} :
                        (SIG != 0 && a[3:0] == 4'd12) ? sar_c[7:0] :
                        (SIG != 0 && a[3:0] == 4'd13) ? sar_c[15:8] :
                        (SIG != 0 && a[3:0] == 4'd14) ? sar_c[23:16] :
                        ctl[a[3:0]];
            else if (is_rev)
                rbyte = 8'hB0;
            else if (is_crs)
                rbyte = crs[a[3:0]];
        end
        default:
            rbyte = (cnt == 2'd0) ? pal_cq[23:16] :
                    (cnt == 2'd1) ? pal_cq[15:8] : pal_cq[7:0];
        endcase
    end

    always @(posedge clk) begin
        if (reset) begin
            ack     <= 1'b0;
            rd_pend <= 1'b0;
            iw_ack  <= 1'b0;
        end else begin
            ack     <= fin & ~iw_go;
            iw_ack  <= iw_go;
            rd_pend <= acc & ~wr & ~rd_pend;
        end
    end

    always @(posedge clk) if (do_rd) rdata <= {4{rbyte}};

    // ------------------------------------------------------------------
    // Control register snapshot, clk -> clk_pix
    // ------------------------------------------------------------------
    // {cmd0, cmd2, ilv0, prm, pbm, ccr, cx, cy, wx, wy, ww, wh}
    localparam SW = 8 + 8 + 1 + 8 + 8 + 8 + 6 * 12;

    wire [SW-1:0] live = {
        ctl[1], ctl[3], ctl[10][0], ctl[4], ctl[6], crs[0],
        crs[2][3:0], crs[1], crs[4][3:0], crs[3],
        crs[6][3:0], crs[5], crs[8][3:0], crs[7],
        crs[10][3:0], crs[9], crs[12][3:0], crs[11]
    };

    reg  [SW-1:0] shadow;
    reg           req_tg;   // clk_pix
    reg           ack_tg;   // clk
    wire          req_s, ack_s;

    vxt_vid_sync u_req (.clk(clk),     .d(req_tg), .q(req_s));
    vxt_vid_sync u_ack (.clk(clk_pix), .d(ack_tg), .q(ack_s));

    always @(posedge clk) begin
        if (reset) begin
            ack_tg <= 1'b0;
        end else if (req_s != ack_tg) begin
            shadow <= live;
            ack_tg <= req_s;
        end
    end

    // ------------------------------------------------------------------
    // Pixel side
    // ------------------------------------------------------------------
    reg        vs_d;
    reg        upd_pend;
    reg [6:0]  fc;              // frame counter for blinking
    reg [SW-1:0] pr;

    wire vs_rise = vs & ~vs_d;

    always @(posedge clk_pix) begin
        vs_d <= vs;
        if (vs_rise) begin
            req_tg   <= ~req_tg;
            upd_pend <= 1'b1;
            fc       <= fc + 7'd1;
        end else if (upd_pend && ack_s == req_tg) begin
            pr       <= shadow;
            upd_pend <= 1'b0;
        end
    end

    wire [7:0]  p_cmd0 = pr[SW-1   -: 8];
    wire [7:0]  p_cmd2 = pr[SW-9   -: 8];
    wire        p_ilv0 = pr[SW-17];
    wire [7:0]  p_prm  = pr[SW-18  -: 8];
    wire [7:0]  p_pbm  = pr[SW-26  -: 8];
    wire [7:0]  p_ccr  = pr[SW-34  -: 8];
    wire [11:0] p_cx   = pr[71:60];
    wire [11:0] p_cy   = pr[59:48];
    wire [11:0] p_wx   = pr[47:36];
    wire [11:0] p_wy   = pr[35:24];
    wire [11:0] p_ww   = pr[23:12];
    wire [11:0] p_wh   = pr[11:0];

    reg blink_on;
    always @(*) begin
        case (p_cmd0[3:2])
        2'd0:    blink_on = (fc[5:4] == 2'd0);
        2'd1:    blink_on = ~fc[4];
        2'd2:    blink_on = ~fc[5];
        default: blink_on = ~fc[6];
        endcase
    end

    // Screen-space cursor geometry, recomputed from the register copy.
    reg signed [13:0] cur_x0, cur_y0, xc, yc, wx0, wy0, wwid, whgt;
    reg        [1:0]  th;
    reg        [7:0]  rmask;
    reg               use_ov0;
    wire              planes2_p, grey_p;

    vxt_vid_sync u_p2 (.clk(clk_pix), .d(planes2), .q(planes2_p));
    vxt_vid_sync u_gr (.clk(clk_pix), .d(grey),    .q(grey_p));
    wire signed [13:0] cy_s = (p_cy[11:6] == 6'h3F) ? {2'b11, p_cy} : {2'b00, p_cy};

    always @(posedge clk_pix) begin
        cur_x0  <= $signed({2'b00, p_cx}) - CUR_XBIAS;
        cur_y0  <= cy_s - CUR_YBIAS;
        xc      <= cur_x0 + 14'sd31;
        yc      <= cur_y0 + 14'sd31;
        wx0     <= $signed({2'b00, p_wx}) - (CUR_XBIAS + 1);
        wy0     <= $signed({2'b00, p_wy}) - (CUR_YBIAS + 1);
        wwid    <= $signed({2'b00, p_ww}) + 14'sd8;
        whgt    <= $signed({2'b00, p_wh}) + 14'sd2;
        th      <= p_ccr[2:1];
        rmask   <= p_prm & ~(blink_on ? 8'h00 : p_pbm) & (planes2_p ? 8'h03 : 8'hFF);
        use_ov0 <= p_cmd0[5] & ~p_cmd2[2] & ~p_ilv0;
    end

    // Stage 1: register inputs and cursor-relative coordinates.
    reg [7:0]  pix1;
    reg [2:0]  syn1;
    reg signed [13:0] dx1, dy1, dxc1, dyc1, wdx1, wdy1;
    wire signed [13:0] pxs = {2'b00, px};
    wire signed [13:0] pys = {2'b00, py};

    always @(posedge clk_pix) begin
        pix1 <= pix;
        syn1 <= {de, hs, vs};
        dx1  <= pxs - cur_x0;
        dy1  <= pys - cur_y0;
        dxc1 <= pxs - xc;
        dyc1 <= pys - yc;
        wdx1 <= pxs - wx0;
        wdy1 <= pys - wy0;
    end

    // Stage 2: palette and cursor RAM reads, cursor area tests.
    wire [7:0] pal_ra = pix1 & rmask;
    wire [9:0] cur_ra = {dy1[5:0], dx1[5:2]};
    wire signed [13:0] ths = {12'd0, th};

    reg [23:0] pal_q;
    reg [7:0]  cur_q;
    reg [2:0]  syn2;
    reg [1:0]  sub2;
    reg        in64_2, xh2;

    always @(posedge clk_pix) pal_q <= pal_pix[pal_ra];
    always @(posedge clk_pix) cur_q <= cur_pix[cur_ra];

    always @(posedge clk_pix) begin
        syn2   <= syn1;
        sub2   <= dx1[1:0];
        in64_2 <= syn1[2] && dx1[13:6] == 8'd0 && dy1[13:6] == 8'd0;
        xh2    <= syn1[2] &&
                  wdx1 >= 14'sd0 && wdx1 < wwid &&
                  wdy1 >= 14'sd0 && wdy1 < whgt &&
                  ((dxc1 >= -ths && dxc1 <= ths) ||
                   (dyc1 >= -ths && dyc1 <= ths));
    end

    // Stage 3: cursor code, overlay/cursor colour read.
    reg  [1:0] cb_raw;
    always @(*) begin
        case (sub2)
        2'd0:    cb_raw = cur_q[7:6];
        2'd1:    cb_raw = cur_q[5:4];
        2'd2:    cb_raw = cur_q[3:2];
        default: cb_raw = cur_q[1:0];
        endcase
    end

    wire [1:0] cb       = cb_raw & {p_ccr[7], p_ccr[6]} & {2{in64_2}};
    wire [1:0] ram_code = p_cmd2[1] ? (cb[1] ? {1'b1, cb[0]} : 2'b00) : cb;
    wire [1:0] xh_code  = {p_ccr[5], p_ccr[4]} & {2{xh2}};
    wire [1:0] mix_code = p_ccr[3] ? (ram_code | xh_code) : (ram_code ^ xh_code);
    wire [1:0] code     = (p_ccr[0] && !blink_on) ? 2'b00 : mix_code;

    wire [4:0] aux_ra = (code != 2'b00) ? {3'b100, code} : 5'd0;

    reg [23:0] aux_q, pal3;
    reg [2:0]  syn3;
    reg        use_aux3;

    always @(posedge clk_pix) aux_q <= aux_pix[aux_ra];

    always @(posedge clk_pix) begin
        syn3     <= syn2;
        pal3     <= pal_q;
        use_aux3 <= (code != 2'b00) | use_ov0;
    end

    // Stage 4: output.
    wire [23:0] rgb3 = use_aux3 ? aux_q : pal3;

    always @(posedge clk_pix) begin
        {de_o, hs_o, vs_o} <= syn3;
        if (!syn3[2])
            {r, g, b} <= 24'h000000;
        else if (grey_p)
            {r, g, b} <= {3{rgb3[15:8]}};
        else
            {r, g, b} <= rgb3;
    end

    // ------------------------------------------------------------------
    // Signature analysis register and output comparator
    // ------------------------------------------------------------------
    generate if (SIG != 0) begin : g_sig
        // clk: a write to $020B-$020E is passed on as a toggle; the
        // register itself holds still until the next write
        reg  [3:0] ld_tg;       // <3> test, <2:0> signature bytes
        always @(posedge clk) begin
            if (reset)
                ld_tg <= 4'd0;
            else if (ctl_we && a[3:0] >= 4'd11 && a[3:0] != 4'd15)
                ld_tg[a[1:0]] <= ~ld_tg[a[1:0]];
        end

        wire [3:0] ld_s;
        vxt_vid_sync u_l3 (.clk(clk_pix), .d(ld_tg[3]), .q(ld_s[3]));
        vxt_vid_sync u_l0 (.clk(clk_pix), .d(ld_tg[0]), .q(ld_s[0]));
        vxt_vid_sync u_l1 (.clk(clk_pix), .d(ld_tg[1]), .q(ld_s[1]));
        vxt_vid_sync u_l2 (.clk(clk_pix), .d(ld_tg[2]), .q(ld_s[2]));

        reg  [7:0]  tst_p;
        reg  [3:0]  ld_q;
        reg  [1:0]  ph1, ph2;
        reg  [23:0] sar;
        reg         le2, le3, cmp, de_q, cap_tg;
        wire        sar_fb = sar[23] ^ sar[22] ^ sar[20] ^ sar[18] ^ sar[16] ^ sar[14] ^
                             sar[12] ^ sar[10] ^ sar[8] ^ sar[6] ^ sar[4] ^ sar[2];
        wire [23:0] sar_nx = {sar[22:0], sar_fb} ^ ~{pal_q[7:0], pal_q[15:8], pal_q[23:16]};
        wire [8:0]  cmp_a  = tst_p[7] ? {1'b0, rgb3[23:16]}
                                      : {1'b0, rgb3[15:8]} + (p_cmd2[7] ? 9'd111 : 9'd0);
        wire [8:0]  cmp_b  = tst_p[5] ? {1'b0, rgb3[7:0]} : p_cmd2[6] ? 9'd35 : 9'd55;

        always @(posedge clk_pix) begin
            if (ld_s[3] != ld_q[3]) tst_p <= ctl[11];
            ph1  <= px[1:0];
            ph2  <= ph1;
            ld_q <= ld_s;
            if (syn2[2] && ph2 == tst_p[1:0]) sar <= sar_nx;
            if (ld_s[0] != ld_q[0]) sar[7:0]   <= ctl[12];
            if (ld_s[1] != ld_q[1]) sar[15:8]  <= ctl[13];
            if (ld_s[2] != ld_q[2]) sar[23:16] <= ctl[14];
            // the pixel left of the cursor, in any of its 64 rows
            le2  <= syn1[2] && dx1 == -14'sd1 && dy1[13:6] == 8'd0;
            le3  <= le2;
            if (le3) cmp <= (tst_p[7:4] != 4'd0) && cmp_a > cmp_b;
            de_q <= de_o;
            if (de_q && !de_o) cap_tg <= ~cap_tg;
        end

        // the line's blanking holds both still while clk copies them
        wire cap_s;
        reg  cap_q;
        vxt_vid_sync u_cap (.clk(clk), .d(cap_tg), .q(cap_s));
        always @(posedge clk) begin
            cap_q <= cap_s;
            if (cap_s != cap_q) begin
                sar_c <= sar;
                cmp_c <= cmp;
            end
            // a written byte reads back at once
            if (ctl_we && a[3:0] == 4'd12) sar_c[7:0]   <= d;
            if (ctl_we && a[3:0] == 4'd13) sar_c[15:8]  <= d;
            if (ctl_we && a[3:0] == 4'd14) sar_c[23:16] <= d;
        end
    end else begin : g_nosig
        always @(posedge clk) begin
            sar_c <= 24'd0;
            cmp_c <= 1'b0;
        end
    end endgenerate
endmodule

`default_nettype wire
