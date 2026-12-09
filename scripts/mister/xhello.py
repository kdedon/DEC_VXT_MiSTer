#!/usr/bin/env python3
"""Minimal X11 test client over TCP, standard library only.

Usage: xhello.py HOST[:DISPLAY] [--seconds N] [--query] [--list-fonts N] [--msb]
                 [--events]

--events also selects ButtonRelease, MotionNotify and EnterNotify on the
window; pointer events print window-relative and root coordinates and the
button, to compare where X puts the pointer with where it is drawn.
"""
import argparse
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
          10: "FocusOut", 11: "KeymapNotify", 12: "Expose", 13: "GraphicsExpose",
          14: "NoExpose", 15: "VisibilityNotify", 16: "CreateNotify",
          17: "DestroyNotify", 18: "UnmapNotify", 19: "MapNotify",
          20: "MapRequest", 21: "ReparentNotify", 22: "ConfigureNotify",
          23: "ConfigureRequest", 24: "GravityNotify", 25: "ResizeRequest",
          26: "CirculateNotify", 27: "CirculateRequest", 28: "PropertyNotify",
          29: "SelectionClear", 30: "SelectionRequest", 31: "SelectionNotify",
          32: "ColormapNotify", 33: "ClientMessage", 34: "MappingNotify"}
CLASSES = {0: "StaticGray", 1: "GrayScale", 2: "StaticColor",
           3: "PseudoColor", 4: "TrueColor", 5: "DirectColor"}

ATOM_WM_NAME, ATOM_STRING = 39, 31


def pad4(n):
    return (4 - n % 4) % 4


class XError(Exception):
    pass


