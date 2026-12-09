// vxt_spx_mem.v - the SPX frame buffer (4 MB at 0x38000000) in DDRAM.
//
// Three masters share one Avalon port (vxt_ddr_arb, in this order of
// priority):
//   video   vxt_video's fetch port (one 64-bit word per ack, bursts of
//           vd_burst from vd_addr, which must be even). A burst is read
//           as DDRAM bursts of up to 128 words issued back to back into
//           a 256-entry FIFO, handed out a word per clock. Data read
//           for a burst abandoned by dropping vd_req is drained; the
//           next burst starts once it is in.
//   CPU     the 0x38000000 window (sel/ack peripheral style). Writes are
//           posted into a 16-entry FIFO and acknowledged at once unless
//           it is full; a read waits until the FIFO has drained.
//   engine  the drawing engine's own 64-bit Avalon port (qword offsets).
//
// FB_BASE is the DDRAM word (8 bytes) address of frame buffer byte 0.
`default_nettype none

module vxt_spx_mem #(
    parameter [28:0] FB_BASE = 29'h0600_0000     // byte 0x30000000
) (
    input  wire        clk,
    input  wire        reset,

    // video fetch
    input  wire        vd_req,
    input  wire [21:2] vd_addr,
    input  wire [7:0]  vd_burst,
    output wire [63:0] vd_rdata,
    output wire        vd_ack,

    // CPU window
    input  wire        fb_stb,
    input  wire        fb_we,
    input  wire [21:2] fb_adr,
    input  wire [31:0] fb_wdat,
    input  wire [3:0]  fb_sel,
    output reg  [31:0] fb_rdat,
    output reg         fb_ack,

    // engine
    input  wire        eng_rd,
    input  wire        eng_we,
    input  wire [18:0] eng_addr,
    input  wire [7:0]  eng_burstcnt,
    input  wire [63:0] eng_din,
    input  wire [7:0]  eng_be,
    output wire        eng_busy,
    output wire [63:0] eng_dout,
    output wire        eng_dout_ready,

    // DDRAM master
    input  wire        ddr_busy,
    output wire [7:0]  ddr_burstcnt,
    output wire [28:0] ddr_addr,
    input  wire [63:0] ddr_dout,
    input  wire        ddr_dout_ready,
    output wire        ddr_rd,
    output wire [63:0] ddr_din,
    output wire [7:0]  ddr_be,
    output wire        ddr_we
);
    wire [3:0]  a_busy, a_rdy;
    wire [63:0] a_dout;

    // ------------------------------------------------------------ video
    // FIFO: written from DDRAM data, read show-ahead. q always holds
    // mem[rp_next] read at the last edge; an entry counts as present one
    // clock after its write (wp_d), when q can hold it.
    (* ramstyle = "M10K" *) reg [63:0] vf [0:255];
    reg  [7:0]  vf_wp, vf_wp_d, vf_rp;
    reg  [63:0] vf_q;
    reg         v_issue, v_open;
    reg  [7:0]  v_left;                         // acks left in the burst
    reg  [7:0]  v_rem;                          // words not yet asked for
    reg  [8:0]  v_pend;                         // words asked for, not in
    reg  [18:0] v_next;                         // next word to ask for
    initial begin v_pend = 9'd0; v_rem = 8'd0; end
    wire        v_idle   = v_pend == 9'd0 && !v_issue;
    wire        vf_avail = vf_wp_d != vf_rp;
    wire        vf_push  = a_rdy[0];
    wire        vf_pop   = v_open && v_left != 8'd0 && vf_avail;
    wire [7:0]  vf_rpn   = vf_rp + {7'd0, vf_pop};
    wire [7:0]  v_bc     = v_rem[7] ? 8'd128 : v_rem;
    wire        v_taken  = v_issue && !a_busy[0];

    always @(posedge clk) begin
        if (vf_push) vf[vf_wp] <= a_dout;
        vf_q <= vf[vf_rpn];
    end

    assign vd_ack   = vf_pop;
    assign vd_rdata = vf_q;

    always @(posedge clk) begin
        if (reset) begin
            vf_wp   <= 8'd0;
            vf_wp_d <= 8'd0;
            vf_rp   <= 8'd0;
            v_issue <= 1'b0;
            v_open  <= 1'b0;
            v_left  <= 8'd0;
            v_rem   <= 8'd0;
        end else begin
            vf_wp_d <= vf_wp;
            if (vf_push) vf_wp <= vf_wp + 8'd1;
            // a new burst starts with an empty FIFO
            vf_rp <= (vd_req && !v_open && v_idle) ? vf_wp : vf_rpn;
            if (v_taken) begin
                v_rem  <= v_rem - v_bc;
                v_next <= v_next + {11'd0, v_bc};
            end
            // the next DDRAM burst follows at once; the arbiter's
            // registered grant keeps video ahead of the other masters
            if (v_taken) v_issue <= v_open && vd_req && v_rem != v_bc;
            if (!vd_req) begin
                v_open <= 1'b0;
            end else if (!v_open && v_idle) begin
                v_open  <= 1'b1;
                v_issue <= 1'b1;
                v_left  <= vd_burst;
                v_rem   <= vd_burst;
                v_next  <= vd_addr[21:3];
            end
            if (vf_pop) v_left <= v_left - 8'd1;
        end
    end
    // no read is granted during reset, so this needs none
    always @(posedge clk)
        v_pend <= v_pend + (v_taken ? {1'b0, v_bc} : 9'd0) - {8'd0, vf_push};
    wire [28:0] v_addr = FB_BASE + {10'd0, v_next};

    // -------------------------------------------------------------- CPU
    (* ramstyle = "M10K" *) reg [55:0] wf [0:15];
    reg  [3:0]  wf_wp, wf_wp_d, wf_rp;
    reg  [55:0] wf_q;
    wire        wf_avail = wf_wp_d != wf_rp;
    wire        wf_full  = (wf_wp + 4'd1) == wf_rp;
    wire        c_wr_go  = wf_avail;                 // drain presented
    wire        wf_pop   = c_wr_go && !a_busy[1];
    wire [3:0]  wf_rpn   = wf_rp + {3'd0, wf_pop};
    wire        new_ref  = fb_stb && !fb_ack;
    wire        wf_push  = new_ref && fb_we && !wf_full;

    reg         c_rd, c_rwait, c_rhi;
    reg  [21:3] c_radr;
    wire        c_rd_go  = c_rd && !c_rwait && wf_wp == wf_rp && !wf_avail;

    always @(posedge clk) begin
        if (wf_push) wf[wf_wp] <= {fb_adr, fb_sel, fb_wdat};
        wf_q <= wf[wf_rpn];
    end

    always @(posedge clk) begin
        if (reset) begin
            wf_wp   <= 4'd0;
            wf_wp_d <= 4'd0;
            wf_rp   <= 4'd0;
            fb_ack  <= 1'b0;
            c_rd    <= 1'b0;
            c_rwait <= 1'b0;
        end else begin
            fb_ack  <= 1'b0;
            wf_wp_d <= wf_wp;
            wf_rp   <= wf_rpn;
            if (wf_push) begin
                wf_wp  <= wf_wp + 4'd1;
                fb_ack <= 1'b1;
            end
            if (new_ref && !fb_we && !c_rd) begin
                c_rd   <= 1'b1;
                c_radr <= fb_adr[21:3];
                c_rhi  <= fb_adr[2];
            end
            if (c_rd_go && !a_busy[1]) c_rwait <= 1'b1;
            if (c_rwait && a_rdy[1]) begin
                fb_rdat <= c_rhi ? a_dout[63:32] : a_dout[31:0];
                fb_ack  <= 1'b1;
                c_rd    <= 1'b0;
                c_rwait <= 1'b0;
            end
        end
    end

    wire [19:0] wf_adr = wf_q[55:36];
    wire [3:0]  wf_sel = wf_q[35:32];
    wire [31:0] wf_dat = wf_q[31:0];
    wire [28:0] c_addr = FB_BASE + {10'd0, c_wr_go ? wf_adr[19:1] : c_radr};

    // ---------------------------------------------------------- arbiter
    vxt_ddr_arb arb (
        .clk(clk), .reset(reset),
        .m_rd({1'b0, eng_rd, c_rd_go, v_issue}),
        .m_we({1'b0, eng_we, c_wr_go, 1'b0}),
        .m_addr({29'd0, FB_BASE + {10'd0, eng_addr}, c_addr, v_addr}),
        .m_burstcnt({8'd0, eng_burstcnt, 8'd1, v_bc}),
        .m_din({64'd0, eng_din, {2{wf_dat}}, 64'd0}),
        .m_be({8'd0, eng_be, wf_adr[0] ? {wf_sel, 4'd0} : {4'd0, wf_sel}, 8'd0}),
        .m_busy(a_busy), .m_dout_ready(a_rdy), .m_dout(a_dout),
        .ddr_busy(ddr_busy), .ddr_burstcnt(ddr_burstcnt), .ddr_addr(ddr_addr),
        .ddr_dout(ddr_dout), .ddr_dout_ready(ddr_dout_ready), .ddr_rd(ddr_rd),
        .ddr_din(ddr_din), .ddr_be(ddr_be), .ddr_we(ddr_we)
    );

    assign eng_busy       = a_busy[2];
    assign eng_dout       = a_dout;
    assign eng_dout_ready = a_rdy[2];
endmodule

`default_nettype wire
