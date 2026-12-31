#!/usr/bin/env python3
"""Writes an H_floating edge-case test for tests/mmu (run.py, compared with
the reference): ADD, SUB, MUL, DIV on pairs of special values, at rounding
halves and exponent differences around the precision; conversions to and
from integers and the other formats at their limits and halves; EMOD, POLY,
ACB. Each case is done with PSL<FU> clear and set.

    python3 tests/mmu/gen/mk_t156.py tests/mmu/t156_fpedgeh.s

Each case has 32 bytes at R9: result (16), integer or ACB branch flag (4),
PSL (4), exception (4: 0, SCB offset 18 for a reserved operand, or the
arithmetic code).
"""
import sys
from fractions import Fraction as Fr

BIAS = 16384
ALL = (1 << 112) - 1


def h(s, e, f):
    """H from sign, biased exponent and 112-bit fraction: longwords."""
    w = [(s << 15) | e] + [(f >> (96 - 16 * i)) & 0xFFFF for i in range(7)]
    return [w[2 * i] | (w[2 * i + 1] << 16) for i in range(4)]


def hv(x):
    """H for an exact value (must be representable)."""
    x = Fr(x)
    if x == 0:
        return [0, 0, 0, 0]
    s = 1 if x < 0 else 0
    x = abs(x)
    e = 0
    while x >= 1:
        x /= 2
        e += 1
    while x < Fr(1, 2):
        x *= 2
        e -= 1
    m = x * (1 << 113)
    assert m.denominator == 1, 'not exact in H'
    return h(s, e + BIAS, int(m) - (1 << 112))


def fv(x, fmt):
    """F, D or G for an exact value: longwords."""
    eb, fb, bias = {'f': (8, 24, 128), 'd': (8, 56, 128), 'g': (11, 53, 1024)}[fmt]
    x = Fr(x)
    n = 1 if fmt == 'f' else 2
    if x == 0:
        return [0] * n
    s = 1 if x < 0 else 0
    x = abs(x)
    e = 0
    while x >= 1:
        x /= 2
        e += 1
    while x < Fr(1, 2):
        x *= 2
        e -= 1
    m = x * (1 << fb)
    assert m.denominator == 1
    bits = (s << (eb + fb - 1)) | ((e + bias) << (fb - 1)) | (int(m) - (1 << (fb - 1)))
    words = [(bits >> (16 * (2 * n - 1 - i))) & 0xFFFF for i in range(2 * n)]
    return [words[2 * i] | (words[2 * i + 1] << 16) for i in range(n)]


