# DEC VXT 2000 for [MiSTer](https://github.com/MiSTer-devel/Main_MiSTer/wiki)

The DEC VXT 2000 (1991) is a VAX-based X Window terminal. It loads its
system image over Ethernet and runs the X server, window manager and
DECterm locally.

The ROM self-test passes, VXT software V2.1 boots over the network to the
Terminal Manager, and DECterm and X clients work on the mono frame buffer
or the SPX colour board.

<table>
<tr><td width="50%" align="center"><img src="docs/img/vxt-selftest.png" alt="Boot ROM V1.5 after its self-test, asking for a network boot"><br><sub>Boot ROM V1.5 after its self-test, asking for a network boot</sub></td><td width="50%" align="center"><img src="docs/img/vxt-spx-colour.png" alt="SPX colour, 1280x1024: Terminal Manager and X clients"><br><sub>SPX colour, 1280x1024: Terminal Manager and X clients</sub></td></tr>
<tr><td width="50%" align="center"><img src="docs/img/vxt-spx-grey.png" alt="SPX greyscale, 1280x1024: the same desktop"><br><sub>SPX greyscale, 1280x1024: the same desktop</sub></td><td width="50%" align="center"><img src="docs/img/vxt-mono.png" alt="Mono frame buffer, 1024x864: Terminal Manager and X clients"><br><sub>Mono frame buffer, 1024x864: Terminal Manager and X clients</sub></td></tr>
</table>

The X clients run on a PC, their connection forwarded over SSH through
the MiSTer to the VXT.

## Features

- VAX CPU (SOC) with memory management and floating point, 2 to 18 MB RAM.
- Monochrome frame buffer: 1024x768, 1280x1024 or 1024x864.
- SPX graphics: 8-bit colour (or greyscale) at 1280x1024 or 1024x768,
  with its drawing engine.
- LK401 keyboard: the keyboard's own 8051 running DEC's LK401 ROM, keys
  from a USB keyboard, its keyclick and bell on the audio output. Mouse
  from a USB mouse.
- The VXT serial port on the MiSTer UART (9600 baud) or vt-net.
- Video at the DEC monitors' timing:

  | Mode | Pixel clock | Refresh |
  |---|---|---|
  | 1024x768 | 74.37 MHz | 72 Hz |
  | 1024x864 (mono) | 67.09 MHz | 60 Hz |
  | 1280x1024 | 95 MHz | 65.7 Hz |
  | 1280x1024, direct video | 130.8 MHz | 72.56 Hz |

  The scaler can't take 130.8 MHz, so 1280x1024 uses a shorter line.
  The analog VGA output gets the same short line (0.84 us blanking).
  `direct_video=1` gives the real raster; it needs an HDMI-to-VGA adapter
  and has not been tried on hardware yet.
  OSD **Audio & Video** > **Scale** picks normal or integer scaling.
  Sync is separate H and V; `composite_sync=1` in `MiSTer.ini` puts
  composite sync on H.
  With `vrr_mode` the HDMI output follows these rates.
- SGEC Ethernet through the MiSTer's network (tested with `tap0` and
  `eth0`).
- NVR (settings memory) on an SD card image, saved from the OSD or automatically.

## Limitations

- The printer port is modelled as a loopback connector (enough for the
  self-test); nothing is printed.
- `wlan0` does not work: a Wi-Fi access point drops frames that are not
  from the MiSTer's own address. `eth1` and `macvlan` are untested.
- The Ethernet address is 08-00-2B and the last three bytes of the
  MiSTer's own address (eth0's, or wlan0's), so each unit differs. It is
  set at core load: with **Network interface** on, the CPU waits up to 3 s for
  Main to report it. Without it (**Network interface** = Off at load, or no
  answer) it is 08-00-2B-00-00-00 until **Network interface** is on and Reset
  is used.

## Requirements

- A MiSTer with SDRAM.
- The VXT 2000 boot ROM V1.5, the LK401 keyboard ROM and the VXT software
  V2.1 kit (not included).

## Installation

### Core

Copy `VXT2000_*.rbf` to `_Computer/` on the SD card.

### Boot ROM

The V1.5 boot ROM is dumped as two 128 KB EPROMs, `23-249E8.e35` (low
16-bit word) and `23-250E8.e36` (high word). Interleave them 16 bits at a
time into one 256 KB file:

```
python3 -c "a=open('23-249E8.e35','rb').read();b=open('23-250E8.e36','rb').read();open('boot0.rom','wb').write(b''.join(a[i:i+2]+b[i:i+2] for i in range(0,len(a),2)))"
```

Put `boot0.rom` in `games/VXT2000/`; it loads with the core. It can also
be loaded with OSD **Load ROM**.

