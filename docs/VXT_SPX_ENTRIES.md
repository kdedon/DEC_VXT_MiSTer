# VXT X server SPX microcode entries

Offsets: `X:x` is an address in the X server image (sjk1 payload offset x + 0x41DA00); `K:x` is a file offset in VXT021KT10.SYS (VA = x - 0x200 + 0x80000000). Sections 1-4 are read from the code only; section 5 is from the board.

## 1. Colormap

Reading the code did not find the colormap path. The board later showed it
is SPX microcode: entries 239C, 23FA and 21E2 (section 5).

* No CPU code loads non-zero palette entries. The kernel's only palette writes are the clear in graphics start (K:3C986-3C9A0) and the console hook's save/restore of entries 0-1 (K:580A9, K:581F0). The kernel has no other references to the Bt459 pointers (struct +0x234..0x240, globals K:663D4-663E0 and K:663F0-663FC).
* The X server cannot reach the Bt459. Its user-writable pages (K:FAD-105C) are 0x39000000 (64 KB), 0x39100000, 0x39200000, FIFO RAM 0x39B20000/0x39B28000, the TBC page and 0x200E0000. It references none of the kernel's Bt459 globals. It calls only six kernel routines: K:3B8C4 (graphics start), K:3B9AA (FIFO wait), K:3BAF9 (cursor colours), K:3BB63, K:3BB87, K:3D45C. None of them writes the palette.
* So the palette is loaded by the SPX on the X server's behalf. No entry, register or FIFO format for it has been identified. Candidates, unconfirmed:
  * TBC registers the X server maps but whose purpose is unknown: 0x120 and 0x140. Its TBC pointer table at X:3FA0 is 0, 4, C, 10, 14, 18, 20, 24, 28, 100-11C, 120, 140. It also maps the timing registers.
  * FIFOs 2 and 3. Graphics start enables all four FIFOs (TBC CMD 0x05810421, K:3B989). The X server builds register sets for FIFOs 2 and 3 (X:B594B, X:B59AB) but maps FIFO RAM only for FIFOs 0 and 1.
  * A microcode routine. Its label would be among those listed below.
* No colormap routine was found by name. The DDX's string table only has dummy vectors (`dmy$StoreColors`, X:36CA5).

## 2. Entries

### Label tables (X:4C44-X:525C)

* 77 groups of (label id, MPC) halfword pairs, each group ended by 0000 0000.
* Group 0 (header 308:0000) holds the base labels. Their MPC values point into control store 0x000-0x1FF and 0x3FC-0x3FF, which no software loads: they are the on-chip microcode.
* Group n (n >= 1) holds the labels of overlay n-1 in the overlay list below (the alignment checks out on load addresses).
* Ids 0x300 and above are group headers: 0x308 is the load base, and 0x306/0x307/0x309/0x30A also appear.
* MPC bits 13 and 14 are flags: 0x2xxx is the usual entry, 0x6xxx starts a chain, 0x0xxx and 0x4xxx/0x5xxx are jump targets.
* Examples, in group 1 (overlay 0): X:4E6A is 76:23FA, X:4F96 is 2BD:239C.

### How the X server uses them

