"""Compare the swept matrix (first byte after each press) with the
reference SCANCODE_MAP table."""
import re
import sys
log, ref = sys.argv[1], sys.argv[2]
src = open(ref).read()
m = re.search(r'const SCANCODE_MAP[^=]*=\s*\[(.*?)\];', src, re.S)
want = [int(x, 16) for x in re.findall(r'0x([0-9A-Fa-f]{2})', re.sub(r'//[^\n]*', '', m.group(1)))]
got = {}
for line in open(log):
    p = line.split()
    if len(p) >= 4 and p[0] == 'CELL' and p[3] == 'DOWN':
        got[int(p[1]) * 8 + int(p[2])] = int(p[4], 16) if len(p) > 4 else None
bad = [(i, want[i], got.get(i)) for i in range(144) if got.get(i) != want[i]]
for i, w, g in bad:
    print('cell %d,%d: want %02X got %s' % (i // 8, i % 8, w, g))
print('PASS' if not bad and len(got) == 144 else 'FAIL %d' % len(bad))
sys.exit(1 if bad else 0)