The two dumps can also be loaded as they are, with OSD **BIOS** >
**Firmware Low** and **Firmware High**. MiSTer remembers them and loads
them at core start; each replaces its half of `boot0.rom`, and **Load
ROM** still overrides both. After loading one half, the CPU waits for the
other.

The CPU starts once all three ROMs (boot, SPX and keyboard) are loaded, as
a real VXT has them all at power-up. Until then the screen stays blank.

### SPX ROM

SPX graphics needs the board's 128 KB option ROM. Put it in
`games/VXT2000/` as `boot1.rom` to load it with the core, or load it with
OSD **Load SPX ROM**. The core waits for it in mono too.

### Keyboard ROM

The LK401 keyboard runs its own 4 KB 8051 ROM (DEC part `23-LK401`,
4096 bytes), dumped from an LK401. Put it in `games/VXT2000/` as
`boot2.rom` to load it with the core, or load it with OSD **Load Keyboard
ROM**.

The LK401's Lock, Compose and Hold Screen lights show on the USB
keyboard's Caps, Num and Scroll Lock. OSD **Audio & Video** > **Keyboard LEDs** also draws all
four, Wait included, in the bottom-right corner of the screen.

### SPX settings

**Graphics** = `SPX colour` (or `SPX greyscale`) and **Display** =
`1280x1024` (other settings give 1024x768). **SPX speed** sets the drawing
engine clock: `20 MHz (VXT)` as on a real VXT, `25 MHz (LCSPX)`, or
`Full`.

### NVR image

The NVR holds the terminal's settings in an 8 KB image.

- Loading the ROM with OSD **Load ROM** or an MGL mounts
  `saves/VXT2000/<ROM name>.sav`. If it does not exist, the core creates it
  with the ROM's defaults.
- `releases/vxt2000.nvr` holds the same defaults. Mount it, or a copy,
  with OSD **NVRAM**; the core mounts it again at the next start.
- `scripts/vxtnvr.py` builds images with other settings, such as a MOP
  load name, and decodes existing ones.

Settings are written back with OSD **System** > **Save NVR**, when the OSD opens after a
change, or, with **NVR autosave** on, 2 s after the last change. Mounting
an image after the CPU has started restarts the terminal, as replacing the
NVR chip would. An MGL that lists an image puts it after the boot ROM,
whose load mounts the save, and before the SPX and keyboard ROMs.

### Boot files

1. Copy `scripts/mister/vxtboot.py` to `games/VXT2000/` and
   `scripts/mister/vxtboot.sh` to `Scripts/`.
