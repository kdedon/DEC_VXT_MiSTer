"""LASTport/Disk (LAD V3.1) messages and the virtual disk services.

Message layouts follow the LASTport/Disk Architecture Specification
EK-LASTD-AS-001, chapter 3.  All fields are little-endian.  Solicit and
connect messages start with an 8-byte version header (current, high and
low version/ECO, message type, one more byte whose use depends on the
type); data and parameter messages start with the message type.
"""
import json
import os
import random
import struct

BLOCK = 512

# Message types (Table 3-1 .. 3-20)
SOLICIT_REQ, SOLICIT_RSP = 8, 9
SUMMARY_REQ, SUMMARY_RSP = 14, 15
CONNECT_REQ, CONNECT_RSP = 10, 11
PARAM_REQ, PARAM_RSP = 12, 13
READ_REQ, WRITE_REQ, PURGE_REQ, UPDATE_REQ = 2, 3, 6, 16
READ_RSP, WRITE_RSP, PURGE_RSP, UPDATE_RSP = 4, 5, 7, 17
DATA_RSP_TYPE = {READ_REQ: READ_RSP, WRITE_REQ: WRITE_RSP,
                 PURGE_REQ: PURGE_RSP, UPDATE_REQ: UPDATE_RSP}

VERSION = (3, 1)          # LAD V3.1, the only format implemented
LOW = (2, 0)              # lowest version an InfoServer announces
NS_WILD = 0xFFFF
NS_GROUP = 7              # VXT work group files, VXT_G_<group>.XRM
NS_TERMINAL = 9           # VXT terminal files, VXT_T_<mac>_<group>.XRM (as the loader solicits)
NS_PAGEFILE = 10
TERMINAL_BLOCKS = 16      # size of a terminal file made for a terminal; it may grow it
GROUP_WRITE = b"Vxt.resource.write: 1"   # work group lets its terminals save settings
# A terminal file needs one record: the loader takes a file with no
# resources as missing.  The version is the loader's own default.
TERMINAL_RECORD = b"Vxt.resource.version: V1.2"

# Solicit response status
ST_OK, ST_MORE, ST_END, ST_NOSUCH = 1, 2, 3, -3
# Connect response / data response status
E_NOSUCH, E_WPROT, E_DENIED, E_REFC, E_DEVICE, E_VERSION, E_RANGE = -1, -2, -3, -4, -5, -6, -7
P_INVALID = -3            # parameter response: invalid parameter data

# Solicit modifier bits
SM_FREE, SM_PERM = 1, 2
# Connect modifier bits
CM_CREATE, CM_PRESERVE = 1, 2
# Connect request ACCESS_MODE_MASK bits (Table 3-9)
AM_READ, AM_SET_RREFC, AM_WRITE, AM_SET_WREFC = 0x1, 0x2, 0x4, 0x8
AM_BLOCK_SIZE, AM_DISK_SIZE, AM_DISCON, AM_PERM = 0x10, 0x20, 0x40, 0x800
# DISCON_POLICY bits
DP_TIMEOUT, DP_ZERO = 1, 2
# RSP_ACCESS_MODE bits (Table 3-12)
RA_READ, RA_WRITE, RA_TIMEOUT, RA_ZERO = 0x1, 0x2, 0x4, 0x8
RA_PASSW_READ, RA_PERM, RA_READ_BEHIND = 0x80, 0x400, 0x1000

# Parameter codes
SP_FREE_BLOCKS = 1                       # solicit request
SR_ACCESS, SR_FREE, SR_QUOTA = 1, 2, 3   # solicit response
CP_TIMEOUT = 1                           # connect request
CR_CYL, CR_SECT, CR_TRACKS, CR_TIMEOUT, CR_RATING, CR_FREE, CR_QUOTA = range(1, 8)
PQ_TIMEOUT, PQ_DISCON, PQ_DISK_SIZE = 1, 5, 9    # parameter request
# parameter response: 1 CONN_TIMEOUT .. 10 RSP_ACCESS_MODE (Table 3-18)
PR_TIMEOUT, PR_BLOCK_SIZE, PR_DISK_SIZE, PR_RATING, PR_BUCKET = 1, 2, 3, 4, 5
PR_MAX_RD, PR_MAX_WR, PR_CUR_RD, PR_CUR_WR, PR_ACCESS = 6, 7, 8, 9, 10

CACHE_BUCKET = 8 * BLOCK
PARAM_RSP_LEN = 100       # an InfoServer zero-pads its Parameter Response to this
MAX_READERS = 1000


class Bad(Exception):
    """A malformed message."""


class Reader:
    def __init__(self, b, off=0):
        self.b, self.o = bytes(b), off

    def take(self, n):
        if self.o + n > len(self.b):
            raise Bad("short message")
        v = self.b[self.o:self.o + n]
        self.o += n
        return v

    def u(self, fmt):
        n = struct.calcsize("<" + fmt)
        v = struct.unpack("<" + fmt, self.take(n))
        return v if len(v) > 1 else v[0]

    def counted(self):
        return self.take(self.u("B"))

    def params(self):
        """[(code, data)] up to the code-0 terminator or the end."""
        out = []
        while self.o < len(self.b):
            code = self.u("B")
            if code == 0:
                break
            out.append((code, self.counted()))
        return out


