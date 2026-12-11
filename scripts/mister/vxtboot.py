#!/usr/bin/env python3
"""Network boot server for the VXT 2000 core on the MiSTer's tap0.

Run on the MiSTer after the core is loaded with Network interface = tap0
(Main creates tap0 at every core load, so start this after the load):

    python3 vxtboot.py --dir D [--if tap0] [--map VXTLDR1=VXTLDR021.SYS]

The ROM tries MOP V3, MOP V4, then BOOTP/TFTP, asking for "VXTLDR" (or
"VXTLDR1" when the SPX major ID is 1).  A requested name N is served from
D as N.SYS, N, or the only file named N*.SYS (so VXTLDR finds
VXTLDR021.SYS); --map overrides that.

MOP: answers Request Program with Assistance Volunteer (multicast) or the
first Memory Load (directed), then each Request Memory Load with the next
block and finally Parameter Load with Transfer Address.  A VMS image
header is stripped and its load/transfer addresses are used, as mopd does.
BOOTP/TFTP: tap0 gets 10.0.9.1/24, the client 10.0.9.2; TFTP sends the
file unchanged ("netascii" requests get CR LF line ends).  With --lan the
host keeps its own address and BOOTP and RARP answer only the --terminal
Ethernet addresses, so the router's DHCP clients are left alone.

After the system image starts (host-based) it asks for its IP address by
BOOTP and RARP (4 tries over about 15 s), both answered here with
10.0.9.2.  It then reads optional resource files by TFTP from the boot
host: vxt<ethernet address>.xrm, then vxtterminals.xrm; missing files get
a TFTP "file not found".  A TFTP name with directories (a font path such
as /vxt/fonts/misc/fonts.dir) is looked up under D with its leading "/"
or "tftpboot/" removed; only boot image names fall back to D's root.
LASTport (0x8041) Advertisement and Solicit messages are logged with their
node and service names; LASTport itself (InfoServer disk services) is not
served.  Other Ethernet types (LAT 0x6004, ...) are logged once per source.
Needs root (raw sockets, ip addr).  Ctrl-C, SIGTERM or SIGHUP stops and
removes the address.  A core reload that recreates tap0 is followed.

System image: VXTLDR fetches the image and a pagefile as LASTport/Disk
services (InfoServer only), which this server does not provide.  Instead
load the system image itself, which then runs host-based (no paging,
needs 10 MB or more; the core has up to 18 MB):

    python3 vxtboot.py --dir D --map VXTLDR=VXT021KT10.SYS --map VXTLDR1=VXT021KT10.SYS

(VXTEX020A.SYS for the smaller EX image.)  The image's entry code
selects host-based mode when it was not started by VXTLDR (it then reports
"Terminal loaded by server: ROM").  Without --map, the NVR "MOP Boot
File" (Terminal Manager, Customize Boot) can name the image instead.
Source: VXT V2.1 System Management Overview, sections 1.1.1 and 1.3.
"""
import argparse
import os
import select
import signal
import socket
import struct
import subprocess
import sys
import threading
import time

MOP_DL = 0x6001
MOP_RC = 0x6002
RARP = 0x8035
LAST = 0x8041
SNAP_DL = b"\xaa\xaa\x03\x08\x00\x2b\x60\x01"
ETHER, IEEE8023 = 1, 2

C_MLT, C_MLD, C_ASV, C_RPR, C_RML, C_PLT = 0, 2, 3, 8, 10, 20
C_SID = 7
MAX_DATA = 1492

SRV = "10.0.9.1"
CLI = "10.0.9.2"
MASK = "255.255.255.0"
TERMS = None    # on a LAN: {MAC: address}; BOOTP and RARP answer only these
ADD_SRV = True  # add SRV to the interface (tap0); a LAN host already has it
SO_BINDTODEVICE = 25
PACKET_OUTGOING = 4

ETYPES = {0x0800: "IP", 0x0806: "ARP", 0x6002: "MOP-RC", 0x6003: "DECnet",
          0x6004: "LAT", 0x8035: "RARP", 0x8041: "LAST", 0x9000: "loopback"}
LAST_MSG = {0: "Run", 1: "Start", 2: "Stack", 3: "Stop", 4: "Loop",
            5: "Advertisement", 6: "Solicit Request", 7: "Solicit Response"}


