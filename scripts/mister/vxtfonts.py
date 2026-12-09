#!/usr/bin/env python3
"""Unpack the VXT V2.1 InfoServer font set into a TFTP font directory.

Usage:
  python3 vxtfonts.py VXT_V2_1.FNT OUTDIR

VXT_V2_1.FNT ("VXT 2000 Font File Format V2.0") is read by the terminal
only over LASTport.  Its layout: the longword at offset 4 (little-endian) is
the offset of a text directory of "<hex offset>.pcf.Z <font name>" lines;
each font is a little-endian length followed by compress(1) data.  This
writes every font as an uncompressed <hex offset>.pcf plus a fonts.dir
listing all names (a file can have several), skipping fonts that do not
decompress.  Serve OUTDIR as <--dir>/vxt/fonts/dec and use the font path
element //tftp/10.0.9.1/vxt/fonts/dec/fonts.dir.
"""
import os
import re
import struct
import sys


def unlzw(d):
    """Decode compress(1) data; raises ValueError on a corrupt stream."""
    if d[:2] != b"\x1f\x9d":
        raise ValueError("not compress data")
    maxbits, block = d[2] & 0x1F, d[2] & 0x80
    tab = [bytes([i]) for i in range(256)] + ([b""] if block else [])
    out, prev = bytearray(), None
    pos = start = 24
    nbits, total = 9, len(d) * 8
    while pos + nbits <= total:
        v = int.from_bytes(d[pos // 8:pos // 8 + 3], "little") >> (pos % 8)
        code = v & ((1 << nbits) - 1)
        pos += nbits
        if block and code == 256:
            # codes come in groups of 8; a clear skips the rest of its group
            g = nbits * 8
            pos = start + (pos - start + g - 1) // g * g
            del tab[257:]
            nbits, prev, start = 9, None, pos
            continue
        if code < len(tab):
            e = tab[code]
        elif code == len(tab) and prev is not None:
            e = prev + prev[:1]
        else:
            raise ValueError("bad code %d after %d bytes" % (code, len(out)))
        out += e
        if prev is not None and len(tab) < 1 << maxbits:
            tab.append(prev + e[:1])
        prev = e
        if len(tab) >= 1 << nbits and nbits < maxbits:
            g = nbits * 8
            pos = start + (pos - start + g - 1) // g * g
            nbits, start = nbits + 1, pos
    return bytes(out)


FONT_FILE = re.compile(r"[0-9a-fA-F]{1,8}\.pcf\.Z")


def unpack(d, out):
    """Write the fonts of font file data d to out: (fonts, names written,
    skipped entries)."""
    off = struct.unpack_from("<I", d, 4)[0]
    end = d.find(b"\0", off)
    lines = d[off:end if end >= 0 else len(d)].decode("latin-1").split("\n")
    ents, bad = [], []
    for line in lines:
        f, _, name = line.strip().partition(" ")
        if not name or f.startswith("ffffffff"):
            continue
        if FONT_FILE.fullmatch(f):
            ents.append((f, name.strip()))
        else:
            bad.append("%r (bad directory line)" % line.strip()[:40])
    os.makedirs(out, exist_ok=True)
    good = set()
    for f in sorted({f for f, _ in ents}):
        o = int(f.split(".")[0], 16)
        try:
            n = struct.unpack_from("<I", d, o)[0]
            pcf = unlzw(d[o + 4:o + 4 + n])
        except (ValueError, struct.error) as e:
            bad.append("%s (%s)" % (f, e))
            continue
        if pcf[:4] != b"\x01fcp":
            bad.append("%s (not PCF)" % f)
            continue
        with open(os.path.join(out, f[:-2]), "wb") as fh:
            fh.write(pcf)
        good.add(f)
    keep = [(f[:-2], n) for f, n in ents if f in good]
    with open(os.path.join(out, "fonts.dir"), "w", encoding="latin-1") as fh:
        fh.write("%d\n" % len(keep))
        fh.writelines("%s %s\n" % e for e in keep)
    return good, keep, [(b, [n for f, n in ents if b.startswith(f)]) for b in bad]


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__.strip())
    src, out = sys.argv[1], sys.argv[2]
    d = open(src, "rb").read()
    if b"VXT 2000 Font File Format" not in d[:64] or len(d) < 8:
        sys.exit("%s: not a VXT font file" % src)
    good, keep, bad = unpack(d, out)
    print("%d fonts, %d names written to %s" % (len(good), len(keep), out))
    for b, names in bad:
        print("skipped", b, names)


if __name__ == "__main__":
    main()