def counted(s):
    if isinstance(s, str):
        s = s.encode("latin-1")
    if len(s) > 255:
        raise ValueError("string too long")
    return bytes([len(s)]) + s


def params(items):
    out = b""
    for code, data in items:
        out += bytes([code]) + counted(data)
    return out + b"\0"


def u32(v):
    return struct.pack("<I", v)


def pdict(items):
    return {c: d for c, d in items}


def header(mtype, x=0, cur=VERSION, high=VERSION, low=LOW):
    return bytes([cur[0], cur[1], high[0], high[1], low[0], low[1], mtype, x])


def read_header(r):
    h = r.take(8)
    return {"cur": (h[0], h[1]), "high": (h[2], h[3]), "low": (h[4], h[5]),
            "type": h[6], "x": h[7]}


def text(b):
    return b.decode("latin-1")


# ---- encoders and decoders, one pair per message ------------------------

def enc_solicit_req(ns, sid, timer, service="", modifier=b"", server="",
                    device="", dtype="", parms=(), skip=0):
    return (header(SOLICIT_REQ, skip) + struct.pack("<HIH", ns, sid, timer)
            + counted(service) + counted(modifier) + counted(server)
            + counted(device) + counted(dtype) + params(parms))


def dec_solicit_req(b):
    r = Reader(b)
    d = read_header(r)
    d["skip"] = d.pop("x")
    d["ns"], d["sid"], d["timer"] = r.u("HIH")
    d["service"] = text(r.counted())
    d["modifier"] = r.counted()
    d["server"] = text(r.counted())
    d["device"] = text(r.counted())
    d["dtype"] = text(r.counted())
    d["params"] = r.params()
    return d


def enc_solicit_rsp(ns, status, inst_cnt, node, disk_size, sid, rating, instance,
                    server, max_rd=MAX_READERS, max_wr=0, cur_rd=0, cur_wr=0,
                    dclass=0, device="", dtype="", parms=(), cur=VERSION,
                    block=BLOCK, bucket=CACHE_BUCKET, x=0):
    # x, byte 7, is TAZIOR in Table 3-3; an InfoServer sends 2 for its
    # own services, 3 for client-created ones and 0 for free storage.
    return (header(SOLICIT_RSP, x, cur) + struct.pack("<HhBB", ns, status, inst_cnt, dclass)
            + node + struct.pack("<8IH", block, disk_size, bucket, max_rd, max_wr,
                                 cur_rd, cur_wr, sid, rating)
            + counted(instance) + counted(server) + counted(device) + counted(dtype)
            + params(parms))


def dec_solicit_rsp(b):
    r = Reader(b)
    d = read_header(r)
    d["ns"], d["status"], d["inst_cnt"], d["dclass"] = r.u("HhBB")
    d["node"] = r.take(6)
    (d["block"], d["disk_size"], d["bucket"], d["max_rd"], d["max_wr"], d["cur_rd"],
     d["cur_wr"], d["sid"], d["rating"]) = r.u("8IH")
    d["instance"] = text(r.counted())
    d["server"] = text(r.counted())
    d["device"] = text(r.counted())
    d["dtype"] = text(r.counted())
    d["params"] = r.params()
    return d


def enc_summary_req(ns, sid, timer, service="", server="", parms=(), skip=0):
    return (header(SUMMARY_REQ) + struct.pack("<HHIH", skip, ns, sid, timer)
            + counted(service) + counted(server) + params(parms))


def dec_summary_req(b):
    r = Reader(b)
    d = read_header(r)
    d["skip"], d["ns"], d["sid"], d["timer"] = r.u("HHIH")
    d["service"] = text(r.counted())
    d["server"] = text(r.counted())
    d["params"] = r.params()
    return d


def enc_summary_rsp(status, inst_cnt, sid, node, server, names, cur=VERSION):
    # VXTLDR reads SERVICE_CNT at 10, SERVICE_INST_CNT as a word at 12 and
    # the server name at 24.
    return (header(SUMMARY_RSP, 0, cur) + struct.pack("<hHHI", status, len(names), inst_cnt, sid)
            + node + counted(server) + b"".join(counted(n) for n in names) + b"\0")


def dec_summary_rsp(b):
    r = Reader(b)
    d = read_header(r)
    d["status"], cnt, d["inst_cnt"], d["sid"] = r.u("hHHI")
    d["node"] = r.take(6)
    d["server"] = text(r.counted())
    d["names"] = []
    while r.o < len(r.b):
        n = r.counted()
        if not n:
            break
        d["names"].append(text(n))
    if len(d["names"]) != cnt:
        raise Bad("service count")
    return d


def enc_connect_req(ns, instance, modifier=0, access=AM_READ, discon=0, rrefc=0, wrefc=0,
                    block=0, disk_size=0, password="", device="", dtype="", parms=()):
    return (header(CONNECT_REQ) + struct.pack("<HHHHIIII", ns, modifier, access, discon,
                                              rrefc, wrefc, block, disk_size)
            + counted(instance) + counted(password) + counted(device) + counted(dtype)
            + params(parms))


def dec_connect_req(b):
    r = Reader(b)
    d = read_header(r)
    del d["x"]
    (d["ns"], d["modifier"], d["access"], d["discon"], d["rrefc"], d["wrefc"],
     d["block"], d["disk_size"]) = r.u("HHHHIIII")
    d["instance"] = text(r.counted())
    d["password"] = text(r.counted())
    d["device"] = text(r.counted())
    d["dtype"] = text(r.counted())
    d["params"] = r.params()
    return d