def log(*a):
    print(time.strftime("%H:%M:%S"), *a, flush=True)


def mac(b):
    return ":".join("%02x" % x for x in b)


def find_file(root, name, maps):
    """Path for a requested boot name, or None."""
    name = os.path.basename(name.replace("\\", "/")).strip()
    key = name.upper()
    if key.endswith(".SYS"):
        key = key[:-4]
    if key in maps:
        p = os.path.join(root, maps[key])
        return p if os.path.isfile(p) else None
    try:
        files = sorted(f for f in os.listdir(root) if os.path.isfile(os.path.join(root, f)))
    except OSError:
        return None
    for f in files:
        if f.upper() in (key + ".SYS", key):
            return os.path.join(root, f)
    pre = [f for f in files if f.upper().startswith(key) and f.upper().endswith(".SYS")]
    if len(pre) == 1:
        return os.path.join(root, pre[0])
    return None


def load_image(path):
    """(payload, load address, transfer address, kind) of a boot file."""
    data = open(path, "rb").read()
    if len(data) >= 512 and data[510:512] == b"\xff\xff":
        # VMS native image: header size, activation offset, header blocks
        isd, iha = struct.unpack_from("<HH", data, 0)
        hbcnt = data[16]
        if isd + 8 <= 512 and iha + 4 <= 512:
            pagcnt, vpn = struct.unpack_from("<HH", data, isd + 2)
            xfer = struct.unpack_from("<I", data, iha)[0] & 0x7FFFFFFF
            body = data[hbcnt * 512:hbcnt * 512 + pagcnt * 512]
            return body, vpn * 512, xfer, "VMS image"
    return data, 0, 0, "raw"


def frame(dst, src, msg, trans):
    if trans == IEEE8023:
        f = dst + src + struct.pack(">H", len(msg) + 8) + SNAP_DL + msg
    else:
        f = dst + src + struct.pack(">H", MOP_DL) + struct.pack("<H", len(msg)) + msg
    return f + bytes(max(0, 60 - len(f)))


def parse(f):
    """(trans, dst, src, MOP DL message) or None."""
    if len(f) < 16:
        return None
    et = struct.unpack_from(">H", f, 12)[0]
    if et == MOP_DL:
        n = struct.unpack_from("<H", f, 14)[0]
        return ETHER, f[0:6], f[6:12], f[16:16 + n]
    if et <= 1500 and f[14:22] == SNAP_DL:
        return IEEE8023, f[0:6], f[6:12], f[22:14 + et]
    return None


class Load:
    def __init__(self, name, body, addr, xfer, bsz, trans, plt):
        self.name, self.body, self.base, self.xfer = name, body, addr, xfer
        self.bsz, self.trans, self.plt = bsz, trans, plt
        self.count = 0
        self.off = 0          # offset of the block numbered count
        self.done = False     # count is the final (transfer) message
        self.t0 = time.time()

    def msg(self, myaddr, host=b"VXB", clock=True):
        n = min(self.bsz, len(self.body) - self.off)
        if n > 0:
            return (bytes([C_MLD, self.count]) + struct.pack("<I", self.base + self.off)
                    + self.body[self.off:self.off + n])
        self.done = True
        if not self.plt:
            return (bytes([C_MLT, self.count])
                    + struct.pack("<II", self.base + self.off, self.xfer))
        t = time.localtime()
        clk = bytes([5, 10, t.tm_year // 100, t.tm_year % 100, t.tm_mon, t.tm_mday,
                     t.tm_hour, t.tm_min, t.tm_sec, 0, 0, 0]) if clock else b""
        return (bytes([C_PLT, self.count, 3, len(host)]) + host + bytes([4, 6]) + myaddr
                + clk + b"\0" + struct.pack("<I", self.xfer))

    def blk(self):
        return min(self.bsz, max(0, len(self.body) - self.off))


