#!/usr/bin/env python3
"""Cut entries from a decoded SPX write log (spx_wlog.py output) into
Verilog bus() calls for a bench.
Usage: spx_wlog_replay.py DECODED FIRST LAST   (relative indices, inclusive)
"""
import sys

first, last = int(sys.argv[2]), int(sys.argv[3])
for line in open(sys.argv[1]):
    f = line.split()
    if len(f) < 4:
        continue
    k = int(f[0])
    if not first <= k <= last:
        continue
    if f[2] == 'RD':
        continue
    if f[2].startswith('TBC+'):
        a = 0x39B00000 + int(f[2][4:], 16)
        d = f[3]
    elif f[2] == 'BT459':
        continue        # the decoded line has no address; use the raw log
    else:
        a = int(f[2], 16)
        d = f[4]
    print("\t\tbus(1, 4'hF, 32'h%08X, 32'h%s);   // %d" % (a, d, k))
