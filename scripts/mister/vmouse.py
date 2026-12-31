#!/usr/bin/env python3
# Virtual USB mouse through uinput: vmouse.py <op> [...]
#   m:DX:DY   move by DX,DY (split into steps of at most 20)
#   l / r / mid   click left / right / middle
#   ld / lu   press / release left
#   w:MS      wait MS milliseconds
import fcntl, os, struct, sys, time

# events go to whatever machine runs this: refuse anywhere but a MiSTer
if not (os.path.isfile('/tmp/CORENAME') and os.path.isdir('/media/fat')):
    sys.exit('vmouse.py: not on a MiSTer (no /tmp/CORENAME or /media/fat), nothing sent')

EV_SYN, EV_KEY, EV_REL = 0, 1, 2
REL_X, REL_Y = 0, 1
BTN = {'l': 0x110, 'r': 0x111, 'mid': 0x112}

fd = os.open('/dev/uinput', os.O_WRONLY | os.O_NONBLOCK)
fcntl.ioctl(fd, 0x40045564, EV_KEY)
for b in BTN.values():
    fcntl.ioctl(fd, 0x40045565, b)
fcntl.ioctl(fd, 0x40045564, EV_REL)
fcntl.ioctl(fd, 0x40045566, REL_X)
fcntl.ioctl(fd, 0x40045566, REL_Y)
dev = struct.pack('80sHHHHi', b'vmouse', 3, 0x1234, 0x5679, 1, 0) + b'\0' * (64 * 4 * 4)
os.write(fd, dev)
fcntl.ioctl(fd, 0x5501)
time.sleep(2)


def ev(t, c, v):
    s = time.time()
    os.write(fd, struct.pack('llHHi', int(s), int((s % 1) * 1e6), t, c, v))


def syn():
    ev(EV_SYN, 0, 0)


def move(dx, dy):
    while dx or dy:
        sx = max(-20, min(20, dx))
        sy = max(-20, min(20, dy))
        ev(EV_REL, REL_X, sx)
        ev(EV_REL, REL_Y, sy)
        syn()
        dx -= sx
        dy -= sy
        time.sleep(0.03)


def button(b, v):
    ev(EV_KEY, BTN[b], v)
    syn()
    time.sleep(0.1)


for op in sys.argv[1:]:
    p = op.split(':')
    if p[0] == 'm':
        move(int(p[1]), int(p[2]))
    elif p[0] in BTN:
        button(p[0], 1)
        button(p[0], 0)
    elif p[0] == 'ld':
        button('l', 1)
    elif p[0] == 'lu':
        button('l', 0)
    elif p[0] == 'w':
        time.sleep(int(p[1]) / 1000)
    time.sleep(0.2)
time.sleep(1)
fcntl.ioctl(fd, 0x5502)
os.close(fd)
