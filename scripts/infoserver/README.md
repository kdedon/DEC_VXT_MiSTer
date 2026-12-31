# InfoServer emulator

`infoserver.py` puts a DEC InfoServer for the VXT 2000 on your network.
It serves a real terminal or the MiSTer core. The VXT loader comes by
MOP. The system image, fonts and settings files come as LASTport/Disk
virtual disks, and each terminal gets a page file. This is the
"server-based" boot of the VXT manuals.

## Requirements

- Linux, Python 3, root (it uses raw sockets). Only the standard library
  is needed.
- The VXT V2.1 software kit files.
- Keep `infoserver/` next to `mister/`, because it uses
  `mister/vxtboot.py`. Do not run `vxtboot.py` on the same interface at
  the same time: both would answer MOP.

## Kit files

Put the kit files in one directory (`KIT` below). The server uses
whichever of these it finds:

| File | Served as |
|---|---|
| `VXTLDR021.SYS` | MOP load (`VXTLDR`) |
| `VXT021KT10.SYS` | `VXT.SYS`, `VXT021.SYS` |
| `VXTEX020A.SYS` | `VXTEX.SYS`, `VXTEX020.SYS` |
| `VXT_V2_1.FNT` | fonts |
| `VXT.PWD` | VXT manager password |
| `VXT_G_.XRM` | Unregistered Terminals work group |
| `VXT_VER_021.DAT` | `VXT_VER_.DAT` |

`--config FILE` or `--service "NAME NAMESPACE ro|rw FILE"` add more
services.

## Running it

On a Linux box on the same LAN as the terminal:

```
sudo python3 infoserver/infoserver.py --if eth0 --kit KIT --pagedir PAGES
```

On the MiSTer, copy `infoserver/`, `mister/` and the kit there, load the
core with OSD **Network interface** = `tap0`, then run as root:

```
python3 infoserver/infoserver.py --if tap0 --ip --kit KIT --pagedir PAGES
```

- The server waits for `tap0` to appear, and reopens it when a core load
  recreates it.
- `--ip` adds BOOTP, RARP and TFTP, as `vxtboot.py` does.
- On a LAN, `--lan SERVER --terminal MAC=ADDRESS` gives terminals their
  IP addresses as `vxtboot.py` does, answering only the Ethernet
  addresses listed (repeat `--terminal` for each). Leave it out if the LAN
  already has a BOOTP server for them.
- One server boots any number of terminals; each gets its own page file
  and terminal file.
- `-v` logs every LASTport frame.

On the terminal, the defaults already boot from the server. Check
Customize Boot: **Primary Boot** = MOP, **MOP Boot File** = default,
LASTport group code 0 (`--group` on the server must match).

## First-time registration

A new terminal joins the Unregistered Terminals group and shows "READ
ONLY terminal". Register it once from the Terminal Manager. The
configuration manager guide covers this in sections 3.3 to 3.5.

1. **Customize > Configuration... > Resource Management...**
2. **Create > Create Work Group...**
   - Pick the server `LAD_<mac>`.
   - Type a group name and its password twice, then click **OK**.
   - At the prompt, give the VXT manager password `VXT`.
3. **Create > Create Terminal...**
   - Pick the server and the new group.
   - Type the terminal's Ethernet address (shown on the ROM banner), then
     click **OK**.
4. Reboot the terminal. It should report "This terminal belongs to the
   <group> work group". Settings saved from Customize are then kept.

## What is kept in PAGES

Everything in `PAGES` survives restarts.

| Path | Contents |
|---|---|
| `8/VXT.PWD` | The manager password: a writable copy of the kit file. |
| `7/VXT_G_<group>.XRM` | Work group files. |
| `9/VXT_T_<mac>_<group>.XRM` | Terminal files. |
| `10/VXT$PAGEFILE_<mac>` | Page files (sparse). |
| `index.json` | The list of created services. |

- The terminal's configuration manager creates the work group and
  terminal files.
- A page file is deleted after the terminal has been away for the
  timeout it asked for (default 60 minutes, `--page-timeout`).
- To return a terminal to factory settings, delete its terminal file.
- `--page-quota` and `--page-limit` cap the space used.

## Differences from a real InfoServer

- Services are plain files. There are no disks, partitions, CD-ROMs or
  management console, and the service list is fixed at start.
- Connect passwords are not checked. The VXT checks the manager
  password itself against `VXT.PWD`.
- `VXT.PWD` is writable (the VXT opens it for writing to check the
  password). `--read-only-password` serves the kit file read-only, and
  the check then fails.
- The last reply to a solicit or summary carries status 1, not 3 ("end of
  list"), because the VXT loader drops replies with status 3.
- Extras a real InfoServer lacks:
  - `--open-group` makes the Unregistered group writable.
  - `--workgroup NAME` gives new terminals the group `NAME`.
  - `--terminal-files` creates terminal files without the configuration
    manager.
- One LASTport group per server. Checksums are only required with
  `--checksum`.

## Tests

`python3 infoserver/test_infoserver.py` checks message layouts against
the specifications. It also replays a session captured from an
InfoServer 150, and frames logged from a VXT, and plays the loader's
boot with lost frames. `VXT_FILES=KIT` makes it use the real kit files.
