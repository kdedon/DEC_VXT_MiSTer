"""LASTport V3.1 transport, server side.

Layouts follow the LASTport Architecture Specification EK-LASTP-AS-001,
chapter 6; all fields are little-endian.  On Ethernet the message follows
the type field 0x8041 directly.  Every message starts with the 16-byte
circuit header.

The server is a pure state machine: receive(frame, now) queues reply
frames, poll(now) returns the frames that are due and tick(now) runs the
timers, so tests can drive it with a simulated clock.
"""
import random
import struct

import lad

ETYPE = 0x8041
MCAST = bytes.fromhex("09002b040000")

RUN, START, STACK, STOP, LOOP, ADVERT, SOLICIT_REQ, SOLICIT_RSP = range(8)
MSG_NAMES = ["Run", "Start", "Stack", "Stop", "Loop", "Advertisement",
             "Solicit Request", "Solicit Response"]
F_CHECKSUM = 1

# Start/Stack flags
SF_INTRA_BURST, SF_FORCE_CHECKSUM = 1, 2
# Solicit flags
CLIENT_FLAG, SERVER_FLAG, PURGE_ALL_PATHS = 1, 2, 4
CLASS_DISK = 1

# Run subtypes
DATA_REQ, DATA_RSP, CONNECT_REQ, CONNECT_RSP, _RES, RESYNC_RSP, DISC_REQ, DISC_RSP = range(8)
RUN_NAMES = ["Data Request", "Data Response", "Connect Request", "Connect Response",
             "Reserved", "Resync Response", "Disconnect Request", "Disconnect Response"]
# Disconnect reasons
DR_FORMAT, DR_LOCAL_ID, DR_REMOTE_ID, DR_HALT, DR_NO_PROGRESS = 1, 2, 3, 4, 5
DR_NO_RESOURCES, DR_REJECT = 8, 10
# Stop reasons
SR_TIMER, SR_USER, SR_PROTOCOL, SR_RESOURCES = 1, 2, 3, 4

# PRODUCT_TYPE_CODE an InfoServer 150 sends in its Stack (not in Table 6-5)
PRODUCT_INFOSERVER = 67
HDR = struct.Struct("<HBBH6sHH")          # circuit header, 16 bytes
START_B = struct.Struct("<HHHBBHHHHB16s")  # Start/Stack body, 33 bytes
SOL_B = struct.Struct("<BBBBBB16sIHHHB")   # Advertisement/Solicit fixed part, 33 bytes
RUN_H = struct.Struct("<BBHI")             # Run header, 8 bytes
DATA_REQ_B = struct.Struct("<BBBBBBH")
DATA_RSP_B = struct.Struct("<BBBBHH")
RESYNC_B = struct.Struct("<BBBb")
SEG_OVERHEAD = 40


class Bad(Exception):
    """A malformed message."""


