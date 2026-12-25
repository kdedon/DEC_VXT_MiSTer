# SPX engine decisions

Choices made in the SPX engine and its bus interface, why, and the evidence.
Newest first.

## CSR <11> stays set until the stream ends

- **What:** CSR (TBC +004) <11>, stream running, is cleared only when the
  stream ends or is given up, or a FIFO reset finds no stream. A CMD write
  without <31:30> leaves it as it is.
- **Why:** the VXT kernel's SPX driver writes CMD = 00020842, loads the
  Bt459, then tests CSR <11> and reads scanproc +100 only when it is clear.
  A CMD write cleared the bit, so the test always found it clear and the
  read came during streams too.

## Register behaviour from the LCSPX self-test

- **What:** four changes that apply to both boards:
  * 0x316C <17:16> / <25:24> enable the CPU write / read plane masks
    (0x3170 / 0x3174); with both clear, all planes. Reset clears them.
  * COMMAND <18> on the fill and copy entries (0x2019, 0x201A and aliases)
    masks the destination operand with SRCMASK. X operations and vectors
    are unchanged.
  * TBC +00C resets every FIFO whose bit is written as one, not only the
    lowest.
  * Byte and word writes to scanproc and TBC registers merge with the
    stored value (the write starts one clock later to read it); bits that
    act when written (FIFO reset, CMD, status clears) take only the lanes
    written.
- **Why:** the VAXstation 4000 LCSPX option ROM self-test (subtests 7, 11,
  14, 20) and a random comparison with the LCSPX model failed without them.
  VXT software: the kernel writes 0x316C = 0x0E0E0000 before the masks, the
  X server's descriptors set <18> with <17>, where the result is the same,
  and the kernel and X server write 0x1F and 3 to +00C.

## CPU waits for all three ROMs

- **What:** the CPU leaves reset only after the boot, SPX and keyboard
  ROMs have all been loaded (the SPX ROM not in the mono-only build).
  Loading the boot ROM from the OSD or an MGL mounts a save image as the
  NVR, created from the ROM defaults if missing.
- **Why:** an MGL sends its files a second apart. The SPX ROM download
  restarted a ROM that had already started, and its first MOP load then
  died with a double error; the retry worked, or with a blank NVR it
  stopped at `?20 >>>`. With the SPX ROM sent first the load worked on the
  first try.

## CPU reads of SPX registers take 1 us

- **What:** CPU reads of the scanproc and TBC registers wait 44 extra
  clocks, about 1 us each (`SPX_RD_WS` in vxt_io). Writes stay posted.
- **Why:** the ROM console scroll (SPX R:A9C) copies the screen up a row,
  then polls TBC+0x18 at most 0x1FFFE times. At the 20 MHz pace the copy
  takes about 100 ms, so a real poll must take at least 0.7 us. Ours took
  0.12 us, the ROM gave up, and the console wrapped to the top instead of
  scrolling. Software that waits by counting polls now waits as long as on
  the real terminal.

## Overlay loads draw nothing

- **What:** a 0x39200004 stream started under MPC 0x0391 is drained with
  a zero plane mask, so no pixels change.
- **Why:** the X server (X:BD359) sends a control store overlay this way:
  a packet header 0x008123C0, then 64 microword pairs. The engine wrote
  those 516 bytes as pixels at the last DSTPIX, a row of junk on screen.

## Solid fills also start from the corner pair

- **What:** a 0x608F fill starts on a page E 0x310 write = {y2, x2} as
  well as on 0x324; the box is 0x330 to 0x310, end exclusive.
- **Why:** window background and border paint (X:C61C0, and VXT EX's
  0x87B80) start each box this way. The engine took 0x310 only for copies
  and patterns, so these fills were dropped: VXT EX showed no window
  borders, unpainted window backgrounds, and text redrawn over stale text.

## Y above row 0: signed, clipped

