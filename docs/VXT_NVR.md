# DEC VXT 2000 NVR map

MK48Z18, 8 KB. NVR byte n is at VAX 0x20090000 + 4n (byte lane 0). Offsets
below are NVR byte offsets (= image file offsets). ROM addresses
are for ROM V1.5 (base 0x20040000). "EX" addresses are offsets in
the unpacked VXTEX020A image.

## 1. ROM validity test (no checksum)

Self-test routine 0x20049E6C (NVR test, error printed as "?20 NVR ERR"):

1. Byte 0x0D must be 0x55, else status 4 ("battery bad / NVR invalid").
2. Bytes 0x23-0x26 must be 55 AA 33 0F (table 0x2006702C, check 0x2004A004),
   else status 0x40.
3. Walking-bit RAM test (0x2004A074) on bytes selected by a bitmap:
   valid NVR -> bitmap 0x20067040 = bytes 0x16-0x1C only (scratch, left
   holding the last test pattern); invalid NVR or "init" call -> bitmap
   0x20067030 = bytes 0x09-0x3F and 0x6C-0x7F.
4. If invalid and the init flag is set: write defaults (0x2004A138). If
   byte 0x02 was 0x55 (set by the NVR-clear routine 0x2004A216, which zeroes
   bytes 0-0x1F9F then restarts) it clears 0x02, sets 0x07=0x77, 0x08=0x00
   and passes; otherwise the error stays (blank NVR -> "?20 NVR ERR", stop at
   >>>). Finally 0x0D=0x55.

Defaults routine 0x2004A138: zero bytes 0x07-0x7F except 0x0D and 0x41-0x6F,
then 0x23-0x26 = 55 AA 33 0F, 0x0E=0x62, 0x30=0x86, 0x0D=0x55, 0x07=0x77,
0x08=0x02, 0x1E=0xFF. Bytes 0x00-0x06 and everything >= 0x80 are untouched.

So the ROM accepts any image with 0x0D=0x55 and the signature.

## 2. ROM-owned bytes 0x00-0x7F

Console SET/SHOW use 0x20057324 (read) / 0x20057370 (write)(base, offset,
count, buf); offset = NVR byte. Keyword list at 0x20067120; SET dispatch
casel 0x20047B7E, SHOW casel 0x20046F7D.

| Byte | Field | Default | Notes |
|---|---|---|---|
| 0x02 | NVR-clear flag | 00 | 0x55 = cleared by the ROM, re-init quietly |
| 0x07 | serial line params (guess) | 77 | Software reads it (EX 0xDCA76): low and high nibble = two 4-bit codes (guess: TX/RX speed) |
| 0x08 | serial line params (guess) | 02 | Software uses bits 0-1 and 4-5 (EX 0xDCA62) |
| 0x0D | valid marker | 55 | required |
| 0x0E | HALT bits 0-1 and 4-5 (both = value 1-3); bits 2-3 cleared at power-up; MOP bit 6; TRIGGER bit 7 | 62 | HALT=2, MOP=1, TRIGGER=0 |
| 0x0F | bit 6 = KBD set; bits 0-5 cleared at power-up | 00 | 00 -> ROM asks for a keyboard language |
| 0x10 | KBD code, encoded | 00 | SET KBD n stores T[n], T = 03 06 0A 00 04 0E 0D 02 09 05 0C 0F 0B 01 00 00 (0x2006700C). n: 0 Dansk, 1 Deutsch, 2 Deutsch (Schweiz), 3 English, 4 English (British/Irish), 5 Espanol, 6 Francais, 7 Francais (Canadien), 8 Francais (Suisse Romande), 9 Italiano, 10 Nederlands, 11 Norsk, 12 Portugues, 13 Suomi, 14 Svenska, 15 Vlaams |
| 0x11 | console device ID | 00 | written by self-test (0x200423F9...), SET CONSOLE |
| 0x12-0x15 | console context pointer | 00 | written at power-up, used by the exception path (0x200402E0) |
| 0x16-0x1C | RAM-test scratch | 00 | |
| 0x1E | hardware value for reg 0x20150800 | FF | 0x20051440 (guess: option/ID cache) |
| 0x1F-0x21 | memory size cache (24 bit) | 00 | memory test 0x20053AC8 |
| 0x22 | VIDEO | 00 | SET VIDEO (0-255) |
| 0x23-0x26 | signature | 55 AA 33 0F | required |
| 0x27-0x29 | PSWD hash (24 bit) | 00 | hash 0x200573DC over 16 chars, not decoded |
| 0x2A | bit 7 PSE (needs PSWD); bit 6 cleared at power-up | 00 | |
| 0x2B-0x2E | BFLG (longword, LE) | 0 | SET BFLG; SET BOOT /R5: also writes it |
| 0x30 | bit 7 FBOOT; bits 0-2 another 0-7 setting (0x20047AA4, not in the SET table) | 86 | |
| 0x31 | BOOT device string length | 00 | SET BOOT |
| 0x32-0x40 | BOOT device string (ASCII, e.g. ESA0) | 0 | max 15 (guess: 0x41 starts scratch) |
| 0x41-0x6F | power-up and exception scratch (R0/IPL saves, memory map, failed-device bytes 0x68-0x6F) | 0 | rewritten every power-up; leave 0 |
| 0x70-0x7F | unused by defaults | 0 | |

DIAGENV and RADIX are RAM only.

## 3. ROM network-boot block 0x100-0x137

