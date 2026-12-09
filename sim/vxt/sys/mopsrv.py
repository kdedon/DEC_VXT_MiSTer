#!/usr/bin/env python3
"""MOP boot server for tb_vxt (+net): scripts/mister/vxtboot.py's MopServer
on a pipe instead of tap0.

    mopsrv.py --dir D [--map NAME=FILE ...]

stdin: frames from the VXT, each a 16-bit little-endian length and the
bytes.  stdout: for each, a reply count byte, then the replies the same way.
"""
import argparse
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                "../../../scripts/mister"))
import vxtboot  # noqa: E402

ME = bytes.fromhex("aa0004000104")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", default=".")
    ap.add_argument("--map", action="append", default=[])
    a = ap.parse_args()
    maps = {}
    for m in a.map:
        k, _, v = m.partition("=")
        k = k.upper()
        maps[k[:-4] if k.endswith(".SYS") else k] = v
    log = lambda *x: print("[mop]", *x, file=sys.stderr, flush=True)
    srv = vxtboot.MopServer(a.dir, ME, maps, log)
    i, o = sys.stdin.buffer, sys.stdout.buffer
    while True:
        h = i.read(2)
        if len(h) < 2:
            return
        f = i.read(struct.unpack("<H", h)[0])
        r = srv.handle(f) if len(f) >= 14 and struct.unpack_from(">H", f, 12)[0] in (
            vxtboot.MOP_DL,) or (len(f) >= 22 and f[14:22] == vxtboot.SNAP_DL) else []
        o.write(bytes([len(r)]))
        for x in r:
            o.write(struct.pack("<H", len(x)) + x)
        o.flush()


if __name__ == "__main__":
    main()