- **What:** y in DSTPIX + y * STRIDE (X ops, uploads, glyphs, trapezoids)
  is signed, and a glyph is skipped only when XS <= YS as signed values.
  A fill or glyph that starts above row 0 is clipped to the clip box like
  any other part outside it.
- **Why:** X coordinates are signed 16-bit. The unsigned multiply put a
  fill at y = -2 on a pitch-100 pixmap 2^16 * 100 bytes too far, and the
  unsigned XS <= YS test dropped any text whose top was above row 0. The
  multiplier stays unsigned (no new DSP block); when y is negative the
  base is reduced by STRIDE<7:0> << 16, beside the multiply.
- **Evidence:** sim/vxt/spxneg: the fill at y = -2 drew 40 wrong pixels
  and 8 beats outside the pixmap before, none after; a 9-pixel glyph over
  rows -2 .. 17 drew nothing before, rows 0 .. 17 after.

## Fewer DSP blocks

- **What:** the engine's eight multipliers are now three. DSTPIX + y *
  STRIDE for X ops, uploads, glyphs and trapezoids (three multipliers
  before) is one, its operands chosen by the branch that uses the result.
  Line setup and the drain length (w * h) share one; they are used in
  different states (E_L2, E_LATCH). The two 4-bit multiplies of the 16 x 16
  masked fill and the pacing debit (pixels * 1250) are shift-and-add in
  logic. `vxt_ddr_arb` picks the address with a mux instead of a variable
  part-select, which synthesis made a 9 x 9 multiplier (two instances).
  All stay combinational: no value is a clock later.
- **Why:** the framework's scaler (ascal, 23 DSPs) missed timing on
  pll_hdmi by 0.1-0.2 ns when other DSPs crowded its columns; the engine's
  DSPs sat in the same columns.
- **Evidence:** Quartus synthesis: 59 DSP blocks before, 52 after (engine
  8 to 3, arbiters 2 to 0); ALUTs: engine 8691 to 8714, arbiters 575 to
  371, whole design 59263 to 59137. A random test of the old and new
  expressions: 2 million cases, all equal. The spx, spxio, spxvid and
  spxmem bench outputs are unchanged.

## CPU writes to the scanproc and FIFO RAM are posted

- **What:** `vxt_io` answers a CPU write to the scanproc registers
  (0x39000000-0x39AFFFFF) or FIFO RAM (0x39B20000) one clock after taking
  it into a one-entry buffer, and the buffer then goes to the SPX as a
  normal reference, held by `x_hold`, `u_hold` and `r_hold` as before. The
  next SPX write waits for the buffer, so the engine still holds the CPU,
  one write later. Every other reference except to RAM (SPX reads, TBC
  registers, the frame buffer window, Bt459, QSC, SGEC, ROM) waits until
  the buffer has drained, so writes land in order and before any later
  read. TBC registers, where the interrupt status and mask live, are not
  posted. SPX references cannot fail, so a posted write has no error to
  report. A posted write is released after 2^14 held clocks instead of
  2^15, so a reference waiting behind it stays under the CPU's 2^16-clock
  bus timeout.
- **Why:** the X server's PolyFillRect loop (X:C522C-C5259) writes
  0x3900D330 = {y, x} and 0x3900E324 = {h, w} per box. The 0x330 write
  waited for the previous box's fill (about 50 clocks per reference on
  the board); posted, the CPU runs the next instruction during the fill.