def enc_connect_rsp(ns, status, disk_size, access, instance, server, device,
                    max_rd=MAX_READERS, max_wr=0, cur_rd=0, cur_wr=0, dclass=0, dtype="",
                    parms=(), cur=VERSION, block=BLOCK, bucket=CACHE_BUCKET):
    return (header(CONNECT_RSP, dclass, cur)
            + struct.pack("<Hh7IHH", ns, status, block, disk_size, bucket, max_rd, max_wr,
                          cur_rd, cur_wr, access, 0)
            + counted(instance) + counted(server) + counted(device) + counted(dtype)
            + params(parms))


def dec_connect_rsp(b):
    r = Reader(b)
    d = read_header(r)
    d["dclass"] = d.pop("x")
    (d["ns"], d["status"], d["block"], d["disk_size"], d["bucket"], d["max_rd"],
     d["max_wr"], d["cur_rd"], d["cur_wr"], d["access"], _) = r.u("Hh7IHH")
    d["instance"] = text(r.counted())
    d["server"] = text(r.counted())
    d["device"] = text(r.counted())
    d["dtype"] = text(r.counted())
    d["params"] = r.params()
    return d


def enc_param_req(parms):
    return bytes([PARAM_REQ, 0]) + params(parms)


def dec_param_req(b):
    r = Reader(b)
    t, _ = r.u("BB")
    return {"type": t, "params": r.params()}


def enc_param_rsp(status, parms):
    return struct.pack("<BBh", PARAM_RSP, 0, status) + params(parms)


def dec_param_rsp(b):
    r = Reader(b)
    t, _, st = r.u("BBh")
    return {"type": t, "status": st, "params": r.params()}


def enc_data_req(mtype, lbn, count, data=b"", flags=0):
    return struct.pack("<BBHII", mtype, flags, 0, lbn, count) + data


def dec_data_req(b):
    r = Reader(b)
    t, flags, _, lbn, count = r.u("BBHII")
    return {"type": t, "flags": flags, "lbn": lbn, "count": count, "data": r.b[r.o:]}


def enc_data_rsp(mtype, status, count, data=b"", flags=0):
    return struct.pack("<BBbIB", mtype, flags, status, count, 0) + data


def dec_data_rsp(b):
    # An InfoServer's Update and Purge Responses stop after 7 and 3 bytes.
    t, flags, st, count, _ = struct.unpack("<BBbIB", b[:8] + bytes(max(0, 8 - len(b))))
    return {"type": t, "flags": flags, "status": st, "count": count, "data": b[8:]}


def msg_type(b):
    """LAD message type: byte 6 for versioned messages, else byte 0."""
    if len(b) >= 7 and b[0] == VERSION[0] and b[6] in (SOLICIT_REQ, SOLICIT_RSP, SUMMARY_REQ,
                                                      SUMMARY_RSP, CONNECT_REQ, CONNECT_RSP):
        return b[6]
    return b[0] if b else None


# ---- name matching ------------------------------------------------------

def upcase(s):
    return "".join(chr(ord(c) - 32) if ("a" <= c <= "z" or 224 <= ord(c) <= 255) else c
                   for c in s)


def wild_match(pat, name):
    """Name String match: chr(1) matches any run, chr(2) one character.
    The VMS wildcards * and % match the same: the VXT software has names
    such as VXT_T_%%%%%%%%%%%%_.XRM."""
    pat, name = upcase(pat), upcase(name)
    memo = {}

    def m(i, j):
        if (i, j) in memo:
            return memo[i, j]
        if i == len(pat):
            r = j == len(name)
        elif pat[i] in "\x01*":
            r = m(i + 1, j) or (j < len(name) and m(i, j + 1))
        elif j < len(name) and (pat[i] in "\x02%" or pat[i] == name[j]):
            r = m(i + 1, j + 1)
        else:
            r = False
        memo[i, j] = r
        return r
    return m(0, 0)


def safe_name(name):
    return bool(name) and "/" not in name and "\0" not in name and name not in (".", "..")


# ---- services -----------------------------------------------------------

DEVICE, DEVICE_TYPE = "DK1:", "RZ24"     # what an InfoServer 150 reports


def is_var_records(data):
    """data is in VMS variable-length record layout (u16 length, text,
    pad to even), ending at a zero or 0xFFFF length or at the end."""
    o, n = 0, 0
    while o + 2 <= len(data):
        ln = struct.unpack_from("<H", data, o)[0]
        if ln in (0, 0xFFFF):
            break
        rec = data[o + 2:o + 2 + ln]
        if len(rec) != ln or any(c < 9 or c > 126 for c in rec):
            return False
        o += 2 + ln + (ln & 1)
        n += 1
    return n > 0


