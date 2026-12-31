// Frame-ring bridge between the SGEC line side and Main's Ethernet bridge,
// over a MiSTer DDRAM port.
//
// Ring: 64-bit words at DDRAM word BASE (byte 0x30400000), little-endian,
// byte i of a word in bits 8i+7:8i.
//   word 0       core  'MNET' in 63:32, epoch in 7:0 (new at each reset)
//   word 1       core  tx_wr: frames put in the TX ring
//   word 2       Main  tx_rd: frames taken
//   word 3       Main  rx_wr: frames put in the RX ring
//   word 4       core  rx_rd: frames taken
//   word 5       Main  MAC in use, byte 0 in 7:0, bit 63 valid
//   word 6       core  configuration: version, slots, interface, MAC
//   word 7       core  magic 'MSTRNET1'
//   0x200+0x100n core  TX slot n: length word, then the frame
//   0xA00+0x100n Main  RX slot n, likewise
// After reset: words 1-4 cleared, then word 0.  Words 6-7 are written
// once when enabled, and again whenever word 6 changes or a poll finds
// word 6 or 7 overwritten; disabling writes 0 to word 7.  Words 2-7 are
// read every POLL_CYCLES.
//
//   SGEC tx -> 2 KB capture -> TX slot      RX slot -> 2 KB buffer -> SGEC rx
//
// TX: a frame is captured whole (tx_ready low until it is posted, so the
// SGEC holds the next one in its FIFO), then burst-written to its slot,
// then its length, then tx_wr.  Frames outside 14-1536 bytes, and all
// frames while not declared, are dropped.  RX: once rx_room shows the
// receiver can take a whole frame, the length, then the frame
// is burst-read into the buffer, rx_rd is advanced, and the bytes go to
// the SGEC at the line's 10 Mbit/s, a short one padded with zeros to 60
// bytes as its sender would, then a gap for FCS, preamble and the 9.6 us
// between frames: what a burst leaves of the receive list is then that of
// a real line.  Frames with a length outside 1-1536 are skipped.
//
// One clock: DDRAM_CLK must be clk.  Synchronous active-high reset; the
// DDR sequencer takes it at its next idle state, so no burst is cut.