* The X server does not call one entry per operation. The descriptor setup at X:B8D6A-X:B98C6 builds two blocks of 0x2C-byte operation descriptors (0xAD4 bytes each, at screen-private +0x14 and +0x10; the second block uses stride 0xA040E040 and 0x100 at +0x24).
* Each descriptor holds a chain of label ids, then STRIDE at +0x1C, COMMAND at +0x20 and 0x130/0x100 at +0x24.
* Almost every chain contains BA:2003 and ends in 63:6010 (or 65, 67, 62).
* The class column below is judged from the COMMAND bits and the overlay. It is a guess: the drawing routines that pick each descriptor have not been traced.
  * COMMAND bit 6: copy family (NetBSD's copy is 0x84884648).
  * Bit 15: trapezoid or polygon fill.
  * 0x44CB/0x4CCB: host stream, through the 0x239C/0x23AB overlays, which are streams (PutImage, GetImage, glyph or tile upload).
* The second block uses the same label chains with labels 68/69/6A/6B added. It is probably the other pixel depth or format (stride 0xA040E040).
* Labels 154-158 and 179-18D are in no group of the major-0 tables. They are probably in the major ≠ 0 tables, which were not parsed.

### Operation descriptors (X:B8DF2, first block, 0x2C bytes each)

| Desc | COMMAND | Class | Label chain (id:MPC; base label, then ovN: = overlay N) |
|---|---|---|---|
| 000 | 848f4660 | copy family | 6:6010 7:20a8 ab:0011 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 02c | 848f4620 | fill | 1:608f 2:2090 ba:2003 4:0027 5:2097/ov0:2023 63:6010 |
| 058 | 848f4628 | fill | 53:ov4:6000 54:ov4:0004 ba:2003 57:ov0:0027 56:ov4:200e 63:6010 |
| 084 | 848f4628 | fill | 58:ov5:6000 59:ov5:0004 ba:2003 5c:ov0:0027 5b:ov5:200f 63:6010 |
| 0b0 | 848f4620 | fill | 27:611a/ov16:639c 28:011e/ov16:03b2 ba:2003 2b:0027/ov16:0027 2a:2129/ov16:23bd 63:6010 |
| 0dc | 848f0420 | fill | 31:6134 33:2137/ov15:23b9 ba:2003 34:213e 35:2023 63:6010 |
| 108 | 848f0420 | fill | 31:6134 33:2137/ov15:23b9 ba:2003 34:213e 35:2023 62:2140/ov0:2142 |
| 134 | 848f0420 | fill | ba:2003 63:6010 |
| 160 | 848f0428 | fill | ba:2003 63:6010 |
| 18c | 848f0428 | fill | ba:2003 63:6010 |
| 1b8 | 848f0420 | fill | ba:2003 67:ov2:600a |
| 1e4 | 848f8620 | trapezoid fill | 16:608f 17:2090 ba:2003 19:0027 1a:2023 63:6010 |
| 210 | 848f8620 | trapezoid fill | 2c:611a/ov16:639c 2d:ov16:239f ba:2003 30:ov16:03af 2f:ov16:23a6 63:6010 |
| 23c | 848f8610 | trapezoid fill | 14f:ov14:639c 150:ov14:239d ba:2003 153:ov14:03a6 152:ov14:23a4 63:6010 |
| 268 | 848f4640 | copy family | 6:6010 7:20a8 ab:0011 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 294 | 848f4640 | copy family | 6:6010 7:20a8 af:2014 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 2c0 | 848f4660 | copy family | 6:6010 7:20a8 ad:2012 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 2ec | 848f4660 | copy family | 6:6010 7:20a8 ab:0011 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 318 | 848f4660 | copy family | 6:6010 7:20a8 af:2014 a:2022 9:20ae/ov0:20ad c:00b6/ov0:03f6 ba:2003 b:0027 d:20af 63:6010 |
| 344 | 848f46e0 | copy family | e:ov8:639c f:ov8:239e ab:0011 12:ov8:2023 11:ov8:23ad 14:ov8:23ce ba:2003 13:ov8:03c0 15:ov8:23ad 63:6010 |
| 370 | 848f4620 | fill | 37:21b0 38:ov7:03b7 ba:2003 3b:01d0 3a:21cb 65:61b6/ov0:6010 |
| 39c | 848f4620 | fill | 3c:21b0/ov7:21b0 3d:ov7:03c7 ba:2003 40:01d0/ov7:01d0 3f:21cb/ov7:21cb 65:61b6/ov0:6010 |
| 3c8 | 44cb4410 | stream (host transfer) | 189:? 18a:? ba:2003 18d:? 18c:? 63:6010 |
| 3f4 | 4ccb4450 | stream (host transfer) | 2bd:ov0:239c ba:2003 63:6010 |
| 420 | 4ccb4450 | stream (host transfer) | 179:? 17a:? 2bd:ov0:239c 17d:? 17c:? 17f:? ba:2003 17e:? 180:? 63:6010 |
| 44c | 4ccb4450 | stream (host transfer) | 181:? 182:? 2bd:ov0:239c 185:? 184:? 187:? ba:2003 186:? 188:? 63:6010 |
| 478 | 4ccb8650 | stream (host transfer) | 2bb:ov0:23ab ba:2003 63:6010 |
| 4a4 | 4ccb8650 | stream (host transfer) | 2bd:ov0:239c ba:2003 63:6010 |
| 4d0 | 844b8610 | trapezoid fill | 154:? 155:? ba:2003 158:? 157:? 63:6010 |
| 4fc | 844b8610 | trapezoid fill | ba:2003 63:6010 |
| 528 | 00000000 | fill | ba:2003 63:6010 |

### Microcode overlays, major 0 (X:525C-X:6D34)

| X: | MPC | Words | Control store | Labels (id:MPC) |
|---|---|---|---|---|
| 0525C | 23c0 | 64 | 3c0-3ff | 306:039c 307:03f5 308:039c 309:03c0 30a:0008 76:23fa 5:2023 9:20ad c:03f6 65:6010 a1:03c0 13d:43ad 7e:2010 7f:216c 62:2142 107:2000 10a:2003 113:200c 116:200f ae:2012 b0:2014 b2:2020 ac:0011 2bd:239c 2c1:23a5 2c4:23a5 2bb:23ab 2bc:23fc 57:0027 5c:0027 61:0027 |
| 05460 | 6010 | 23 | 39c-3b2 | 308:039c 85:239c 86:23a5 87:23ac |
| 0551C | 6010 | 12 | 000-00b | 21:6000 22:2001 23:2003 67:600a |
| 05580 | 6010 | 7 | 000-006 | 1b:6000 1c:2001 |
| 055BC | 6010 | 16 | 000-00f | 53:6000 54:0004 56:200e |
| 05640 | 6010 | 17 | 000-010 | 58:6000 59:0004 5b:200f |
| 056CC | 6010 | 18 | 000-011 | 5d:6000 5e:0004 60:2010 |
| 05760 | 6010 | 63 | 39c-3da | 308:039c 38:03b7 3d:03c7 3c:21b0 3f:21cb 40:01d0 13b:439c 13c:43ac |
| 0595C | 6010 | 55 | 39c-3d2 | 308:039c e:639c f:239e 10:239f 11:23ad 12:2023 13:03c0 14:23ce 15:23ad b2:2020 |
| 05B18 | 6010 | 50 | 39c-3cd | 8a:239c |
| 05CAC | 6010 | 53 | 39c-3d0 | 308:039c 88:239c |
| 05E58 | 6010 | 27 | 39c-3b6 | 308:039c 41:639c 42:03b3 2f7:23a7 |
| 05F34 | 6010 | 28 | 39c-3b7 | 308:039c 44:639c 45:03b3 2f7:23a7 |
| 06018 | 6010 | 29 | 39c-3b8 | 308:039c 47:639c 48:03b3 2f7:23a7 |
| 06104 | 6010 | 24 | 39c-3b3 | 308:039c 14f:639c 150:239d 151:239e 152:23a4 153:03a6 |
| 061C8 | 6010 | 43 | 39c-3c6 | 308:039c 33:23b9 7b:03ac b3:239c b5:239f b4:23a3 b6:23a6 80:2024 |
| 06324 | 6010 | 40 | 39c-3c3 | 27:639c 28:03b2 29:03b3 2c:639c 2d:239f 2e:23a0 2a:23bd 2f:23a6 30:03af 2b:0027 |
| 06468 | 6010 | 34 | 39c-3bd | 77:239c |
| 0657C | 6010 | 4 | 000-003 | c7:2000 |
| 065A0 | 6010 | 4 | 000-003 | c8:2000 |
| 065C4 | 6010 | 4 | 000-003 | c9:2000 |
| 065E8 | 6010 | 4 | 000-003 | cb:2000 |
| 0660C | 6010 | 4 | 000-003 | cc:2000 |
| 06630 | 6010 | 4 | 000-003 | cd:2000 |
| 06654 | 6010 | 4 | 000-003 | ce:2000 |
| 06678 | 6010 | 4 | 000-003 | cf:2000 |
| 0669C | 6010 | 4 | 000-003 | d0:2000 |
| 066C0 | 6010 | 4 | 000-003 | d1:2000 |
| 066E4 | 6010 | 4 | 000-003 | d2:2000 |
| 06708 | 6010 | 4 | 000-003 | d3:2000 |
| 0672C | 6010 | 4 | 000-003 | d4:2000 |
| 06750 | 6010 | 4 | 000-003 | d5:2000 |
| 06774 | 6010 | 4 | 000-003 | d6:2000 |
| 06798 | 6010 | 2 | 000-001 | 108:2000 |
| 067AC | 6010 | 2 | 000-001 | 109:2000 |
| 067C0 | 6010 | 2 | 000-001 | 10b:2000 |
| 067D4 | 6010 | 2 | 000-001 | 10c:2000 |
| 067E8 | 6010 | 2 | 000-001 | 10d:2000 |
| 067FC | 6010 | 2 | 000-001 | 10e:2000 |
| 06810 | 6010 | 2 | 000-001 | 10f:2000 |
| 06824 | 6010 | 2 | 000-001 | 110:2000 |
| 06838 | 6010 | 2 | 000-001 | 111:2000 |
| 0684C | 6010 | 2 | 000-001 | 112:2000 |
| 06860 | 6010 | 2 | 000-001 | 114:2000 |
| 06874 | 6010 | 2 | 000-001 | 115:2000 |
| 06888 | 6010 | 5 | 000-004 | d7:2000 |
| 068B4 | 6010 | 6 | 000-005 | d8:2000 |
| 068E8 | 6010 | 6 | 000-005 | d9:2000 |
| 0691C | 6010 | 5 | 000-004 | da:2000 |
| 06948 | 6010 | 6 | 000-005 | db:2000 |
| 0697C | 6010 | 6 | 000-005 | dc:2000 |
| 069B0 | 6010 | 6 | 000-005 | dd:2000 |
| 069E4 | 6010 | 6 | 000-005 | de:2000 |
| 06A18 | 6010 | 6 | 000-005 | df:2000 |
| 06A4C | 6010 | 6 | 000-005 | e0:2000 |
| 06A80 | 6010 | 6 | 000-005 | e1:2000 |
| 06AB4 | 6010 | 6 | 000-005 | e2:2000 |
| 06AE8 | 6010 | 5 | 000-004 | e3:2000 |
| 06B14 | 6010 | 6 | 000-005 | e4:2000 |
| 06B48 | 6010 | 6 | 000-005 | e5:2000 |
| 06B7C | 6010 | 5 | 000-004 | e6:2000 |
| 06BA8 | 6010 | 2 | 000-001 | 30a:0008 e7:2000 |
| 06BBC | 6010 | 3 | 000-002 | 30a:0008 e8:2000 |
| 06BD8 | 6010 | 3 | 000-002 | 30a:0008 e9:2000 |
| 06BF4 | 6010 | 3 | 000-002 | 30a:0008 eb:2000 |
| 06C10 | 6010 | 3 | 000-002 | 30a:0008 ec:2000 |
| 06C2C | 6010 | 3 | 000-002 | 30a:0008 ed:2000 |
| 06C48 | 6010 | 3 | 000-002 | 30a:0008 ee:2000 |
| 06C64 | 6010 | 3 | 000-002 | 30a:0008 ef:2000 |
| 06C80 | 6010 | 3 | 000-002 | 30a:0008 f0:2000 |
| 06C9C | 6010 | 3 | 000-002 | 30a:0008 f1:2000 |
| 06CB8 | 6010 | 3 | 000-002 | 30a:0008 f2:2000 |
| 06CD4 | 6010 | 2 | 000-001 | 30a:0008 f3:2000 |
| 06CE8 | 6010 | 3 | 000-002 | 30a:0008 f4:2000 |
| 06D04 | 6010 | 3 | 000-002 | 30a:0008 f5:2000 |
| 06D20 | 6010 | 2 | 000-001 | 30a:0008 f6:2000 |

### Base labels (group at X:4C44, header 308:0000)

308:0000 117:40ff 118:4117 76:2106 14a:40d3 63:6010 ab:0011 ad:2012 af:2014 b7:2000 b8:2001 b9:2002 ba:2003 bb:2004 64:2010 bc:2005 bd:2006 be:2007 bf:2008 c0:2009 c1:200a c2:200b c3:200c c4:200d c5:200e c6:200f b1:2020 1:608f 2:2090 3:2091 4:0027 5:2097 1b:6010 1c:2098 1d:2099 16:608f 17:2090 18:2091 19:0027 1a:2023 1e:6010 1f:20a0 20:20a1 66:60bf 6:6010 7:20a8 8:20a9 9:20ae b:0027 c:00b6 a:2022 d:20af 39:01c1 37:21b0 3a:21cb 3b:01d0 65:61b6 ea:21d1 fa:21d3 3c:21b0 3e:01d6 3f:21cb 40:01d0 6c:0050 6d:0050 6f:0050 70:0051 71:0051 73:0051 68:0050 69:0051 6a:005f 6b:0060 74:21a3 75:21a8 144:516e 146:5178 148:5191 147:53fe 149:53ff 145:5178 a0:21e2 119:5028 11a:502e 11b:5031 11c:5034 11d:5039 11e:503c 11f:503f 120:53fc 121:53fd 122:41e9 128:40c2 12a:40c7 12b:40cc 12d:40c0 12e:40c4 130:40c9 132:40ce 84:214d 85:2153 79:2147 7a:2147 13b:415a 7d:216c 27:611a 28:011e 29:011f 2c:611a 2a:2129 2b:0027 32:2139 33:2137 31:6134 34:213e 35:2023 62:2140 ca:2130 14b:5044 14c:5048 14d:504a 14e:504e a2:2017 a3:2018 a4:2019 a5:201a a6:201d a7:201e a8:201f a9:201b aa:201c

### What a visible desktop needs

* Root window: a tiled fill for the weave (most likely the fill descriptors that use the small 0x000-0x011 overlays, 058/084) and a solid fill (134).
* Terminal Manager window:
  * solid fills (134/160);
  * borders, as fills or vectors;
  * text: glyphs copied or stippled from the offscreen font cache (copy family 000/268-318/344), after the glyphs are uploaded by a host stream (3F4/420/478/4A4).
* About 8-10 descriptors in all, in 4 classes (fill, tiled fill, copy/stipple, stream), plus the colormap load.
* Without the colormap every pixel stays black, whatever is drawn.

## 3. Microcode upload format

* An overlay is a halfword header (MPC, n), with n odd. (n-1)/2 longword pairs follow: UCODE_HI = control-store address << 16 | microword bits 47:32, written to scanproc 0x12C; UCODE_LO = bits 31:0, written to 0x3F8. The control store is 1024 x 48 bits.
* There is no terminator: the next header follows the last pair. (The kernel's copy at K:3CEEC ends with an FFFFFFFF pair.)
* The major-0 set at X:525C-X:6D34 has 76 overlays and 821 microwords:
  * one 64-word patch at 0x3C0-0x3FF (also loaded by the kernel);
  * 12 large routines of 23-63 words, all loaded at 0x39C, one at a time;
  * 63 small blocks of 2-18 words at 0x000-0x011.
* A second set for major ≠ 0 follows; it was not parsed.
* Running this microcode directly is not practical. Every chain uses base labels in the on-chip ROM (BA:2003, 63:6010, 1:608F, ...), and overlay tails jump into it (0x3FE/0x3FF hold jumps to 0x516E/0x5191, labels 144/148). That ROM has never been dumped, and the 48-bit microword format is unknown.

## 4. How the X server issues an operation (X:B8128, X:B88F8)

Read from code. Not yet confirmed by a trace.

* **Register pointers.** `priv+0x1C` points to the register pointer array built from the table at X:3C5C. Entry i is VA 0x39000000 + table[i], with entries 0xC9-0xCF in the 0x39100000 page.
* **Loading a descriptor (X:B8128).** Arguments are the descriptor index and the ALU entry. ALU entry = label 0xB7+alu or 0x107+alu, i.e. MPC 0x2000+alu (X:B8800, X:B8844). It:
  1. realizes the overlays the descriptor needs (X:BE670);
  2. writes the chain registers (X:B88F8), where MPC(l) is label l's MPC from the label table:
     * 0x39001268 ← {MPC(+0xA), MPC(+8)};
     * 0x3900226C ← {MPC(+0xE), MPC(+0xC)};
     * 0x39002270 ← {MPC(+0x12), ALU entry};
     * 0x39002274 ← {MPC(+0x16), MPC(+0x14)};
     * 0x39002278 ← {MPC(+0x1A), MPC(+0x18)};
     * 0x3900227C ← STRIDE (+0x1C);
     * 0x390023CC ← {(+0x24)-4, (+0x24)-4};
  3. writes COMMAND (+0x20) & mask to 0x390011EC;
  4. flushes the GC's pending (pointer, value) register list.
* **Starting the operation.** The caller then writes MPC 0x390011FC ← MPC(slot 0 label) and 0x3900D7A4 ← MPC(slot 1 label) (X:C5786, X:C579B). After that it streams per-item data to wide-decode registers.
* **Solid spans (X:C56F8, vector +0x30).** The descriptor index is GC priv+0x58: 1 by default, 3 for width 1280, 2 for width 1024 (X:B6869-B68CD). Width 1280 uses descriptor 3: MPC 0x6000 (label 58, overlay 5), D7A4 = 0x0004, 0x274 = {0x6010, 0x200F}. Each span is two writes:
  * 0x3900D330 ← {y, x};
  * 0x3900D324 ← {1, w}.
* **Image data (X:C3F6C, vector +0x74).** The descriptor index is GC priv+0x3E (7/8/9), with data longwords written to 0x3900D338.
* **Fill-style source label.** ValidateGC (X:B63F9 case table) sets GC priv+0x3C to AB (FillTiled, 0x0011), AD (FillStippled, 0x2012) or AF (FillOpaqueStippled, 0x2014); FillSolid leaves it. SCN_SMALL_TILE_SETUP (X:B8634) picks the same labels from the fill style (X:B870C). The same labels appear in DESTLOOP in NetBSD's fill/copy (0x20102003, 0x00112003).
* **Other screen vectors** (table built at X:B49CC):
  * +0x30 solid spans C56F8;
  * +0x34/3C/44 C59D0;
  * +0x38/40/48 C58A8 (descriptor 4, X:B8634);
  * +0xB8 C5060, +0xBC C5144;
  * +0xC0/C8/D0 C52AC;
  * +0xC4/CC/D4 C537C (tiled fill, large tile; X:36268 "scn_FillTiledRects_Large").
* **Open questions:**
  * destination base and pitch (DSTPIX); the descriptor's STRIDE 0xA010E010 and +0x24 = 0x130 are not pixel pitches;
  * how the foreground, plane mask and ALU reach the microcode (the GC register list);
  * which of these vectors the root window, window backgrounds and text actually use.

## 5. Entries seen on the board

The X server builds a 0x329-entry {MPC, descriptor} table at screen init
(X:B5E08, loader X:B70C0) from a blob at file offset 0x43D4; the VXT uses
variant A (records 0x43D8, {index, MPC} pairs 0x4C44, overlay microcode
0x5258).

| MPC  | Use | Engine |
|------|-----|--------|
| 608F | solid fill | yes |
| 6010 | copy family (secondary 20A8/20AE/2022/00B6/20AF at 0x7A4) | yes |
| 639C | tile/pattern fill (with 03B2) | yes |
| 2147 | pattern load | yes |
| 21B0 | text; glyph words at 0xCE70, glyph base at 0xCEB0 | yes |
| 03C7 | text chunk continue (X:C3314, X:C3604): rewrites base DSTPIX (page D 0x7B8), r9A, DSTMASK; x stays internal | completes |
| 214D | read into FIFO 1; the host drains FIFO 1 while it runs (X:BD81C) | yes |
| 239C | upload / colormap store | yes |
| 23FA | store one longword (CMAP_A address, CMAP_D value) off screen (X:BD488) | completes |
| 21E2 | colormap store wait, probably for vertical blank (X:B5AA4) | completes |

Other text entries in the table (21CB, 01D0, 01C1, 01D6, 03B7) and about
40 unidentified ones have not been seen yet.
