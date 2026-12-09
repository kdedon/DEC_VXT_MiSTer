# Network services for host-based VXT V2.1

What VXT021KT10.SYS needs from the network after it has been loaded
directly by the ROM (host-based mode), and what scripts/mister/vxtboot.py
serves.

Sources: VXT V2.1 kit manuals, LASTport Architecture Specification
EK-LASTP-AS-001 (bitsavers), and the image itself: kernel = file bytes
0-0x6CA00 (offsets "K:"), payload = the unpacked sjk1 container at 0x6CA00
(offsets "P:").
Tags: [DOC] manual, [IMG] read from the image, [G] guess.

## What the image does at startup

| Item | Needed? | Details |
|---|---|---|
| IP address | Optional, times out | BOOTP and RARP from the kernel, K:76AE (start) and K:82A8 (retry timer). Retry intervals 1, 2, 4, 8 s; after the 4th timeout (about 15 s) it gives up with a failure flag [IMG]. The message box then says "Unable to determine terminal IP address." (P:73C4B) [IMG]. A RARP reply (op 4) sets the address from the target protocol field and the server from the sender field (K:7C8C) [IMG]. "Determine IP Address" reads address, mask and name server from BOOTP; "User Specified" uses the NVR value [DOC user guide 4.5]. |
| Resource files | Optional | Default resource list "Terminal,//tftp//vxt#e.xrm,Key #e,Key #i,Key #d,Terminal" (P:302676), composite file //tftp//vxtterminals.xrm (P:302A82). `//tftp//` = boot host, `#e` = Ethernet address (manual example 08002b28a744), `#i` = IP address. The config-manager manual (sec. 2.8) gives the same order with the path vxt/config/. Settings in these files override the NVR native resource file. Missing files are skipped [DOC]. |
| Native resource file | Local | Host-based terminals keep it in NVR, reached through a local LAD device: VXT_G_[LOCAL].XRM, VXT_T_<mac>_<name>.XRM (K:2ED01-2ED5E) [IMG]. No network. |
| Fonts | Optional | "Each VXT image provides 23 local fonts" [DOC overview 1.4.1]. The payload holds DEC Terminal 14 (normal, narrow, bold), Bitstream Terminal 18/25, Adobe Helvetica Bold 17 and Courier 17 [IMG], enough for DECterm and mwm. Extra fonts come from a font path set in Customize Font Path: TFTP or NFS (PCF + fonts.dir), LAT service class 4, LASTport (InfoServer font sets) or a font server [DOC]. There is no built-in TFTP font path; "Cannot set TFTP font path until INET is enabled" (P:73293). |
| Time | Not needed | No time client found. The MOP Parameter Load already carries the date and time (vxtboot.py sends it). |
| LASTport (0x8041) | Not for host-based | Used for InfoServer services: system image and VXT$PAGEFILE_ (K:666BE, K:6670D), server-based resource files, font sets. Served by scripts/infoserver/infoserver.py (LASTport/Disk V3.1, checked against InfoServer 150 captures). |
| MOP remote console (0x6002) | Not needed | System ID / console traffic, as on any DEC node. |
| LAT, DECnet | Not needed | Only for sessions the user starts. |

The LEDs cycling 01 to 80 come from a 100-tick timer (K:18AC, 506EE), a
heartbeat, not a wait indicator. Without BOOTP or RARP replies, the
image retries for about 15 s, then starts the X server, window manager
and Terminal Manager with the local fonts and NVR settings.

## Minimal set to serve

1. Only MOP is required.
2. To avoid the 15 s timeout and get TCP/IP: answer BOOTP or RARP with
   10.0.9.2 (server 10.0.9.1, mask 255.255.255.0).
3. TFTP "file not found" for vxt<mac>.xrm and vxtterminals.xrm, so the
   resource lookup fails fast; or serve them to preset settings.
4. Fonts only if a client needs more than the 23 local ones.

## vxtboot.py

* BOOTP: every request is answered with 10.0.9.2; the file field is set
  only when the requested (or default) boot file exists.
* RARP: every request is answered with 10.0.9.2 from the tap0 MAC.
* TFTP: one thread per transfer; a name with directories is looked up
  under --dir (leading "/" or "tftpboot/" removed, ".." refused); only
  boot image names (no extension or .SYS) fall back to the root by their
  last component; "netascii" gets CR LF line ends; missing files get
  error 1.
* LASTport: Advertisement/Solicit messages are decoded (node name,
  service class, service name, descriptor) and logged once per source,
  type and service, with the first 64 bytes in hex. The disk protocol is
  in the LASTport/Disk spec (EK-LASTD-AS-001) and served by
  scripts/infoserver/ (see its README).
* Unit tests: scripts/mister/test_vxtboot.py.

## Fonts

* Font path elements (User Guide 5.3.1): `//tftp/<host>/<path>`,
  `//nfs/<mount>/<path>`, `//lastport[/<server>[/<set>]]`,
  `lat/<host>[/<path>]`, `tcp/<host>[:7000]/<catalogue>` (X11R5 font
  server). Here: `//tftp/10.0.9.1/vxt/fonts/dec/fonts.dir`; the path may
  also end in `/` or name the directory. Set it in Customize Font Path,
  with `Vxt.xserver.fontPath` in a resource file, or by SetFontPath.
* TFTP/NFS directories: the server reads `fonts.dir` (else
  `DECW$FONT_DIRECTORY.DAT`), then optionally `fonts.alias`. The fonts.dir
  count must match its lines; a line with one field rejects the whole
  directory.
* Formats: PCF, SNF, BDF and DECwindows font files, each plain or `.Z`
  (compress); not `.gz`. Any bit order, byte order and glyph pad is
  converted on load. The kit's own PCF files are LSB/LSB, pad 4 (some
  pad 1), unit 1: `bdftopcf -l -L -p4 -u1`. X.Org `.pcf.gz` fonts must be
  gunzipped and `mkfontdir` rerun.
* DEC fonts: VXT_V2_1.FNT in the V2.1 kit is the InfoServer font set
  (readable by the terminal only over LASTport). It holds 1167 names: the
  X11R5 MIT fonts, DECwindows 75/100 dpi, DEC Terminal (DECterm, incl.
  Double Wide, DECtech, DEC APL), VT330, Menu, Interim DM, Present.
  `scripts/mister/vxtfonts.py VXT_V2_1.FNT OUT` unpacks it to .pcf files
  plus fonts.dir (4 corrupt fonts skipped); serve OUT as
  `--dir/vxt/fonts/dec/`. The fonts are DEC copyright under the VXT
  software licence: keep them out of the repository.
* `xexercise.py --test dec_fonts --fontdir OUT` adds the element, lists
  the fonts and checks large-font text against the PCF glyphs.
* VXT021.A-E (OpenVMS BACKUP savesets) carry extra DECterm fonts; not
  unpacked.

## Open

* Whether the kernel's BOOTP request names a file is unknown; the reply
  works either way.
