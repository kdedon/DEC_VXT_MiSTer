// vxt_ddr_arb.v - four Avalon masters onto the MiSTer DDRAM port.
//
// Master 0 has the highest priority. One transaction at a time: a write
// burst until its last beat is taken, a read until its last data beat.
// The grant is registered (one idle clock between transactions); masters
// not granted see busy. Reset waits for a read burst under way to finish
// and ends a write burst under way with byteenable-0 beats, since the
// DDR side has taken its burst count. Read data goes to all masters,
// dout_ready only to the granted one. Masters hold rd/we and the payload
// while busy.
`default_nettype none

module vxt_ddr_arb (
    input  wire         clk,
    input  wire         reset,

    // masters, n in bits [n*W +: W]
    input  wire [3:0]   m_rd,
    input  wire [3:0]   m_we,
    input  wire [115:0] m_addr,
    input  wire [31:0]  m_burstcnt,
    input  wire [255:0] m_din,
    input  wire [31:0]  m_be,
    output wire [3:0]   m_busy,
    output wire [3:0]   m_dout_ready,
    output wire [63:0]  m_dout,

    // DDRAM
    input  wire         ddr_busy,
    output wire [7:0]   ddr_burstcnt,
    output wire [28:0]  ddr_addr,
    input  wire [63:0]  ddr_dout,
    input  wire         ddr_dout_ready,
    output wire         ddr_rd,
    output wire [63:0]  ddr_din,
    output wire [7:0]   ddr_be,
    output wire         ddr_we
);
    localparam [1:0] S_IDLE = 2'd0, S_ACT = 2'd1, S_RD = 2'd2;

    reg  [1:0] st;
    reg  [1:0] g;
    reg  [7:0] left;        // beats left in the burst
    reg        wmid;        // a write burst has started
    reg        pad;         // finishing a write burst after a reset
    initial begin st = S_IDLE; wmid = 1'b0; pad = 1'b0; end

    wire [3:0] req = m_rd | m_we;
    wire       act = (st == S_ACT);
    wire       abort = reset | pad;
    wire       g_rd = act & ~abort & m_rd[g];
    wire       g_we = act & (abort ? wmid : m_we[g]);
    wire [7:0] g_bc = m_burstcnt[g*8 +: 8];

    assign ddr_rd       = g_rd;
    assign ddr_we       = g_we;
    // a mux, not g*29 (which synthesis maps to a multiplier)
    assign ddr_addr     = g[1] ? (g[0] ? m_addr[87 +: 29] : m_addr[58 +: 29])
                               : (g[0] ? m_addr[29 +: 29] : m_addr[0 +: 29]);
    assign ddr_burstcnt = g_bc;
    assign ddr_din      = m_din[g*64 +: 64];
    assign ddr_be       = abort ? 8'd0 : m_be[g*8 +: 8];
    assign m_dout       = ddr_dout;

    assign m_busy       = ~(act && !ddr_busy && !abort ? (4'b0001 << g) : 4'b0000);
    assign m_dout_ready = (st == S_RD && ddr_dout_ready) ? (4'b0001 << g) : 4'b0000;

    always @(posedge clk) begin
        if (reset && wmid) pad <= 1'b1;
        case (st)
        S_IDLE:
            if (|req && !reset) begin
                g  <= req[0] ? 2'd0 : req[1] ? 2'd1 : req[2] ? 2'd2 : 2'd3;
                st <= S_ACT;
            end
        S_ACT:
            if (!g_rd && !g_we && !wmid)
                st <= S_IDLE;           // the master was reset
            else if (!ddr_busy) begin
                if (g_rd) begin
                    left <= g_bc;
                    st   <= S_RD;
                end else if (g_we) begin
                    if (!wmid) begin
                        left <= g_bc - 8'd1;
                        wmid <= g_bc != 8'd1;
                        if (g_bc == 8'd1) st <= S_IDLE;
                    end else begin
                        left <= left - 8'd1;
                        if (left == 8'd1) begin
                            wmid <= 1'b0;
                            pad  <= 1'b0;
                            st   <= S_IDLE;
                        end
                    end
                end
            end
        S_RD:
            if (ddr_dout_ready) begin
                left <= left - 8'd1;
                if (left == 8'd1) st <= S_IDLE;
            end
        default: st <= S_IDLE;
        endcase
    end
endmodule

`default_nettype wire