class MopServer:
    def __init__(self, root, myaddr, maps, logf=log, anon=None):
        # anon: the file for a request without a name (an InfoServer's
        # MOP$<address> service, given to every station).
        self.root, self.me, self.maps, self.log, self.anon = root, myaddr, maps, logf, anon
        self.host, self.clock = b"VXB", True    # Parameter Load: host name, time
        self.loads = {}

    def handle(self, f):
        """Frames to send in reply to one received frame."""
        p = parse(f)
        if p is None:
            return []
        trans, dst, src, m = p
        if src == self.me or not m:
            return []
        if m[0] == C_RPR:
            return self.rpr(trans, dst, src, m)
        if m[0] == C_RML and dst == self.me and len(m) >= 3:
            return self.rml(src, m[1], m[2])
        self.log("MOP", mac(src), "code", m[0], "ignored")
        return []

    def rpr(self, trans, dst, src, m):
        if len(m) < 5:
            return []
        dev, fmt, pgty, n = m[1], m[2], m[3], m[4]
        plt = n != 0xFF
        if n == 0xFF:
            n = 0
        swid = m[5:5 + n].decode("ascii", "replace")
        i = 5 + n
        proc = m[i] if i < len(m) else None
        i += 1
        bsz = 0
        while i + 3 <= len(m):
            t, ln = struct.unpack_from("<HB", m, i)
            if t == 0:
                break
            if i + 3 + ln > len(m):
                break
            if t == 401 and ln == 2:
                bsz = struct.unpack_from("<H", m, i + 3)[0]
            i += 3 + ln
        path = find_file(self.root, swid, self.maps) if swid else None
        if not swid:
            swid = mac(src).replace(":", "")
            anon = self.anon if client_ip(src) is not None else None
            for k in ("MOP$" + swid, swid, anon):
                path = path or (find_file(self.root, k, self.maps) if k else None)
        mc = bool(dst[0] & 1)
        self.log("MOP%s RPR from %s: %s, dev %d fmt %d pgtype %d proc %s bufsz %d -> %s"
                 % ("" if trans == ETHER else " 802.3", mac(src),
                    "multicast" if mc else "directed", dev, fmt, pgty, proc, bsz, swid),
                 os.path.basename(path) if path else "NOT FOUND")
        if path is None:
            return []
        if mc:
            return [frame(src, self.me, bytes([C_ASV]), trans)]
        if dst != self.me:
            return []
        body, addr, xfer, kind = load_image(path)
        if bsz == 0 or bsz >= MAX_DATA:
            bsz = MAX_DATA
        if bsz in (1030, 1422):
            bsz = 1000
        if trans == IEEE8023:
            bsz -= 8
        if bsz < 1:
            self.log("MOP RPR from %s: buffer size too small" % mac(src))
            return []
        ld = Load(os.path.basename(path), body, addr, xfer, bsz, trans, plt)
        self.loads[src] = ld
        self.log("MOP load %s (%s) %d bytes at 0x%x, transfer 0x%x, %d-byte blocks"
                 % (ld.name, kind, len(body), addr, xfer, bsz))
        return [frame(src, self.me, ld.msg(self.me, self.host, self.clock), trans)]

    def rml(self, src, num, err):
        ld = self.loads.get(src)
        if ld is None:
            self.log("MOP RML from", mac(src), "load", num, "with no load in progress")
            return []
        if err:
            self.log("MOP RML from", mac(src), "load", num, "error", err)
        if num == (ld.count + 1) & 0xFF:
            if ld.done:
                self.log("MOP load %s to %s complete, %.1f s"
                         % (ld.name, mac(src), time.time() - ld.t0))
                del self.loads[src]
                return []
            ld.off += ld.blk()
            ld.count = num
            if ld.count % 64 == 0:
                self.log("MOP %s: %d/%d bytes" % (ld.name, ld.off, len(ld.body)))
        elif num != ld.count:
            self.log("MOP RML from", mac(src), "load", num, "expected", ld.count)
            return []
        return [frame(src, self.me, ld.msg(self.me, self.host, self.clock), ld.trans)]


def client_ip(mac_bytes):
    """The address for a terminal, or None if it is not ours to answer."""
    return CLI if TERMS is None else TERMS.get(bytes(mac_bytes))


