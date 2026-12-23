#!/usr/bin/env python3
"""Exercise one X11 drawing operation per run, standard library only.

Usage:
  python3 xexercise.py HOST:DISP --test NAME [--hold SECONDS] [--step S] [--msb]
  python3 xexercise.py HOST:DISP --test dec_fonts --fontdir DIR [--fontpath E]
  python3 xexercise.py HOST:DISP --test unseen --hold 1
  python3 xexercise.py --list

Each test maps an override-redirect 400x300 window at 600,400 (moved in if
the screen is smaller) with its own background colour, waits for the first
Expose, draws, round-trips with GetInputFocus and holds for --hold seconds
(default 20) so the picture can be screenshotted and the engine write log
captured. Every error and event received is printed on one line; a
successful run ends with "OK <test>" and exit status 0. The client speaks the
raw protocol over TCP port 6000+DISP with no authorization, so the server
must accept unauthenticated connections. A caption window at the top
left (off with --no-caption) shows the test name and its expect text.
--test takes a comma-separated list; "unseen" runs every engine path test (named after the SPX entry and
X server descriptor it drives) in one connection and ends with a summary.
"""
import argparse
import math
import os
import select
import socket
import struct
import sys
import time

ERRORS = {1: "BadRequest", 2: "BadValue", 3: "BadWindow", 4: "BadPixmap",
          5: "BadAtom", 6: "BadCursor", 7: "BadFont", 8: "BadMatch",
          9: "BadDrawable", 10: "BadAccess", 11: "BadAlloc", 12: "BadColormap",
          13: "BadGContext", 14: "BadIDChoice", 15: "BadName", 16: "BadLength",
          17: "BadImplementation"}
EVENTS = {2: "KeyPress", 3: "KeyRelease", 4: "ButtonPress", 5: "ButtonRelease",
          6: "MotionNotify", 7: "EnterNotify", 8: "LeaveNotify", 9: "FocusIn",
          10: "FocusOut", 12: "Expose", 13: "GraphicsExpose", 14: "NoExpose",
          15: "VisibilityNotify", 17: "DestroyNotify", 18: "UnmapNotify",
          19: "MapNotify", 21: "ReparentNotify", 22: "ConfigureNotify",
          28: "PropertyNotify", 34: "MappingNotify"}
GCBITS = ["function", "plane_mask", "foreground", "background", "line_width",
          "line_style", "cap_style", "join_style", "fill_style", "fill_rule",
          "tile", "stipple", "ts_x", "ts_y", "font", "subwindow_mode",
          "graphics_exposures", "clip_x", "clip_y", "clip_mask",
          "dash_offset", "dashes", "arc_mode"]
ATOM_WM_NAME, ATOM_STRING = 39, 31
WIN_X, WIN_Y, W, H = 600, 400, 400, 300


def pad4(n):
    return (4 - n % 4) % 4


class XError(Exception):
    pass


