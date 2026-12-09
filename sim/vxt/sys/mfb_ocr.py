#!/usr/bin/env python3
"""Read the ROM console text back from a scan-out PPM (tb_vxt +scan) of the
mono graphics console, using the V1.5 ROM font (16-bit glyph rows, bit 0
leftmost, 21-word slots, 16x22 cells from the top left of the active area).
Prints each text line with its cell's top y; exits 1 if a non-blank cell
matches no glyph or an expected string is missing.

  mfb_ocr.py <rom.bin> <scan.ppm> [expected text ...]
"""
import struct
import sys

FONT_V = 0x151EE          # glyph 'V'
SLOT, PITCH, GROWS = 42, 22, 19  # glyph slot bytes, line pitch, rows drawn


def load_ppm(fn):
    d = open(fn, 'rb').read()
    parts = d.split(b'\n', 3)
    w, h = map(int, parts[1].split())
    px = parts[3]
    return w, h, [[px[(y * w + x) * 3] != 0 for x in range(w)] for y in range(h)]


def cell(img, x, y, n):
    return tuple(sum(img[y + k][x + i] << i for i in range(16)) if y + k < len(img) else 0
                 for k in range(n))


def main():
    rom = open(sys.argv[1], 'rb').read()
    w, h, img = load_ppm(sys.argv[2])
    font = {}
    for c in range(0x21, 0x7F):
        a = FONT_V + (c - ord('V')) * SLOT
        rows = tuple(struct.unpack_from('<H', rom, a + 2 * k)[0] for k in range(GROWS))
        font.setdefault(rows, chr(c))
    first = next((y for y in range(h) if any(img[y])), None)
    if first is None:
        print('blank screen')
        sys.exit(1)
    # the cell grid: 16 x PITCH from the left edge; pick the row phase that
    # reads the most glyphs
    best = None
    for dy in range(PITCH):
        y0 = (first - dy) % PITCH
        hits = sum(cell(img, x, y, GROWS) in font
                   for y in range(y0, h - 10, PITCH) for x in range(0, w - 15, 16))
        if best is None or hits > best[0]:
            best = (hits, y0)
    y0 = best[1]
    lines, bad = [], 0
    for y in range(y0, h - 10, PITCH):
        text = ''
        for x in range(0, w - 15, 16):
            rows = cell(img, x, y, GROWS)
            if not any(rows):
                text += ' '
            elif rows in font:
                text += font[rows]
            elif sorted(rows)[-2:] == [0, 0x0FFF]:
                text += '_'                 # the text cursor
            else:
                text += '?'
                bad += 1
        if text.strip():
            lines.append((y, text.rstrip()))
    print('cell grid 16x%d from y %d, screen %dx%d' % (PITCH, y0, w, h))
    for y, t in lines:
        print('%4d: %s' % (y, t))
    for e in sys.argv[3:]:
        if not any(e in t for _, t in lines):
            print('missing:', e)
            bad += 1
    sys.exit(1 if bad else 0)


main()
