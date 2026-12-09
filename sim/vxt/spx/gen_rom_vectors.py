# rom_vectors.json (tools/spx_rom_vectors.py output) -> C tables for tb_spx.cpp
import json, sys
d = json.load(open(sys.argv[1]))
h = lambda s: int(s, 16)
print('static const uint32_t ROM_STRIDE = %d;' % d['stride'])
print('struct TrapRec { uint32_t xs, xe, ys, ye, sl, sr, cmd; int n; const int *rows; };')
print('struct VecRec { uint32_t xs, xe, ys, ye, cmd; int n; const int *pts; int nn; const int *off; };')
for i, t in enumerate(d['trapezoids']):
    print('static const int trap_rows_%d[] = {%s};' % (i, ','.join('%d,%d,%d' % (r['y'], r['x0'], r['x1_excl']) for r in t['rows'])))
print('static const TrapRec rom_traps[] = {')
for i, t in enumerate(d['trapezoids']):
    r = t['regs']
    print('  {0x%08X,0x%08X,0x%08X,0x%08X,0x%08X,0x%08X,0x%08X,%d,trap_rows_%d},' % (
        h(r['XSTART']), h(r['XEND']), h(r['YSTART']), h(r['YEND']), h(r['R_23C8']), h(r['R_23CC']),
        h(r['COMMAND']), len(t['rows']), i))
print('};')
for i, v in enumerate(d['vectors']):
    print('static const int vec_on_%d[] = {%s};' % (i, ','.join('%d,%d' % tuple(p) for p in v['drawn'])))
    print('static const int vec_off_%d[] = {%s};' % (i, ','.join('%d,%d' % tuple(p) for p in v['not_drawn'])))
print('static const VecRec rom_vecs[] = {')
for i, v in enumerate(d['vectors']):
    r = v['regs']
    print('  {0x%08X,0x%08X,0x%08X,0x%08X,0x%08X,%d,vec_on_%d,%d,vec_off_%d},' % (
        h(r['XSTART']), h(r['XEND']), h(r['YSTART']), h(r['YEND']), h(r['COMMAND']),
        len(v['drawn']), i, len(v['not_drawn']), i))
print('};')