class X:
    """Raw X11 connection: setup, requests, replies, events, errors."""

    def __init__(self, host, display, msb):
        self.e = ">" if msb else "<"
        self.sock = socket.create_connection((host, 6000 + display), timeout=10)
        self.sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        self.buf = b""
        self.seq = 0
        self.next_id = 0
        self.expected = set()   # request seqs whose errors are tolerated
        self.err_seqs = []      # seqs of every error received
        self.bad = []           # unexpected errors
        self.exposes = 0
        self.setup(b"B" if msb else b"l")

    def pack(self, fmt, *a):
        return struct.pack(self.e + fmt, *a)

    def unpack(self, fmt, data, off=0):
        return struct.unpack_from(self.e + fmt, data, off)

    def recv(self, n, timeout=10.0):
        deadline = time.time() + timeout
        while len(self.buf) < n:
            left = deadline - time.time()
            if left <= 0:
                raise TimeoutError("timed out waiting for server")
            r, _, _ = select.select([self.sock], [], [], left)
            if r:
                chunk = self.sock.recv(65536)
                if not chunk:
                    raise ConnectionError("server closed connection")
                self.buf += chunk
        out, self.buf = self.buf[:n], self.buf[n:]
        return out

    def setup(self, order):
        self.sock.sendall(order + b"\0" + self.pack("HHHHxx", 11, 0, 0, 0))
        hdr = self.recv(8)
        length = self.unpack("H", hdr, 6)[0]
        body = self.recv(length * 4)
        if hdr[0] != 1:
            raise XError("connection refused: %s" % body[:hdr[1] or None]
                         .rstrip(b"\0").decode("latin-1"))
        (self.release, self.id_base, self.id_mask, _, vlen, self.max_req,
         _, nformats, self.image_order, self.bitmap_order, self.scan_unit,
         self.scan_pad, _, _) = self.unpack("IIIIHHBBBBBBBB4x", body, 0)
        off = 32
        self.vendor = body[off:off + vlen].decode("latin-1")
        off += vlen + pad4(vlen)
        self.formats = {}
        for _ in range(nformats):
            d, bpp, pad = self.unpack("BBB5x", body, off)
            self.formats[d] = (bpp, pad)
            off += 8
        (self.root, self.cmap, self.white, self.black, _, self.sw, self.sh,
         _, _, _, _, self.visual, _, _, self.depth, _) = \
            self.unpack("IIIIIHHHHHHIBBBB", body, off)
        self.shift = (self.id_mask & -self.id_mask).bit_length() - 1
        # Images are sent and received in the server's declared byte order.
        self.io = ">" if self.image_order else "<"

    def alloc_id(self):
        rid = self.id_base | ((self.next_id << self.shift) & self.id_mask)
        self.next_id += 1
        return rid

    def req(self, opcode, data1, body):
        body += b"\0" * pad4(len(body))
        self.sock.sendall(self.pack("BBH", opcode, data1, 1 + len(body) // 4)
                          + body)
        self.seq = (self.seq + 1) & 0xFFFF
        return self.seq

    def handle(self, pkt):
        """Print an error or event packet; return the event code (0 = error)."""
        code, seq = pkt[0] & 0x7F, self.unpack("H", pkt, 2)[0]
        if code == 0:
            val, minor, major = self.unpack("IHB", pkt, 4)
            self.err_seqs.append(seq)
            tag = " (expected)" if seq in self.expected else ""
            if not tag:
                self.bad.append(seq)
            print("ERROR %s (%d) seq %d value 0x%x request %d.%d%s"
                  % (ERRORS.get(pkt[1], "?"), pkt[1], seq, val, major, minor,
                     tag))
            return 0
        extra = ""
        if code == 12:
            self.exposes += 1
            extra = " win 0x%x %d,%d %dx%d count %d" % self.unpack(
                "IHHHHH", pkt, 4)
        elif code == 13:
            d, x, y, w, h, minor, cnt, major = self.unpack("IHHHHHHB", pkt, 4)
            extra = " drawable 0x%x %d,%d %dx%d count %d req %d" % (
                d, x, y, w, h, cnt, major)
        elif code == 14:
            extra = " drawable 0x%x req %d" % (self.unpack("I", pkt, 4)[0],
                                               pkt[10])
        elif code == 22:
            extra = " win 0x%x %d,%d %dx%d" % self.unpack("I4xhhHH", pkt, 8)
        print("EVENT %s%s seq %d%s" % (EVENTS.get(code, "event%d" % code),
                                       " (sent)" if pkt[0] & 0x80 else "",
                                       seq, extra))
        return code

    def read_packet(self, timeout):
        pkt = self.recv(32, timeout)
        if pkt[0] == 1:
            pkt += self.recv(self.unpack("I", pkt, 4)[0] * 4)
        return pkt

    def reply(self, seq, timeout=10.0):
        """Read until the reply (or error) for seq; return reply or None."""
        while True:
            pkt = self.read_packet(timeout)
            pseq = self.unpack("H", pkt, 2)[0]
            if pkt[0] == 1:
                if pseq == seq:
                    return pkt
                print("unexpected reply seq %d" % pseq)
            elif self.handle(pkt) == 0 and pseq == seq:
                return None

    def sync(self):
        if self.reply(self.req(43, 0, b"")) is None:
            raise XError("GetInputFocus failed")

    # --- resources -------------------------------------------------------

    def gcvals(self, kv):
        mask, vals = 0, b""
        for i, name in enumerate(GCBITS):
            if name in kv:
                mask |= 1 << i
                vals += self.pack("I", kv[name] & 0xFFFFFFFF)
        return mask, vals

    def create_gc(self, drawable, **kv):
        gc = self.alloc_id()
        mask, vals = self.gcvals(kv)
        self.req(55, 0, self.pack("III", gc, drawable, mask) + vals)
        return gc

    def change_gc(self, gc, **kv):
        mask, vals = self.gcvals(kv)
        self.req(56, 0, self.pack("II", gc, mask) + vals)

    def set_dashes(self, gc, offset, dashes):
        self.req(58, 0, self.pack("IHH", gc, offset, len(dashes))
                 + bytes(dashes))

    def alloc_color(self, r, g, b):
        rep = self.reply(self.req(84, 0, self.pack("IHHHxx", self.cmap, r << 8,
                                                   g << 8, b << 8)))
        if rep is None:
            return self.black
        return self.unpack("I", rep, 16)[0]

    def create_pixmap(self, depth, w, h):
        pid = self.alloc_id()
        self.req(53, depth, self.pack("IIHH", pid, self.root, w, h))
        return pid

    def list_fonts(self, pattern, n):
        p = pattern.encode()
        r = self.reply(self.req(49, 0, self.pack("HH", n, len(p)) + p))
        names, off = [], 32
        for _ in range(self.unpack("H", r, 8)[0] if r else 0):
            ln = r[off]
            names.append(r[off + 1:off + 1 + ln].decode("latin-1"))
            off += 1 + ln
        return names

    def open_font(self, name):
        """OpenFont; return the font id or None (the error is tolerated)."""
        fid = self.alloc_id()
        n = name.encode()
        seq = self.req(45, 0, self.pack("IHxx", fid, len(n)) + n)
        self.expected.add(seq)
        self.sync()
        return None if seq in self.err_seqs else fid

    # --- drawing ---------------------------------------------------------

    def poly(self, op, d, gc, fmt, items, data1=0, pre=b""):
        self.req(op, data1, self.pack("II", d, gc) + pre
                 + b"".join(self.pack(fmt, *it) for it in items))

    def lines(self, d, gc, pts):
        self.poly(65, d, gc, "hh", pts)

    def segments(self, d, gc, segs):
        self.poly(66, d, gc, "hhhh", segs)

    def rects(self, d, gc, rects, fill=False):
        self.poly(70 if fill else 67, d, gc, "hhHH", rects)

    def arcs(self, d, gc, arcs, fill=False):
        self.poly(71 if fill else 68, d, gc, "hhHHhh", arcs)

    def fill_poly(self, d, gc, pts, shape):
        self.poly(69, d, gc, "hh", pts, pre=self.pack("BBxx", shape, 0))

    def copy_area(self, src, dst, gc, sx, sy, dx, dy, w, h):
        self.req(62, 0, self.pack("IIIhhhhHH", src, dst, gc, sx, sy, dx, dy,
                                  w, h))

    def copy_plane(self, src, dst, gc, sx, sy, dx, dy, w, h, plane=1):
        self.req(63, 0, self.pack("IIIhhhhHHI", src, dst, gc, sx, sy, dx, dy,
                                  w, h, plane))

    def clear_area(self, win, x, y, w, h):
        self.req(61, 0, self.pack("IhhHH", win, x, y, w, h))

    def image_text(self, d, gc, x, y, s):
        s = s.encode("latin-1")
        self.req(76, len(s), self.pack("IIhh", d, gc, x, y) + s)

    def poly_text(self, d, gc, x, y, items):
        """items: (delta, text) pairs drawn left to right."""
        data = b"".join(bytes([len(s), delta & 0xFF]) + s.encode("latin-1")
                        for delta, s in items)
        self.req(74, 0, self.pack("IIhh", d, gc, x, y) + data)

    def get_font_path(self):
        r = self.reply(self.req(52, 0, b""))
        paths, off = [], 32
        for _ in range(self.unpack("H", r, 8)[0] if r else 0):
            ln = r[off]
            paths.append(r[off + 1:off + 1 + ln].decode("latin-1"))
            off += 1 + ln
        return paths

    def set_font_path(self, paths):
        """SetFontPath; True unless the server returned an error."""
        data = b"".join(bytes([len(p)]) + p.encode("latin-1") for p in paths)
        seq = self.req(51, 0, self.pack("Hxx", len(paths)) + data)
        self.expected.add(seq)
        self.sync()
        return seq not in self.err_seqs

    def query_font(self, fid):
        """(font ascent, font descent, {code: (lsb, rsb, width, ascent,
        descent)}) for an 8-bit font; nonexistent characters are omitted."""
        r = self.reply(self.req(47, 0, self.pack("I", fid)))
        if r is None:
            return None
        maxb = self.unpack("hhhhh", r, 24)
        minc, maxc = self.unpack("HH", r, 40)
        nprops = self.unpack("H", r, 46)[0]
        asc, desc, n = self.unpack("hhI", r, 52)
        off = 60 + 8 * nprops
        chars = {}
        for code in range(minc, maxc + 1):
            ci = (self.unpack("hhhhh", r, off + 12 * (code - minc))
                  if n else maxb)
            if any(ci):
                chars[code] = ci
        return asc, desc, chars

    def set_clip_rects(self, gc, ox, oy, rects):
        self.req(59, 0, self.pack("Ihh", gc, ox, oy)
                 + b"".join(self.pack("hhHH", *r) for r in rects))

    def poly_text_items(self, d, gc, x, y, items):
        """PolyText8 with (delta, text) items and font ids (font shifts)."""
        data = b""
        for it in items:
            if isinstance(it, int):
                data += b"\xff" + struct.pack(">I", it)
            else:
                data += bytes([len(it[1]), it[0] & 0xFF]) + it[1].encode(
                    "latin-1")
        self.req(74, 0, self.pack("IIhh", d, gc, x, y) + data)

    def put_image(self, fmt, d, gc, w, h, x, y, depth, data):
        self.req(72, fmt, self.pack("IIHHhhBBxx", d, gc, w, h, x, y, 0, depth)
                 + data)

    def get_image(self, d, x, y, w, h, fmt=2, mask=0xFFFFFFFF, timeout=10.0):
        r = self.reply(self.req(73, fmt, self.pack("IhhHHI", d, x, y, w, h,
                                                   mask)), timeout)
        return None if r is None else (r[1], r[32:])

    # --- image formats ---------------------------------------------------

    def zstride(self, depth, w):
        bpp, pad = self.formats[depth]
        return bpp, (w * bpp + pad - 1) // pad * pad // 8

    def encode_z(self, pix, w, h, depth):
        bpp, stride = self.zstride(depth, w)
        if bpp == 1:    # depth-1 ZPixmap uses the bitmap layout
            return self.encode_bitmap([[p & 1 for p in r] for r in pix], w, h)
        fmt = {8: "B", 16: "H", 32: "I"}[bpp]
        out = bytearray()
        for y in range(h):
            row = b"".join(struct.pack(self.io + fmt, pix[y][x])
                           for x in range(w))
            out += row + b"\0" * (stride - len(row))
        return bytes(out)

    def decode_z(self, data, w, h, depth):
        bpp, stride = self.zstride(depth, w)
        if bpp == 1:
            unit = self.scan_unit
            ufmt, usz = {8: ("B", 1), 16: ("H", 2), 32: ("I", 4)}[unit]
            def bit(y, x):
                v = struct.unpack_from(self.io + ufmt, data,
                                       y * stride + x // unit * usz)[0]
                i = x % unit
                return (v >> (unit - 1 - i if self.bitmap_order else i)) & 1
            return [[bit(y, x) for x in range(w)] for y in range(h)]
        fmt, size = {8: ("B", 1), 16: ("H", 2), 32: ("I", 4)}[bpp]
        mask = (1 << depth) - 1
        return [[struct.unpack_from(self.io + fmt, data, y * stride
                                    + x * size)[0] & mask for x in range(w)]
                for y in range(h)]

    def encode_bitmap(self, bits, w, h):
        unit, pad = self.scan_unit, self.scan_pad
        fmt = {8: "B", 16: "H", 32: "I"}[unit]
        out = bytearray()
        for y in range(h):
            for u0 in range(0, (w + pad - 1) // pad * pad, unit):
                v = 0
                for i in range(unit):
                    if u0 + i < w and bits[y][u0 + i]:
                        v |= 1 << (unit - 1 - i if self.bitmap_order else i)
                out += struct.pack(self.io + fmt, v)
        return bytes(out)


# --- tests ----------------------------------------------------------------

TESTS = {}


def test(bg, expect):
    def reg(fn):
        TESTS[fn.__name__[2:]] = (fn, bg, expect)
        return fn
    return reg


def star(cx, cy, r, n, step=1):
    return [(cx + round(r * math.cos(2 * math.pi * k * step / n - math.pi / 2)),
             cy + round(r * math.sin(2 * math.pi * k * step / n - math.pi / 2)))
            for k in range(n)]


@test((255, 255, 255), "top: thin zigzag + 16-ray star; middle: red width-3 "
      "zigzag + blue 8-ray star; bottom: dashed 6/3 thin lines and green "
      "dashed 10/5 width-3 lines")
def t_lines(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    x.lines(w, g, [(10, 10), (60, 60), (110, 10), (160, 60), (210, 10)])
    x.segments(w, g, [(300, 50, px, py) for px, py in star(300, 50, 40, 16)])
    x.change_gc(g, line_width=3, foreground=c["red"])
    x.lines(w, g, [(10, 90), (60, 140), (110, 90), (160, 140), (210, 90)])
    x.change_gc(g, foreground=c["blue"])
    x.segments(w, g, [(300, 135, px, py) for px, py in star(300, 135, 35, 8)])
    x.change_gc(g, line_width=0, line_style=1, foreground=c["black"])
    x.set_dashes(g, 0, [6, 3])
    x.lines(w, g, [(10, 180), (200, 180), (200, 290), (10, 180)])
    x.segments(w, g, [(10, 200, 190, 290), (10, 290, 180, 200)])
    x.change_gc(g, line_width=3, foreground=c["green"])
    x.set_dashes(g, 0, [10, 5])
    x.lines(w, g, [(230, 180), (390, 180), (390, 290), (230, 200)])


@test((200, 255, 200), "thin outlines 60x40, 1x1..3x3, 100x50; red width-3 "
      "outlines; fill row widths 1..33; fills of growing height at odd x; "
      "large blue fill bottom right")
def t_rects(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    x.rects(w, g, [(10, 10, 60, 40), (80, 10, 1, 1), (90, 10, 2, 2),
                   (100, 10, 3, 3), (110, 10, 0, 0), (130, 10, 100, 50)])
    x.change_gc(g, line_width=3, foreground=c["red"])
    x.rects(w, g, [(10, 70, 60, 40), (90, 70, 5, 5), (110, 70, 120, 40)])
    x.change_gc(g, line_width=0)
    px = 10
    for i, wd in enumerate([1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 32, 33]):
        x.change_gc(g, foreground=t.cycle[i % len(t.cycle)])
        x.rects(w, g, [(px, 130, wd, 20)], fill=True)
        px += wd + 3
    x.change_gc(g, foreground=c["black"])
    x.rects(w, g, [(10 + 23 * i + i % 4, 170, 19 + i % 3, 1 + 9 * i)
                   for i in range(10)], fill=True)
    x.change_gc(g, foreground=c["blue"])
    x.rects(w, g, [(250, 170, 140, 120)], fill=True)


@test((255, 230, 200), "four 80x60 patterns (red, yellow corner, black "
      "diagonal, blue bar), each overdrawn by a copy of itself shifted "
      "+7+7 (top left), -7-7 (top right), +7-7 (bottom left), -7+7 "
      "(bottom right)")
def t_copy_overlap(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    blocks = [(60, 45, 7, 7), (260, 45, -7, -7), (60, 195, 7, -7),
              (260, 195, -7, 7)]
    for bx, by, _, _ in blocks:
        x.change_gc(g, foreground=c["red"])
        x.rects(w, g, [(bx, by, 80, 60)], fill=True)
        x.change_gc(g, foreground=c["yellow"])
        x.rects(w, g, [(bx, by, 40, 30)], fill=True)
        x.change_gc(g, foreground=c["black"])
        x.segments(w, g, [(bx, by, bx + 79, by + 59)])
        x.change_gc(g, foreground=c["blue"])
        x.rects(w, g, [(bx + 10, by, 3, 60)], fill=True)
    x.sync()
    for bx, by, dx, dy in blocks:
        x.copy_area(w, w, g, bx, by, bx + dx, by + dy, 80, 60)


@test((230, 230, 255), "text lines 12 px apart scrolled up 20 times; final "
      "screen shows lines 20..44 with the newest at the bottom")
def t_scroll(t):
    x, w, g = t.x, t.win, t.gc
    rows = H // 12
    for i in range(rows):
        x.image_text(w, g, 4, 12 * i + 10, "line %02d  the quick brown fox" % i)
    x.sync()
    for n in range(rows, rows + 20):
        x.copy_area(w, w, g, 0, 12, 0, 0, W, 12 * (rows - 1))
        x.clear_area(w, 0, 12 * (rows - 1), W, H - 12 * (rows - 1))
        x.image_text(w, g, 4, 12 * (rows - 1) + 10,
                     "line %02d  the quick brown fox" % n)
        x.sync()
        time.sleep(t.step)


@test((255, 255, 200), "fixed font: ImageText8 in black/white, white/black, "
      "red/yellow; full ASCII 32..126; PolyText8 with +/- deltas at odd x")
def t_text_fixed(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    x.image_text(w, g, 10, 20, "ImageText8 black on white")
    x.change_gc(g, foreground=c["white"], background=c["black"])
    x.image_text(w, g, 10, 40, "ImageText8 white on black")
    x.change_gc(g, foreground=c["red"], background=c["yellow"])
    x.image_text(w, g, 11, 60, "ImageText8 red on yellow, odd x")
    x.change_gc(g, foreground=c["black"], background=c["white"])
    ascii_ = "".join(chr(i) for i in range(32, 127))
    x.image_text(w, g, 10, 90, ascii_[:48])
    x.image_text(w, g, 10, 105, ascii_[48:])
    x.poly_text(w, g, 10, 140, [(0, "PolyText8 plain")])
    x.change_gc(g, foreground=c["blue"])
    x.poly_text(w, g, 13, 160, [(0, "items"), (10, "+10"), (-4, "-4"),
                                (20, "+20")])
    x.change_gc(g, foreground=c["black"])
    for i in range(8):
        x.poly_text(w, g, 10 + 37 * i + i % 2, 190 + 9 * i, [(0, "x=%d" % i)])


FONT_PATTERNS = [("helvetica-medium-r", 12), ("helvetica-bold-r", 14),
                 ("courier-medium-r", 12), ("courier-bold-o", 14),
                 ("times-medium-i", 14), ("times-medium-i", 24),
                 ("times-bold-r", 18)]


def pick_font(x, family, size):
    """Open a font matching family/size: exact size, else any size of the
    family (a scalable name gets the size filled in); None if none opens."""
    names = (x.list_fonts("-*-%s-*-*-%d-*" % (family, size), 1)
             or x.list_fonts("-*-%s-*" % family, 1))
    if not names:
        return None, "no match"
    name = names[0].replace("--0-0-0-0-", "--%d-0-0-0-" % size)
    fid = x.open_font(name)
    return fid, name if fid else "OpenFont failed: " + name


@test((220, 255, 255), "one row per font (helvetica, courier, times "
      "italic): PolyText8 at left, ImageText8 on yellow at x=200; italic "
      "glyphs may overhang the yellow box")
def t_text_fonts(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    x.change_gc(g, background=c["yellow"])
    y = 30
    for family, size in FONT_PATTERNS:
        fid, what = pick_font(x, family, size)
        print("font %s %d -> %s" % (family, size, what))
        if fid is None:
            continue
        x.change_gc(g, font=fid)
        x.poly_text(w, g, 8, y, [(0, "AfgjQy|fff 0123")])
        x.image_text(w, g, 200, y, "fjWq{} italic?")
        y += 38


@test((180, 180, 180), "16-level gray ramp ZPixmap 64x48 at 20,20 and 63x47 "
      "at 101,21; XYBitmap 8x8 checker with diagonal: black/white at 20,100, "
      "red/yellow 61x45 at 101,101")
def t_putimage(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    grad = t.gradient(64, 48)
    x.put_image(2, w, g, 64, 48, 20, 20, x.depth, x.encode_z(grad, 64, 48,
                                                             x.depth))
    x.put_image(2, w, g, 63, 47, 101, 21, x.depth,
                x.encode_z(grad, 63, 47, x.depth))
    bits = checker(64, 48)
    x.put_image(0, w, g, 64, 48, 20, 100, 1, x.encode_bitmap(bits, 64, 48))
    x.change_gc(g, foreground=c["red"], background=c["yellow"])
    x.put_image(0, w, g, 61, 45, 101, 101, 1, x.encode_bitmap(bits, 61, 45))


def checker(w, h):
    return [[((xx // 8 + yy // 8) & 1) ^ (xx == yy) for xx in range(w)]
            for yy in range(h)]


@test((255, 200, 255), "64x48 rect pattern at 20,20, gray ramp at 120,20, "
      "red/yellow checker at 220,20; each read back with GetImage and "
      "compared")
def t_getimage(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    rects = [(0, 0, 64, 48, c["white"]), (0, 0, 32, 48, c["red"]),
             (32, 0, 32, 48, c["blue"]), (0, 20, 64, 8, c["yellow"]),
             (33, 0, 1, 48, c["black"]), (5, 5, 3, 3, c["green"])]
    exp1 = [[0] * 64 for _ in range(48)]
    for rx, ry, rw, rh, p in rects:
        x.change_gc(g, foreground=p)
        x.rects(w, g, [(20 + rx, 20 + ry, rw, rh)], fill=True)
        for yy in range(ry, ry + rh):
            exp1[yy][rx:rx + rw] = [p] * rw
    exp2 = t.gradient(64, 48)
    x.put_image(2, w, g, 64, 48, 120, 20, x.depth,
                x.encode_z(exp2, 64, 48, x.depth))
    bits = checker(64, 48)
    x.change_gc(g, foreground=c["red"], background=c["yellow"])
    x.put_image(0, w, g, 64, 48, 220, 20, 1, x.encode_bitmap(bits, 64, 48))
    exp3 = [[c["red"] if b else c["yellow"] for b in row] for row in bits]
    bad = 0
    for name, ox, exp in (("rects", 20, exp1), ("putimage-z", 120, exp2),
                          ("putimage-bitmap", 220, exp3)):
        r = x.get_image(w, ox, 20, 64, 48)
        if r is None:
            return "GetImage %s failed" % name
        got = x.decode_z(r[1], 64, 48, r[0])
        miss = [(xx, yy) for yy in range(48) for xx in range(64)
                if got[yy][xx] != exp[yy][xx]]
        print("getimage %s: depth %d, %d mismatches" % (name, r[0], len(miss)))
        for xx, yy in miss[:10]:
            print("  mismatch %s at %d,%d got %d expected %d"
                  % (name, xx, yy, got[yy][xx], exp[yy][xx]))
        bad += len(miss)
    return "%d pixel mismatches" % bad if bad else None


@test((255, 255, 200), "1024x256 depth-1 pixmap (32 KB) written with "
      "PutImage, read back whole with GetImage and compared byte for byte; "
      "its top-left 400x300 copied to the window black on yellow")
def t_getimage1(t):
    x, w, c = t.x, t.win, t.c
    PW, PH = 1024, 256
    bits = [[((xx * 0x9E37 ^ yy * 0x85EB) >> 9 & 1) ^ (xx // 16 + yy) & 1
             for xx in range(PW)] for yy in range(PH)]
    exp = x.encode_bitmap(bits, PW, PH)
    pm = x.create_pixmap(1, PW, PH)
    pg = x.create_gc(pm, foreground=1, background=0, graphics_exposures=0)
    x.put_image(0, pm, pg, PW, PH, 0, 0, 1, exp)
    r = x.get_image(pm, 0, 0, PW, PH, timeout=60.0)
    x.change_gc(t.gc, foreground=c["black"], background=c["yellow"])
    x.copy_plane(pm, w, t.gc, 0, 0, 0, 0, W, H)
    free_gc(t, pg)
    free_pixmap(t, pm)
    if r is None:
        return "GetImage failed"
    got = r[1][:len(exp)]
    stride = len(exp) // PH
    rows = [yy for yy in range(PH)
            if got[yy * stride:(yy + 1) * stride]
            != exp[yy * stride:(yy + 1) * stride]]
    print("getimage1: depth %d, %d bytes, %d bad rows" % (r[0], len(r[1]),
                                                          len(rows)))
    for yy in rows[:10]:
        g, e = got[yy * stride:(yy + 1) * stride], exp[yy * stride:(yy + 1) * stride]
        i = next((i for i in range(len(e)) if i >= len(g) or g[i] != e[i]), 0)
        print("  row %d first bad byte %d got %s expected %s"
              % (yy, i, g[i:i + 8].hex(), e[i:i + 8].hex()))
    if r[0] != 1 or len(r[1]) < len(exp):
        return "depth %d, %d of %d bytes" % (r[0], len(r[1]), len(exp))
    return "%d bad rows" % len(rows) if rows else None


@test((200, 220, 255), "depth-1 pixmap (outline, diagonal, filled circle, "
      "'CP') copied: red on yellow at 20,20; blue on white at 151,21; "
      "50x40 sub-area from 5,3 green on black at 250,150")
def t_copyplane(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    pm = x.create_pixmap(1, 64, 48)
    pg = x.create_gc(pm, foreground=0, background=0, graphics_exposures=0)
    x.rects(pm, pg, [(0, 0, 64, 48)], fill=True)
    x.change_gc(pg, foreground=1)
    x.rects(pm, pg, [(0, 0, 63, 47)])
    x.segments(pm, pg, [(0, 0, 63, 47)])
    x.arcs(pm, pg, [(30, 6, 24, 24, 0, 360 * 64)], fill=True)
    if t.font:
        x.change_gc(pg, font=t.font)
        x.poly_text(pm, pg, 6, 42, [(0, "CP")])
    x.change_gc(g, foreground=c["red"], background=c["yellow"])
    x.copy_plane(pm, w, g, 0, 0, 20, 20, 64, 48)
    x.change_gc(g, foreground=c["blue"], background=c["white"])
    x.copy_plane(pm, w, g, 0, 0, 151, 21, 64, 48)
    x.change_gc(g, foreground=c["green"], background=c["black"])
    x.copy_plane(pm, w, g, 5, 3, 250, 150, 50, 40)
    x.req(60, 0, x.pack("I", pg))
    x.req(54, 0, x.pack("I", pm))


@test((255, 255, 255), "top: circle, 1x1/5x5 arcs, ellipse, quarter arc, "
      "270-degree arc; middle: red width-3 ellipse and half circle; bottom: "
      "pie slice, chord, blue disc, tiny fills")
def t_arcs(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    a = 64 * 360
    x.arcs(w, g, [(10, 10, 60, 60, 0, a), (80, 10, 1, 1, 0, a),
                  (90, 10, 5, 5, 0, a), (100, 10, 120, 50, 0, a),
                  (230, 10, 60, 60, 0, 90 * 64),
                  (310, 10, 60, 60, 45 * 64, 270 * 64)])
    x.change_gc(g, line_width=3, foreground=c["red"])
    x.arcs(w, g, [(10, 90, 80, 60, 0, a), (110, 90, 60, 60, 0, 180 * 64)])
    x.change_gc(g, line_width=0, foreground=c["green"])
    x.arcs(w, g, [(10, 180, 60, 60, 30 * 64, 300 * 64)], fill=True)
    x.change_gc(g, arc_mode=0)
    x.arcs(w, g, [(90, 180, 60, 60, 30 * 64, 300 * 64)], fill=True)
    x.change_gc(g, foreground=c["blue"])
    x.arcs(w, g, [(170, 180, 100, 100, 0, a), (290, 180, 7, 7, 0, a),
                  (300, 180, 1, 1, 0, a), (310, 180, 2, 2, 0, a)], fill=True)


@test((255, 240, 220), "red convex triangle; blue pentagrams: EvenOdd (hollow "
      "centre) left, Winding (solid) right; green concave arrow")
def t_polygon(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    x.change_gc(g, foreground=c["red"])
    x.fill_poly(w, g, [(20, 20), (120, 20), (70, 110)], 2)
    x.change_gc(g, foreground=c["blue"], fill_rule=0)
    x.fill_poly(w, g, star(210, 75, 60, 5, 2), 0)
    x.change_gc(g, fill_rule=1)
    x.fill_poly(w, g, star(330, 75, 60, 5, 2), 0)
    x.change_gc(g, foreground=c["green"])
    x.fill_poly(w, g, [(30, 200), (200, 200), (200, 160), (300, 230),
                       (200, 290), (200, 250), (30, 250), (80, 225)], 1)


@test((210, 210, 255), "patterned window moved 8 steps down-right, back, "
      "partly off the right edge and back; re-exposed areas show only "
      "background (no client redraw)")
def t_move_window(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    for i, col in enumerate(t.cycle):
        x.change_gc(g, foreground=col)
        x.rects(w, g, [(10 + 48 * i, 10, 40, 280)], fill=True)
    x.change_gc(g, foreground=c["black"], line_width=3)
    x.segments(w, g, [(0, 0, W - 1, H - 1), (0, H - 1, W - 1, 0)])
    if t.font:
        x.image_text(w, g, 150, 150, "move_window")
    x.sync()
    steps = [(t.wx + 12 * i, t.wy + 8 * i) for i in range(1, 9)]
    steps += steps[-2::-1] + [(t.wx, t.wy), (x.sw - 150, t.wy), (t.wx, t.wy)]
    for px, py in steps:
        x.req(12, 0, x.pack("IHxx", w, 3) + x.pack("ii", px, py))
        x.sync()
        time.sleep(t.step)


# --- driver ---------------------------------------------------------------

class Ctx:
    pass


@test((255, 255, 255), "16 px colour stripes; top row: GXxor, GXinvert, GXand "
      "(cyan), GXor (red) boxes; xor rubber-band rectangle with diagonals, "
      "xor triangle and arrow, xor and invert PolyText, xor-tiled band at the "
      "bottom; each step read back with GetImage (lines, polygons and text "
      "also drawn twice and checked erased)")
def t_xor(t):
    x, w, g, c = t.x, t.win, t.gc, t.c
    m = (1 << x.depth) - 1
    fx = (c["white"] ^ c["black"]) or m
    bad = []
    exposes = x.exposes

    def grab():
        # Server-drawn screen-saver windows obscure the test window: GetImage
        # then returns their pixels and the later Expose clears the window.
        x.req(115, 0, b"")      # ForceScreenSaver(Reset)
        r = x.get_image(w, 0, 0, W, H)
        if r is None:
            bad.append("GetImage")
            return [[-1] * W for _ in range(H)]
        return x.decode_z(r[1], W, H, r[0])

    def same(name, exp):
        got = grab()
        miss = [(xx, yy) for yy in range(H) for xx in range(W)
                if got[yy][xx] != exp[yy][xx]]
        print("xor %s: %d mismatches" % (name, len(miss)))
        for xx, yy in miss[:6]:
            print("  at %d,%d got %d expected %d"
                  % (xx, yy, got[yy][xx], exp[yy][xx]))
        if miss:
            bad.append(name)
        return got

    # every pixel either unchanged or op(old), and some changed
    def changed(name, before, op):
        got = grab()
        n = wrong = 0
        for yy in range(H):
            for xx in range(W):
                b, a = before[yy][xx], got[yy][xx]
                if a == op(b) & m:
                    n += 1
                elif a != b:
                    wrong += 1
        print("xor %s: %d changed, %d wrong" % (name, n, wrong))
        if wrong or not n:
            bad.append(name)

    def twice(name, draw, before, op):
        draw()
        changed(name, before, op)
        draw()
        same(name + " erased", before)

    for i in range(0, W, 16):
        x.change_gc(g, foreground=t.cycle[i // 16 % 8])
        x.rects(w, g, [(i, 0, 16, H)], fill=True)
    exp = grab()

    for fn, fg, r, op in ((6, fx, (10, 10, 120, 40), lambda s, d: s ^ d),
                          (10, 0, (140, 10, 100, 40), lambda s, d: ~d),
                          (1, c["cyan"], (250, 10, 60, 40), lambda s, d: s & d),
                          (7, c["red"], (320, 10, 70, 40), lambda s, d: s | d)):
        x.change_gc(g, function=fn, foreground=fg)
        x.rects(w, g, [r], fill=True)
        rx, ry, rw, rh = r
        for yy in range(ry, ry + rh):
            for xx in range(rx, rx + rw):
                exp[yy][xx] = op(fg, exp[yy][xx]) & m
    cur = same("fills", exp)

    xor = lambda d: d ^ fx
    band = [(20, 70, 180, 70), (180, 70, 180, 140), (180, 140, 20, 140),
            (20, 140, 20, 70), (20, 70, 180, 140), (20, 140, 180, 70)]
    x.change_gc(g, function=6, foreground=fx, line_width=0)
    twice("PolySegment", lambda: x.segments(w, g, band), cur, xor)
    tri = [(210, 70), (300, 75), (240, 140)]
    arrow = [(310, 90), (350, 90), (350, 70), (390, 105), (350, 140),
             (350, 120), (310, 120), (325, 105)]
    twice("FillPoly", lambda: (x.fill_poly(w, g, tri, 2),
                               x.fill_poly(w, g, arrow, 1)), cur, xor)
    if t.font:
        twice("PolyText xor", lambda: x.poly_text(
            w, g, 20, 180, [(0, "GXxor PolyText")]), cur, xor)
        x.change_gc(g, function=10)
        twice("PolyText invert", lambda: x.poly_text(
            w, g, 200, 180, [(0, "GXinvert PolyText")]), cur, lambda d: ~d)

    tile = x.create_pixmap(x.depth, 16, 16)
    tg = x.create_gc(tile)
    tv = [[t.cycle[(xx // 8 + 2 * (yy // 8)) % 8] for xx in range(16)]
          for yy in range(16)]
    for k in range(4):
        x.change_gc(tg, foreground=tv[k // 2 * 8][k % 2 * 8])
        x.rects(tile, tg, [(k % 2 * 8, k // 2 * 8, 8, 8)], fill=True)
    x.change_gc(g, function=6, fill_style=1, tile=tile, ts_x=0, ts_y=0)
    x.rects(w, g, [(20, 220, 200, 50)], fill=True)
    exp = [row[:] for row in cur]
    for yy in range(220, 270):
        for xx in range(20, 220):
            exp[yy][xx] ^= tv[yy % 16][xx % 16]
    same("tiled fill", exp)
    x.change_gc(g, fill_style=0)

    # leave the outlines, polygons and text on screen
    x.change_gc(g, function=6, foreground=fx)
    x.segments(w, g, band)
    x.fill_poly(w, g, tri, 2)
    x.fill_poly(w, g, arrow, 1)
    if t.font:
        x.poly_text(w, g, 20, 180, [(0, "GXxor PolyText")])
        x.change_gc(g, function=10)
        x.poly_text(w, g, 200, 180, [(0, "GXinvert PolyText")])
    x.change_gc(g, function=3)
    x.req(60, 0, x.pack("I", tg))
    x.req(54, 0, x.pack("I", tile))
    if x.exposes != exposes:
        bad.append("window exposed during the test (obscured; readbacks "
                   "invalid)")
    return "mismatch in " + ", ".join(bad) if bad else None


def ink_box(g):
    """Glyph trimmed to its inked pixels; no ink gives zero bounds."""
    lsb, rsb, width, asc, desc, rows = g
    ys = [y for y, r in enumerate(rows) if any(r)]
    if not ys:
        return 0, 0, width, 0, 0, []
    xs = [x for r in rows for x, v in enumerate(r) if v]
    x0, x1, y0, y1 = min(xs), max(xs) + 1, ys[0], ys[-1] + 1
    return (lsb + x0, lsb + x1, width, asc - y0, y1 - asc,
            [r[x0:x1] for r in rows[y0:y1]])


class Pcf:
    """Glyphs of a PCF file (uncompressed), any bit/byte order and pad."""

    def __init__(self, path):
        d = self.d = open(path, "rb").read()
        if d[:4] != b"\x01fcp":
            raise ValueError("not a PCF file: " + path)
        toc = {}
        for i in range(struct.unpack_from("<I", d, 4)[0]):
            t, _, _, off = struct.unpack_from("<4I", d, 8 + 16 * i)
            toc.setdefault(t, off)

        def table(t):
            off = toc[t]
            f = struct.unpack_from("<I", d, off)[0]
            return f, (">" if f & 4 else "<"), off + 4

        f, e, o = table(4)                          # metrics
        if f & 0x100:
            n = struct.unpack_from(e + "h", d, o)[0]
            self.metrics = [tuple(b - 0x80 for b in d[o + 2 + 5 * i:
                                                    o + 7 + 5 * i])
                            for i in range(n)]
        else:
            n = struct.unpack_from(e + "i", d, o)[0]
            self.metrics = [struct.unpack_from(e + "5h", d, o + 4 + 12 * i)
                            for i in range(n)]
        f, e, o = table(8)                          # bitmaps
        n = struct.unpack_from(e + "i", d, o)[0]
        self.offsets = struct.unpack_from(e + "%di" % n, d, o + 4)
        self.data = o + 4 + 4 * n + 16
        self.pad, self.unit = 1 << (f & 3), 1 << ((f >> 4) & 3)
        self.msbbit, self.msbbyte = bool(f & 8), bool(f & 4)
        f, e, o = table(0x20)                       # encodings
        (self.min2, self.max2, self.min1, self.max1,
         self.default) = struct.unpack_from(e + "5h", d, o)
        cnt = (self.max2 - self.min2 + 1) * (self.max1 - self.min1 + 1)
        self.index = struct.unpack_from(e + "%dH" % cnt, d, o + 10)

    def glyph_index(self, code):
        if self.min1 != 0 or not self.min2 <= code <= self.max2:
            return None
        gi = self.index[code - self.min2]
        return None if gi == 0xFFFF else gi

    def glyph(self, code):
        """(lsb, rsb, width, ascent, descent, rows of 0/1) or None."""
        gi = self.glyph_index(code)
        if gi is None:
            gi = self.glyph_index(self.default)
            if gi is None:
                return None
        lsb, rsb, width, asc, desc = self.metrics[gi][:5]
        w, h = rsb - lsb, asc + desc
        ubits = 8 * self.unit
        stride = (w + 8 * self.pad - 1) // (8 * self.pad) * self.pad
        base = self.data + self.offsets[gi]
        order = "big" if self.msbbyte else "little"
        rows = []
        for r in range(max(h, 0)):
            row = []
            for i in range(max(w, 0)):
                a = base + r * stride + i // ubits * self.unit
                v = int.from_bytes(self.d[a:a + self.unit], order)
                b = ubits - 1 - i % ubits if self.msbbit else i % ubits
                row.append((v >> b) & 1)
            rows.append(row)
        return lsb, rsb, width, asc, desc, rows


def read_fonts_dir(d):
    """{lower-case font name: file path} from d/fonts.dir."""
    names = {}
    lines = open(os.path.join(d, "fonts.dir"), encoding="latin-1").read()
    for line in lines.splitlines()[1:]:
        f, _, name = line.strip().partition(" ")
        if name:
            names.setdefault(name.strip().lower(), os.path.join(d, f))
    return names


DEC_FONTS = [
    ("T14", "-dec-terminal-medium-r-normal--14-100-100-100-c-80-iso8859-1"),
    ("T36", "-bitstream-terminal-medium-r-normal--36-280-100-100-c-220-"
            "iso8859-1"),
    ("T50", "-bitstream-terminal-medium-r-normal--50-360-100-100-c-300-"
            "iso8859-1"),
    ("DW25", "-bitstream-terminal-medium-r-double wide--25-180-100-100-c-"
             "300-iso8859-1"),
    ("H34", "-adobe-helvetica-medium-r-normal--34-240-100-100-p-176-"
            "iso8859-1"),
    ("B72", "-dec-present bullets-medium-r-normal--72-720-100-100-p-952-"
            "dec-fontspecific")]


@test((255, 255, 255), "DEC fonts from the font path: per pass, text in "
      "Terminal 14/36/50, Double Wide 25, Helvetica 34, Present Bullets 72; "
      "passes solid, xor on stripes, stippled/opaque-stippled, tiled, "
      "ImageText on yellow, clipped to two boxes, mixed fonts in one "
      "PolyText (left on screen); each pass checked with GetImage")
def t_dec_fonts(t):
    """Glyph reference: the PCF files in --fontdir (the directory the
    font path serves); QueryFont metrics are checked against them."""
    x, w, c = t.x, t.win, t.c
    if not t.fontdir:
        return "--fontdir (local copy of the font directory) is required"
    m = (1 << x.depth) - 1
    bad = []
    local = read_fonts_dir(t.fontdir)
    old = x.get_font_path()
    print("font path was: %s" % old)
    if t.fontpath not in old and not x.set_font_path(old + [t.fontpath]):
        return "SetFontPath %s failed" % t.fontpath
    try:
        names = x.list_fonts("*", 5000)
        fams = {}
        for n in names:
            k = "-".join(n.split("-")[1:3]) if n.startswith("-") else "(alias)"
            fams[k] = fams.get(k, 0) + 1
        print("ListFonts: %d names; %s" % (len(names), ", ".join(
            "%s %d" % kv for kv in sorted(fams.items()))))
        for pat in ("*double wide*", "*present bullets*", "-dec-terminal-*"):
            print("ListFonts %s: %d" % (pat, len(x.list_fonts(pat, 5000))))
        fonts = {}
        for key, name in DEC_FONTS:
            listed = x.list_fonts(name, 2)
            fid = x.open_font(name)
            print("font %s %r: listed %d, %s" % (key, name, len(listed),
                                                 "open" if fid else "FAILED"))
            if fid is None or name not in local:
                bad.append("open %s" % key)
                continue
            if not local[name].endswith(".pcf"):
                return "--fontdir needs uncompressed .pcf files"
            pcf = Pcf(local[name])
            asc, desc, chars = x.query_font(fid)
            glyphs = {}
            for code, ci in chars.items():
                g = pcf.glyph(code)
                # the server reports the ink box, not the cell
                if g is not None and tuple(g[:5]) != tuple(ci):
                    g = ink_box(g)
                if g is None or tuple(g[:5]) != tuple(ci):
                    print("  %s char %d: server %s, pcf %s"
                          % (key, code, ci, g and g[:5]))
                    bad.append("metrics %s" % key)
                    break
                glyphs[code] = g
            fonts[key] = (fid, asc, desc, glyphs)
        if bad:
            return "; ".join(bad)

        def text(key, s):
            """s restricted to characters the font has (printable first)."""
            gl = fonts[key][3]
            out = "".join(ch for ch in s if ord(ch) in gl)
            if len(out) < 2:
                out = "".join(chr(k) for k in sorted(gl) if 33 <= k < 256)[:6]
            return out

        stip = [[(xx // 2 + yy // 2) & 1 for xx in range(16)]
                for yy in range(16)]
        spm = x.create_pixmap(1, 16, 16)
        sg = x.create_gc(spm, foreground=1, background=0)
        x.put_image(0, spm, sg, 16, 16, 0, 0, 1, x.encode_bitmap(stip, 16, 16))
        tile = x.create_pixmap(x.depth, 16, 16)
        tg = x.create_gc(tile)
        tv = [[t.cycle[(xx // 8 + 2 * (yy // 8)) % 8] for xx in range(16)]
              for yy in range(16)]
        for k in range(4):
            x.change_gc(tg, foreground=tv[k // 2 * 8][k % 2 * 8])
            x.rects(tile, tg, [(k % 2 * 8, k // 2 * 8, 8, 8)], fill=True)
        fg = c["black"] if x.depth == 1 else c["blue"]
        bgc = c["white"] if x.depth == 1 else c["yellow"]
        fx = (c["white"] ^ c["black"]) or m
        g = x.create_gc(w, foreground=fg, background=bgc,
                        graphics_exposures=0, font=fonts["T14"][0])

        class St:
            func, fill, fgp, bgp, clip = 3, 0, fg, bgc, None

        st = St()

        def gc(**kv):
            x.change_gc(g, **kv)
            st.func = kv.get("function", st.func)
            st.fill = kv.get("fill_style", st.fill)
            st.fgp = kv.get("foreground", st.fgp)
            st.bgp = kv.get("background", st.bgp)

        def put(exp, px, py, src, func):
            if not (0 <= px < W and 0 <= py < H):
                return
            if st.clip and not any(rx <= px < rx + rw and ry <= py < ry + rh
                                   for rx, ry, rw, rh in st.clip):
                return
            exp[py][px] = (src ^ exp[py][px] if func == 6 else src) & m

        def model_glyphs(exp, key, x0, y0, s, image=False):
            gl = fonts[key][3]
            for ch in s:
                lsb, rsb, width, asc, desc, rows = gl[ord(ch)]
                for r, row in enumerate(rows):
                    py = y0 - asc + r
                    for i, b in enumerate(row):
                        if not b:
                            continue
                        px = x0 + lsb + i
                        if image or st.fill == 0:
                            src = st.fgp
                        elif st.fill == 1:
                            src = tv[py % 16][px % 16]
                        elif stip[py % 16][px % 16]:
                            src = st.fgp
                        elif st.fill == 3:
                            src = st.bgp
                        else:
                            continue
                        put(exp, px, py, src, 3 if image else st.func)
                x0 += width
            return x0

        def poly(exp, key, x0, y0, s):
            gc(font=fonts[key][0])
            x.poly_text_items(w, g, x0, y0, [(0, s)])
            model_glyphs(exp, key, x0, y0, s)

        def image(exp, key, x0, y0, s):
            gc(font=fonts[key][0])
            x.image_text(w, g, x0, y0, s)
            _, asc, desc, gl = fonts[key]
            wsum = sum(gl[ord(ch)][2] for ch in s)
            for py in range(y0 - asc, y0 + desc):
                for px in range(x0, x0 + wsum):
                    put(exp, px, py, st.bgp, 3)
            model_glyphs(exp, key, x0, y0, s, image=True)

        def clear(stripes=False):
            gc(function=3, fill_style=0)
            exp = [[c["white"]] * W for _ in range(H)]
            x.change_gc(g, foreground=c["white"])
            x.rects(w, g, [(0, 0, W, H)], fill=True)
            if stripes:
                for i in range(0, W, 16):
                    p = t.cycle[i // 16 % 8]
                    x.change_gc(g, foreground=p)
                    x.rects(w, g, [(i, 0, 16, H)], fill=True)
                    for row in exp:
                        row[i:i + 16] = [p] * 16
            x.change_gc(g, foreground=st.fgp)
            return exp

        def check(name, exp):
            r = x.get_image(w, 0, 0, W, H)
            if r is None:
                bad.append(name + " GetImage")
                return
            got = x.decode_z(r[1], W, H, r[0])
            miss = [(xx, yy) for yy in range(H) for xx in range(W)
                    if got[yy][xx] != exp[yy][xx]]
            print("dec_fonts %s: %d mismatches" % (name, len(miss)))
            for xx, yy in miss[:8]:
                print("  at %d,%d got %d expected %d"
                      % (xx, yy, got[yy][xx], exp[yy][xx]))
            if miss:
                bad.append(name)
            time.sleep(t.step)

        exp = clear()
        poly(exp, "T14", 4, 16, text("T14", "Terminal 14 small path"))
        poly(exp, "T36", -9, 60, text("T36", "AgQ|W@j_ 36"))
        poly(exp, "T50", 5, 118, text("T50", "MgW|y 50"))
        poly(exp, "DW25", 151, 150, text("DW25", "DbWide 25px"))
        poly(exp, "H34", 7, 200, text("H34", "Helvetica 34 Wg"))
        poly(exp, "B72", 3, 290, text("B72", "abcd"))
        check("solid", exp)

        exp = clear(stripes=True)
        gc(function=6, foreground=fx)
        poly(exp, "T50", 3, 60, text("T50", "XOR|g50"))
        poly(exp, "DW25", 20, 110, text("DW25", "xorDW"))
        poly(exp, "H34", 9, 170, text("H34", "xor Helv 34"))
        poly(exp, "T36", 300, 290, text("T36", "Qj@"))
        check("xor", exp)

        exp = clear()
        gc(fill_style=2, stipple=spm, ts_x=0, ts_y=0, foreground=fg)
        poly(exp, "T50", 5, 60, text("T50", "Stip|g"))
        poly(exp, "DW25", 2, 100, text("DW25", "stDW"))
        gc(fill_style=3, background=bgc)
        poly(exp, "T36", 11, 160, text("T36", "Opaque@36"))
        poly(exp, "H34", 3, 210, text("H34", "Opaque Hel"))
        poly(exp, "B72", 250, 295, text("B72", "ab"))
        check("stippled", exp)

        exp = clear()
        gc(fill_style=1, tile=tile)
        poly(exp, "T50", 1, 60, text("T50", "Tiled|M"))
        poly(exp, "H34", 7, 120, text("H34", "Tiled Helv"))
        poly(exp, "B72", 10, 230, text("B72", "abc"))
        poly(exp, "DW25", 8, 285, text("DW25", "tileDW"))
        check("tiled", exp)

        exp = clear()
        gc(fill_style=0, background=bgc)
        image(exp, "T36", 5, 45, text("T36", "Image 36|"))
        image(exp, "DW25", -7, 90, text("DW25", "ImgDW25"))
        image(exp, "H34", 10, 140, text("H34", "ImageText H34"))
        image(exp, "T50", 30, 210, text("T50", "Ig50"))
        image(exp, "T14", 260, 290, text("T14", "small image"))
        check("imagetext", exp)
        # ImageText ignores the GC function and fill; the GC must keep them
        gc(function=6, fill_style=2, foreground=fx)
        image(exp, "T50", 200, 280, text("T50", "gc"))
        poly(exp, "T36", 200, 240, text("T36", "xs"))
        gc(function=3, fill_style=0, foreground=fg)
        check("imagetext gc kept", exp)

        exp = clear()
        st.clip = [(5 + 20, 7 + 30, 150, 40), (5 + 180, 7 + 100, 120, 160)]
        x.set_clip_rects(g, 5, 7, [(20, 30, 150, 40), (180, 100, 120, 160)])
        poly(exp, "T50", 15, 70, text("T50", "Clip|W"))
        image(exp, "H34", 170, 140, text("H34", "Clip Helv"))
        gc(fill_style=1)
        poly(exp, "T36", 175, 220, text("T36", "tiled@"))
        gc(fill_style=0)
        poly(exp, "B72", 200, 290, text("B72", "ab"))
        x.change_gc(g, clip_mask=0)
        st.clip = None
        check("clipped", exp)

        exp = clear()
        items, plan = [], [("T14", 0, "mix "), ("T50", 4, "Mg"),
                           ("DW25", -5, "DW"), ("H34", 6, "Helv"),
                           ("T36", 3, "|@"), ("B72", 2, "a"),
                           ("T14", -3, " end")]
        x0, y0 = 6, 160
        for key, delta, s in plan:
            s = text(key, s)
            items += [fonts[key][0], (delta, s)]
            x0 = model_glyphs(exp, key, x0 + delta, y0, s)
        x.poly_text_items(w, g, 6, y0, items)
        check("mixed fonts", exp)
        for key in fonts:
            x.req(46, 0, x.pack("I", fonts[key][0]))
        x.req(60, 0, x.pack("I", sg))
        x.req(60, 0, x.pack("I", tg))
        x.req(54, 0, x.pack("I", spm))
        x.req(54, 0, x.pack("I", tile))
    finally:
        x.set_font_path(old)
        print("font path restored: %s" % x.get_font_path())
    return "mismatch in " + ", ".join(bad) if bad else None


# --- engine path tests, checked pixel by pixel ----------------------------
# Each is named after the SPX entry (MPC / 0x7A4 label) and X server
# descriptor (dN) it drives.  A model entry is a pixel value, a tuple of
# allowed values (shape edges) or None (any).

GX = [lambda s, d: 0, lambda s, d: s & d, lambda s, d: s & ~d,
      lambda s, d: s, lambda s, d: ~s & d, lambda s, d: d,
      lambda s, d: s ^ d, lambda s, d: s | d, lambda s, d: ~(s | d),
      lambda s, d: ~s ^ d, lambda s, d: ~d, lambda s, d: s | ~d,
      lambda s, d: ~s, lambda s, d: ~s | d, lambda s, d: ~(s & d),
      lambda s, d: -1]
GXNAME = ["clear", "and", "andReverse", "copy", "andInverted", "noop", "xor",
          "or", "nor", "equiv", "invert", "orReverse", "copyInverted",
          "orInverted", "nand", "set"]
SUB = (1 / 6, 0.5, 5 / 6)


def free_gc(t, g):
    t.x.req(60, 0, t.x.pack("I", g))


def free_pixmap(t, p):
    t.x.req(54, 0, t.x.pack("I", p))


def newgc(t, d=None, **kv):
    kv.setdefault("graphics_exposures", 0)
    if t.font:
        kv.setdefault("font", t.font)
    return t.x.create_gc(d or t.win, **kv)


def grab(t, d=None, x0=0, y0=0, w=W, h=H):
    r = t.x.get_image(d or t.win, x0, y0, w, h)
    if r is None:
        t.bad.append("GetImage")
        return [[-1] * w for _ in range(h)]
    return t.x.decode_z(r[1], w, h, r[0])


def check(t, name, exp, d=None, x0=0, y0=0):
    """Read back and compare with exp; also the ink counts in t.need."""
    h, w = len(exp), len(exp[0])
    got = grab(t, d, x0, y0, w, h)
    miss = [(xx, yy) for yy in range(h) for xx in range(w)
            if exp[yy][xx] is not None and got[yy][xx] != exp[yy][xx]
            and not (isinstance(exp[yy][xx], tuple)
                     and got[yy][xx] in exp[yy][xx])]
    short = []
    for (bx0, by0, bx1, by1), v, lo, hi in t.need:
        n = sum(got[yy][xx] == v for yy in range(max(0, by0), min(h, by1))
                for xx in range(max(0, bx0), min(w, bx1)))
        if not lo <= n <= hi:
            short.append("%d ink in %d,%d..%d,%d (want %d..%d)"
                         % (n, bx0 + x0, by0 + y0, bx1 + x0, by1 + y0, lo, hi))
    t.need = []
    print("%s %s: %d mismatches%s" % (t.name, name, len(miss),
                                      "; " + "; ".join(short) if short else ""))
    for xx, yy in miss[:6]:
        print("  at %d,%d got %d expected %s" % (x0 + xx, y0 + yy,
                                                 got[yy][xx], exp[yy][xx]))
    if miss or short:
        t.bad.append(name)
    return got


def mput(t, exp, xx, yy, s, fn=3, pm=-1):
    if s is not None and 0 <= yy < len(exp) and 0 <= xx < len(exp[0]):
        d = exp[yy][xx]
        if isinstance(d, tuple):    # shape edge, copy only
            exp[yy][xx] = s & t.m
        else:
            exp[yy][xx] = (d & ~pm | GX[fn](s, d) & pm) & t.m


def mrect(t, exp, x0, y0, w, h, src, fn=3, pm=-1):
    """src: a pixel or f(x, y) -> pixel or None (untouched)."""
    for yy in range(y0, y0 + h):
        for xx in range(x0, x0 + w):
            mput(t, exp, xx, yy, src(xx, yy) if callable(src) else src, fn, pm)


def hvd(x1, y1, x2, y2, last=True):
    """Pixels of a horizontal, vertical or 45-degree line."""
    dx, dy = x2 - x1, y2 - y1
    assert dx == 0 or dy == 0 or abs(dx) == abs(dy)
    n = max(abs(dx), abs(dy))
    sx, sy = (dx > 0) - (dx < 0), (dy > 0) - (dy < 0)
    return [(x1 + sx * i, y1 + sy * i) for i in range(n + last)]


def mline(t, exp, x1, y1, x2, y2, s, fn=3, pm=-1, last=True):
    for xx, yy in hvd(x1, y1, x2, y2, last):
        mput(t, exp, xx, yy, s, fn, pm)


def dash_on(dashes, pos):
    pos %= sum(dashes)
    for k, n in enumerate(dashes):
        if pos < n:
            return k % 2 == 0
        pos -= n


def seg_dist(px, py, x1, y1, x2, y2):
    dx, dy = x2 - x1, y2 - y1
    ll = dx * dx + dy * dy
    u = 0 if ll == 0 else max(0.0, min(1.0, ((px - x1) * dx
                                             + (py - y1) * dy) / ll))
    return math.hypot(px - x1 - u * dx, py - y1 - u * dy)


def in_poly(px, py, pts, winding=False):
    cross = wn = 0
    for i in range(len(pts)):
        (x1, y1), (x2, y2) = pts[i], pts[(i + 1) % len(pts)]
        if (y1 <= py) != (y2 <= py):
            if x1 + (py - y1) * (x2 - x1) / (y2 - y1) > px:
                cross += 1
                wn += 1 if y2 > y1 else -1
    return wn != 0 if winding else cross & 1 == 1


def mshape(t, exp, inside, box, src, lo=0.7, hi=None, nominal=None,
           must=True):
    """Model a shape known only geometrically: pixels deep inside must be
    src, pixels well outside unchanged, the edge either.  Also records
    the expected ink count (lo..hi times the nominal area) for check."""
    bx0, by0, bx1, by1 = box
    h, w = len(exp), len(exp[0])
    cov = {}
    for yy in range(by0 - 3, by1 + 3):
        for xx in range(bx0 - 3, bx1 + 3):
            cov[xx, yy] = sum(bool(inside(xx + ox, yy + oy))
                              for ox in SUB for oy in SUB)
    n, same = 0, False
    for yy in range(max(0, by0 - 2), min(h, by1 + 2)):
        for xx in range(max(0, bx0 - 2), min(w, bx1 + 2)):
            c = cov[xx, yy]
            n += c >= 5
            nb = (cov[xx - 1, yy], cov[xx + 1, yy], cov[xx, yy - 1],
                  cov[xx, yy + 1])
            old = exp[yy][xx]
            new = src(xx, yy) if callable(src) else src
            same |= old == new or isinstance(old, tuple) and new in old
            if must and c == 9 and min(nb) == 9:
                exp[yy][xx] = new
            elif c or max(nb):
                olds = old if isinstance(old, tuple) else (old,)
                exp[yy][xx] = olds + (new,)
    nominal = nominal or n
    # the ink count needs ink that differs from everything under it
    if not callable(src) and not same:
        t.need.append(((bx0 - 2, by0 - 2, bx1 + 2, by1 + 2), src,
                       int(lo * nominal),
                       10 ** 9 if hi is None else int(hi * nominal) + 2))


def mthin(t, exp, segs, s, ends=True, lo=0.95, hi=None):
    """Zero-width lines of any slope, one pixel per step; endpoints exact."""
    for x1, y1, x2, y2 in segs:
        mshape(t, exp, lambda px, py: seg_dist(px - .5, py - .5, x1, y1, x2,
                                               y2) <= 0.5,
               (min(x1, x2), min(y1, y2), max(x1, x2) + 1, max(y1, y2) + 1),
               s, lo, hi, max(abs(x2 - x1), abs(y2 - y1)) + 1)
    if ends:
        for x1, y1, x2, y2 in segs:
            mput(t, exp, x1, y1, s)
            mput(t, exp, x2, y2, s)


def stripes(t, x0=0, y0=0, w=W, h=H, k=5):
    g = newgc(t)
    for i in range(0, w, k):
        t.x.change_gc(g, foreground=t.cycle[i // k % 8])
        t.x.rects(t.win, g, [(x0 + i, y0, min(k, w - i), h)], fill=True)
    free_gc(t, g)


def pixmap_of(t, pix, depth=None):
    depth = depth or t.x.depth
    h, w = len(pix), len(pix[0])
    pm = t.x.create_pixmap(depth, w, h)
    g = t.x.create_gc(pm, graphics_exposures=0)
    t.x.put_image(2, pm, g, w, h, 0, 0, depth, t.x.encode_z(pix, w, h, depth))
    free_gc(t, g)
    return pm


def tile_pix(t, w, h):
    return [[t.cycle[(xx * 3 + yy * 5 + (xx * yy) % 3) % 8] for xx in range(w)]
            for yy in range(h)]


def stip_bits(w, h):
    return [[int((xx * 7 + yy * 3) % 5 < 2 or xx == yy % w) for xx in range(w)]
            for yy in range(h)]


def pattern(t, style, size, fg, bg, org):
    """GC values and model function for a tile (1) or stipple (2, 3)."""
    pw, ph = size
    ox, oy = org
    if style == 1:
        tv = tile_pix(t, pw, ph)
        pm = pixmap_of(t, tv)
        kv = dict(fill_style=1, tile=pm, ts_x=ox, ts_y=oy)
        fn = lambda xx, yy: tv[(yy - oy) % ph][(xx - ox) % pw]
    else:
        bits = stip_bits(pw, ph)
        pm = pixmap_of(t, bits, 1)
        kv = dict(fill_style=style, stipple=pm, ts_x=ox, ts_y=oy,
                  foreground=fg, background=bg)
        fn = lambda xx, yy: (fg if bits[(yy - oy) % ph][(xx - ox) % pw]
                             else (bg if style == 3 else None))
    return kv, fn, pm


def text_metrics(t, fid):
    q = t.x.query_font(fid)
    widths = {k: v[2] for k, v in q[2].items()}
    return lambda s: sum(widths.get(ord(ch), 0) for ch in s)


def text_mask(t, draws, fid=None):
    """Glyph pixels of each (x, y, items) PolyText, found by drawing every
    third character as ImageText (black on white) on the cleared window,
    so no glyph overhang is covered by the next character's box."""
    fid = fid or t.font
    width = text_metrics(t, fid)
    g = newgc(t, foreground=t.c["black"], background=t.c["white"], font=fid)
    mask = [[False] * W for _ in range(H)]
    for k in range(3):
        t.x.clear_area(t.win, 0, 0, W, H)
        i = 0
        for x0, y0, items in draws:
            for delta, s in items:
                x0 += delta
                for ch in s:
                    if i % 3 == k:
                        t.x.image_text(t.win, g, x0, y0, ch)
                    x0 += width(ch)
                    i += 1
        got = grab(t)
        for yy in range(H):
            for xx in range(W):
                mask[yy][xx] |= got[yy][xx] == t.c["black"]
    free_gc(t, g)
    return mask


def selfref(t, name, solid, patterned, fn):
    """Patterned fill whose shape comes from the server's own solid fill
    of the same request (mi computes the spans in software)."""
    t.x.clear_area(t.win, 0, 0, W, H)
    before = grab(t)
    solid()
    got = grab(t)
    mask = [[got[yy][xx] != before[yy][xx] for xx in range(W)]
            for yy in range(H)]
    n = sum(map(sum, mask))
    t.x.clear_area(t.win, 0, 0, W, H)
    patterned()
    exp = [[(fn(xx, yy) if fn(xx, yy) is not None else before[yy][xx])
            if mask[yy][xx] else before[yy][xx] for xx in range(W)]
           for yy in range(H)]
    print("%s %s: %d pixels in the solid shape" % (t.name, name, n))
    if not n:
        t.bad.append(name + " (empty)")
    check(t, name, exp)


def unseen(bg, expect):
    def reg(fn):
        test(bg, expect)(fn)
        UNSEEN.append(fn.__name__[2:])
        return fn
    return reg


UNSEEN = []


@unseen((200, 255, 200), "solid PolyFillRect on the window: widths 1..40 at "
        "odd x, several rects per request, rects clipped by the window edges")
def t_fill_6000_d3(t):
    x, w, c = t.x, t.win, t.c
    stripes(t)
    exp = grab(t)
    g = newgc(t)
    px = 3
    for i, wd in enumerate(list(range(1, 18)) + [23, 31, 32, 33, 40]):
        r = [(px, 5 + (i % 3), wd, 30 + i), (px + 1, 80, wd, 1 + i % 4)]
        x.change_gc(g, foreground=t.cycle[i % 8])
        x.rects(w, g, r, fill=True)
        for rr in r:
            mrect(t, exp, *rr, t.cycle[i % 8])
        px += wd + 2
    r = [(-20, 100, 60, 40), (370, 110, 60, 30), (100, -10, 30, 25),
         (150, 280, 40, 40), (60, 150, 290, 100), (0, 0, 0, 0)]
    x.change_gc(g, foreground=c["blue"])
    x.rects(w, g, r, fill=True)
    for rr in r:
        mrect(t, exp, *rr, c["blue"])
    free_gc(t, g)
    check(t, "PolyFillRect", exp)


@unseen((255, 255, 255), "FillSpans from mi: filled circle, ellipse, pie, "
        "width-6 ring, width-7 and width-1 segments, width-5 round polyline, "
        "zero-width circle, dashed width-3 line")
def t_spans_6000_d3(t):
    x, w, c = t.x, t.win, t.c
    exp = grab(t)
    g = newgc(t)
    a = 360 * 64

    def disc(cx, cy, r):
        return lambda px, py: (px - cx) ** 2 + (py - cy) ** 2 <= r * r

    def pie(cx, cy, r, a1, a2):
        def f(px, py):
            ang = math.degrees(math.atan2(cy - py, px - cx)) % 360
            return ((px - cx) ** 2 + (py - cy) ** 2 <= r * r
                    and (ang - a1) % 360 <= a2)
        return f

    shapes = [
        (c["red"], lambda: x.arcs(w, g, [(10, 10, 60, 60, 0, a)], True),
         disc(40, 40, 30), (10, 10, 70, 70)),
        (c["green"], lambda: x.arcs(w, g, [(80, 15, 90, 50, 0, a)], True),
         lambda px, py: ((px - 125) / 45) ** 2 + ((py - 40) / 25) ** 2 <= 1,
         (80, 15, 170, 65)),
        (c["blue"], lambda: x.arcs(w, g, [(180, 10, 60, 60, 30 * 64,
                                           240 * 64)], True),
         pie(210, 40, 30, 30, 240), (180, 10, 240, 70)),
    ]
    for col, draw, inside, box in shapes:
        x.change_gc(g, foreground=col)
        draw()
        mshape(t, exp, inside, box, col)
    x.change_gc(g, foreground=c["magenta"], line_width=6)
    x.arcs(w, g, [(260, 10, 60, 60, 0, a)])
    mshape(t, exp, lambda px, py: abs(math.hypot(px - 290, py - 40) - 30) <= 3,
           (256, 6, 324, 74), c["magenta"])
    x.change_gc(g, foreground=c["black"], line_width=7)
    segs = [(20, 100, 150, 120), (30, 140, 60, 200), (170, 100, 170, 160)]
    x.segments(w, g, segs)
    for x1, y1, x2, y2 in segs:
        mshape(t, exp, lambda px, py, s=(x1, y1, x2, y2): (
            seg_dist(px - .5, py - .5, *s) <= 3.5 and
            0 <= ((px - .5 - s[0]) * (s[2] - s[0]) + (py - .5 - s[1])
                  * (s[3] - s[1])) <= (s[2] - s[0]) ** 2 + (s[3] - s[1]) ** 2),
               (min(x1, x2) - 4, min(y1, y2) - 4, max(x1, x2) + 5,
                max(y1, y2) + 5), c["black"])
    x.change_gc(g, foreground=c["red"], line_width=1)
    segs = [(200, 100, 290, 130), (200, 140, 230, 190)]
    x.segments(w, g, segs)
    mthin(t, exp, segs, c["red"], ends=False)
    pts = [(300, 100), (380, 120), (330, 170), (390, 190)]
    x.change_gc(g, foreground=c["blue"], line_width=5, cap_style=2,
                join_style=1)
    x.lines(w, g, pts)
    mshape(t, exp, lambda px, py: min(
        seg_dist(px - .5, py - .5, *pts[i], *pts[i + 1])
        for i in range(len(pts) - 1)) <= 2.5, (296, 96, 395, 195), c["blue"])
    x.change_gc(g, foreground=c["green"], line_width=0, cap_style=1,
                join_style=0)
    x.arcs(w, g, [(20, 220, 70, 70, 0, a)])
    mshape(t, exp, lambda px, py: abs(math.hypot(px - 55, py - 255) - 35)
           <= 0.5, (19, 219, 92, 292), c["green"], lo=0.5)
    x.change_gc(g, foreground=c["black"], line_width=3, line_style=1)
    x.set_dashes(g, 0, [20, 15])
    x.segments(w, g, [(110, 230, 380, 280)])
    mshape(t, exp, lambda px, py: seg_dist(px - .5, py - .5, 110, 230, 380,
                                           280) <= 1.5,
           (108, 228, 383, 283), c["black"], lo=0.3, hi=0.8, must=False)
    free_gc(t, g)
    check(t, "FillSpans", exp)


@unseen((255, 255, 255), "zero-width lines on the window: PolyLine origin "
        "and previous mode, CapNotLast segments, points, rectangle outlines, "
        "lines of any slope, lines clipped by the window edge")
def t_line_639C_d8(t):
    x, w, c = t.x, t.win, t.c
    stripes(t)
    exp = grab(t)
    g = newgc(t, foreground=c["black"])
    pts = [(10, 10), (60, 10), (90, 40), (90, 80), (50, 40), (20, 70), (20, 30)]
    x.lines(w, g, pts)
    for i in range(len(pts) - 1):
        mline(t, exp, *pts[i], *pts[i + 1], c["black"])
    rel = [(110, 10), (40, 0), (0, 30), (-25, 25), (-15, 0), (20, -20)]
    x.change_gc(g, foreground=c["red"])
    x.poly(65, w, g, "hh", rel, data1=1)
    px, py = rel[0]
    for dx, dy in rel[1:]:
        mline(t, exp, px, py, px + dx, py + dy, c["red"])
        px, py = px + dx, py + dy
    segs = [(170, 10, 230, 10), (230, 15, 170, 15), (170, 20, 210, 60),
            (240, 60, 240, 10), (250, 10, 290, 50)]
    x.change_gc(g, foreground=c["blue"], cap_style=0)
    x.segments(w, g, segs)
    for s in segs:
        mline(t, exp, *s, c["blue"], last=False)
    x.change_gc(g, foreground=c["black"], cap_style=1)
    pp = [(300 + 3 * i, 10 + 2 * i + i % 3) for i in range(30)]
    x.poly(64, w, g, "hh", pp)
    for p in pp:
        mput(t, exp, *p, c["black"])
    pr = [(300, 80), (2, 1), (2, 1), (-1, 3), (5, 0), (0, -7)]
    x.change_gc(g, foreground=c["red"])
    x.poly(64, w, g, "hh", pr, data1=1)
    px = py = 0
    for dx, dy in pr:
        px, py = px + dx, py + dy
        mput(t, exp, px, py, c["red"])
    rects = [(10, 100, 60, 40), (80, 100, 1, 1), (90, 100, 2, 2),
             (100, 100, 0, 30), (110, 100, 50, 0)]
    x.change_gc(g, foreground=c["green"])
    x.rects(w, g, rects)
    for rx, ry, rw, rh in rects:
        for s in ((rx, ry, rx + rw, ry), (rx + rw, ry, rx + rw, ry + rh),
                  (rx + rw, ry + rh, rx, ry + rh), (rx, ry + rh, rx, ry)):
            mline(t, exp, *s, c["green"])
    segs = [(-30, 160, 50, 160), (390, 170, 420, 170), (60, 280, 60, 320),
            (380, 200, 420, 240)]
    x.change_gc(g, foreground=c["blue"])
    x.segments(w, g, segs)
    for s in segs:
        mline(t, exp, *s, c["blue"])
    check(t, "PolyLine/PolySegment/PolyPoint/PolyRectangle", exp)
    x.clear_area(w, 0, 0, W, H)
    exp = grab(t)
    sp = [(260, 220, px, py) for px, py in star(260, 220, 60, 16)]
    x.change_gc(g, foreground=c["black"])
    x.segments(w, g, sp)
    mthin(t, exp, sp[:1], c["black"])
    for s in sp[1:]:
        mthin(t, exp, [s], c["black"])
    pts = [(20, 200), (130, 215), (60, 290), (170, 250), (100, 180)]
    x.change_gc(g, foreground=c["red"])
    x.lines(w, g, pts)
    mthin(t, exp, [pts[i] + pts[i + 1] for i in range(len(pts) - 1)],
          c["red"])
    free_gc(t, g)
    check(t, "any slope", exp)


@unseen((255, 255, 255), "dashed zero-width lines (dash total 32 or less, "
        "and 33): segments and polylines, OnOffDash and DoubleDash, offsets")
def t_dash_6134_d5d6(t):
    x, w, c = t.x, t.win, t.c
    stripes(t, k=7)
    exp = grab(t)
    g = newgc(t, foreground=c["black"], background=c["white"], line_style=1)
    y = 6
    for dashes, off, style in (([4, 4], 0, 1), ([3, 1, 2, 2], 3, 1),
                               ([7, 9], 5, 1), ([15, 17], 0, 1),
                               ([1, 1], 0, 1), ([16, 17], 4, 1),
                               ([4, 4], 2, 2), ([5, 3, 1, 3], 7, 2)):
        x.change_gc(g, line_style=style, dash_offset=off)
        x.set_dashes(g, off, dashes)
        segs = [(10, y, 190, y), (190, y + 4, 12, y + 4), (200 + 3 * y // 6,
                                                           10, 200 + 3 * y // 6,
                                                           150)]
        x.segments(w, g, segs)
        for s in segs:
            # over 32 the server draws width-1 wide dashes, whose spans
            # cover [xmin, xmax): a leftward line shifts by one pixel
            back = sum(dashes) > 32 and s[2] < s[0]
            pix = hvd(*s)
            for i, (px, py) in enumerate(pix):
                on = dash_on(dashes, off + i - back)
                mput(t, exp, px, py, c["black"] if on else
                     (c["white"] if style == 2 else None))
            if back:
                for px, py in (pix[0], pix[-1], (pix[-1][0] - 1, py)):
                    exp[py][px] = None
            elif sum(dashes) > 32:
                exp[pix[-1][1]][pix[-1][0]] = None
        y += 12
    x.change_gc(g, line_style=1)
    x.set_dashes(g, 0, [6, 2])
    pts = [(260, 10), (390, 10), (390, 100), (300, 100), (300, 40), (330, 70)]
    x.lines(w, g, pts)
    i = 0
    for k in range(len(pts) - 1):
        last = k == len(pts) - 2
        for px, py in hvd(*pts[k], *pts[k + 1], last):
            if dash_on([6, 2], i):
                mput(t, exp, px, py, c["black"])
            i += 1
    check(t, "segments and polyline", exp)
    x.clear_area(w, 0, 0, W, H)
    exp = grab(t)
    x.change_gc(g, foreground=c["red"])
    x.set_dashes(g, 0, [4, 4])
    segs = [(20, 120, 180, 200), (20, 290, 190, 220), (230, 130, 260, 290)]
    x.segments(w, g, segs)
    for s in segs:
        mthin(t, exp, [s], c["red"], ends=False, lo=0.3, hi=0.75)
    x.change_gc(g, foreground=c["blue"])
    x.set_dashes(g, 0, [9, 3, 3, 3])
    pts = [(280, 140), (390, 180), (300, 280), (390, 290)]
    x.lines(w, g, pts)
    for k in range(len(pts) - 1):
        mthin(t, exp, [pts[k] + pts[k + 1]], c["blue"], ends=False, lo=0.4,
              hi=0.85)
    free_gc(t, g)
    check(t, "any slope", exp)


def poly_text_check(t, name, fid, kv, fn):
    """PolyText lines (long items for chunk breaks, deltas, PolyText16)
    over stripes; fn(x, y, old) gives a glyph pixel."""
    asc, desc, _ = t.x.query_font(fid)
    step = max(25, asc + desc + 3)
    s16 = "16-bit PolyText"
    lines = [(4, 20, [(0, "".join(chr(33 + (i * 7) % 94)
                                  for i in range(64)))]),
             (9, 20 + step, [(0, "PolyText"), (8, "chunk"), (-3, "break"),
                             (15, "transparent?"), (2, "x" * 20)]),
             (3, 20 + 2 * step,
              [(0, "The quick brown fox jumps over the lazy dog " * 2)])]
    mask = text_mask(t, lines + [(5, 20 + 3 * step, [(0, s16)])], fid)
    stripes(t)
    before = grab(t)
    g = newgc(t, font=fid, **kv)
    for x0, y0, items in lines:
        t.x.poly_text(t.win, g, x0, y0, items)
    t.x.req(75, 0, t.x.pack("IIhh", t.win, g, 5, 20 + 3 * step)
            + bytes([len(s16), 0]) + b"".join(b"\0" + ch.encode()
                                              for ch in s16))
    free_gc(t, g)
    exp = [[fn(xx, yy, before[yy][xx]) if mask[yy][xx] else before[yy][xx]
            for xx in range(W)] for yy in range(H)]
    if not sum(map(sum, mask)):
        t.bad.append(name + " (no glyph pixels)")
    check(t, name, exp)


def big_font(t):
    """A font over 32 pixels high or 29 wide (the large-glyph path)."""
    best = None
    for n in t.x.list_fonts("*", 3000):
        f = n.split("-")
        if len(f) == 15 and f[7].isdigit() and 34 <= int(f[7]) <= 60:
            if best is None or int(f[7]) < int(best.split("-")[7]):
                best = n
    if best:
        fid = t.x.open_font(best)
        if fid:
            print("large font %s" % best)
            return fid
    print("no font over 32 pixels high; large-glyph path not checked")
    return None


@unseen((255, 255, 220), "PolyText over stripes, glyph backgrounds must stay "
        "transparent across chunk breaks (03B7): fixed font, then a font over "
        "32 pixels (large-glyph path) if the server has one")
def t_text_03B7_d14(t):
    if not t.font:
        return "no font"
    red = t.c["red"]
    poly_text_check(t, "PolyText 21B0/03B7", t.font, dict(foreground=red),
                    lambda xx, yy, old: red)
    big = big_font(t)
    if big:
        poly_text_check(t, "PolyText large glyphs", big, dict(foreground=red),
                        lambda xx, yy, old: red)


@unseen((255, 255, 220), "tiled, stippled and opaque-stippled PolyText "
        "(639C/239E): 8x8 and 7x5 patterns at odd origins")
def t_text_239E_c3688(t):
    if not t.font:
        return "no font"
    c = t.c
    for style, size in ((1, (8, 8)), (2, (8, 8)), (3, (8, 8)), (1, (7, 5)),
                        (2, (7, 5)), (3, (6, 3))):
        kv, fn, pm = pattern(t, style, size, c["blue"], c["yellow"], (3, 1))
        poly_text_check(t, "PolyText fill %d %dx%d" % ((style,) + size),
                        t.font, kv, lambda xx, yy, old: (
                            fn(xx, yy) if fn(xx, yy) is not None else old))
        free_pixmap(t, pm)


def poly_shapes(t, convex):
    x, w, c = t.x, t.win, t.c
    exp = grab(t)
    g = newgc(t)
    if convex:
        polys = [[(20, 20), (120, 30), (60, 110)],
                 [(140, 20), (150, 110), (230, 60)],
                 [(250, 20), (380, 20), (350, 60), (270, 60)],
                 [(260, 80), (390, 70), (330, 120)],
                 [(20, 140), (30, 140), (25, 150)],
                 [(50, 140), (200, 150), (180, 240), (70, 220)],
                 [(220, 150), (300, 140), (290, 165)],
                 [(320, 140), (395, 200), (330, 290)],
                 [(-20, 250), (60, 240), (40, 320)],
                 [(100, 250), (200, 260), (150, 295)]]
        shape, rule = 2, (False,) * len(polys)
    else:
        polys = [star(80, 70, 60, 5, 2), star(220, 70, 60, 5, 2),
                 [(270, 20), (390, 120), (390, 20), (270, 120)],
                 [(30, 150), (200, 150), (200, 170), (240, 200), (200, 240),
                  (200, 220), (30, 220), (80, 185)],
                 [(260, 140), (390, 140), (390, 290), (350, 160), (320, 290),
                  (290, 160), (260, 290)],
                 [(-30, 240), (120, 250), (40, 330)]]
        shape, rule = 0, (False, True, False, False, False, False)
    for i, pts in enumerate(polys):
        col = t.cycle[i % 6]
        x.change_gc(g, foreground=col, fill_rule=int(rule[i]))
        x.fill_poly(w, g, pts, shape)
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        mshape(t, exp, lambda px, py, p=pts, r=rule[i]: in_poly(px, py, p, r),
               (min(xs), min(ys), max(xs) + 1, max(ys) + 1), col, lo=0.8,
               hi=1.25)
    free_gc(t, g)
    check(t, "FillPolygon %s" % ("Convex" if convex else "Complex"), exp)


@unseen((255, 240, 220), "Complex polygons: EvenOdd and Winding pentagrams, "
        "bow tie, arrow, comb, clipped triangle (trapezoids 608F/2090)")
def t_poly_2090_dB(t):
    poly_shapes(t, False)


@unseen((255, 240, 220), "Convex polygons: triangles with the middle vertex "
        "left and right, quads, slivers, clipped (639C/239D)")
def t_poly_239D_dD(t):
    poly_shapes(t, True)


@unseen((240, 240, 240), "tiled and stippled polygons (639C/239F), shape "
        "taken from the same polygon drawn solid")
def t_poly_239F_dC(t):
    x, w, c = t.x, t.win, t.c
    polys = [star(90, 80, 70, 5, 2), [(200, 20), (380, 40), (300, 140)],
             [(20, 170), (200, 160), (220, 290), (40, 280)],
             [(240, 170), (390, 290), (390, 170), (240, 290)]]
    for style, size in ((1, (8, 8)), (1, (16, 4)), (2, (8, 8)), (3, (8, 8)),
                        (1, (7, 5))):
        kv, fn, pm = pattern(t, style, size, c["red"], c["yellow"], (5, 2))
        g = newgc(t, foreground=c["blue"])
        gp = newgc(t, **kv)
        selfref(t, "FillPolygon fill %d %dx%d" % ((style,) + size),
                lambda: [x.fill_poly(w, g, p, 0) for p in polys],
                lambda: [x.fill_poly(w, gp, p, 0) for p in polys], fn)
        free_gc(t, g)
        free_gc(t, gp)
        free_pixmap(t, pm)


def pattern_rects(t, sizes):
    x, w, c = t.x, t.win, t.c
    stripes(t)
    exp = grab(t)
    for row, style in enumerate((1, 2, 3)):
        for col, size in enumerate(sizes):
            org = (col * 3 + 1, row * 2 + col)
            kv, fn, pm = pattern(t, style, size, c["black"], c["white"], org)
            g = newgc(t, **kv)
            r = [(5 + 78 * col, 5 + 98 * row, 70, 45),
                 (8 + 78 * col + row, 55 + 98 * row, 33 + col, 40)]
            x.rects(w, g, r, fill=True)
            for rr in r:
                mrect(t, exp, *rr, fn)
            free_gc(t, g)
            free_pixmap(t, pm)
    check(t, "tiles/stipples %s" % " ".join("%dx%d" % s for s in sizes), exp)


@unseen((255, 255, 255), "rows tiled, stippled, opaque-stippled rects; "
        "columns 2x2, 4x4, 8x8, 16x16, 16x4 patterns at shifted origins")
def t_tile_03B2_d4(t):
    pattern_rects(t, [(2, 2), (4, 4), (8, 8), (16, 16), (16, 4)])


@unseen((255, 255, 255), "rows tiled, stippled, opaque-stippled rects; "
        "columns 7x5, 13x11, 3x17, 1x1, 33x2 patterns (odd pitches)")
def t_tile_6010_d10(t):
    pattern_rects(t, [(7, 5), (13, 11), (3, 17), (1, 1), (33, 2)])


@unseen((240, 240, 240), "tiled and stippled FillSpans (filled arcs, wide "
        "lines), shape taken from the same request drawn solid")
def t_spans_6010_d0(t):
    x, w, c = t.x, t.win, t.c
    a = 360 * 64
    for style, size in ((1, (8, 8)), (2, (8, 8)), (3, (8, 8)), (1, (7, 5)),
                        (2, (5, 3))):
        kv, fn, pm = pattern(t, style, size, c["red"], c["yellow"], (1, 4))

        def draw(gc):
            x.arcs(w, gc, [(10, 10, 120, 120, 0, a),
                           (150, 20, 100, 60, 20 * 64, 250 * 64)], True)
            x.change_gc(gc, line_width=9)
            x.segments(w, gc, [(20, 160, 380, 200), (300, 20, 330, 280)])
            x.change_gc(gc, line_width=0)

        g = newgc(t, foreground=c["blue"])
        gp = newgc(t, **kv)
        selfref(t, "FillSpans fill %d %dx%d" % ((style,) + size),
                lambda: draw(g), lambda: draw(gp), fn)
        free_gc(t, g)
        free_gc(t, gp)
        free_pixmap(t, pm)


@unseen((200, 220, 255), "CopyPlane of a 67x45 bitmap: whole, sub-area, "
        "GXxor, clipped at the window edge, plane 2 of an 8-bit pixmap, and "
        "into a pixmap read back with GetImage")
def t_copyplane_2014_dE(t):
    x, w, c = t.x, t.win, t.c
    bits = stip_bits(67, 45)
    bits = [[b ^ ((xx // 9 + yy // 7) & 1) for xx, b in enumerate(r)]
            for yy, r in enumerate(bits)]
    pm = pixmap_of(t, bits, 1)
    pix8 = [[(xx * 5 + yy * 3) & t.m for xx in range(40)] for yy in range(30)]
    p8 = pixmap_of(t, pix8)
    pl = 4 if x.depth >= 3 else 1
    stripes(t)
    exp = grab(t)
    g = newgc(t)
    ops = [(pm, 0, 0, 11, 10, 67, 45, 1, c["red"], c["yellow"], 3, bits),
           (pm, 5, 3, 150, 13, 50, 30, 1, c["blue"], c["white"], 3, bits),
           (pm, 0, 0, 251, 10, 67, 45, 1, c["black"], c["white"], 6, bits),
           (pm, 2, 1, -9, 100, 60, 40, 1, c["green"], c["black"], 3, bits),
           (pm, 0, 0, 370, 120, 67, 45, 1, c["magenta"], c["cyan"], 3, bits),
           (p8, 0, 0, 100, 120, 40, 30, pl, c["black"], c["yellow"], 3,
            [[(v & pl) != 0 for v in r] for r in pix8])]
    for src, sx, sy, dx, dy, ww, hh, plane, fg, bg, fn, b in ops:
        x.change_gc(g, foreground=fg, background=bg, function=fn)
        x.copy_plane(src, w, g, sx, sy, dx, dy, ww, hh, plane)
        mrect(t, exp, dx, dy, ww, hh,
              lambda xx, yy: fg if b[yy - dy + sy][xx - dx + sx] else bg, fn)
    check(t, "CopyPlane to window", exp)
    dst = pixmap_of(t, [[c["white"]] * 80 for _ in range(50)])
    pexp = [[c["white"]] * 80 for _ in range(50)]
    x.change_gc(g, foreground=c["red"], background=c["blue"], function=3)
    x.copy_plane(pm, dst, g, 0, 0, 7, 3, 67, 45, 1)
    mrect(t, pexp, 7, 3, 67, 45,
          lambda xx, yy: c["red"] if bits[yy - 3][xx - 7] else c["blue"])
    check(t, "CopyPlane to pixmap", pexp, d=dst)
    for p in (pm, p8, dst):
        free_pixmap(t, p)
    free_gc(t, g)


@unseen((230, 230, 230), "pixmaps 1024 (pitch 0x400), 203 and 1280 pixels "
        "wide: fills, lines, points, tile near the right end, read back and "
        "copied to the window in rows; pixmap-to-pixmap copies across pitches")
def t_pixmap_d1d2_d7d9(t):
    x, w, c = t.x, t.win, t.c
    stripes(t)
    wexp = grab(t)
    gw = newgc(t)
    pms, exps = {}, {}
    for row, pw in enumerate((1024, 203, 1280)):
        pm = x.create_pixmap(x.depth, pw, 64)
        pms[pw] = pm
        g = newgc(t, pm, foreground=c["white"])
        x.rects(pm, g, [(0, 0, pw, 64)], fill=True)
        ox = pw - 190
        exp = [[c["white"]] * 190 for _ in range(64)]
        rr = [(ox + 3, 2, 50, 30), (ox + 60, 5, 1, 50), (ox + 63, 7, 17, 3),
              (ox + 150, 40, 60, 40)]
        x.change_gc(g, foreground=c["red"])
        x.rects(pm, g, rr, fill=True)
        for rx, ry, rw, rh in rr:
            mrect(t, exp, rx - ox, ry, rw, rh, c["red"])
        segs = [(ox + 5, 40, ox + 55, 40), (ox + 90, 2, ox + 90, 60),
                (ox + 95, 5, ox + 145, 55), (ox + 145, 5, ox + 100, 50)]
        x.change_gc(g, foreground=c["blue"])
        x.segments(pm, g, segs)
        for x1, y1, x2, y2 in segs:
            mline(t, exp, x1 - ox, y1, x2 - ox, y2, c["blue"])
        pp = [(ox + 10 + 2 * i, 50 + i % 5) for i in range(20)]
        x.change_gc(g, foreground=c["black"])
        x.poly(64, pm, g, "hh", pp)
        for px, py in pp:
            mput(t, exp, px - ox, py, c["black"])
        kv, fn, tp = pattern(t, 1, (8, 8), 0, 0, (0, 0))
        x.change_gc(g, **kv)
        x.rects(pm, g, [(ox + 150, 2, 37, 30)], fill=True)
        mrect(t, exp, 150, 2, 37, 30, lambda xx, yy: fn(xx + ox, yy))
        free_gc(t, g)
        free_pixmap(t, tp)
        exps[pw] = exp
        check(t, "pixmap %d drawing" % pw, exp, d=pm, x0=ox)
        x.copy_area(pm, w, gw, ox, 0, 5, 5 + 72 * row, 190, 64)
        for yy in range(64):
            for xx in range(190):
                wexp[5 + 72 * row + yy][5 + xx] = exp[yy][xx]
    x.copy_area(pms[1024], pms[203], gw, 834, 0, 13, 0, 100, 64)
    x.copy_area(pms[203], pms[1280], gw, 13, 10, 1090, 20, 120, 30)
    x.copy_area(pms[1280], w, gw, 1090, 0, 200, 222, 190, 64)
    e203 = [[(exps[1024] if xx < 100 else exps[203])[yy][xx]
             for xx in range(190)] for yy in range(64)]
    check(t, "pixmap 1024 to 203", e203, d=pms[203], x0=13)
    for yy in range(64):
        for xx in range(190):
            v = e203[yy - 10][xx] if 20 <= yy < 50 and xx < 120 \
                else exps[1280][yy][xx]
            wexp[222 + yy][200 + xx] = v
    check(t, "copies to the window", wexp)
    for p in pms.values():
        free_pixmap(t, p)
    free_gc(t, gw)


@unseen((255, 255, 255), "16 columns, one per GC function (clear .. set): "
        "fills, vertical/horizontal/diagonal lines, points, CopyArea, "
        "PolyText and tiled fill over stripes")
def t_gx16_d3_d8_6010(t):
    x, w, c = t.x, t.win, t.c
    src = 0xA6 & t.m
    cols = [(4 + 24 * i, i) for i in range(16)]
    if t.font:
        mask = text_mask(t, [(cx + 2, 173, [(0, "Ab")]) for cx, _ in cols])
    stripes(t, k=3)
    exp = grab(t)
    srcpix = t.gradient(20, 30)
    sp = pixmap_of(t, srcpix)
    kv, tfn, tp = pattern(t, 1, (8, 8), 0, 0, (0, 0))
    g = newgc(t)
    gt = newgc(t, **kv)
    for cx, fn in cols:
        x.change_gc(g, function=fn, foreground=src)
        x.rects(w, g, [(cx, 5, 20, 30)], fill=True)
        mrect(t, exp, cx, 5, 20, 30, src, fn)
        segs = [(cx + 1, 40, cx + 1, 80), (cx + 3, 42, cx + 19, 42),
                (cx + 4, 46, cx + 19, 61), (cx + 19, 64, cx + 4, 79)]
        x.segments(w, g, segs)
        for s in segs:
            mline(t, exp, *s, src, fn)
        pp = [(cx + 2 * k, 84 + k % 3) for k in range(10)]
        x.poly(64, w, g, "hh", pp)
        for p in pp:
            mput(t, exp, *p, src, fn)
        x.copy_area(sp, w, g, 0, 0, cx, 95, 20, 30)
        mrect(t, exp, cx, 95, 20, 30, lambda xx, yy: srcpix[yy - 95][xx - cx],
              fn)
        x.change_gc(gt, function=fn)
        x.rects(w, gt, [(cx, 130, 20, 25)], fill=True)
        mrect(t, exp, cx, 130, 20, 25, tfn, fn)
        if t.font:
            x.poly_text(w, g, cx + 2, 173, [(0, "Ab")])
        x.change_gc(g, line_width=3)
        x.segments(w, g, [(cx + 10, 190, cx + 10, 290)])
        x.change_gc(g, line_width=0)
    if t.font:
        for cx, fn in cols:
            for yy in range(158, 185):
                for xx in range(cx, cx + 24):
                    if mask[yy][xx]:
                        mput(t, exp, xx, yy, src, fn)
    for cx, fn in cols:
        mrect(t, exp, cx + 9, 190, 3, 100, src, fn)
    check(t, "GC functions", exp)
    free_gc(t, g)
    free_gc(t, gt)
    free_pixmap(t, sp)
    free_pixmap(t, tp)


@unseen((255, 255, 255), "plane masks 0x0F, 0xF0, 0x55, 0x01, 0x80, 0x3C "
        "(columns) on fills, lines, CopyArea, PolyText, tiled fill, "
        "CopyPlane and GXxor fill (rows)")
def t_planemask_d3_d8(t):
    x, w, c = t.x, t.win, t.c
    pms = [v & t.m for v in (0x0F, 0xF0, 0x55, 0x01, 0x80, 0x3C)]
    cols = [(5 + 65 * i, pm) for i, pm in enumerate(pms)]
    if t.font:
        mask = text_mask(t, [(cx + 2, 160, [(0, "planes")]) for cx, _ in cols])
    stripes(t, k=4)
    exp = grab(t)
    srcpix = t.gradient(60, 25)
    sp = pixmap_of(t, srcpix)
    bits = stip_bits(60, 25)
    bp = pixmap_of(t, bits, 1)
    kv, tfn, tp = pattern(t, 1, (4, 4), 0, 0, (0, 0))
    g = newgc(t)
    gt = newgc(t, **kv)
    fg = 0xA5 & t.m
    for cx, pm in cols:
        x.change_gc(g, plane_mask=pm, foreground=fg, background=0, function=3)
        x.rects(w, g, [(cx, 5, 60, 30)], fill=True)
        mrect(t, exp, cx, 5, 60, 30, fg, 3, pm)
        segs = [(cx, 40, cx + 59, 40), (cx + 30, 42, cx + 30, 80),
                (cx, 45, cx + 25, 70), (cx + 59, 45, cx + 35, 69)]
        x.segments(w, g, segs)
        for s in segs:
            mline(t, exp, *s, fg, 3, pm)
        x.copy_area(sp, w, g, 0, 0, cx, 85, 60, 25)
        mrect(t, exp, cx, 85, 60, 25, lambda xx, yy: srcpix[yy - 85][xx - cx],
              3, pm)
        if t.font:
            x.poly_text(w, g, cx + 2, 160, [(0, "planes")])
        x.change_gc(gt, plane_mask=pm)
        x.rects(w, gt, [(cx, 115, 60, 25)], fill=True)
        mrect(t, exp, cx, 115, 60, 25, tfn, 3, pm)
        x.change_gc(g, background=c["white"] ^ fg)
        x.copy_plane(bp, w, g, 0, 0, cx, 175, 60, 25, 1)
        mrect(t, exp, cx, 175, 60, 25, lambda xx, yy: fg if bits[yy - 175][
            xx - cx] else c["white"] ^ fg, 3, pm)
        x.change_gc(g, function=6, foreground=t.m)
        x.rects(w, g, [(cx, 210, 60, 30)], fill=True)
        mrect(t, exp, cx, 210, 60, 30, t.m, 6, pm)
    if t.font:
        for cx, pm in cols:
            for yy in range(145, 172):
                for xx in range(cx, cx + 65):
                    if mask[yy][xx]:
                        mput(t, exp, xx, yy, fg, 3, pm)
    check(t, "plane masks", exp)
    free_gc(t, g)
    free_gc(t, gt)
    for p in (sp, bp, tp):
        free_pixmap(t, p)


@unseen((220, 220, 255), "clip lists: GC clip of four boxes at origin 7,5 "
        "then two child windows clipping the parent: fills, lines, text, "
        "tile, CopyArea and rectangular polygons")
def t_clip_0050_list(t):
    x, w, c = t.x, t.win, t.c
    boxes = [(10, 10, 100, 60), (150, 5, 30, 200), (40, 120, 90, 90),
             (220, 150, 160, 40)]
    if t.font:
        mask = text_mask(t, [(5, 90 + 25 * i, [(0, "clipped text " * 4)])
                             for i in range(3)])
    stripes(t)
    exp = grab(t)
    srcpix = t.gradient(120, 80)
    sp = pixmap_of(t, srcpix)
    kv, tfn, tp = pattern(t, 1, (8, 8), 0, 0, (0, 0))

    def ops(g, gt, inside):
        def put(xx, yy, s):
            if inside(xx, yy):
                mput(t, exp, xx, yy, s)
        x.change_gc(g, foreground=c["red"])
        x.rects(w, g, [(0, 0, 200, 50)], fill=True)
        for yy in range(50):
            for xx in range(200):
                put(xx, yy, c["red"])
        x.change_gc(g, foreground=c["black"])
        segs = [(0, 55, 399, 55), (160, 0, 160, 299), (0, 60, 239, 299),
                (399, 100, 200, 299)]
        x.segments(w, g, segs)
        for s in segs:
            for px, py in hvd(*s):
                put(px, py, c["black"])
        if t.font:
            for i in range(3):
                x.poly_text(w, g, 5, 90 + 25 * i, [(0, "clipped text " * 4)])
            for yy in range(H):
                for xx in range(W):
                    if mask[yy][xx]:
                        put(xx, yy, c["black"])
        x.rects(w, gt, [(30, 150, 370, 50)], fill=True)
        for yy in range(150, 200):
            for xx in range(30, 400):
                put(xx, yy, tfn(xx, yy))
        x.copy_area(sp, w, g, 0, 0, 100, 200, 120, 80)
        for yy in range(200, 280):
            for xx in range(100, 220):
                put(xx, yy, srcpix[yy - 200][xx - 100])
        x.change_gc(g, foreground=c["green"])
        x.fill_poly(w, g, [(240, 60), (395, 60), (395, 140), (240, 140)], 2)
        for yy in range(60, 140):
            for xx in range(240, 395):
                put(xx, yy, c["green"])

    g = newgc(t)
    gt = newgc(t, **kv)
    for gc in (g, gt):
        x.set_clip_rects(gc, 7, 5, boxes)
    ops(g, gt, lambda xx, yy: any(bx + 7 <= xx < bx + 7 + bw and
                                  by + 5 <= yy < by + 5 + bh
                                  for bx, by, bw, bh in boxes))
    check(t, "GC clip rectangles", exp)
    free_gc(t, g)
    free_gc(t, gt)
    kids = [(60, 30, 80, 150, c["yellow"]), (250, 100, 120, 60, c["cyan"])]
    for kx, ky, kw, kh, kb in kids:
        kid = x.alloc_id()
        x.req(1, 0, x.pack("IIhhHHHHII", kid, w, kx, ky, kw, kh, 0, 1, 0,
                           0x2) + x.pack("I", kb))
        x.req(8, 0, x.pack("I", kid))
    x.sync()
    exp = grab(t)
    g = newgc(t)
    gt = newgc(t, **kv)
    ops(g, gt, lambda xx, yy: not any(kx <= xx < kx + kw and ky <= yy < ky + kh
                                      for kx, ky, kw, kh, _ in kids))
    check(t, "child window clip", exp)
    free_gc(t, g)
    free_gc(t, gt)
    free_pixmap(t, sp)
    free_pixmap(t, tp)



def tall_fonts(t, n=3):
    """The default font plus fonts whose tallest glyph rises above the
    font ascent (their glyph cells start above the ImageText box)."""
    out = [t.font] if t.font else []
    for name in t.x.list_fonts("-*-*-*-r-*-*-*-*-*-*-*-*-iso8859-1", 400):
        if len(out) > n:
            break
        f = name.split("-")
        if len(f) != 15 or not f[7].isdigit() or not 10 <= int(f[7]) <= 32:
            continue
        fid = t.x.open_font(name)
        if not fid:
            continue
        q = t.x.query_font(fid)
        if q and max(v[3] for v in q[2].values()) > q[0]:
            print("font %s: ascent %d, glyphs up to %d" %
                  (name, q[0], max(v[3] for v in q[2].values())))
            out.append(fid)
    return out


@unseen((255, 255, 255), "a 1-pixel line right above (and below) the "
        "ImageText / PolyText box (title bar highlight): the text must not "
        "touch it, for the default font and fonts with glyphs taller than "
        "the font ascent")
def t_text_box_line(t):
    x, w, c = t.x, t.win, t.c
    fonts = tall_fonts(t)
    if not fonts:
        return "no font"
    stripes(t)
    exp = [[None] * W for _ in range(H)]
    y = 4
    for fid in fonts:
        asc, desc, chars = x.query_font(fid)
        s = "".join(chr(k) for k in range(33, 127)
                    if k in chars and chars[k][3] <= asc
                    and chars[k][4] <= desc)[:40]
        g = newgc(t, font=fid, foreground=c["black"], background=c["yellow"])
        gl = newgc(t, foreground=c["green"])
        for image in (True, False):
            if y + asc + desc + 2 > H:
                break
            x.segments(w, gl, [(0, y, W - 1, y),
                               (0, y + 1 + asc + desc, W - 1,
                                y + 1 + asc + desc)])
            if image:
                x.image_text(w, g, 3, y + 1 + asc, s)
            else:
                x.poly_text(w, g, 3, y + 1 + asc, [(0, s)])
            for yy in (y, y + 1 + asc + desc):
                for xx in range(W):
                    exp[yy][xx] = c["green"]
            y += asc + desc + 6
        free_gc(t, g)
        free_gc(t, gl)
    check(t, "line above and below the text box", exp)

CAP_X, CAP_Y, CAP_PAD = 8, 8, 6


def wrap(s, cols):
    out, line = [], ""
    for word in s.split():
        if line and len(line) + 1 + len(word) > cols:
            out.append(line)
            line = ""
        while len(word) > cols:
            out.append(word[:cols])
            word = word[cols:]
        line = line + " " + word if line else word
    return out + [line] if line else out


def caption_open(x, t, name, expect):
    """Black-on-white window at the top left, clear of the test window:
    the test name, a rule, then the expect text. Its content depends only
    on the test, so every run draws the same pixels. Returns the window id
    or None."""
    if not t.font or t.cap_font is None:
        return None
    asc, desc, cw = t.cap_font
    cap_w = t.wx - 2 * CAP_X
    if cap_w < 160:
        print("caption: no room left of the test window")
        return None
    cols = (cap_w - 2 * CAP_PAD) // cw
    lh = asc + desc
    rows = wrap("expect: " + expect, cols)
    rows = rows[:max(0, (t.wy - 2 * CAP_Y - 4 * CAP_PAD) // lh - 1)]
    cap_h = 4 * CAP_PAD + lh * (1 + len(rows))
    cw_id = x.alloc_id()
    x.req(1, 0, x.pack("IIhhHHHHII", cw_id, x.root, CAP_X, CAP_Y, cap_w, cap_h,
                       1, 1, 0, 0x2 | 0x8 | 0x200 | 0x800)
          + x.pack("IIII", t.c["white"], t.c["black"], 1, 0x8000))
    x.req(8, 0, x.pack("I", cw_id))
    deadline = time.time() + 3
    try:
        while x.handle(x.read_packet(deadline - time.time())) != 12:
            pass
    except TimeoutError:
        print("caption: no Expose within 3 s; drawing anyway")
    g = x.create_gc(cw_id, foreground=t.c["black"], background=t.c["white"],
                    font=t.font)
    y = CAP_PAD + asc
    x.image_text(cw_id, g, CAP_PAD, y, ("test " + name)[:cols])
    y += desc + CAP_PAD
    x.segments(cw_id, g, [(CAP_PAD, y, cap_w - CAP_PAD - 1, y)])
    y += CAP_PAD + asc
    for r in rows:
        x.image_text(cw_id, g, CAP_PAD, y, r)
        y += lh
    x.req(60, 0, x.pack("I", g))
    x.sync()
    return cw_id


def run_one(x, t, name, hold):
    fn, bg, expect = TESTS[name]
    print("=== %s\nexpect: %s" % (name, expect))
    cap = caption_open(x, t, name, expect) if t.caption else None
    t.name, t.bad, t.need = name, [], []
    nbad = len(x.bad)
    t.win = w = x.alloc_id()
    # back pixel, border pixel, override-redirect, event mask
    # (Exposure | StructureNotify)
    x.req(1, 0, x.pack("IIhhHHHHII", w, x.root, t.wx, t.wy, W, H, 1, 1, 0,
                       0x2 | 0x8 | 0x200 | 0x800)
          + x.pack("IIII", x.alloc_color(*bg), x.black, 1, 0x8000 | 0x20000))
    title = ("xexercise " + name).encode()
    x.req(18, 0, x.pack("IIIB3xI", w, ATOM_WM_NAME, ATOM_STRING, 8,
                        len(title)) + title)
    x.req(8, 0, x.pack("I", w))
    deadline = time.time() + 3
    try:
        while x.handle(x.read_packet(deadline - time.time())) != 12:
            pass
    except TimeoutError:
        print("no Expose within 3 s; drawing anyway")
    kv = dict(foreground=t.c["black"], background=t.c["white"])
    if t.font:
        kv["font"] = t.font
    t.gc = x.create_gc(w, **kv)

    fail = fn(t)
    if t.bad and not fail:
        fail = "mismatch in " + ", ".join(t.bad)
    x.sync()
    print("drawn; holding %g s" % hold)
    end = time.time() + hold
    try:
        while time.time() < end:
            x.handle(x.read_packet(end - time.time()))
    except TimeoutError:
        pass
    x.req(60, 0, x.pack("I", t.gc))
    x.req(4, 0, x.pack("I", w))
    if cap:
        x.req(4, 0, x.pack("I", cap))
    x.sync()
    if len(x.bad) > nbad:
        fail = (fail + "; " if fail else "") + "%d protocol error(s)" % (
            len(x.bad) - nbad)
    if fail:
        print("FAIL %s: %s" % (name, fail))
        return False
    print("OK %s" % name)
    return True


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("target", nargs="?", help="HOST:DISPLAY")
    ap.add_argument("--test", help="test name, comma-separated names, or "
                    "'unseen' for every engine path test")
    ap.add_argument("--hold", type=float, default=20,
                    help="seconds to keep the window up (default 20)")
    ap.add_argument("--step", type=float, default=0.2,
                    help="pause between scroll/move steps (default 0.2)")
    ap.add_argument("--msb", action="store_true",
                    help="use MSB-first client byte order")
    ap.add_argument("--fontdir",
                    help="dec_fonts: local copy of the served font directory")
    ap.add_argument("--fontpath", default="//tftp/10.0.9.1/vxt/fonts/dec/"
                    "fonts.dir", help="dec_fonts: font path element to add")
    ap.add_argument("--no-caption", dest="caption", action="store_false",
                    help="no caption window (test name and expected "
                    "drawing, top left)")
    ap.add_argument("--list", action="store_true", help="list tests")
    a = ap.parse_args()
    if a.list:
        for name in sorted(TESTS):
            print("%-18s %s" % (name, TESTS[name][2]))
        return 0
    if not a.target or not a.test:
        ap.error("HOST:DISPLAY and --test are required")
    names = UNSEEN if a.test == "unseen" else a.test.split(",")
    for n in names:
        if n not in TESTS:
            ap.error("unknown test %r (see --list)" % n)

    host, _, disp = a.target.partition(":")
    try:
        x = X(host or "localhost", int(disp.split(".")[0] or 0), a.msb)
    except (XError, OSError) as e:
        print("connect failed:", e)
        return 2
    print("server %r release %d, screen %dx%d depth %d, image %s, bitmap %s, "
          "unit/pad %d/%d" % (x.vendor, x.release, x.sw, x.sh, x.depth,
                              "MSB" if x.image_order else "LSB",
                              "MSB" if x.bitmap_order else "LSB",
                              x.scan_unit, x.scan_pad))

    t = Ctx()
    t.x, t.step = x, a.step
    t.m = (1 << x.depth) - 1
    t.fontdir, t.fontpath = a.fontdir, a.fontpath
    t.c = {n: x.alloc_color(*rgb) for n, rgb in (
        ("black", (0, 0, 0)), ("white", (255, 255, 255)),
        ("red", (255, 0, 0)), ("green", (0, 160, 0)), ("blue", (0, 0, 255)),
        ("yellow", (255, 255, 0)), ("cyan", (0, 255, 255)),
        ("magenta", (255, 0, 255)))}
    t.cycle = [t.c[n] for n in ("red", "green", "blue", "yellow", "cyan",
                                "magenta", "black", "white")]
    ramp = [x.alloc_color(v, v, v) for v in range(0, 256, 17)]
    t.gradient = lambda w, h: [[ramp[(xx + yy) * 16 // (w + h)]
                                for xx in range(w)] for yy in range(h)]
    t.wx, t.wy = max(0, min(WIN_X, x.sw - W - 4)), max(0, min(WIN_Y,
                                                               x.sh - H - 4))
    t.font = x.open_font("fixed")
    if t.font is None:
        fnames = x.list_fonts("*", 1)
        t.font = x.open_font(fnames[0]) if fnames else None
        print("'fixed' unavailable; fallback %s" % (fnames[:1],))
    t.caption, t.cap_font = a.caption, None
    if t.caption and t.font:
        q = x.query_font(t.font)
        if q and q[2]:
            t.cap_font = (q[0], q[1], max(v[2] for v in q[2].values()))

    failed = []
    try:
        for n in names:
            if not run_one(x, t, n, a.hold):
                failed.append(n)
    except KeyboardInterrupt:
        print("interrupted")
        return 1
    x.sock.close()
    if len(names) > 1:
        print("%d/%d passed%s" % (len(names) - len(failed), len(names),
                                  "; FAIL " + " ".join(failed) if failed
                                  else ""))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
