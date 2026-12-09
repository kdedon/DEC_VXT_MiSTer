"""PC keyboard -> LK401 key map drawing (docs/img/keymap-lk401.svg).

  gen_kbd_img.py [outdir]

Labels come from the tables in gen_kbd_map.py, so the drawings follow the
RTL and show the default settings. Black: the LK key pressed.
Grey: PC key, or a key the core never sees. Blue: PC key (reverse map).
The PNGs are the SVGs rendered at 2x (headless Firefox).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_kbd_map import PS2, PS2_401, FN  # noqa: E402

U = 72           # pixels per key unit
PAD = 3          # gap between keys
BLACK, BLUE, GREY = '#000', '#1040e0', '#888'

# LK201/LK401 keycode -> legend; '\n' splits lines, shifted symbol first
LEGEND = {
    0x56: 'Hold\nScreen', 0x57: 'Print\nScreen', 0x58: 'Set-Up', 0x59: 'Data/\nTalk',
    0x5A: 'Break', 0x64: 'F6', 0x65: 'F7', 0x66: 'F8', 0x67: 'F9', 0x68: 'F10',
    0x71: 'F11', 0x72: 'F12', 0x73: 'F13', 0x74: 'F14', 0x7C: 'Help', 0x7D: 'Do',
    0x80: 'F17', 0x81: 'F18', 0x82: 'F19', 0x83: 'F20',
    0x8A: 'Find', 0x8B: 'Insert\nHere', 0x8C: 'Remove', 0x8D: 'Select',
    0x8E: 'Prev\nScreen', 0x8F: 'Next\nScreen',
    0x92: '0', 0x94: '.', 0x95: 'Enter', 0x96: '1', 0x97: '2', 0x98: '3', 0x99: '4',
    0x9A: '5', 0x9B: '6', 0x9C: ',', 0x9D: '7', 0x9E: '8', 0x9F: '9', 0xA0: '-',
    0xA1: 'PF1', 0xA2: 'PF2', 0xA3: 'PF3', 0xA4: 'PF4',
    0xA7: '←', 0xA8: '→', 0xA9: '↓', 0xAA: '↑',
    0xAB: 'Shift', 0xAC: 'Alt\nFunction', 0xAD: 'Compose', 0xAE: 'Shift', 0xAF: 'Ctrl',
    0xB0: 'Lock', 0xB1: 'Compose', 0xB2: 'Alt\nFunction',
    0xBC: '<X]', 0xBD: 'Return', 0xBE: 'Tab', 0xBF: '~\n`', 0xC0: '!\n1', 0xC1: 'Q',
    0xC2: 'A', 0xC3: 'Z', 0xC5: '@\n2', 0xC6: 'W', 0xC7: 'S', 0xC8: 'X', 0xC9: '>\n<',
    0xCB: '#\n3', 0xCC: 'E', 0xCD: 'D', 0xCE: 'C', 0xD0: '$\n4', 0xD1: 'R', 0xD2: 'F',
    0xD3: 'V', 0xD4: '', 0xD6: '%\n5', 0xD7: 'T', 0xD8: 'G', 0xD9: 'B', 0xDB: '^\n6',
    0xDC: 'Y', 0xDD: 'H', 0xDE: 'N', 0xE0: '&\n7', 0xE1: 'U', 0xE2: 'J', 0xE3: 'M',
    0xE5: '*\n8', 0xE6: 'I', 0xE7: 'K', 0xE8: '<\n,', 0xEA: '(\n9', 0xEB: 'O', 0xEC: 'L',
    0xED: '>\n.', 0xEF: ')\n0', 0xF0: 'P', 0xF2: ':\n;', 0xF3: '?\n/', 0xF5: '+\n=',
    0xF6: '}\n]', 0xF7: '|\n\\', 0xF9: '_\n-', 0xFA: '{\n[', 0xFB: '"\n\'',
}

# US 104-key layout: rows of
# (x, y, w, h, PC name, (extended, set-2 code))
ESC, PAUSE, LWIN, RWIN, MENU, RCTRL = (0, 0x76), (1, 0x77), (1, 0x1F), (1, 0x27), (1, 0x2F), (1, 0x14)


def pc_layout():
    k = []

    def row(y, x, keys):
        for name, w, code in keys:
            if name:
                k.append((x, y, w, 1, name, code))
            x += w
    row(0, 0, [('Esc', 1, ESC)])
    for x0, names in ((2, 'F1 F2 F3 F4'), (6.5, 'F5 F6 F7 F8'), (11, 'F9 F10 F11 F12')):
        codes = {'F1': 0x05, 'F2': 0x06, 'F3': 0x04, 'F4': 0x0C, 'F5': 0x03, 'F6': 0x0B,
                 'F7': 0x83, 'F8': 0x0A, 'F9': 0x01, 'F10': 0x09, 'F11': 0x78, 'F12': 0x07}
        row(0, x0, [(n, 1, (0, codes[n])) for n in names.split()])
    row(0, 15.25, [('PrtSc', 1, (1, 0x7C)), ('ScrLk', 1, (0, 0x7E)), ('Pause', 1, PAUSE)])
    y = 1.5
    row(y, 0, [(n, 1, (0, c)) for n, c in zip('` 1 2 3 4 5 6 7 8 9 0 - ='.split(),
               (0x0E, 0x16, 0x1E, 0x26, 0x25, 0x2E, 0x36, 0x3D, 0x3E, 0x46, 0x45, 0x4E, 0x55))]
        + [('Backspace', 2, (0, 0x66))])
    row(y + 1, 0, [('Tab', 1.5, (0, 0x0D))] + [(n, 1, (0, c)) for n, c in zip(
        'Q W E R T Y U I O P [ ]'.split(),
        (0x15, 0x1D, 0x24, 0x2D, 0x2C, 0x35, 0x3C, 0x43, 0x44, 0x4D, 0x54, 0x5B))]
        + [('\\', 1.5, (0, 0x5D))])
    row(y + 2, 0, [('Caps Lock', 1.75, (0, 0x58))] + [(n, 1, (0, c)) for n, c in zip(
        "A S D F G H J K L ; '".split(),
        (0x1C, 0x1B, 0x23, 0x2B, 0x34, 0x33, 0x3B, 0x42, 0x4B, 0x4C, 0x52))]
        + [('Enter', 2.25, (0, 0x5A))])
    row(y + 3, 0, [('Shift', 2.25, (0, 0x12))] + [(n, 1, (0, c)) for n, c in zip(
        'Z X C V B N M , . /'.split(), (0x1A, 0x22, 0x21, 0x2A, 0x32, 0x31, 0x3A, 0x41, 0x49, 0x4A))]
        + [('Shift', 2.75, (0, 0x59))])
    row(y + 4, 0, [('Ctrl', 1.25, (0, 0x14)), ('Win', 1.25, LWIN), ('Alt', 1.25, (0, 0x11)),
                   ('Space', 6.25, (0, 0x29)), ('Alt', 1.25, (1, 0x11)), ('Win', 1.25, RWIN),
                   ('Menu', 1.25, MENU), ('Ctrl', 1.25, RCTRL)])
    row(y, 15.25, [('Insert', 1, (1, 0x70)), ('Home', 1, (1, 0x6C)), ('PgUp', 1, (1, 0x7D))])
    row(y + 1, 15.25, [('Delete', 1, (1, 0x71)), ('End', 1, (1, 0x69)), ('PgDn', 1, (1, 0x7A))])
    row(y + 3, 16.25, [('↑', 1, (1, 0x75))])
    row(y + 4, 15.25, [('←', 1, (1, 0x6B)), ('↓', 1, (1, 0x72)), ('→', 1, (1, 0x74))])
    row(y, 18.5, [('Num', 1, (0, 0x77)), ('/', 1, (1, 0x4A)), ('*', 1, (0, 0x7C)), ('-', 1, (0, 0x7B))])
    row(y + 1, 18.5, [('7', 1, (0, 0x6C)), ('8', 1, (0, 0x75)), ('9', 1, (0, 0x7D))])
    row(y + 2, 18.5, [('4', 1, (0, 0x6B)), ('5', 1, (0, 0x73)), ('6', 1, (0, 0x74))])
    row(y + 3, 18.5, [('1', 1, (0, 0x69)), ('2', 1, (0, 0x72)), ('3', 1, (0, 0x7A))])
    row(y + 4, 18.5, [('0', 2, (0, 0x70)), ('.', 1, (0, 0x71))])
    k.append((21.5, y + 1, 1, 2, '+', (0, 0x79)))
    k.append((21.5, y + 3, 1, 2, 'Enter', (1, 0x5A)))
    return k


def lines(code, color):
    return [(t, color) for t in LEGEND[code].split('\n')] if code in LEGEND else []


def pc_labels(ps2):
    """PC key code -> label lines, with the default settings."""
    out = {code: lines(ps2[code], BLACK) if code in ps2 else []
           for _, _, _, _, _, code in pc_layout()}
    out[ESC] = [('F11', BLACK)]
    out[PAUSE] = lines(0x7D, BLACK)
    out[MENU] = []
    out[RCTRL] = [('Fn', BLACK)]
    return out


def fn_strip(y):
    """Fn layer: label plus small F1-F10 keys showing what Fn+Fx sends."""
    names = 'F1 F2 F3 F4 F5 F6 F7 F8 F9 F10'.split()
    codes = (0x05, 0x06, 0x04, 0x0C, 0x03, 0x0B, 0x83, 0x0A, 0x01, 0x09)
    keys = [(8.5 + i, y, 1, 0.8, n, lines(FN[c], BLACK), 13)
            for i, (n, c) in enumerate(zip(names, codes)) if c in FN]
    text = [('Hold Fn (Right Ctrl):   Fn +', 8.4 * U, BLACK)]
    s = ['<text x="%.1f" y="%.1f" font-size="13" text-anchor="end" fill="%s">%s</text>'
         % (x, (y + 0.45) * U + 5, c, esc(t)) for t, x, c in text]
    return keys, s


def fit(text, w, size):
    """Font size that fits text in w pixels (sans glyphs ~0.6 em)."""
    return min(size, w / (0.62 * max(len(text), 1)))


def key_svg(x, y, w, h, corner, lab, size=15, notch=0):
    """Key outline; notch cuts the bottom-left corner (LK201 Return)."""
    px, py, pw, ph = x * U + PAD, y * U + PAD, w * U - 2 * PAD, h * U - 2 * PAD
    if notch:
        nx, ny = px + notch * U, py + U - 2 * PAD
        s = ['<path d="M%.1f %.1fH%.1fV%.1fH%.1fV%.1fH%.1fZ" fill="#fff" stroke="#222" '
             'stroke-width="1.5" stroke-linejoin="round"/>'
             % (px, py, px + pw, py + ph, nx, ny, px)]
        px, pw = nx, pw - notch * U
    else:
        s = ['<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="6" fill="#fff" '
             'stroke="#222" stroke-width="1.5"/>' % (px, py, pw, ph)]
    if corner:
        s.append('<text x="%.1f" y="%.1f" font-size="9" fill="%s">%s</text>'
                 % (px + 4, py + 11, GREY, esc(corner)))
    if lab:
        sizes = [fit(t, pw - 10, size if len(lab) < 4 else 11.5) for t, _ in lab]
        top = 12 if corner else 0
        shrink = min(1, (ph - top - 4) / (sum(sizes) * 1.15))
        sizes = [sz * shrink for sz in sizes]
        total = sum(sizes) * 1.15
        ty = py + top + (ph - top - total) / 2
        for (t, c), sz in zip(lab, sizes):
            ty += sz * 1.15
            s.append('<text x="%.1f" y="%.1f" font-size="%.1f" fill="%s" text-anchor="middle">%s</text>'
                     % (px + pw / 2, ty - sz * 0.25, sz, c, esc(t)))
    return s


def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def svg(keys, width, height, notes, extra=()):
    s = ['<?xml version="1.0" encoding="UTF-8"?>',
         '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" '
         'font-family="DejaVu Sans, Verdana, Arial, sans-serif">' % (width, height, width, height),
         '<rect width="100%" height="100%" fill="#fff"/>']
    for k in keys:
        s += key_svg(*k)
    s += extra
    y = height - 12 * len(notes) - 6
    for parts in notes:
        x = PAD
        s.append('<text x="%d" y="%d" font-size="13">' % (x, y) + ''.join(
            '<tspan fill="%s">%s</tspan>' % (c, esc(t)) for t, c in parts) + '</text>')
        y += 18
    s.append('</svg>')
    return '\n'.join(s) + '\n'


def pc_map(ps2, lk401):
    lab = pc_labels(ps2)
    keys = [(x, y, w, h, name, lab.get(code, [])) for x, y, w, h, name, code in pc_layout()]
    missing = set(ps2) - {k[5] for k in pc_layout()} - {(0, 0x61)}   # ISO key
    assert not missing, missing
    fkeys, ftext = fn_strip(6.6)
    board = 'LK401' if lk401 else 'LK201'
    notes = [[('Black: %s key.  ' % board, BLACK), ('Grey (corner): PC key.  ', GREY),
              ('Win+F12: MiSTer menu.', BLACK)],
             [('VXT 2000.  Esc: F11.  '
               + ('Right Alt and Win: LK401 mode only.' if lk401 else ''), BLACK)]]
    return svg(keys + fkeys, int(22.5 * U) + 2 * PAD, int(7.5 * U) + 18 * len(notes) + 16, notes, ftext)


# LK201 layout: (x, y, w, h, keycode); Return spans two rows
def lk201_layout():
    k = []

    def row(y, x, codes, w=1):
        for c in codes:
            if c is not None:
                k.append((x, y, w, 1, c))
            x += w
    row(0, 0, [0x56, 0x57, 0x58, 0x59, 0x5A])
    row(0, 6, [0x64, 0x65, 0x66, 0x67, 0x68])
    row(0, 12, [0x71, 0x72, 0x73, 0x74])
    row(0, 17, [0x7C])
    k.append((18, 0, 2, 1, 0x7D))
    row(0, 21, [0x80, 0x81, 0x82, 0x83])
    y = 1.5
    row(y, 0.5, [0xBF, 0xC0, 0xC5, 0xCB, 0xD0, 0xD6, 0xDB, 0xE0, 0xE5, 0xEA, 0xEF, 0xF9, 0xF5])
    k.append((13.5, y, 1.5, 1, 0xBC))
    row(y + 1, 0, [0xBE], 1.5)
    row(y + 1, 1.5, [0xC1, 0xC6, 0xCC, 0xD1, 0xD7, 0xDC, 0xE1, 0xE6, 0xEB, 0xF0, 0xFA, 0xF6])
    row(y + 2, 0, [0xAF], 1)
    row(y + 2, 1, [0xB0], 1)
    row(y + 2, 2, [0xC2, 0xC7, 0xCD, 0xD2, 0xD8, 0xDD, 0xE2, 0xE7, 0xEC, 0xF2, 0xFB])
    row(y + 2, 13, [0xF7])
    row(y + 3, 0, [0xAE], 1.5)
    row(y + 3, 1.5, [0xC9, 0xC3, 0xC8, 0xCE, 0xD3, 0xD9, 0xDE, 0xE3, 0xE8, 0xED, 0xF3])
    row(y + 3, 12.5, [0xAB], 2.5)
    row(y + 4, 1.5, [0xB1], 2)
    row(y + 4, 3.5, [0xD4], 9)
    row(y, 15.5, [0x8A, 0x8B, 0x8C])
    row(y + 1, 15.5, [0x8D, 0x8E, 0x8F])
    row(y + 3, 16.5, [0xAA])
    row(y + 4, 15.5, [0xA7, 0xA9, 0xA8])
    row(y, 19, [0xA1, 0xA2, 0xA3, 0xA4])
    row(y + 1, 19, [0x9D, 0x9E, 0x9F, 0xA0])
    row(y + 2, 19, [0x99, 0x9A, 0x9B, 0x9C])
    row(y + 3, 19, [0x96, 0x97, 0x98])
    k.append((22, y + 3, 1, 2, 0x95))
    k.append((19, y + 4, 2, 1, 0x92))
    row(y + 4, 21, [0x94])
    return k


def pack(names, w):
    """Join names with ', ' into lines of about 9 characters per key unit."""
    out = []
    for n in names:
        if out and len(out[-1]) + 2 + len(n) <= 9 * w:
            out[-1] += ', ' + n
        else:
            out.append(n)
    return out


def lk201_reverse():
    pc = {}
    for _, _, _, _, name, code in pc_layout():
        if code in PS2 and code not in (LWIN, RWIN, MENU):
            pc.setdefault(PS2[code], []).append(('kp ' if code[1] in KP and code[0] == KP[code[1]]
                                                 else '') + name)
    pc[0x7D] = ['Pause']
    for c, k in FN.items():   # Fn only where no plain PC key exists
        name = next(n for _, _, _, _, n, cd in pc_layout() if cd == (0, c))
        if k not in pc:
            pc[k] = ['Fn+' + name]
    pc[0x71].insert(0, 'Esc')
    keys = []
    for x, y, w, h, code in lk201_layout() + [(13.5, 2.5, 1.5, 2, 0xBD)]:
        lab = lines(code, BLACK)
        # a PC key named like the LK201 key needs no label
        same = LEGEND[code].split('\n') if len(LEGEND[code]) == 3 else [LEGEND[code]]
        names = [n for n in dict.fromkeys(pc.get(code, [])) if y == 0 or n.replace('kp ', '') not in same]
        lab += [(n, BLUE) for n in pack(names, w)]
        keys.append((x, y, w, h, None, lab, 15, 0.5 if code == 0xBD else 0))
    notes = [[('Black: LK201 key.  ', BLACK), ('Blue: PC key that presses it (none: same name).  ', BLUE),
              ('Fn+: hold Fn (default Right Ctrl, Fn key option).', BLACK)]]
    return svg(keys, int(25 * U) + 2 * PAD, int(6.5 * U) + 18 * len(notes) + 16, notes)


# set-2 codes shared by keypad and other keys: code -> extended flag of the keypad one
KP = {0x77: 0, 0x4A: 1, 0x7C: 0, 0x7B: 0, 0x6C: 0, 0x75: 0, 0x7D: 0, 0x79: 0, 0x6B: 0, 0x73: 0,
      0x74: 0, 0x69: 0, 0x72: 0, 0x7A: 0, 0x70: 0, 0x71: 0, 0x5A: 1}


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
        os.path.dirname(os.path.abspath(__file__)), '..', 'docs', 'img')
    for name, text in (('keymap-lk401.svg', pc_map(PS2_401, True)),):
        open(os.path.join(out, name), 'w').write(text)
        print(name)


if __name__ == '__main__':
    main()