def checksum(m):
    """32-bit sum of the little-endian longwords of m, zero padded (App. A)."""
    m = m + bytes(-len(m) % 4)
    return sum(struct.unpack("<%dI" % (len(m) // 4), m)) & 0xFFFFFFFF


def pack(mtype, node, body, dst_cir=0, flags=0, rate=0, last_rate=0, sb=False):
    """Circuit header + body; the checksum (MSG_FLAGS bit 0) follows the
    message at the next longword boundary and is not counted in
    MESSAGE_LEN."""
    ln = HDR.size + len(body)
    m = HDR.pack(ln, mtype, flags, dst_cir, node, (0x8000 if sb else 0) | (rate & 0x7FFF),
                 last_rate) + body
    if flags & F_CHECKSUM:
        m += bytes(-len(m) % 4)
        m += struct.pack("<I", checksum(m))
    return m


def unpack(m):
    """Header fields and body of one LAST message, checksum verified."""
    if len(m) < HDR.size:
        raise Bad("short header")
    ln, t, fl, dst, node, rate, last = HDR.unpack_from(m)
    if ln < HDR.size or ln > len(m):
        raise Bad("bad MESSAGE_LEN %d" % ln)
    if fl & F_CHECKSUM:
        at = ln + (-ln % 4)
        if at + 4 > len(m) or struct.unpack_from("<I", m, at)[0] != checksum(m[:ln]):
            raise Bad("checksum")
    return {"type": t, "flags": fl, "dst_cir": dst, "node": node, "sb": bool(rate & 0x8000),
            "rate": rate & 0x7FFF, "last_rate": last, "body": m[HDR.size:ln]}


def name16(s):
    b = s.encode("latin-1")[:16]
    return len(b), b + bytes(16 - len(b))


# ---- bodies -------------------------------------------------------------

def enc_start(src_cir, dgram, ver, eco, max_sim, product, progress, incarnation, name, flags=0):
    n, nb = name16(name)
    return START_B.pack(src_cir, flags, dgram, ver, eco, max_sim, product, progress,
                        incarnation, n, nb)


def dec_start(b):
    if len(b) < START_B.size:
        raise Bad("short Start")
    (src, fl, dg, ver, eco, ms, prod, prog, inc, n, nb) = START_B.unpack_from(b)
    return {"src_cir": src, "flags": fl, "dgram": dg, "ver": ver, "eco": eco, "max_sim": ms,
            "product": prod, "progress": prog, "incarnation": inc,
            "name": nb[:min(n, 16)].decode("latin-1")}


def enc_stop(reason, short=False):
    # An InfoServer sends the reason as one byte (MESSAGE_LEN 17).
    return bytes([reason]) if short else struct.pack("<H", reason)


def dec_stop(b):
    return {"reason": struct.unpack_from("<H", b)[0] if len(b) >= 2 else (b[0] if b else 0)}


def enc_solicit(name, seq, svc_class, rating, incarnation, service=b"", desc=b"",
                flags=CLIENT_FLAG | SERVER_FLAG, ver=(3, 1), low=3, high=3):
    n, nb = name16(name)
    if isinstance(service, str):
        service = service.encode("latin-1")
    return (SOL_B.pack(ver[0], ver[1], low, high, flags, n, nb, seq, svc_class, rating,
                       incarnation, len(service)) + service
            + struct.pack("<H", len(desc)) + desc)


def dec_solicit(b):
    if len(b) < SOL_B.size:
        raise Bad("short Solicit")
    cur, eco, low, high, fl, n, nb, seq, cls, rating, inc, sl = SOL_B.unpack_from(b)
    o = SOL_B.size
    svc = b[o:o + sl]
    o += sl
    if len(svc) != sl:
        raise Bad("short service name")
    desc = b""
    if o + 2 <= len(b):
        dl = struct.unpack_from("<H", b, o)[0]
        rest = b[o + 2:]
        # LAD App. C: a V3.1 receiver zeroes SERVICE_DESCRIPTOR_LEN before
        # use, so the descriptor is taken as the rest of the message when
        # the length is 0 or too long.
        desc = rest[:dl] if 0 < dl <= len(rest) else rest
    return {"ver": (cur, eco), "low": low, "high": high, "flags": fl,
            "name": nb[:min(n, 16)].decode("latin-1"), "seq": seq, "class": cls,
            "rating": rating, "incarnation": inc, "service": svc.decode("latin-1"),
            "desc": desc}


def enc_run(subtype, dst_asb, appref, body, mode=0):
    return RUN_H.pack(subtype, mode & 3, dst_asb, appref) + body


def dec_run(b):
    if len(b) < RUN_H.size:
        raise Bad("short Run header")
    st, fl, dst, ref = RUN_H.unpack_from(b)
    return {"subtype": st, "mode": fl & 3, "dst_asb": dst, "appref": ref, "body": b[RUN_H.size:]}


def _tail(b, o):
    """Counted-by-word data at o; the rest of b if the count is 0 or long."""
    if o + 2 > len(b):
        return b""
    n = struct.unpack_from("<H", b, o)[0]
    rest = b[o + 2:]
    return rest[:n] if 0 < n <= len(rest) else rest


def enc_connect_req(src_asb, svc_class, segsize, max_slots, service, data):
    s = service.encode("latin-1")
    return struct.pack("<HHHBB", src_asb, svc_class, segsize, max_slots, len(s)) + s \
        + struct.pack("<H", len(data)) + data


def dec_connect_req(b):
    if len(b) < 8:
        raise Bad("short Connect Request")
    src, cls, seg, slots, n = struct.unpack_from("<HHHBB", b)
    return {"src_asb": src, "class": cls, "segsize": seg, "max_slots": slots,
            "service": b[8:8 + n].decode("latin-1"), "data": _tail(b, 8 + n)}


def enc_connect_rsp(src_asb, segsize, max_slots, service, data):
    s = service.encode("latin-1")
    return struct.pack("<HHBB", src_asb, segsize, max_slots, len(s)) + s \
        + struct.pack("<H", len(data)) + data


def dec_connect_rsp(b):
    if len(b) < 6:
        raise Bad("short Connect Response")
    src, seg, slots, n = struct.unpack_from("<HHBB", b)
    return {"src_asb": src, "segsize": seg, "max_slots": slots,
            "service": b[6:6 + n].decode("latin-1"), "data": _tail(b, 6 + n)}


def enc_data_req(slot, seq, maxseg, curseg, data, cmd=3, trans=30):
    return DATA_REQ_B.pack(slot, seq, maxseg, curseg, cmd, trans, len(data)) + data


def dec_data_req(b):
    if len(b) < DATA_REQ_B.size:
        raise Bad("short Data Request")
    slot, seq, mx, cur, cmd, trans, n = DATA_REQ_B.unpack_from(b)
    data = b[DATA_REQ_B.size:DATA_REQ_B.size + n]
    if len(data) != n:
        raise Bad("short Data Request data")
    return {"slot": slot, "seq": seq, "maxseg": mx, "curseg": cur, "cmd": cmd,
            "trans": trans, "data": data}


def enc_data_rsp(slot, seq, maxseg, curseg, data):
    return DATA_RSP_B.pack(slot, seq, maxseg, curseg, 0, len(data)) + data


def dec_data_rsp(b):
    if len(b) < DATA_RSP_B.size:
        raise Bad("short Data Response")
    slot, seq, mx, cur, _, n = DATA_RSP_B.unpack_from(b)
    data = b[DATA_RSP_B.size:DATA_RSP_B.size + n]
    if len(data) != n:
        raise Bad("short Data Response data")
    return {"slot": slot, "seq": seq, "maxseg": mx, "curseg": cur, "data": data}


def enc_resync_rsp(slot, seq, timer, bitmap=b""):
    return RESYNC_B.pack(slot, seq, timer, len(bitmap)) + bitmap


def dec_resync_rsp(b):
    slot, seq, timer, n = RESYNC_B.unpack_from(b)
    return {"slot": slot, "seq": seq, "timer": timer, "bitmap": b[4:4 + max(0, n)]}


def enc_disc(reason, desc=None):
    """Disconnect Request: the reason.  Disconnect Response (desc given):
    reason, word count, descriptor; an InfoServer sends an empty count,
    and a rejected connect carries the LAD Connect Response (LAD 3.12)."""
    out = struct.pack("<H", reason)
    return out if desc is None else out + struct.pack("<H", len(desc)) + desc


def dec_disc(b):
    r = struct.unpack_from("<H", b)[0] if len(b) >= 2 else 0
    return {"reason": r, "desc": _tail(b, 2)}


def eth(dst, src, msg):
    f = dst + src + struct.pack(">H", ETYPE) + msg
    return f + bytes(max(0, 60 - len(f)))


def forward(seq, last):
    """Sequence number seq is in last+1 .. last+127 (mod 256)."""
    return 1 <= (seq - last) % 256 <= 127


# ---- server -------------------------------------------------------------

class Slot:
    def __init__(self, seq):
        self.seq, self.done, self.segs, self.maxseg = seq, False, {}, 0


class Asb:
    def __init__(self, local, remote, segsize, max_slots, service, session, rsp):
        self.local, self.remote = local, remote
        self.segsize, self.max_slots, self.service = segsize, max_slots, service
        self.session, self.rsp = session, rsp     # rsp: Connect Response body, for repeats
        self.slots = {}


class Circuit:
    def __init__(self, node, addr, local):
        self.node, self.addr, self.local = node, addr, local
        self.remote = 0
        self.state = "stack_sent"
        self.asbs = {}
        self.closed = {}          # local ASB id -> remote id, for repeated disconnects
        self.next_asb = 1
        self.rx = self.tx_free = 0.0
        self.rate = 0             # messages/s the client allows us (0 = no limit)
        self.last_rate = 0        # rate the client announced, echoed in LAST_RATE_VALUE
        self.checksum = self.intra_burst = False
        self.dgram, self.progress, self.max_sim, self.incarnation = 1500, 30, 64, None


class Server:
    def __init__(self, me, disk, name=None, rating=65535, dgram=1500, max_slots=16,
                 max_sim=64, gap=0.0, force_checksum=False, dally=0.25,
                 logf=lambda *a: None, rng=random.random):
        self.me, self.disk = me, disk
        self.name = name or disk.server
        self.rating, self.dgram, self.max_slots, self.max_sim = rating, dgram, max_slots, max_sim
        self.gap, self.force_checksum, self.dally = gap, force_checksum, dally
        self.log, self.rng = logf, rng
        self.incarnation = int(rng() * 0xFFFF) + 1 & 0xFFFF
        self.circuits = {}        # client node id -> Circuit
        self.cir_base = int(rng() * 0x7000) + 1   # circuit ids: lowest free from here
        self.out = []             # (due, sequence, frame)
        self.nsent = 0
        self.groups = [MCAST]

    # -- output --
    def send(self, due, frame):
        self.nsent += 1
        self.out.append((due, self.nsent, frame))

    def poll(self, now):
        due = sorted(x for x in self.out if x[0] <= now)
        self.out = [x for x in self.out if x[0] > now]
        return [f for _, _, f in due]

    def next_due(self):
        return min((x[0] for x in self.out), default=None)

    def cflags(self, c):
        return F_CHECKSUM if c is not None and c.checksum else 0

    def circ_msg(self, c, mtype, body, now, paced=False):
        m = pack(mtype, self.me, body, c.remote, self.cflags(c), last_rate=c.last_rate)
        due = now
        if paced:
            step = max(self.gap, 1.0 / c.rate if c.rate else 0.0)
            if c.intra_burst:
                step = max(step, 0.0002)
            due = max(now, c.tx_free)
            c.tx_free = due + step
        self.send(due, eth(c.addr, self.me, m))

    def advertise(self, now):
        body = enc_solicit(self.name, 0, 0, 0, self.incarnation)
        for g in self.groups:
            self.send(now, eth(g, self.me, pack(ADVERT, self.me, body)))

    # -- input --
    def receive(self, f, now):
        if len(f) < 14 + HDR.size or struct.unpack_from(">H", f, 12)[0] != ETYPE:
            return
        dst, src = f[0:6], f[6:12]
        if src == self.me or not (dst == self.me or dst in self.groups):
            return
        try:
            h = unpack(f[14:])
            self.dispatch(h, src, dst != self.me, now)
        except (Bad, lad.Bad, struct.error, OSError, ValueError) as e:
            self.log("LAST bad message from %s: %s" % (src.hex(), e))

    def dispatch(self, h, src, mcast, now):
        t, node = h["type"], h["node"]
        c = self.circuits.get(node)
        if c is not None:
            c.rx = now
            if h["sb"]:
                c.last_rate = h["rate"]
                c.rate = h["rate"]
        if t == START:
            self.start(h, src, now)
        elif t == RUN:
            self.run(h, c, src, now)
        elif t == STOP:
            if c is not None:
                self.log("LAST Stop from %s reason %d" % (node.hex(), dec_stop(h["body"])["reason"]))
                self.drop(c, now)
        elif t == SOLICIT_REQ:
            self.solicit(h, c, src, mcast, now)
        elif t in (ADVERT, SOLICIT_RSP, STACK):
            pass
        else:
            # Loop messages have no layout in the spec; ignored.
            self.log("LAST %s from %s ignored" % (MSG_NAMES[t] if t < 8 else t, node.hex()))

    def start(self, h, src, now):
        s = dec_start(h["body"])
        node = h["node"]
        c = self.circuits.get(node)
        if c is not None and c.incarnation != s["incarnation"]:
            self.log("LAST %s restarted, dropping its circuit" % node.hex())
            self.drop(c, now)
            c = None
        if c is None:
            used = {x.local for x in self.circuits.values()}
            local = self.cir_base
            while local in used:
                local += 1
            c = Circuit(node, src, local)
            self.circuits[node] = c
            self.log("LAST circuit from %s %r (product %d, datagram %d, progress %d s)"
                     % (node.hex(), s["name"], s["product"], s["dgram"], s["progress"]))
        c.addr, c.rx = src, now
        c.remote, c.incarnation = s["src_cir"], s["incarnation"]
        c.dgram = min(s["dgram"] or self.dgram, self.dgram)
        c.progress = s["progress"] or 30
        c.checksum = bool(s["flags"] & SF_FORCE_CHECKSUM) or self.force_checksum
        c.intra_burst = bool(s["flags"] & SF_INTRA_BURST)
        c.max_sim = min(s["max_sim"] or self.max_sim, self.max_sim)
        # The protocol version must match exactly (6.1.1): echo the client's.
        body = enc_start(c.local, c.dgram, s["ver"], s["eco"], c.max_sim,
                         PRODUCT_INFOSERVER, c.progress, self.incarnation, self.name,
                         SF_FORCE_CHECKSUM if self.force_checksum else 0)
        self.circ_msg(c, STACK, body, now)

    def stop(self, src, reason, now, c=None):
        self.send(now, eth(src, self.me, pack(STOP, self.me, enc_stop(reason, True),
                                              c.remote if c else 0, self.cflags(c))))

    def drop(self, c, now):
        for a in c.asbs.values():
            if a.session is not None:
                self.disk.disconnect(a.session, now)
        c.asbs.clear()
        self.circuits.pop(c.node, None)

    def solicit(self, h, c, src, mcast, now):
        s = dec_solicit(h["body"])
        if s["class"] == 0:
            # Keepalive / topology: a response is required (6.2).
            body = enc_solicit(self.name, s["seq"], 0, 0, self.incarnation, ver=s["ver"])
            self.send(now, eth(src, self.me, pack(SOLICIT_RSP, self.me, body,
                                                  c.remote if c else 0, self.cflags(c))))
            if s["flags"] & PURGE_ALL_PATHS:
                self.advertise(now)
            return
        if s["class"] != CLASS_DISK:
            return
        rsps = self.disk.solicit(s["desc"], not mcast, src)
        if not rsps:
            return
        timer = 0
        if s["desc"][6:7] in (bytes([lad.SOLICIT_REQ]), bytes([lad.SUMMARY_REQ])):
            off = 14 if s["desc"][6] == lad.SOLICIT_REQ else 16
            if len(s["desc"]) >= off + 2:
                timer = struct.unpack_from("<H", s["desc"], off)[0]
        # Servers dally a random time up to the client's RESPONSE_TIMER
        # (LAD 1.4.4); a short upper bound keeps boot fast and stays inside
        # that range.
        delay = self.rng() * min(timer, self.dally) if mcast else 0.0
        for d in rsps:
            body = enc_solicit(self.name, s["seq"], CLASS_DISK, 0, self.incarnation,
                               desc=d, ver=s["ver"])
            self.send(now + delay, eth(src, self.me, pack(SOLICIT_RSP, self.me, body,
                                                          c.remote if c else 0,
                                                          self.cflags(c))))

    def run(self, h, c, src, now):
        if c is None or h["dst_cir"] != c.local:
            # Run on a halted or unknown circuit: no answer, as from an
            # InfoServer; the client's transaction fails and it restarts.
            self.log("LAST Run from %s on unknown circuit %d" % (h["node"].hex(), h["dst_cir"]))
            return
        if c.state != "running":
            c.state = "running"
        r = dec_run(h["body"])
        st = r["subtype"]
        if st == CONNECT_REQ:
            self.connect(c, r, now)
        elif st == DATA_REQ:
            self.data(c, r, now)
        elif st == DISC_REQ:
            self.disconnect(c, r, now)
        else:
            self.log("LAST Run %s from %s ignored" % (RUN_NAMES[st] if st < 8 else st,
                                                      c.node.hex()))

    def run_msg(self, c, subtype, dst_asb, appref, body, now, paced=False):
        self.circ_msg(c, RUN, enc_run(subtype, dst_asb, appref, body), now, paced)

    def connect(self, c, r, now):
        q = dec_connect_req(r["body"])
        for a in c.asbs.values():
            if a.remote == q["src_asb"]:
                # Repeated Connect Request: same answer.
                self.run_msg(c, CONNECT_RSP, a.remote, r["appref"], a.rsp, now)
                return
        if q["class"] != CLASS_DISK or len(c.asbs) >= c.max_sim:
            self.run_msg(c, DISC_RSP, q["src_asb"], r["appref"], enc_disc(DR_REJECT, b""), now)
            return
        ok, lrsp, sess = self.disk.connect(q["data"], c.node, now)
        if not ok:
            self.run_msg(c, DISC_RSP, q["src_asb"], r["appref"], enc_disc(DR_REJECT, lrsp), now)
            return
        while c.next_asb in c.asbs:
            c.next_asb = c.next_asb % 0xFFFF + 1
        local = c.next_asb
        c.next_asb = c.next_asb % 0xFFFF + 1
        # SEGMENT_SIZE: the client's offer, at most the InfoServer's 1460
        # for a 1500-byte datagram (6.3.2.1's formula gives 1485, more
        # than a frame holds with the 32 header bytes).
        seg = min(q["segsize"] or 0xFFFF, c.dgram - SEG_OVERHEAD)
        slots = min(q["max_slots"] or 1, self.max_slots)
        body = enc_connect_rsp(local, seg, slots, q["service"], lrsp)
        c.asbs[local] = Asb(local, q["src_asb"], seg, slots, q["service"], sess, body)
        self.run_msg(c, CONNECT_RSP, q["src_asb"], r["appref"], body, now)

    def disconnect(self, c, r, now):
        reason = dec_disc(r["body"])["reason"]
        a = c.asbs.pop(r["dst_asb"], None)
        if a is not None:
            if a.session is not None:
                self.disk.disconnect(a.session, now)
            c.closed[a.local] = a.remote
            while len(c.closed) > 64:
                c.closed.pop(next(iter(c.closed)))
            remote = a.remote
        else:
            remote = c.closed.get(r["dst_asb"], 0)
        self.run_msg(c, DISC_RSP, remote, r["appref"], enc_disc(reason, b""), now)
        if a is not None and not c.asbs:
            # Last association gone: the circuit halts (4.3.3 action #),
            # as an InfoServer does right after the Disconnect Response.
            self.stop(c.addr, SR_USER, now, c)
            self.drop(c, now)

    def data(self, c, r, now):
        a = c.asbs.get(r["dst_asb"])
        if a is None:
            self.run_msg(c, DISC_RSP, c.closed.get(r["dst_asb"], 0), r["appref"],
                         enc_disc(DR_LOCAL_ID, b""), now)
            return
        q = dec_data_req(r["body"])
        if not q["slot"] or not q["maxseg"] or not 1 <= q["curseg"] <= q["maxseg"]:
            raise Bad("bad slot or segment numbers")
        sl = a.slots.get(q["slot"])
        if sl is None or (q["seq"] != sl.seq and forward(q["seq"], sl.seq)):
            sl = a.slots[q["slot"]] = Slot(q["seq"])
        elif q["seq"] != sl.seq or sl.done:
            return            # orphan or repeated segment of a finished transaction (2.3.2)
        sl.maxseg = q["maxseg"]
        sl.segs[q["curseg"]] = q["data"]
        if len(sl.segs) < sl.maxseg:
            return
        req = b"".join(sl.segs[i] for i in range(1, sl.maxseg + 1))
        sl.done, sl.segs = True, {}
        rsp = self.disk.request(a.session, req)
        n = max(1, -(-len(rsp) // a.segsize))
        if n > 255:
            raise Bad("response of %d bytes needs more than 255 segments" % len(rsp))
        for i in range(n):
            part = rsp[i * a.segsize:(i + 1) * a.segsize]
            self.run_msg(c, DATA_RSP, a.remote, r["appref"],
                         enc_data_rsp(q["slot"], q["seq"], n, i + 1, part), now, paced=True)

    # -- timers --
    def tick(self, now):
        for c in list(self.circuits.values()):
            # CircDownTimer: the spec gives no value; the client sends
            # something every PROGRESS_TIMER/3 s, so 3 * PROGRESS_TIMER of
            # silence leaves a live terminal its image association.
            if now - c.rx > 3 * c.progress:
                self.log("LAST circuit from %s timed out" % c.node.hex())
                self.drop(c, now)
        self.disk.tick(now)