2. From the VXT V2.1 software kit, copy `VXT021KT10.SYS` (the system
   image) to `games/VXT2000/vxt/`. `VXTEX020A.SYS` (VXT EX) is optional.
   For the server-based boot see [Server-based](#server-based-infoserver).

## Booting

The ROM loads the system image over the network (MOP, or BOOTP and
TFTP), and the image then asks for its IP address with BOOTP or RARP. The
VXT software has no DHCP. Set **Memory** to 18 MB (10 MB or more).

### On the MiSTer (`tap0`)

The MiSTer is the boot server. The terminal is on a private network with
it: the MiSTer is 10.0.9.1, the terminal 10.0.9.2.

1. Start the server: OSD **Scripts** > `vxtboot`. Running it again stops
   it; the log is `/tmp/vxtboot.log`. To start it at every MiSTer boot,
   add `/media/fat/Scripts/vxtboot.sh` to `/media/fat/linux/user-startup.sh`.
2. Load the core, set **Network interface** to `tap0`, and reset.

The server waits for `tap0` and keeps running across core loads. It
answers MOP, BOOTP, RARP and TFTP. By hand, as root:

```
cd /media/fat/games/VXT2000
python3 vxtboot.py --dir vxt --map VXTLDR=VXT021KT10.SYS --map VXTLDR1=VXT021KT10.SYS
```

X clients on the MiSTer use `DISPLAY=10.0.9.2:0`. From a PC, forward a
port through the MiSTer:

```
ssh -N -L 6010:10.0.9.2:6000 root@<mister>
DISPLAY=localhost:10 xclock
```

These connections come from 10.0.9.1. Allow them in the Terminal Manager:
**Customize** > **Security...**, **Connections Allowed** = `All`, OK. Keep
it across reloads with OSD **System** > **Save NVR** or **NVR autosave**.

### On the LAN (`eth0`)

The terminal joins the MiSTer's LAN with its own Ethernet address and IP
address. The MiSTer cannot be its boot server (Main does not pass the
MiSTer's own frames to the core), so run `vxtboot.py` on another Linux
machine on the LAN. Give it that machine's address and, for each
terminal, its Ethernet address (shown in the Terminal Manager, or
08-00-2B and the last three bytes of the MiSTer's `eth0` address) with a
free IP address:

```
sudo python3 vxtboot.py --dir vxt --if eth0 --lan 192.168.1.10 \
    --terminal 08002B050607=192.168.1.81 --terminal 08002B112233=192.168.1.82 \
    --map VXTLDR=VXT021KT10.SYS --map VXTLDR1=VXT021KT10.SYS
```

BOOTP and RARP answer only the listed terminals, so the router's DHCP
clients are not affected. One server boots any number of MiSTers or real
VXTs. Set **Network interface** to `eth0` and
reset. X clients anywhere on the LAN use `DISPLAY=192.168.1.81:0`, with
**Connections Allowed** = `All` or their host listed.

### Server-based (InfoServer)

`scripts/infoserver/infoserver.py` is a DEC InfoServer: the "server-based"
boot of the VXT manuals. On top of a plain boot it gives the terminal:

- the full DEC font set from the kit's `VXT_V2_1.FNT`, used automatically
  (1190 fonts instead of 23; font path `//lastport`);
- a page file on the server, opened when the terminal runs short of
  memory (System Monitor shows it);
- settings saved on the server, per terminal and work group.

On the MiSTer (`tap0`):

1. Copy `infoserver.py`, `lad.py` and `last.py` from `scripts/infoserver/`
   and `scripts/mister/vxtboot.py` to `games/VXT2000/`, and
   `scripts/infoserver/vxtinfo.sh` to `Scripts/`.
2. Put the kit files in `games/VXT2000/kit/`: `VXTLDR021.SYS`,
   `VXT021KT10.SYS`, `VXT_V2_1.FNT`, `VXT.PWD`, `VXT_G_.XRM`,
   `VXT_VER_021.DAT`.
3. OSD **Scripts** > `vxtinfo` (instead of `vxtboot`; running either one
   stops the other). Page files and settings go to `games/VXT2000/pages/`.
4. Load the core, **Network interface** = `tap0`, reset.

`vxtinfo.sh` creates each terminal's settings file and lets it save
without the VXT configuration manager. On a LAN, run `infoserver.py` on a
Linux machine with `--lan` and `--terminal` as for `vxtboot.py`. See
[scripts/infoserver/README.md](scripts/infoserver/README.md) for the
options, registering terminals and the files kept.

Tested with 18 MB. With 6 MB and SPX the loader did not take the system
image; this is not resolved yet.

### Login sessions (XDMCP)

As on a real VXT, the terminal can open a full session on a Unix host:
the host's `xdm` shows a login window, and logging in starts your window
manager and clients. This needs the terminal on the host's network
(`eth0` above). It has not been tried with this core yet.

On the host (X11R4/R5 `xdm`, as on SunOS 4, Ultrix or 4.4BSD; a current
`xdm` works the same way):

- `Xaccess`: a line `*` lets any terminal ask for a login window
  (`* CHOOSER BROADCAST` adds the host chooser for indirect queries).
- `xdm-config`: `DisplayManager.requestPort: 177` (not 0), so `xdm`
  answers XDMCP.
- `Xservers`: may be empty on a host without its own display.
- Start `xdm` at boot.
- `~/.xsession` (executable) starts the session; it ends when this script
  does:

  ```
  #!/bin/sh
  xrdb -load $HOME/.Xresources
  xterm -geometry 80x24+10+10 &
  exec twm
  ```

On the terminal: Terminal Manager **Create**, Application `XSession`,
Transport `TCP/IP`, the host name or address (or **Any Host** for the first
host that answers), then **Start**. **Save** adds it to the Create menu;
**Customize** > **Startup** > **AutoStart** starts it at every boot.

### Serial port

The VXT serial port is on the MiSTer UART at 9600 baud, 8N1
(`/dev/ttyS1`).

With `vt-netd` running on the MiSTer, OSD **Serial ports** > **Serial port** = `Network` moves
it from the UART to the network (port label `vxt0`); **Net lines** picks
`Raw`, a pty (`/run/mister-serial/vxt0`), `Raw+TCP`, the pty plus raw TCP,
`Dial-out`, a Hayes modem, or `Answer`, a telnet login on TCP 2300. Both items stay greyed until
`vt-netd` answers. Answer mode exposes the port to the LAN without TLS.

### What you see

1. The ROM banner and self-test (**Self-test** = `Full` runs every test).
2. The ROM loads the system image; it reports "Terminal loaded by server:
   ROM" and runs host-based (no paging).
3. The X desktop with the Terminal Manager. Start a DECterm from it.

**HALT** (OSD) stops the CPU at the ROM `>>>` prompt.

## Keyboard

Each PC key presses the LK401 key in the same place (US layout). Grey
labels are the PC keys, black the LK401 keys they press.

![PC keyboard to LK401](docs/img/keymap-lk401.png)

## Fonts

The system image has 23 built-in fonts, enough for the Terminal Manager,
mwm and DECterm. The full DECwindows set (1167 font names: DEC Terminal,
Double Wide, VT330, Menu, the X11R5 families) is in the kit's
`VXT_V2_1.FNT`. The InfoServer serves it as is (see
[Server-based](#server-based-infoserver)); for `vxtboot.py`,
`scripts/mister/vxtfonts.py` unpacks it to a TFTP directory:

```
python3 vxtfonts.py VXT_V2_1.FNT vxt/vxt/fonts/dec
```

where the first `vxt` is the `--dir` given to `vxtboot.py`. Then set the
font path, in Terminal Manager **Customize** or from an X client, to
`//tftp/10.0.9.1/vxt/fonts/dec/fonts.dir`. See
[docs/VXT_NETSERVICES.md](docs/VXT_NETSERVICES.md).

## OSD

| Option | Values (default first) | Effect |
|---|---|---|
| Memory | 18 MB, 16, 12, 8, 4, 2, 6, 10 MB | RAM size; network boot needs 10 MB or more |
| NVRAM | | Mounts the 8 KB NVR image |
| Load ROM | | Loads the 256 KB boot ROM |
| Load SPX ROM | | Loads the 128 KB SPX option ROM |
| Load Keyboard ROM | | Loads the 4 KB LK401 ROM |
| Network interface | Off, eth0, eth1, wlan0, tap0, macvlan | Host interface for the Ethernet; tap0 and eth0 tested |
| System > Save NVR | | Writes the NVR image now |
| System > NVR autosave | Off, On | Writes the NVR image 2 s after the last change |
| System > Self-test | Banner only, Full | Power-on self-test depth |
| Serial ports > Serial port | UART, Network | Where the VXT serial port goes; greyed out until vt-netd answers |
| Serial ports > Net lines | Raw, Raw+TCP, Dial-out, Answer | vt-netd service for the serial port: pty, pty + TCP, Hayes modem, telnet |
| Audio & Video > Graphics | Mono (built-in), SPX colour, SPX greyscale | Frame buffer; SPX needs the SPX ROM |
| Audio & Video > SPX speed | 20 MHz (VXT), 25 MHz (LCSPX), Full | SPX drawing engine clock |
| Audio & Video > Display | 1024x768, 1280x1024, 1024x864 | Resolution; 1024x864 is mono only |
| Audio & Video > Aspect ratio | Original, Full Screen, [ARC1], [ARC2] | |
| Audio & Video > Scale | Normal, V-Integer, Narrower HV-Integer, Wider HV-Integer | |
| Audio & Video > Keyboard LEDs | Off, On | Draws the LK401 lights on screen |
| BIOS > Firmware Low/High | | Loads one EPROM of the boot ROM |
| HALT | | Stops the CPU at the `>>>` prompt |
| Reset | | Resets the core |

Memory, Display, Self-test and Graphics take effect at reset: after a
change the Reset row reads **Apply and reset**. Changing a setting and
changing it back clears the marker.

Release builds hide the debug options (SDRAM test, SDRAM read phase,
fault finding, debug trace) and always run the power-on SDRAM test.

## Building

Quartus Prime Lite 17 (the project is from 17.0, last saved with
17.1.0): open `dec_vax.qpf` and compile. Verilator simulations:
`make -C sim vxt` (see `sim/Makefile`).

`scripts/mister/vxtboot.py` (with `test_vxtboot.py`) is the boot server.
The other scripts are development tools.

## Credits and licence

Based on [r-vax](https://github.com/ragge0/dec_vax), Anders Magnusson's
VAX CPU in Verilog, and its [MiSTer port](https://github.com/Maverick-Shark/dec_vax).

The LK401 keyboard (`rtl/lk201/`, `rtl/mcs51/`, `scripts/gen_kbd_*.py`)
comes from the DEC VT MiSTer core, GPL 3.0 or later.

The core as a whole is GPL 3.0 or later (`LICENSE`). The files taken
from r-vax and its MiSTer port (the CPU in `rtl/`) also carry their
original BSD 2-Clause notice, kept in `rtl/LICENSE.r-vax`.

`dec_vax.sv` (top level) and `sys/` (Template_MiSTer framework) are GPL v2
or later.

## AI disclosure

This core was developed with AI assistance (Claude, by Anthropic): writing and reviewing the RTL, simulation benches and documentation, analysing the original software, and running the hardware tests. Hardware results were checked on a real DE10-Nano.
