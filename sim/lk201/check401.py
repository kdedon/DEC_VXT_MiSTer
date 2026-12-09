"""Compare the LK401 sweep (first byte after each press, after E9) with the
ROM's key table: count c reads the key whose code is at 770h - c."""
import sys
log, rom = sys.argv[1], open(sys.argv[2], 'rb').read()
want = {}
for c in range(2, 0x70):
    k = rom[0x770 - c]
    want[c] = k
want[0x70 - 0x2E] = 0xAB          # right Shift after E9
got = {}
for line in open(log):
    p = line.split()
    if len(p) >= 4 and p[0] == 'CELL' and p[3] == 'DOWN':
        got[int(p[1]) * 8 + int(p[2])] = int(p[4], 16) if len(p) > 4 else 0
bad = [(c, want.get(c, 0), got.get(c)) for c in range(128) if got.get(c) != want.get(c, 0)]
for c, w, g in bad:
    print('count %d: want %02X got %s' % (c, w, g))
print('PASS %d keys' % sum(1 for v in got.values() if v) if not bad and len(got) == 128 else 'FAIL %d' % len(bad))
sys.exit(1 if bad else 0)
