#!/usr/bin/env python3
"""spec.py - clocks per instruction for operand specifier modes and CALLS/RET.

Usage (from the project root, after make -C sim cputbfm):

    python3 sim/perf/spec.py [sim/obj_cpufm/Vtb_cpu]

Each case runs 8 copies of one instruction 8 times (CALLS cases: pushes,
CALLS to a procedure that returns at once). The bench's TRACE output gives
the clocks from one instruction's decode to the next; the median over the
last 7 passes is printed per case and opcode. Cache hits only on the
FASTMEM bench. Kernel mode, mapping off.
"""
import os
import re
import statistics
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))

CASES = [
    ("movl r,r", "movl r1,r2"), ("movl lit,r", "movl #5,r2"),
    ("movl imm,r", "movl #^x12345678,r2"), ("movl (r),r", "movl (r3),r2"),
    ("movl (r)+,r", "movl (r7)+,r2"), ("movl -(r),r", "movl -(r8),r2"),
    ("movl b(r),r", "movl b^8(r3),r2"), ("movl w(r),r", "movl w^260(r3),r2"),
    ("movl l(r),r", "movl l^260(r3),r2"), ("movl @b(r),r", "movl @b^4(r5),r2"),
    ("movl @#a,r", "movl @#^x9000,r2"), ("movl l(pc),r", "movl dat,r2"),
    ("movl (r)[x],r", "movl (r3)[r6],r2"), ("movl b(r)[x],r", "movl b^8(r3)[r6],r2"),
    ("movl r,(r)", "movl r1,(r3)"), ("movl r,(r)+", "movl r1,(r7)+"),
    ("movl r,-(r)", "movl r1,-(r8)"), ("movl r,b(r)", "movl r1,b^8(r3)"),
    ("movl r,w(r)", "movl r1,w^260(r3)"), ("movl r,l(r)", "movl r1,l^260(r3)"),
    ("movl r,@b(r)", "movl r1,@b^4(r5)"), ("movl r,@#a", "movl r1,@#^x9000"),
    ("movl r,l(pc)", "movl r1,dat"), ("movl r,(r)[x]", "movl r1,(r3)[r6]"),
    ("movl b(r),b(r)", "movl b^8(r3),b^12(r3)"), ("movl (r)+,(r)+", "movl (r7)+,(r9)+"),
    ("adwc (r)+,r", "adwc (r7)+,r2"), ("cmpl b(r),r", "cmpl b^8(r3),r2"),
    ("cmpl r,lit", "cmpl r2,#5"), ("tstl b(r)", "tstl b^8(r3)"),
    ("tstl (r)", "tstl (r3)"), ("pushl r", "pushl r1"),
    ("pushl b(r)", "pushl b^8(r3)"), ("pushl lit", "pushl #5"),
    ("addl2 r,b(r)", "addl2 r1,b^8(r3)"), ("addl3 b(r),r,r", "addl3 b^8(r3),r1,r2"),
    ("movzwl b(r),r", "movzwl b^8(r3),r2"), ("movab b(r),r", "movab b^8(r3),r2"),
    ("clrl b(r)", "clrl b^8(r3)"), ("incl r", "incl r2"),
]
CALLS = [(0, 1), (2, 1), (4, 2), (6, 3)]     # registers saved, arguments


def program():
    L = ['\t.org\t^x1000', 'start:']
    names = []
    for i, (name, ins) in enumerate(CASES):
        names.append(name)
        L += ['\tmovl\t#^x%X, %s' % (v, r) for r, v in
              (('r3', 0x9000), ('r5', 0x9100), ('r6', 0), ('r7', 0x20000),
               ('r8', 0x30000), ('r9', 0x40000), ('sp', 0x100000), ('r10', 8))]
        L += ['\tmovl\t#^x9000, @#^x9104', 's%d:' % i] + ['\t' + ins] * 8
        L += ['\tsobgtr\tr10, s%d' % i, 'e%d:' % i]
    for j, (nreg, narg) in enumerate(CALLS):
        i = len(CASES) + j
        names.append('calls/ret %dr %da' % (nreg, narg))
        mask = ((1 << (2 + nreg)) - 4) if nreg else 0
        L += ['\tmovl\t#^x100000, sp', '\tmovl\t#8, r10', '\tbrb\ts%d' % i,
              '\t.align 4', 'p%d:\t.word\t^x%X' % (i, mask), '\tret', 's%d:' % i]
        for target in ('p%d' % i, '@#p%d' % i):
            L += ['\tpushl\tr1'] * narg + ['\tcalls\t#%d, %s' % (narg, target)]
        L += ['\tsobgtr\tr10, s%d' % i, 'e%d:' % i]
    L += ['\thalt', '\t.align 4', 'dat:\t.long 7']
    return '\n'.join(L) + '\n', names


def main():
    rtl = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'sim', 'obj_cpufm', 'Vtb_cpu')
    src, names = program()
    with tempfile.TemporaryDirectory() as tmp:
        s, b, l = (os.path.join(tmp, n) for n in ('spec.s', 'spec.bin', 'spec.lst'))
        open(s, 'w').write(src)
        subprocess.run([sys.executable, os.path.join(ROOT, 'tools', 'vasm.py'), s, '-o', b,
                        '-l', l], check=True, capture_output=True)
        lab = {}
        for line in open(l):
            m = re.match(r'([0-9A-F]{8})\s+([a-z]\d+)$', line.strip())
            if m:
                lab[m.group(2)] = int(m.group(1), 16)
        out = subprocess.run([rtl, b, '1000', '1000', '3000000'], cwd=ROOT, capture_output=True,
                             text=True, env=dict(os.environ, TRACE='1')).stdout
    T = [(int(f[1], 16), f[2], int(f[3])) for f in (x.split() for x in out.splitlines())
         if f and f[0] == 'T']
    for i, name in enumerate(names):
        lo, hi = lab.get('p%d' % i, lab['s%d' % i]), lab['e%d' % i]
        d = {}
        for (pc, op, c), (_, _, c2) in zip(T, T[1:]):
            if lo <= pc < hi and op != 'F5':
                key = op + ('@' if i >= len(CASES) and pc >= lab['s%d' % i] and
                            d.get(op + '#', 0) % 2 else '')
                if op == 'FB':
                    d[op + '#'] = d.get(op + '#', 0) + 1
                d.setdefault(key, []).append(c2 - c)
        for op in sorted(k for k in d if not k.endswith('#')):
            v = d[op][len(d[op]) // 8:]
            print('%-18s %-3s %6.1f' % (name, op, statistics.median(v)))


if __name__ == '__main__':
    main()