def var_records(data, name):
    """Text from the kit as VMS variable-length records, as the InfoServer
    stores it.  The kit copies lost their record lengths: resource files
    are split before each "Vxt.", VXT.PWD into 45-byte records."""
    if is_var_records(data):
        return data
    if b"\n" in data:
        recs = data.replace(b"\r", b"").split(b"\n")
    elif upcase(name) == "VXT.PWD" and len(data) % 45 == 0:
        recs = [data[i:i + 45] for i in range(0, len(data), 45)]
    else:
        recs = [b"Vxt." + r for r in data.split(b"Vxt.")[1:]] if data.startswith(b"Vxt.") \
            else [data]
    out = b""
    for r in recs:
        if r:
            out += struct.pack("<H", len(r)) + r + bytes(len(r) & 1)
    return out + bytes(-len(out) % BLOCK or 0)


def add_record(data, rec):
    """Variable-length record data with rec appended, padded to a block."""
    i = 0
    while i + 2 <= len(data):
        n = struct.unpack_from("<H", data, i)[0]
        if n == 0 or n == 0xFFFF:
            break
        i += 2 + n + (n & 1)
    out = data[:i] + struct.pack("<H", len(rec)) + rec + bytes(len(rec) & 1)
    return out + bytes(-len(out) % BLOCK)


def group_file(group=""):
    return "VXT_G_%s.XRM" % upcase(group)


def terminal_file(mac, group=""):
    return "VXT_T_%s_%s.XRM" % (mac.hex().upper(), upcase(group))


