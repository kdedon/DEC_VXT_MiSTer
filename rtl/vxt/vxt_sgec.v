// DEC SGEC (DC541) Ethernet controller.
//
// Host side: CSR0-CSR15 (longword registers), one interrupt request.
// Memory side: one DMA master port (req held until ack) that walks the
// transmit and receive descriptor lists and moves frame data.
// Line side: byte-wide frame streams, no preamble and no FCS.  Transmit
// frames shorter than 60 bytes are padded with zeros.  The FCS exists
// inside the chip only: transmit appends it (unless TDES1<AC>), frames
// from the line get a good one appended, and receive checks every frame
// (RDES0<CE>) and stores the FCS with the data (RDES0<FL> counts it).
//
// Loopback (CSR6<OM>): internal loopback feeds transmitted frames to
// receive and nothing reaches the line; transmit status then has NC and
// LO set as the chip reports them there.  CSR6<FC> in internal loopback
// aborts each frame with excessive collisions (TDES0<EC>), not looped.
// External loopback sends frames to the line and also to receive, as a
// transceiver echoes its own transmission; line input is ignored then.
// So the external loopback self-test passes with or without a network.
//
// Structure:
//   - main sequencer: serves the transmit and the receive process one
//     descriptor (transmit) or one frame (receive) at a time over the
//     single DMA port;
//   - transmit FIFO (2 KB M10K) + frame-length queue, drained to the line
//     (or to the receive input in internal loopback);
//   - receive input stage: stores incoming frames in the receive FIFO
//     (2 KB M10K), filters them against the setup-frame address table
//     (16 x 48-bit, sequential compare), commits or rewinds per frame;
//   - CSR block (combinational read, ack = sel); CSR11-13 (diagnostic)
//     are plain storage for the self-test's register check.
// Descriptors are processed whole: a transmit descriptor is closed once
// its data is in the FIFO; a frame is sent on the line after its last
// descriptor is closed.  After each frame the next receive descriptor is
// looked at, so that the process is suspended, and CSR3 can be written, as
// soon as the list is used up.  A frame that comes while it is suspended
// has the descriptor read once more: owned, the process runs again; if not,
// the frame is dropped and counted (CSR10<MFC>).
//
// Watchdogs (CSR9): the line runs at 10 Mbit/s, so a limit of n times 16
// bits is one of 2n bytes, preamble included.  A frame still coming in then
// ends there with RDES0<LE> and CSR5<RW>.  One still going out is given up:
// TDES0<TO>, CSR5<TW>, transmit process stopped.  As a frame can only be
// handed to the line whole, nothing of it is sent or looped back.
//
// The TI of a frame with IC comes with the look at the next descriptor, as
// one interrupt with the TI of a list that ends there.  A memory error
// (dma_err) stops both processes and sets CSR5<ME>; both list addresses
// must then be written again.
//
// Buffers are at a physical address, or (xDES1<VA>, with <VT>) at the page
// offset in xDES2 of the pages in a vector of PTEs, xDES3 its physical
// address:
//
//	xDES3 --> PTE --> page   from the offset on
//	          PTE --> page
//	          ...
//
// A PTE without its valid bit, or a system virtual PTE address (VT clear),
// ends the descriptor with <TN>.  Diagnostic descriptors, the chip's code
// patches, are closed unread.
//
// Single clock (clk), synchronous active-high reset.