def bootp_reply(req, root, maps, default):
    """(reply, log text) for a BOOTP request.  Every request is answered,
    so a client that only wants its address gets one; the file field
    names the boot file when one is found."""
    if len(req) < 240 or req[0] != 1:
        return None, None
    cli = client_ip(req[28:34])
    if cli is None:
        return None, None
    want = req[108:236].split(b"\0")[0].decode("ascii", "replace")
    path = find_file(root, want or default, maps)
    fname = os.path.basename(path).encode() if path else b""
    if len(fname) > 127:
        fname = b""                 # does not fit the 128-byte field
    r = bytearray(300)
    r[0], r[1], r[2] = 2, 1, 6
    r[4:8] = req[4:8]
    r[16:20] = socket.inet_aton(cli)
    r[20:24] = socket.inet_aton(SRV)
    r[28:44] = req[28:44]
    r[108:108 + len(fname)] = fname
    r[236:240] = b"\x63\x82\x53\x63"
    opt = b"\x01\x04" + socket.inet_aton(MASK) + b"\xff"
    r[240:240 + len(opt)] = opt
    what = "%s, file %s -> %s" % (cli, want or "(none)", fname.decode() or "none")
    return bytes(r), what


def rarp_reply(f, me):
    """Ethernet frame answering a RARP request with the target's address, or None."""
    if len(f) < 42 or struct.unpack_from(">H", f, 12)[0] != RARP:
        return None
    htype, ptype, hl, pl, op = struct.unpack_from(">HHBBH", f, 14)
    if (htype, ptype, hl, pl, op) != (1, 0x0800, 6, 4, 3) or f[6:12] == me:
        return None
    tha = f[32:38]
    cli = client_ip(tha)
    if cli is None:
        return None
    arp = (struct.pack(">HHBBH", 1, 0x0800, 6, 4, 4) + me + socket.inet_aton(SRV)
           + tha + socket.inet_aton(cli))
    r = f[6:12] + me + struct.pack(">H", RARP) + arp
    return r + bytes(60 - len(r))


def last_parse(f):
    """Fields of a LASTport frame as a dict, or None.  Circuit header
    (16 bytes, little-endian): length, type, flags, destination circuit,
    source node, rates.  Advertisement and Solicit messages follow with
    versions, flags, node name, sequence, service class, rating,
    incarnation, service name, descriptor (LASTport spec, chapter 6)."""
    if len(f) < 30 or struct.unpack_from(">H", f, 12)[0] != LAST:
        return None
    m = f[14:]
    ln, typ, flg = struct.unpack_from("<HBB", m, 0)
    d = {"len": ln, "type": typ, "name": LAST_MSG.get(typ, "type %d" % typ),
         "flags": flg, "src": m[6:12]}
    b = m[16:]
    if typ in (5, 6, 7) and len(b) >= 33:
        d["version"] = b[0]
        d["xflags"] = b[4]
        d["node"] = b[6:6 + min(b[5], 16)].decode("ascii", "replace")
        d["class"], = struct.unpack_from("<H", b, 26)
        n = b[32]
        d["service"] = b[33:33 + n].decode("ascii", "replace")
        if len(b) >= 35 + n:
            dl, = struct.unpack_from("<H", b, 33 + n)
            d["descriptor"] = b[35 + n:35 + n + dl]
    return d


def last_text(d):
    t = "LAST %s from %s len %d" % (d["name"], mac(d["src"]), d["len"])
    if "service" in d:
        t += ": node %r class %d service %r" % (d["node"], d["class"], d["service"])
        if d.get("descriptor"):
            t += " descriptor " + d["descriptor"][:32].hex()
    return t


def udp(iface, port, bcast=False):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.setsockopt(socket.SOL_SOCKET, SO_BINDTODEVICE, iface.encode() + b"\0")
    if bcast:
        s.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
    s.bind(("0.0.0.0" if bcast else SRV, port))
    return s


def within(root, p):
    """True when the directory of p, symbolic links resolved, lies under
    root (a linked file is served, a linked directory is not followed out)."""
    r = os.path.realpath(root)
    return os.path.commonpath([r, os.path.realpath(os.path.dirname(p))]) == r


def tftp_path(root, name, maps):
    """File for a TFTP name: the relative path under root (without a
    leading "/" or "tftpboot/").  Otherwise find_file on the last component,
    but for a name with directories only when that component is a boot
    image name (no extension, or .SYS), so a missing font directory file is
    not answered from root."""
    rel = name.replace("\\", "/").lstrip("/")
    if rel.lower().startswith("tftpboot/"):
        rel = rel[9:]
    parts = [x for x in rel.split("/") if x not in ("", ".")]
    if parts and ".." not in parts:
        p = os.path.join(root, *parts)
        if os.path.isfile(p) and within(root, p):
            return p
    last = name.replace("\\", "/").rsplit("/", 1)
    if len(last) > 1:
        ext = os.path.splitext(last[1])[1]
        if ext and ext.upper() != ".SYS":
            return None
    return find_file(root, name, maps)


