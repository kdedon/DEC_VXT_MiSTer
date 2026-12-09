#!/usr/bin/env python3
"""Decode a VXT instruction trace dump taken at the console ROM.

At the >>> prompt (Debug Trace On in the OSD):
    E/P/L/N:3 200F0000          header: CSR, write index, count, entries held
    E/P/L/N:1003 200F0000       header and all 1024 entries, oldest first
                                (the count is hex: longwords - 1)
Capture the console output to a file and run:
    vxttrace.py dump.txt [--image FILE --base ADDR] [--last N]

--image disassembles each PC with vax-netbsdelf-objdump: an ELF file is
disassembled at its own addresses, anything else as a raw image loaded at
--base (default 20040000, the ROM).

Entry: PC, PSL, tag, instruction count. Tag <31:28>: 1 instruction
(<8:0> FD prefix and opcode), 2 exception or interrupt (<15:0> SCB offset),
3 halt (<7:0> halt code), 4 machine check (SCB 04).
"""

import argparse
import os
import re
import subprocess
import sys

BASE = 0x200F0000
OBJDUMP = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       '..', '..', '..', 'tools', 'vax', 'bin',
                       'vax-netbsdelf-objdump')

HALTS = {2: 'external halt', 3: 'power-up/reset', 4: 'ISNV',
         5: 'double error / mcheck in exception', 6: 'HALT instruction',
         7: 'SCB vector <1:0>=3', 8: 'SCB vector <1:0>=2', 0xA: 'CHMx on IS',
         0xB: 'CHMx on IS', 0xE: 'single step', 0xF: 'CPU bug state'}

SCB = {0x04: 'machine check', 0x08: 'KSNV', 0x0C: 'power fail',
       0x10: 'reserved instruction', 0x14: 'customer reserved',
       0x18: 'reserved operand', 0x1C: 'reserved addressing mode',
       0x20: 'access violation', 0x24: 'translation not valid',
       0x28: 'trace', 0x2C: 'breakpoint', 0x30: 'compatibility',
       0x34: 'arithmetic', 0x40: 'CHMK', 0x44: 'CHME', 0x48: 'CHMS',
       0x4C: 'CHMU', 0xC0: 'interval timer'}

LINE = re.compile(r'\b([0-9A-Fa-f]{8})\s+([0-9A-Fa-f]{8})\b')


def parse(text):
    mem = {}
    for line in text.splitlines():
        m = LINE.search(line)
        if m:
            a = int(m.group(1), 16)
            if BASE <= a < BASE + 0x10000:
                mem[a] = int(m.group(2), 16)
    return mem


def psl_str(p):
    mode = 'KESU'
    s = '%s%s%s%s' % (mode[(p >> 24) & 3], mode[(p >> 22) & 3],
                      ' IS' if p >> 26 & 1 else '   ',
                      ' FPD' if p >> 27 & 1 else '    ')
    s += ' IPL%02X ' % ((p >> 16) & 0x1F)
    s += ''.join(c if p >> b & 1 else '-' for c, b in
                 (('T', 4), ('N', 3), ('Z', 2), ('V', 1), ('C', 0)))
    if p >> 31 & 1:
        s += ' CM'
    return s


def tag_str(t):
    k = t >> 28
    if k == 1:
        op = t & 0x1FF
        return 'insn   op %s%02X' % ('FD ' if op & 0x100 else '', op & 0xFF)
    if k == 2:
        v = t & 0xFFFF
        return 'EXC    SCB %03X %s' % (v, SCB.get(v, 'interrupt' if v >= 0x80
                                                  else ''))
    if k == 3:
        c = t & 0xFF
        return 'HALT   code %02X %s' % (c, HALTS.get(c, ''))
    if k == 4:
        return 'MCHECK SCB 004'
    return '?      %08X' % t


class Disasm:
    def __init__(self, image, base):
        self.image, self.base, self.cache = image, base, {}
        with open(image, 'rb') as f:
            self.elf = f.read(4) == b'\x7fELF'
        self.size = os.path.getsize(image)

    def __call__(self, pc):
        if pc in self.cache:
            return self.cache[pc]
        args = [OBJDUMP, '-d', '--start-address=0x%x' % pc,
                '--stop-address=0x%x' % (pc + 24)]
        if not self.elf:
            if not self.base <= pc < self.base + self.size:
                self.cache[pc] = ''
                return ''
            args += ['-b', 'binary', '-m', 'vax', '--adjust-vma=0x%x' % self.base]
            args[1] = '-D'
        args.append(self.image)
        out = subprocess.run(args, capture_output=True, text=True).stdout
        s = ''
        for line in out.splitlines():
            m = re.match(r'\s*([0-9a-f]+):\s+(?:[0-9a-f]{2} )+\s*(.*)', line)
            if m and int(m.group(1), 16) == pc:
                s = m.group(2).strip()
                break
        self.cache[pc] = s
        return s


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('dump', help='console transcript ("-" for stdin)')
    ap.add_argument('--image', help='image to disassemble PCs against')
    ap.add_argument('--base', default='20040000',
                    help='load address of a raw image (hex, default 20040000)')
    ap.add_argument('--last', type=int, default=0, help='only the newest N entries')
    a = ap.parse_args()

    text = sys.stdin.read() if a.dump == '-' else open(a.dump, errors='replace').read()
    mem = parse(text)
    if BASE in mem:
        csr = mem[BASE]
        print('CSR %08X: %s%s, freeze on halt %s, on mcheck %s, %d entries' % (
            csr, 'frozen' if csr & 1 else 'running',
            ', wrapped' if csr & 2 else '', 'on' if csr & 0x100 else 'off',
            'on' if csr & 0x200 else 'off', 1 << ((csr >> 16) & 0xFF)))
        if (csr >> 24) != 0x54:
            print('warning: no trace signature (Debug Trace Off?)')
    for o, n in ((4, 'write index'), (8, 'instruction count'), (12, 'entries held')):
        if BASE + o in mem:
            print('%s %d' % (n, mem[BASE + o]))

    ents = []
    i = 0
    while True:
        b = BASE + 0x10 + 16 * i
        if b + 12 >= BASE + 0x10000:
            break
        w = [mem.get(b + 4 * k) for k in range(4)]
        if w[0] is not None and None not in w and w[2] != 0:
            ents.append((i, w))
        elif all(x is None for x in w) and ents and i > ents[-1][0] + 1:
            break
        i += 1
    if a.last:
        ents = ents[-a.last:]
    dis = Disasm(a.image, int(a.base, 16)) if a.image else None
    prev = None
    for i, (pc, psl, tag, n) in ents:
        d = ''
        if dis and tag >> 28 == 1:
            d = '  ' + dis(pc)
        delta = '' if prev is None else '+%d' % (n - prev)
        prev = n
        print('%4d %10d %-5s %08X %08X %-26s %s%s' % (
            i, n, delta, pc, psl, psl_str(psl), tag_str(tag), d))
    if not ents:
        print('no entries found')


if __name__ == '__main__':
    main()