`default_nettype none

module vxt_sgec #(
	parameter [4:0] REV = 5'd3	// CSR10 revision: 1 in the VXT 2000, 3 in the KA49
) (
	input  wire        clk,
	input  wire        reset,

	// CSR slave
	input  wire        sel,
	input  wire        wr,
	input  wire [5:2]  addr,
	input  wire [3:0]  be,
	input  wire [31:0] wdata,
	output reg  [31:0] rdata,
	output wire        ack,
	output wire        irq,
	output wire [15:0] ivec,  	// CSR0<IV>, bits 1:0 zero
	output wire [1:0]  ipl,		// CSR0<IP>: 0..3 = IPL 14..17

	// DMA master
	output reg         dma_req,
	output reg         dma_wr,
	output reg  [31:2] dma_addr,
	output reg  [3:0]  dma_be,
	output reg  [31:0] dma_wdata,
	input  wire [31:0] dma_rdata,
	input  wire        dma_ack,
	input  wire        dma_err,	// with ack: no memory there

	// line side, transmit
	output wire        tx_valid,
	output wire [7:0]  tx_data,
	output wire        tx_last,
	input  wire        tx_ready,

	// line side, receive; rx_room: a whole frame fits
	input  wire        rx_valid,
	input  wire [7:0]  rx_data,
	input  wire        rx_last,
	output wire        rx_room
);

localparam [1:0] PS_STOP = 2'd0, PS_RUN = 2'd1, PS_SUSP = 2'd2;

localparam [4:0]
	S_IDLE  = 5'd0,
	S_TD0   = 5'd1,  S_TD1 = 5'd2,  S_TD2 = 5'd3,  S_TD3 = 5'd4,
	S_TDEC  = 5'd5,  S_TDATA = 5'd6, S_TBYTE = 5'd7, S_TWB = 5'd8,
	S_RD0   = 5'd9,  S_RD1 = 5'd10, S_RD2 = 5'd11, S_RD3 = 5'd12,
	S_RDATA = 5'd13, S_RWR = 5'd14, S_RNEXT = 5'd15, S_RSKIP = 5'd16,
	S_RWB   = 5'd17, S_PTE = 5'd18,
	S_RN0   = 5'd19, S_RN1 = 5'd20, S_RN3 = 5'd21;

localparam [11:0] FRAME_CAP = 12'd2048;	// bytes stored per frame
localparam [13:0] RUNT_LEN  = 14'd64;	// shorter: a runt, kept only with CSR6<PB>
// the filter's answer is final 17 clocks after byte 5: the shortest runt kept
localparam [13:0] CMP_LEN   = 14'd24;
localparam [31:0] CSR6_MBO  = 32'h01e7f000;
localparam [30:0] CSR6_INIT = 31'h02000000;	// burst limit 1
localparam [31:0] CSR9_INIT = 32'h04e204e2;	// 2 ms each

//--------------------------------------------------------------------
// state shared between blocks
//--------------------------------------------------------------------
reg  [4:0]  state;
reg  [1:0]  ts, rs;		// transmit / receive process state
reg         srst;		// one-cycle soft reset (CSR6<RE>)
reg         rst_pend;
reg  [1:0]  om_q;		// operating mode in effect
reg  [30:0] csr6_q;
wire        lb_int = (om_q == 2'b01);
wire        lb_ext = (om_q == 2'b10);

// Ethernet CRC-32, reflected, one byte
function [31:0] crc8(input [31:0] c, input [7:0] d);
	integer k;
	begin
		crc8 = c;
		for (k = 0; k < 8; k = k + 1)
			crc8 = (crc8[0] ^ d[k]) ? ((crc8 >> 1) ^ 32'hEDB88320) : (crc8 >> 1);
	end
endfunction
localparam [31:0] CRC_RESIDUE = 32'hDEBB20E3;

// watchdog limit in effect: 0 is none, 1 to 44 act as 45
function [15:0] wd_lim(input [15:0] t);
	wd_lim = (t != 16'd0 && t < 16'd45) ? 16'd45 : t;
endfunction

// CSR access decode
wire        csr_wr = sel & wr;
wire        csr_rd = sel & ~wr;
wire [31:0] bemask = {{8{be[3]}}, {8{be[2]}}, {8{be[1]}}, {8{be[0]}}};
assign ack = sel;

//--------------------------------------------------------------------
// transmit FIFO and frame-length queue
//--------------------------------------------------------------------
(* ramstyle = "M10K" *) reg [7:0] tf_mem [0:2047];	// one frame of FRAME_CAP bytes
reg  [11:0] tf_wptr, tf_fstart;	// written by the sequencer
reg  [11:0] tf_rptr;		// drain side
wire [11:0] tf_rptr_d;
reg  [7:0]  tf_q;
wire        tf_we;
wire [7:0]  tf_wd;

always @(posedge clk) begin
	if (tf_we)
		tf_mem[tf_wptr[10:0]] <= tf_wd;
	tf_q <= tf_mem[tf_rptr_d[10:0]];
end

reg  [12:0] txl_mem [0:15];	// committed frames: {AC, length}
reg  [4:0]  txl_wptr, txl_rptr;
wire [4:0]  txl_used = txl_wptr - txl_rptr;
reg         txl_new;		// entry written in the last clock

// drain: committed frames to the line and/or to receive (loopback):
// data, zero padding to 60 bytes, the FCS unless AC (not to the line)
reg         dr_act, dr_ac;
reg  [11:0] dr_len, dr_cnt;
reg  [31:0] dr_crc;
wire [11:0] dr_pad = (dr_len < 12'd60) ? 12'd60 : dr_len;
wire [11:0] dr_total = dr_pad + (dr_ac ? 12'd0 : 12'd4);
wire        dr_data_ph = (dr_cnt < dr_len);
wire        dr_fcs_ph = (dr_cnt >= dr_pad);
wire [1:0]  dr_k = dr_cnt[1:0] - dr_pad[1:0];
wire [31:0] dr_fcs = ~dr_crc;
wire        dr_valid = dr_act;
wire [7:0]  dr_byte = dr_data_ph ? tf_q : 8'h00;
wire [7:0]  dr_data = dr_fcs_ph ? dr_fcs[dr_k*8 +: 8] : dr_byte;
wire        dr_last = (dr_cnt == dr_total - 12'd1);
wire        dr_line = ~lb_int & ~dr_fcs_ph;
wire        dr_ready = dr_line ? tx_ready : 1'b1;
wire        dr_xfer = dr_valid & dr_ready;
assign tf_rptr_d = tf_rptr + {11'd0, dr_xfer & dr_data_ph};

assign tx_valid = dr_valid & dr_line;
assign tx_data  = dr_byte;
assign tx_last  = (dr_cnt == dr_pad - 12'd1);

always @(posedge clk) begin
	if (reset) begin
		dr_act <= 1'b0;
		dr_ac <= 1'b0;
		dr_len <= 12'd0;
		dr_cnt <= 12'd0;
		dr_crc <= 32'hFFFFFFFF;
		tf_rptr <= 12'd0;
		txl_rptr <= 5'd0;
	end else begin
		tf_rptr <= tf_rptr_d;
		if (!dr_act) begin
			if (txl_used != 5'd0 && !txl_new) begin
				dr_act <= 1'b1;
				{dr_ac, dr_len} <= txl_mem[txl_rptr[3:0]];
				dr_cnt <= 12'd0;
				dr_crc <= 32'hFFFFFFFF;
				txl_rptr <= txl_rptr + 5'd1;
			end
		end else if (dr_xfer) begin
			dr_cnt <= dr_cnt + 12'd1;
			if (!dr_fcs_ph)
				dr_crc <= crc8(dr_crc, dr_byte);
			if (dr_last)
				dr_act <= 1'b0;
		end
	end
end

//--------------------------------------------------------------------
// address filter table: the setup frame, 16 x 8 bytes.  A setup frame
// with SDES1<25> set is an imperfect filtering frame: bytes 0-63 are
// the 512-bit hash table (bit = CRC(destination)<8:0>, multicast only),
// bytes 64-69 the one physical address (entry 8).
//--------------------------------------------------------------------
(* ramstyle = "no_rw_check, MLAB" *) reg [63:0] flt_mem [0:15];
wire        flt_we;
wire [3:0]  flt_waddr;
wire [63:0] flt_wd;
reg  [3:0]  cmp_idx, cmp_qi;
reg  [63:0] flt_q;
reg         flt_valid;		// a setup frame has been loaded
reg         flt_hash;		// imperfect filtering
reg         flt_inv;		// inverse filtering
wire        hp = flt_hash | csr6_q[0];

always @(posedge clk) begin
	if (flt_we)
		flt_mem[flt_waddr] <= flt_wd;
	flt_q <= flt_mem[cmp_idx];
	cmp_qi <= cmp_idx;
end

//--------------------------------------------------------------------
// receive FIFO, frame queue and input stage
//--------------------------------------------------------------------
(* ramstyle = "M10K" *) reg [7:0] rf_mem [0:2047];
reg  [11:0] rf_wptr, rf_fstart;	// input stage
reg  [11:0] rf_rptr;		// sequencer
wire [11:0] rf_rptr_d;
reg  [7:0]  rf_q;
wire        rf_we;

// queue entry: {runt, cut off, ce, dt[1:0], ft, true length[13:0], stored length[11:0]}
reg  [31:0] rxl_mem [0:15];
reg  [4:0]  rxl_wptr, rxl_rptr;
wire [4:0]  rxl_used = rxl_wptr - rxl_rptr;
reg         rxl_new;		// entry written in the last clock
wire        rxl_rdy = (rxl_used != 5'd0) & ~rxl_new;

// line input with a good FCS appended; needs 4 idle clocks after rx_last
reg         lr_act;
reg  [2:0]  lr_inj;		// FCS bytes still to insert
reg  [31:0] lr_crc;
wire        lr_fcs = (lr_inj != 3'd0);
wire [1:0]  lr_k = 2'd0 - lr_inj[1:0];
wire [31:0] lr_fcsw = ~lr_crc;
wire        line_v = lr_fcs | rx_valid;
wire [7:0]  line_d = lr_fcs ? lr_fcsw[lr_k*8 +: 8] : rx_data;
wire        line_l = lr_fcs & (lr_inj == 3'd1);

always @(posedge clk) begin
	if (reset) begin
		lr_act <= 1'b0;
		lr_inj <= 3'd0;
		lr_crc <= 32'hFFFFFFFF;
	end else if (lr_fcs)
		lr_inj <= lr_inj - 3'd1;
	else if (rx_valid) begin
		lr_crc <= crc8(lr_act ? lr_crc : 32'hFFFFFFFF, rx_data);
		lr_act <= ~rx_last;
		if (rx_last)
			lr_inj <= 3'd4;
	end
end

wire        lb_any = lb_int | lb_ext;
wire        in_v  = lb_any ? dr_xfer : line_v;
wire [7:0]  in_d  = lb_any ? dr_data : line_d;
wire        in_l  = lb_any ? dr_last : line_l;

reg         ri_act;		// inside a frame
reg         ri_drop;		// current frame is being discarded
reg         ri_ovf;		// current frame lost for lack of space
reg  [13:0] ri_cnt;		// bytes so far (saturating)
reg  [47:0] ri_dst;
reg  [15:0] ri_tl;
reg         ri_match;
reg         cmp_run, cmp_v;
reg  [15:0] mfc;		// missed frame count
reg  [31:0] ri_crc;
reg         miss_q;		// a frame dropped by the sequencer, to be counted
reg         rx_drop;		// it dropped one in the last clock
reg  [31:0] csr9_q;
wire        mfc_clr = csr_rd & (addr == 4'd10);

wire [13:0] ri_n = ri_act ? ri_cnt : 14'd0;	// index of this byte
wire        ri_drop_n = ri_act ? ri_drop : (rs == PS_STOP);
wire [11:0] rf_used = rf_wptr - rf_rptr;
wire        ri_full = rf_used[11];
assign      rx_room = (rf_used <= 12'd2048 - 12'd1540) & ~rxl_used[4];
wire        ri_store = in_v & ~ri_drop_n & ~(ri_act & ri_ovf) & (ri_n < {2'b00, FRAME_CAP});
wire        ri_ovf_now = ri_store & ri_full;
assign      rf_we = ri_store & ~ri_full;
wire [13:0] ri_len = ri_n + 14'd1;
// watchdog: 8 bytes of preamble and this byte use up the limit, more follow
wire        ri_wd = in_v & ~in_l & ~ri_len[0] & (({3'd0, ri_len[13:1]} + 16'd4) == wd_lim(csr9_q[31:16]));
wire        ri_end = in_v & (in_l | ri_wd);
wire        ri_mcast = (ri_n == 14'd0) ? in_d[0] : ri_dst[0];
reg  [8:0]  ri_hash;		// hash table bit of the destination
wire        ri_pass = (csr6_q[2:1] == 2'b01) |
		      ((csr6_q[2:1] == 2'b10) & ri_mcast) |
		      (ri_match ^ (flt_inv & ~hp & (csr6_q[2:1] == 2'b00)));
wire        ri_lost = (ri_act & ri_ovf) | ri_ovf_now | (rxl_used[4]);
wire        ri_runt = (ri_len < RUNT_LEN);
wire        ri_size = ~ri_runt | (csr6_q[3] & (ri_len >= CMP_LEN));
wire        ri_accept = ~ri_drop_n & ~ri_lost & ri_size & ri_pass;
wire [11:0] ri_stored = (ri_len > {2'b00, FRAME_CAP}) ? FRAME_CAP : ri_len[11:0];
wire [31:0] ri_crc_n = crc8(ri_act ? ri_crc : 32'hFFFFFFFF, in_d);
wire        ri_miss = ri_end & ~ri_drop_n & ri_lost & ri_pass & ri_size;

always @(posedge clk) begin
	if (rf_we)
		rf_mem[rf_wptr[10:0]] <= in_d;
	rf_q <= rf_mem[rf_rptr_d[10:0]];
end

// destination compare: starts after byte 5, one entry per clock
wire        cmp_hit = (hp & ri_dst[0]) ? (cmp_qi == {1'b0, ri_hash[8:6]}) & flt_q[ri_hash[5:0]] :
		      (flt_q[47:0] == ri_dst) & (~hp | (cmp_qi == 4'd8));
always @(posedge clk) begin
	if (reset) begin
		cmp_run <= 1'b0;
		cmp_v <= 1'b0;
		cmp_idx <= 4'd0;
		ri_match <= 1'b0;
	end else begin
		cmp_v <= cmp_run;
		if (in_v && ri_n == 14'd5 && !in_l) begin
			cmp_run <= 1'b1;
			cmp_idx <= 4'd0;
			ri_match <= 1'b0;
			ri_hash <= ri_crc_n[8:0];
		end else begin
			if (cmp_run) begin
				cmp_idx <= cmp_idx + 4'd1;
				if (cmp_idx == 4'd15)
					cmp_run <= 1'b0;
			end
			if (cmp_v && flt_valid && cmp_hit)
				ri_match <= 1'b1;
		end
	end
end

always @(posedge clk) begin
	if (reset) begin
		ri_act <= 1'b0;
		ri_drop <= 1'b0;
		ri_ovf <= 1'b0;
		ri_cnt <= 14'd0;
		ri_dst <= 48'd0;
		ri_tl <= 16'd0;
		rf_wptr <= 12'd0;
		rf_fstart <= 12'd0;
		rxl_wptr <= 5'd0;
		rxl_new <= 1'b0;
		mfc <= 16'd0;
		miss_q <= 1'b0;
	end else if (srst) begin
		rf_wptr <= 12'd0;
		rf_fstart <= 12'd0;
		rxl_wptr <= 5'd0;
		ri_drop <= 1'b1;	// rest of a frame in progress
		if (in_v && in_l)
			ri_act <= 1'b0;
		mfc <= 16'd0;
		miss_q <= 1'b0;
	end else begin
		rxl_new <= ri_end && ri_accept;
		miss_q <= rx_drop || (miss_q && ri_miss);
		if ((ri_miss || miss_q) && (mfc_clr || mfc != 16'hffff))
			mfc <= mfc_clr ? 16'd1 : mfc + 16'd1;
		else if (mfc_clr)
			mfc <= 16'd0;
		if (in_v) begin
			if (!ri_act) begin
				ri_drop <= ri_drop_n;
				ri_ovf <= ri_ovf_now;
			end else if (ri_ovf_now)
				ri_ovf <= 1'b1;
			if (ri_cnt != 14'h3fff || !ri_act)
				ri_cnt <= ri_len;
			ri_crc <= ri_crc_n;
			if (ri_n < 14'd6)
				ri_dst[ri_n[2:0]*8 +: 8] <= in_d;
			if (ri_n == 14'd12)
				ri_tl[15:8] <= in_d;
			if (ri_n == 14'd13)
				ri_tl[7:0] <= in_d;
			if (rf_we)
				rf_wptr <= rf_wptr + 12'd1;
			ri_act <= ~in_l;
			if (ri_wd)
				ri_drop <= 1'b1;	// the rest of it
			if (ri_end) begin
				if (ri_accept) begin
					rxl_mem[rxl_wptr[3:0]] <= {ri_runt, ri_wd, ri_crc_n != CRC_RESIDUE,
						om_q & {2{lb_any}},
						(ri_tl > 16'd1500), ri_len, ri_stored};
					rxl_wptr <= rxl_wptr + 5'd1;
					rf_fstart <= rf_wptr + {11'd0, rf_we};
				end else
					rf_wptr <= rf_fstart;
			end
		end
	end
end

//--------------------------------------------------------------------
// main sequencer and CSRs
//--------------------------------------------------------------------
reg         id_done;
reg  [5:0]  id_cnt;
reg  [1:0]  csr0_ip;
reg         csr0_sa;
reg  [15:2] csr0_iv;
reg  [31:0] csr3_q, csr4_q, csr7_q, csr11_q, csr12_q;
reg  [7:0]  csr13_q;
reg         csr3_set, csr4_set;
reg         ti, ri, ru, me, rw, tw;
reg         ti_ic;			// TI due with the next descriptor
reg         tx_poll, rx_poll, ru_arm, rx_check;
reg         rx_redo;		// CSR3 written while the descriptor is read
reg         tx_halt;		// watchdog: stopped until CSR6 is written
reg  [31:2] tx_ptr, rx_ptr;

// transmit descriptor in progress
reg  [15:0] td1;		// TDES1<31:16>
reg  [14:0] t_bs;
reg  [31:0] t_addr;		// buffer byte address
reg  [14:0] t_rem;
reg  [31:0] t_word;
reg         tx_in_frame, tx_setup, tx_se, tx_le, tx_tn, tx_to, tx_ac;
reg  [16:0] tx_wd;		// bytes left to the watchdog; no limit: 131064
reg  [11:0] tx_flen;
reg  [6:0]  so_cnt;
reg  [55:0] so_acc;

// receive frame in progress
reg         r_ca, r_va, r_vt;
reg  [14:0] r_bs;
reg  [31:0] r_addr;
reg  [14:0] r_rem;		// room left in buffer
reg         rx_in_frame, r_first, r_lastseg, r_le, r_tn, r_bo;
reg  [13:0] f_true;
reg  [11:0] f_rem;		// bytes left in the FIFO for this frame
reg         f_rf, f_wd, f_ce, f_ft;
reg  [1:0]  f_dt;
reg  [31:0] w_acc;
reg  [3:0]  w_be;
reg  [31:2] w_addr;

// next PTE of the buffer in progress
reg  [31:2] p_ptr;
reg         p_rx;		// a receive buffer
wire        t_va = td1[14] & (td1[13:12] == 2'b00) & ~td1[15];
wire        p_vt = p_rx ? r_vt : td1[7];

wire        st = csr6_q[11];
wire        sr = csr6_q[10];
wire [11:0] tf_used = tf_wptr - tf_rptr;
// the FIFO holds one longest frame: the next starts when it is empty and,
// in loopback, when a running receiver has room for it
wire        tx_space = (tf_used == 12'd0) && (txl_used < 5'd15) &&
		       (~lb_any | rx_room | (rs != PS_RUN));

wire [7:0]  t_byte = t_word[t_addr[1:0]*8 +: 8];
assign tf_we = (state == S_TBYTE) && !tx_setup && (tx_flen < FRAME_CAP);
assign tf_wd = t_byte;
assign flt_we = (state == S_TBYTE) && tx_setup && (so_cnt[2:0] == 3'd7);
assign flt_waddr = so_cnt[6:3];
assign flt_wd = {t_byte, so_acc};

wire        rx_pop  = (state == S_RDATA) && (f_rem != 12'd0) && (r_rem != 15'd0);
wire        rx_skip = (state == S_RSKIP);
assign rf_rptr_d = rf_rptr + {11'd0, rx_pop} + (rx_skip ? f_rem : 12'd0);

wire        tl_err = (f_true > 14'd1518);
wire        ce_err = r_lastseg & f_ce;
wire        le_err = r_lastseg & (r_le | f_wd);
wire        rf_err = r_lastseg & f_rf;
wire [15:0] rdes0 = {tl_err | le_err | ce_err | r_tn | rf_err, le_err,
		     f_dt, rf_err, r_bo, r_first, r_lastseg, tl_err,
		     1'b0, f_ft, 1'b0, r_tn, 1'b0, ce_err, 1'b0};

// transmit status of a frame's last descriptor
wire        tx_fc = lb_int & csr6_q[6];		// forced collision
wire [1:0]  tx_nclo = {2{lb_int}};
wire        tx_fin = !tx_setup && !tx_le && !tx_tn && td1[9];
// the FCS still to come does not fit into the time left
wire        tx_wd_end = !tx_fc && (tx_wd[16:2] == 15'd0);

// an answer with dma_err is taken only by the error block
wire        dma_ok = dma_ack & ~dma_err;
wire        csr3_we = csr_wr && id_done && !rst_pend && addr == 4'd3 && rs != PS_RUN;
wire [15:0] tt_lim = wd_lim(csr9_q[15:0]);

// no frame under way on any path: the operating mode can change
wire        line_idle = !ri_act && !lr_act && !lr_fcs && !rx_valid && !dr_act && txl_used == 5'd0;
wire        om_ok = (om_q == csr6_q[9:8]);

always @(posedge clk) begin
	if (reset) begin
		srst <= 1'b0;
	end else begin
		srst <= rst_pend && !srst && state == S_IDLE && !dma_req;
	end
end

always @(posedge clk) begin
	if (reset || srst) begin
		state <= S_IDLE;
		ts <= PS_STOP;
		rs <= PS_STOP;
		rst_pend <= 1'b0;
		om_q <= 2'b00;
		csr6_q <= CSR6_INIT;
		id_done <= 1'b0;
		id_cnt <= 6'd0;
		csr3_set <= 1'b0;
		csr4_set <= 1'b0;
		ti <= 1'b0;
		ri <= 1'b0;
		ru <= 1'b0;
		me <= 1'b0;
		rw <= 1'b0;
		tw <= 1'b0;
		ti_ic <= 1'b0;
		txl_new <= 1'b0;
		tx_poll <= 1'b0;
		rx_poll <= 1'b0;
		ru_arm <= 1'b0;
		rx_check <= 1'b0;
		rx_redo <= 1'b0;
		rx_drop <= 1'b0;
		tx_halt <= 1'b0;
		csr0_ip <= 2'd0;
		csr0_sa <= 1'b0;
		csr0_iv <= 14'd0;
		csr9_q <= CSR9_INIT;
		csr11_q <= 32'd0;
		csr12_q <= 32'd0;
		csr13_q <= 8'd0;
		flt_valid <= 1'b0;
		flt_hash <= 1'b0;
		flt_inv <= 1'b0;
		dma_req <= 1'b0;
		dma_wr <= 1'b0;
		dma_be <= 4'h0;
		tx_in_frame <= 1'b0;
		tx_setup <= 1'b0;
		rx_in_frame <= 1'b0;
		f_rem <= 12'd0;
		rf_rptr <= 12'd0;
		rxl_rptr <= 5'd0;
		w_be <= 4'h0;
		if (reset) begin
			csr3_q <= 32'd0;
			csr4_q <= 32'd0;
			csr7_q <= 32'd0;
			tx_ptr <= 30'd0;
			rx_ptr <= 30'd0;
			tf_wptr <= 12'd0;
			tf_fstart <= 12'd0;
			txl_wptr <= 5'd0;
		end else
			tf_wptr <= tf_fstart;	// drop an unfinished frame
	end else begin
		rf_rptr <= rf_rptr_d;
		txl_new <= 1'b0;
		rx_drop <= 1'b0;
		if (!id_done && !rst_pend) begin
			id_cnt <= id_cnt + 6'd1;
			if (id_cnt == 6'd63)
				id_done <= 1'b1;
		end

		//---------------- CSR writes ----------------
		if (csr_wr && id_done && !rst_pend) begin
			case (addr)
			4'd0: begin
				if (be[3]) begin
					csr0_ip <= wdata[31:30];
					csr0_sa <= wdata[29];
				end
				if (be[1]) csr0_iv[15:8] <= wdata[15:8];
				if (be[0]) csr0_iv[7:2] <= wdata[7:2];
			end
			4'd1: begin
				tx_poll <= 1'b1;
				rx_poll <= 1'b1;
			end
			4'd2: rx_poll <= 1'b1;
			4'd3: if (csr3_we) begin
				csr3_q <= (csr3_q & ~bemask) | (wdata & bemask);
				rx_ptr <= (csr3_q[31:2] & ~bemask[31:2]) | (wdata[31:2] & bemask[31:2]);
				csr3_set <= 1'b1;
			end
			4'd4: if (ts != PS_RUN) begin
				csr4_q <= (csr4_q & ~bemask) | (wdata & bemask);
				tx_ptr <= (csr4_q[31:2] & ~bemask[31:2]) | (wdata[31:2] & bemask[31:2]);
				csr4_set <= 1'b1;
			end
			4'd5: begin
				if (be[0]) begin
					if (wdata[1]) ti <= 1'b0;
					if (wdata[2]) ri <= 1'b0;
					if (wdata[3]) ru <= 1'b0;
					if (wdata[4]) me <= 1'b0;
					if (wdata[5]) rw <= 1'b0;
					if (wdata[6]) tw <= 1'b0;
				end
			end
			4'd6: begin
				if (wdata[31] && be[3]) begin
					rst_pend <= 1'b1;
					id_done <= 1'b0;
				end
				else begin
					tx_halt <= 1'b0;
					csr6_q <= (csr6_q & ~bemask[30:0]) | (wdata[30:0] & bemask[30:0]);
				end
			end
			4'd7: csr7_q <= (csr7_q & ~bemask) | (wdata & bemask);
			4'd9: begin
				if (rs == PS_STOP)
					csr9_q[31:16] <= (csr9_q[31:16] & ~bemask[31:16]) | (wdata[31:16] & bemask[31:16]);
				if (ts == PS_STOP)
					csr9_q[15:0] <= (csr9_q[15:0] & ~bemask[15:0]) | (wdata[15:0] & bemask[15:0]);
			end
			4'd11: csr11_q <= (csr11_q & ~bemask) | (wdata & bemask);	// diagnostic,
			4'd12: csr12_q <= (csr12_q & ~bemask) | (wdata & bemask);	// storage only
			4'd13: if (be[0]) csr13_q <= wdata[7:0];
			default: ;
			endcase
		end

		//---------------- sequencer ----------------
		case (state)
		S_IDLE: if (id_done) begin
			if (ts == PS_STOP && rs == PS_STOP && line_idle)
				om_q <= csr6_q[9:8];

			// transmit process state changes
			if (!st) begin
				if (ts == PS_SUSP || (ts == PS_RUN && !tx_in_frame)) begin
					ts <= PS_STOP;
					tx_in_frame <= 1'b0;
					tf_wptr <= tf_fstart;
				end
			end else if (ts == PS_STOP && csr4_set && om_ok && !tx_halt)
				ts <= PS_RUN;
			else if (ts == PS_SUSP && tx_poll) begin
				ts <= PS_RUN;
				tx_poll <= 1'b0;
			end
			if (ti_ic && ts != PS_RUN) begin
				ti <= 1'b1;
				ti_ic <= 1'b0;
			end

			// receive process state changes
			if (!sr) begin
				if (rs != PS_STOP && !rx_in_frame)
					rs <= PS_STOP;
			end else if (rs == PS_STOP && csr3_set && om_ok) begin
				rs <= PS_RUN;
				rx_check <= 1'b1;
				ru_arm <= 1'b1;
			end

			// work selection
			if (!rst_pend) begin
				if (rx_in_frame ||
				    (sr && ((rs == PS_RUN && rx_check) || (rs == PS_SUSP && rx_poll) ||
					    (rs != PS_STOP && rxl_rdy))))
					state <= S_RD0;
				else if (ts == PS_RUN && (st || tx_in_frame) &&
					 (tx_in_frame || tx_space))
					state <= S_TD0;
			end
		end

		//---------------- transmit ----------------
		S_TD0: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= tx_ptr;
				dma_be <= 4'hf;
				tx_poll <= 1'b0;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				if (ti_ic)
					ti <= 1'b1;
				ti_ic <= 1'b0;
				if (!dma_rdata[31]) begin
					if (tx_in_frame) begin
						tx_in_frame <= 1'b0;
						tf_wptr <= tf_fstart;
					end
					ts <= PS_SUSP;
					ti <= 1'b1;
					state <= S_IDLE;
				end else
					state <= S_TD1;
			end
		end
		S_TD1, S_TD2, S_TD3: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= tx_ptr + ((state == S_TD1) ? 30'd1 :
						      (state == S_TD2) ? 30'd2 : 30'd3);
				dma_be <= 4'hf;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				if (state == S_TD1) begin
					td1 <= dma_rdata[31:16];
					state <= S_TD2;
				end else if (state == S_TD2) begin
					t_bs <= dma_rdata[30:16];
					t_addr[8:0] <= dma_rdata[8:0];
					state <= S_TD3;
				end else begin
					p_ptr <= dma_rdata[31:2];
					p_rx <= 1'b0;
					if (!t_va)
						t_addr <= dma_rdata;
					state <= S_TDEC;
				end
			end
		end
		S_TDEC: begin
			tx_le <= 1'b0;
			tx_tn <= 1'b0;
			tx_to <= 1'b0;
			tx_se <= 1'b0;
			tx_setup <= 1'b0;
			if (td1[15]) begin			// chain
				tx_ptr <= t_addr[31:2];
				state <= S_IDLE;
			end else if (td1[13:12] == 2'b10) begin	// setup frame
				tx_setup <= 1'b1;
				tx_se <= (t_bs != 15'd128);
				t_rem <= (t_bs == 15'd128) ? 15'd128 : 15'd0;
				so_cnt <= 7'd0;
				state <= S_TDATA;
			end else if (td1[13:12] == 2'b11) begin	// diagnostic
				tx_setup <= 1'b1;
				state <= S_TWB;
			end else if (td1[10]) begin		// first segment
				if (tx_in_frame)
					tf_wptr <= tf_fstart;
				tx_in_frame <= 1'b1;
				tx_ac <= td1[11];
				tx_flen <= 12'd0;
				tx_wd <= {tt_lim, 1'b0} - 17'd8;	// preamble
				t_rem <= t_bs;
				state <= (t_va && t_bs != 15'd0) ? S_PTE : S_TDATA;
			end else if (!tx_in_frame) begin	// segment out of order
				tx_le <= 1'b1;
				t_rem <= 15'd0;
				state <= S_TWB;
			end else begin
				t_rem <= t_bs;
				state <= (t_va && t_bs != 15'd0) ? S_PTE : S_TDATA;
			end
		end
		S_TDATA: begin
			if (t_rem == 15'd0) begin
				tx_to <= tx_wd_end && tx_fin && !tx_ac;
				state <= S_TWB;
			end else if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= t_addr[31:2];
				dma_be <= 4'hf;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				t_word <= dma_rdata;
				state <= S_TBYTE;
			end
		end
		S_TBYTE: begin
			if (tx_setup) begin
				if (so_cnt[2:0] != 3'd7)
					so_acc[so_cnt[2:0]*8 +: 8] <= t_byte;
				so_cnt <= so_cnt + 7'd1;
			end else if (tf_we) begin
				tf_wptr <= tf_wptr + 12'd1;
				tx_flen <= tx_flen + 12'd1;
			end
			tx_wd <= tx_wd - 17'd1;
			t_addr <= t_addr + 32'd1;
			t_rem <= t_rem - 15'd1;
			if (tx_wd_end && tx_wd[1:0] == 2'd0 && !tx_setup) begin
				tx_to <= 1'b1;
				state <= S_TWB;
			end else if (t_va && t_addr[8:0] == 9'h1ff && t_rem != 15'd1)
				state <= S_PTE;
			else if (t_addr[1:0] == 2'd3 || t_rem == 15'd1)
				state <= S_TDATA;
		end
		S_TWB: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b1;
				dma_addr <= tx_ptr;
				dma_be <= 4'hf;
				dma_wdata <= {16'h0000,
					      tx_se | tx_le | tx_tn | tx_to | (tx_fin & (tx_fc | tx_nclo[0])),
					      tx_to, tx_se, tx_le,
					      tx_nclo & {2{tx_fin}}, 1'b0, tx_fin & tx_fc,
					      5'd0, tx_tn, 2'b00};
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				dma_wr <= 1'b0;
				tx_ptr <= tx_ptr + 30'd4;
				state <= S_IDLE;
				if (tx_setup) begin
					if (!tx_se && !td1[12]) begin
						flt_valid <= 1'b1;
						flt_hash <= td1[9];
						flt_inv <= td1[10];
					end
					ti_ic <= td1[8];
				end else if (tx_le || tx_tn) begin
					ti <= 1'b1;
					ts <= PS_SUSP;
				end else if (tx_to) begin
					tw <= 1'b1;
					ts <= PS_STOP;
					tx_halt <= 1'b1;
					tx_in_frame <= 1'b0;
					tf_wptr <= tf_fstart;
				end else if (td1[9]) begin	// last segment
					tx_in_frame <= 1'b0;
					if (tx_flen != 12'd0 && !tx_fc) begin
						txl_mem[txl_wptr[3:0]] <= {tx_ac, tx_flen};
						txl_wptr <= txl_wptr + 5'd1;
						txl_new <= 1'b1;
						tf_fstart <= tf_wptr;
					end else
						tf_wptr <= tf_fstart;
					ti_ic <= td1[8];
				end
			end
		end

		//---------------- receive ----------------
		S_RD0: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= rx_ptr;
				dma_be <= 4'hf;
				rx_poll <= 1'b0;
				if (rx_poll)
					ru_arm <= 1'b1;
				rx_redo <= csr3_we;
			end else if (!dma_ack) begin
				if (csr3_we)
					rx_redo <= 1'b1;
			end else if (!dma_err) begin
				dma_req <= 1'b0;
				if (rx_redo || csr3_we) begin	// that of the old list
					rx_poll <= 1'b1;
					state <= S_IDLE;
				end else if (!dma_rdata[31] && !rx_in_frame) begin
					rs <= PS_SUSP;
					if (ru_arm) begin
						ru <= 1'b1;
						ru_arm <= 1'b0;
					end
					if (rxl_rdy) begin	// no buffer for this frame
						{f_rf, f_wd, f_ce, f_dt, f_ft, f_true, f_rem} <= rxl_mem[rxl_rptr[3:0]];
						rxl_rptr <= rxl_rptr + 5'd1;
						rx_drop <= 1'b1;
						state <= S_RSKIP;
					end else
						state <= S_IDLE;
				end else begin
					rs <= PS_RUN;
					rx_check <= 1'b1;
					ru_arm <= 1'b1;
					state <= S_RD1;
				end
			end
		end
		S_RD1, S_RD2, S_RD3: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= rx_ptr + ((state == S_RD1) ? 30'd1 :
						      (state == S_RD2) ? 30'd2 : 30'd3);
				dma_be <= 4'hf;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				if (state == S_RD1) begin
					{r_ca, r_va, r_vt} <= dma_rdata[31:29];
					state <= S_RD2;
				end else if (state == S_RD2) begin
					r_bs <= dma_rdata[30:16];
					r_addr[8:0] <= dma_rdata[8:0];
					state <= S_RD3;
				end else begin
					p_ptr <= dma_rdata[31:2];
					p_rx <= 1'b1;
					if (!r_va)
						r_addr <= dma_rdata;
					r_rem <= r_bs;
					if (r_ca) begin
						rx_ptr <= dma_rdata[31:2];
						state <= S_IDLE;
					end else if (!rx_in_frame && !rxl_rdy) begin
						rx_check <= 1'b0;	// descriptor ready
						state <= S_IDLE;
					end else begin
						if (!rx_in_frame) begin
							rx_in_frame <= 1'b1;
							r_first <= 1'b1;
							r_le <= 1'b0;
							r_tn <= 1'b0;
							r_bo <= 1'b0;
							{f_rf, f_wd, f_ce, f_dt, f_ft, f_true, f_rem} <= rxl_mem[rxl_rptr[3:0]];
							rxl_rptr <= rxl_rptr + 5'd1;
						end
						w_be <= 4'h0;
						state <= r_va ? S_PTE : S_RDATA;
					end
				end
			end
		end
		S_RDATA: begin
			if (f_rem == 12'd0 || r_rem == 15'd0)
				state <= (w_be != 4'h0) ? S_RWR : S_RNEXT;
			else begin
				w_acc[r_addr[1:0]*8 +: 8] <= rf_q;
				w_be[r_addr[1:0]] <= 1'b1;
				if (w_be == 4'h0)
					w_addr <= r_addr[31:2];
				r_addr <= r_addr + 32'd1;
				r_rem <= r_rem - 15'd1;
				f_rem <= f_rem - 12'd1;
				if (r_addr[1:0] == 2'd3)
					state <= S_RWR;
			end
		end
		S_RWR: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b1;
				dma_addr <= w_addr;
				dma_be <= w_be;
				dma_wdata <= w_acc;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				dma_wr <= 1'b0;
				w_be <= 4'h0;
				state <= (r_va && r_addr[8:0] == 9'd0 && r_rem != 15'd0 && f_rem != 12'd0) ? S_PTE : S_RDATA;
			end
		end
		S_RNEXT: begin
			if (f_rem == 12'd0) begin
				r_lastseg <= 1'b1;
				state <= S_RWB;
			end else if (csr6_q[7]) begin		// no data chaining
				r_lastseg <= 1'b1;
				r_bo <= 1'b1;
				state <= S_RSKIP;
			end else begin
				p_ptr <= rx_ptr + 30'd4;
				state <= S_RN0;
			end
		end
		// is there a next buffer? If not, the frame ends in this one
		S_RN0, S_RN1, S_RN3: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= p_ptr + ((state == S_RN0) ? 30'd0 :
						     (state == S_RN1) ? 30'd1 : 30'd3);
				dma_be <= 4'hf;
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				if (state == S_RN0) begin
					r_lastseg <= ~dma_rdata[31];
					r_le <= ~dma_rdata[31];
					state <= dma_rdata[31] ? S_RN1 : S_RSKIP;
				end else if (state == S_RN1)
					state <= dma_rdata[31] ? S_RN3 : S_RWB;
				else begin			// chain
					p_ptr <= dma_rdata[31:2];
					state <= S_RN0;
				end
			end
		end
		S_RSKIP: begin
			f_rem <= 12'd0;
			state <= rx_in_frame ? S_RWB : S_IDLE;
		end
		S_RWB: begin
			if (!dma_req) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b1;
				dma_addr <= rx_ptr;
				dma_be <= 4'hf;
				dma_wdata <= {1'b0, 1'b0, f_true, rdes0};
			end else if (dma_ok) begin
				dma_req <= 1'b0;
				dma_wr <= 1'b0;
				rx_ptr <= rx_ptr + 30'd4;
				r_first <= 1'b0;
				if (r_lastseg) begin
					rx_in_frame <= 1'b0;
					ri <= 1'b1;
					if (f_wd)
						rw <= 1'b1;
					state <= S_IDLE;
				end else
					state <= S_RD0;
			end
		end

		//---------------- buffer page ----------------
		S_PTE: begin
			if (!dma_req && p_vt) begin
				dma_req <= 1'b1;
				dma_wr <= 1'b0;
				dma_addr <= p_ptr;
				dma_be <= 4'hf;
			end else if (!p_vt || dma_ok) begin
				dma_req <= 1'b0;
				p_ptr <= p_ptr + 30'd1;
				if (p_vt && dma_rdata[31]) begin
					if (p_rx)
						r_addr[31:9] <= {2'b00, dma_rdata[20:0]};
					else
						t_addr[31:9] <= {2'b00, dma_rdata[20:0]};
					state <= p_rx ? S_RDATA : S_TDATA;
				end else if (p_rx) begin
					r_tn <= 1'b1;
					r_lastseg <= 1'b1;
					state <= S_RSKIP;
				end else begin
					tx_tn <= 1'b1;
					tx_in_frame <= 1'b0;
					tf_wptr <= tf_fstart;
					state <= S_TWB;
				end
			end
		end
		default: state <= S_IDLE;
		endcase

		if (dma_req && dma_ack && dma_err) begin
			dma_req <= 1'b0;
			dma_wr <= 1'b0;
			state <= S_IDLE;
			ts <= PS_STOP;
			rs <= PS_STOP;
			csr3_set <= 1'b0;
			csr4_set <= 1'b0;
			tx_in_frame <= 1'b0;
			rx_in_frame <= 1'b0;
			tf_wptr <= tf_fstart;
			rf_rptr <= rf_rptr + f_rem;	// rest of its frame
			f_rem <= 12'd0;
			me <= 1'b1;
		end
	end
end

//--------------------------------------------------------------------
// CSR read, interrupt
//--------------------------------------------------------------------
wire irq_sum = ti | ri | ru | me | rw | tw;
assign irq = csr6_q[30] & irq_sum;
assign ivec = {csr0_iv, 2'b00};
assign ipl = csr0_ip;

always @(*) begin
	case (addr)
	4'd0:  rdata = {csr0_ip, csr0_sa, 13'h1fff, csr0_iv, 2'b11};
	4'd1, 4'd2: rdata = 32'hffffffff;
	4'd3:  rdata = csr3_q;
	4'd4:  rdata = csr4_q;
	4'd5:  rdata = {id_done, 1'b0, 4'b0000, ts, rs, 3'b111, om_q, 1'b1,
			8'hff, 1'b0, tw, rw, me, ru, ri, ti, irq_sum};
	4'd6:  rdata = {1'b0, csr6_q} | CSR6_MBO;
	4'd7:  rdata = csr7_q;
	4'd9:  rdata = csr9_q;
	4'd10: rdata = {11'd0, REV, mfc};
	4'd11: rdata = csr11_q;
	4'd12: rdata = csr12_q;
	4'd13: rdata = {24'd0, csr13_q};
	4'd15: rdata = 32'h0000ffff;
	default: rdata = 32'd0;
	endcase
end

endmodule

`default_nettype wire
