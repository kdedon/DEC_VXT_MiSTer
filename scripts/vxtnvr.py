#!/usr/bin/env python3
"""Build or decode a DEC VXT 2000 NVR image (MK48Z18, 8 KB, NVR byte n at
VAX 0x20090000 + 4n).

    vxtnvr.py build OUT.nvr [--halt 2] [--mop 1] [--trigger 0] [--fboot 1]
              [--kbd 3] [--bflg 0] [--boot ESA0] [--video N]
              [--mop-name VXT021KT10] [--group 0]
              [--res tm.tcp_ip_address=10.0.9.2 ...] [--res-file F.xrm]
    vxtnvr.py decode IN.nvr

With no options, build writes the ROM factory-default image (byte-identical
to the image the ROM writes after a blank-NVR power-up).
"""
import argparse, sys

SIZE = 0x2000
SIG = bytes([0x55, 0xAA, 0x33, 0x0F])        # NVR 0x23-0x26
KBD_ENC = [0x03, 0x06, 0x0A, 0x00, 0x04, 0x0E, 0x0D, 0x02,
           0x09, 0x05, 0x0C, 0x0F, 0x0B, 0x01, 0x00, 0x00]  # SET KBD n stores KBD_ENC[n]
KBD_DEC = [0x03, 0x0F, 0x07, 0x00, 0x04, 0x0D, 0x01, 0x0A,
           0x09, 0x08, 0x02, 0x0E, 0x0B, 0x06, 0x05, 0x0C]  # the ROM's decode table: code -> n
KBD_NAMES = ["Dansk", "Deutsch", "Deutsch (Schweiz)", "English",
             "English (British/Irish)", "Espanol", "Francais",
             "Francais (Canadien)", "Francais (Suisse Romande)", "Italiano",
             "Nederlands", "Norsk", "Portugues", "Suomi", "Svenska", "Vlaams"]
SW_HDR = 0x200          # software resource block header
SW_DATA = 0x204
SW_MAX = 0x1FA0 - SW_DATA   # stay below the ROM's 0x1FA0 limit (guess)


def rom_defaults():
    """What the ROM writes to an invalid NVR (bytes 7-0x7F except 0x0D and
    0x41-0x6F are cleared first)."""
    n = bytearray(SIZE)
    n[0x07] = 0x77
    n[0x08] = 0x02
    n[0x0D] = 0x55          # valid / battery-OK marker
    n[0x0E] = 0x62          # HALT=2 (bits 0-1 and 4-5), MOP=1 (bit 6)
    n[0x1E] = 0xFF
    n[0x23:0x27] = SIG
    n[0x30] = 0x86          # FBOOT=1 (bit 7), bits 0-2 = 6
    return n


