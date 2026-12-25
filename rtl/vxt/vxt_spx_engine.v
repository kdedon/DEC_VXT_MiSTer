// SPX (DEC 21-30389 scan processor + TBC) drawing engine for the VXT 2000.
//
// The scanproc microcode is not emulated: the MPC value written selects a
// fixed-function unit.  Semantics follow the SPX option ROM's self-tests
// (docs/VXT_SPX_OPS.md); register sequencing and FIFOs follow open-simh
// VAX/vax4xx_ve.c.
//
// Common rules:
//   * Pixel (x, y) of an op is at DSTPIX[23:0] + (y-YS)*dpitch + (x-XS), the
//     source at SRCPIX[23:0] + (y-YS)*spitch + (x-XS); STRIDE = spitch<<16 |
//     dpitch; XS..YE are 16.16 (integer parts used).  No clipping; addresses
//     wrap at 32 MB.
//   * Extent: x in [XS, XE), or [XE, XS) when COMMAND bit 0 (X decrement);
//     likewise y with bit 1.  Rows run in the Y direction given; each row is
//     read whole (in passes of up to 2032 pixels, taken in the X direction)
//     before it is written.
//   * 32-bit FG, BG, MAIN3, SRCMASK, DSTMASK: byte lane = byte address & 3.
//   * DESTLOOP[3:0] = X11 GX function f(s, d); result written under mask K:
//     d' = (d & ~K) | (f(s, d) & K).  For the entries below K is all planes,
//     ANDed with SRCMASK when COMMAND bit 17 is set and with DSTMASK when
//     bit 24 is set (it masks the source; only the self-test uses it, onto
//     a zero destination).  The X server keeps link words in 0x21F4.
// Entries:
//   0x2019, 0x23AE  fill: s = FG.  With COMMAND bit 15 set:
//          trapezoid.  Edges start at XS / XE (swapped with the slopes 0x3C8 /
//          0x3CC when X decrements), each row draws [xl, xr); edge step: carry
//          c = 0: f += slope.frac, c = carry out; c = 1: f -= w, c = no borrow;
//          x += slope.int + c; w = YS[15:0] (left), YE[15:0] (right).  When Y
//          decrements the edges step once before the first row (YS-1).
//   0x201A, 0x23CB, 0x00A9  copy family, by DESTLOOP
//          bits 18:17: 00 copy (s = source pixel); 01 transparent stipple
//          (pixel written only when source & MAIN3 != 0, s = FG); 1x opaque
//          stipple (s = source & MAIN3 ? FG : BG).
//          Fills and copies with COMMAND bit 5 draw only inside 0x21C0 ..
//          0x21C4-1 ({y, x}, the frame of XS / YS), apart from the X clip.
//   0x2099  vector XS,YS to XE,YE, fill function (s = FG),
//          Bresenham normalised to x0 <= x1, |dy| <= |dx|, err = 2dy-dx-1;
//          COMMAND bit 11 skips the first point, bit 10 the last.
//   X server zero-width lines: MPC 0x639C with 0x7A4 = 0x03B3 or 0x239D
//          (other pitch or a clip list: 0x6000 / 0x2001 bound at load
//          address 0x39C, X:BE824), 0x6000 with 0x2001, dashed 0x6134 with
//          0x2137 / 0x23B9.  Points are {y, x}
//          plus the drawable origin 0x2208, pixel (0, 0) at DSTPIX.  Page
//          D/E 0x300 or 0x330 sets the current point; 0x308 = {y, x}, 0x31C
//          = {dy, dx} or 0x310 = {y, x} draws from it to the new point, which
//          becomes current; 0x338 = {y, x} plots one pixel.  Same Bresenham
//          as 0x2099 but from the start point (no swap), clipped per pixel
//          to 0x23C0 .. 0x23C4-1, COMMAND bit 10 skips the last pixel (none
//          drawn for a zero length), s = FG, K = SRCMASK, GX DESTLOOP[3:0].
//          Dashes: MPC 0x03AC takes mask 0x234 (bit 0 first, 1 = on) and
//          length 0x238; the phase starts at (0x226C/0x126C >> 2) mod length
//          on each 0x300 / 0x330 write and steps per pixel across lines.
//          Off pixels are skipped, or drawn in BG when 0x268 low = 0x239F
//          (double dash) at the 0x03AC write.
//   0x201F / 0x201E  stream write / read through FIFO 0 (also the simh
//          entries 0x001F, 0x0053, 0x239C, 0x23A2, direction from TBC CSR
//          bit 10).  XEND/YEND inclusive, 4 pixels per longword, byte 0
//          first; read data ANDed with READ_MASK[7:0].  0x201E waits for
//          TBC CSR bit 11 (STRR may be written after MPC).
//   The simh entries wait for TBC CSR bit 11 (stream status, set by a TBC CMD
//   stream command) before moving data: on the VXT, 0x239C and 0x23A2 are X
//   server overlays, followed by the 0x39200004 start below, which aborts them.
//   0x2153, 0x23C0, 0x03C0  no-op, no done.
//   X server rectangles (from its write log): MPC 0x608F, 0x6010 or 0x639C
//          is written first (no-op here); the op runs on the size write to
//          wide-decode 0x324 (page D or E) = {h, w}, at 0x330 = {y, x} plus
//          the drawable origin 0x2208 (X:B68E8; 0x1208 before copies,
//          X:C264F), from DSTPIX (page D/E 0x7B8; bits 26:24 name the
//          plane of a 1-bit pixmap), pitch STRIDE (also at 0x3E8), source SRCPIX (0x7C0),
//          GX function DESTLOOP[3:0] (0x270 = {.., 0x2000 + alu}), K =
//          SRCMASK.  0x608F, 0x639C with 0x7A4 = 0x03A0 and 0x6000 with
//          0x7A4 = 0x0004 (rectangles X:C5144, spans X:C56F8): fill with FG.
//          0x6010 with 0x7A4 = 0x20A8 and 0x268 low = 0x0011: copy from the
//          source (fill with FG when COMMAND bit 6 is clear); 0x2012:
//          transparent stipple (FG where the source plane bit is set);
//          0x2014: opaque stipple (FG / BG).  The plane is SRCPIX bits 26:24.
//          Copies that may overlap (X:C2534, X:C29A0) instead write 0x330 =
//          {YS, XS} and then page E 0x310 = {YE, XE}, which starts the op:
//          corners (plus 0x2208) and SRCPIX as for COMMAND bits 0/1 (X / Y
//          decrement).  SRCPIX is absolute: the server adds the source's
//          origin itself (X:C26F6).
//          Patterns: 0x2147 loads XE pixels from SRCPIX into the pattern
//          store, W = the source pitch, H = XE / W (both powers of two up
//          to 16); 0x639C with 0x7A4 = 0x03B2 fills a rectangle with it,
//          pixel (x, y) from pattern (x + px, y + py) mod (W, H), as tile
//          (0x268 low 0x0011), transparent (0x2012) or opaque (0x2014)
//          stipple, GX of the overlay ALU (else GXcopy).  Started by
//          0x324: px, py = 0x330 + 0x2208; by page E 0x310: px = 0x268,
//          py = 0x26C.  0x239F with 0x7A4 =
//          0x239F (X:C5F14) fills a trapezoid as 0x2090 with the pattern,
//          px = 0x268 - XS, py = 0x26C at row YS.  Host references to the
//          scanproc wait while one is pending or running.
//          0x639C with 0x7A4 = 0x239E (X:C6BF0, text with a tiled or
//          stippled fill): source as for 0x6010 (SRCPIX, pitch STRIDE high;
//          0x268 low picks tile or stipple), drawn only where the 1-bit mask
//          at 0x1270 (pitch 0x2274 high, plane in bits 26:24) is set, clipped,
//          GX as at the 0x639C write.  The mask is drawn first as ImageText
//          into an off-screen pixmap (X:C3688).
//   0x2090 (X:C5CF0, after 0x608F) and 0x239D (X:C4B74, after 0x639C):
//          trapezoid fill as 0x2019 at absolute x, y (DSTPIX = the drawable's
//          pixel 0,0).  0x239D is a triangle: XE/SR/YE is the edge to the middle
//          vertex (left when COMMAND bit 0), whose weight goes with it; at
//          row YE it continues with slope 0x2270 and weight 0x226C[15:0], fraction
//          reset to 0xFFFF, down to row 0x226C[31:16]; GX is 0x2270[3:0] as
//          at the 0x639C write.
//   X server fills (0x608F, 0x6000/0x0004, 0x639C/0x03A0, 0x6010 fill),
//   copies, tiles and stipples started by 0x324 draw only inside the clip
//   0x23C0 .. 0x23C4-1, tested at {y, x} + 0x2208 (a tile of any size is
//   copied in tile-sized pieces from the grid point left of the rectangle,
//   X:C537C); trapezoids and triangles test their absolute x, y.  0x310 ops,
//   the 0x03B2 pattern fill, ROM entries and uploads are not clipped.
//   Clip list (GC clip of more than one box, X:B6264): the GC flush writes
//   r9D = {0x005F, ..}, r9E = {.., routine} and 0x400C = 0xBF000000 | the
//   list's longword address; the op then writes 0x0050 to MPC or 0x7A4 in
//   place of its routine, taken as r9E[15:0].  Line descriptors carry
//   0x005F in 0x2270 high instead of r9D; their 0x7A4 = 0x0050 marks them.  The list (16-byte entries
//   {x1, y1, x2, y2} in the 0x23C0 frame, max exclusive, then a pitch and an
//   address delta; x1 = 0x7FFF ends it) is read on each 0x400C write; the
//   first 64 boxes are kept.  While r9D high = 0x005F, X rectangle ops (not
//   0x310 ones, but including copies and 0x03B2), trapezoids, triangles, X
//   lines and X text draw only inside a kept box, as well as inside 0x23C0
//   .. 0x23C4-1.  A pixel (x, y) of a box (0x23C0 frame) is written at
//   DSTPIX + address delta + x + y * (pitch + pitch delta) (X:B6B5A-B6BAD);
//   copy sources are not moved.
//   0x239C after a write to register 0x8E: the X server's colormap store
//          (X:B5AA4), done at once.  Register 0x8E holds R, G, B in bytes
//          0-2 and the DoRed/DoGreen/DoBlue flags in byte 3; 0x8D holds the
//          entry's off-screen pixel address (0x3F000000 + W*H + 0x20 +
//          0x30 * pixel).  Both go out on cmap_* for the Bt459 palette.
//   0x23FA (X:BD488): overlay load.  CMAP_A (0x8D) bits 21:0 = the image's
//          longword address, CMAP_D (0x8E) = control-store base << 16.  The
//          image header holds the longword count n in bits 31:16; when the
//          last microword (longwords n-2, n-1) is an ALU write (low half
//          0xC3ED / 0xCBED), its bits 3:0 become the GX function of ALU entry
//          0x2000 + base, otherwise that entry is cleared.  The patterned
//          line overlays (label 0xD7 + alu, X:B7F58) instead end with 0xC965
//          after an ALU write (low half 0x8BED) whose operand bits 1 and 2
//          are swapped: GX = {b3, b1, b2, b0}.  An op whose 0x2270
//          low half is a set entry uses its GX: fills, lines, triangles; the
//          0x639C / 0x03B2 and 0x239F pattern fills and X text glyphs (else
//          GXcopy).  Host references to the scanproc wait until the entry
//          is set.
//   0x39200004 bit 30, written by the VXT X server after an overlay MPC (its
//   mapping of 0x39100000 is one page, so its "+0x204" lands here): FIFO 0
//   feeds the scanproc microcode (pixels, or overlay
//   microcode tables).  (XEND-XS+1)*(YEND-YS+1) pixels at 8, 1 or 16 bits
//   (COMMAND bit 31, bit 6, neither) are consumed, rounded down to
//   longwords; later FIFO words run as packets.  8- and 1-bit pixels are
//   written from DSTPIX (pitch STRIDE) under K = SRCMASK, a 1-bit pixel
//   (bit 0 leftmost) as all ones; 16-bit ones are dropped.  Scanproc
//   references wait while queued data is drawn.  A FIFO 0 clear (TBC 0x0C
//   bit 0) does not end it; a sync reset or MPC write does.
//   Uploads and reads take their rectangle from 0x330 / 0x300 when 0x300
//   was written after XS..YE.
//   MPC 0x21B0, text: each write of {advance, cell} to wide-decode 0xCE70
//   draws a glyph from the cache at SRCPIX + 16 * cell (a longword per row,
//   bit 0 leftmost) at DSTPIX (as at the MPC write) + YS * STRIDE + x, rows YS .. XS-1, columns
//   0 .. advance-1 (at most 32): FG where set, BG elsewhere when COMMAND bit
//   5, under K = SRCMASK, inside the clip 0x23C0 .. 0x23C4-1 ({y, x});
//   then x += advance (x = 0 at the MPC write).  A write to 0xCEB0 moves x
//   by its signed value before the next glyph (the X server's left bearing
//   and right overhang corrections).
//   X server text (r9C high 0x01D0, r9D low 0x21CB at the 0x21B0 write):
//   PolyText and ImageText send the same stream up to the chunk end, so
//   glyphs are drawn FG only and logged; MPC 0x03C7 (ImageText chunk end)
//   redraws the chunk's glyphs with BG, only in rows r9A high .. low-1 (the
//   font's ascent / descent box; YS .. XS-1 is the maximum glyph extent),
//   0x03B7 (PolyText) does not.  Both
//   then continue the string.
//   0x39200004 bit 31, after MPC 0x214D: the rectangle at 0x330 = {y, x}
//   of size 0x300 = {h-1, w-1} from DSTPIX (pitch STRIDE) is put into FIFO
//   1, 4 pixels per longword; all CPU references wait until it is done.
//   Fill/copy/vector/stream set cp_int_status bit 1 when done; STATUS bit 8
//   is cleared by the MPC write and set when no op is running or queued
//   (the ROM console polls it per glyph). Streams also clear TBC CSR bit 11.
// Direct framebuffer access (0x38000000, 4 MB window): writes change only
// the bits set in WRITE_MASK (read-merge-write unless the mask is all ones);
// reads return fb & READ_MASK.
//
// Differences from simh besides the above:
//   * Ops run as soon as MPC is written; done bits are held back until at
//     least DONE_MIN clocks after the start, so software that clears
//     cp_int_status right after writing MPC (NetBSD does) still sees done.
//     Fills, copies and vectors do not wait for that delay: the next op may
//     start, and the done bit is raised DONE_MIN clocks after the start of the
//     last op once the engine is idle.
//   * A stream continues where it stopped when FIFO 0 runs dry or fills
//     (simh restarts at XS,YS on every call).  Stream read stops at the end of
//     the rectangle, puts a final partial longword (zero-padded) and signals
//     done.  A diag FIFO 0 clear, sync reset or a new MPC write aborts a
//     stream without done.
//   * FIFO pointers wrap at the FIFO depth (simh wraps at the byte length).
//     Put and get read and write as byte offsets.  Writing put (the VXT X
//     server fills FIFO RAM directly, then writes put) sets the count to
//     FIFO_LEN - (put - get); simh only stores it.  While FIFO 1 holds read data
//     (0x214D) its count reads as the bytes queued, not the space free.
//   * A FIFO packet (header + data) is taken only when both longwords are
//     present, and packets wait while an op runs.
//
// Not emulated (docs/VXT_SPX.md); reported, none hang the bus:
//   * Other MPC entries, notably the X server's overlay routines (control
//     store 0x380-0x3DA, 0x000-0x011), plus MPC bits 13/14.
//     Report: dbg_unk_mpc pulses with dbg_mpc = the MPC value; sticky flag,
//     count and last value at 0x39BF0000/4/8; with UNKNOWN_DONE the op
//     completes at once (cp_int_status bit 1) so the X server does not hang.
//   * The microcode itself: UCODE_HI/LO (0x12C/0x3F8) writes go to a
//     1024 x 48 RAM, read back through the same registers.
//   * Wide-decode scanproc registers (4 KB pages 4-15 of the 0x39000000
//     window) are stored per page and read back but do not alias onto
//     engine registers; a write pulses dbg_unk_reg with dbg_reg_addr and
//     sets the sticky flag at 0x39BF0000 bit 1.  Pages 0-2 alias as in simh
//     (register = addr[9:2]); page 3 holds CMDALT/WRITE_MASK/READ_MASK.
//   * Other registers are stored and read back with no effect.
//   * cp_int_status bit 11+4n (FIFO n empty, FIFO_EMPTY_BITS) is off in
//     vxt_io: the kernel's handler counts bits 0x00888800 as errors.
//   * FIFOs 2 and 3 have pointers and counts but no storage.
//
// Address map (pa = 0x38000000 + {addr, 2'b00}):
//   38000000-38FFFFFF  direct framebuffer (pa[21:0], WRITE/READ_MASK)
//   39000000-39AFFFFF  scanproc, page = pa[15:12], register = pa[9:2]
//   39B00000           TBC registers, register = pa[9:2]
//   39B10000           Bt459: not decoded here (reads 0); route it elsewhere
//   39B20000/39B28000  FIFO 0 / FIFO 1 RAM (pa[13:2])
//   39BC0000-39FFFFFF  ROM/config, reads 0xC0000202
//   39BF0000-39BF000C  debug: unknown-MPC/register flags (write 0 clears);
//                      vxt_spx answers this range from the option ROM, so
//                      with SPX_DEBUG the same registers also read at
//                      39B0FF00-39B0FF0C,
//                      plus 39B0FF10 {stream starts, last MPC}, 39B0FF14
//                      last 0x39200004 value, 39B0FF18 {drain, e_st, d_st},
//                      39B0FF1C {FIFO 0 count, get index}
// Bus: sel held until ack; writes and register reads ack 2 clocks after sel,
// framebuffer accesses when the engine has done them (between rows of an op).
//
// Framebuffer port: MiSTer DDRAM style, 64-bit beats, beat address =
// byte address >> 3 (byte 0 of the buffer in beat 0 bits 7:0), bursts of
// up to 128 beats, one read burst outstanding; the memory must complete
// accesses from this port in order.
//
// Throughput: rows go through M10K line buffers: the source row (copy
// family) and the destination row (only when f depends on d or a mask lane
// is neither 00 nor FF) are read in bursts, then written 8 pixels per beat
// through a byte funnel shifter.  Vectors step one pixel per clock into a
// one-beat accumulator; a finished beat goes to a 4-entry write queue with
// byte enables, so the stepper does not wait for the port.  The destination
// is read (queue drained first) only under the same condition as rows.
// Streams run up to one pixel per clock through a one-beat cache.
//
// Speed (bench, memory latency 10, no stalls, 50 MHz clock):
//   speed 2 (full): fill 392 Mpx/s, long vector 0.99 px/clk (0.57 before the
//     write queue), 10-pixel vectors from FIFO packets 980 Kvec/s.
//   speed 1 (VAXstation 4000/90 LCSPX, 25 MHz): fill 18.2 Mpx/s, 266 Kvec/s.
//   speed 0 (VXT 2000 SPX, 20 MHz): fill 14.56 Mpx/s, 212.8 Kvec/s.
// Targets: DTJ Vol. 4 No. 3 Table 3, LCSPX 2D area fill 18.2 Mpx/s and 266
// Kvec/s (10-pixel vectors); the VXT board at 0.8 of that.  Speeds 0/1 pace
// every pixel written (fill, copy, stipple, vector, stream) at the fill rate
// (0.728 px per board clock; no separate copy or stipple figures exist) and
// charge each vector VEC_COST20/25, calibrated so back-to-back vector
// commands reach the target with the engine's own overhead included.
// Unthrottled, speed 1 ran 10-pixel vectors at 676 Kvec/s (clock-enable model).
//
// LCSPX = 1, the VAXstation 4000 board as its option ROM drives it:
//   * STATUS <31:24> reads 01.
//   * A write into FIFO k's command window appends two entries to the FIFO:
//     0x01000000 | the offset from 0x39000000, then the data.  An enabled
//     input FIFO's entries are taken in pairs, as on the VXT; here bits
//     21:20 = 2 with bits 19:17 = 1 name the FIFO memory, written at the
//     entry's offset.  Output FIFOs (CSR direction bit) are left to the host.
//   * All four FIFOs have memory (0x39B20000 + 0x8000 k).
//   * TBC CMD reads 0.
//   * LEGO table: on lego, lg_n Bt459 bus cycles are read from the frame
//     buffer at pixel lg_adr and given out on iw_*.  An entry is bit 0 of 16
//     pixels, first pixel in bit 0: <9:8> the Bt459 port, <7:0> the data.
//   * Streams 0x201F / 0x201E wait for the stream command and use the FIFO
//     the CMD input / output select names.
//   * A packet for CMD with bit 30 or 31 does what the VXT's 0x39200004
//     does. Streams 0x001F, 0x0053, 0x239C, 0x23A2 have no other start: an
//     engine waiting for it would leave the packet in the FIFO.
//   * A packet's page is bits 15:12 of its first entry: the X operations'
//     wide-decode pages are written that way too.
//
// One clock, synchronous active-high reset.
`default_nettype none

module vxt_spx_engine #(
    parameter        FIFO_AW         = 12,      // FIFO depth 2^FIFO_AW longwords
    parameter [11:0] DONE_MIN        = 12'd256, // min clocks from MPC to done
    parameter        UNKNOWN_DONE    = 1,
    parameter        FIFO_EMPTY_BITS = 1,
    parameter        SPX_DEBUG       = 0,       // debug registers at 0x39B0FF00
    parameter        LCSPX           = 0,       // VAXstation 4000 LCSPX board (see header)
    parameter [16:0] VEC_COST20      = 17'd70856, // vector setup, 1/1250 pixel units, speed 0
    parameter [16:0] VEC_COST25      = 17'd66215  // vector setup, 1/1250 pixel units, speed 1
) (
    input  wire        clk,
    input  wire        reset,

    input  wire        sel,
    input  wire        wr,
    input  wire [24:2] addr,
    input  wire [3:0]  be,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         ack,
    input  wire        hcap,            // posted write: release a hold after 2^14 clocks
    output wire        irq,

    input  wire        tick,            // frame tick (vblank start)
    input  wire        vbs,             // vertical blank start: sets interrupt status <3>
    input  wire        lego,            // play the LEGO table (LCSPX)
    input  wire [21:0] lg_adr,
    input  wire [10:0] lg_n,
    output reg         iw_req,          // Bt459 write cycle, held until iw_ack
    output reg  [1:0]  iw_port,
    output reg  [7:0]  iw_d,
    input  wire        iw_ack,
    input  wire [1:0]  speed,           // 0: VXT 20 MHz, 1: LCSPX 25 MHz, 2/3: unthrottled

    input  wire        fb_busy,
    output reg  [7:0]  fb_burstcnt,
    output reg  [21:0] fb_addr,
    input  wire [63:0] fb_dout,
    input  wire        fb_dout_ready,
    output reg         fb_rd,
    output reg  [63:0] fb_din,
    output reg  [7:0]  fb_be,
    output reg         fb_we,

    output reg         cmap_we,         // colormap store (see header)
    output reg  [23:0] cmap_adr,
    output reg  [31:0] cmap_dat,

    output wire        busy,
    output reg         dbg_unk_mpc,
    output reg  [15:0] dbg_mpc,
    output reg         dbg_unk_reg,
    output reg  [24:2] dbg_reg_addr
);

localparam [15:0] FIFO_LEN  = 16'd4 << FIFO_AW;     // bytes
localparam [15:0] FIFO_LEN2 = FIFO_LEN - 16'd8;     // two longwords present
localparam        FD        = 1 << FIFO_AW;

// ======================================================================
// Host decode
// ======================================================================
localparam [2:0] HC_NONE = 3'd0, HC_FB = 3'd1, HC_SCN = 3'd2, HC_TBC = 3'd3,
                 HC_FRAM = 3'd4, HC_ROM = 3'd5, HC_DBG = 3'd6;

wire       a_39b  = addr[24] & (addr[23:20] == 4'hB);
// LCSPX: 0x39000000 + 0x400000 k is FIFO k's command window, but for its
// last megabyte: the scanproc (k = 0, 1) or the TBC (k = 2)
wire       a_win  = (LCSPX != 0) & addr[24] & (addr[21:20] != 2'd3);
wire       a_scn  = (LCSPX != 0) ? addr[24] & ~addr[23] & (addr[21:20] == 2'd3)
                                 : addr[24] & (addr[23:20] <  4'hB);
wire       a_tbc  = a_39b & (addr[19:16] == 4'h0);
wire       a_fram = a_39b & (addr[19:17] == 3'b001) & ((LCSPX != 0) | ~addr[16]);
wire [1:0] a_fk   = addr[16:15];
wire       a_dbg  = a_39b & (addr[19:16] == 4'hF);
wire       a_rom  = (addr[24] & (addr[23:20] > 4'hB) & ~a_win) |
                    (a_39b & (addr[19:16] >= 4'hC) & ~a_dbg);
// LCSPX diagnostic view (0x39380000): 0x2300 + 4i is register file entry i
// (0x2200 + 4i, from i = 32 0x2100 + 4i), 0x2000 + 4i reads FF in each byte
// lane that the last write to entry i there left out, 0xA000 reads inverted
wire       a_dg   = (LCSPX != 0) & a_scn & addr[19];
wire       a_dgl  = a_dg & (addr[15:8] == 8'h20);
wire       a_dgb  = a_dg & (addr[15:8] == 8'h23);
wire [7:0] a_rg   = a_dgb ? {addr[7] ? 3'b011 : 3'b100, addr[6:2]} : addr[9:2];
wire [3:0] a_pg   = addr[15:12];

reg  [2:0] a_cls;
always @* begin
    a_cls = HC_NONE;
    if (!addr[24])   a_cls = HC_FB;
    else if (a_scn)  a_cls = HC_SCN;
    else if (a_tbc)  a_cls = HC_TBC;
    else if (a_fram) a_cls = HC_FRAM;
    else if (a_dbg)  a_cls = HC_DBG;
    else if (a_rom)  a_cls = HC_ROM;
end

// TBC FIFO register sets 0x10-0x2F: fifo = rg[5:3]-2, sub = rg[2:0]
wire       a_fset = (a_rg[7:6] == 2'd0) & (a_rg[5:3] >= 3'd2) & (a_rg[5:3] <= 3'd5);
wire [1:0] a_fi   = a_rg[4:3] ^ 2'b10;              // 2..5 -> 0..3

reg         h_busy;
reg  [2:0]  h_cls;
reg         h_wr;
reg  [24:2] h_a;
reg  [3:0]  h_be;
reg  [31:0] h_wd;
reg         h_getok;
reg  [2:0]  h_dg;           // diagnostic view read: <0> lanes, <1> inverted, <2> register file
reg  [2:0]  h_ltrr;
wire        x_hold, r_hold;
// SPX_DEBUG switches, written at 0x39B0FF20: <0> no pattern fill (0x639C/0x03B2
// and 0x239F do nothing), <1> TBC reads held during X operations too, <2> no X
// operations at all, <3> no references held, <4> no hold cap
reg  [4:0]  dbg_ctl;
reg         dbg_ha, dbg_nx, dbg_na, dbg_nc;     // dbg_ctl[1], [2], [3], [4], registered once more
// a reference is released after 2^15 clocks held, before the CPU's 2^16-clock
// bus timeout raises a machine check; a posted write after 2^14, as the CPU's
// next reference may wait behind it
reg  [15:0] h_wait;
always @(posedge clk)
    if (reset | ~sel | h_busy | ack) h_wait <= 16'd0;
    else if (~h_wait[15])            h_wait <= h_wait + 16'd1;
wire        h_cap   = ~((hcap ? h_wait[14] : h_wait[15]) & ~dbg_nc) & ~dbg_na;
// TBC reads (status polls) are answered while an X operation runs; an op can
// outlast the CPU bus timeout
// a byte or word write merges into the register's value, read first
wire        h_part  = wr & ~&be & (a_scn | a_tbc);
reg         h_pok;
wire        h_start = sel & ~h_busy & ~ack & ~(x_hold & h_cap & ~(a_tbc & ~wr & ~dbg_ha)) &
                      ~((u_hold | r_hold) & h_cap & a_scn) & ~(h_part & ~h_pok);
wire        h_rd0   = h_start & ~wr;

// ======================================================================
// Unified register write (host, or FIFO packet)
// ======================================================================
reg         dr_wr_pend;
reg  [31:0] scn_q, tbc_q;
reg  [31:0] d_hdr;
reg  [31:0] d_val;
wire        host_rw = h_start & wr & (a_scn | a_tbc) & ~a_dgl;
// command window write: the address entry now, the data on the next clock
reg  [15:0] f_cnt [0:3];
wire        w_p1    = h_start & wr & a_win & (f_cnt[addr[23:22]] >= 16'd8);
reg         w_p2;
always @(posedge clk) w_p2 <= ~reset & w_p1;
wire        rw_en   = host_rw | (dr_wr_pend & ~h_start & ~w_p2);
// 0x39200004 written by the host, with LCSPX a packet for TBC CMD: bit 30
// starts a FIFO 0 stream (drained)
wire        s_w4    = (LCSPX != 0) ? dr_wr_pend & ~h_start & ~w_p2 & rw_tbc & (rw_rg == 8'h01)
                                   : host_rw & a_scn & (addr[23:12] == 12'h200) & (a_rg == 8'h01);
wire [1:0]  s_w4d   = (LCSPX != 0) ? d_val[31:30] : wdata[31:30];
wire        s_trig  = s_w4 & s_w4d[0];
// bit 31 (after MPC 0x214D): read the rectangle at 0x330 / 0x300 into FIFO 1
wire        s_rtrig = s_w4 & s_w4d[1] & ~s_w4d[0];
// packet for the FIFO memory
wire        d_fram  = (LCSPX != 0) & d_hdr[21] & (d_hdr[19:17] == 3'b001);
wire        rw_fram = rw_en & ~host_rw & d_fram;
wire        rw_tbc  = host_rw ? a_tbc : d_hdr[21] & ((LCSPX == 0) | (d_hdr[19:16] == 4'd0));
wire [3:0]  rw_pg   = host_rw ? a_pg : (LCSPX != 0) ? d_hdr[15:12] : 4'd2;
wire [7:0]  rw_rg   = host_rw ? a_rg : d_hdr[9:2];
reg  [31:0] h_live;          // the value of a register that changes by itself
reg  [1:0]  h_lsel;          // its halves
wire [31:0] h_st    = a_tbc ? tbc_q : scn_q;
wire [31:0] h_old   = {h_lsel[1] ? h_live[31:16] : h_st[31:16], h_lsel[0] ? h_live[15:0] : h_st[15:0]};
wire [31:0] h_wdm   = {be[3] ? wdata[31:24] : h_old[31:24], be[2] ? wdata[23:16] : h_old[23:16],
                       be[1] ? wdata[15:8]  : h_old[15:8],  be[0] ? wdata[7:0]   : h_old[7:0]};
wire [31:0] rw_d    = host_rw ? h_wdm : d_val;
// only the lanes written: bits that act when written as ones
wire [31:0] rw_w    = host_rw ? wdata & {{8{be[3]}}, {8{be[2]}}, {8{be[1]}}, {8{be[0]}}} : d_val;
// the value is current one clock after the address, unless a register was
// just written (a microcode word takes a clock more) or a FIFO moved
reg         rw_enq;
wire        fe_pinc, fe_ginc;
always @(posedge clk) begin
    rw_enq <= rw_en;
    h_pok  <= sel & ~h_busy & ~ack & ~rw_en & ~rw_enq & ~fe_pinc & ~fe_ginc;
end
wire        rw_scn  = rw_en & ~rw_tbc & ~((LCSPX != 0) & ~host_rw & d_hdr[21]);
wire        rw_eng  = rw_scn & (rw_pg <= 4'd2);
wire        rw_p3   = rw_scn & (rw_pg == 4'd3);
wire        rw_t    = rw_en & rw_tbc;
wire        rw_fset = (rw_rg[7:6] == 2'd0) & (rw_rg[5:3] >= 3'd2) & (rw_rg[5:3] <= 3'd5);
wire [1:0]  rw_fi   = rw_rg[4:3] ^ 2'b10;
// X server operations (see header): wide-decode pages D and E
// with LCSPX they come as packets too
wire        x_pkt   = (LCSPX != 0) & ~host_rw;
wire        x_w     = (LCSPX != 0) ? rw_scn : host_rw & a_scn & ~a_tbc;
wire [9:0]  x_off   = x_pkt ? d_hdr[11:2] : addr[11:2];
wire [31:0] x_d     = x_pkt ? d_val : wdata;
wire        x_wide  = x_w & ((rw_pg == 4'hD) | (rw_pg == 4'hE));
wire        g_w     = x_w & (rw_pg == 4'hC) & (x_off == 10'h39C);   // 0xCE70
wire        g_eb    = x_w & (rw_pg == 4'hC) & (x_off == 10'h3AC);   // 0xCEB0

// ======================================================================
// Scanproc registers
// ======================================================================
// Justification: operand registers, latched by the engine at op start.
reg [31:0] r_xs, r_ys, r_xe, r_ye, r_dst, r_src, r_cmd, r_fg, r_bg, r_dloop;
reg [31:0] r_sm, r_dm, r_main3, r_stride, r_sl, r_sr;
reg [31:0] r_wmask, r_rmask;
reg [3:0]  r_pmen;          // 0x316C <25:24> read mask on, <17:16> write mask on
reg [15:0] r_mpc;
reg        mpc_go;
reg [31:0] r_cma, r_cmd8;
reg        cm_arm, cm_go;
reg [31:0] r_9a, x_pos, x_siz, x_ext, x_end;
reg [31:0] r_9d, r_9e;
reg [15:0] x_l2;
reg        x_mcl;           // 0x7A4 written as 0x0050: the op draws through the clip list
// Clip list (X:B6AB0): 0x400C = 0xBF000000 | list longword address, written
// by the GC flush of a GC whose clip has more than one box.  Such a GC's ops
// carry r9D high = 0x005F and write 0x0050 where they would write their own
// routine (MPC or 0x7A4); r9E low holds that routine (X:B89E1-B89FF).
reg [21:0] r_cl;
reg        cl_go;
wire       cl_mode = r_9d[31:16] == 16'h005F;
wire [15:0] mpc_d  = (rw_d[15:0] == 16'h0050 && r_9e[15:0] != 16'd0) ? r_9e[15:0] : rw_d[15:0];
wire       cl_w    = x_w & (rw_pg == 4'h4) & (x_off == 10'h003);
// X server triangles (MPC 0x239D): third edge {slope} and {y end, weight};
// GX as it was at MPC 0x639C (the triangle overwrites 0x2270)
reg [31:0] r_9b;
reg [3:0]  x_tgx;
reg        x_go, x_run, x_cor;
// zero-width lines: drawable origin (0x208), dash offset << 2 (0x26C), and
// the dash pattern taken at MPC 0x03AC: mask (0x234, bit 0 first), length
// (0x238), double dash when 0x268 low = 0x239F
reg [31:0] r_org, d_mask;
reg [5:0]  d_len;
reg        d_dbl;
// pattern store: for each row, the 8 bytes a beat takes at each rotation.
// A row of W pixels has W rotations (W = 4, pixels abcd: abcdabcd, bcdabcda,
// cdabcdab, dabcdabc).
reg [3:0]  p_wm, p_hm;      // W-1, H-1
reg [2:0]  p_pl;            // stipple plane
reg [8:0]  p_n, p_i;        // pixels to load, loaded
reg [127:0] p_acc;          // the row's pixels, shifted in at the top
reg [4:0]  p_k;             // pixels shifted into p_acc for the row
reg        p_ld;
reg [3:0]  p_wa, p_y, p_py, p_px, p_xi, p_rot;
reg        o_pat;           // rectangle source is the pattern
reg [15:0] x_lab;           // pattern kind: 0x0011, 0x2012 or 0x2014
wire        p_wr;           // p_acc holds a rotation of the loaded row
wire [3:0]  p_ws;           // which one
wire [3:0]  p_rn;           // rotation of the beat read next
// W-1 of each stored row, 4 bits a row
reg  [63:0] p_rw;
always @(posedge clk) if (p_wr) p_rw[{p_wa, 2'b00} +: 4] <= p_wm;
wire [3:0]  p_ry = p_y & p_hm;
wire [3:0]  p_rm = p_rw[{p_ry, 2'b00} +: 4];
reg  [63:0] p_q;
(* ramstyle = "M10K" *) reg [63:0] p_ram [0:255];
always @(posedge clk) begin
    if (p_wr) p_ram[{p_wa, p_ws}] <= p_acc[63:0];
    p_q <= p_ram[{p_ry, p_rn & p_rm}];
end
reg [9:0]  uc_addr;
reg [15:0] uc_hi;
wire       uc_we = rw_eng & (rw_rg == 8'hFE);

// Overlay ALUs (X:BE670 kind 7): an op's ALU entry 0x2000 + base names an
// overlay loaded at control store base by MPC 0x23FA.  Per base: {valid, GX}
// from the overlay's last microword (see E_ORDD).
reg        ov_we;
reg  [9:0] ov_wa;
reg  [4:0] ov_wd, ov_q;
reg        ov_m;
(* ramstyle = "M10K" *) reg [4:0] ov_tab [0:1023];
integer oi;
initial for (oi = 0; oi < 1024; oi = oi + 1) ov_tab[oi] = 5'd0;
always @(posedge clk) begin
    if (ov_we) ov_tab[ov_wa] <= ov_wd;
    ov_q <= ov_tab[r_dloop[9:0]];
    ov_m <= r_dloop[15:10] == 6'b001000;
end
wire       ov_hit = ov_m & ov_q[4];
wire [3:0] dl_gx  = ov_hit ? ov_q[3:0] : r_dloop[3:0];

always @(posedge clk) begin
    if (reset) begin
        r_xs <= 32'd0; r_ys <= 32'd0; r_xe <= 32'd0; r_ye <= 32'd0;
        r_dst <= 32'd0; r_src <= 32'd0; r_cmd <= 32'd0; r_fg <= 32'd0; r_bg <= 32'd0;
        r_dloop <= 32'd0; r_sm <= 32'd0; r_dm <= 32'd0; r_main3 <= 32'd0;
        r_stride <= 32'd0; r_sl <= 32'd0; r_sr <= 32'd0; r_mpc <= 16'd0;
        r_wmask <= 32'd0; r_rmask <= 32'd0; r_pmen <= 4'd0; uc_addr <= 10'd0; uc_hi <= 16'd0;
        ext_new <= 1'b0; r_cmin <= 32'd0; r_cmax <= 32'h04000500;
        r_rcmin <= 32'd0; r_rcmax <= 32'h04000500; r_9d <= 32'd0; r_9e <= 32'd0;
    end else begin
        if (rw_eng) case (rw_rg)
            8'h67:        r_main3 <= rw_d;
            8'h74, 8'hF4: r_xs  <= rw_d;
            8'h75, 8'hF5: r_ys  <= rw_d;
            8'h76, 8'hF6: r_xe  <= rw_d;
            8'h77, 8'hF7: r_ye  <= rw_d;
            8'h78:        r_dst <= rw_d;
            8'h79:        r_src <= rw_d;
            8'h7A, 8'hFA: r_stride <= rw_d;
            8'h7B:        r_cmd <= rw_d;
            8'h7C:        r_sm  <= rw_d;
            8'h7D:        r_dm  <= rw_d;
            8'h7F:        r_mpc <= mpc_d;
            8'h98, 8'hD8: r_fg  <= rw_d;
            8'h99, 8'hD9: r_bg  <= rw_d;
            8'h9C:        r_dloop <= rw_d;
            8'h70:        r_rcmin <= rw_d;
            8'h71:        r_rcmax <= rw_d;
            8'hF0:        r_cmin <= rw_d;
            8'hF1:        r_cmax <= rw_d;
            8'hF2:        r_sl  <= rw_d;
            8'hF3:        r_sr  <= rw_d;
            8'h4B: begin  uc_addr <= rw_d[25:16]; uc_hi <= rw_d[15:0]; end
            8'h9A:        r_9a   <= rw_d;
            8'h9B:        r_9b   <= rw_d;
            8'h82:        r_org  <= rw_d;
            8'h9D:        r_9d   <= rw_d;
            8'h9E:        r_9e   <= rw_d;
            8'h8D:        r_cma  <= rw_d;
            8'h8E:        r_cmd8 <= rw_d;
            default: ;
        endcase
        if (x_wide && x_off == 10'h1EE) r_dst <= rw_d;     // 0x7B8
        if (x_wide && x_off == 10'h1F0) r_src <= rw_d;     // 0x7C0
        if (x_wide && x_off == 10'h1E9) x_l2  <= mpc_d;     // 0x7A4
        if (x_wide && x_off == 10'h1E9) x_mcl <= rw_d[15:0] == 16'h0050 && r_9e[15:0] != 16'd0;
        if (cl_w) r_cl <= rw_d[21:0];
        if (x_wide && x_off == 10'h0CC) x_pos <= rw_d;     // 0x330
        if (x_wide && x_off == 10'h0C9) x_siz <= rw_d;     // 0x324
        if (x_wide && x_off == 10'h0C4) x_end <= rw_d;     // 0x310
        if (x_wide && x_off == 10'h0C0) x_ext <= rw_d;     // 0x300 = {h-1, w-1}
        if (x_wide && x_off == 10'h0C0) ext_new <= 1'b1;
        else if (rw_eng && (rw_rg[6:2] == 5'b11101)) ext_new <= 1'b0;   // 0x74-77, 0xF4-F7
        if (rw_eng && rw_rg == 8'h7F && mpc_d == 16'h03AC) begin
            d_mask <= r_cma;  d_len <= r_cmd8[5:0];  d_dbl <= r_9a[15:0] == 16'h239F;
        end
        if (rw_eng && rw_rg == 8'h7F && mpc_d == 16'h639C) x_tgx <= dl_gx;
        // the fill style's routine (X:B870C); later 0x268 writes are phases
        if (rw_eng && rw_rg == 8'h9A && (rw_d[15:0] == 16'h0011 || rw_d[15:0] == 16'h2012 ||
                                         rw_d[15:0] == 16'h2014))
            x_lab <= rw_d[15:0];
        if (rw_p3 && rw_rg == 8'h5B) r_pmen  <= {rw_d[25:24], rw_d[17:16]};
        if (rw_p3 && rw_rg == 8'h5C) r_wmask <= rw_d;
        if (rw_p3 && rw_rg == 8'h5D) r_rmask <= rw_d;
    end
end

// Colormap store (X server StoreColors): data in 0x8E, pixel address in
// 0x8D, then MPC 0x239C. Passed out at the MPC write; the op ends at once.
always @(posedge clk) begin
    cmap_we <= 1'b0;
    if (reset) begin
        cm_arm <= 1'b0; cm_go <= 1'b0;
    end else if (rw_eng && rw_rg == 8'h7F) begin
        cm_arm <= 1'b0;
        cm_go  <= cm_arm && rw_d[9:0] == 10'h39C;
        if (cm_arm && rw_d[9:0] == 10'h39C) begin
            cmap_we  <= 1'b1;
            cmap_adr <= r_cma[23:0];
            cmap_dat <= r_cmd8;
        end
    end else if (rw_eng && rw_rg == 8'h8E)
        cm_arm <= 1'b1;
end

// Readback store for every scanproc register, per 4 KB page.
(* ramstyle = "M10K" *) reg [31:0] scn_rb [0:4095];
always @(posedge clk) begin
    if (rw_scn) scn_rb[{rw_pg, rw_rg}] <= rw_d;
    scn_q <= scn_rb[{a_pg, a_rg}];
end

// diagnostic view: lanes left out, per register file entry
reg  [3:0] dgl_q;
wire [3:0] dgl_nz = {|wdata[31:24], |wdata[23:16], |wdata[15:8], |wdata[7:0]};
generate if (LCSPX != 0) begin : g_dgl
    (* ramstyle = "no_rw_check, mlab" *) reg [3:0] dgl [0:63];
    always @(posedge clk) begin
        if (host_rw & a_dgb)             dgl[addr[7:2]] <= ~be;
        else if (h_start & wr & a_dgl)   dgl[addr[7:2]] <= (dgl_q & ~be) | (dgl_nz & be);
        dgl_q <= dgl[addr[7:2]];
    end
end else begin : g_nodgl
    always @(posedge clk) dgl_q <= 4'd0;
end endgenerate

// LCSPX memory refresh counter, read at 0x31A8
reg  [15:0] rfc;
always @(posedge clk) rfc <= (reset | (LCSPX == 0)) ? 16'd0 : rfc + 16'd1;

// Control store shadow, 1024 x 48.
reg [47:0] uc_q;
(* ramstyle = "M10K" *) reg [47:0] ucode [0:1023];
always @(posedge clk) begin
    if (uc_we) ucode[uc_addr] <= {uc_hi, rw_d};
    uc_q <= ucode[uc_addr];
end

// ======================================================================
// TBC registers
// ======================================================================
reg [31:0] csr;
reg [31:0] cp_int_mask;
reg [31:0] cp_int;
reg [31:0] tbc_timing;
reg        st_done, st_ready;           // STATUS bits 8, 9
(* ramstyle = "M10K" *) reg [31:0] tbc_rb [0:255];
always @(posedge clk) begin
    if (rw_t & ~((LCSPX != 0) & (rw_rg == 8'h01))) tbc_rb[rw_rg] <= rw_d;
    tbc_q <= tbc_rb[a_rg];
end

// TBC CMD (register 1) effect on the CSR
reg [31:0] csr_cmd;
integer ci;
always @* begin
    csr_cmd = csr;
    for (ci = 0; ci < 4; ci = ci + 1) begin
        if (rw_w[ci*5 + (ci == 3 ? 1 : 0)])          csr_cmd[16+ci] = 1'b1;
        else if (rw_w[ci*5 + (ci == 3 ? 1 : 0) + 1]) csr_cmd[16+ci] = 1'b0;
        if (rw_w[ci*5 + (ci == 3 ? 1 : 0) + 2])      csr_cmd[20+ci] = 1'b1;
        else if (rw_w[ci*5 + (ci == 3 ? 1 : 0) + 3]) csr_cmd[20+ci] = 1'b0;
    end
    if (rw_w[23]) csr_cmd[1:0] = rw_w[22:21];
    if (rw_w[26]) csr_cmd[9:8] = rw_w[25:24];
    if (rw_w[30])      csr_cmd[11:10] = 2'b11;
    else if (rw_w[31]) csr_cmd[11:10] = 2'b10;
    else if (~csr[11] & (~host_rw | be[3])) csr_cmd[10] = 1'b0;
end

wire strstat = csr[11];
wire strdir  = csr[10];

// ======================================================================
// FIFOs
// ======================================================================
reg [FIFO_AW-1:0] f_put [0:3];
reg [FIFO_AW-1:0] f_get [0:3];
reg [15:0]        f_thr [0:3];

wire diag_w = rw_t & (rw_rg == 8'h03);
wire [3:0] f_clr = {4{reset}} | ({4{diag_w}} & ({4{rw_w[4]}} | rw_w[3:0]));

wire eside_ok = ~h_start & ~dr_wr_pend & ~w_p2;
reg        dr_pop_req;      // from the packet reader
reg  [1:0] dr_pop_f;
reg        o_f1;
// FIFO the stream takes from / puts to
wire [1:0] s_fi = (LCSPX != 0) ? csr[1:0] : 2'd0;
wire [1:0] s_fo = (LCSPX != 0) ? csr[9:8] : {1'b0, o_f1};
reg        e_pop_req;       // stream write: pop FIFO 0
reg        e_put_req;       // stream read: put FIFO 0
reg [31:0] e_put_d;

// One FIFO's pointers move in a clock: host references (h_start), the second
// window entry (w_p2), packet writes (dr_wr_pend) and the engine's pops and
// puts (eside_ok) exclude each other.  fe_k is that FIFO; the pointer
// arithmetic is shared.
wire [1:0]  fe_hk = (wr & a_win) ? addr[23:22] : a_fi;
wire [1:0]  fe_ek = w_p2 ? h_a[23:22] : dr_wr_pend ? rw_fi :
                    dr_pop_req ? dr_pop_f : e_put_req ? s_fo : s_fi;
wire [1:0]  fe_k  = h_start ? fe_hk : fe_ek;
reg  [3:0]  f_nz, f_lt;
integer fi;
always @* for (fi = 0; fi < 4; fi = fi + 1) begin
    f_nz[fi] = f_cnt[fi] != 16'd0;
    f_lt[fi] = f_cnt[fi] < FIFO_LEN;
end
wire        fe_rw    = rw_t & rw_fset;
wire        ev_rwput = fe_rw & (rw_rg[2:0] == 3'd0) & f_nz[fe_k];
wire        ev_wput  = fe_rw & (rw_rg[2:0] == 3'd1);
wire        ev_wget  = fe_rw & (rw_rg[2:0] == 3'd2) & (fe_k == 2'd1);
wire        ev_wcnt  = fe_rw & (rw_rg[2:0] == 3'd3);
wire        ev_wthr  = fe_rw & (rw_rg[2:0] == 3'd4);
wire        ev_hget  = h_rd0 & a_tbc & a_fset & (a_rg[2:0] == 3'd0) & f_lt[fe_k];
wire        ev_pop   = eside_ok & (dr_pop_req | e_pop_req) & f_lt[fe_k];
wire        ev_eput  = eside_ok & e_put_req & ~dr_pop_req & f_nz[fe_k];
assign      fe_pinc  = ev_rwput | ev_eput | w_p1 | w_p2;
assign      fe_ginc  = ev_hget | ev_pop;
wire        f_pop_s  = ev_pop & (fe_k == s_fi);     // the stream's FIFO is popped

wire [FIFO_AW-1:0] fe_put = f_put[fe_k];
wire [FIFO_AW-1:0] fe_get = f_get[fe_k];
wire [15:0]        fe_cnt = f_cnt[fe_k];
wire [FIFO_AW-1:0] fe_ix  = rw_d[FIFO_AW+1:2];
wire [FIFO_AW-1:0] wput_used = fe_ix - fe_get;      // longwords queued after a put pointer write
wire [FIFO_AW-1:0] wget_used = fe_put - fe_ix;      // longwords still queued after a get pointer write
// a get write frees what the host has read (FIFO 1 read data)
wire [15:0] fe_cnt_n = ev_wget ? FIFO_LEN - {{(14-FIFO_AW){1'b0}}, wget_used, 2'b00} :
                       ev_wcnt ? rw_d[15:0] :
                       ev_wput ? FIFO_LEN - {{(14-FIFO_AW){1'b0}}, wput_used, 2'b00} :
                       fe_pinc ? fe_cnt - 16'd4 : fe_cnt + 16'd4;

always @(posedge clk) begin
    for (fi = 0; fi < 4; fi = fi + 1) begin
        if (f_clr[fi]) begin
            f_put[fi] <= {FIFO_AW{1'b0}};
            f_get[fi] <= {FIFO_AW{1'b0}};
            f_cnt[fi] <= FIFO_LEN;
        end else if (fe_k == fi[1:0]) begin
            if (ev_wput)        f_put[fi] <= fe_ix;
            else if (fe_pinc)   f_put[fi] <= fe_put + 1'b1;
            if (ev_wget)        f_get[fi] <= fe_ix;
            else if (fe_ginc)   f_get[fi] <= fe_get + 1'b1;
            if (ev_wget | ev_wcnt | ev_wput | fe_pinc | fe_ginc) f_cnt[fi] <= fe_cnt_n;
        end
        if (reset)                              f_thr[fi] <= 16'd0;
        else if (ev_wthr & (fe_k == fi[1:0]))   f_thr[fi] <= rw_d[15:0];
    end
end

always @(posedge clk)
    if (ev_eput & (fe_k == 2'd1))                             f1_out <= 1'b1;
    else if (f_clr[1] | (f_cnt[1] == FIFO_LEN))  f1_out <= 1'b0;

// FIFO 1 count reads as the bytes queued while it holds read data: the X
// server waits for the count to cover a chunk before it copies it out
reg  f1_rd;
always @(posedge clk)
    if (f_clr[1])                                    f1_rd <= 1'b0;
    else if (s_rtrig)                                f1_rd <= 1'b1;
    else if (~r_hold & (f_cnt[1] == FIFO_LEN))       f1_rd <= 1'b0;
wire [15:0] f1_rcnt = f1_rd ? FIFO_LEN - f_cnt[1] : f_cnt[1];

// FIFO storage: 0 and 1, with LCSPX also 2 and 3, in one memory.  One FIFO
// is written and one is read in a clock: host references (h_start), the
// second window entry (w_p2), packet writes (dr_wr_pend) and the engine's
// pops and puts (eside_ok) exclude each other.
wire        hf_w   = h_start & wr & a_fram;
wire [FIFO_AW-1:0] a_fidx = addr[FIFO_AW+1:2];
localparam  NFW    = (LCSPX != 0) ? 2 : 1;

// host RAM writes keep their byte enables: the CPU's MOVC3 writes bytes
// where its source longword crosses a page (X:BDAAF)
reg                fm_we, fm_wx;
reg  [1:0]         fm_wk;
reg  [FIFO_AW-1:0] fm_wi;
reg  [31:0]        fm_wd;
reg  [3:0]         fm_be;
always @* begin
    fm_we = 1'b1; fm_wk = rw_fi; fm_wx = 1'b0; fm_wi = a_fidx; fm_wd = rw_d; fm_be = 4'hF;
    if (hf_w) begin
        fm_wk = a_fk; fm_wx = 1'b1; fm_wd = wdata; fm_be = be;
    end else if (w_p1) begin
        fm_wk = addr[23:22]; fm_wd = {8'h01, addr[23:2], 2'b00};
    end else if (w_p2) begin
        fm_wk = h_a[23:22]; fm_wd = h_wd;
    end else if (rw_fram) begin
        fm_wk = d_hdr[16:15]; fm_wx = 1'b1; fm_wi = d_hdr[FIFO_AW+1:2];
    end
    else if (ev_rwput)       ;
    else if (ev_eput)        begin fm_wk = s_fo; fm_wd = e_put_d; end
    else                     fm_we = 1'b0;
end
wire [FIFO_AW-1:0] fm_wa  = fm_wx ? fm_wi : f_put[fm_wk];
wire               fm_wok = fm_we & ((LCSPX != 0) | ~fm_wk[1]);

// read: the host's RAM word or get entry, else the entry the engine pops
wire [1:0]         fm_ek  = dr_pop_req ? dr_pop_f : s_fi;
wire [1:0]         fm_rk  = h_start ? (a_fram ? a_fk : a_fi) : fm_ek;
wire [FIFO_AW-1:0] fm_ra  = h_start ? (a_fram ? a_fidx : f_get[a_fi]) : f_get[fm_ek];
reg                fq_z;            // read of a FIFO without memory
always @(posedge clk) fq_z <= (LCSPX == 0) & fm_rk[1];

// one RAM per byte lane, so byte writes need no byte-enable inference
wire [31:0] fq_m;
genvar fb;
generate for (fb = 0; fb < 4; fb = fb + 1) begin : g_lane
    (* ramstyle = "M10K" *) reg [7:0] fm [0:(FD << NFW)-1];
    reg [7:0] q;
    always @(posedge clk) begin
        if (fm_wok & fm_be[fb]) fm[{fm_wk[NFW-1:0], fm_wa}] <= fm_wd[8*fb +: 8];
        q <= fm[{fm_rk[NFW-1:0], fm_ra}];
    end
    assign fq_m[8*fb +: 8] = q;
end endgenerate
wire [31:0] fq = fq_z ? 32'd0 : fq_m;

// ======================================================================
// FIFO packet reader: header (bits 21:20 target, 9:2 register) + data
// ======================================================================
localparam [2:0] D_IDLE = 3'd0, D_HDR = 3'd1, D_POP2 = 3'd2, D_DATA = 3'd3;
reg  [2:0] d_st;
reg  [1:0] d_f;

localparam [5:0] E_IDLE = 6'd0;
reg  [5:0] e_st;

wire dr_ok    = (e_st == E_IDLE) & ~mpc_go & ~strstat & ~dr_wr_pend & ~((LCSPX != 0) & (x_hold | rd1_go));
wire d_av0    = csr[16] & ~((LCSPX != 0) & csr[20]) & (f_cnt[0] <= FIFO_LEN2);
// FIFO 1 holding read data (0x214D) is not taken as packets
reg  f1_out;
wire d_av1    = csr[17] & ~((LCSPX != 0) & csr[21]) & ~f1_out & (f_cnt[1] <= FIFO_LEN2);
wire d_av2    = (LCSPX != 0) & csr[18] & ~csr[22] & (f_cnt[2] <= FIFO_LEN2);
wire d_av3    = (LCSPX != 0) & csr[19] & ~csr[23] & (f_cnt[3] <= FIFO_LEN2);
wire d_av     = d_av0 | d_av1 | d_av2 | d_av3;
wire [15:0] d_cnt = f_cnt[d_f];

always @* begin
    dr_pop_req = 1'b0;
    dr_pop_f   = d_f;
    case (d_st)
        D_IDLE: if (dr_ok & d_av) begin
                    dr_pop_req = 1'b1;
                    dr_pop_f   = d_av0 ? 2'd0 : d_av1 ? 2'd1 : d_av2 ? 2'd2 : 2'd3;
                end
        D_POP2: dr_pop_req = 1'b1;
        default: ;
    endcase
end

always @(posedge clk) begin
    if (reset) begin
        d_st <= D_IDLE; d_f <= 2'd0; dr_wr_pend <= 1'b0;
        d_hdr <= 32'd0; d_val <= 32'd0;
    end else begin
        if (dr_wr_pend & ~h_start & ~w_p2) dr_wr_pend <= 1'b0;
        case (d_st)
            D_IDLE: if (dr_pop_req & eside_ok) begin d_f <= dr_pop_f; d_st <= D_HDR; end
            D_HDR:  begin d_hdr <= fq; d_st <= D_POP2; end
            D_POP2: if (d_cnt >= FIFO_LEN) begin
                        d_st <= D_IDLE;         // the FIFO was reset: the header goes too
                    end else if (eside_ok) d_st <= D_DATA;
            D_DATA: begin
                        d_val <= fq;
                        dr_wr_pend <= (d_hdr[21:20] != 2'd3);
                        d_st <= D_IDLE;
                    end
            default: d_st <= D_IDLE;
        endcase
    end
end

// ======================================================================
// Drawing engine
// ======================================================================
localparam [5:0] E_LATCH = 6'd1,  E_START = 6'd2,  E_ROW  = 6'd3,  E_ROW2 = 6'd4,
                 E_RCMD  = 6'd5,  E_RDAT  = 6'd6,  E_TSTEP = 6'd7, E_WP0  = 6'd8,
                 E_WP1   = 6'd9,  E_WR    = 6'd10, E_DONE = 6'd11, E_CPU  = 6'd12,
                 E_CPUD  = 6'd13, E_SW    = 6'd14, E_SWP  = 6'd15, E_SWF  = 6'd16,
                 E_SR    = 6'd17, E_SRR   = 6'd18, E_SRD  = 6'd19, E_SRP  = 6'd20,
                 E_TSPAN = 6'd21, E_L0    = 6'd22, E_L1   = 6'd23, E_L2   = 6'd24,
                 E_L3    = 6'd25, E_LPIX  = 6'd26, E_LRD  = 6'd27, E_LRDD = 6'd28,
                 E_LEND  = 6'd29, E_LEND2 = 6'd30, E_CPUW = 6'd31, E_GRD  = 6'd32,
                 E_GRDD  = 6'd33, E_ORD  = 6'd34, E_ORDD = 6'd35,
                 E_CLIP  = 6'd36, E_CLIP2 = 6'd37, E_CLIP3 = 6'd38,
                 E_PL0   = 6'd39, E_PLA  = 6'd40, E_PLB  = 6'd41, E_PLC = 6'd42,
                 E_CLB   = 6'd43, E_LCS0 = 6'd44, E_LCS1 = 6'd45, E_CLW0 = 6'd46,
                 E_CLW1  = 6'd47, E_CLW2 = 6'd48, E_CLW3 = 6'd49, E_CLW4 = 6'd50,
                 E_LCS2  = 6'd51, E_LCS3 = 6'd52, E_CBS0 = 6'd53, E_CBS1 = 6'd54,
                 E_CBS2  = 6'd55, E_LGR  = 6'd56, E_LGD  = 6'd57, E_LGS = 6'd58,
                 E_PLD   = 6'd59;

localparam [2:0] OP_RECT = 3'd0, OP_SW = 3'd2, OP_SR = 3'd3, OP_LINE = 3'd4;
localparam [1:0] CL_FILL = 2'd0, CL_COPY = 2'd1, CL_TRN = 2'd2, CL_OPQ = 2'd3;
localparam [10:0] CHUNK  = 11'd2032;        // pixels per line-buffer pass (<= 255 beats)

// Justification: operands latched at op start (registers may change meanwhile).
reg  [5:0]  e_ret;
reg  [2:0]  o_op;
reg  [1:0]  o_cls;
reg         o_trap, o_xdec, o_ydec, o_skf, o_skl, o_need, o_srwait;
reg         o_drain;        // stream write that consumes FIFO 0 without drawing
reg         sw81_go;        // 0x39200004 bit 30 written: start one
reg         o_up, o_bit;    // ... drawn (8 or 1 bit per pixel) rather than dropped
reg         up_end;         // upload rectangle filled: the rest of its data is dropped
reg         rd1_go;         // stream read into FIFO 1
// text (MPC 0x21B0): each glyph word {advance, cell} written to wide-decode
// 0xCE70 draws one cached glyph: cell = SRCPIX + 16 * cell, a longword per row
// (bit 0 leftmost), rows YS .. "XS"-1 from DSTPIX's row, then x += advance
reg         g_go, o_gly, o_opq;
reg  [31:0] g_word;
reg  [15:0] g_x;
// X server text: glyphs are drawn without background, logged per chunk; the
// chunk-end MPC 0x03C7 (ImageText) redraws the chunk opaque, 0x03B7
// (PolyText) leaves it transparent.  X text is told by its chain words
// r9C high = 0x01D0, r9D low = 0x21CB.
reg         g_xt;           // string started under X text chain words
reg  [8:0]  gl_n, rp_idx;
reg         rp_on, rp_ok, o_rpl, rp_st;
reg  [15:0] rp_top, rp_bot;
reg  [47:0] rp_q;
reg         gl_we;
reg  [8:0]  gl_wa;
reg  [47:0] gl_wd;
(* ramstyle = "M10K" *) reg [47:0] gl_log [0:511];
always @(posedge clk) begin
    if (gl_we) gl_log[gl_wa] <= gl_wd;
    rp_q <= gl_log[rp_idx];
end
wire        rp_sel = rp_on & rp_ok;
reg  [15:0] g_dx;           // 0xCEB0: signed x step taken before the next glyph
wire [15:0] g_x0 = g_x + g_dx;
wire [15:0] gl_x = rp_sel ? rp_q[47:32] : g_x0;
wire [31:0] gl_w = rp_sel ? rp_q[31:0]  : g_word;
reg  [15:0] g_cx;           // XE at MPC 0x21B0: the string's x on screen, for clipping
reg  [23:0] g_org;          // DSTPIX at MPC 0x21B0: later DSTPIX writes don't move the text
reg  [24:0] g_ra;
// MPC 0x23FA (X:BD488): CMAP_A = image longword address, CMAP_D = base << 16
reg  [23:0] ov_ra;
reg  [9:0]  ov_base;
reg  [2:0]  ov_k;
reg         ov_ok, ov_pa;
// from the MPC write until the table entry can be read back: the server
// writes the next op's registers (0x2270, MPC 0x639C) right after it
reg         ov_ld;
reg  [1:0]  ov_tl;
wire [31:0] ov_d = ov_ra[2] ? fb_dout[63:32] : fb_dout[31:0];
// next longword; from the header its length on, back three for a D7 overlay
wire [23:0] ov_inc = (ov_k == 3'd0) ? {6'd0, ov_d[31:16] - 16'd2, 2'b00} :
                     (ov_k == 3'd2 && ov_pa) ? -24'sd12 : 24'd4;
reg  [31:0] r_cmin, r_cmax;  // text clip {y, x}, signed: min .. max-1
reg  [31:0] r_rcmin, r_rcmax;  // clip of the ROM entries
reg         o_rcl;
reg  [31:0] o_cmin, o_cmax;  // the clip as the op started (the host may set the next one meanwhile)
reg  [15:0] o_tx, o_ty;
reg         ext_new;        // 0x300 written after XS..YE: uploads use 0x330 / 0x300
reg  [15:0] o_xs, o_ys, o_xe16, o_ye16;
reg  [24:0] o_dp, o_sp;
reg  [15:0] o_dpitch;
reg  [31:0] o_fg, o_bg, o_m3, o_k;
reg  [31:0] o_rk;           // planes of the destination the function sees
reg         lg_pend;
reg  [21:0] lg_pa;          // the entry's first pixel
reg  [10:0] lg_left;
reg  [23:0] lg_s;           // bit 0 of the 24 pixels read
reg  [1:0]  lg_k;
reg  [2:0]  lg_sh;
wire [7:0]  lg_b = {fb_dout[56], fb_dout[48], fb_dout[40], fb_dout[32],
                    fb_dout[24], fb_dout[16], fb_dout[8],  fb_dout[0]};
reg  [3:0]  o_gx;
reg  [7:0]  o_rm;
// Justification: rectangle / trapezoid walk state.
reg  [15:0] o_rows, o_W, o_rw;
reg  [16:0] o_xo0, o_cx;
// clip of rectangle and trapezoid rows: span x base and row y in the clip's
// frame (drawable-relative + 0x2208 for 0x330 rectangles, absolute for
// trapezoids), and the span ends being clipped
reg         o_clip;
reg  [15:0] o_bx, o_cy;
reg  [17:0] c_a, c_b, c_lo, c_hi, c_l2, c_h2;
reg         c_iny, c_y2;
// Clip list store: boxes {address delta, pitch delta, y2, x2, y1, x1} (max
// exclusive), loaded from the list at 0x400C when it is written, CL_CK
// entries per read.  Boxes past CL_CAP are dropped.  An op with o_cl draws
// only inside some box: rows are drawn once per box (clipped to it), single
// pixels (lines, glyphs) are looked up and the hit box cached in cb.  A row
// or pixel at y starts at the first box with y2 > y (binary search, when y2
// never decreases along the list) and stops at the first box with y1 > y
// (when y1 never decreases).
localparam [9:0]  CL_CAP  = 10'd512;
localparam [6:0]  CL_CK   = 7'd127;
localparam [10:0] CL_MAXE = 11'd1024;   // entries read at most
reg         o_cl, g_cl, cl_ld, cl_a0, cl_we, cb_v, cl_miss;
reg  [9:0]  cl_n, cl_i, cs_lo, cs_hi;
reg  [6:0]  cl_e;
reg  [10:0] cl_t;
reg  [21:0] cl_ba;
reg         cl_y1s, cl_y2s, cs_row;
reg  [15:0] cl_p1, cl_p2, cs_key;
reg  [8:0]  cl_wa;
reg  [63:0] cw0, cw1;
reg  [104:0] cl_wd, cl_q, cb;
(* ramstyle = "M10K" *) reg [104:0] cl_ram [0:511];
// destination offset of the current box: address delta + y * pitch delta;
// line and glyph addresses (l_pa, s_pix, s_row) include it
reg  [24:0] c_off;
reg  [31:0] c_m;
always @(posedge clk) begin
    if (cl_we) cl_ram[cl_wa] <= cl_wd;
    cl_q <= cl_ram[cl_i[8:0]];
end
// binary search step on box cl_i: it ends at or above cs_key, or not
wire        cs_up  = $signed(cl_q[63:48]) <= $signed(cs_key);
wire [9:0]  cs_lo1 = cs_up ? cl_i + 10'd1 : cs_lo;
wire [9:0]  cs_hi1 = cs_up ? cs_hi : cl_i;
wire [10:0] cs_sum = {1'b0, cs_lo1} + {1'b0, cs_hi1};
reg  [24:0] o_rbase, o_sbase, o_dstep, o_sstep;
// 16 x 16 fill through a mask (X:C6BF0): the server keeps 16 x 16 patterns
// rotated by the drawable origin (X:B637C), so the source is read at the
// absolute position mod 16 from the pattern's row 0 at o_pb
reg         o_wrap;
reg  [24:0] o_pb;
reg  [3:0]  o_py;
// text through a mask (0x239E): mask rows from 0x1270, pitch 0x2274 high
reg         o_msk, rd_msk, w_mneg;
reg  [24:0] o_mbase, o_mstep, o_mrow;
reg  [7:0]  o_mpl, w_mn, m_ptr, msk_ra;
reg  [2:0]  w_mt;
reg  [21:0] w_mb0;
reg  [7:0]  m_prev, q_msk;
reg  [10:0] o_w;
reg  [24:0] o_drow, o_srow;
wire [8:0]  p_bi = {6'd0, o_srow[2:0]} + p_i;   // pattern load: byte in lb_src
reg  [11:0] e_cnt;
reg         e_stream_done;
// Justification: trapezoid edges (16.16 position, carry state, slope, weight).
reg  [15:0] t_lf, t_li, t_rf, t_ri, t_lw, t_rw;
reg         t_lc, t_rc;
reg  [31:0] t_ls, t_rs;
// triangle: steps left before the short edge takes the third edge's slope
reg  [15:0] t_sw;
reg         t_3, t_3l;
reg  [31:0] t_s3;
reg  [15:0] t_w3;
// Justification: vector Bresenham state.
reg  [15:0] l_xa, l_ya;
reg  [16:0] l_dx, l_dy, l_n;
reg         l_skf, l_skl, l_draw;
reg         l_sx;           // X lines: x decrements (not normalised)
reg  [15:0] l_x, l_y;       // X lines: pixel position, for the clip
reg  [4:0]  l_ph;           // dash phase, kept from one line to the next
reg         l_phr;          // reload the phase (start point written)
reg  [19:0] l_err, l_inc, l_dec;
reg  [24:0] l_majd, l_mind, l_pa;
reg  signed [17:0] mul_a;
reg  signed [16:0] mul_b;
reg  signed [34:0] mul_p;
// one multiplier: line setup (E_L2), else the drain area (E_LATCH)
wire [15:0] dr_w, dr_h;
wire signed [17:0] mx_a = (e_st == E_L2) ? mul_a : {2'd0, dr_w};
wire signed [16:0] mx_b = (e_st == E_L2) ? mul_b : {1'b0, dr_h};
wire signed [34:0] mx_p = mx_a * mx_b;      // expect: 1 DSP

// row parameters
reg  [7:0]  w_n;
reg  [2:0]  w_do, w_so;
reg  [2:0]  w_t;
reg         w_neg;
reg  [7:0]  w_lobe, w_hibe;
reg  [21:0] w_b0;

// burst reader
reg  [21:0] rd_ba;
reg  [7:0]  rd_rem, rd_left, rd_widx;
reg         rd_dst;
wire [7:0]  rd_chunk = (rd_rem > 8'd128) ? 8'd128 : rd_rem;

// burst writer
reg  [21:0] wb_addr;
reg  [7:0]  wb_cnt, wr_left, wr_rem, wr_k;

// line buffers
reg  [7:0]  src_ptr, dst_ptr;
reg  [63:0] src_prev;
reg  [7:0]  src_ra, dst_ra;
reg  [63:0] q_src, q_dst;
reg         lb_we;
reg  [7:0]  lb_wa;

// streams and vectors: one beat, written into (stream write, vector) or
// read from (stream read)
reg  [16:0] s_x, s_y;
reg  [24:0] s_row, s_pix;
reg  [31:0] s_word;
reg  [5:0]  s_n;
reg         s_abort;
reg         wc_v;
reg  [21:0] wc_a;
reg  [63:0] wc_d;
reg  [7:0]  wc_be;
reg         sr_fin;
reg         done_pend;                      // op finished, done bit not yet raised
wire        op_done;

// Vector write queue: accumulator beats waiting for the framebuffer port.
// Justification: 4-entry FIFO in flops (address, byte enables, data).
reg  [93:0] wq [0:3];
reg  [1:0]  wq_wp, wq_rp;
reg  [2:0]  wq_n;
wire        wq_nz   = wq_n != 3'd0;
wire        wq_full = wq_n[2];
wire [93:0] wq_hd   = wq[wq_rp];
wire        wq_pop  = wq_nz & ~fb_busy;
wire        fb_free = ~fb_busy & ~wq_nz;
wire [31:0] wm_eff  = |r_pmen[1:0] ? r_wmask : 32'hFFFFFFFF;
wire [31:0] rm_eff  = |r_pmen[3:2] ? r_rmask : 32'hFFFFFFFF;
wire        wm_all  = &wm_eff;

// CPU direct access
reg         cpu_req;
reg         cpu_done;
reg  [31:0] cpu_rd;

assign busy = (e_st != E_IDLE) | mpc_go | cl_go | (d_st != D_IDLE) | dr_wr_pend | done_pend |
              (~strstat & d_av);

// A FIFO 0 clear does not end a drain: the X server clears the FIFO (X:BDB26)
// before sending the stream's last longword.
wire abort_ev = (diag_w & (rw_w[4] | (rw_w[0] & ~o_drain))) | (rw_eng & (rw_rg == 8'h7F)) | s_trig;

// Pacing (speed 0/1): a credit counter in 1/1250-pixel units gains 455 (25 MHz:
// 0.728 px per board clock = 18.2 Mpx/s) or 364 (20 MHz) per clock, up to one
// beat of pixels.  Each pixel written costs 1250 and each vector VEC_COST;
// pixel-issuing states wait while the credit is negative.
localparam signed [19:0] PC_CAP = 20'sd10000;
wire        e_full = speed[1];
wire signed [19:0] pc_add = speed[0] ? 20'sd455 : 20'sd364;
reg  signed [19:0] pc;
reg  signed [19:0] pc_deb;                  // credit spent last clock
wire signed [19:0] pc_nx = pc + pc_add - pc_deb;
// X operations hold the CPU's scanproc references while they run, so they
// are not paced: a full-screen fill holds it for ~3 ms, not ~90 ms
wire        pace = ~e_full & ~x_run & ~o_up & ~o_f1 & pc[19];
always @(posedge clk) begin
    if (reset | e_full)       pc <= 20'sd0;
    else if (pc_nx > PC_CAP)  pc <= PC_CAP;
    else                      pc <= pc_nx;
end
wire wr_go  = ~fb_busy & ~pace;

// MPC decode
wire m_fill = (r_mpc == 16'h2019) | (r_mpc == 16'h23AE);
wire m_copy = (r_mpc == 16'h201A) | (r_mpc == 16'h23CB) | (r_mpc == 16'h00A9);
wire m_line = (r_mpc == 16'h2099);
wire m_sw   = (r_mpc == 16'h201F);
wire m_sr   = (r_mpc == 16'h201E);
wire m_strx = (r_mpc == 16'h001F) | (r_mpc == 16'h239C) | (r_mpc == 16'h23A2) | (r_mpc == 16'h0053);
wire m_strm = (LCSPX == 0) & m_strx;
// X server rectangle operations, started by the size write (0x324)
wire m_xmpc = (r_mpc == 16'h608F) | (r_mpc == 16'h6010) | (r_mpc == 16'h639C) | (r_mpc == 16'h6000);
// X server trapezoids (X:C5CF0), triangles (X:C4B74) and patterned
// trapezoids (X:C5F14), absolute coordinates
wire x_ttz  = (r_mpc == 16'h239F) & (x_l2 == 16'h239F) & ~dbg_ctl[0];
wire m_xtz  = (r_mpc == 16'h2090) | (r_mpc == 16'h239D) | x_ttz;
// X server lines: drawn on point writes, dash pattern loaded by 0x03AC
wire m_xln  = (r_mpc == 16'h6134) | (r_mpc == 16'h03AC);
wire m_nop  = (r_mpc == 16'h21B0) | (r_mpc == 16'h214D) | (r_mpc == 16'h2153) | (r_mpc == 16'h23C0) | (r_mpc == 16'h03C0) |
              (r_mpc == 16'h03B7) | (r_mpc == 16'h03C7) | m_xmpc | m_xln | ((LCSPX != 0) & m_strx);
wire x_src0 = (r_mpc == 16'h6010) & (x_l2 == 16'h20A8) & (r_9a[15:0] == 16'h0011);
wire x_fill = (r_mpc == 16'h608F) | ((r_mpc == 16'h639C) & (x_l2 == 16'h03A0)) |
              ((r_mpc == 16'h6000) & (x_l2 == 16'h0004)) |
              (x_src0 & ~r_cmd[6]);
wire x_copy = x_src0 & r_cmd[6];
wire x_ptil = (r_mpc == 16'h639C) & (x_l2 == 16'h03B2) & ~dbg_ctl[0];
wire x_tile = (r_mpc == 16'h6010) & (x_l2 == 16'h20A8) & (r_9a[15:0] == 16'h2012);
wire x_stip = (r_mpc == 16'h6010) & (x_l2 == 16'h20A8) & (r_9a[15:0] == 16'h2014);
// tile or stipple through a 1-bit mask (X:C6BF0, stippled text)
wire x_mstp = (r_mpc == 16'h639C) & (x_l2 == 16'h239E);
// copies with a direction, and window background/border fills (X:C61C0), end
// on page E 0x310 = {YE, XE} instead
wire x_ctrig = x_wide & (rw_pg == 4'hE) & (x_off == 10'h0C4) & (x_fill | x_copy | x_stip | x_ptil) & ~dbg_nx;
wire x_trig = (x_wide & (x_off == 10'h0C9) & (x_fill | x_copy | x_tile | x_stip | x_ptil | x_mstp) & ~dbg_nx) | x_ctrig;
// zero-width lines (X:C42DC PolyLine, X:C47D0 PolySegment, X:C3F6C PolyPoint,
// dashed X:C3AE4 / X:C3D7C), points {y, x} drawable-relative.  0x300 / 0x330
// set the current point; a line to the new point is drawn on 0x308 = {y, x},
// 0x31C = {dy, dx} or 0x310 = {y, x}; 0x338 = {y, x} plots one pixel
wire x_ldsh  = (r_mpc == 16'h6134) & ((x_l2 == 16'h2137) | (x_l2 == 16'h23B9));
wire x_lmode = ((r_mpc == 16'h639C) & ((x_l2 == 16'h03B3) | (x_l2 == 16'h239D))) |
               ((r_mpc == 16'h6000) & (x_l2 == 16'h2001)) | x_ldsh;
wire xl_rel  = x_wide & (x_off == 10'h0C7);
wire xl_pt   = x_wide & (x_off == 10'h0CE);
wire xl_mv   = x_wide & ((x_off == 10'h0C0) | (x_off == 10'h0CC));
wire x_ltrig = x_wide & x_lmode & ~dbg_nx &
               ((x_off == 10'h0C2) | (x_off == 10'h0C4) | (x_off == 10'h0C7) | (x_off == 10'h0CE));
reg  [31:0] l_c, l_s, l_e;   // current point, line start, end
reg         x_lin, x_lpt, o_xl, o_dsh;
wire [31:0] xl_end = xl_rel ? {l_c[31:16] + x_d[31:16], l_c[15:0] + x_d[15:0]} : x_d;
// uploads hold scanproc references while their data is queued, or the next
// op's MPC write would abort them
assign x_hold = x_go | x_run | g_go | rp_on | rp_st | p_ld | ov_ld | (|ov_tl) | (o_gly & (e_st != E_IDLE)) | (m_xtz & (mpc_go | (e_st != E_IDLE)));
// a read into FIFO 1 holds scanproc references only: the host frees FIFO 1
// space (count, RAM, get) while it runs, or a read larger than FIFO 1 stalls
assign r_hold = rd1_go | (o_f1 & (e_st != E_IDLE));
wire   u_hold = sw81_go | (o_up & ~e_stream_done & (e_st != E_IDLE) &
                         ((f_cnt[0] < FIFO_LEN) | (s_n != 6'd0) | (dr_left == 32'd0)));
always @(posedge clk)
    if (reset || SPX_DEBUG == 0)
        dbg_ctl <= 5'd0;
    else if (h_start & wr & a_tbc & (addr[15:2] == 14'h3FC8))
        dbg_ctl <= wdata[4:0];
always @(posedge clk) {dbg_nc, dbg_na, dbg_nx, dbg_ha} <= dbg_ctl[4:1];
// stipple source plane
wire [7:0] x_spl = 8'd1 << r_src[26:24];
// X rectangle ops add the drawable origin 0x2208 to {y, x}; uploads don't
wire        x_ao = x_run & ~rd1_go;
wire [15:0] x_py = x_pos[31:16] + (x_ao ? r_org[31:16] : 16'd0);
wire [15:0] x_px = x_pos[15:0]  + (x_ao ? r_org[15:0]  : 16'd0);
// 16 x 16 masked fill: offset of the pattern's row 0 (band row k = 0x330 y
// mod 16) and of row (absolute y mod 16) from SRCPIX
// 4-bit multiplies, in logic
function [19:0] mul4(input [3:0] a, input [15:0] b);
    mul4 = ({20{a[0]}} & {4'd0, b})       + ({20{a[1]}} & {3'd0, b, 1'b0}) +
           ({20{a[2]}} & {2'd0, b, 2'b0}) + ({20{a[3]}} & {1'd0, b, 3'b0});
endfunction
wire [19:0]        x_pk = mul4(x_pos[19:16], r_stride[31:16]);
wire [19:0]        x_qk = mul4(x_py[3:0], r_stride[31:16]);
wire signed [20:0] x_pd = {1'b0, x_qk} - {1'b0, x_pk};
// DSTPIX + y * STRIDE low + x for the op being started: an X op or upload
// (y, x from 0x330), a glyph (YS, glyph x) or a trapezoid (YS, 0); one
// multiplier, its operands picked by the branch that takes the result
wire        dp_g = (e_st == E_IDLE) & (rp_sel | (g_go & ~rp_on & ~rp_st));
wire        dp_x = (e_st == E_IDLE) ? ~dp_g : x_run ? ~x_lin : (sw81_go & ext_new);
wire [15:0] dp_y = dp_x ? x_py : r_ys[31:16];
wire [31:0] dp_m = dp_y * r_stride[15:0];
// y is signed: for y < 0 the unsigned product is 2^16 * STRIDE too high,
// taken off the base, beside the multiplier rather than after it
wire [7:0]  dp_n = dp_y[15] ? r_stride[7:0] : 8'd0;
wire [23:0] dp_b = (dp_g ? g_org : r_dst[23:0]) - {dp_n, 16'd0};
wire [15:0] dp_o = dp_x ? x_px : dp_g ? gl_x : 16'd0;
wire [23:0] dp_a = dp_b + dp_m[23:0] + {{8{dp_o[15]}}, dp_o};

// GX function: does the result depend on d?  Mask lanes all 00 or FF?
wire        gx_d    = (o_gx[0] ^ o_gx[1]) | (o_gx[2] ^ o_gx[3]);
wire [3:0]  k_nz    = {|o_k[31:24], |o_k[23:16], |o_k[15:8], |o_k[7:0]};
wire [3:0]  k_ff    = {&o_k[31:24], &o_k[23:16], &o_k[15:8], &o_k[7:0]};
wire        k_clean = &(~k_nz | k_ff);

// op extent
wire [16:0] st_dx = {o_xe16[15], o_xe16} - {o_xs[15], o_xs};
wire [16:0] st_dy = {o_ye16[15], o_ye16} - {o_ys[15], o_ys};
wire [16:0] st_W  = o_xdec ? 17'd0 - st_dx : st_dx;
wire [16:0] st_H  = o_ydec ? 17'd0 - st_dy : st_dy;
wire        st_wbad = st_W[16] | (st_W == 17'd0);
wire        st_hbad = st_H[16] | (st_H == 17'd0);
wire [24:0] st_dp   = {9'd0, o_dpitch};
wire [24:0] st_sp   = {9'd0, r_stride[31:16]};

// chunk of the current row
wire [3:0]  rw_pc   = o_bx[3:0] + o_cx[3:0];        // pattern column (o_wrap)
wire [4:0]  rw_pn   = 5'd16 - {1'b0, rw_pc};
wire [10:0] rw_cw   = (o_wrap && o_rw < {11'd0, rw_pn}) ? o_rw[10:0] : o_wrap ? {6'd0, rw_pn} :
                      (o_rw > {5'd0, CHUNK}) ? CHUNK : o_rw[10:0];
wire [24:0] s_nrow  = (o_wrap && o_py == 4'd15) ? o_pb : o_sbase + o_sstep;
wire [17:0] rw_cx   = o_xdec ? ({o_cx[16], o_cx} + {2'd0, o_rw} - {7'd0, rw_cw}) : {o_cx[16], o_cx};
wire [24:0] rw_cx25 = {{7{rw_cx[17]}}, rw_cx};

// trapezoid edge step
wire [16:0] tl_a = {1'b0, t_lf} + {1'b0, t_ls[15:0]};
wire [16:0] tl_s = {1'b0, t_lf} - {1'b0, t_lw};
wire        tl_c = t_lc ? ~tl_s[16] : tl_a[16];
wire [16:0] tr_a = {1'b0, t_rf} + {1'b0, t_rs[15:0]};
wire [16:0] tr_s = {1'b0, t_rf} - {1'b0, t_rw};
wire        tr_c = t_rc ? ~tr_s[16] : tr_a[16];
wire [16:0] ts_w = {t_ri[15], t_ri} - {t_li[15], t_li};

// vector setup
wire [16:0] l_dx0 = {o_xe16[15], o_xe16} - {o_xs[15], o_xs};
wire        l_sw  = l_dx0[16];
wire        l_swp = l_sw & ~o_xl;   // X lines run from their start point (dash order)
wire        l_neg = l_dy[16];
// |dy|, then major/minor, one register stage each (E_L1 waits for them)
reg  [16:0] l_ady, l_dxr, l_maj, l_min;
reg         l_xch;
reg   [1:0] l_w;
initial l_w = 2'd0;
always @(posedge clk) begin
    l_ady <= l_neg ? 17'd0 - l_dy : l_dy;
    l_dxr <= l_dx;
    l_xch <= l_ady > l_dxr;
    l_maj <= (l_ady > l_dxr) ? l_ady : l_dxr;
    l_min <= (l_ady > l_dxr) ? l_dxr : l_ady;
end
wire [24:0] l_pv  = l_neg ? 25'd0 - st_dp : st_dp;
wire [24:0] l_px  = l_sx ? 25'h1FFFFFF : 25'd1;
wire [15:0] l_x0  = o_xl ? 16'd0 : o_xs;     // X lines: DSTPIX is pixel (0, 0)
wire [15:0] l_y0  = o_xl ? 16'd0 : o_ys;
wire [16:0] l_xo  = {l_xa[15], l_xa} - {l_x0[15], l_x0};
// dash offset mod length (0x26C holds it << 2), 14 shift-subtract steps
reg  [13:0] dm_r;
reg  [3:0]  dm_k;
reg         dm_go, dm_busy;
wire [19:0] dm_d = {14'd0, d_len} << dm_k;
always @(posedge clk) begin
    dm_go <= rw_eng & ((rw_rg == 8'h9B) | ((rw_rg == 8'h7F) & (mpc_d == 16'h03AC)));
    if (reset) dm_busy <= 1'b0;
    else if (dm_go) begin
        dm_r <= r_9b[15:2];  dm_k <= 4'd13;  dm_busy <= 1'b1;
    end else if (dm_busy) begin
        if ({6'd0, dm_r} >= dm_d) dm_r <= dm_r - dm_d[13:0];
        if (dm_k == 4'd0) dm_busy <= 1'b0;
        dm_k <= dm_k - 4'd1;
    end
end
// X lines: inside the clip 0x3C0 .. 0x3C4-1; dash on, or double dash
wire        c_in;
wire        l_in  = ~o_xl | c_in;
wire        l_don = d_mask[l_ph];
wire        l_vis = l_in & (~o_dsh | l_don | d_dbl);
// vector pixel
wire [21:0] l_beat = l_pa[24:3];
wire        l_hit  = wc_v & (wc_a == l_beat);
wire [7:0]  l_db   = wc_d[{l_pa[2:0], 3'b000} +: 8];
wire [7:0]  l_fg   = (o_dsh & ~l_don) ? o_bg[{l_pa[1:0], 3'b000} +: 8] : o_fg[{l_pa[1:0], 3'b000} +: 8];
wire [7:0]  l_kb   = o_k[{l_pa[1:0], 3'b000} +: 8];
wire [7:0]  l_r    = ({8{o_gx[0]}} & l_fg & l_db) | ({8{o_gx[1]}} & l_fg & ~l_db) |
                     ({8{o_gx[2]}} & ~l_fg & l_db) | ({8{o_gx[3]}} & ~l_fg & ~l_db);
wire [7:0]  l_nb   = (l_db & ~l_kb) | (l_r & l_kb);
wire        l_cpu  = cpu_req & ~cpu_done;
wire        l_new  = l_draw & ~l_hit;               // pixel outside the accumulated beat
wire        l_wcd  = wc_v & (wc_be != 8'd0);        // accumulator holds writes
wire        l_flsh = (e_st == E_LPIX) ? (l_cpu | (~pace & l_new)) : (e_st == E_LEND);
wire        wq_push = l_flsh & l_wcd & ~wq_full;
wire        l_stall = l_flsh & l_wcd & wq_full;     // accumulator cannot leave yet

always @(posedge clk) if (wq_push) wq[wq_wp] <= {wc_a, wc_be, wc_d};
always @(posedge clk) begin
    if (reset) begin
        wq_wp <= 2'd0; wq_rp <= 2'd0; wq_n <= 3'd0;
    end else begin
        if (wq_push) wq_wp <= wq_wp + 2'd1;
        if (wq_pop)  wq_rp <= wq_rp + 2'd1;
        wq_n <= wq_n + {2'd0, wq_push} - {2'd0, wq_pop};
    end
end

// row geometry
// beats a chunk of o_w pixels covers: (offset in the first beat + o_w + 7) / 8;
// bits 2:0 of the sum are those of the last pixel's address
wire [11:0] g_al   = {9'd0, o_drow[2:0]} + {1'b0, o_w} + 12'd7;
wire [11:0] g_sl   = {9'd0, o_srow[2:0]} + {1'b0, o_w} + 12'd7;
wire [11:0] g_ml   = {9'd0, o_mrow[2:0]} + {1'b0, o_w} + 12'd7;
wire [7:0]  g_n    = g_al[10:3];
wire [7:0]  g_sn   = g_sl[10:3];
wire [7:0]  g_mn   = g_ml[10:3];
wire [3:0]  g_sh   = {1'b0, o_srow[2:0]} - {1'b0, o_drow[2:0]};
wire [3:0]  g_mh   = {1'b0, o_mrow[2:0]} - {1'b0, o_drow[2:0]};

// write data: source funnel, stipple select, GX function, mask
wire [127:0] fun_in  = {q_src, src_prev};
wire [127:0] fun_out = fun_in >> {w_t, 3'b000};
// pattern bytes for the beat: byte k is pattern column (p_rot + k) mod 16
assign       p_rn    = p_rot ^ {(e_st == E_WR) & wr_go, 3'b000};
wire [63:0]  s64     = o_pat ? p_q : fun_out[63:0];

// pattern load.  p_acc shifts down a byte as a pixel enters; once the row's
// W pixels are in, the byte W below the entry is fed back, so the row repeats.
// Rows to 8 pixels use the low 8 bytes, 16 pixels all 16.  When the bytes
// stored hold only this row, each further shift is the next rotation.
wire [7:0]   p_tap   = p_wm[2] ? p_acc[7:0]   : p_wm[1] ? p_acc[39:32] :
                       p_wm[0] ? p_acc[55:48] : p_acc[63:56];
wire [7:0]   p_in    = (e_st == E_PLD) ? p_tap : q_src[{p_bi[2:0], 3'b000} +: 8];
wire [127:0] p_nxt   = {p_in, p_acc[127:72], p_wm[3] ? p_acc[71:64] : p_in, p_acc[63:8]};
assign       p_wr    = (e_st == E_PLD) & (p_wm[3] ? p_k[4] : p_k[3]);
assign       p_ws    = {p_wm[3] & p_k[3], p_k[2:0]};
wire         p_last  = p_wm[3] ? &p_k : (p_k[3:0] == {1'b1, p_wm[2:0]});
wire [63:0]  fg64    = {2{o_fg}};
wire [63:0]  bg64    = {2{o_bg}};
wire [63:0]  m364    = {2{o_m3}};
wire [63:0]  k64     = {2{o_k}};
reg  [7:0]   st_hit;
reg  [63:0]  hit64;
integer      bi;
always @* begin
    for (bi = 0; bi < 8; bi = bi + 1) begin
        st_hit[bi]        = |(s64[bi*8 +: 8] & m364[bi*8 +: 8]);
        hit64[bi*8 +: 8]  = {8{st_hit[bi]}};
    end
end
wire [63:0]  opnd    = (o_cls == CL_COPY) ? s64 :
                       (o_cls == CL_OPQ)  ? ((fg64 & hit64) | (bg64 & ~hit64)) : fg64;
wire [63:0]  d_op    = q_dst & {2{o_rk}};
wire [63:0]  gxr     = ({64{o_gx[0]}} & opnd & d_op) | ({64{o_gx[1]}} & opnd & ~d_op) |
                       ({64{o_gx[2]}} & ~opnd & d_op) | ({64{o_gx[3]}} & ~opnd & ~d_op);
wire [63:0]  rect_d  = (q_dst & ~k64) | (gxr & k64);
wire [7:0]   wr_be   = ((wr_k == 8'd0) ? w_lobe : 8'hFF) & ((wr_rem == 8'd1) ? w_hibe : 8'hFF);
wire [3:0]   wr_np   = {3'd0, wr_be[0]} + {3'd0, wr_be[1]} + {3'd0, wr_be[2]} + {3'd0, wr_be[3]} +
                       {3'd0, wr_be[4]} + {3'd0, wr_be[5]} + {3'd0, wr_be[6]} + {3'd0, wr_be[7]};
wire signed [19:0] PX_COST = 20'sd1250;
// cost of the beat's pixels: wr_np * 1250
reg  [13:0]  wr_cost;
always @* case (wr_np)
    4'd0:    wr_cost = 14'd0;
    4'd1:    wr_cost = 14'd1250;
    4'd2:    wr_cost = 14'd2500;
    4'd3:    wr_cost = 14'd3750;
    4'd4:    wr_cost = 14'd5000;
    4'd5:    wr_cost = 14'd6250;
    4'd6:    wr_cost = 14'd7500;
    4'd7:    wr_cost = 14'd8750;
    default: wr_cost = 14'd10000;
endcase
// mask bits aligned to the beat, as the source
wire [15:0]  m_fun   = {q_msk, m_prev} >> w_mt;
wire [7:0]   m_hit   = m_fun[7:0];
wire [7:0]   rect_be = wr_be & {2{k_nz}} & ((o_cls == CL_TRN) ? st_hit : 8'hFF) & (o_msk ? m_hit : 8'hFF);

// stream stepping
wire [16:0] s_x1    = s_x + 17'd1;
wire        s_wrap  = s_x1 > {1'b0, o_xe16};
wire [24:0] s_row1  = s_row + st_dp + (cb_v ? cb_pd : 25'd0);
wire [7:0]  sr_byte = wc_d[{s_pix[2:0], 3'b000} +: 8] & o_rm;
// upload pixel: a byte, or bit 0 (leftmost pixel first) as all ones
wire [15:0] g_px    = o_tx + s_x[15:0];
wire [15:0] g_py    = o_ty + s_y[15:0];
// clip list: the pixel (line or glyph) inside box cb, or inside the box read
function in_box(input [63:0] bx, input [15:0] x, input [15:0] y);
    in_box = ($signed(x) >= $signed(bx[15:0]))  & ($signed(x) < $signed(bx[47:32])) &
             ($signed(y) >= $signed(bx[31:16])) & ($signed(y) < $signed(bx[63:48]));
endfunction
wire [15:0] cs_x    = o_gly ? g_px : l_x;
wire [15:0] cs_y    = o_gly ? g_py : l_y;
// the pixel of a line or a glyph inside the clip: one op draws only one kind
assign      c_in    = $signed(cs_x) >= $signed(r_cmin[15:0])  && $signed(cs_x) < $signed(r_cmax[15:0]) &&
                      $signed(cs_y) >= $signed(r_cmin[31:16]) && $signed(cs_y) < $signed(r_cmax[31:16]);
wire        g_in    = c_in;
wire        cb_hit  = cb_v & in_box(cb[63:0], cs_x, cs_y);
wire [15:0] cq_y    = (e_st == E_CLB) ? o_cy : cs_y;
// box read against the row (E_CLB) or the pixel
wire        cq_ge1  = $signed(cq_y) >= $signed(cl_q[31:16]);
wire        cq_lt2  = $signed(cq_y) <  $signed(cl_q[63:48]);
wire        cq_hit  = ($signed(cs_x) >= $signed(cl_q[15:0])) & ($signed(cs_x) < $signed(cl_q[47:32])) &
                      cq_ge1 & cq_lt2;
always @(posedge clk) c_m <= $signed(cq_y) * $signed(cl_q[79:64]);   // expect: 1 DSP
wire [24:0] cb_pd   = {{9{cb[79]}}, cb[79:64]};
wire [24:0] cb_yd   = l_neg ? 25'd0 - cb_pd : cb_pd;
// a box's offset leaves the addresses (E_LCS1) or enters them
wire        c_sub   = (e_st == E_LCS1);
wire [24:0] c_adj   = c_sub ? ~c_off : c_off;
wire [24:0] c_lpa   = l_pa  + c_adj + {24'd0, c_sub};
wire [24:0] c_spix  = s_pix + c_adj + {24'd0, c_sub};
wire [24:0] c_srow  = s_row + c_adj + {24'd0, c_sub};
// the offset steps by a row: a line's, else a stream's
wire [24:0] c_step  = c_off + ((e_st == E_LPIX) ? cb_yd : cb_pd);
// offset of the row in the box read (E_CLIP3) or the box held
wire [24:0] c_boxo  = ((e_st == E_CLIP3) ? cl_q[104:80] : cb[104:80]) + c_m[24:0];
// ImageText background: the replay draws only rows r9A high .. low-1, the
// font's ascent / descent box as the chunk end sets it (X:C35A3-C3663)
wire        g_rin   = ($signed(g_py) >= $signed(rp_top)) & ($signed(g_py) < $signed(rp_bot));
wire        g_draw  = (s_word[0] | o_opq) & g_in & (~o_rpl | g_rin);
wire        g_srch  = o_gly & o_cl & g_draw & ~cb_hit & ~cl_miss;
wire [7:0]  up_k    = o_k[{s_pix[1:0], 3'b000} +: 8] & {8{~o_gly | (g_draw & (~o_cl | cb_hit))}};
wire        l_wen  = k_nz[l_pa[1:0]] & l_vis & (~o_cl | cb_hit);
wire        l_srch = o_cl & l_draw & l_vis & ~cb_hit & ~cl_miss;
// glyphs: GX of FG or BG with the destination (read first)
wire [7:0]  up_gs   = s_word[0] ? o_fg[{s_pix[1:0], 3'b000} +: 8] : o_bg[{s_pix[1:0], 3'b000} +: 8];
wire [7:0]  up_gd   = wc_d[{s_pix[2:0], 3'b000} +: 8];
wire [7:0]  up_gr   = ({8{o_gx[0]}} & up_gs & up_gd) | ({8{o_gx[1]}} & up_gs & ~up_gd) |
                      ({8{o_gx[2]}} & ~up_gs & up_gd) | ({8{o_gx[3]}} & ~up_gs & ~up_gd);
wire [7:0]  up_px   = o_gly ? up_gr : o_bit ? {8{s_word[0]}} : s_word[7:0];
wire        up_rd   = o_bit | ~&o_k;

// drain stream length in longwords, as the X server sizes it (X:BD1BB,
// X:BD2F4/BD344/BD353): w*h pixels at 8 (COMMAND bit 31), 1 (bit 6) or 16
// bits each, rounded down
assign      dr_w    = ext_new ? x_ext[15:0] + 16'd1  : r_xe[31:16] - r_xs[31:16] + 16'd1;
assign      dr_h    = ext_new ? x_ext[31:16] + 16'd1 : r_ye[31:16] - r_ys[31:16] + 16'd1;
wire [31:0] dr_area = mx_p[31:0];
wire [31:0] dr_len  = r_cmd[31] ? {2'd0, dr_area[31:2]} :
                      r_cmd[6]  ? {5'd0, dr_area[31:5]} : {1'd0, dr_area[31:1]};
reg  [31:0] dr_left;

// stream FIFO requests
always @* begin
    e_pop_req = (e_st == E_SW) & ~cpu_req & ~s_abort & (s_n == 6'd0) & ~e_stream_done &
                (d_st == D_IDLE) & ~(o_drain & (dr_left == 32'd0)) & ~(o_srwait & ~strstat);
    e_put_req = (e_st == E_SRP) & ~s_abort;
    e_put_d   = s_word;
end

// line-buffer read addresses
always @* begin
    src_ra = src_ptr;
    dst_ra = dst_ptr;
    case (e_st)
        E_WP0: begin src_ra = {7'd0, ~w_neg}; dst_ra = 8'd0; end
        E_WR:  begin
            src_ra = src_ptr + {7'd0, wr_go};
            dst_ra = dst_ptr + {7'd0, wr_go};
        end
        default: ;
    endcase
end

(* ramstyle = "M10K" *) reg [63:0] lb_src [0:255];
(* ramstyle = "M10K" *) reg [63:0] lb_dst [0:255];
always @(posedge clk) begin
    if (lb_we & ~rd_dst & ~rd_msk) lb_src[lb_wa] <= fb_dout;
    q_src <= lb_src[src_ra];
end
always @(posedge clk) begin
    if (lb_we & rd_dst) lb_dst[lb_wa] <= fb_dout;
    q_dst <= lb_dst[dst_ra];
end
// mask row: the mask's plane is picked as the row is read, a bit per pixel
reg  [7:0]  lb_mb;
integer     mi;
always @* for (mi = 0; mi < 8; mi = mi + 1) lb_mb[mi] = |(fb_dout[mi*8 +: 8] & o_mpl);
(* ramstyle = "M10K" *) reg [7:0] lb_msk [0:255];
always @(posedge clk) begin
    if (lb_we & rd_msk) lb_msk[lb_wa] <= lb_mb;
    q_msk <= lb_msk[msk_ra];
end
always @* begin
    case (e_st)
        E_WP0:   msk_ra = {7'd0, ~w_mneg};
        E_WR:    msk_ra = m_ptr + {7'd0, wr_go};
        default: msk_ra = m_ptr;
    endcase
end

always @* begin
    lb_we = (e_st == E_RDAT) & fb_dout_ready;
    lb_wa = rd_widx;
end

// clip list entry: {y1, x1}, {y2, x2}, pitch delta, address delta (X:B6B30-B6BAD)
wire [31:0] cw_l0 = cl_a0 ? cw0[63:32] : cw0[31:0];
wire [31:0] cw_l1 = cl_a0 ? cw1[31:0]  : cw0[63:32];
wire [31:0] cw_l2 = cl_a0 ? cw1[63:32] : cw1[31:0];
wire [31:0] cw_l3 = cl_a0 ? q_src[31:0] : cw1[63:32];

// framebuffer port
always @* begin
    fb_rd = 1'b0; fb_we = 1'b0; fb_addr = wb_addr; fb_burstcnt = 8'd1;
    fb_din = 64'd0; fb_be = 8'hFF;
    if (wq_nz) begin
        fb_we = 1'b1; fb_addr = wq_hd[93:72]; fb_be = wq_hd[71:64]; fb_din = wq_hd[63:0];
    end else case (e_st)
        E_RCMD: begin fb_rd = 1'b1; fb_addr = rd_ba; fb_burstcnt = rd_chunk; end
        E_WR: if (!pace) begin
            fb_we = 1'b1; fb_addr = wb_addr; fb_burstcnt = wb_cnt; fb_be = rect_be;
            fb_din = rect_d;
        end
        E_CPU: begin
            fb_addr = {3'd0, h_a[21:3]};
            if (h_wr && wm_all) begin
                fb_we  = 1'b1;
                fb_be  = h_a[2] ? {h_be, 4'd0} : {4'd0, h_be};
                fb_din = {2{h_wd}};
            end else
                fb_rd = 1'b1;
        end
        E_CPUW: begin
            fb_addr = {3'd0, h_a[21:3]};
            fb_we   = 1'b1;
            fb_be   = h_a[2] ? {h_be, 4'd0} : {4'd0, h_be};
            fb_din  = {2{cpu_rd}};
        end
        E_SWF: begin fb_we = 1'b1; fb_addr = wc_a; fb_be = wc_be; fb_din = wc_d; end
        E_SRR: begin fb_rd = 1'b1; fb_addr = s_pix[24:3]; end
        E_GRD: begin fb_rd = 1'b1; fb_addr = g_ra[24:3]; end
        E_ORD: begin fb_rd = 1'b1; fb_addr = {1'b0, ov_ra[23:3]}; end
        E_LRD: begin fb_rd = 1'b1; fb_addr = wc_a; end
        E_LGR: if (lg_left != 11'd0 && !(cpu_req && !cpu_done)) begin
            fb_rd = 1'b1; fb_addr = {3'd0, lg_pa[21:3]}; fb_burstcnt = 8'd3;
        end
        default: ;
    endcase
end

// Engine sequencer
always @(posedge clk) begin
    if (reset) begin
        e_st <= E_IDLE; e_ret <= E_IDLE; mpc_go <= 1'b0; sw81_go <= 1'b0; x_go <= 1'b0; x_run <= 1'b0; p_ld <= 1'b0; o_drain <= 1'b0;
        x_lin <= 1'b0; o_xl <= 1'b0; o_dsh <= 1'b0; l_phr <= 1'b0; l_ph <= 5'd0;
        dr_left <= 32'd0; o_up <= 1'b0; o_bit <= 1'b0; rd1_go <= 1'b0; o_f1 <= 1'b0;
        lg_pend <= 1'b0; iw_req <= 1'b0;
        g_go <= 1'b0; o_gly <= 1'b0; g_x <= 16'd0; g_dx <= 16'd0;
        gl_n <= 9'd0; rp_on <= 1'b0; rp_st <= 1'b0; rp_ok <= 1'b0; g_xt <= 1'b0; gl_we <= 1'b0; rp_idx <= 9'd0; ov_we <= 1'b0; ov_ld <= 1'b0; ov_tl <= 2'd0;
        cpu_done <= 1'b0; cpu_rd <= 32'd0; pc_deb <= 20'sd0;
        e_cnt <= 12'd0; e_stream_done <= 1'b0; done_pend <= 1'b0;
        o_op <= OP_RECT;
        wc_v <= 1'b0; wc_be <= 8'd0; s_abort <= 1'b0;
        dbg_unk_mpc <= 1'b0; dbg_mpc <= 16'd0;
        cl_go <= 1'b0; cl_ld <= 1'b0; cl_n <= 10'd0; cl_we <= 1'b0; cb_v <= 1'b0;
        cl_y1s <= 1'b0; cl_y2s <= 1'b0;
        o_cl <= 1'b0; cl_miss <= 1'b0; o_rcl <= 1'b0;
    end else begin
        cpu_done    <= 1'b0;
        dbg_unk_mpc <= 1'b0;
        gl_we       <= 1'b0;
        ov_we       <= 1'b0;
        pc_deb      <= 20'sd0;
        cl_we       <= 1'b0;
        if (e_cnt != DONE_MIN) e_cnt <= e_cnt + 12'd1;
        if (rw_eng && rw_rg == 8'h7F) mpc_go <= 1'b1;
        ov_tl <= {ov_tl[0], ov_we};
        if (rw_eng && rw_rg == 8'h7F && mpc_d == 16'h23FA) ov_ld <= 1'b1;
        else if (ov_we || (e_st == E_IDLE && !mpc_go)) ov_ld <= 1'b0;
        if (s_trig) begin mpc_go <= 1'b1; sw81_go <= 1'b1; end
        if (x_trig) begin x_go <= 1'b1; x_cor <= x_ctrig; x_lin <= 1'b0; end
        if (xl_mv) begin l_c <= x_d; l_phr <= 1'b1; end
        if (x_ltrig) begin
            x_go <= 1'b1;  x_lin <= 1'b1;  x_lpt <= xl_pt;
            l_s  <= xl_pt ? x_d : l_c;
            l_e  <= xl_end;  l_c <= xl_end;
        end
        if (s_rtrig) rd1_go <= 1'b1;
        if (g_w) begin g_go <= 1'b1; g_word <= x_d; end
        if (rw_eng && rw_rg == 8'h7F && mpc_d == 16'h21B0) begin
            g_x <= 16'd0; g_org <= r_dst[23:0]; g_cx <= r_xe[31:16];
            g_xt <= (r_dloop[31:16] == 16'h01D0) && (r_9d[15:0] == 16'h21CB);
            g_cl <= cl_mode;
        end
        // chunk end: replay the logged glyphs opaque for ImageText, else drop them
        if (rw_eng && rw_rg == 8'h7F) begin
            if (mpc_d == 16'h03C7 && gl_n != 9'd0 && r_cmd[5])
                rp_st <= 1'b1;
            else
                gl_n <= 9'd0;
        end
        // replay starts a clock after the write (keeps the bus decode off rp_idx)
        if (rp_st) begin
            rp_st <= 1'b0;
            rp_on <= 1'b1; rp_ok <= 1'b0; rp_idx <= 9'd0;
            rp_top <= r_9a[31:16];  rp_bot <= r_9a[15:0];
        end
        if (rp_on & ~rp_ok) rp_ok <= 1'b1;
        if (abort_ev && (o_op[1]) && e_st != E_IDLE) s_abort <= 1'b1;
        if (op_done) done_pend <= 1'b0;

        case (e_st)
        E_IDLE: begin
            o_rcl <= 1'b0;
            if (cpu_req && !cpu_done) begin
                e_ret <= E_IDLE; e_st <= E_CPU;
            end else if (lg_pend) begin
                lg_pend <= 1'b0;
                lg_pa   <= lg_adr;
                lg_left <= lg_n;
                e_st    <= E_LGR;
            end else if (cl_go) begin
                // clip list: read the first CL_CK entries into lb_src
                cl_go  <= 1'b0;  cl_ld <= 1'b1;  cl_n <= 10'd0;  cl_e <= 7'd0;  cl_t <= 11'd0;
                cl_y1s <= 1'b1;  cl_y2s <= 1'b1;  cl_p1 <= 16'h8000;  cl_p2 <= 16'h8000;
                cl_a0  <= r_cl[0];  cb_v <= 1'b0;  o_need <= 1'b0;
                cl_ba  <= {1'b0, r_cl[21:1]};
                rd_ba  <= {1'b0, r_cl[21:1]};  rd_rem <= {CL_CK, 1'b0} + 8'd1;
                rd_widx <= 8'd0;  rd_dst <= 1'b0;  rd_msk <= 1'b0;
                e_st   <= E_RCMD;
            end else if (rp_sel | (g_go & ~rp_on & ~rp_st)) begin
                if (rp_sel) begin
                    rp_idx <= rp_idx + 9'd1;  rp_ok <= 1'b0;
                    if (rp_idx + 9'd1 == gl_n) begin rp_on <= 1'b0; gl_n <= 9'd0; end
                end else begin
                    g_go <= 1'b0;
                    g_x  <= g_x0 + g_word[31:16];
                    g_dx <= 16'd0;
                    if (g_xt && g_word[31:16] != 16'd0 && gl_n != 9'h1FF) begin
                        gl_we <= 1'b1;  gl_wa <= gl_n;  gl_wd <= {g_x0, g_word};
                        gl_n  <= gl_n + 9'd1;
                    end
                end
                o_gly  <= 1'b1;  o_up <= 1'b1;  o_bit <= 1'b1;  o_drain <= 1'b1;  o_f1 <= 1'b0;
                o_op   <= OP_SW; o_srwait <= 1'b0;
                o_opq  <= r_cmd[5] & (rp_sel | ~g_xt);
                o_rpl  <= rp_sel;
                o_cl   <= g_cl & g_xt;  cl_miss <= 1'b0;
                o_fg   <= r_fg;  o_bg <= r_bg;  o_k <= r_sm;  o_rk <= 32'hFFFFFFFF;
                o_gx   <= ov_hit ? ov_q[3:0] : 4'd3;
                o_xs   <= 16'd0; o_ys <= 16'd0;
                o_xe16 <= (gl_w[31:16] > 16'd32) ? 16'd31 : gl_w[31:16] - 16'd1;
                o_ye16 <= r_xs[31:16] - r_ys[31:16] - 16'd1;
                o_dp   <= {1'b0, dp_a};  o_dpitch <= r_stride[15:0];
                o_tx   <= g_cx + gl_x;  o_ty <= r_ys[31:16];
                g_ra   <= {1'b0, r_src[23:0]} + {5'd0, gl_w[15:0], 4'd0};
                o_xdec <= 1'b0;  o_ydec <= 1'b0;
                dr_left <= 32'd0; up_end <= 1'b0;
                e_cnt  <= 12'd0; e_stream_done <= 1'b0; s_abort <= 1'b0;
                e_st   <= (gl_w[31:16] == 16'd0 || $signed(r_xs[31:16]) <= $signed(r_ys[31:16])) ? E_IDLE : E_START;
            end else if (rd1_go) begin
                rd1_go <= 1'b0;
                o_f1   <= 1'b1;  o_up <= 1'b0;  o_drain <= 1'b0;
                o_op   <= OP_SR; o_srwait <= 1'b0;  o_rm <= 8'hFF;
                o_xs   <= 16'd0; o_ys <= 16'd0;
                o_xe16 <= x_ext[15:0];  o_ye16 <= x_ext[31:16];
                o_dp   <= {1'b0, dp_a}; o_dpitch <= r_stride[15:0];
                o_xdec <= 1'b0;  o_ydec <= 1'b0;
                e_cnt  <= 12'd0; e_stream_done <= 1'b0; s_abort <= 1'b0;
                e_st   <= E_START;
            end else if (x_go) begin
                x_go  <= 1'b0;
                x_run <= 1'b1;
                e_st  <= E_LATCH;
            end else if (mpc_go && !(rw_eng && rw_rg == 8'h7F) && !s_trig) begin
                // an MPC write still pending after an X op ran (the engine
                // was busy) must not rerun that op
                mpc_go <= 1'b0;  x_run <= 1'b0;
                e_st   <= E_LATCH;
            end else
                x_run <= 1'b0;
        end

        E_LATCH: begin
            dbg_mpc  <= r_mpc;
            o_xs     <= r_xs[31:16];  o_ys   <= r_ys[31:16];
            o_xe16   <= r_xe[31:16];  o_ye16 <= r_ye[31:16];
            o_dp     <= {1'b0, r_dst[23:0]};
            o_sp     <= {1'b0, r_src[23:0]};
            o_dpitch <= r_stride[15:0];
            o_fg     <= r_fg;  o_bg <= r_bg;  o_m3 <= r_main3;  o_gx <= dl_gx;
            o_k      <= (r_cmd[17] ? r_sm : 32'hFFFFFFFF) & (r_cmd[24] ? r_dm : 32'hFFFFFFFF);
            o_rk     <= (r_cmd[18] & (m_fill | m_copy)) ? r_sm : 32'hFFFFFFFF;
            o_cls    <= !m_copy ? CL_FILL : r_dloop[18] ? CL_OPQ : r_dloop[17] ? CL_TRN : CL_COPY;
            o_trap   <= (m_fill | m_xtz) & r_cmd[15];
            o_rcl    <= (m_fill | m_copy) & r_cmd[5];
            o_clip   <= m_xtz | ((m_fill | m_copy) & r_cmd[5]);
            o_cl     <= m_xtz & cl_mode;
            o_bx     <= (m_fill | m_copy) ? r_xs[31:16] : 16'd0;
            o_cy     <= r_cmd[1] ? r_ys[31:16] - 16'd1 : r_ys[31:16];
            o_pat    <= 1'b0;
            o_msk    <= 1'b0;
            o_xdec   <= r_cmd[0];  o_ydec <= r_cmd[1];
            o_skf    <= r_cmd[11]; o_skl  <= r_cmd[10];
            o_rm     <= rm_eff[7:0];
            o_op     <= m_line ? OP_LINE : m_sw ? OP_SW : m_sr ? OP_SR :
                        m_strm ? (strdir ? OP_SW : OP_SR) : OP_RECT;
            o_srwait <= m_sr | m_strm | ((LCSPX != 0) & m_sw);
            o_sstep  <= r_cmd[1] ? 25'd0 - st_sp : st_sp;
            o_sbase  <= {1'b0, r_src[23:0]} - (r_cmd[1] ? st_sp : 25'd0);
            // trapezoid edges, swapped when X decrements
            t_lf <= r_cmd[0] ? r_xe[15:0]  : r_xs[15:0];
            t_li <= r_cmd[0] ? r_xe[31:16] : r_xs[31:16];
            t_rf <= r_cmd[0] ? r_xs[15:0]  : r_xe[15:0];
            t_ri <= r_cmd[0] ? r_xs[31:16] : r_xe[31:16];
            t_ls <= r_cmd[0] ? r_sr : r_sl;
            t_rs <= r_cmd[0] ? r_sl : r_sr;
            t_lw <= r_ys[15:0];  t_rw <= r_ye[15:0];
            t_lc <= 1'b0;        t_rc <= 1'b0;
            t_3  <= 1'b0;
            if (m_xtz) begin
                // rows YS .. YE-1 (triangle: to the third edge's y), x absolute
                o_xs <= 16'd0;
                o_dp <= {1'b0, dp_a};
                if (r_mpc[9:0] == 10'h39D) begin
                    o_gx   <= x_tgx;
                    o_ye16 <= r_9b[31:16];
                    t_lw <= r_cmd[0] ? r_ye[15:0] : r_ys[15:0];
                    t_rw <= r_cmd[0] ? r_ys[15:0] : r_ye[15:0];
                    t_3  <= 1'b1;  t_3l <= r_cmd[0];
                    t_sw <= r_ye[31:16] - r_ys[31:16];
                    t_s3 <= r_dloop;  t_w3 <= r_9b[15:0];
                end
                if (x_ttz) begin
                    // the ALU is in a microcode overlay (X:B7EFC)
                    o_trap <= 1'b1;  o_pat <= 1'b1;  o_gx <= ov_hit ? ov_q[3:0] : 4'd3;
                    o_cls  <= (x_lab == 16'h2012) ? CL_TRN : (x_lab == 16'h2014) ? CL_OPQ : CL_COPY;
                    o_m3   <= {4{8'd1 << p_pl}};
                    p_px   <= r_9a[3:0] - r_xs[19:16];
                    p_py   <= r_9b[3:0];
                end
            end
            e_cnt  <= 12'd0;
            e_stream_done <= 1'b0;
            s_abort <= 1'b0;
            o_drain <= sw81_go;
            o_up    <= sw81_go & (r_cmd[31] | r_cmd[6]);
            o_gly   <= 1'b0;
            o_wrap  <= 1'b0;
            up_end  <= 1'b0;
            o_bit   <= ~r_cmd[31];
            o_f1    <= 1'b0;
            dr_left <= dr_len;
            sw81_go <= 1'b0;
            o_xl    <= 1'b0;
            o_dsh   <= 1'b0;
            if (x_run && x_lin) begin
                o_xs   <= l_s[15:0]  + r_org[15:0];   o_ys   <= l_s[31:16] + r_org[31:16];
                o_xe16 <= l_e[15:0]  + r_org[15:0];   o_ye16 <= l_e[31:16] + r_org[31:16];
                o_k    <= r_sm;  o_rk <= 32'hFFFFFFFF;  o_op <= OP_LINE;  o_srwait <= 1'b0;  o_cls <= CL_FILL;  o_trap <= 1'b0;
                o_skl  <= r_cmd[10] & ~x_lpt;
                o_xl   <= 1'b1;  o_dsh <= x_ldsh;  o_clip <= 1'b0;  o_cl <= cl_mode | x_mcl;
                e_st   <= E_START;
            end else if (x_run) begin
                o_xs <= 16'd0;  o_ys <= 16'd0;
                o_xe16 <= x_cor ? x_end[15:0] - x_pos[15:0] : x_siz[15:0];
                o_ye16 <= x_cor ? x_end[31:16] - x_pos[31:16] : x_siz[31:16];
                o_dp <= {1'b0, dp_a};
                o_xdec <= x_cor & r_cmd[0];  o_ydec <= x_cor & r_cmd[1];  o_trap <= 1'b0;
                o_clip <= ~x_cor & (x_fill | x_copy | x_tile | x_stip | x_mstp | (cl_mode & x_ptil));
                o_cl   <= ~x_cor & (x_mstp ? x_mcl : cl_mode);
                o_bx   <= x_pos[15:0]  + r_org[15:0];
                o_cy   <= x_pos[31:16] + r_org[31:16];
                if (!x_cor) begin
                    o_sstep <= st_sp;  o_sbase <= {1'b0, r_src[23:0]};
                end
                o_k <= r_sm;  o_rk <= 32'hFFFFFFFF;  o_op <= OP_RECT;  o_srwait <= 1'b0;
                if (x_fill)
                    o_cls <= CL_FILL;
                else if (x_copy)
                    o_cls <= CL_COPY;
                else if (x_ptil) begin
                    // the server keeps the pattern aligned to 0x2208 (X:B637C)
                    o_pat <= 1'b1;  o_gx <= ov_hit ? ov_q[3:0] : 4'd3;
                    o_cls <= (x_lab == 16'h2012) ? CL_TRN : (x_lab == 16'h2014) ? CL_OPQ : CL_COPY;
                    o_m3  <= {4{8'd1 << p_pl}};
                    p_px  <= x_cor ? r_9a[3:0] : x_pos[3:0] + r_org[3:0];
                    p_py  <= x_cor ? r_9b[3:0] : x_pos[19:16] + r_org[19:16];
                end else if (x_mstp) begin
                    // source pixel (x, y) at SRCPIX + y * STRIDE high + x, drawn
                    // where the mask (0x1270, pitch 0x2274 high, plane bits
                    // 26:24) is set; GX as at MPC 0x639C (X:C6F4A)
                    o_msk   <= 1'b1;  o_gx <= x_tgx;  o_m3 <= {4{x_spl}};
                    o_cls   <= (x_lab == 16'h2012) ? CL_TRN : (x_lab == 16'h2014) ? CL_OPQ : CL_COPY;
                    o_mbase <= {1'b0, r_dloop[23:0]};
                    o_mstep <= {9'd0, r_9d[31:16]};
                    o_mpl   <= 8'd1 << r_dloop[26:24];
                    // 16 wide: the server's row k = row mod 16 of the band is at SRCPIX
                    if (x_siz[15:0] == 16'd16) begin
                        o_wrap  <= 1'b1;
                        o_py    <= x_py[3:0];
                        o_pb    <= {1'b0, r_src[23:0]} - {5'd0, x_pk};
                        o_sbase <= {1'b0, r_src[23:0]} + {{4{x_pd[20]}}, x_pd};
                    end
                end else begin
                    o_m3  <= {4{x_spl}};
                    o_cls <= x_tile ? CL_TRN : CL_OPQ;
                end
                e_st <= E_START;
            end else if (sw81_go) begin
                o_op <= OP_SW; o_srwait <= 1'b0;
                // MPC 0x0391 takes the stream as a control store overlay
                // (X:BD359): drained, no pixels written
                if (r_mpc == 16'h0391) o_k <= 32'd0;
                if (ext_new) begin
                    o_xs <= 16'd0;  o_ys <= 16'd0;
                    o_xe16 <= x_ext[15:0];  o_ye16 <= x_ext[31:16];
                    o_dp <= {1'b0, dp_a};
                end
                e_st <= E_START;
            end else if (cm_go)
                e_st <= E_DONE;
            else if (r_mpc == 16'h23FA) begin
                ov_ra   <= {r_cma[21:0], 2'b00};
                ov_base <= r_cmd8[25:16];
                ov_k    <= 3'd0;
                e_st    <= E_ORD;
            end
            else if (r_mpc == 16'h2147) begin
                // W x H pixels, one row, pitch W (X:B854C)
                case (r_stride[31:16])
                16'd1:   begin p_wm <= 4'd0; p_hm <= r_xe[19:16] - 4'd1; end
                16'd2:   begin p_wm <= 4'd1; p_hm <= r_xe[20:17] - 4'd1; end
                16'd4:   begin p_wm <= 4'd3; p_hm <= r_xe[21:18] - 4'd1; end
                16'd8:   begin p_wm <= 4'd7; p_hm <= r_xe[22:19] - 4'd1; end
                default: begin p_wm <= 4'd15; p_hm <= r_xe[23:20] - 4'd1; end
                endcase
                p_pl  <= r_src[26:24];
                p_n   <= (r_xe[31:16] > 16'd256) ? 9'd256 : r_xe[24:16];
                p_i   <= 9'd0;
                p_k   <= 5'd0;
                o_srow <= {1'b0, r_src[23:0]};
                o_w   <= (r_xe[31:16] > 16'd256) ? 11'd256 : {2'd0, r_xe[24:16]};
                o_need <= 1'b0;
                p_ld  <= r_xe[31:16] != 16'd0;
                e_st  <= (r_xe[31:16] == 16'd0) ? E_DONE : E_PL0;
            end
            else if (m_fill | m_copy | m_line | m_sw | m_sr | m_strm | m_xtz)
                e_st <= E_START;
            else if (m_nop)
                e_st <= E_IDLE;
            else begin
                dbg_unk_mpc <= 1'b1;
                e_st <= (UNKNOWN_DONE != 0) ? E_DONE : E_IDLE;
            end
        end

        E_START: begin
            o_W     <= st_W[15:0];
            o_rw    <= st_W[15:0];
            o_cmin  <= o_rcl ? r_rcmin : r_cmin;  o_cmax <= o_rcl ? r_rcmax : r_cmax;
            o_xo0   <= o_xdec ? 17'd0 - st_W : 17'd0;
            o_cx    <= o_xdec ? 17'd0 - st_W : 17'd0;
            o_rows  <= st_H[15:0];
            o_dstep <= o_ydec ? 25'd0 - st_dp : st_dp;
            o_rbase <= o_ydec ? o_dp - st_dp : o_dp;
            o_need  <= gx_d | ~k_clean;
            p_y     <= o_ydec ? p_py - 4'd1 : p_py;
            s_x   <= {1'b0, o_xs};
            s_y   <= {1'b0, o_ys};
            s_row <= o_dp;
            s_pix <= o_dp;
            s_n   <= 6'd0;
            s_word <= 32'd0;
            wc_v  <= 1'b0; wc_be <= 8'd0; sr_fin <= 1'b0;
            c_off <= 25'd0;  cb_v <= 1'b0;
            case (o_op)
                OP_SW:   e_st <= E_SW;
                OP_SR:   e_st <= E_SR;
                OP_LINE: e_st <= E_L0;
                default: e_st <= (st_hbad | (~o_trap & st_wbad)) ? E_DONE :
                                 o_trap ? (o_ydec ? E_TSTEP : E_TSPAN) : o_clip ? E_CLIP : E_ROW;
            endcase
        end

        // ---------------- trapezoid edges
        E_TSTEP: begin
            t_lf <= t_lc ? tl_s[15:0] : tl_a[15:0];
            t_li <= t_li + t_ls[31:16] + {15'd0, tl_c};
            t_lc <= tl_c;
            t_rf <= t_rc ? tr_s[15:0] : tr_a[15:0];
            t_ri <= t_ri + t_rs[31:16] + {15'd0, tr_c};
            t_rc <= tr_c;
            // the short edge reached the middle vertex: the third edge
            // starts from there, error term as for a new edge (frac 0xFFFF)
            if (t_3 && t_sw == 16'd1) begin
                if (t_3l) begin t_lf <= 16'hFFFF; t_lc <= 1'b0; t_ls <= t_s3; t_lw <= t_w3; end
                else      begin t_rf <= 16'hFFFF; t_rc <= 1'b0; t_rs <= t_s3; t_rw <= t_w3; end
            end
            if (t_sw != 16'd0) t_sw <= t_sw - 16'd1;
            e_st <= E_TSPAN;
        end

        E_TSPAN: begin
            o_cx <= {t_li[15], t_li} - {o_xs[15], o_xs};
            o_rw <= (ts_w[16] | (ts_w == 17'd0)) ? 16'd0 : ts_w[15:0];
            e_st <= o_clip ? E_CLIP : E_ROW;
        end

        // ---------------- row clip to 0x23C0 .. 0x23C4-1: span [cx, cx+rw)
        E_CLIP: begin
            c_a   <= {{2{o_bx[15]}}, o_bx} + {o_cx[16], o_cx};
            c_b   <= {{2{o_bx[15]}}, o_bx} + {o_cx[16], o_cx} + {2'd0, o_rw};
            c_iny <= ($signed(o_cy) >= $signed(o_cmin[31:16])) & ($signed(o_cy) < $signed(o_cmax[31:16]));
            cs_row <= 1'b1;
            e_st  <= o_cl ? E_CBS0 : E_CLIP2;
        end
        E_CLIP2: begin
            c_lo <= ($signed(c_a) > $signed({{2{o_cmin[15]}}, o_cmin[15:0]})) ? c_a : {{2{o_cmin[15]}}, o_cmin[15:0]};
            c_hi <= ($signed(c_b) < $signed({{2{o_cmax[15]}}, o_cmax[15:0]})) ? c_b : {{2{o_cmax[15]}}, o_cmax[15:0]};
            c_l2 <= ($signed(c_a) > $signed({{2{o_cmin[15]}}, o_cmin[15:0]})) ? c_a : {{2{o_cmin[15]}}, o_cmin[15:0]};
            c_h2 <= ($signed(c_b) < $signed({{2{o_cmax[15]}}, o_cmax[15:0]})) ? c_b : {{2{o_cmax[15]}}, o_cmax[15:0]};
            c_y2 <= c_iny;
            e_st <= o_cl ? E_CLB : E_CLIP3;
        end
        // clip list: the row span against box cl_i, or the row is done
        E_CLB: if (cl_i == cl_n || (cl_y1s && !cq_ge1)) begin
            o_rbase <= o_rbase + o_dstep;
            o_sbase <= s_nrow;  o_py <= o_py + 4'd1;
            o_mbase <= o_mbase + o_mstep;
            o_rows  <= o_rows - 16'd1;
            p_y     <= o_ydec ? p_y - 4'd1 : p_y + 4'd1;
            o_cx    <= o_xo0;
            o_rw    <= o_W;
            o_cy    <= o_ydec ? o_cy - 16'd1 : o_cy + 16'd1;
            e_st    <= (o_rows == 16'd1) ? E_DONE : o_trap ? E_TSTEP : E_CLIP;
        end else begin
            c_l2 <= ($signed(c_lo) > $signed({{2{cl_q[15]}}, cl_q[15:0]})) ? c_lo : {{2{cl_q[15]}}, cl_q[15:0]};
            c_h2 <= ($signed(c_hi) < $signed({{2{cl_q[47]}}, cl_q[47:32]})) ? c_hi : {{2{cl_q[47]}}, cl_q[47:32]};
            c_y2 <= c_iny & cq_ge1 & cq_lt2;
            cl_i <= cl_i + 10'd1;
            e_st <= E_CLIP3;
        end
        E_CLIP3: begin
            if (o_cl) c_off <= c_boxo;
            if (!c_y2 || $signed(c_h2) <= $signed(c_l2))
                o_rw <= 16'd0;
            else begin
                o_cx <= c_l2[16:0] - {o_bx[15], o_bx};
                o_rw <= c_h2[15:0] - c_l2[15:0];
            end
            e_st <= E_ROW;
        end

        // ---------------- fill / copy rows, in chunks of up to CHUNK pixels
        E_ROW: begin
            if (cpu_req && !cpu_done) begin
                e_ret <= E_ROW; e_st <= E_CPU;
            end else if (o_rw == 16'd0 && o_cl) begin
                e_st    <= E_CLB;
            end else if (o_rw == 16'd0) begin
                o_rbase <= o_rbase + o_dstep;
                o_sbase <= s_nrow;  o_py <= o_py + 4'd1;
                o_mbase <= o_mbase + o_mstep;
                o_rows  <= o_rows - 16'd1;
                p_y     <= o_ydec ? p_y - 4'd1 : p_y + 4'd1;
                o_cx    <= o_xo0;
                o_rw    <= o_W;
                o_cy    <= o_ydec ? o_cy - 16'd1 : o_cy + 16'd1;
                e_st    <= (o_rows == 16'd1) ? E_DONE : o_trap ? E_TSTEP : o_clip ? E_CLIP : E_ROW;
            end else begin
                o_w    <= rw_cw;
                o_drow <= o_rbase + rw_cx25 + c_off;
                o_srow <= o_sbase + (o_wrap ? {21'd0, rw_pc} : rw_cx25);
                o_mrow <= o_mbase + rw_cx25;
                p_xi   <= p_px + rw_cx[3:0];
                e_st   <= E_ROW2;
            end
        end

        E_ROW2: begin
            w_n    <= g_n;
            w_do   <= o_drow[2:0];
            w_so   <= o_srow[2:0];
            w_t    <= g_sh[2:0];
            w_neg  <= g_sh[3];
            w_lobe <= 8'hFF << o_drow[2:0];
            w_hibe <= 8'hFF >> (3'd7 - g_al[2:0]);
            w_b0   <= o_drow[24:3];
            p_rot  <= p_xi - {1'b0, o_drow[2:0]};
            w_mt   <= g_mh[2:0];
            w_mneg <= g_mh[3];
            w_mb0  <= o_mrow[24:3];
            w_mn   <= g_mn;
            rd_msk <= 1'b0;
            if (o_cls != CL_FILL && !o_pat) begin
                rd_ba <= o_srow[24:3]; rd_rem <= g_sn; rd_widx <= 8'd1; rd_dst <= 1'b0;
                e_st  <= E_RCMD;
            end else if (o_need) begin
                rd_ba <= o_drow[24:3]; rd_rem <= g_n;       rd_widx <= 8'd0; rd_dst <= 1'b1;
                e_st  <= E_RCMD;
            end else
                e_st  <= E_WP0;
        end

        E_RCMD: if (!fb_busy) begin
            rd_left <= rd_chunk;
            rd_ba   <= rd_ba + {14'd0, rd_chunk};
            rd_rem  <= rd_rem - rd_chunk;
            e_st    <= E_RDAT;
        end

        E_RDAT: if (fb_dout_ready) begin
            rd_widx <= rd_widx + 8'd1;
            rd_left <= rd_left - 8'd1;
            if (rd_left == 8'd1) begin
                if (rd_rem != 8'd0)
                    e_st <= E_RCMD;
                else if (o_msk && !rd_dst && !rd_msk && !cl_ld && !p_ld) begin
                    // after the source row: the mask row
                    rd_msk  <= 1'b1;
                    rd_ba   <= w_mb0;
                    rd_rem  <= w_mn;
                    rd_widx <= 8'd1;
                    e_st    <= E_RCMD;
                end else if (!rd_dst && o_need) begin
                    rd_dst  <= 1'b1;
                    rd_msk  <= 1'b0;
                    rd_ba   <= w_b0;
                    rd_rem  <= w_n;
                    rd_widx <= 8'd0;
                    e_st    <= E_RCMD;
                end else
                    e_st <= cl_ld ? E_CLW0 : p_ld ? E_PLA : E_WP0;
            end
        end

        // ---------------- pattern load: walk the bytes read into lb_src
        E_PL0: begin
            rd_ba <= o_srow[24:3]; rd_rem <= g_sn; rd_widx <= 8'd1; rd_dst <= 1'b0; rd_msk <= 1'b0;
            e_st  <= E_RCMD;
        end
        E_PLA: begin
            src_ptr <= 8'd1 + {2'd0, p_bi[8:3]};
            e_st    <= E_PLB;
        end
        E_PLB: e_st <= E_PLC;
        E_PLC: begin
            p_acc <= p_nxt;
            p_k   <= p_k + 5'd1;
            p_wa  <= p_wm[3] ? p_i[7:4] : p_wm[2] ? p_i[6:3] : p_wm[1] ? p_i[5:2] : p_wm[0] ? p_i[4:1] : p_i[3:0];
            p_i   <= p_i + 9'd1;
            if ((p_i[3:0] & p_wm) == p_wm) e_st <= E_PLD;
            else if (p_i + 9'd1 == p_n) begin p_ld <= 1'b0; e_st <= E_DONE; end
            else if (p_bi[2:0] == 3'd7) e_st <= E_PLA;  // else the next pixel is in the beat read
        end
        // store the row's rotations
        E_PLD: begin
            p_acc <= p_nxt;
            p_k   <= p_last ? 5'd0 : p_k + 5'd1;
            if (p_last) begin
                if (p_i == p_n) begin p_ld <= 1'b0; e_st <= E_DONE; end
                else e_st <= (p_bi[2:0] == 3'd0) ? E_PLA : E_PLC;
            end
        end

        E_WP0: begin
            wb_addr <= w_b0;
            wb_cnt  <= (w_n > 8'd128) ? 8'd128 : w_n;
            wr_left <= (w_n > 8'd128) ? 8'd128 : w_n;
            wr_rem  <= w_n;
            wr_k    <= 8'd0;
            src_ptr <= {6'd0, ~w_neg, w_neg};       // 2 - neg
            m_ptr   <= {6'd0, ~w_mneg, w_mneg};
            dst_ptr <= 8'd0;
            e_st    <= (o_cls == CL_FILL || o_pat) ? E_WR : E_WP1;
        end

        E_WP1: begin
            src_prev <= q_src;
            m_prev   <= q_msk;
            e_st     <= E_WR;
        end

        E_WR: if (wr_go) begin
            pc_deb   <= {6'd0, wr_cost};
            p_rot    <= p_rot + 4'd8;
            src_ptr  <= src_ptr + 8'd1;
            dst_ptr  <= dst_ptr + 8'd1;
            src_prev <= q_src;
            m_ptr    <= m_ptr + 8'd1;
            m_prev   <= q_msk;
            wr_k     <= wr_k + 8'd1;
            wr_rem   <= wr_rem - 8'd1;
            wr_left  <= wr_left - 8'd1;
            if (wr_left == 8'd1) begin
                if (wr_rem == 8'd1) begin
                    if (o_rw != {5'd0, o_w}) begin
                        o_rw <= o_rw - {5'd0, o_w};
                        if (!o_xdec) o_cx <= o_cx + {6'd0, o_w};
                        e_st <= E_ROW;
                    end else if (o_cl) begin
                        e_st <= E_CLB;
                    end else begin
                        o_rbase <= o_rbase + o_dstep;
                        o_sbase <= s_nrow;  o_py <= o_py + 4'd1;
                        o_mbase <= o_mbase + o_mstep;
                        o_rows  <= o_rows - 16'd1;
                        p_y     <= o_ydec ? p_y - 4'd1 : p_y + 4'd1;
                        o_cx    <= o_xo0;
                        o_rw    <= o_W;
                        o_cy    <= o_ydec ? o_cy - 16'd1 : o_cy + 16'd1;
                        e_st    <= (o_rows == 16'd1) ? E_DONE : o_trap ? E_TSTEP : o_clip ? E_CLIP : E_ROW;
                    end
                end else begin
                    wb_addr <= wb_addr + {14'd0, wb_cnt};
                    wb_cnt  <= (wr_rem > 8'd129) ? 8'd128 : (wr_rem - 8'd1);
                    wr_left <= (wr_rem > 8'd129) ? 8'd128 : (wr_rem - 8'd1);
                end
            end
        end

        E_DONE: if (!e_stream_done) begin
            done_pend <= 1'b1;
            e_st      <= E_IDLE;
        end else if (e_cnt == DONE_MIN)
            e_st <= E_IDLE;

        // ---------------- vector (Bresenham; X lines clipped per pixel)
        E_L0: begin
            pc_deb <= $signed({3'd0, speed[0] ? VEC_COST25 : VEC_COST20});
            l_xa  <= l_swp ? o_xe16 : o_xs;
            l_ya  <= l_swp ? o_ye16 : o_ys;
            l_x   <= l_swp ? o_xe16 : o_xs;
            l_y   <= l_swp ? o_ye16 : o_ys;
            l_sx  <= l_sw & o_xl;
            l_dx  <= l_sw ? 17'd0 - l_dx0 : l_dx0;
            l_dy  <= l_swp ? ({o_ys[15], o_ys} - {o_ye16[15], o_ye16})
                           : ({o_ye16[15], o_ye16} - {o_ys[15], o_ys});
            l_skf <= l_swp ? o_skl : o_skf;
            l_skl <= l_swp ? o_skf : o_skl;
            cl_miss <= 1'b0;
            e_st  <= E_L1;
        end

        E_L1: if (l_w != 2'd2) begin
            l_w    <= l_w + 2'd1;
        end else if (!dm_busy) begin
            l_w    <= 2'd0;
            l_err  <= {2'd0, l_min, 1'b0} - {3'd0, l_maj} - 20'd1;
            l_inc  <= {2'd0, l_min, 1'b0};
            l_dec  <= {2'd0, l_min, 1'b0} - {2'd0, l_maj, 1'b0};
            l_majd <= l_xch ? l_pv : l_px;
            l_mind <= l_xch ? l_px : l_pv;
            l_n    <= (l_maj < {16'd0, l_skl}) ? 17'd0 : l_maj - {16'd0, l_skl};
            l_draw <= ~l_skf;
            mul_a  <= {{2{l_ya[15]}}, l_ya} - {{2{l_y0[15]}}, l_y0};
            mul_b  <= {1'b0, o_dpitch};
            if (o_xl && l_phr) begin l_ph <= dm_r[4:0]; l_phr <= 1'b0; end
            // an X line of length 0 without its last point draws nothing
            e_st   <= (o_xl && l_skl && l_maj == 17'd0) ? E_LEND : E_L2;
        end

        E_L2: begin
            mul_p <= mx_p;
            e_st  <= E_L3;
        end

        E_L3: begin
            l_pa <= o_dp + mul_p[24:0] + {{8{l_xo[16]}}, l_xo};
            e_st <= E_LPIX;
        end

        E_LPIX: begin
            if (l_cpu) begin
                if (!l_stall) begin
                    wc_v <= 1'b0; wc_be <= 8'd0;
                    e_ret <= E_LPIX; e_st <= E_CPU;
                end
            end else if (pace || l_stall)
                ;
            else if (l_srch) begin
                // look the pixel up in the clip list (the beat is flushed now)
                if (l_new) begin wc_v <= 1'b0; wc_be <= 8'd0; end
                cs_row <= 1'b0;
                if (cl_n == 10'd0) cl_miss <= 1'b1;
                else begin e_ret <= E_LPIX; e_st <= E_CBS0; end
            end else if (l_new && o_need) begin
                wc_v <= 1'b0; wc_be <= 8'd0; wc_a <= l_beat; e_ret <= E_LPIX; e_st <= E_LRD;
            end else begin
                pc_deb <= PX_COST;
                if (l_draw) begin
                    wc_v <= 1'b1;
                    wc_a <= l_beat;
                    if (l_wen) wc_d[{l_pa[2:0], 3'b000} +: 8] <= l_nb;
                    if (l_new)     wc_be <= l_wen ? (8'd1 << l_pa[2:0]) : 8'd0;
                    else if (l_wen) wc_be <= wc_be | (8'd1 << l_pa[2:0]);
                end
                l_ph <= ({1'b0, l_ph} + 6'd1 == d_len) ? 5'd0 : l_ph + 5'd1;
                if (l_n == 17'd0)
                    e_st <= E_LEND;
                else begin
                    l_n    <= l_n - 17'd1;
                    l_draw <= 1'b1;
                    cl_miss <= 1'b0;
                    // keep c_off = box offset at the new y
                    if (cb_v && (l_xch || !l_err[19])) c_off <= c_step;
                    // major step, with the minor one when the error says so
                    l_err <= l_err + (l_err[19] ? l_inc : l_dec);
                    l_pa  <= l_pa + l_majd + (l_err[19] ? 25'd0 : l_mind);
                    if (l_err[19]) begin
                        if (l_xch) l_y <= l_neg ? l_y - 16'd1 : l_y + 16'd1;
                        else       l_x <= l_sx  ? l_x - 16'd1 : l_x + 16'd1;
                    end else begin
                        l_y   <= l_neg ? l_y - 16'd1 : l_y + 16'd1;
                        l_x   <= l_sx  ? l_x - 16'd1 : l_x + 16'd1;
                    end
                end
            end
        end

        E_LRD: if (fb_free) e_st <= E_LRDD;

        E_LRDD: if (fb_dout_ready) begin
            wc_d  <= fb_dout;
            wc_v  <= 1'b1;
            wc_be <= 8'd0;
            e_st  <= e_ret;
        end

        // flush the accumulator, then wait for the queue to drain
        E_LEND: if (!l_stall) begin
            wc_v  <= 1'b0;
            wc_be <= 8'd0;
            e_st  <= E_LEND2;
        end

        E_LEND2: if (!wq_nz) e_st <= E_DONE;

        // ---------------- direct framebuffer access
        E_CPU: if (fb_free) begin
            if (e_ret == E_SR || e_ret == E_SRP) wc_v <= 1'b0;  // a beat read for a stream is read again
            if (h_wr && wm_all) begin cpu_done <= 1'b1; e_st <= e_ret; end
            else e_st <= E_CPUD;
        end

        // a write under a partial plane mask merges into the read longword
        E_CPUD: if (fb_dout_ready) begin
            cpu_rd   <= h_wr ? ((h_a[2] ? fb_dout[63:32] : fb_dout[31:0]) & ~wm_eff) | (h_wd & wm_eff)
                             : (h_a[2] ? fb_dout[63:32] : fb_dout[31:0]);
            cpu_done <= ~h_wr;
            e_st     <= h_wr ? E_CPUW : e_ret;
        end

        E_CPUW: if (fb_free) begin
            cpu_done <= 1'b1;
            e_st     <= e_ret;
        end

        // ---------------- stream write: FIFO 0 -> framebuffer
        E_SW: begin
            if (s_abort) begin
                if (wc_v) begin e_ret <= E_IDLE; e_st <= E_SWF; end
                else e_st <= E_IDLE;
            end else if (e_stream_done) begin
                if (wc_v) begin e_ret <= E_SW; e_st <= E_SWF; end
                else e_st <= E_DONE;
            end else if (cpu_req && !cpu_done) begin
                e_ret <= E_SW;
                e_st  <= wc_v ? E_SWF : E_CPU;
            end else if (o_gly && s_n == 6'd0) begin
                if (up_end) e_stream_done <= 1'b1;
                else if (wc_v) begin e_ret <= E_SW; e_st <= E_SWF; end
                else e_st <= E_GRD;
            end else if (o_up && s_n == 6'd0) begin
                if (dr_left == 32'd0) e_stream_done <= 1'b1;
                else if (f_pop_s) begin
                    dr_left <= dr_left - 32'd1;
                    e_st    <= E_SWP;
                end
            end else if (o_up) begin
                // d' = (d & ~K) | (pixel & K), the beat read first unless K is all ones
                if (up_end)
                    s_n <= 6'd0;
                else if (wc_v && wc_a != s_pix[24:3]) begin
                    e_ret <= E_SW; e_st <= E_SWF;
                end else if (!wc_v) begin
                    wc_a  <= s_pix[24:3];
                    wc_be <= 8'd0;
                    if (up_rd) begin e_ret <= E_SW; e_st <= E_LRD; end
                    else wc_v <= 1'b1;
                end else if (g_srch) begin
                    cs_row <= 1'b0;
                    if (cl_n == 10'd0) cl_miss <= 1'b1;
                    else begin e_ret <= E_SW; e_st <= E_CBS0; end
                end else begin
                    cl_miss <= 1'b0;
                    wc_d[{s_pix[2:0], 3'b000} +: 8] <= (wc_d[{s_pix[2:0], 3'b000} +: 8] & ~up_k) | (up_px & up_k);
                    wc_be  <= wc_be | (8'd1 << s_pix[2:0]);
                    s_word <= o_bit ? {1'b0, s_word[31:1]} : {8'd0, s_word[31:8]};
                    s_n    <= s_n - 6'd1;
                    if (s_wrap) begin
                        if (cb_v) c_off <= c_step;
                        s_x   <= {1'b0, o_xs};
                        s_y   <= s_y + 17'd1;
                        s_row <= s_row1;
                        s_pix <= s_row1;
                        if ((s_y + 17'd1) > {1'b0, o_ye16}) up_end <= 1'b1;
                    end else begin
                        s_x   <= s_x1;
                        s_pix <= s_pix + 25'd1;
                    end
                end
            end else if (o_drain) begin
                s_n <= 6'd0;
                if (s_n == 6'd0 && dr_left == 32'd0) e_stream_done <= 1'b1;
                else if (s_n == 6'd0 && f_pop_s) begin
                    dr_left <= dr_left - 32'd1;
                    e_st    <= E_SWP;
                end
            end else if (s_n == 6'd0) begin
                if (f_pop_s) e_st <= E_SWP;
            end else if (wc_v && wc_a != s_pix[24:3]) begin
                e_ret <= E_SW; e_st <= E_SWF;
            end else if (!pace) begin
                pc_deb <= PX_COST;
                wc_v  <= ~o_drain;
                wc_a  <= s_pix[24:3];
                wc_d[{s_pix[2:0], 3'b000} +: 8] <= s_word[7:0];
                wc_be <= o_drain ? 8'd0 : wc_be | (8'd1 << s_pix[2:0]);
                s_word <= {8'd0, s_word[31:8]};
                s_n   <= s_n - 6'd1;
                if (s_wrap) begin
                    s_x   <= {1'b0, o_xs};
                    s_y   <= s_y + 17'd1;
                    s_row <= s_row1;
                    s_pix <= s_row1;
                    if ((s_y + 17'd1) > {1'b0, o_ye16}) e_stream_done <= 1'b1;
                end else begin
                    s_x   <= s_x1;
                    s_pix <= s_pix + 25'd1;
                    if (s_y > {1'b0, o_ye16}) e_stream_done <= 1'b1;
                end
            end
        end

        // glyph row: one longword of the cell
        E_GRD: if (!fb_busy) e_st <= E_GRDD;

        E_GRDD: if (fb_dout_ready) begin
            s_word <= g_ra[2] ? fb_dout[63:32] : fb_dout[31:0];
            s_n    <= o_xe16[5:0] + 6'd1;
            g_ra   <= g_ra + 25'd4;
            e_st   <= E_SW;
        end

        // overlay load: header (count n in bits 31:16), then the last
        // microword {low 16 bits, high 32 bits} at longwords n-2, n-1.  Its
        // ALU write (low 16 bits 0xC3ED / 0xCBED) carries GX in bits 3:0.
        // A last word 0xC965 sends us back to the one before (D7 overlays).
        E_ORD: if (fb_free) e_st <= E_ORDD;

        E_ORDD: if (fb_dout_ready) begin
            ov_k  <= ov_k + 3'd1;
            ov_ra <= ov_ra + ov_inc;
            e_st  <= E_ORD;
            case (ov_k)
                3'd0: begin
                    ov_pa <= ov_d[31:16] >= 16'd5;
                    if (!ov_d[16] || ov_d[31:16] < 16'd3) begin
                        ov_we <= 1'b1;  ov_wa <= ov_base;  ov_wd <= 5'd0;
                        e_st  <= E_DONE;
                    end
                end
                3'd1: begin
                    ov_ok <= (ov_d[15:0] & 16'hF7FF) == 16'hC3ED;
                    ov_pa <= ov_pa & (ov_d[15:0] == 16'hC965);
                end
                3'd2: if (!ov_pa) begin
                        ov_we <= 1'b1;  ov_wa <= ov_base;  ov_wd <= {ov_ok, ov_d[3:0]};
                        e_st  <= E_DONE;
                    end
                3'd3: ov_pa <= ov_d[15:0] == 16'h8BED;
                default: begin
                    ov_we <= 1'b1;  ov_wa <= ov_base;
                    ov_wd <= {ov_pa, ov_d[3], ov_d[1], ov_d[2], ov_d[0]};
                    e_st  <= E_DONE;
                end
            endcase
        end

        // first box that can hold row o_cy (cs_row) or pixel cs_y
        E_CBS0: begin
            cs_key <= cs_row ? o_cy : cs_y;
            cs_lo  <= 10'd0;
            cs_hi  <= cl_n;
            cl_i   <= cl_y2s ? {1'b0, cl_n[9:1]} : 10'd0;
            e_st   <= (cl_y2s && cl_n != 10'd0) ? E_CBS1 : cs_row ? E_CLIP2 : E_LCS0;
        end
        E_CBS1: e_st <= E_CBS2;
        E_CBS2: if (cs_lo1 == cs_hi1) begin
            cl_i <= cs_lo1;
            e_st <= cs_row ? E_CLIP2 : E_LCS0;
        end else begin
            cs_lo <= cs_lo1;  cs_hi <= cs_hi1;  cl_i <= cs_sum[10:1];
            e_st  <= E_CBS1;
        end

        // clip list lookup of the pixel cs_x, cs_y: box cl_i read in E_LCS0
        E_LCS0: e_st <= E_LCS1;
        E_LCS1: if (cl_i == cl_n || (cl_y1s && !cq_ge1)) begin
            cl_miss <= 1'b1;
            e_st    <= e_ret;
        end else if (cq_hit) begin
            // move the addresses from the old box's offset to the new one's
            cb   <= cl_q;  cb_v <= 1'b1;  c_off <= 25'd0;
            l_pa <= c_lpa;  s_pix <= c_spix;  s_row <= c_srow;
            e_st <= E_LCS2;
        end else begin
            cl_i <= cl_i + 10'd1;
            e_st <= E_LCS0;
        end

        E_LCS2: begin
            c_off  <= c_boxo;
            l_majd <= l_xch ? l_pv + cb_yd : l_px;
            l_mind <= l_xch ? l_px : l_pv + cb_yd;
            e_st   <= E_LCS3;
        end
        E_LCS3: begin
            l_pa  <= c_lpa;  s_pix <= c_spix;  s_row <= c_srow;
            e_st  <= e_ret;
        end

        // clip list load: entry cl_e of the read is longwords cl_a0 + 4 * cl_e
        // .. +3 of lb_src, i.e. in beats 2 * cl_e .. 2 * cl_e + 2; the next
        // read starts 2 * CL_CK beats on
        E_CLW0: begin src_ptr <= {cl_e, 1'b0}; e_st <= E_CLW1; end
        E_CLW1: begin src_ptr <= src_ptr + 8'd1; e_st <= E_CLW2; end
        E_CLW2: begin cw0 <= q_src; src_ptr <= src_ptr + 8'd1; e_st <= E_CLW3; end
        E_CLW3: begin cw1 <= q_src; e_st <= E_CLW4; end
        E_CLW4: if (cw_l0[15:0] == 16'h7FFF || cl_n == CL_CAP || cl_t == CL_MAXE) begin
            cl_ld <= 1'b0;
            e_st  <= E_IDLE;
        end else begin
            if ($signed(cw_l1[15:0]) > $signed(cw_l0[15:0]) && $signed(cw_l1[31:16]) > $signed(cw_l0[31:16])) begin
                cl_we <= 1'b1;  cl_wa <= cl_n[8:0];  cl_wd <= {cw_l3[24:0], cw_l2[15:0], cw_l1, cw_l0};
                cl_n  <= cl_n + 10'd1;
                cl_p1 <= cw_l0[31:16];  cl_p2 <= cw_l1[31:16];
                if ($signed(cw_l0[31:16]) < $signed(cl_p1)) cl_y1s <= 1'b0;
                if ($signed(cw_l1[31:16]) < $signed(cl_p2)) cl_y2s <= 1'b0;
            end
            cl_t <= cl_t + 11'd1;
            if (cl_e == CL_CK - 7'd1) begin
                cl_e    <= 7'd0;
                cl_ba   <= cl_ba + {14'd0, CL_CK, 1'b0};
                rd_ba   <= cl_ba + {14'd0, CL_CK, 1'b0};
                rd_rem  <= {CL_CK, 1'b0} + 8'd1;
                rd_widx <= 8'd0;
                e_st    <= E_RCMD;
            end else begin
                cl_e <= cl_e + 7'd1;
                e_st <= E_CLW0;
            end
        end

        E_SWP: begin
            s_word <= fq;
            s_n    <= (o_up & o_bit) ? 6'd32 : 6'd4;
            e_st   <= E_SW;
        end

        E_SWF: if (!fb_busy) begin
            wc_v  <= 1'b0;
            wc_be <= 8'd0;
            e_st  <= e_ret;
        end

        // ---------------- stream read: framebuffer -> FIFO 0
        E_SR: begin
            if (s_abort)
                e_st <= E_IDLE;
            else if (cpu_req && !cpu_done) begin
                e_ret <= E_SR; e_st <= E_CPU;
            end else if (o_srwait && !strstat)
                ;                                   // 0x201E: STRR may follow the MPC write
            else if (s_n == 6'd4)
                e_st <= E_SRP;
            else if (s_x > {1'b0, o_xe16}) begin
                s_x   <= {1'b0, o_xs};
                s_y   <= s_y + 17'd1;
                s_row <= s_row1;
                s_pix <= s_row1;
            end else if (s_y > {1'b0, o_ye16}) begin
                if (s_n != 6'd0) begin sr_fin <= 1'b1; e_st <= E_SRP; end
                else begin e_stream_done <= 1'b1; e_st <= E_DONE; end
            end else if (!wc_v || wc_a != s_pix[24:3])
                e_st <= E_SRR;
            else if (!pace) begin
                pc_deb <= PX_COST;
                s_word[{s_n[1:0], 3'b000} +: 8] <= sr_byte;
                s_n   <= s_n + 6'd1;
                s_x   <= s_x1;
                s_pix <= s_pix + 25'd1;
            end
        end

        E_SRR: if (!fb_busy) e_st <= E_SRD;

        E_SRD: if (fb_dout_ready) begin
            wc_v <= 1'b1;
            wc_a <= s_pix[24:3];
            wc_d <= fb_dout;
            e_st <= E_SR;
        end

        E_SRP: begin
            if (s_abort)
                e_st <= E_IDLE;
            else if (ev_eput) begin
                s_word <= 32'd0;
                s_n    <= 6'd0;
                if (sr_fin) begin e_stream_done <= 1'b1; e_st <= E_DONE; end
                else e_st <= E_SR;
            end else if (cpu_req && !cpu_done) begin    // the FIFO is full
                e_ret <= E_SRP; e_st <= E_CPU;
            end
        end

        // ---------------- LEGO table: three beats hold an entry's 16 pixels
        E_LGR: begin
            lg_k <= 2'd0;
            if (cpu_req && !cpu_done) begin
                e_ret <= E_LGR; e_st <= E_CPU;
            end else if (lg_left == 11'd0)
                e_st <= E_IDLE;
            else if (fb_free)
                e_st <= E_LGD;
        end

        E_LGD: if (fb_dout_ready) begin
            lg_s  <= {lg_b, lg_s[23:8]};
            lg_k  <= lg_k + 2'd1;
            lg_sh <= lg_pa[2:0];
            if (lg_k == 2'd2) e_st <= E_LGS;
        end

        // shift down to the first pixel, then hand the entry to the Bt459
        E_LGS: if (lg_sh != 3'd0) begin
            lg_s  <= {1'b0, lg_s[23:1]};
            lg_sh <= lg_sh - 3'd1;
        end else if (!iw_req) begin
            iw_req  <= 1'b1;
            iw_port <= lg_s[9:8];
            iw_d    <= lg_s[7:0];
            lg_pa   <= lg_pa + 22'd16;
            lg_left <= lg_left - 11'd1;
            e_st    <= E_LGR;
        end

        default: e_st <= E_IDLE;
        endcase
        if (iw_ack) iw_req <= 1'b0;
        if (lego && LCSPX != 0) lg_pend <= 1'b1;
        if (g_eb) g_dx <= x_d[15:0];
        if (cl_w) cl_go <= 1'b1;
    end
end
assign op_done = (e_cnt == DONE_MIN) &
                 (((e_st == E_DONE) & e_stream_done) | (done_pend & (e_st == E_IDLE) & ~mpc_go));
wire st_evt  = op_done;
wire mpc_wr  = rw_eng && rw_rg == 8'h7F;     // the SPX ROM polls STATUS bit 8 after fills and copies too

// CPU framebuffer request
always @(posedge clk) begin
    if (reset)                 cpu_req <= 1'b0;
    else if (h_start && !addr[24]) cpu_req <= 1'b1;
    else if (cpu_done)         cpu_req <= 1'b0;
end

// ======================================================================
// Status, CSR, interrupt
// ======================================================================
// FIFO n's bits 8+4n (free space at the threshold or above) and 9+4n (below)
// are set when that becomes true, and at a frame's end while it is.  Setting
// them all the time would keep an interrupt up that its handler has cleared.
reg [31:0] tick_bits, lev_q, lev_qq;
wire [31:0] lev_ev = lev_q & ~lev_qq & 32'h0033_3300;
// CSR <11>, stream running: until the stream is done or given up, or a FIFO
// reset finds none
wire       st_run = (o_op[1] & (e_st != E_IDLE)) | sw81_go | rd1_go;
wire       st_end = (st_evt & e_stream_done) | (abort_ev & st_run) | (diag_w & (|rw_w[4:0]) & ~st_run);
integer ti;
always @* begin
    tick_bits = 32'h0000_0011;
    for (ti = 0; ti < 4; ti = ti + 1) begin
        if (csr[16+ti]) begin
            if (f_cnt[ti] >= f_thr[ti]) tick_bits[8+4*ti] = 1'b1;
            else                        tick_bits[9+4*ti] = 1'b1;
        end
        if (FIFO_EMPTY_BITS != 0 && f_cnt[ti] == FIFO_LEN) tick_bits[11+4*ti] = 1'b1;
    end
end

always @(posedge clk) begin
    if (reset) begin
        csr <= 32'd0; cp_int_mask <= 32'd0; cp_int <= 32'd0; tbc_timing <= 32'd0;
        st_done <= 1'b0; st_ready <= 1'b0;
        lev_q <= 32'd0; lev_qq <= 32'd0;
    end else begin
        lev_q <= tick_bits;  lev_qq <= lev_q;
        if (rw_t && rw_rg == 8'h01)      csr <= csr_cmd;
        if (st_end && !(rw_t && rw_rg == 8'h01 && |rw_w[31:30])) csr[11] <= 1'b0;
        if (rw_t && rw_rg == 8'h05)      cp_int_mask <= rw_d;
        cp_int <= (cp_int & ~((rw_t && rw_rg == 8'h06) ? rw_w : 32'd0))
                | (tick ? tick_bits : 32'd0) | lev_ev | (op_done ? 32'd2 : 32'd0) | (vbs ? 32'd8 : 32'd0);
        if (rw_t && rw_rg == 8'h40)      tbc_timing <= rw_d;
        else if (h_rd0 && a_tbc && a_rg == 8'h40) tbc_timing <= tbc_timing ^ 32'h0001_4000;
        // bit 8 means idle: an MPC write clears it, and it is not set while another op is queued
        st_done  <= (st_done & ~(rw_eng && rw_rg == 8'h40 && rw_w[8]) & ~mpc_wr)
                  | (st_evt & ~mpc_go & ~mpc_wr);
        st_ready <= (st_ready & ~(rw_eng && rw_rg == 8'h40 && rw_w[9])) | tick;
    end
end

assign irq = |(cp_int & cp_int_mask);

// ======================================================================
// Debug: unknown MPC entries and wide-decode register writes
// ======================================================================
reg        unk_mpc_s, unk_reg_s;
reg [15:0] unk_mpc_last, unk_mpc_n, unk_reg_n;
reg [24:2] unk_reg_last;
reg [15:0] mpc_last, sw81_n;     // last MPC written; stream starts (0x39200004 bit 30)
// SPX_DEBUG: longest hold, and what was held when the cap released it
reg  [15:0] h_max, cap_n, cap_mpc;
reg  [24:2] cap_a;
reg  [2:0]  cap_why;
reg         cap_wr;
reg  [5:0]  cap_est;
always @(posedge clk)
    if (reset) begin
        h_max <= 16'd0; cap_n <= 16'd0;
    end else begin
        if (h_wait > h_max) h_max <= h_wait;
        if (sel & ~h_busy & ~ack & (h_wait == 16'h7FFF)) begin
            cap_n <= cap_n + 16'd1; cap_a <= addr; cap_wr <= wr;
            cap_why <= {x_hold, u_hold, r_hold}; cap_mpc <= mpc_last; cap_est <= e_st;
        end
    end
reg [31:0] r81_last;             // last value written to 0x39200004
wire       unk_reg_w = host_rw & a_scn & (a_pg >= 4'd4) & ~cl_w;
wire       dbg_clr   = h_start & wr & a_dbg & (addr[3:2] == 2'd0);
always @(posedge clk) begin
    if (reset) begin
        unk_mpc_s <= 1'b0; unk_reg_s <= 1'b0; unk_mpc_last <= 16'd0;
        unk_mpc_n <= 16'd0; unk_reg_n <= 16'd0; unk_reg_last <= 23'd0;
        dbg_unk_reg <= 1'b0; dbg_reg_addr <= 23'd0;
        mpc_last <= 16'd0; r81_last <= 32'd0; sw81_n <= 16'd0;
    end else begin
        dbg_unk_reg <= unk_reg_w;
        if (unk_reg_w) begin
            dbg_reg_addr <= addr; unk_reg_last <= addr;
            unk_reg_s <= 1'b1; unk_reg_n <= unk_reg_n + 16'd1;
        end
        if (dbg_unk_mpc) begin
            unk_mpc_s <= 1'b1; unk_mpc_last <= dbg_mpc; unk_mpc_n <= unk_mpc_n + 16'd1;
        end
        if (rw_eng && rw_rg == 8'h7F) mpc_last <= mpc_d;
        if (s_w4) begin
            r81_last <= wdata;
            if (wdata[30]) sw81_n <= sw81_n + 16'd1;
        end
        if (dbg_clr) begin
            unk_mpc_s <= 1'b0; unk_reg_s <= 1'b0; unk_mpc_n <= 16'd0; unk_reg_n <= 16'd0;
        end
    end
end

// ======================================================================
// Host transaction
// ======================================================================
// what a byte or word write leaves of a register that is not only written by
// the host at that address
always @(posedge clk) begin
    h_lsel <= 2'b11;
    h_live <= 32'd0;
    if (a_tbc) begin
        case (a_rg[2:0])
            3'd1:    h_live[FIFO_AW+1:2] <= f_put[a_fi];
            3'd2:    h_live[FIFO_AW+1:2] <= f_get[a_fi];
            3'd3:    h_live[15:0] <= (a_fi == 2'd1) ? f1_rcnt : f_cnt[a_fi];
            3'd4:    h_live[15:0] <= f_thr[a_fi];
            default: h_lsel <= 2'b00;
        endcase
        if (~a_fset) h_lsel <= 2'b00;
    end else case (a_rg)
        8'h4B:   h_live <= {6'd0, uc_addr, uc_hi};
        8'hFE:   h_live <= uc_q[31:0];
        8'h78:   h_live <= r_dst;
        8'h79:   h_live <= r_src;
        8'h7F:   begin h_live <= {16'd0, r_mpc}; h_lsel <= 2'b01; end
        default: h_lsel <= 2'b00;
    endcase
    if (a_scn & (a_pg > 4'd2)) h_lsel <= 2'b00;
end

reg [31:0] rd_mux;
always @* begin
    rd_mux = 32'd0;
    case (h_cls)
        HC_SCN: begin
            rd_mux = scn_q;
            if (h_dg[0])
                rd_mux = {{8{dgl_q[3]}}, {8{dgl_q[2]}}, {8{dgl_q[1]}}, {8{dgl_q[0]}}};
            else if (h_dg[1])
                rd_mux = ~scn_q;
            else if ((LCSPX != 0) && h_a[15:12] == 4'd3 && h_a[9:2] == 8'h6A)
                rd_mux = {22'd0, rfc[15:6]};
            else if (h_a[15:12] <= 4'd2 && !h_dg[2]) case (h_a[9:2])
                8'h40: rd_mux = {7'd0, LCSPX != 0, 14'd0, st_ready, st_done, 8'd0};
                8'h4B: rd_mux = {6'd0, uc_addr, uc_q[47:32]};
                8'hFE: rd_mux = uc_q[31:0];
                default: ;
            endcase
        end
        HC_TBC: begin
            rd_mux = tbc_q;
            if (h_a[9:2] == 8'h00) rd_mux = csr;
            if (h_a[9:2] == 8'h06) rd_mux = cp_int;
            if (h_a[9:2] == 8'h40) rd_mux = tbc_timing;
            if (h_a[9:2] == 8'h48) rd_mux = {29'd0, h_ltrr};
            if ((h_a[9:8] == 2'd0) && (h_a[7:5] >= 3'd2) && (h_a[7:5] <= 3'd5)) begin
                case (h_a[4:2])
                    3'd0: rd_mux = h_getok ? fq : 32'd0;
                    3'd1: rd_mux = {{(30-FIFO_AW){1'b0}}, f_put[h_a[6:5] ^ 2'b10], 2'b00};
                    3'd2: rd_mux = {{(30-FIFO_AW){1'b0}}, f_get[h_a[6:5] ^ 2'b10], 2'b00};
                    3'd3: rd_mux = {16'd0, (h_a[6:5] == 2'b11) ? f1_rcnt : f_cnt[h_a[6:5] ^ 2'b10]};
                    3'd4: rd_mux = {16'd0, f_thr[h_a[6:5] ^ 2'b10]};
                    default: ;
                endcase
            end
            if (SPX_DEBUG != 0 && h_a[15:8] == 8'hFF && h_a[5]) case (h_a[4:2])   // 0x39B0FF20
                3'd1: rd_mux = {cap_n, h_max};
                3'd2: rd_mux = {cap_wr, cap_why, 3'd0, cap_a, 2'b00};
                3'd3: rd_mux = {cap_mpc, 10'd0, cap_est};
                default: ;
            endcase else
            if (SPX_DEBUG != 0 && h_a[15:8] == 8'hFF) case (h_a[4:2])    // 0x39B0FF00: debug
                3'd0: rd_mux = {30'd0, unk_reg_s, unk_mpc_s};
                3'd1: rd_mux = {16'd0, unk_mpc_last};
                3'd2: rd_mux = {unk_reg_n, unk_mpc_n};
                3'd3: rd_mux = {7'd0, unk_reg_last, 2'b00};
                3'd4: rd_mux = {sw81_n, mpc_last};
                3'd5: rd_mux = r81_last;
                3'd6: rd_mux = {o_drain, 9'd0, e_st, 13'd0, d_st};
                default: rd_mux = {f_cnt[0], 2'd0, f_get[0], 2'd0};
            endcase
        end
        HC_FRAM: rd_mux = fq;
        HC_ROM:  rd_mux = 32'hC000_0202;
        HC_DBG: case (h_a[3:2])
            2'd0: rd_mux = {30'd0, unk_reg_s, unk_mpc_s};
            2'd1: rd_mux = {16'd0, unk_mpc_last};
            2'd2: rd_mux = {unk_reg_n, unk_mpc_n};
            default: rd_mux = {7'd0, unk_reg_last, 2'b00};
        endcase
        default: ;
    endcase
end

reg [2:0] ltrr;
always @(posedge clk) begin
    if (reset) begin
        h_busy <= 1'b0; ack <= 1'b0; rdata <= 32'd0; ltrr <= 3'd0;
        h_cls <= HC_NONE; h_wr <= 1'b0; h_a <= 23'd0; h_be <= 4'd0; h_wd <= 32'd0;
        h_getok <= 1'b0; h_ltrr <= 3'd0; h_dg <= 3'd0;
    end else begin
        ack <= 1'b0;
        if (h_start) begin
            h_busy  <= 1'b1;
            h_cls   <= a_cls;
            h_wr    <= wr;
            h_a     <= addr;
            h_be    <= be;
            h_wd    <= wdata;
            h_getok <= ev_hget;
            h_dg    <= {a_dgb, a_dg & (addr[15:12] == 4'hA), a_dgl};
            h_ltrr  <= ltrr;
            if (!wr && a_tbc && a_rg == 8'h48) ltrr <= (ltrr == 3'd4) ? 3'd0 : ltrr + 3'd1;
        end else if (h_busy) begin
            if (h_cls != HC_FB) begin
                rdata  <= h_wr ? 32'd0 : rd_mux;
                ack    <= 1'b1;
                h_busy <= 1'b0;
            end else if (cpu_done) begin
                rdata  <= cpu_rd & rm_eff;
                ack    <= 1'b1;
                h_busy <= 1'b0;
            end
        end
    end
end
endmodule

`default_nettype wire