ONE = BIAS + 1
MAX = h(0, 32767, ALL)
MIN = h(0, 1, 0)
RSV = h(1, 0, 0)
SPECIAL = [
    [0, 0, 0, 0], hv(1), hv(-1), hv(Fr(1, 2)), hv(3), h(0, BIAS - 1, 0x5555 * ((1 << 112) // 0xFFFF)),
    MAX, h(1, 32767, ALL), MIN, h(0, 1, 1), h(0, ONE, ALL), h(0, ONE, 1),
    hv(2 ** 70), hv(Fr(1, 2 ** 70)), RSV,
]

data = []          # (label, longwords)
cases = []         # (PSL<FU>, assembler lines); NN in a line is the case number


def d(words):
    lab = 'd%d' % len(data)
    data.append((lab, words))
    return lab


def case(body, fu_both=True):
    for fu in ((0, 1) if fu_both else (0,)):
        cases.append((fu, body))


# ADD, SUB, MUL, DIV on every pair of special values
for a in SPECIAL:
    for b in SPECIAL:
        for op in ('addh3', 'subh3', 'mulh3', 'divh3'):
            la, lb = d(a), d(b)
            case(['\t%s\t%s, %s, (r9)' % (op, lb, la)])

# exponent differences around the precision, fractions of all ones, 0 and 1
for diff in (1, 2, 56, 60, 64, 66, 110, 111, 112, 113, 114, 115, 120, 128, 130, 200):
    for bf in (0, 1, ALL, 1 << 111):
        for bs in (0, 1):
            for af in (0, ALL):
                la, lb = d(h(0, ONE, af)), d(h(bs, ONE - diff, bf))
                case(['\taddh3\t%s, %s, (r9)' % (lb, la)])
                case(['\tsubh3\t%s, %s, (r9)' % (lb, la)])

# the largest value and half a unit, just under and just over it
for e, f in ((32767 - 113, 0), (32767 - 114, ALL), (32767 - 113, 1), (32767 - 112, 0)):
    la, lb = d(MAX), d(h(0, e, f))
    case(['\taddh3\t%s, %s, (r9)' % (lb, la)])
    la, lb = d(h(1, 32767, ALL)), d(h(1, e, f))
    case(['\taddh3\t%s, %s, (r9)' % (lb, la)])

# smallest values: differences that underflow, full cancellation
for a, b in ((h(0, 1, 1), MIN), (h(0, 2, 0), h(0, 1, ALL)), (h(0, 2, 1), h(0, 2, 0)),
             (h(0, 3, 0), h(0, 1, 0)), (hv(5), hv(5)), (h(0, ONE, ALL), h(0, ONE, ALL - 1))):
    la, lb = d(a), d(b)
    case(['\tsubh3\t%s, %s, (r9)' % (lb, la)])

# MUL and DIV at the ends of the exponent range and at rounding halves
for a, b in ((MAX, hv(2)), (MAX, h(0, BIAS, ALL)), (MIN, hv(Fr(1, 2))), (MIN, h(0, ONE, ALL)),
             (h(0, ONE, 1), h(0, ONE, 1)), (h(0, ONE, ALL), h(0, ONE, ALL)),
             (h(0, 24000, ALL), h(0, 24000, ALL)), (h(0, 8000, 0), h(0, 8000, 0)),
             (h(0, 8193, 0), h(0, 8193, 0)), (h(0, 8192, ALL), h(0, 8193, 0)),
             (hv(Fr(1, 2) + Fr(1, 2 ** 57)), hv(1 + Fr(1, 2 ** 56))),
             (h(0, ONE, (1 << 56) | 1), h(0, ONE, (1 << 57) - 1))):
    la, lb = d(a), d(b)
    case(['\tmulh3\t%s, %s, (r9)' % (lb, la)])
    case(['\tdivh3\t%s, %s, (r9)' % (lb, la)])
    case(['\tdivh3\t%s, %s, (r9)' % (la, lb)])

# to integers, truncated and rounded
INTV = [Fr(1, 2), Fr(3, 2), Fr(5, 2), Fr(-1, 2), Fr(-3, 2), Fr(-5, 2), 2 ** 31 - 1,
        2 ** 31 - Fr(1, 2), 2 ** 31, -2 ** 31, -2 ** 31 - Fr(1, 2), -2 ** 31 - 1, 2 ** 32 + 5,
        32767, 32767 + Fr(1, 2), 32768, -32768, -32768 - Fr(1, 2), -32769, 127, 127 + Fr(1, 2),
        128, -128, -128 - Fr(1, 2), -129, 2 ** 70, Fr(1, 2 ** 70), 0]
for x in INTV:
    for op, sz in (('cvthl', 'l'), ('cvtrhl', 'l'), ('cvthw', 'w'), ('cvthb', 'b')):
        case(['\t%s\t%s, (r9)' % (op, d(hv(x)))], fu_both=False)
for w in (MAX, MIN, RSV):
    for op in ('cvthl', 'cvtrhl', 'cvthw', 'cvthb'):
        case(['\t%s\t%s, (r9)' % (op, d(w))], fu_both=False)

# from integers
for v in (0, 1, -1, 2 ** 31 - 1, -2 ** 31, 0x12345678, -0x7654321):
    case(['\tcvtlh\t#%d, (r9)' % v] if -2 ** 31 < v else ['\tcvtlh\t#^x80000000, (r9)'],
         fu_both=False)
for v in (32767, -32768, -1):
    case(['\tcvtwh\t#%d, (r9)' % v], fu_both=False)
for v in (127, -128, 5):
    case(['\tcvtbh\t#%d, (r9)' % v], fu_both=False)

# to F, D, G: rounding halves, overflow, underflow
for fmt, op, fb, emax, emin in (('f', 'cvthf', 24, 127, -127), ('d', 'cvthd', 56, 127, -127),
                                ('g', 'cvthg', 53, 1023, -1023)):
    for f in (1 << (112 - fb), (1 << (112 - fb)) - 1, (1 << (112 - fb)) + 1,
              (1 << (113 - fb)) | (1 << (112 - fb)), ALL):
        case(['\t%s\t%s, (r9)' % (op, d(h(0, ONE, f)))])
        case(['\t%s\t%s, (r9)' % (op, d(h(1, ONE + 20, f)))])
    for e in (emax, emax + 1, emin, emin - 1, emin - 2):
        case(['\t%s\t%s, (r9)' % (op, d(h(0, BIAS + e, ALL)))])
        case(['\t%s\t%s, (r9)' % (op, d(h(0, BIAS + e, 0)))])
    case(['\t%s\t%s, (r9)' % (op, d(RSV))])

# from F, D, G
for fmt, op in (('f', 'cvtfh'), ('d', 'cvtdh'), ('g', 'cvtgh')):
    for x in (1, -3, Fr(3, 2 ** 10), 2 ** 100, Fr(1, 2 ** 120)):
        case(['\t%s\t%s, (r9)' % (op, d(fv(x, fmt)))], fu_both=False)
    case(['\t%s\t%s, (r9)' % (op, d([0x8000] + [0] * (0 if fmt == 'f' else 1)))], fu_both=False)

# EMOD: extension bits, integer overflow, 2**31 either sign, tiny fractions
for a, ext, b in ((h(0, BIAS - 1, 0x5555 * ((1 << 112) // 0xFFFF)), 0x5555, hv(3)),
                  (hv(3), 0x7FFF, h(0, BIAS - 1, 0x5555 * ((1 << 112) // 0xFFFF))),
                  (hv(2 ** 20 + Fr(1, 4)), 0, hv(2 ** 20)),
                  (hv(2 ** 30), 0, hv(2)), (hv(-2 ** 30), 0, hv(2)),
                  (hv(2 ** 30), 0, hv(-2)), (hv(2 ** 40 + Fr(3, 2)), 0x1234, hv(-2 ** 10)),
                  (hv(Fr(1, 2 ** 60)), 0x7FFF, hv(Fr(1, 2 ** 60))),
                  (MIN, 0, hv(Fr(1, 2))), (MAX, 0, hv(2)), (hv(Fr(3, 2)), 0x4000, hv(7)),
                  (h(0, ONE, ALL), 0x7FFF, h(0, ONE, ALL))):
    la, lb = d(a), d(b)
    case(['\temodh\t%s, #^x%X, %s, 16(r9), (r9)' % (la, ext, lb)])

# POLY of degree 1 to 3
for x, coefs in ((hv(Fr(1, 2)), [hv(1), hv(1)]),
                 (h(0, ONE, ALL), [h(0, ONE, ALL), h(0, ONE, ALL), h(0, ONE, ALL)]),
                 (hv(3), [hv(1), hv(-3), hv(Fr(1, 4)), hv(2)]),
                 (h(0, 30000, 0), [hv(1), hv(1)]), (h(0, 2000, 0), [hv(1), hv(1), hv(1)]),
                 (hv(-1), [h(0, ONE, 1), h(1, ONE, 0), h(0, ONE, 1), hv(5)])):
    deg = len(coefs) - 1
    lx = d(x)
    lt = d(sum(coefs, []))
    case(['\tpolyh\t%s, #%d, %s' % (lx, deg, lt), '\tmovo\tr0, (r9)'])

# ACB: at the limit, the index's step rounding, either sign of the addend
for lim, add, idx in ((hv(10), hv(1), hv(9)), (hv(10), hv(1), hv(10)),
                      (hv(-10), hv(-1), hv(-10)), (hv(-10), hv(-1), hv(-9)),
                      (h(0, ONE, 0), h(0, ONE - 113, 0), h(0, ONE, 0)),
                      (MAX, MAX, MAX), (hv(1), RSV, hv(0))):
    ll, la, li = d(lim), d(add), d(idx)
    case(['\tclrl\t16(r9)', '\tmovo\t%s, -(sp)' % li,
          '\tacbh\t%s, %s, (sp), tNN' % (ll, la), '\tbrb\tuNN', 'tNN:\tincl\t16(r9)',
          'uNN:\tmovo\t(sp)+, (r9)'])

out = []
o = out.append
o('; t156_fpedgeh - H floating at the ends of the exponent range, at rounding halves and')
o('; exponent differences around the precision, conversion limits, EMOD, POLY, ACB, FU')
o('; clear and set, against the reference (generated by tests/mmu/gen/mk_t156.py)')
o(';@ dump=3FFF0:4 dump=40000:%X clocks=60000000 rtl=3FFF8:0000600D,3FFF0:0,3FFF4:0'
  % (8 * len(cases)))
o('\t.org\t^x1000')
o('start:\tmovl\t#^x3F000, sp')
o('\tclrl\tr0')
o('\tmovab\tunexp, r1')
o('fill:\tmovl\tr1, (r0)+')
o('\tcmpl\tr0, #^x400')
o('\tblss\tfill')
o('\tmovab\tarith, @#^x34')
o('\tmovab\tresop, @#^x18')
o('\tmtpr\t#0, #^x11')
o('\tmovl\t#^x40000, r9')
for i, (fu, body) in enumerate(cases):
    o('\tmovab\te%d, r10' % i)
    o('\t%s\t#^x40' % ('bispsw' if fu else 'bicpsw'))
    for line in body:
        o(line.replace('NN', str(i)))
    o('e%d:\tmovpsl\t20(r9)' % i)
    o('\taddl2\t#32, r9')
o('\tclrq\tr0')
o('\tclrq\tr2')
o('\tclrq\tr4')
o('\tclrl\tr10')
o('\tmovl\t#^x600D, @#^x3FFF8')
o('\thalt')
o('\t.align\t4')
o('arith:\tmovl\t(sp)+, 24(r9)')
o('\tmovl\tr10, (sp)')
o('\tbicl2\t#^xF, 4(sp)')
o('\trei')
o('\t.align\t4')
o('resop:\tpushl\t#^x18')
o('\tbrw\tarith')
o('\t.align\t4')
o('unexp:\tmovl\t(sp), @#^x3FFF0')
o('\tmovl\tr9, @#^x3FFF4')
o('\thalt')
o('\t.align\t4')
for lab, w in data:
    o('%s:\t.long\t%s' % (lab, ', '.join('^x%X' % x for x in w)))
open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
print('%d cases, %d data' % (len(cases), len(data)), file=sys.stderr)