| Byte | Field | Notes |
|---|---|---|
| 0x100 | low nibble: MOP version to try first (3 = V3, 8 = V4) ; high nibble 0x10 + low 5 = other boot state | ROM 0x200689EC, 0x2006A184; leave 0 |
| 0x110-0x111 | checksum of the MOP load name (LE) | see below |
| 0x112-0x131 | MOP load file name, ASCII, NUL padded (32 bytes) | ROM 0x20068876 |
| 0x133 | flags: bit 4 = name set by software, bit 0 = ROM MOP toggle | software writes 0x10 (set) or 0x11 |
| 0x134-0x135, 0x136-0x137 | LASTport group code (LE, 0-1023), stored twice; used only when both copies match | software, EX 0x2E640 |

MOP load name checksum (ROM 0x20069F0C): with n = strlen(name),
`~(sum of bytes name[0 .. ceil(n/2)-1]) & 0xFFFF` (only the first half of
the bytes is summed). If the first byte is 0 or the checksum does not match,
the ROM asks for "VXTLDR" (or "VXTLDR1" when the SPX major ID is 1). The
V2.1 software writes this field ("Setting MOP name to VXTLDR1"). So a generated NVR can make the ROM ask our MOP
server for e.g. VXT021KT10 directly. (Whether the same name is used for the
BOOTP/TFTP file was not checked.)

## 4. Software resource block 0x200-0x1FFF

Driver: EX 0x346C0 (open), 0x34800 (read), 0x348BC (write), 0x349C0
(check), 0x34AAC (close-for-write: sum + header). Base = NVR VA + 0x800 =
NVR byte 0x200.

| Byte | Field |
|---|---|
| 0x200-0x201 | checksum, LE: 16-bit sum of the data bytes, each sign-extended (cvtbl) |
| 0x202-0x203 | data length, LE. 0 = no database (built-in defaults). Must be < 0x1DFF ("Bad Length in NVR %d") |
| 0x204.. | data |

Bad checksum -> "Check_checksum: Bad NVR Checksum" and the block is
ignored. All "files" opened on the nvr device (VXT_G_[LOCAL].XRM,
VXT_T_..._[LOCAL].XRM, VXTNVR) share this one stream; reads run to the end
of the NVR, so pad with zeros after the data.

The data is an X resource database in Xlib XrmPutFileDatabase text form
(the Xrm dump strings ":\t%s\n", "\\n\\\n" are at EX 0x2BC74):
`name:\tvalue\n` per line. Names are the Terminal Manager resource names
(fallback table at EX 0x99C1, 16-byte records {name, type 1=string 2=int,
default, page}), e.g.:

* network: tm.tcp (enable), tm.tcp_ip_address, tm.tcp_subnet_mask,
  tm.nameserver_primary, tm.nameserver_secondary, tm.domain_name,
  tm.tcp_routes, tm.decnet, tm.decnet_address
* hosts/sessions: tm.host_list, tm.num_hosts, tm.autostart_list,
  tm.create{lat,telnet,latx,ipx,decnet,decnetx}_{host_list,num_hosts,text},
  tm.lat_groupcodes_list
* fonts: tm.fontpath_list, tm.fontpath_current (default "System Default")
* display: tm.display_foreground, tm.display_background, tm.display_pattern,
  tm.pointer_foreground/background, tm.screen_saver_*
* keyboard/language: keyboard_dialect, *xnlLanguage, tm.bell_*,
  tm.keyclick_*, tm.autorepeat_mode, tm.lock_state
* serial: tm.serial_* ; LAT timers tm.lat_*
* locks: Vxt.lock_* ; misc Vxt.dontpromptforttag, Vxt.config.configFile /
  configGroup / configIndex

Network resource files fetched at boot (//tftp//vxt#e.xrm etc.) override the
NVR values (docs/VXT_NETSERVICES.md).

GUESS / to verify on the board: that the stream holds exactly the names
above with no prefix. Check by changing one setting in the Terminal Manager,
saving to NVR, uploading the NVR and running `vxtnvr.py decode`.

## 5. Built-in colour defaults

With an empty software block (length 0) the software uses its built-in
defaults (EX table): tm.display_foreground "white", tm.display_background "#356",
tm.display_pattern "1" (these three point at writable 10-byte buffers at
EX 0x98F3/0x98FD/0x9907, so code may change them at run time, e.g. for a
monochrome screen; not traced), tm.pointer_foreground black,
tm.pointer_background white, *Foreground black, *Background #CACAAAAA9191,
*highlightColor black, *topShadowColor #dcdcbcbca3a3, *bottomShadowColor
#989878786767, Vxt.lock_window_colors disable, Vxt.lock_screen_background
disable, tm.host_list "" (tm.num_hosts 0).

## 6. Generator recipe

1. Start from the ROM defaults (section 1).
2. Set console fields as needed: 0x0E (HALT/MOP/TRIGGER), 0x0F bit 6 +
   0x10 (KBD, so the ROM does not ask for a language), 0x2B (BFLG), 0x31/0x32
   (BOOT), 0x30 bit 7 (FBOOT).
3. Optional MOP load name: 0x112 name, 0x110/0x111 checksum, 0x133 = 0x10.
4. Optional LASTport group code at 0x134 and 0x136.
5. Optional resource text at 0x204, header at 0x200 (sum) and 0x202 (len).

`vxtnvr.py build OUT` with no options rebuilds the factory-default image
byte-identically; `vxtnvr.py decode IN` prints every field.