def netascii(data):
    return data.replace(b"\r", b"\r\0").replace(b"\n", b"\r\n")


def tftp_send(s, root, maps, peer, fname, mode="octet", logf=log, wait=1.0):
    """Send one file to peer from socket s (one block in flight)."""
    path = tftp_path(root, fname, maps)
    if path is None:
        s.sendto(struct.pack("!HH", 5, 1) + b"file not found\0", peer)
        logf("TFTP", peer[0], fname, "not found")
        return False
    with open(path, "rb") as fh:
        data = fh.read()
    if mode.lower() == "netascii":
        data = netascii(data)
    nblk = len(data) // 512 + 1
    logf("TFTP", peer[0], fname, "->", os.path.relpath(path, root), len(data), "bytes", mode)
    blk = 1
    while blk <= nblk:
        pkt = struct.pack("!HH", 3, blk & 0xFFFF) + data[(blk - 1) * 512:blk * 512]
        for _ in range(8):
            s.sendto(pkt, peer)
            got = False
            end = time.time() + wait
            while time.time() < end:
                rd, _, _ = select.select([s], [], [], max(0, end - time.time()))
                if not rd:
                    break
                m, src = s.recvfrom(600)
                if src != peer or len(m) < 4:
                    continue
                op, n = struct.unpack("!HH", m[:4])
                if op == 4 and n == (blk & 0xFFFF):
                    got = True
                    break
                if op == 5:
                    logf("TFTP error from client:", m[4:].split(b"\0")[0])
                    return False
            if got:
                break
        else:
            logf("TFTP", fname, "gave up at block", blk)
            return False
        blk += 1
    logf("TFTP", fname, "done")
    return True


def tftp_reject(m):
    """TFTP error for a write request (not supported), or None."""
    if len(m) >= 2 and struct.unpack("!H", m[:2])[0] == 2:
        return struct.pack("!HH", 5, 2) + b"write not supported\0"
    return None


def tftp_rrq(m):
    """(file name, mode) of a TFTP read request, or None."""
    if len(m) < 4 or struct.unpack("!H", m[:2])[0] != 1:
        return None
    f = m[2:].split(b"\0")
    return f[0].decode(errors="replace"), (f[1].decode(errors="replace") if len(f) > 1 else "octet")


class TftpServer:
    """One thread per transfer; a repeated request from a peer whose
    transfer is running is ignored."""
    def __init__(self, iface, root, maps):
        self.iface, self.root, self.maps = iface, root, maps
        self.busy = set()
        self.lock = threading.Lock()

    def request(self, m, peer):
        rq = tftp_rrq(m)
        if rq is None:
            return
        with self.lock:
            if peer in self.busy:
                return
            self.busy.add(peer)
        threading.Thread(target=self.run, args=(peer,) + rq, daemon=True).start()

    def run(self, peer, fname, mode):
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
                s.setsockopt(socket.SOL_SOCKET, SO_BINDTODEVICE, self.iface.encode() + b"\0")
                s.bind((SRV, 0))
                tftp_send(s, self.root, self.maps, peer, fname, mode)
        except Exception as e:
            log("TFTP", peer[0], fname, "failed: %r" % e)
        finally:
            with self.lock:
                self.busy.discard(peer)


def read_mac(iface):
    """Hardware address of iface; OSError when it does not exist."""
    with open("/sys/class/net/%s/address" % iface) as f:
        return bytes.fromhex(f.read().strip().replace(":", ""))


def iface_mac(iface):
    """Hardware address of iface, or exit when it does not exist."""
    try:
        return read_mac(iface)
    except OSError:
        sys.exit(iface + " does not exist")


def iface_exists(iface):
    return os.path.isdir("/sys/class/net/" + iface)