class Service:
    """A virtual disk: a plain file (block N = file bytes N*512..) or bytes."""

    def __init__(self, name, path, ns, writable=False, created=False, blocks=None,
                 timeout=None, zero=False, perm=True, data=None):
        self.name = upcase(name)
        self.path, self.ns, self.writable = path, ns, writable
        self.created, self.timeout, self.zero, self.perm = created, timeout, zero, perm
        self.data = data
        if blocks is None:
            size = len(data) if data is not None else os.path.getsize(path)
            blocks = max(1, (size + BLOCK - 1) // BLOCK)
        self.blocks = blocks
        self.sessions = set()
        self.deadline = None      # deletion time while unconnected
        self._fh = None

    def matches_ns(self, ns):
        return ns == NS_WILD or self.ns is None or self.ns == ns

    def fh(self):
        if self._fh is None:
            self._fh = open(self.path, "r+b" if self.writable else "rb")
        return self._fh

    def close(self):
        if self._fh:
            self._fh.close()
            self._fh = None

    def read(self, off, n):
        if self.data is not None:
            d = self.data[off:off + n]
        else:
            f = self.fh()
            f.seek(off)
            d = f.read(n)
        return d + bytes(n - len(d))

    def write(self, off, data, sync=False):
        f = self.fh()
        f.seek(off)
        f.write(data)
        f.flush()
        if sync:
            os.fsync(f.fileno())

    def resize(self, blocks):
        self.close()
        os.truncate(self.path, blocks * BLOCK)
        self.blocks = blocks

    def counts(self):
        return (sum(1 for s in self.sessions if s.read),
                sum(1 for s in self.sessions if s.write))

    def max_rd(self):
        return 1 if self.created else MAX_READERS

    def access_bits(self, sess=None):
        """RSP_ACCESS_MODE: the service's policy bits, plus the access
        granted to sess (a solicit response carries no R/W bits)."""
        a = RA_PERM | RA_READ_BEHIND | (0 if self.created else RA_PASSW_READ)
        if self.timeout is not None:
            a |= RA_TIMEOUT
        if self.zero:
            a |= RA_ZERO
        if sess is not None:
            a |= RA_READ | (RA_WRITE if sess.write else 0)
        return a


class Session:
    def __init__(self, svc, client, read, write, preserve):
        self.svc, self.client = svc, client
        self.read, self.write = read, write
        self.overlay = {} if preserve else None   # block -> 512 bytes until update

    def get(self, off, n):
        if not self.overlay:
            return self.svc.read(off, n)
        out = bytearray(self.svc.read(off, n))
        for i in range(off // BLOCK, (off + n + BLOCK - 1) // BLOCK):
            blk = self.overlay.get(i)
            if blk is not None:
                lo = max(off, i * BLOCK)
                hi = min(off + n, (i + 1) * BLOCK)
                out[lo - off:hi - off] = blk[lo - i * BLOCK:hi - i * BLOCK]
        return bytes(out)

    def put(self, off, data, sync):
        if self.overlay is None:
            self.svc.write(off, data, sync)
            return
        end = off + len(data)
        for i in range(off // BLOCK, (end + BLOCK - 1) // BLOCK):
            blk = bytearray(self.overlay.get(i) or self.svc.read(i * BLOCK, BLOCK))
            lo = max(off, i * BLOCK)
            hi = min(end, (i + 1) * BLOCK)
            blk[lo - i * BLOCK:hi - i * BLOCK] = data[lo - off:hi - off]
            self.overlay[i] = bytes(blk)

    def update(self):
        if self.overlay:
            for i in sorted(self.overlay):
                self.svc.write(i * BLOCK, self.overlay[i])
            os.fsync(self.svc.fh().fileno())
            self.overlay.clear()


def parse_service_line(line, base):
    """Service from 'NAME NAMESPACE ro|rw FILE' (NAMESPACE a number or *)."""
    parts = line.split(None, 3)
    if len(parts) != 4:
        raise ValueError("expected NAME NAMESPACE ro|rw FILE: %r" % line)
    name, ns, mode, path = parts
    if mode.lower() not in ("ro", "rw"):
        raise ValueError("mode must be ro or rw: %r" % line)
    path = os.path.join(base, os.path.expanduser(path))
    return Service(name, path, None if ns == "*" else int(ns, 0), mode.lower() == "rw")


def load_config(path):
    out = []
    base = os.path.dirname(os.path.abspath(path))
    with open(path) as f:
        for line in f:
            line = line.split("#", 1)[0].strip()
            if line:
                out.append(parse_service_line(line, base))
    return out


# V2.1 kit services and their name spaces, as an InfoServer with the kit
# installed offers them: 7 VXT_WORKGROUP, 8 VXT_SYSTEM.  Text files are
# served as variable-length records.
KIT = [
    ("VXT.SYS", 8, "VXT021KT10.SYS"), ("VXT021.SYS", 8, "VXT021KT10.SYS"),
    ("VXT021KT10.SYS", 8, "VXT021KT10.SYS"),
    ("VXTEX.SYS", 8, "VXTEX020A.SYS"), ("VXTEX020.SYS", 8, "VXTEX020A.SYS"),
    ("VXTEX020A.SYS", 8, "VXTEX020A.SYS"),
    ("VXT_V2_1.FNT", 8, "VXT_V2_1.FNT"),
    ("VXT.PWD", 8, "VXT.PWD", "text"),
    ("VXT_VER_.DAT", 8, "VXT_VER_021.DAT", "text"),
    ("VXT_VER_021.DAT", 8, "VXT_VER_021.DAT", "text"),
    ("VXT_G_.XRM", 7, "VXT_G_.XRM", "text"),
]


def kit_services(kit):
    files = {f.upper(): f for f in os.listdir(kit)}
    out = []
    for name, ns, fname, *kind in KIT:
        if fname in files:
            path = os.path.join(kit, files[fname])
            data = None
            if kind:
                with open(path, "rb") as f:
                    data = var_records(f.read(), fname)
            out.append(Service(name, path, ns, data=data))
    return out


class DiskServer:
    """LAD server side: solicit, connect, data and parameter requests.

    pagedir enables free storage: services created by clients are sparse
    files pagedir/<name space>/<name>, listed in pagedir/index.json."""

    def __init__(self, node, services, pagedir=None, rating=65535, quota=131072,
                 page_limit=None, page_timeout=60, logf=lambda *a: None, workgroup="",
                 open_group=False, auto_terminal=False, password_rw=True):
        self.node = node
        self.server = "LAD_" + node.hex().upper()
        self.services = list(services)
        self.pagedir, self.rating, self.quota = pagedir, rating, quota
        self.page_limit, self.page_timeout, self.log = page_limit, page_timeout, logf
        self.counter = random.randrange(0x10000)
        self.workgroup, self.auto_terminal = upcase(workgroup), auto_terminal
        if pagedir:
            os.makedirs(pagedir, exist_ok=True)
            self.setup_group(open_group)
            if password_rw:
                self.setup_password()

    def setup_group(self, open_group):
        """Serve the work group file writable from pagedir, so settings
        saved to it persist.  It is made on first use from the kit's
        Unregistered Terminals file; with open_group the group lets its
        terminals save settings and create their terminal files."""
        name = group_file(self.workgroup)
        old = self.find(name, NS_GROUP, exact=True)
        path = os.path.join(self.pagedir, str(NS_GROUP), name)
        if not os.path.isfile(path):
            if old is not None and not open_group:
                return                       # the kit's read-only group as it is
            base = old or self.find(group_file(), NS_GROUP, exact=True)
            data = base.read(0, base.blocks * BLOCK) if base else bytes(BLOCK)
            if open_group and GROUP_WRITE not in data:
                data = add_record(data, GROUP_WRITE)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as f:
                f.write(data)
        if old is not None:
            self.services.remove(old)
        self.services.append(Service(name, path, NS_GROUP, writable=True))

    def setup_password(self):
        """Serve VXT.PWD writable from pagedir: the VXT Manager password is
        checked by connecting it for writing.  The copy is the kit file as
        it is, which the VXT reads; a changed password persists."""
        old = self.find("VXT.PWD", 8, exact=True)
        path = os.path.join(self.pagedir, "8", "VXT.PWD")
        if not os.path.isfile(path):
            if old is None:
                return
            with open(old.path, "rb") as f:
                data = f.read()
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as f:
                f.write(data)
        if old is not None:
            self.services.remove(old)
        self.services.append(Service("VXT.PWD", path, 8, writable=True))

    def ensure_terminal(self, pattern, ns, mac):
        """Make the terminal file of the terminal mac, holding only
        TERMINAL_RECORD, when it solicits or connects a name that its file
        matches and it has none here."""
        if not (self.auto_terminal and self.pagedir and pattern and mac
                and len(mac) == 6 and ns in (NS_TERMINAL, NS_WILD)):
            return
        name = terminal_file(mac, self.workgroup)
        mine = "VXT_T_%s_" % mac.hex().upper()
        if not wild_match(pattern, name) or any(
                s.name.startswith(mine) for s in self.matching(pattern, NS_TERMINAL)):
            return
        if TERMINAL_BLOCKS > min(self.quota, self.free_blocks()):
            return
        nsdir = os.path.join(self.pagedir, str(NS_TERMINAL))
        path = os.path.join(nsdir, name)
        try:
            os.makedirs(nsdir, exist_ok=True)
            with open(path, "wb") as f:
                f.write(add_record(b"", TERMINAL_RECORD))
                f.truncate(TERMINAL_BLOCKS * BLOCK)
        except OSError as e:
            self.log("LAD cannot create terminal file %s: %s" % (name, e))
            return
        self.services.append(Service(name, path, NS_TERMINAL, True, True, TERMINAL_BLOCKS))
        self.save_index()
        self.log("LAD created terminal file %s ns %d" % (name, NS_TERMINAL))

    # -- created services --
    def index_path(self):
        return os.path.join(self.pagedir, "index.json")

    def restore(self, now):
        """Register created services left from an earlier run; those with a
        timeout policy get a fresh deadline."""
        if not self.pagedir or not os.path.isfile(self.index_path()):
            return
        with open(self.index_path()) as f:
            idx = json.load(f)
        for key, p in idx.items():
            ns, _, name = key.partition("/")
            path = os.path.join(self.pagedir, ns, name)
            if not os.path.isfile(path) or self.find(name, int(ns), exact=True):
                continue
            s = Service(name, path, int(ns), True, True, p["blocks"], p.get("timeout"),
                        p.get("zero", False), p.get("perm", True))
            if s.timeout is not None:
                s.deadline = now + s.timeout * 60
            if s.ns == NS_TERMINAL and s.name.startswith("VXT_T_") and s.read(0, 2) == b"\0\0":
                s.write(0, add_record(b"", TERMINAL_RECORD))   # made empty by an older version
                s.close()
            self.services.append(s)
            self.log("LAD kept created service %s (ns %s, %d blocks)" % (name, ns, s.blocks))

    def save_index(self):
        if not self.pagedir:
            return
        idx = {"%d/%s" % (s.ns, s.name): {"blocks": s.blocks, "timeout": s.timeout,
                                          "zero": s.zero, "perm": s.perm}
               for s in self.services if s.created}
        tmp = self.index_path() + ".tmp"
        try:
            with open(tmp, "w") as f:
                json.dump(idx, f, indent=1)
            os.replace(tmp, self.index_path())
        except OSError as e:
            self.log("LAD cannot save %s: %s" % (self.index_path(), e))

    def used_blocks(self):
        return sum(s.blocks for s in self.services if s.created)

    def free_blocks(self):
        if not self.pagedir:
            return 0
        st = os.statvfs(self.pagedir)
        free = st.f_bavail * st.f_frsize // BLOCK
        if self.page_limit is not None:
            free = min(free, max(0, self.page_limit - self.used_blocks()))
        return free

    def storage_params(self, free_code, quota_code):
        free = self.free_blocks()
        return [(free_code, u32(free)), (quota_code, u32(min(self.quota, free)))]

    def delete(self, s, why):
        s.close()
        try:
            os.unlink(s.path)
        except OSError:
            pass
        self.services.remove(s)
        self.save_index()
        self.log("LAD deleted %s (%s)" % (s.name, why))

    def tick(self, now):
        for s in list(self.services):
            if s.created and not s.sessions and s.deadline is not None and now >= s.deadline:
                self.delete(s, "timeout")

    # -- lookup --
    def find(self, name, ns, exact=False):
        name = upcase(name)
        for s in self.services:
            if s.name == name and (s.ns == ns if exact else s.matches_ns(ns)):
                return s
        return None

    def matching(self, pattern, ns):
        return [s for s in self.services
                if s.matches_ns(ns) and (not pattern or wild_match(pattern, s.name))]

    def rating_of(self, s):
        return 0 if s.created else self.rating

    # -- solicitation --
    def solicit(self, desc, directed, client=None):
        """LAD response messages for one Solicit or Solicit Summary Request
        from the station client (its Ethernet address)."""
        t = msg_type(desc)
        if t == SOLICIT_REQ:
            return self.solicit_req(dec_solicit_req(desc), directed, client)
        if t == SUMMARY_REQ:
            return self.summary_req(dec_summary_req(desc), directed)
        return []

    def version_ok(self, d):
        return d["cur"][0] == VERSION[0] and d["cur"][1] >= 1

    def solicit_req(self, d, directed, client=None):
        if not self.version_ok(d):
            return []
        if d["server"] and upcase(d["server"]) != self.server:
            return []
        ns, sid = d["ns"], d["sid"]
        self.ensure_terminal(d["service"], ns, client)
        mod = d["modifier"][0] if d["modifier"] else 0
        if mod & SM_FREE:
            want = struct.unpack("<I", pdict(d["params"]).get(SP_FREE_BLOCKS, u32(0))[:4])[0]
            if not self.pagedir or self.free_blocks() <= want:
                return []
            return [enc_solicit_rsp(ns, ST_OK, 1, self.node, 0, sid, 0, "", self.server,
                                    max_rd=0, block=0, bucket=0,
                                    parms=self.storage_params(SR_FREE, SR_QUOTA))]
        svcs = self.matching(d["service"], ns)[d["skip"]:]
        if not svcs:
            return []             # an InfoServer never answers "no such service"
        out = []
        for i, s in enumerate(svcs[:64]):
            # VXTLDR keeps a reply only with status 1 (last) or 2 (more
            # follow); status 3 ends the list and its content is dropped.
            st = ST_OK if i == len(svcs) - 1 else ST_MORE
            rd, wr = s.counts()
            rns = ns if ns != NS_WILD else (s.ns or 0)
            out.append(enc_solicit_rsp(
                rns, st, d["skip"] + i + 1, self.node, s.blocks, sid, self.rating_of(s),
                s.name, self.server, max_rd=s.max_rd(), max_wr=1, cur_rd=rd, cur_wr=wr,
                device=DEVICE, dtype=DEVICE_TYPE, x=3 if s.created else 2,
                parms=[(SR_ACCESS, struct.pack("<H", s.access_bits()))]
                + self.storage_params(SR_FREE, SR_QUOTA)))
        return out

    def summary_req(self, d, directed):
        if not self.version_ok(d):
            return []
        if d["server"] and upcase(d["server"]) != self.server:
            return []
        names = [s.name for s in self.matching(d["service"], d["ns"])][d["skip"]:]
        if not names:
            return []
        out, chunk = [], []
        size = 0
        for n in names:
            if size + len(n) + 1 > 1200:
                out.append(chunk)
                chunk, size = [], 0
            chunk.append(n)
            size += len(n) + 1
        out.append(chunk)
        msgs, seen = [], d["skip"]
        for i, c in enumerate(out):
            seen += len(c)
            st = ST_MORE if i < len(out) - 1 else ST_OK
            msgs.append(enc_summary_rsp(st, seen & 0xFF, d["sid"], self.node, self.server, c))
        return msgs

    # -- connection --
    def reject(self, d, status, why):
        self.log("LAD connect %s rejected: %s" % (d.get("instance", "?"), why))
        return False, enc_connect_rsp(d.get("ns", 0), status, 0, 0, d.get("instance", ""),
                                      self.server, DEVICE, dtype=DEVICE_TYPE, max_rd=0,
                                      max_wr=0), None

    def connect(self, desc, client, now):
        """(accepted, LAD Connect Response, session)."""
        try:
            d = dec_connect_req(desc)
        except Bad:
            return False, b"", None
        if d["type"] != CONNECT_REQ or not self.version_ok(d):
            return self.reject(d, E_VERSION, "version %d.%d" % d["cur"])
        ns, name = d["ns"], d["instance"]
        create = d["modifier"] & CM_CREATE
        if name and not create:
            self.ensure_terminal(name, ns, client)
        s = self.find(name, ns) if name else None
        if s is None and create:
            s = self.create(d, now)
            if isinstance(s, str):
                return self.reject(d, E_DENIED, s)
        if s is None:
            return self.reject(d, E_NOSUCH, "no such service")
        want_w = bool(d["access"] & AM_WRITE)
        if want_w and not s.writable:
            return self.reject(d, E_WPROT, "read-only")
        # Passwords and reference counts are not checked: a terminal that
        # rebooted must reconnect to its own page file before the old
        # session times out.
        sess = Session(s, client, True, want_w, bool(d["modifier"] & CM_PRESERVE) and want_w)
        s.sessions.add(sess)
        s.deadline = None
        rd, wr = s.counts()
        self.log("LAD connect %s ns %d %s %d blocks" % (s.name, ns, "rw" if want_w else "ro",
                                                        s.blocks))
        # Disk geometry as an InfoServer reports it: 64 sectors, 2 tracks.
        parms = [(CR_CYL, struct.pack("<H", min(0xFFFF, s.blocks // 64 + 1))),
                 (CR_SECT, b"\x40"), (CR_TRACKS, b"\x02"),
                 (CR_TIMEOUT, u32(s.timeout or 0)),
                 (CR_RATING, struct.pack("<H", self.rating_of(s)))] \
            + self.storage_params(CR_FREE, CR_QUOTA)
        return True, enc_connect_rsp(ns, ST_OK, s.blocks, s.access_bits(sess), s.name,
                                     self.server, DEVICE, dtype=DEVICE_TYPE,
                                     max_rd=s.max_rd(), max_wr=1, cur_rd=rd, cur_wr=wr,
                                     parms=parms), sess

    def create(self, d, now):
        if not self.pagedir:
            return "no free storage configured"
        name = d["instance"]
        if not name:
            self.counter = (self.counter + 1) & 0xFFFF
            name = "VXT_%s_%04X" % (self.node.hex().upper(), self.counter)
        name = upcase(name)
        if not safe_name(name):
            return "bad name"
        acc = d["access"]
        blocks = d["disk_size"] if acc & AM_DISK_SIZE and d["disk_size"] else 1024
        if blocks > min(self.quota, self.free_blocks()):
            return "not enough free storage for %d blocks" % blocks
        timeout, zero = None, False
        if acc & AM_DISCON:
            if d["discon"] & DP_TIMEOUT:
                p = pdict(d["params"]).get(CP_TIMEOUT)
                # CONN_TIMEOUT in minutes (the connect request table says
                # seconds once and minutes once; the other tables say
                # minutes).  Without one, the InfoServer's 1 hour.
                timeout = struct.unpack("<I", p[:4])[0] if p and len(p) >= 4 else self.page_timeout
            zero = bool(d["discon"] & DP_ZERO)
        # Without ENABLE_DISCON_POLICY or PERM_FREE_STORAGE the service is
        # deleted on disconnect (Table D-1's default; an InfoServer does so).
        if not acc & (AM_DISCON | AM_PERM):
            timeout = 0
        nsdir = os.path.join(self.pagedir, str(d["ns"]))
        path = os.path.join(nsdir, name)
        try:
            os.makedirs(nsdir, exist_ok=True)
            with open(path, "wb") as f:
                f.truncate(blocks * BLOCK)
        except (OSError, ValueError) as e:
            if os.path.isfile(path):
                os.unlink(path)
            return "cannot create: %s" % (getattr(e, "strerror", None) or e)
        s = Service(name, path, d["ns"], True, True, blocks, timeout, zero,
                    bool(acc & AM_PERM) or timeout is None)
        self.services.append(s)
        self.save_index()
        self.log("LAD created %s ns %d, %d blocks, timeout %s min" % (name, d["ns"], blocks,
                                                                     timeout))
        return s

    def disconnect(self, sess, now):
        s = sess.svc
        s.sessions.discard(sess)
        if s.sessions or not s.created or s not in self.services:
            return
        if s.zero:
            s.close()
            try:
                os.truncate(s.path, 0)
                os.truncate(s.path, s.blocks * BLOCK)
            except OSError as e:
                self.log("LAD cannot zero %s: %s" % (s.name, e))
        if s.timeout == 0:
            self.delete(s, "disconnected")
        elif s.timeout is not None:
            s.deadline = now + s.timeout * 60

    # -- transactions --
    def request(self, sess, data):
        """LAD response for a Data or Parameter Request."""
        t = msg_type(data)
        if t == PARAM_REQ:
            return self.param(sess, dec_param_req(data))
        if t not in DATA_RSP_TYPE:
            raise Bad("LAD message type %s" % t)
        d = dec_data_req(data)
        try:
            return self.data(sess, t, d)
        except OSError as e:
            self.log("LAD %s: %s" % (sess.svc.name, e))
            return enc_data_rsp(DATA_RSP_TYPE[t], E_DEVICE, 0, flags=d["flags"])

    def data(self, sess, t, d):
        rt = DATA_RSP_TYPE[t]
        s = sess.svc
        if t in (READ_REQ, WRITE_REQ):
            off, n = d["lbn"] * BLOCK, d["count"]
            if t == WRITE_REQ:
                n = min(n, len(d["data"]))
            if off + n > s.blocks * BLOCK:
                # An InfoServer answers a read past the end as a Write Response.
                return enc_data_rsp(WRITE_RSP, E_RANGE, 0, flags=d["flags"])
            if t == READ_REQ:
                return enc_data_rsp(rt, ST_OK, n, sess.get(off, n), d["flags"])
            if not sess.write:
                return enc_data_rsp(rt, E_WPROT, 0, flags=d["flags"])
            sess.put(off, d["data"][:n], bool(d["flags"] & 1))
            return enc_data_rsp(rt, ST_OK, n, flags=d["flags"])
        # Update and Purge Responses as an InfoServer sends them: 7 and 3
        # bytes (no PAD; Purge without BYTE_COUNT).
        if t == UPDATE_REQ:
            sess.update()
            return enc_data_rsp(rt, ST_OK, 0, flags=d["flags"])[:7]
        return enc_data_rsp(rt, ST_OK, 0, flags=d["flags"])[:3]

    def param(self, sess, d):
        s = sess.svc
        p = pdict(d["params"])
        if PQ_DISK_SIZE in p:
            blocks = struct.unpack("<I", p[PQ_DISK_SIZE][:4])[0]
            grow = blocks - s.blocks
            if not s.created or not sess.write or blocks == 0 or blocks > self.quota \
                    or grow > self.free_blocks():
                self.log("LAD %s: size %d refused" % (s.name, blocks))
                return enc_param_rsp(P_INVALID, self.param_list(sess))
            try:
                s.resize(blocks)
            except OSError as e:
                self.log("LAD %s: resize: %s" % (s.name, e))
                return enc_param_rsp(P_INVALID, self.param_list(sess))
            self.save_index()
            self.log("LAD %s resized to %d blocks" % (s.name, blocks))
        if s.created and sess.write:
            if PQ_TIMEOUT in p:
                s.timeout = struct.unpack("<I", p[PQ_TIMEOUT][:4])[0]
            if PQ_DISCON in p:
                dp = struct.unpack("<H", p[PQ_DISCON][:2])[0]
                if not dp & DP_TIMEOUT:
                    s.timeout = None
                elif s.timeout is None:
                    s.timeout = self.page_timeout
                s.zero = bool(dp & DP_ZERO)
            self.save_index()
        rsp = enc_param_rsp(ST_OK, self.param_list(sess))
        return rsp + bytes(max(0, PARAM_RSP_LEN - len(rsp)))

    def param_list(self, sess):
        s = sess.svc
        rd, wr = s.counts()
        return [(PR_TIMEOUT, u32(s.timeout or 0)), (PR_BLOCK_SIZE, u32(BLOCK)),
                (PR_DISK_SIZE, u32(s.blocks)), (PR_RATING, struct.pack("<H", self.rating_of(s))),
                (PR_BUCKET, u32(CACHE_BUCKET)), (PR_MAX_RD, u32(s.max_rd())), (PR_MAX_WR, u32(1)),
                (PR_CUR_RD, u32(rd)), (PR_CUR_WR, u32(wr)),
                (PR_ACCESS, struct.pack("<H", s.access_bits(sess)))]
