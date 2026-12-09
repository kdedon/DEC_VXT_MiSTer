#!/usr/bin/env python3
"""Decode an SPX write log readout (vxt_spx_wlog).

Input: lines "<readout address> <value>" (hex) for 0x39B04000-0x39B07FFC.
Prints the entries oldest first, with the trigger marked.
Usage: spx_wlog.py LOG [STATUS]   (STATUS: the 0x39B08000 word, hex)
"""
import sys

NAMES = {
    0x040: 'STATUS', 0x067: 'MAIN3', 0x07B: 'COMMAND', 0x07C: 'SRCMASK',
    0x07D: 'DSTMASK', 0x07F: 'MPC', 0x078: 'DSTPIX', 0x079: 'SRCPIX',
    0x07A: 'STRIDE', 0x098: 'FG', 0x099: 'BG', 0x074: 'XS', 0x075: 'YS',
    0x076: 'XE', 0x077: 'YE', 0x0F4: 'XS', 0x0F5: 'YS', 0x0F6: 'XE',
    0x0F7: 'YE', 0x0F0: 'r3C0', 0x0F1: 'r3C4', 0x0F2: 'r3C8', 0x0F3: 'r3CC',
    0x08D: 'CMAP_A', 0x08E: 'CMAP_D',
}


def name(a):
    if a & 0x02000000:
        return 'RD ' + name(a & ~0x02000000)
    if a & 0xFFFF0000 == 0x39B10000:
        return 'BT459 ' + ('ADLO', 'ADHI', 'REG', 'PAL')[(a >> 14) & 3]
    if a & 0xFFFF0000 == 0x39B00000:
        return 'TBC+%03X' % (a & 0xFFFF)
    page = (a >> 12) & 0xF
    reg = (a >> 2) & 0xFF
    n = NAMES.get(reg, 'r%02X' % reg) if page <= 2 else 'p%X:%03X' % (page, a & 0xFFF)
    return '%08X %s' % (a, n)


def main():
    ent = {}
    for line in open(sys.argv[1]):
        f = line.split()
        if len(f) < 2:
            continue
        if f[0].upper() == 'P':
            f = f[1:]
        ra, v = int(f[0], 16), int(f[1], 16)
        i, hi = (ra - 0x39B04000) >> 3, (ra >> 2) & 1
        ent.setdefault(i, [0, 0])[hi] = v
    status = int(sys.argv[2], 16) if len(sys.argv) > 2 else None
    n = 2048
    wp = status & 0x7FF if status is not None else 0
    trig = (status >> 16) & 0x7FF if status is not None else -1
    for k in range(n):
        i = (wp + k) % n
        a, d = ent.get(i, (0, 0))
        mark = '  <== trigger' if i == trig else ''
        print('%4d %03X  %-24s %08X%s' % (k - ((trig - wp) % n), i, name(a), d, mark))


if __name__ == '__main__':
    main()