def mop_name_csum(name):
    """The ROM's MOP load name check: one's complement of the 16-bit sum of the first
    ceil(len/2) bytes of the name."""
    b = name.encode("ascii")
    s = sum(b[:(len(b) + 1) // 2]) & 0xFFFF
    return (~s) & 0xFFFF


def sw_csum(data):
    """The software's NVR checksum: 16-bit sum of sign-extended bytes."""
    s = 0
    for c in data:
        s += c - 256 if c >= 128 else c
    return s & 0xFFFF


def build(a):
    n = rom_defaults()
    if a.halt is not None:
        assert 1 <= a.halt <= 3
        n[0x0E] = (n[0x0E] & ~0x33 & 0xFF) | (a.halt << 4) | a.halt
    if a.mop is not None:
        n[0x0E] = (n[0x0E] & 0xBF) | (a.mop & 1) << 6
    if a.trigger is not None:
        n[0x0E] = (n[0x0E] & 0x7F) | (a.trigger & 1) << 7
    if a.fboot is not None:
        n[0x30] = (n[0x30] & 0x7F) | (a.fboot & 1) << 7
    if a.kbd is not None:
        assert 0 <= a.kbd <= 15
        n[0x10] = KBD_ENC[a.kbd]
        n[0x0F] |= 0x40
    if a.bflg is not None:
        n[0x2B:0x2F] = (a.bflg & 0xFFFFFFFF).to_bytes(4, "little")
    if a.boot is not None:
        b = a.boot.upper().encode("ascii")
        assert len(b) <= 0x0F, "boot device string too long (guess: max 15)"
        n[0x31] = len(b)
        n[0x32:0x32 + len(b)] = b
    if a.video is not None:
        n[0x22] = a.video & 0xFF
    if a.mop_name is not None:
        name = a.mop_name.upper()
        assert 0 < len(name) <= 31
        c = mop_name_csum(name)
        n[0x110] = c & 0xFF
        n[0x111] = c >> 8
        n[0x112:0x132] = name.encode("ascii").ljust(32, b"\0")
        n[0x133] = 0x10     # what the V2.1 software writes after setting it
    if a.group is not None:
        assert 0 <= a.group <= 1023
        g = a.group.to_bytes(2, "little")
        n[0x134:0x136] = g
        n[0x136:0x138] = g
    text = ""
    if a.res_file:
        text += open(a.res_file).read()
    for r in a.res or []:
        k, v = r.split("=", 1)
        text += "%s:\t%s\n" % (k.strip(), v.strip())
    if text:
        data = text.encode("latin-1")
        assert len(data) <= SW_MAX, "resource text too long"
        c = sw_csum(data)
        n[SW_HDR:SW_HDR + 2] = c.to_bytes(2, "little")
        n[SW_HDR + 2:SW_HDR + 4] = len(data).to_bytes(2, "little")
        n[SW_DATA:SW_DATA + len(data)] = data
    open(a.out, "wb").write(n)


def decode(path):
    n = open(path, "rb").read()
    assert len(n) == SIZE
    ok = n[0x0D] == 0x55 and n[0x23:0x27] == SIG
    print("ROM valid (0x0D=55, sig 55 AA 33 0F):", ok)
    print("HALT=%d MOP=%d TRIGGER=%d (0x0E=%02X)" % (
        n[0x0E] >> 4 & 3, n[0x0E] >> 6 & 1, n[0x0E] >> 7, n[0x0E]))
    if n[0x0F] & 0x40:
        k = KBD_DEC[n[0x10] & 0xF]
        print("KBD=%d %s" % (k, KBD_NAMES[k]))
    else:
        print("KBD not set (0x0F bit 6 clear): ROM asks for a language")
    print("FBOOT=%d 0x30=%02X" % (n[0x30] >> 7, n[0x30]))
    print("BFLG=%08X" % int.from_bytes(n[0x2B:0x2F], "little"))
    print("BOOT=%r" % n[0x32:0x32 + n[0x31]].decode("latin-1"))
    print("VIDEO(0x22)=%02X CONSOLE(0x11)=%02X 0x07=%02X 0x08=%02X 0x1E=%02X"
          % (n[0x22], n[0x11], n[0x07], n[0x08], n[0x1E]))
    print("PSWD hash(0x27-29)=%s PSE=%d" % (n[0x27:0x2A].hex(), n[0x2A] >> 7))
    name = n[0x112:0x132].split(b"\0")[0].decode("latin-1")
    if name:
        good = mop_name_csum(name) == n[0x110] | n[0x111] << 8
        print("MOP name=%r checksum %s, 0x133=%02X" % (
            name, "ok" if good else "BAD (ROM uses VXTLDR)", n[0x133]))
    else:
        print("MOP name: default (VXTLDR / VXTLDR1)")
    g1 = int.from_bytes(n[0x134:0x136], "little")
    g2 = int.from_bytes(n[0x136:0x138], "little")
    print("LASTport group code=%d%s" % (g1, "" if g1 == g2 else
                                        " (copies differ: ignored)"))
    ln = int.from_bytes(n[0x202:0x204], "little")
    if ln:
        data = n[SW_DATA:SW_DATA + ln]
        c = int.from_bytes(n[0x200:0x202], "little")
        print("Resource block: %d bytes, checksum %s" % (
            ln, "ok" if sw_csum(data) == c else "BAD"))
        print(data.decode("latin-1"))
    else:
        print("Resource block: empty (software uses built-in defaults)")


def main():
    p = argparse.ArgumentParser()
    s = p.add_subparsers(dest="cmd", required=True)
    b = s.add_parser("build")
    b.add_argument("out")
    for o in ("halt", "mop", "trigger", "fboot", "kbd", "video", "group"):
        b.add_argument("--" + o, type=int)
    b.add_argument("--bflg", type=lambda x: int(x, 0))
    b.add_argument("--boot")
    b.add_argument("--mop-name")
    b.add_argument("--res", action="append")
    b.add_argument("--res-file")
    d = s.add_parser("decode")
    d.add_argument("inp")
    a = p.parse_args()
    if a.cmd == "build":
        build(a)
    else:
        decode(a.inp)


if __name__ == "__main__":
    main()