`default_nettype none

module vxt_netring #(
	parameter [28:0] BASE        = 29'h0608_0000,
	parameter [2:0]  LOG2_SLOTS  = 3'd3,		// 0-3: 1-8 slots per direction
	parameter        POLL_CYCLES = 1000,		// 20 us at 50 MHz
	parameter [5:0]  BYTE_CYCLES = 6'd40		// 0.8 us at 50 MHz
) (
	input  wire        clk,
	input  wire        reset,

	// configuration
	input  wire        enable,
	input  wire [2:0]  iface,	// 0 none, 1 eth0, 2 eth1, 3 wlan0, 4 tap0, 5 macvlan
	input  wire        mac_ok,
	input  wire [47:0] mac,		// byte 0 in 47:40
	output reg         main_mac_ok,
	output reg  [47:0] main_mac,	// the MAC Main uses, byte 0 in 47:40

	// SGEC line side
	input  wire        tx_valid,
	input  wire [7:0]  tx_data,
	input  wire        tx_last,
	input  wire        tx_abort,	// the SGEC was reset: drop a frame begun
	output wire        tx_ready,
	output reg         rx_valid,
	output reg  [7:0]  rx_data,
	output reg         rx_last,
	input  wire        rx_room,	// receiver can take a whole frame

	// DDRAM
	input  wire        ddr_busy,
	output reg  [7:0]  ddr_burstcnt,
	output reg  [28:0] ddr_addr,
	input  wire [63:0] ddr_dout,
	input  wire        ddr_dout_ready,
	output wire        ddr_rd,
	output reg  [63:0] ddr_din,
	output wire [7:0]  ddr_be,
	output wire        ddr_we
);

localparam [63:0] MAGIC    = 64'h3154_454E_5254_534D;	// "MSTRNET1"
localparam [31:0] TAG      = 32'h4D4E_4554;		// 'MNET'
localparam [11:0] MAXLEN   = 12'd1536;
localparam [11:0] MINLEN   = 12'd14;
localparam [31:0] SLOTS    = 32'd1 << LOG2_SLOTS;
localparam [31:0] POLL_LAST32 = POLL_CYCLES - 1;
localparam [15:0] POLL_LAST   = POLL_LAST32[15:0];
localparam [2:0]  IDXMASK  = (3'd1 << LOG2_SLOTS) - 3'd1;

localparam [3:0]
	S_IDLE  = 4'd0,  S_EPOCH = 4'd1,  S_DECL = 4'd2,  S_CLR  = 4'd3,
	S_UNDCL = 4'd4,  S_TXD   = 4'd5,  S_TXL  = 4'd6,  S_TXW  = 4'd7,
	S_PRD   = 4'd8,  S_PWT   = 4'd9,  S_RLR  = 4'd10, S_RLW  = 4'd11,
	S_RDR   = 4'd12, S_RDW   = 4'd13, S_RRD  = 4'd14;

// sequencer state and the beat count in a burst.
reg  [3:0]  state;
reg  [7:0]  k;
// ring counters; Main's last polled counters.
reg  [31:0] tx_wr, rx_rd, m_tx_rd, m_rx_wr;
// epoch survives reset so each start differs.
reg  [7:0]  epoch = 8'd0;
// declaration state and its timers.
reg         live, hb_req, poll_req;
// a reset waits for S_IDLE so no DDR burst is cut.
reg         rst_pend = 1'b1;
reg  [15:0] poll_cnt;
reg  [63:0] cfg_wr;

wire [63:0] cfg_word = {mac[7:0], mac[15:8], mac[23:16], mac[31:24], mac[39:32], mac[47:40],
			mac_ok, iface, 1'b0, LOG2_SLOTS, 8'd1};

assign ddr_be = 8'hFF;

//--------------------------------------------------------------------
// TX capture
//--------------------------------------------------------------------
(* ramstyle = "M10K" *) reg [63:0] txb [0:255];
// capture progress, the partial word, the frame held.
reg  [11:0] cap_cnt;
reg  [63:0] cap_w;
reg         cap_full;
reg  [11:0] tx_len;
reg  [63:0] txq;

wire        tx_take = tx_valid & tx_ready;
wire [2:0]  cap_p   = cap_cnt[2:0];
wire [63:0] cap_m   = ((cap_p == 3'd0) ? 64'd0 : cap_w) | ({56'd0, tx_data} << {cap_p, 3'b000});
wire        txb_we  = tx_take & (cap_cnt < MAXLEN) & ((cap_p == 3'd7) | tx_last);
wire [11:0] cap_len = cap_cnt + 12'd1;
wire        tx_done;		// frame posted (end of S_TXW)

assign tx_ready = ~cap_full;

// burst beat accepted by the DDR port
wire        acc  = (ddr_we | ddr_rd) & ~ddr_busy;
wire [7:0]  txb_ra = k + {7'd0, (state == S_TXD) & acc};

always @(posedge clk) begin
	if (txb_we)
		txb[cap_cnt[10:3]] <= cap_m;
	txq <= txb[txb_ra];
end

always @(posedge clk) begin
	if (reset) begin
		cap_cnt <= 12'd0;
		cap_full <= 1'b0;
	end else begin
		if (tx_abort && !(tx_take && tx_last))
			cap_cnt <= 12'd0;
		else if (tx_take) begin
			cap_w <= cap_m;
			if (tx_last) begin
				cap_cnt <= 12'd0;
				tx_len <= cap_len;
			end else if (cap_cnt != 12'hFFF)
				cap_cnt <= cap_len;
		end
		if (tx_done || !live)
			cap_full <= 1'b0;
		else if (tx_take && tx_last)
			cap_full <= (cap_len >= MINLEN) & (cap_len <= MAXLEN);
	end
end

//--------------------------------------------------------------------
// RX buffer and byte streamer
//--------------------------------------------------------------------
(* ramstyle = "M10K" *) reg [63:0] rxb [0:255];
// streamer position, length, inter-frame gap; one stage
// matching the buffer's read latency.
reg         rs_act;
reg  [10:0] rs_j, rs_len, rs_dlen;
reg  [4:0]  rs_gap;
reg  [5:0]  rs_div;
wire        rs_tick = (rs_div == 6'd0);
reg  [63:0] rxq;
reg         s1_v, s1_last, s1_pad;
reg  [2:0]  s1_sel;
reg  [10:0] rx_len;

wire        rxb_we = (state == S_RDW) & ddr_dout_ready;
wire        rx_idle = ~rs_act & ~s1_v & ~rx_valid & (rs_gap == 5'd0);
wire        rx_go;		// buffer full, start streaming

always @(posedge clk) begin
	if (rxb_we)
		rxb[k] <= ddr_dout;
	rxq <= rxb[rs_j[10:3]];
end

always @(posedge clk) begin
	if (reset) begin
		rs_act <= 1'b0;
		rs_gap <= 5'd0;
		rs_div <= 6'd0;
		s1_v <= 1'b0;
		rx_valid <= 1'b0;
		rx_last <= 1'b0;
	end else begin
		rs_div <= rs_tick ? BYTE_CYCLES - 6'd1 : rs_div - 6'd1;
		if (rx_go) begin
			rs_act <= 1'b1;
			rs_j <= 11'd0;
			rs_len <= (rx_len < 11'd60) ? 11'd60 : rx_len;
			rs_dlen <= rx_len;
		end else if (rs_act && rs_tick) begin
			rs_j <= rs_j + 11'd1;
			if (rs_j == rs_len - 11'd1) begin
				rs_act <= 1'b0;
				rs_gap <= 5'd24;
			end
		end else if (rs_gap != 5'd0 && rs_tick)
			rs_gap <= rs_gap - 5'd1;
		s1_v <= rs_act & rs_tick;
		s1_sel <= rs_j[2:0];
		s1_pad <= (rs_j >= rs_dlen);
		s1_last <= rs_act & rs_tick & (rs_j == rs_len - 11'd1);
		rx_valid <= s1_v;
		rx_last <= s1_v & s1_last;
		rx_data <= s1_pad ? 8'h00 : rxq[{s1_sel, 3'b000} +: 8];
	end
end

//--------------------------------------------------------------------
// DDR sequencer
//--------------------------------------------------------------------
wire [2:0]  tx_idx = tx_wr[2:0] & IDXMASK;
wire [2:0]  rx_idx = rx_rd[2:0] & IDXMASK;
wire [28:0] tx_slot = BASE + 29'h200 + {18'd0, tx_idx, 8'd0};
wire [28:0] rx_slot = BASE + 29'hA00 + {18'd0, rx_idx, 8'd0};
wire [7:0]  tx_n = tx_len[10:3] + {7'd0, tx_len[2:0] != 3'd0};
wire [7:0]  rx_n = rx_len[10:3] + {7'd0, rx_len[2:0] != 3'd0};
wire        tx_space = (tx_wr - m_tx_rd) < SLOTS;
// counters a ring apart are Main's from before our reset: wait for its resync
wire        rx_pend = (m_rx_wr != rx_rd) & ((m_rx_wr - rx_rd) <= SLOTS);
wire        hb_due = enable & (~live | hb_req | (cfg_word != cfg_wr));
wire [11:0] dlen = ddr_dout[11:0];
wire        dlen_ok = (ddr_dout[15:12] == 4'd0) & (dlen != 12'd0) & (dlen <= MAXLEN);

assign ddr_we = (state == S_CLR) | (state == S_EPOCH) | (state == S_DECL) | (state == S_UNDCL) |
		(state == S_TXD) | (state == S_TXL) | (state == S_TXW) | (state == S_RRD);
assign ddr_rd = (state == S_PRD) | (state == S_RLR) | (state == S_RDR);

// burst length of the current state
reg  [7:0]  blen;
always @(*) begin
	case (state)
	S_CLR:               blen = 8'd4;
	S_PRD, S_PWT:        blen = 8'd6;
	S_DECL:              blen = 8'd2;
	S_TXD:               blen = tx_n;
	S_RDR, S_RDW:        blen = rx_n;
	default:             blen = 8'd1;
	endcase
end

always @(*) begin
	ddr_burstcnt = (state == S_PWT || state == S_RLW || state == S_RDW) ? 8'd1 : blen;
	case (state)
	S_CLR:   ddr_addr = BASE + 29'd1;
	S_DECL:  ddr_addr = BASE + 29'd6;
	S_UNDCL: ddr_addr = BASE + 29'd7;
	S_TXD:   ddr_addr = tx_slot + 29'd1;
	S_TXL:   ddr_addr = tx_slot;
	S_TXW:   ddr_addr = BASE + 29'd1;
	S_RRD:   ddr_addr = BASE + 29'd4;
	S_PRD:   ddr_addr = BASE + 29'd2;
	S_RLR:   ddr_addr = rx_slot;
	S_RDR:   ddr_addr = rx_slot + 29'd1;
	default: ddr_addr = BASE;
	endcase
	case (state)
	S_EPOCH: ddr_din = {TAG, 24'd0, epoch + 8'd1};
	S_DECL:  ddr_din = (k == 8'd0) ? cfg_word : MAGIC;
	S_TXD:   ddr_din = txq;
	S_TXL:   ddr_din = {52'd0, tx_len};
	S_TXW:   ddr_din = {32'd0, tx_wr + 32'd1};
	S_RRD:   ddr_din = {32'd0, rx_rd + 32'd1};
	default: ddr_din = 64'd0;
	endcase
end

wire last_beat = (k == blen - 8'd1);
wire w_end = ddr_we & acc & last_beat;			// write burst done
wire r_end = ddr_dout_ready & last_beat;			// read burst returned
assign tx_done = (state == S_TXW) & w_end;
assign rx_go   = (state == S_RDW) & r_end;

always @(posedge clk) begin
	if ((reset || rst_pend) && state == S_IDLE) begin
		rst_pend <= reset;
		state <= reset ? S_IDLE : S_CLR;
		k <= 8'd0;
		tx_wr <= 32'd0;
		rx_rd <= 32'd0;
		m_tx_rd <= 32'd0;
		m_rx_wr <= 32'd0;
		live <= 1'b0;
		hb_req <= 1'b0;
		poll_req <= 1'b0;
		poll_cnt <= 16'd0;
		cfg_wr <= 64'd0;
		main_mac_ok <= 1'b0;
	end else begin
		if (reset) rst_pend <= 1'b1;
		if (poll_cnt == POLL_LAST) begin
			poll_cnt <= 16'd0;
			poll_req <= 1'b1;
		end else
			poll_cnt <= poll_cnt + 16'd1;

		if (ddr_we && acc)
			k <= last_beat ? 8'd0 : k + 8'd1;
		if ((state == S_PWT || state == S_RLW || state == S_RDW) && ddr_dout_ready)
			k <= last_beat ? 8'd0 : k + 8'd1;

		case (state)
		S_CLR:   if (w_end) state <= S_EPOCH;
		S_EPOCH: if (w_end) begin
				epoch <= epoch + 8'd1;
				state <= S_IDLE;
			end
		S_DECL:  if (w_end) begin
				live <= 1'b1;
				hb_req <= 1'b0;
				cfg_wr <= cfg_word;
				state <= S_IDLE;
			end
		S_UNDCL: if (w_end) begin
				live <= 1'b0;
				m_rx_wr <= rx_rd;
				state <= S_IDLE;
			end
		S_IDLE:
			if (!enable && live)
				state <= S_UNDCL;
			else if (hb_due)
				state <= S_DECL;
			else if (live && cap_full && tx_space)
				state <= S_TXD;
			else if (live && poll_req)
				state <= S_PRD;
			else if (live && rx_pend && rx_idle && rx_room)
				state <= S_RLR;
		S_TXD:   if (w_end) state <= S_TXL;
		S_TXL:   if (w_end) state <= S_TXW;
		S_TXW:   if (w_end) begin
				tx_wr <= tx_wr + 32'd1;
				state <= S_IDLE;
			end
		S_PRD:   if (acc) state <= S_PWT;
		S_PWT:   if (ddr_dout_ready) begin
				case (k[2:0])
				3'd0: m_tx_rd <= ddr_dout[31:0];
				3'd1: m_rx_wr <= ddr_dout[31:0];
				3'd3: begin
					main_mac_ok <= ddr_dout[63];
					main_mac <= {ddr_dout[7:0], ddr_dout[15:8], ddr_dout[23:16],
						     ddr_dout[31:24], ddr_dout[39:32], ddr_dout[47:40]};
				end
				// Main purges a stale magic at its start: declare again
				3'd4: if (ddr_dout != cfg_wr) hb_req <= 1'b1;
				3'd5: begin
					if (ddr_dout != MAGIC) hb_req <= 1'b1;
					poll_req <= 1'b0;
					state <= S_IDLE;
				end
				default: ;
				endcase
			end
		S_RLR:   if (acc) state <= S_RLW;
		S_RLW:   if (ddr_dout_ready) begin
				rx_len <= dlen[10:0];
				state <= dlen_ok ? S_RDR : S_RRD;
			end
		S_RDR:   if (acc) state <= S_RDW;
		S_RDW:   if (r_end) state <= S_RRD;
		S_RRD:   if (w_end) begin
				rx_rd <= rx_rd + 32'd1;
				state <= S_IDLE;
			end
		default: state <= S_IDLE;
		endcase
	end
end

endmodule

`default_nettype wire