- **Evidence:** spxvid bench, 96 10 x 10 fills with 20 clocks of CPU work
  per write: 137 clocks per box before, 114 after, the same as with no CPU
  work (the engine's own time). With reads of the position, a pixel in
  the box and the status mixed in: all reads correct, all pixels right.
  Board profile before the change (x11perf 10x10): the loop was 18.6% of
  busy samples, SPX I/O wait 12% of running clocks.

## Clip list of 512 boxes, searched by y

- **What:** the clip list store (0x400C) holds 512 boxes, read 127 at a time
  through the line buffer until the terminator (x1 = 0x7FFF), 512 boxes or
  1024 entries read. Boxes past 512 are dropped, so rows below the 512th box
  are not drawn. A row or a pixel at y starts at the first box with y2 > y,
  found by binary search, and stops at the first box with y1 > y. The load
  records whether y1 and y2 never decrease along the list; when one does,
  the search starts at box 0 or the walk runs to the end, so any list still
  draws correctly, only slower. The store costs 6 M10K (3 before).
- **Why:** the store held 64 boxes. X clip lists are regions, two boxes per
  row band for xeyes, so a 300x300 xeyes window lost all but its top 32
  bands. Walking every box per row would cost ~3 clocks per box per row,
  ~270k clocks for a 300x300 fill through 300 boxes, past the 2^15-clock
  hold cap. X regions are y-x banded, so y1 and y2 never decrease.
- **Evidence:** board, build 016d578: xeyes at 300x300 drew only the top ~37
  rows of its eyes; oclock and xlogo -shape (few boxes) drew correctly. The
  spxvid bench fills a 300x300 window through a 300-box two-eye list and
  draws five lines through it. Before: 64 of 300 rows filled, 51312 wrong
  pixels, fill 60552 clocks. After: all rows, 0 wrong pixels, fill 20479
  clocks, list load 2405 clocks, lines 925-7689 clocks (36-39k before).

## FIFO 1 count reads as bytes queued during a read

- **What:** from a 0x214D read trigger (0x39200004 bit 31) until the read
  has ended and FIFO 1 is empty, the FIFO 1 count register (0x39B0006C)
  returns the bytes queued (`f1_rcnt`), not the space free.
- **Why:** GetImage (X:BD7E0-BD8D5) drains FIFO 1 in chunks of up to 1 KB:
  it waits at X:BD81C for the count to reach the chunk, checks it again at
  X:BD850 ("insufficent data for fifo unload"), copies the chunk from
  FIFO 1 RAM at the get offset and writes get. With the free count the
  wait passed at once and the server read ahead of the engine. A depth-1
  pixmap is read at one byte per pixel and packed bit by bit on the host,
  so the engine outran it; once the engine was more than 15 KB ahead the
  free count stayed under 1 KB, the server spun at X:BD81C and the engine
  stopped with FIFO 1 full (E_SRP, `r_hold` set). That needs over 16 KB of
  pixels, so packed data over 2 KB; the width does not matter. Depth-8
  copies keep up, so they did not hang.
- **Evidence:** board, build 0c0c542: depth-1 GetImage up to 128x128 and
  256x64 (16 KB) worked, 200x100 and 200x150 hung the server. The spxvid
  bench drains FIFO 1 as the server does. Before the change 200x100 and
  256x72 hang with a slow host, and 128x128 completes with every longword
  read too early; after it 200x100, 128x128, 256x72 and 200x150 complete
  with the right data.

## TBC reads answered during X operations

- **What:** while an X operation runs, TBC reads (status polls such as
  0x39B00018) are answered at once. Writes, scanproc and framebuffer
  references stay held.
- **Why:** the X server polls the TBC status while it waits for an
  operation. A zero-width line through a clip list (0x639C, 0x7A4 = 0x0050)
  draws every row once per clip box and can run for several ms, so the held
  poll outlasted the CPU bus timeout. A read has no side effects, so
  answering it mid-operation is safe; everything that could change or
  observe the drawing still waits.
- **Evidence:** board, 2026-12-05, SPX_DEBUG build 35337dd with the cap off.
  The crash's capture read: a read of 0x39B00018, held by `x_hold`, MPC
  0x639C, engine in E_WR (drawing, not stuck). The spxvid bench now reads
  the status during a full-screen fill: 2 clocks, against 32770 before.

## CPU references held during operations, capped at 2^15 clocks

- **What:** while an X operation, upload or FIFO 1 read runs, CPU references
  to the SPX wait (`x_hold`, `u_hold`, `r_hold`). A held reference is
  released after 2^15 clocks (`h_wait`), whatever the engine is doing.
- **Why:** the hold keeps register writes from landing in the middle of an
  operation. The CPU raises a machine check when a reference goes unanswered
  for 2^16 clocks (`rtl/cpu.v`), which the VXT kernel reports as
  `Exception 3 ... VA 80 PC 8150e21c` and halts. That crash showed on about
  one cold boot in six at 20 MHz. The cap is a guard that keeps every hold
  below the timeout; the cause was the held status poll above.
- **Evidence:** board, 2026-12-05. Build 7df55ff crashed on the first cold
  boot of a run. 5810066 (with the cap) did 7 of 7 cold boots and passes all
  SPX tests.

## Large-glyph text: overlapping band rectangles drawn as sent

- **What:** for glyphs over 32 pixels (X:C6BF0) the X server draws 16-row
  bands. When the glyph top is not on the 16-row grid, the first rectangle
  of a band runs past the band's end (X:C6EFF-C7085), so the next band draws
  those rows again. The engine draws every rectangle as sent; with GXxor the
  overlapping rows are drawn twice.
- **Why:** the overlap comes from the server's loop, not the engine.
  Clipping is set once to the glyph box, and the LCSPX model clips per pixel
  with clipped rows still counting toward the height
  (`vax_lcspx.c`), so hardware would draw the same.
- **Would change if:** a capture from a real unit shows otherwise.

## ImageText background only inside the font box

- **What:** the ImageText background (X:C3688) is confined to the font's
  ascent/descent box (c13498e, 1fb2b3a).
- **Why:** real VXT 2000 screenshots show the title text leaving the title
  bar's bevel line untouched; filling the full glyph box overwrote it.

## SRCMASK and DSTMASK gated by COMMAND bits 17 and 24

- **What:** ROM drawing entries apply each mask only when its command bit is
  set (151a18c).
- **Why:** this is how the LCSPX model reads the option ROM's self-test
  (subtests 20-23). Applying a mask left over from the X server made later
  ROM copies (console text) draw nothing.

## Separate clip pair for ROM entries

- **What:** ROM entries clip with 0x21C0/0x21C4; X server operations use
  0x23C0/0x23C4 (0865fdb).
- **Why:** the LCSPX model and the option ROM use 0x21C0/0x21C4 (CLIPMAX
  exclusive); the X server writes only 0x23C0/0x23C4, so sharing one pair
  let either side clip the other's drawing.

## Held operations run unpaced

- **What:** operations that hold the CPU run at full engine speed; the SPX
  speed setting paces only operations the CPU does not wait on.
- **Why:** paced at the 20 MHz fill rate, a full-screen fill held the CPU
  for about 90 ms and crashed the X server. Unpaced it takes a few ms.

## Dashes over 32 pixels: far end pixel left undrawn

- **What:** not an engine change. For a dash pattern longer than 32 the X
  server draws width-1 wide dashes as spans over [min, max), so the far end
  pixel of a line is not drawn. `xexercise.py` now expects this.

## Scan-out reads a line per request, 64 bits per ack

- **What:** colour scan-out takes two longwords per fetch ack and reads a
  whole line as back-to-back DDRAM bursts; the line buffer is split into
  even and odd longwords (6f96c52).
- **Why:** at the real 1280x1024 pixel clock (130.8 MHz, direct video) a
  line lasts 648
  system clocks; fetching 32 bits per ack in 64-longword bursts took up to
  1011 of them under engine load, so lines came out stale. Now the worst
  is 419, and engine copies got faster too.

## FIFO empty status bits off

- **What:** cp_int_status bits 11, 15, 19 and 23 are no longer set at each
  frame tick when a FIFO is empty (`FIFO_EMPTY_BITS` 0 in vxt_io).
- **Why:** the kernel clears the mask, clears status 0x00FFFF1F and waits
  for those bits to read clear, then sets the mask to 0x00888810
  (K:3B6E3, 3C86E). Its interrupt handler counts bits 0x00888800 in a
  device error word (K:3CBCC), so the bits counted false errors every frame.
  Nothing waits for them to be set.