class X:
    def __init__(self, host, display, msb):
        self.e = ">" if msb else "<"
        self.sock = socket.create_connection((host, 6000 + display), timeout=10)
        self.sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        self.buf = b""
        self.seq = 0
        self.next_id = 0
        self.errors = []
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
        status = hdr[0]
        major, minor, length = self.unpack("HHH", hdr, 2)
        body = self.recv(length * 4)
        if status != 1:
            what = {0: "Failed", 2: "Authenticate"}.get(status, str(status))
            reason = body[:hdr[1]] if status == 0 else body
            raise XError("connection refused (%s, server protocol %d.%d): %s"
                         % (what, major, minor,
                            reason.rstrip(b"\0").decode("latin-1")))
        (self.release, self.id_base, self.id_mask, _, vlen, self.max_req,
         nscreens, nformats, self.image_order, self.bitmap_order,
         self.scan_unit, self.scan_pad, self.min_kc, self.max_kc) = \
            self.unpack("IIIIHHBBBBBBBB4x", body, 0)
        off = 32
        self.vendor = body[off:off + vlen].decode("latin-1")
        off += vlen + pad4(vlen)
        self.formats = []
        for _ in range(nformats):
            self.formats.append(self.unpack("BBB5x", body, off))
            off += 8
        self.protocol = (major, minor)
        self.screens = []
        for _ in range(nscreens):
            (root, cmap, white, black, inmask, w, h, wmm, hmm, minm, maxm,
             visual, bstore, sunder, depth, ndepths) = \
                self.unpack("IIIIIHHHHHHIBBBB", body, off)
            off += 40
            depths = []
            for _ in range(ndepths):
                d, nvis = self.unpack("BxH4x", body, off)
                off += 8
                vis = []
                for _ in range(nvis):
                    vis.append(self.unpack("IBBHIII4x", body, off))
                    off += 24
                depths.append((d, vis))
            self.screens.append(dict(root=root, cmap=cmap, white=white,
                                     black=black, width=w, height=h, wmm=wmm,
                                     hmm=hmm, visual=visual, depth=depth,
                                     depths=depths, inmask=inmask))
        self.scr = self.screens[0]
        self.shift = (self.id_mask & -self.id_mask).bit_length() - 1

    def print_setup(self):
        print("protocol %d.%d  vendor %r release %d"
              % (self.protocol + (self.vendor, self.release)))
        print("resource-id base 0x%08x mask 0x%08x  max-request-len %d words"
              % (self.id_base, self.id_mask, self.max_req))
        print("image byte order %s, bitmap bit order %s, scanline unit/pad %d/%d,"
              " keycodes %d..%d" % ("MSB" if self.image_order else "LSB",
                                    "MSB" if self.bitmap_order else "LSB",
                                    self.scan_unit, self.scan_pad,
                                    self.min_kc, self.max_kc))
        print("pixmap formats (depth,bpp,pad): %s" % (self.formats,))
        for i, s in enumerate(self.screens):
            print("screen %d: root 0x%x  %dx%d px (%dx%d mm)  depth %d  "
                  "visual 0x%x  colormap 0x%x  white %d black %d"
                  % (i, s["root"], s["width"], s["height"], s["wmm"], s["hmm"],
                     s["depth"], s["visual"], s["cmap"], s["white"],
                     s["black"]))
            for d, vis in s["depths"]:
                for v in vis:
                    if v[0] == s["visual"]:
                        print("  root visual: %s bits/rgb %d entries %d"
                              % (CLASSES.get(v[1], v[1]), v[2], v[3]))
            print("  depths: %s" % ", ".join("%d(%d visuals)" % (d, len(v))
                                             for d, v in s["depths"]))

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
        """Print an event or error packet (32 bytes)."""
        code = pkt[0]
        if code == 0:
            err, seq, val = pkt[1], self.unpack("H", pkt, 2)[0], \
                self.unpack("I", pkt, 4)[0]
            minor, major = self.unpack("HB", pkt, 8)
            self.errors.append((err, seq))
            print("ERROR %s (%d) seq %d value 0x%x request %d.%d"
                  % (ERRORS.get(err, "?"), err, seq, val, major, minor))
            return
        name = EVENTS.get(code & 0x7F, "event%d" % (code & 0x7F))
        seq = self.unpack("H", pkt, 2)[0]
        extra = ""
        if code & 0x7F == 12:
            win, x, y, w, h, cnt = self.unpack("IHHHHH", pkt, 4)
            extra = " win 0x%x %d,%d %dx%d count %d" % (win, x, y, w, h, cnt)
        elif code & 0x7F in (2, 3):
            extra = " detail %d state 0x%x x %d y %d" % (
                pkt[1], self.unpack("H", pkt, 28)[0],
                *self.unpack("hh", pkt, 24))
        elif code & 0x7F in (4, 5, 6, 7, 8):
            win, child = self.unpack("II", pkt, 12)
            rx, ry, ex, ey, state = self.unpack("hhhhH", pkt, 20)
            what = {4: "button %d", 5: "button %d", 6: "hint %d"}.get(
                code & 0x7F, "detail %d") % pkt[1]
            extra = (" win 0x%x child 0x%x win x %d y %d root x %d y %d"
                     " %s state 0x%x" % (win, child, ex, ey, rx, ry, what,
                                         state))
        print("EVENT %s%s seq %d%s" % (name, " (sent)" if code & 0x80 else "",
                                       seq, extra))
        return code & 0x7F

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
            else:
                self.handle(pkt)
                if pkt[0] == 0 and pseq == seq:
                    return None

    def sync(self):
        """GetInputFocus round trip; returns errors seen since last sync."""
        before = len(self.errors)
        r = self.reply(self.req(43, 0, b""))
        if r is None:
            raise XError("GetInputFocus failed")
        return self.errors[before:], self.unpack("I", r, 8)[0], r[1]

    def list_fonts(self, pattern, n):
        p = pattern.encode()
        r = self.reply(self.req(49, 0, self.pack("HH", n, len(p)) + p))
        if r is None:
            return []
        count = self.unpack("H", r, 8)[0]
        names, off = [], 32
        for _ in range(count):
            ln = r[off]
            names.append(r[off + 1:off + 1 + ln].decode("latin-1"))
            off += 1 + ln
        return names

    def open_font(self, name):
        fid = self.alloc_id()
        n = name.encode()
        seq = self.req(45, 0, self.pack("IHxx", fid, len(n)) + n)
        errs, _, _ = self.sync()
        return None if any(s == seq for _, s in errs) else fid