def raw_socket(iface, mr=1):
    """Raw socket for all Ethernet types on iface; mr is the packet
    membership type (1 promiscuous, 2 all multicast)."""
    subprocess.call(["ip", "link", "set", iface, "up"])
    raw = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.htons(0x0003))
    try:
        raw.bind((iface, 0))
        mreq = struct.pack("iHH8s", socket.if_nametoindex(iface), mr, 0, b"")
        raw.setsockopt(263, 1, mreq)  # SOL_PACKET, PACKET_ADD_MEMBERSHIP
    except OSError:
        raw.close()
        raise
    return raw


class IpServices:
    """BOOTP, RARP and TFTP on iface with SRV added as its address."""
    def __init__(self, iface, root, maps, bootfile, me):
        self.iface, self.root, self.maps, self.bootfile, self.me = iface, root, maps, bootfile, me
        if ADD_SRV:
            subprocess.call(["ip", "addr", "add", SRV + "/24", "dev", iface])
        self.socks = []
        try:
            self.bs = udp(iface, 67, bcast=True)
            self.socks.append(self.bs)
            self.ts = udp(iface, 69)
            self.socks.append(self.ts)
        except OSError:
            self.close()
            raise
        self.tftp = TftpServer(iface, root, maps)

    def rarp(self, f, send):
        r = rarp_reply(f, self.me)
        if r:
            send(r)
            log("RARP", mac(f[32:38]), "->", client_ip(f[32:38]))

    def handle(self, rd):
        try:
            if self.bs in rd:
                m, _ = self.bs.recvfrom(1500)
                r, what = bootp_reply(m, self.root, self.maps, self.bootfile)
                if what:
                    log("BOOTP", mac(m[28:34]), what)
                if r:
                    self.bs.sendto(r, ("255.255.255.255", 68))
            if self.ts in rd:
                m, peer = self.ts.recvfrom(600)
                err = tftp_reject(m)
                if err:
                    self.ts.sendto(err, peer)
                    log("TFTP", peer[0], "write request refused")
                else:
                    self.tftp.request(m, peer)
        except Exception as e:
            log("BOOTP/TFTP: %r" % e)

    def close(self):
        for s in self.socks:
            s.close()
        if ADD_SRV:
            subprocess.call(["ip", "addr", "del", SRV + "/24", "dev", self.iface])


class Link:
    """Raw socket, address and IP services (ip: root, maps, bootfile) on
    iface, all opened again when the interface goes away and returns."""
    def __init__(self, iface, ip=None, mr=1, logf=log):
        self.iface, self.ip_args, self.mr, self.log = iface, ip, mr, logf
        self.raw = self.ip = self.me = None
        self.open()

    def open(self):
        said = False
        while True:
            try:
                if iface_exists(self.iface):
                    raw = raw_socket(self.iface, self.mr)
                    try:
                        self.me = read_mac(self.iface)
                        if self.ip_args is not None:
                            self.ip = IpServices(self.iface, *self.ip_args, self.me)
                    except OSError:
                        raw.close()
                        raise
                    self.raw = raw
                    return
                if not said:
                    self.log("waiting for " + self.iface)
            except OSError as e:
                if not said:
                    self.log("%s: %s; waiting" % (self.iface, e))
            said = True
            time.sleep(1)

    def socks(self):
        return [self.raw] + (self.ip.socks if self.ip else [])

    def close(self):
        if self.raw is not None:
            self.raw.close()
            self.raw = None
        if self.ip is not None:
            self.ip.close()
            self.ip = None

    def reopen(self, err):
        self.log("%s: %s; reopening" % (self.iface, err))
        self.close()
        time.sleep(1)
        self.open()

    def recv(self):
        """A received frame, or None (also after reopening)."""
        try:
            f, addr = self.raw.recvfrom(2048)
        except OSError as e:
            self.reopen(e)
            return None
        if addr[2] == PACKET_OUTGOING or len(f) < 14:
            return None
        return f

    def send(self, f):
        try:
            self.raw.send(f)
        except OSError as e:
            self.log("send: %s" % e)


def set_lan(server, terminals):
    """Serve terminals on a LAN: the host keeps its address server; BOOTP
    and RARP answer only the terminals, given as "MAC=address"."""
    global SRV, TERMS, ADD_SRV
    SRV, TERMS, ADD_SRV = server, {}, False
    for t in terminals:
        m, _, ip = t.partition("=")
        socket.inet_aton(ip)
        TERMS[bytes.fromhex(m.replace(":", "").replace("-", ""))] = ip