def draw(x, win, gc):
    pts = [(20, 150), (80, 100), (140, 160), (200, 90), (280, 140)]
    x.req(70, 0, x.pack("II", win, gc) + x.pack("hhHH", 20, 20, 120, 50))
    x.req(65, 0, x.pack("II", win, gc)
          + b"".join(x.pack("hh", *p) for p in pts))
    text = b"Hello from MiSTer"
    x.req(76, len(text), x.pack("IIhh", win, gc, 20, 185) + text)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("target", help="HOST[:DISPLAY[.SCREEN]]")
    ap.add_argument("--seconds", type=float, default=30)
    ap.add_argument("--query", action="store_true",
                    help="print setup info only")
    ap.add_argument("--list-fonts", type=int, metavar="N",
                    help="print first N font names")
    ap.add_argument("--msb", action="store_true",
                    help="use MSB-first byte order (default LSB)")
    ap.add_argument("--events", action="store_true",
                    help="also print button release, motion and enter events")
    a = ap.parse_args()

    host, _, disp = a.target.partition(":")
    display = int(disp.split(".")[0]) if disp else 0
    try:
        x = X(host or "localhost", display, a.msb)
    except XError as e:
        print(e)
        return 1
    x.print_setup()
    if a.list_fonts:
        for name in x.list_fonts("*", a.list_fonts):
            print("font:", name)
    if a.query or a.list_fonts:
        return 0

    s = x.scr
    win = x.alloc_id()
    # back pixel, border pixel, event mask (KeyPress|ButtonPress|Exposure|
    # StructureNotify; --events: ButtonRelease|EnterWindow|PointerMotion)
    evmask = 0x1 | 0x4 | 0x8000 | 0x20000
    if a.events:
        evmask |= 0x8 | 0x10 | 0x40
    x.req(1, 0, x.pack("IIhhHHHHII", win, s["root"], 50, 50, 300, 200, 2, 1,
                       0, 0x2 | 0x8 | 0x800)
          + x.pack("III", s["white"], s["black"], evmask))
    title = b"VXT on MiSTer"
    x.req(18, 0, x.pack("IIIB3xI", win, ATOM_WM_NAME, ATOM_STRING, 8,
                        len(title)) + title)
    x.req(8, 0, x.pack("I", win))

    font = x.open_font("fixed")
    if font is None:
        names = x.list_fonts("*", 1)
        print("'fixed' unavailable; fallback:", names[:1])
        font = x.open_font(names[0]) if names else None
    print("font id:", hex(font) if font else None)

    gc = x.alloc_id()
    mask, vals = 0x4 | 0x8, [s["black"], s["white"]]
    if font:
        mask |= 0x4000
        vals.append(font)
    x.req(55, 0, x.pack("III", gc, win, mask) + x.pack("I" * len(vals), *vals))
    draw(x, win, gc)
    errs, focus, revert = x.sync()
    print("GetInputFocus ok: focus 0x%x revert %d; errors so far: %d"
          % (focus, revert, len(x.errors)))

    end = time.time() + a.seconds
    try:
        while time.time() < end:
            try:
                pkt = x.read_packet(end - time.time())
            except TimeoutError:
                break
            if pkt[0] == 1:
                continue
            if x.handle(pkt) == 12:
                draw(x, win, gc)
    except KeyboardInterrupt:
        pass
    x.req(4, 0, x.pack("I", win))
    x.sync()
    x.sock.close()
    print("done; %d error(s)" % len(x.errors))
    return 1 if x.errors else 0


if __name__ == "__main__":
    sys.exit(main())