def lan_args(ap):
    ap.add_argument("--lan", metavar="SERVER",
                    help="on a LAN: this host's address (kept as is)")
    ap.add_argument("--terminal", action="append", default=[], metavar="MAC=ADDRESS",
                    help="with --lan, a terminal to answer by BOOTP and RARP (repeat for more)")


def lan_check(ap, a):
    if a.terminal and not a.lan:
        ap.error("--terminal needs --lan")
    if a.lan:
        try:
            set_lan(a.lan, a.terminal)
        except (ValueError, OSError):
            ap.error("--terminal takes MAC=ADDRESS, e.g. 08002B050607=192.168.1.81")


def stop_on_signals():
    """SIGTERM and SIGHUP stop like Ctrl-C."""
    def stop(sig, _):
        raise KeyboardInterrupt
    for sig in (signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, stop)


def check_dir(path, what="--dir"):
    """Exit with a message unless path is a readable directory."""
    if not os.path.isdir(path):
        sys.exit("%s %s: no such directory" % (what, path))
    try:
        os.listdir(path)
    except OSError as e:
        sys.exit("%s %s: %s" % (what, path, e.strerror))


def main():
    ap = argparse.ArgumentParser(description="MOP, BOOTP/RARP and TFTP server for the VXT 2000")
    ap.add_argument("--dir", default=".", help="boot file directory")
    ap.add_argument("--if", dest="iface", default="tap0")
    ap.add_argument("--map", action="append", default=[], metavar="NAME=FILE",
                    help="serve FILE for requested NAME (e.g. VXTLDR1=VXTLDR021.SYS)")
    ap.add_argument("--bootfile", default="VXTLDR",
                    help="file for a BOOTP or MOP request that names none (a blank NVR)")
    ap.add_argument("--no-ip", action="store_true", help="MOP only")
    lan_args(ap)
    a = ap.parse_args()
    lan_check(ap, a)
    maps = parse_maps(a.map)
    check_dir(a.dir)
    stop_on_signals()
    link = Link(a.iface, None if a.no_ip else (a.dir, maps, a.bootfile))
    mop = MopServer(a.dir, link.me, maps, anon=a.bootfile)
    seen = set()
    log("serving", os.path.abspath(a.dir), "on", a.iface, mac(link.me),
        "" if a.no_ip else "(BOOTP/TFTP %s)" % SRV)
    try:
        while True:
            rd, _, _ = select.select(link.socks(), [], [])
            if link.raw in rd:
                f = link.recv()
                mop.me = link.me
                if f is None:
                    continue
                serve_frame(f, mop, link, seen)
            if link.ip:
                link.ip.handle(rd)
    except KeyboardInterrupt:
        pass
    finally:
        link.close()


def serve_frame(f, mop, link, seen):
    """Handle one received frame; an error is logged, not raised."""
    try:
        frame_in(f, mop, link, seen)
    except Exception as e:
        log("frame from %s: %r" % (mac(f[6:12]), e))


def frame_in(f, mop, link, seen):
    et = struct.unpack_from(">H", f, 12)[0]
    if parse(f) is not None:
        for r in mop.handle(f):
            link.send(r)
    elif et == RARP:
        if link.ip:
            link.ip.rarp(f, link.send)
    elif et == LAST:
        d = last_parse(f)
        key = (f[6:12], d["type"], d.get("service")) if d else None
        if d and key not in seen:
            seen.add(key)
            log(last_text(d))
            log("  frame", f[14:78].hex())
    elif et not in (0x0800, 0x0806) and (f[6:12], et) not in seen:
        seen.add((f[6:12], et))
        if et == MOP_RC and len(f) > 16 and f[16] == C_SID:
            log("MOP-RC System ID from", mac(f[6:12]))
        else:
            log("frame type 0x%04x (%s) from %s to %s, first seen"
                % (et, ETYPES.get(et, "?"), mac(f[6:12]), mac(f[0:6])))


def parse_maps(items):
    """{NAME: FILE} from NAME=FILE strings (NAME uppercased, .SYS dropped)."""
    maps = {}
    for m in items:
        k, _, v = m.partition("=")
        k = k.upper()
        maps[k[:-4] if k.endswith(".SYS") else k] = v
    return maps


if __name__ == "__main__":
    main()
