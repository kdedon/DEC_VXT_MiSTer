#!/usr/bin/env python3
"""Tests for the InfoServer emulator: frame layouts of every LAST and LAD
message against the specification offsets, a loopback boot with a fake
VXT playing VXTLDR021's sequence, and retransmit/timeout behaviour.
Uses synthetic kit files, or the real ones from VXT_FILES if set.
    python3 test_infoserver.py"""
import errno
import json
import os
import random
import shutil
import struct
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import infoserver  # noqa: E402
import lad  # noqa: E402
import last  # noqa: E402
import vxtboot as vb  # noqa: E402

SRV = bytes.fromhex("02000000aa01")
VXT = bytes.fromhex("08002b112233")
U16 = lambda b, o: struct.unpack_from("<H", b, o)[0]  # noqa: E731
U32 = lambda b, o: struct.unpack_from("<I", b, o)[0]  # noqa: E731


# ---- LAST layouts -------------------------------------------------------

class LastLayout(unittest.TestCase):
    def test_header(self):
        m = last.pack(last.START, VXT, b"xy", dst_cir=0x1234, rate=5, sb=True, last_rate=7)
        self.assertEqual(U16(m, 0), 18)                  # MESSAGE_LEN incl. header
        self.assertEqual(m[2], last.START)              # MSG_TYPE
        self.assertEqual(m[3], 0)                       # MSG_FLAGS
        self.assertEqual(U16(m, 4), 0x1234)             # DST_CIR_ID
        self.assertEqual(m[6:12], VXT)                  # SOURCE_NODE_ID
        self.assertEqual(U16(m, 12), 0x8005)            # SB | RATE_VALUE
        self.assertEqual(U16(m, 14), 7)                 # LAST_RATE_VALUE
        h = last.unpack(m)
        self.assertEqual((h["type"], h["dst_cir"], h["node"], h["sb"], h["rate"],
                          h["last_rate"], h["body"]), (1, 0x1234, VXT, True, 5, 7, b"xy"))

    def test_checksum(self):
        m = last.pack(last.STOP, VXT, b"\x02\x00\x07", flags=last.F_CHECKSUM)
        self.assertEqual(U16(m, 0), 19)
        self.assertEqual(len(m), 24)                    # rounded to 20, then 4-byte sum
        padded = m[:19] + b"\0"
        s = sum(struct.unpack("<5I", padded)) & 0xFFFFFFFF
        self.assertEqual(U32(m, 20), s)
        last.unpack(m)
        bad = bytearray(m)
        bad[17] ^= 1
        with self.assertRaises(last.Bad):
            last.unpack(bytes(bad))

    def test_start(self):
        b = last.enc_start(0x0102, 1500, 3, 1, 8, 23, 30, 0xBEEF, "VXT_112233", flags=3)
        self.assertEqual(len(b), 33)
        self.assertEqual((U16(b, 0), U16(b, 2), U16(b, 4), b[6], b[7], U16(b, 8), U16(b, 10),
                          U16(b, 12), U16(b, 14), b[16]),
                         (0x0102, 3, 1500, 3, 1, 8, 23, 30, 0xBEEF, 10))
        self.assertEqual(b[17:33], b"VXT_112233" + bytes(6))
        d = last.dec_start(b)
        self.assertEqual((d["src_cir"], d["dgram"], d["ver"], d["eco"], d["product"],
                          d["progress"], d["name"]), (0x0102, 1500, 3, 1, 23, 30, "VXT_112233"))

    def test_stop(self):
        self.assertEqual(last.enc_stop(3), b"\x03\x00")
        self.assertEqual(last.dec_stop(b"\x03\x00")["reason"], 3)

    def test_solicit(self):
        b = last.enc_solicit("LAD_X", 0x11223344, 1, 0x5566, 0x7788, "", b"DESC",
                             flags=last.SERVER_FLAG, ver=(3, 1))
        self.assertEqual((b[0], b[1], b[2], b[3], b[4], b[5]), (3, 1, 3, 3, 2, 5))
        self.assertEqual(b[6:22], b"LAD_X" + bytes(11))
        self.assertEqual((U32(b, 22), U16(b, 26), U16(b, 28), U16(b, 30), b[32]),
                         (0x11223344, 1, 0x5566, 0x7788, 0))
        self.assertEqual((U16(b, 33), b[35:]), (4, b"DESC"))
        self.assertEqual(len(b), 35 + 4)                # 35 fixed bytes (Table 6-8 note)
        d = last.dec_solicit(b)
        self.assertEqual((d["seq"], d["class"], d["desc"], d["name"]),
                         (0x11223344, 1, b"DESC", "LAD_X"))
        # vxtboot's logger reads the same offsets
        f = last.eth(VXT, SRV, last.pack(last.SOLICIT_RSP, SRV, b))
        p = vb.last_parse(f)
        self.assertEqual((p["node"], p["class"], p["descriptor"]), ("LAD_X", 1, b"DESC"))

    def test_solicit_zeroed_descriptor_len(self):
        b = last.enc_solicit("C", 1, 1, 0, 0, "", b"ABCDEF")
        b = b[:33] + b"\0\0" + b[35:]
        self.assertEqual(last.dec_solicit(b)["desc"], b"ABCDEF")

    def test_run_header(self):
        b = last.enc_run(last.DATA_REQ, 0x0A0B, 0xDEADBEEF, b"z", mode=0)
        self.assertEqual((b[0], b[1], U16(b, 2), U32(b, 4), b[8:]),
                         (0, 0, 0x0A0B, 0xDEADBEEF, b"z"))
        d = last.dec_run(b)
        self.assertEqual((d["subtype"], d["dst_asb"], d["appref"], d["body"]),
                         (0, 0x0A0B, 0xDEADBEEF, b"z"))

    def test_connect_req(self):
        b = last.enc_connect_req(7, 1, 1400, 4, "", b"LAD")
        self.assertEqual((U16(b, 0), U16(b, 2), U16(b, 4), b[6], b[7], U16(b, 8), b[10:]),
                         (7, 1, 1400, 4, 0, 3, b"LAD"))
        d = last.dec_connect_req(b)
        self.assertEqual((d["src_asb"], d["class"], d["segsize"], d["max_slots"], d["data"]),
                         (7, 1, 1400, 4, b"LAD"))

    def test_connect_rsp(self):
        b = last.enc_connect_rsp(9, 1400, 4, "S", b"LAD")
        self.assertEqual((U16(b, 0), U16(b, 2), b[4], b[5], b[6:7], U16(b, 7), b[9:]),
                         (9, 1400, 4, 1, b"S", 3, b"LAD"))
        d = last.dec_connect_rsp(b)
        self.assertEqual((d["src_asb"], d["segsize"], d["service"], d["data"]),
                         (9, 1400, "S", b"LAD"))

    def test_data_req(self):
        b = last.enc_data_req(2, 5, 3, 1, b"abc", cmd=3, trans=30)
        self.assertEqual(tuple(b[:6]) + (U16(b, 6), b[8:]), (2, 5, 3, 1, 3, 30, 3, b"abc"))
        self.assertEqual(last.dec_data_req(b)["data"], b"abc")

    def test_data_rsp(self):
        b = last.enc_data_rsp(2, 5, 3, 2, b"abcd")
        self.assertEqual(tuple(b[:4]) + (U16(b, 4), U16(b, 6), b[8:]),
                         (2, 5, 3, 2, 0, 4, b"abcd"))
        d = last.dec_data_rsp(b)
        self.assertEqual((d["slot"], d["seq"], d["maxseg"], d["curseg"]), (2, 5, 3, 2))

    def test_resync(self):
        b = last.enc_resync_rsp(1, 2, 100, b"\x0f")
        self.assertEqual(b, b"\x01\x02\x64\x01\x0f")
        self.assertEqual(last.dec_resync_rsp(b)["timer"], 100)

    def test_disconnect(self):
        self.assertEqual(last.enc_disc(4), b"\x04\x00")
        self.assertEqual(last.dec_disc(last.enc_disc(10, b"XY")), {"reason": 10, "desc": b"XY"})


# ---- LAD layouts --------------------------------------------------------

LDR_HDR = bytes([3, 1, 3, 1, 2, 0])      # what VXTLDR021 builds: cur 3.1, high 3.1, low 2.0


def loader_free_solicit(sid, server=b""):
    """Free-storage Solicit Request as VXTLDR021 builds it (0x8000BE4E)."""
    return (LDR_HDR + b"\x08\x00" + struct.pack("<HIH", 10, sid, 0 if server else 2)
            + b"\x00" + b"\x01\x01" + bytes([len(server)]) + server + b"\x00\x00"
            + b"\x01\x04" + struct.pack("<I", 100) + b"\x00")


def loader_connect(ns, name, rw=False, modifier=0, access_extra=0, discon=0, size=0,
                   parms=b""):
    """Connect Request as VXTLDR021 builds it (0x8000B699, 0x8000B807)."""
    acc = (0x5 if rw else 0x1) | access_extra
    return (LDR_HDR + b"\x0a\x00" + struct.pack("<HHHHIIII", ns, modifier, acc, discon,
                                                0, 0, 0, size)
            + bytes([len(name)]) + name + b"\x03VXT" + b"\x00\x00" + parms + b"\x00")


class LadLayout(unittest.TestCase):
    def test_solicit_req_loader_bytes(self):
        d = lad.dec_solicit_req(loader_free_solicit(0x01020304, b"LAD_X"))
        self.assertEqual((d["cur"], d["low"], d["type"], d["ns"], d["sid"], d["timer"],
                          d["service"], d["modifier"], d["server"], d["params"]),
                         ((3, 1), (2, 0), 8, 10, 0x01020304, 0, "", b"\x01", "LAD_X",
                          [(1, struct.pack("<I", 100))]))

    def test_solicit_req_enc(self):
        b = lad.enc_solicit_req(8, 0xA1B2C3D4, 2, "VXT.SYS", b"\x01", "SRV", "D", "T",
                                [(1, b"\x10\0\0\0")], skip=3)
        self.assertEqual(b[:8], bytes([3, 1, 3, 1, 2, 0, 8, 3]))
        self.assertEqual((U16(b, 8), U32(b, 10), U16(b, 14), b[16]), (8, 0xA1B2C3D4, 2, 7))
        self.assertEqual(b[17:24], b"VXT.SYS")
        self.assertEqual(b[24:], b"\x01\x01\x03SRV\x01D\x01T\x01\x04\x10\0\0\0\x00")
        d = lad.dec_solicit_req(b)
        self.assertEqual((d["skip"], d["service"], d["server"], d["device"], d["dtype"]),
                         (3, "VXT.SYS", "SRV", "D", "T"))

    def test_solicit_rsp(self):
        b = lad.enc_solicit_rsp(8, -3, 2, SRV, 9886, 0x55667788, 0x9999, "VXT.SYS", "LAD_X",
                                max_rd=1000, max_wr=1, cur_rd=2, cur_wr=3, dclass=5,
                                parms=[(1, b"\x03\x00")])
        self.assertEqual(b[:8], bytes([3, 1, 3, 1, 2, 0, 9, 0]))
        self.assertEqual((U16(b, 8), struct.unpack_from("<h", b, 10)[0], b[12], b[13]),
                         (8, -3, 2, 5))
        self.assertEqual(b[14:20], SRV)
        self.assertEqual([U32(b, o) for o in range(20, 52, 4)],
                         [512, 9886, lad.CACHE_BUCKET, 1000, 1, 2, 3, 0x55667788])
        self.assertEqual((U16(b, 52), b[54], b[55:62]), (0x9999, 7, b"VXT.SYS"))
        self.assertEqual(b[62:], b"\x05LAD_X\x00\x00\x01\x02\x03\x00\x00")
        d = lad.dec_solicit_rsp(b)
        self.assertEqual((d["status"], d["disk_size"], d["instance"], d["params"]),
                         (-3, 9886, "VXT.SYS", [(1, b"\x03\x00")]))

    def test_summary(self):
        b = lad.enc_summary_req(8, 7, 2, "VXT\x01", "SRV", skip=1)
        self.assertEqual((b[6], U16(b, 8), U16(b, 10), U32(b, 12), U16(b, 16), b[18]),
                         (14, 1, 8, 7, 2, 4))
        self.assertEqual(lad.dec_summary_req(b)["service"], "VXT\x01")
        r = lad.enc_summary_rsp(3, 2, 7, SRV, "LAD_X", ["A", "BC"])
        self.assertEqual((r[6], struct.unpack_from("<h", r, 8)[0], U16(r, 10), U16(r, 12),
                          U32(r, 14), r[18:24]), (15, 3, 2, 2, 7, SRV))
        self.assertEqual(r[24:], b"\x05LAD_X\x01A\x02BC\x00")
        self.assertEqual(lad.dec_summary_rsp(r)["names"], ["A", "BC"])

    def test_connect_req_loader_bytes(self):
        d = lad.dec_connect_req(loader_connect(8, b"VXT.SYS"))
        self.assertEqual((d["type"], d["ns"], d["modifier"], d["access"], d["instance"],
                          d["password"], d["params"]), (10, 8, 0, 1, "VXT.SYS", "VXT", []))
        b = lad.enc_connect_req(10, "P", lad.CM_CREATE, 0x65, 1, 0, 0, 0, 512, "VXT",
                                parms=[(1, b"\x3c\0\0\0")])
        self.assertEqual((b[6], U16(b, 8), U16(b, 10), U16(b, 12), U16(b, 14), U32(b, 28),
                          b[32:34]), (10, 10, 1, 0x65, 1, 512, b"\x01P"))
        self.assertEqual(b[34:], b"\x03VXT\x00\x00\x01\x04\x3c\0\0\0\x00")

    def test_connect_rsp(self):
        b = lad.enc_connect_rsp(8, 1, 9886, 0x401, "VXT.SYS", "LAD_X", "VD0", max_wr=1,
                                cur_rd=4, dclass=0, parms=[(4, b"\x3c\0\0\0")])
        # the offsets VXTLDR021 checks (0x8000B767..0x8000B7B7)
        self.assertEqual((b[0], b[6], b[7], U16(b, 8), struct.unpack_from("<h", b, 10)[0]),
                         (3, 11, 0, 8, 1))
        self.assertEqual([U32(b, o) for o in range(12, 40, 4)],
                         [512, 9886, lad.CACHE_BUCKET, 1000, 1, 4, 0])
        self.assertEqual((U16(b, 0x28), U16(b, 0x2A), b[0x2C], b[0x2D:0x34]),
                         (0x401, 0, 7, b"VXT.SYS"))
        self.assertEqual(b[0x34:], b"\x05LAD_X\x03VD0\x00\x04\x04\x3c\0\0\0\x00")
        d = lad.dec_connect_rsp(b)
        self.assertEqual((d["access"], d["device"], d["params"]), (0x401, "VD0",
                                                                   [(4, b"\x3c\0\0\0")]))

    def test_param(self):
        b = lad.enc_param_req([(9, struct.pack("<I", 1024))])
        self.assertEqual(b, b"\x0c\x00\x09\x04\x00\x04\x00\x00\x00")
        self.assertEqual(lad.dec_param_req(b)["params"], [(9, b"\x00\x04\x00\x00")])
        r = lad.enc_param_rsp(-3, [(3, struct.pack("<I", 7))])
        self.assertEqual(r, b"\x0d\x00\xfd\xff\x03\x04\x07\x00\x00\x00\x00")
        self.assertEqual(lad.dec_param_rsp(r)["status"], -3)

    def test_data(self):
        b = lad.enc_data_req(lad.WRITE_REQ, 0x01020304, 1024, b"D", flags=1)
        self.assertEqual(b, b"\x03\x01\x00\x00\x04\x03\x02\x01\x00\x04\x00\x00D")
        d = lad.dec_data_req(b)
        self.assertEqual((d["type"], d["flags"], d["lbn"], d["count"], d["data"]),
                         (3, 1, 0x01020304, 1024, b"D"))
        r = lad.enc_data_rsp(lad.READ_RSP, -7, 0x0A0B0C0D, b"XY")
        self.assertEqual(r, b"\x04\x00\xf9\x0d\x0c\x0b\x0a\x00XY")
        d = lad.dec_data_rsp(r)
        self.assertEqual((d["status"], d["count"], d["data"]), (-7, 0x0A0B0C0D, b"XY"))

    def test_wildcards(self):
        self.assertTrue(lad.wild_match("vxt\x01.sys", "VXT021.SYS"))
        self.assertTrue(lad.wild_match("VXT\x02\x02\x02.SYS", "VXT021.SYS"))
        self.assertFalse(lad.wild_match("VXT\x02.SYS", "VXT021.SYS"))


# ---- fake VXT -----------------------------------------------------------

class Wire:
    """Server plus simulated clock; drop(frame) loses frames from the server."""
    def __init__(self, srv):
        self.srv, self.t = srv, 1000.0
        self.drop = lambda f: False
        self.lost = 0

    def send(self, f):
        self.srv.receive(f, self.t)

    def collect(self, dt=0.0):
        """Frames due within dt seconds (clock advanced to the last)."""
        out, end = [], self.t + dt
        while True:
            due = self.srv.next_due()
            if due is None or due > end:
                break
            self.t = max(self.t, due)
            for f in self.srv.poll(self.t):
                if self.drop(f):
                    self.lost += 1
                else:
                    out.append(f)
        self.t = end
        return out


class Failed(Exception):
    pass


class FakeVxt:
    """Client side of LAST/LAD, as VXTLDR021 drives it: solicit, start the
    circuit, connect, transactions with short-timer retransmit and a new
    sequence number per attempt."""
    CMD_TIMER, RETRIES = 3, 5

    def __init__(self, wire, me=VXT, checksum=False):
        self.w, self.me = wire, me
        self.cir_id, self.incarnation = 0x0301, 0x4242
        self.srv_cir = None
        self.server = None
        self.seq = {}
        self.asb_next = 0x20
        self.appref = 0x100
        self.checksum = checksum
        self.rate = None

    def frame(self, dst, mtype, body, dst_cir=0):
        fl = last.F_CHECKSUM if self.checksum and mtype != last.SOLICIT_REQ else 0
        sb = self.rate is not None
        return last.eth(dst, self.me, last.pack(mtype, self.me, body, dst_cir, fl,
                                                rate=self.rate or 0, sb=sb))

    def mine(self, frames):
        out = []
        for f in frames:
            if f[0:6] == self.me or f[0] & 1:
                out.append(last.unpack(f[14:]) | {"src": f[6:12]})
        return out

    def solicit(self, desc, dst=last.MCAST, wait=1.0, seq=7):
        self.w.send(self.frame(dst, last.SOLICIT_REQ,
                               last.enc_solicit("VXT_112233", seq, 1, 0, self.incarnation,
                                                desc=desc, flags=last.CLIENT_FLAG)))
        out = []
        for h in self.mine(self.w.collect(wait)):
            if h["type"] == last.SOLICIT_RSP:
                s = last.dec_solicit(h["body"])
                assert s["seq"] == seq
                out.append((h["src"], s["desc"]))
        return out

    def keepalive(self):
        self.w.send(self.frame(self.server, last.SOLICIT_REQ,
                               last.enc_solicit("VXT_112233", 99, 0, 0, self.incarnation,
                                                flags=last.CLIENT_FLAG)))
        return [h for h in self.mine(self.w.collect()) if h["type"] == last.SOLICIT_RSP]

    def start(self, server, flags=0, progress=30):
        self.server = server
        for _ in range(self.RETRIES):
            self.w.send(self.frame(server, last.START, last.enc_start(
                self.cir_id, 1500, 3, 1, 4, 23, progress, self.incarnation, "VXT_112233",
                flags)))
            for h in self.mine(self.w.collect(1.0)):
                if h["type"] == last.STACK and h["dst_cir"] == self.cir_id:
                    s = last.dec_start(h["body"])
                    self.srv_cir = s["src_cir"]
                    return s
        raise Failed("no Stack")

    def run(self, subtype, dst_asb, body, appref):
        self.w.send(self.frame(self.server, last.RUN,
                               last.enc_run(subtype, dst_asb, appref, body), self.srv_cir))

    def runs(self, frames):
        out = []
        for h in self.mine(frames):
            if h["type"] == last.RUN and h["dst_cir"] == self.cir_id:
                out.append(last.dec_run(h["body"]))
            elif h["type"] == last.STOP:
                out.append({"stop": last.dec_stop(h["body"])["reason"]})
        return out

    def connect(self, lad_req, segsize=1400, slots=4):
        src = self.asb_next
        self.asb_next += 1
        self.appref += 1
        for _ in range(self.RETRIES):
            self.run(last.CONNECT_REQ, 0,
                     last.enc_connect_req(src, 1, segsize, slots, "", lad_req), self.appref)
            for r in self.runs(self.w.collect(self.CMD_TIMER)):
                if r.get("dst_asb") != src:
                    continue
                if r["subtype"] == last.CONNECT_RSP:
                    c = last.dec_connect_rsp(r["body"])
                    return {"asb": c["src_asb"], "seg": c["segsize"], "slots": c["max_slots"],
                            "lad": lad.dec_connect_rsp(c["data"])}
                if r["subtype"] == last.DISC_RSP:
                    d = last.dec_disc(r["body"])
                    raise Failed(lad.dec_connect_rsp(d["desc"]) if d["desc"] else d)
        raise Failed("no Connect Response")

    def send_req(self, asb, slot, data, segs_ok=lambda i: True):
        seg = asb["seg"]
        n = max(1, -(-len(data) // seg))
        self.seq[slot] = (self.seq.get(slot, 0) + 1) & 0xFF
        self.appref += 1
        for i in range(n):
            if segs_ok(i):
                self.run(last.DATA_REQ, asb["asb"],
                         last.enc_data_req(slot, self.seq[slot], n, i + 1,
                                           data[i * seg:(i + 1) * seg]), self.appref)
        return self.seq[slot], self.appref

    def gather(self, frames, pending):
        """Complete responses {slot: data} among frames for pending {slot: (seq, ref)}."""
        parts, done = {}, {}
        for r in self.runs(frames):
            if r.get("subtype") != last.DATA_RSP:
                continue
            d = last.dec_data_rsp(r["body"])
            if pending.get(d["slot"]) != (d["seq"], r["appref"]):
                continue          # orphan response: not the current attempt
            p = parts.setdefault(d["slot"], {})
            p[d["curseg"]] = d["data"]
            if len(p) == d["maxseg"]:
                done[d["slot"]] = b"".join(p[i] for i in range(1, d["maxseg"] + 1))
        return done

    def transact(self, asb, reqs, first=None):
        """Run requests concurrently on slots 1..n with retransmission;
        first(slot, i) can suppress segment i of the first attempt."""
        pending = {}
        for slot, data in enumerate(reqs, 1):
            pending[slot] = self.send_req(asb, slot, data,
                                          (lambda i, s=slot: first(s, i)) if first else
                                          (lambda i: True))
        results = {}
        for attempt in range(self.RETRIES):
            got = self.gather(self.w.collect(self.CMD_TIMER), pending)
            results.update(got)
            for s in got:
                pending.pop(s)
            if not pending:
                return [results[s] for s in range(1, len(reqs) + 1)]
            for slot in list(pending):
                pending[slot] = self.send_req(asb, slot, reqs[slot - 1])
        raise Failed("transaction timed out on slots %s" % sorted(pending))

    def read(self, asb, lbn, nbytes):
        return lad.dec_data_rsp(self.transact(asb, [lad.enc_data_req(lad.READ_REQ, lbn,
                                                                     nbytes)])[0])

    def write(self, asb, lbn, data):
        return lad.dec_data_rsp(self.transact(asb, [lad.enc_data_req(lad.WRITE_REQ, lbn,
                                                                     len(data), data)])[0])

    def disconnect(self, asb):
        self.appref += 1
        self.run(last.DISC_REQ, asb["asb"], last.enc_disc(4), self.appref)
        return [r for r in self.runs(self.w.collect()) if r.get("subtype") == last.DISC_RSP]

    def stop(self):
        self.w.send(self.frame(self.server, last.STOP, last.enc_stop(2), self.srv_cir))
        self.w.collect()


def synth(n, seed):
    r = random.Random(seed)
    return bytes(r.getrandbits(8) for _ in range(n))


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.kit = os.path.join(self.tmp.name, "kit")
        self.pages = os.path.join(self.tmp.name, "pages")
        os.makedirs(self.kit)
        real = os.environ.get("VXT_FILES")
        for name, size, seed in (("VXT021KT10.SYS", 160 * 512 + 100, 1),
                                 ("VXTEX020A.SYS", 40 * 512, 2), ("VXTLDR021.SYS", 0, 3)):
            p = os.path.join(self.kit, name)
            if real and os.path.isfile(os.path.join(real, name)):
                os.symlink(os.path.join(real, name), p)
            elif name == "VXTLDR021.SYS":
                h = bytearray(b"\xff" * 512)
                h[0:0xB0] = bytes(0xB0)
                struct.pack_into("<HH", h, 0, 0xB0, 0x30)
                h[16] = 1
                struct.pack_into("<I", h, 0x30, 0x80000000)
                struct.pack_into("<HHI", h, 0xB0, 0x10, 4, 0)
                with open(p, "wb") as f:
                    f.write(bytes(h) + synth(4 * 512, 3))
            else:
                with open(p, "wb") as f:
                    f.write(synth(size, seed))
        self.logs = []
        self.make()

    def make(self, *extra):
        a = infoserver.parser().parse_args(["--kit", self.kit, "--pagedir", self.pages] +
                                           list(extra))
        infoserver.log = lambda *x: self.logs.append(x)
        self.disk, self.srv, self.mop, _, _ = infoserver.build(a, SRV)
        self.srv.log = self.disk.log = lambda *x: self.logs.append(x)
        self.srv.rng = random.Random(5).random
        self.w = Wire(self.srv)
        self.vxt = FakeVxt(self.w)

    def tearDown(self):
        self.tmp.cleanup()

    def kitfile(self, name):
        return open(os.path.join(self.kit, name), "rb").read()

    def solicit_image(self, name, ns=8):
        sid = random.randrange(1 << 32)
        return self.vxt.solicit(lad.enc_solicit_req(ns, sid, 2, name))

    def boot_image(self, names=("VXT.SYS", "VXTEX.SYS")):
        for name in names:
            rsps = self.solicit_image(name)
            if rsps:
                break
        else:
            raise Failed("no system image")
        src, desc = rsps[0]
        sr = lad.dec_solicit_rsp(desc)
        self.assertEqual((sr["status"], sr["node"], sr["block"]), (1, SRV, 512))
        self.vxt.start(sr["node"])
        c = self.vxt.connect(loader_connect(8, sr["instance"].encode()))
        return name, sr, c

    def read_all(self, c, blocks, chunk=16):
        data, lbn = b"", 0
        while lbn < blocks:
            reqs = [lad.enc_data_req(lad.READ_REQ, b, min(chunk, blocks - b) * 512)
                    for b in range(lbn, min(blocks, lbn + chunk * c["slots"]), chunk)]
            for r in self.vxt.transact(c, reqs):
                d = lad.dec_data_rsp(r)
                self.assertEqual(d["status"], 1)
                data += d["data"]
            lbn += chunk * len(reqs)
        return data


class Loopback(Base):
    def test_mop_serves_loader(self):
        rpr = bytes([vb.C_RPR, 0x25, 4, 0, 6]) + b"VXTLDR" + b"\x00\x00\x00"
        r = self.mop.handle(vb.frame(SRV, VXT, rpr, vb.ETHER))
        self.assertEqual(r[0][16], vb.C_MLD)
        self.assertTrue(any("VXTLDR021.SYS" in str(x) for x in self.logs))
        rpr1 = bytes([vb.C_RPR, 0x25, 4, 0, 7]) + b"VXTLDR1" + b"\x00\x00\x00"
        self.assertTrue(self.mop.handle(vb.frame(SRV, VXT, rpr1, vb.ETHER)))

    def test_boot_sequence(self):
        """VXTLDR021: system image, then page file, as in the report."""
        name, sr, c = self.boot_image()
        self.assertEqual(name, "VXT.SYS")
        img = self.kitfile("VXT021KT10.SYS")
        blocks = -(-len(img) // 512)
        self.assertEqual((sr["disk_size"], c["lad"]["disk_size"], c["lad"]["status"]),
                         (blocks, blocks, 1))
        self.assertTrue(c["lad"]["access"] & lad.RA_READ)
        self.assertFalse(c["lad"]["access"] & lad.RA_WRITE)
        self.assertEqual(self.read_all(c, blocks), img + bytes(blocks * 512 - len(img)))
        self.assertEqual(len(self.vxt.keepalive()), 1)

        # page file: not there yet; free storage; create with timeout policy
        pf = "VXT$PAGEFILE_" + VXT.hex().upper()
        self.assertEqual(self.vxt.solicit(lad.enc_solicit_req(10, 5, 2, pf)), [])
        fr = self.vxt.solicit(loader_free_solicit(6))
        self.assertEqual(len(fr), 1)
        f = lad.dec_solicit_rsp(fr[0][1])
        p = lad.pdict(f["params"])
        self.assertGreater(U32(p[lad.SR_FREE], 0), 100)
        self.assertIn(lad.SR_QUOTA, p)
        pc = self.vxt.connect(loader_connect(
            10, pf.encode(), rw=True, modifier=lad.CM_CREATE,
            access_extra=lad.AM_DISK_SIZE | lad.AM_DISCON, discon=lad.DP_TIMEOUT, size=512))
        self.assertEqual((pc["lad"]["disk_size"], pc["lad"]["access"] & 7), (512, 7))
        path = os.path.join(self.pages, "10", pf)
        st = os.stat(path)
        self.assertEqual(st.st_size, 512 * 512)
        self.assertLess(st.st_blocks * 512, st.st_size)          # sparse
        page = synth(3000, 9)
        self.assertEqual(self.vxt.write(pc, 7, page)["count"], 3000)
        r = self.vxt.read(pc, 7, 3072)
        self.assertEqual(r["data"], page + bytes(72))
        self.assertEqual(self.vxt.read(c, 0, 512)["data"], img[:512])   # image still open

        # grow, then the page file outlives a disconnect until the timeout
        pr = lad.dec_param_rsp(self.vxt.transact(pc, [lad.enc_param_req(
            [(lad.PQ_DISK_SIZE, struct.pack("<I", 1024))])])[0])
        self.assertEqual(pr["status"], 1)
        self.assertEqual(U32(lad.pdict(pr["params"])[lad.PR_DISK_SIZE], 0), 1024)
        self.assertEqual(os.path.getsize(path), 1024 * 512)
        self.assertEqual(len(self.vxt.disconnect(pc)), 1)
        self.assertEqual(len(self.vxt.disconnect(pc)), 1)        # repeated: answered again
        self.vxt.stop()
        self.assertEqual(self.srv.circuits, {})
        self.srv.tick(self.w.t + 59 * 60)
        self.assertTrue(os.path.exists(path))
        self.srv.tick(self.w.t + 61 * 60)
        self.assertFalse(os.path.exists(path))

    def test_two_terminals(self):
        """Two terminals read the image interleaved and get their own page files."""
        two = FakeVxt(self.w, me=b"\x08\x00\x2b\x00\x00\x02")
        two.cir_id, two.incarnation = 0x0302, 0x4343
        img = self.kitfile("VXT021KT10.SYS")
        cs = []
        for v in (self.vxt, two):
            r = v.solicit(lad.enc_solicit_req(8, random.randrange(1 << 32), 2, "VXT.SYS"))
            sr = lad.dec_solicit_rsp(r[0][1])
            v.start(sr["node"])
            cs.append(v.connect(loader_connect(8, sr["instance"].encode())))
        for lbn in range(0, 64, 16):
            for v, c in zip((self.vxt, two), cs):
                self.assertEqual(v.read(c, lbn, 16 * 512)["data"], img[lbn * 512:(lbn + 16) * 512])
        for v, fill in ((self.vxt, b"A"), (two, b"B")):
            pf = b"VXT$PAGEFILE_" + v.me.hex().upper().encode()
            pc = v.connect(loader_connect(10, pf, rw=True, modifier=lad.CM_CREATE,
                                          access_extra=lad.AM_DISK_SIZE | lad.AM_DISCON,
                                          discon=lad.DP_TIMEOUT, size=512))
            v.write(pc, 0, fill * 512)
        for v, fill in ((self.vxt, b"A"), (two, b"B")):
            path = os.path.join(self.pages, "10", "VXT$PAGEFILE_" + v.me.hex().upper())
            self.assertEqual(open(path, "rb").read(512), fill * 512)
        self.assertEqual(len(self.srv.circuits), 2)

    def test_vxtex_fallback(self):
        os.unlink(os.path.join(self.kit, "VXT021KT10.SYS"))
        self.make()
        name, sr, c = self.boot_image()
        self.assertEqual((name, sr["instance"]), ("VXTEX.SYS", "VXTEX.SYS"))
        img = self.kitfile("VXTEX020A.SYS")
        self.assertEqual(self.read_all(c, len(img) // 512), img)

    def test_reconnect_after_restart_keeps_pagefile(self):
        self.vxt.start(SRV)
        pf = b"VXT$PAGEFILE_" + VXT.hex().upper().encode()
        req = loader_connect(10, pf, rw=True, modifier=lad.CM_CREATE,
                             access_extra=lad.AM_DISK_SIZE | lad.AM_DISCON,
                             discon=lad.DP_TIMEOUT, size=512,
                             parms=b"\x01\x04" + struct.pack("<I", 5))
        pc = self.vxt.connect(req)
        self.vxt.write(pc, 0, b"A" * 512)
        self.make()                                  # server restart, index kept
        self.assertEqual(len(self.vxt.solicit(lad.enc_solicit_req(10, 1, 2, pf.decode()))), 1)
        self.vxt.w = self.w
        self.vxt.incarnation += 1
        self.vxt.start(SRV)
        pc = self.vxt.connect(req)
        self.assertEqual(self.vxt.read(pc, 0, 512)["data"], b"A" * 512)

    def test_read_only_and_range_errors(self):
        name, sr, c = self.boot_image()
        r = self.vxt.write(c, 0, b"x" * 512)
        self.assertEqual(r["status"], lad.E_WPROT)
        r = self.vxt.read(c, sr["disk_size"], 512)
        self.assertEqual((r["status"], r["count"]), (lad.E_RANGE, 0))
        with self.assertRaises(Failed) as e:
            self.vxt.connect(loader_connect(8, b"VXT.SYS", rw=True))
        self.assertEqual(e.exception.args[0]["status"], lad.E_WPROT)

    def test_unknown_service_directed(self):
        self.assertEqual(self.solicit_image("NOPE.SYS"), [])
        r = self.vxt.solicit(lad.enc_solicit_req(8, 3, 2, "NOPE.SYS"), dst=SRV)
        self.assertEqual(r, [])                 # never a negative answer
        r = self.vxt.solicit(lad.enc_solicit_req(8, 3, 2, "VXT.SYS", server="OTHER"))
        self.assertEqual(r, [])

    def test_wildcard_and_summary(self):
        r = self.vxt.solicit(lad.enc_solicit_req(8, 3, 2, "VXT\x01"))
        st = [lad.dec_solicit_rsp(d) for _, d in r]
        self.assertGreater(len(st), 2)
        self.assertEqual([s["status"] for s in st],
                         [lad.ST_MORE] * (len(st) - 1) + [lad.ST_OK])
        self.assertEqual([s["inst_cnt"] for s in st], list(range(1, len(st) + 1)))
        r = self.vxt.solicit(lad.enc_summary_req(8, 4, 2))
        names = lad.dec_summary_rsp(r[0][1])["names"]
        self.assertIn("VXT.SYS", names)
        self.assertIn("VXTEX.SYS", names)

    def test_config_file_rw_service(self):
        p = os.path.join(self.tmp.name, "disk.img")
        open(p, "wb").write(bytes(4096))
        cfg = os.path.join(self.tmp.name, "services.conf")
        open(cfg, "w").write("# test\nSCRATCH 3 rw disk.img\n")
        self.make("--config", cfg)
        self.assertEqual(len(self.vxt.solicit(lad.enc_solicit_req(8, 1, 2, "SCRATCH"))), 0)
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(3, b"scratch", rw=True))
        self.vxt.write(c, 2, b"Z" * 1024)
        self.assertEqual(open(p, "rb").read()[1024:2048], b"Z" * 1024)

    def test_preserve_update(self):
        self.vxt.start(SRV)
        cfg = b"VXT_T_" + VXT.hex().upper().encode() + b"_X.XRM"
        c = self.vxt.connect(loader_connect(9, cfg, rw=True,
                                            modifier=lad.CM_CREATE | lad.CM_PRESERVE,
                                            access_extra=lad.AM_DISK_SIZE, size=1))
        path = os.path.join(self.pages, "9", cfg.decode())
        self.vxt.write(c, 0, b"Q" * 512)
        self.assertEqual(open(path, "rb").read(), bytes(512))       # not yet
        self.assertEqual(self.vxt.read(c, 0, 512)["data"], b"Q" * 512)
        u = lad.dec_data_rsp(self.vxt.transact(c, [lad.enc_data_req(lad.UPDATE_REQ, 0, 0)])[0])
        self.assertEqual((u["type"], u["status"]), (lad.UPDATE_RSP, 1))
        self.assertEqual(open(path, "rb").read(), b"Q" * 512)
        p = self.vxt.transact(c, [lad.enc_data_req(lad.PURGE_REQ, 0, 0)])[0]
        self.assertEqual(p, b"\x07\x00\x01")
        self.vxt.disconnect(c)
        self.assertFalse(os.path.exists(path))      # no disconnect policy: deleted

    def test_read_past_end(self):
        name, sr, c = self.boot_image()
        r = lad.dec_data_rsp(self.vxt.transact(c, [lad.enc_data_req(
            lad.READ_REQ, sr["disk_size"], 512)])[0])
        self.assertEqual((r["type"], r["status"], r["count"]), (lad.WRITE_RSP, lad.E_RANGE, 0))


class Retransmit(Base):
    def test_lost_response_segment(self):
        name, sr, c = self.boot_image()
        lost = []

        def drop(f):
            h = last.unpack(f[14:])
            if h["type"] == last.RUN and h["body"][0] == last.DATA_RSP and not lost:
                d = last.dec_data_rsp(h["body"][8:])
                if d["curseg"] == 2:
                    lost.append(d["seq"])
                    return True
            return False
        self.w.drop = drop
        t0 = self.w.t
        r = self.vxt.read(c, 0, 16 * 512)
        self.assertEqual(r["data"], self.kitfile("VXT021KT10.SYS")[:16 * 512])
        self.assertEqual(lost, [1])
        self.assertGreaterEqual(self.w.t - t0, FakeVxt.CMD_TIMER)    # waited one short timer
        # a late copy of the old attempt is an orphan: no answer
        self.w.drop = lambda f: False
        self.vxt.run(last.DATA_REQ, c["asb"], last.enc_data_req(
            1, 1, 1, 1, lad.enc_data_req(lad.READ_REQ, 0, 512)), 1)
        self.assertEqual(self.vxt.runs(self.w.collect(1)), [])

    def test_lost_request_segment(self):
        self.vxt.start(SRV)
        pc = self.vxt.connect(loader_connect(10, b"P1", rw=True, modifier=lad.CM_CREATE,
                                             access_extra=lad.AM_DISK_SIZE, size=64),
                              segsize=600)
        data = synth(4096, 4)
        req = lad.enc_data_req(lad.WRITE_REQ, 3, len(data), data)
        r = lad.dec_data_rsp(self.vxt.transact(pc, [req], first=lambda s, i: i != 2)[0])
        self.assertEqual((r["status"], r["count"]), (1, 4096))
        self.assertEqual(self.vxt.read(pc, 3, 4096)["data"], data)

    def test_lost_connect_response(self):
        self.vxt.start(SRV)
        n = [0]

        def drop(f):
            h = last.unpack(f[14:])
            if h["type"] == last.RUN and h["body"][0] == last.CONNECT_RSP and n[0] == 0:
                n[0] += 1
                return True
            return False
        self.w.drop = drop
        c = self.vxt.connect(loader_connect(8, b"VXT.SYS"))
        self.assertEqual(n[0], 1)
        circ = self.srv.circuits[VXT]
        self.assertEqual(list(circ.asbs), [c["asb"]])               # one association

    def test_lost_stack(self):
        n = [0]

        def drop(f):
            if last.unpack(f[14:])["type"] == last.STACK and n[0] == 0:
                n[0] += 1
                return True
            return False
        self.w.drop = drop
        self.vxt.start(SRV)
        self.assertEqual(n[0], 1)
        self.assertEqual(len(self.srv.circuits), 1)

    def test_circuit_timeout_releases_pagefile(self):
        self.vxt.start(SRV, progress=12)
        pf = b"VXT$PAGEFILE_X"
        pc = self.vxt.connect(loader_connect(10, pf, rw=True, modifier=lad.CM_CREATE,
                                             access_extra=lad.AM_DISK_SIZE | lad.AM_DISCON,
                                             discon=lad.DP_TIMEOUT, size=8,
                                             parms=b"\x01\x04" + struct.pack("<I", 0)))
        self.assertEqual(pc["lad"]["disk_size"], 8)
        path = os.path.join(self.pages, "10", pf.decode())
        for _ in range(12):                   # keepalives every progress/3 keep it up
            self.w.t += 4
            self.vxt.keepalive()
            self.srv.tick(self.w.t)
        self.assertIn(VXT, self.srv.circuits)
        self.w.t += 35
        self.srv.tick(self.w.t)
        self.assertIn(VXT, self.srv.circuits)
        self.w.t += 2
        self.srv.tick(self.w.t)
        self.assertNotIn(VXT, self.srv.circuits)
        self.assertFalse(os.path.exists(path))   # CONN_TIMEOUT 0: deleted on disconnect

    def test_run_on_unknown_circuit_ignored(self):
        self.vxt.server, self.vxt.srv_cir = SRV, 77
        self.vxt.run(last.DATA_REQ, 1, last.enc_data_req(1, 1, 1, 1, b"x"), 1)
        self.assertEqual(self.vxt.runs(self.w.collect()), [])

    def test_last_disconnect_stops_circuit(self):
        name, sr, c = self.boot_image()
        self.vxt.appref += 1
        self.vxt.run(last.DISC_REQ, c["asb"], last.enc_disc(4), self.vxt.appref)
        fr = self.vxt.mine(self.w.collect())
        self.assertEqual([h["type"] for h in fr], [last.RUN, last.STOP])
        self.assertEqual(last.dec_run(fr[0]["body"])["body"], b"\x04\x00\x00\x00")
        self.assertEqual((fr[1]["body"], fr[1]["dst_cir"]), (b"\x02", self.vxt.cir_id))
        self.assertEqual(self.srv.circuits, {})

    def test_client_restart_drops_old_associations(self):
        name, sr, c = self.boot_image()
        self.vxt.incarnation += 1
        self.vxt.start(SRV)
        self.assertEqual(self.srv.circuits[VXT].asbs, {})
        r = self.vxt.runs(self.w.collect())
        self.assertEqual(r, [])

    def test_dally(self):
        self.vxt.solicit(lad.enc_solicit_req(8, 1, 2, "VXT.SYS"), wait=0)
        due = self.srv.next_due()
        self.assertIsNotNone(due)
        self.assertLessEqual(due - self.w.t, self.srv.dally)
        self.w.collect(1)
        self.vxt.w.send(self.vxt.frame(SRV, last.SOLICIT_REQ, last.enc_solicit(
            "V", 1, 1, 0, 0, desc=lad.enc_solicit_req(8, 1, 2, "VXT.SYS"))))
        self.assertEqual(self.srv.next_due(), self.w.t)            # directed: no dally

    def test_checksum_and_rate(self):
        self.vxt.checksum = True
        self.vxt.start(SRV, flags=last.SF_FORCE_CHECKSUM)
        self.vxt.rate = 100
        c = self.vxt.connect(loader_connect(8, b"VXT.SYS"))
        seen = []
        orig = self.w.collect

        def collect(dt=0.0):
            t0 = self.w.t
            fr = orig(dt)
            seen.extend((t0, f) for f in fr)
            return fr
        self.w.collect = collect
        self.vxt.read(c, 0, 8 * 512)
        runs = [f for _, f in seen if last.unpack(f[14:])["type"] == last.RUN]
        self.assertTrue(all(f[17] & last.F_CHECKSUM for f in runs))
        self.assertTrue(all(last.unpack(f[14:])["last_rate"] == 100 for f in runs))
        due = []
        self.srv.out.clear()
        self.vxt.send_req(c, 1, lad.enc_data_req(lad.READ_REQ, 0, 8 * 512))
        due = sorted(x[0] for x in self.srv.out)
        self.assertEqual(len(due), 3)
        self.assertAlmostEqual(due[2] - due[1], 0.01, places=6)
        # a corrupted checksummed message is ignored
        f = bytearray(self.vxt.frame(SRV, last.RUN, last.enc_run(
            last.DISC_REQ, c["asb"], 1, last.enc_disc(4)), self.vxt.srv_cir))
        f[20] ^= 0x40
        self.w.collect(1)
        self.w.send(bytes(f))
        self.assertEqual(self.w.collect(), [])


# Frames logged on the board: real VXTLDR021 on the MiSTer core (bodies only;
# the logger cut each at 48 bytes, so only the short ones are whole).
BOARD_MAC = bytes.fromhex("08002b050607")
BOARD_START = bytes.fromhex("20030000dc05030180004b003c000300105658545f303830303242303530363037")
BOARD_READ = bytes.fromhex("00000100000000000101010103050c00020000000000000000020000")
BOARD_DISC = bytes.fromhex("060001000000000004000000")
# Start of the loader's first Solicit Request (multicast, before the image
# load): class 3, LAD Solicit (type 8) in name space 9.
BOARD_SOLICIT = bytes.fromhex("0301030303105658545f303830303242303530363037885a8b8001000000"
                              "0300002d0003010301020008000900010000")

# The loader after registration (LAD descriptors): its wildcard Solicit for
# its terminal file in name space 9, then the Solicit Summary for the same.
REG_SOLICIT = bytes.fromhex("03010301020008000900010000000200175658545f545f30383030324230"
                            "3530363037012e58524d0000000000")
REG_SUMMARY = bytes.fromhex("0301030102000e0000000900020000000000175658545f545f3038303032"
                            "42303530363037012e58524d0000")

# The summary reply of a14cac0 to REG_SUMMARY on the board (status 3, which
# the loader dropped), and the server's address in that run.
REG_NODE = bytes.fromhex("560d5b6df9b8")
REG_SUMMARY_RSP = bytes.fromhex(
    "0301030102000f0003000100010002000000560d5b6df9b8104c41445f353630443542364446394238"
    "1a5658545f545f3038303032423035303630375f5658542e58524d00")


class Board(Base):
    def test_board_frames_decode(self):
        d = last.dec_start(BOARD_START)
        self.assertEqual((d["src_cir"], d["dgram"], d["max_sim"], d["product"], d["progress"],
                          d["name"]), (0x320, 1500, 128, 75, 60, "VXT_08002B050607"))
        r = last.dec_run(BOARD_READ)
        q = last.dec_data_req(r["body"])
        rd = lad.dec_data_req(q["data"])
        self.assertEqual((r["subtype"], rd["type"], rd["lbn"], rd["count"]),
                         (last.DATA_REQ, lad.READ_REQ, 0, 512))
        self.assertEqual(last.dec_disc(last.dec_run(BOARD_DISC)["body"])["reason"], 4)
        desc = BOARD_SOLICIT[35:]
        self.assertEqual((desc[:8], U16(desc, 8)), (bytes([3, 1, 3, 1, 2, 0, 8, 0]), 9))

    def test_board_start_gets_stack(self):
        self.w.send(last.eth(SRV, BOARD_MAC, last.pack(last.START, BOARD_MAC, BOARD_START)))
        fr = [last.unpack(f[14:]) for f in self.w.collect(1.0) if f[0:6] == BOARD_MAC]
        self.assertEqual([h["type"] for h in fr], [last.STACK])
        st = last.dec_start(fr[0]["body"])
        self.assertEqual((fr[0]["dst_cir"], st["progress"], st["max_sim"]), (0x320, 60, min(128, self.srv.max_sim)))


class Settings(Base):
    """Work group and terminal files, so a new terminal can save settings."""

    def make(self, *extra):
        super().make(*extra, "--terminal-files")

    def tfile(self, group=""):
        return lad.terminal_file(VXT, group)

    def records(self, data):
        out, i = [], 0
        while i + 2 <= len(data) and U16(data, i) not in (0, 0xFFFF):
            n = U16(data, i)
            out.append(data[i + 2:i + 2 + n])
            i += 2 + n + (n & 1)
        return out

    def test_group_file_writable(self):
        open(os.path.join(self.kit, "VXT_G_.XRM"), "wb").write(
            b"Vxt.imageversion: DEFAULTVxt.promptforttag: 0")
        shutil.rmtree(self.pages)
        self.make("--open-group")
        r = self.vxt.solicit(lad.enc_solicit_req(7, 1, 2, "VXT_G_.XRM"))
        self.assertEqual(len(r), 1)
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(7, b"VXT_G_.XRM", rw=True))
        self.assertEqual(c["lad"]["access"] & lad.RA_WRITE, lad.RA_WRITE)
        self.assertEqual(self.records(self.vxt.read(c, 0, 512)["data"]),
                         [b"Vxt.imageversion: DEFAULT", b"Vxt.promptforttag: 0",
                          lad.GROUP_WRITE])
        self.vxt.write(c, 0, lad.add_record(b"", b"Vxt.x: 1"))
        self.make()                                         # restart: settings kept
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(7, b"VXT_G_.XRM"))
        self.assertEqual(self.records(self.vxt.read(c, 0, 512)["data"]), [b"Vxt.x: 1"])

    def test_group_read_only_by_default(self):
        open(os.path.join(self.kit, "VXT_G_.XRM"), "wb").write(b"Vxt.promptforttag: 0")
        shutil.rmtree(self.pages)
        self.make()
        s = self.disk.find("VXT_G_.XRM", 7, exact=True)
        self.assertFalse(s.writable)
        self.assertNotIn(lad.GROUP_WRITE, s.data)

    def test_named_workgroup(self):
        self.make("--workgroup", "lab")
        self.assertTrue(self.disk.find("VXT_G_LAB.XRM", 7, exact=True).writable)
        self.solicit_image(self.tfile("LAB"), ns=9)
        self.assertTrue(os.path.isfile(os.path.join(self.pages, "9", self.tfile("LAB"))))

    def test_terminal_file_made_on_solicit(self):
        for pat in (self.tfile(), "VXT_T_" + VXT.hex().upper() + "*.XRM",
                    "VXT_T_" + VXT.hex().upper() + "_\x01"):
            r = self.solicit_image(pat, ns=9)
            self.assertEqual([lad.dec_solicit_rsp(d)["instance"] for _, d in r], [self.tfile()])
        path = os.path.join(self.pages, "9", self.tfile())
        data = open(path, "rb").read()
        self.assertEqual(len(data), lad.TERMINAL_BLOCKS * 512)
        self.assertEqual(self.records(data), [lad.TERMINAL_RECORD])
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(9, self.tfile().encode(), rw=True))
        self.vxt.write(c, 0, b"T" * 512)
        self.vxt.disconnect(c)
        self.make()                                         # kept across restarts
        self.assertEqual(open(path, "rb").read(512), b"T" * 512)
        self.assertTrue(self.disk.find(self.tfile(), 9, exact=True))

    def test_empty_terminal_file_repaired(self):
        self.solicit_image(self.tfile(), ns=9)
        path = os.path.join(self.pages, "9", self.tfile())
        with open(path, "r+b") as f:
            f.write(bytes(512))
        self.make()
        self.assertEqual(self.records(open(path, "rb").read()), [lad.TERMINAL_RECORD])

    def test_terminal_file_only_for_own_address(self):
        other = "VXT_T_08002B999999_.XRM"
        self.assertEqual(self.solicit_image(other, ns=9), [])
        self.assertEqual(self.solicit_image(self.tfile(), ns=8), [])
        self.assertFalse(os.path.exists(os.path.join(self.pages, "9", other)))

    def test_terminal_file_on_connect(self):
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(9, self.tfile().encode(), rw=True))
        self.assertEqual(c["lad"]["disk_size"], lad.TERMINAL_BLOCKS)

    def test_password_writable(self):
        # The VXT Manager password check connects VXT.PWD for writing.
        open(os.path.join(self.kit, "VXT.PWD"), "wb").write(b"*" * 180)
        shutil.rmtree(self.pages)
        self.make()
        path = os.path.join(self.pages, "8", "VXT.PWD")
        self.assertEqual(open(path, "rb").read(), b"*" * 180)   # the kit file as it is
        self.vxt.start(SRV)
        c = self.vxt.connect(loader_connect(8, b"VXT.PWD", rw=True))
        self.assertEqual(c["lad"]["access"] & lad.RA_WRITE, lad.RA_WRITE)
        self.vxt.write(c, 0, b"P" * 512)
        self.make()                                         # kept across restarts
        self.assertEqual(open(path, "rb").read(), b"P" * 512)
        self.assertTrue(self.disk.find("VXT.PWD", 8, exact=True).writable)

    def test_read_only_password(self):
        open(os.path.join(self.kit, "VXT.PWD"), "wb").write(b"*" * 180)
        shutil.rmtree(self.pages)
        self.make("--read-only-password")
        self.assertFalse(self.disk.find("VXT.PWD", 8, exact=True).writable)
        self.assertFalse(os.path.exists(os.path.join(self.pages, "8", "VXT.PWD")))

    def test_registered_terminal_file_found(self):
        # Board, after Create Terminal: the loader's wildcard Solicit for its
        # terminal file, then its Solicit Summary.  VXTLDR's reply handler
        # (0x8000c649) takes the status word at 8 (at 10 in a Solicit
        # Response): 3 ends the list and drops the reply; 1 keeps it.  The
        # summary parser (0x80020da1) reads the name count at 10, the
        # instance count as a word at 12, then counted names from 24.
        name = "VXT_T_08002B050607_VXT.XRM"
        path = os.path.join(self.pages, "9", name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(b"Vxt.resource.version:\tV1.2\n".ljust(512, b"\0"))
        disk = lad.DiskServer(REG_NODE, [lad.Service(name, path, 9, True, True)])
        sol = lad.dec_solicit_req(REG_SOLICIT)
        self.assertEqual((sol["ns"], sol["service"]), (9, "VXT_T_08002B050607\x01.XRM"))
        r = disk.solicit_req(sol, False, BOARD_MAC)
        self.assertEqual([(lad.dec_solicit_rsp(x)["instance"], U16(x, 10)) for x in r],
                         [(name, 1)])
        r = disk.summary_req(lad.dec_summary_req(REG_SUMMARY), True)
        # the board's reply (line 33 of the log) with status 3 made 1
        self.assertEqual(r, [REG_SUMMARY_RSP[:8] + b"\x01\x00" + REG_SUMMARY_RSP[10:]])
        self.assertEqual((U16(r[0], 10), U16(r[0], 12), r[0][24:25] + r[0][25:41]),
                         (1, 1, b"\x10" + disk.server.encode()))

    def test_no_terminal_files_by_default(self):
        Base.make(self)
        self.assertEqual(self.solicit_image(self.tfile(), ns=9), [])

    def test_mop_request_without_name(self):
        rpr = bytes([vb.C_RPR, 73, 1, 2, 0, 0])
        r = self.mop.handle(vb.frame(SRV, VXT, rpr, vb.ETHER))
        self.assertEqual(r[0][16], vb.C_MLD)
        ld = self.mop.loads[VXT]
        last_msg = r[0]
        for _ in range(1000):
            if ld.done:
                break
            num = (last_msg[17] + 1) & 0xFF
            last_msg = self.mop.handle(vb.frame(SRV, VXT, bytes([vb.C_RML, num, 0]),
                                                vb.ETHER))[0]
        m = last_msg[16:]
        self.assertEqual(m[0], vb.C_PLT)
        n = 2 + 2 + 16 + 8 + 1 + 4
        self.assertEqual(m[2:n], bytes([3, 16]) + self.disk.server.encode() + bytes([4, 6])
                         + SRV + b"\0" + struct.pack("<I", ld.xfer))
        self.make("--mop-default", "")
        self.assertEqual(self.mop.handle(vb.frame(SRV, VXT, rpr, vb.ETHER)), [])


class DiskErrors(Base):
    def pagefile(self):
        self.vxt.start(SRV)
        return self.vxt.connect(loader_connect(10, b"VXT$PAGEFILE_X", rw=True,
                                               modifier=lad.CM_CREATE,
                                               access_extra=lad.AM_DISK_SIZE, size=8))

    def test_create_name_too_long(self):
        self.vxt.start(SRV)
        with self.assertRaises(Failed) as e:
            self.vxt.connect(loader_connect(10, b"\xe9" * 200, rw=True,
                                            modifier=lad.CM_CREATE))
        self.assertEqual(e.exception.args[0]["status"], lad.E_DENIED)
        self.assertTrue(any("cannot create" in str(x) for x in self.logs))
        self.pagefile()                       # the server carries on

    def test_create_no_space(self):
        self.vxt.start(SRV)
        nospc = OSError(errno.ENOSPC, "No space left on device")
        with mock.patch.object(lad, "open", side_effect=nospc, create=True):
            with self.assertRaises(Failed) as e:
                self.pagefile()
        self.assertEqual(e.exception.args[0]["status"], lad.E_DENIED)

    def test_write_error_reply(self):
        c = self.pagefile()
        nospc = OSError(errno.ENOSPC, "No space left on device")
        with mock.patch.object(lad.Service, "write", side_effect=nospc):
            r = self.vxt.write(c, 0, b"A" * 512)
        self.assertEqual((r["type"], r["status"], r["count"]), (lad.WRITE_RSP, lad.E_DEVICE, 0))
        self.assertEqual(self.vxt.write(c, 0, b"A" * 512)["status"], 1)
        self.assertEqual(self.vxt.read(c, 0, 512)["data"], b"A" * 512)

    def test_resize_error_reply(self):
        c = self.pagefile()
        req = lad.enc_param_req([(lad.PQ_DISK_SIZE, struct.pack("<I", 16))])
        with mock.patch.object(lad.os, "truncate", side_effect=OSError(errno.EIO, "I/O")):
            r = lad.dec_param_rsp(self.vxt.transact(c, [req])[0])
        self.assertEqual(r["status"], lad.P_INVALID)
        self.assertEqual(self.disk.find("VXT$PAGEFILE_X", 10).blocks, 8)

    def test_index_save_error_logged(self):
        with mock.patch.object(lad.os, "replace", side_effect=OSError(errno.EROFS, "ro")):
            self.pagefile()
        self.assertTrue(any("cannot save" in str(x) for x in self.logs))


class Reopen(Base):
    def test_follow_mac(self):
        link = mock.Mock(me=VXT)
        infoserver.follow_mac(link, self.disk, self.srv, self.mop)
        self.assertEqual((self.disk.node, self.srv.me, self.mop.me), (VXT, VXT, VXT))

    def test_frame_errors_logged(self):
        a = infoserver.parser().parse_args(["--kit", self.kit])
        mop = mock.Mock()
        mop.handle.side_effect = struct.error("short")
        f = vb.frame(SRV, VXT, bytes([vb.C_RPR, 0x25, 4, 0, 0]), vb.ETHER)
        infoserver.serve_frame(f, a, self.srv, mop, mock.Mock(ip=None), None)
        self.assertIn("short", str(self.logs[-1]))


# ---- reference capture --------------------------------------------------

REF_SRV = bytes.fromhex("08002b14e554")
REF_CLI = bytes.fromhex("08002baabb01")


def ref_frames():
    out = []
    with open(os.path.join(HERE, "testdata", "is150_session.txt")) as f:
        for line in f:
            if line.startswith("#") or not line.strip():
                continue
            d, mc, ln, hx = line.split()
            m = bytes.fromhex(hx)
            out.append((d, mc == "M", int(ln), m, len(m) == int(ln)))
    return out


def reencode(m):
    """The message rebuilt from its decoded fields with our encoders."""
    h = last.unpack(m)
    t, b = h["type"], h["body"]

    def pk(body):
        return last.pack(t, h["node"], body, h["dst_cir"], h["flags"], h["rate"],
                         h["last_rate"], h["sb"])
    if t in (last.START, last.STACK):
        d = last.dec_start(b)
        return pk(last.enc_start(d["src_cir"], d["dgram"], d["ver"], d["eco"], d["max_sim"],
                                 d["product"], d["progress"], d["incarnation"], d["name"],
                                 d["flags"]))
    if t == last.STOP:
        return pk(last.enc_stop(last.dec_stop(b)["reason"], len(b) == 1))
    if t in (last.SOLICIT_REQ, last.SOLICIT_RSP):
        d = last.dec_solicit(b)
        desc = d["desc"]
        lt = lad.msg_type(desc)
        if lt == lad.SOLICIT_REQ:
            q = lad.dec_solicit_req(desc)
            desc = lad.enc_solicit_req(q["ns"], q["sid"], q["timer"], q["service"],
                                       q["modifier"], q["server"], q["device"], q["dtype"],
                                       q["params"], q["skip"])
        elif lt == lad.SOLICIT_RSP:
            q = lad.dec_solicit_rsp(desc)
            desc = lad.enc_solicit_rsp(q["ns"], q["status"], q["inst_cnt"], q["node"],
                                       q["disk_size"], q["sid"], q["rating"], q["instance"],
                                       q["server"], q["max_rd"], q["max_wr"], q["cur_rd"],
                                       q["cur_wr"], q["dclass"], q["device"], q["dtype"],
                                       q["params"], q["cur"], q["block"], q["bucket"], q["x"])
        return pk(last.enc_solicit(d["name"], d["seq"], d["class"], d["rating"],
                                   d["incarnation"], d["service"], desc, d["flags"], d["ver"],
                                   d["low"], d["high"]))
    r = last.dec_run(b)
    st, rb = r["subtype"], r["body"]
    if st == last.CONNECT_REQ:
        q = last.dec_connect_req(rb)
        c = lad.dec_connect_req(q["data"])
        data = lad.enc_connect_req(c["ns"], c["instance"], c["modifier"], c["access"],
                                   c["discon"], c["rrefc"], c["wrefc"], c["block"],
                                   c["disk_size"], c["password"], c["device"], c["dtype"],
                                   c["params"])
        body = last.enc_connect_req(q["src_asb"], q["class"], q["segsize"], q["max_slots"],
                                    q["service"], data)
    elif st == last.CONNECT_RSP:
        q = last.dec_connect_rsp(rb)
        c = lad.dec_connect_rsp(q["data"])
        data = lad.enc_connect_rsp(c["ns"], c["status"], c["disk_size"], c["access"],
                                   c["instance"], c["server"], c["device"], c["max_rd"],
                                   c["max_wr"], c["cur_rd"], c["cur_wr"], c["dclass"],
                                   c["dtype"], c["params"], c["cur"], c["block"], c["bucket"])
        body = last.enc_connect_rsp(q["src_asb"], q["segsize"], q["max_slots"], q["service"],
                                    data)
    elif st == last.DATA_REQ:
        q = last.dec_data_req(rb)
        data = q["data"]
        if lad.msg_type(data) == lad.PARAM_REQ:
            data = lad.enc_param_req(lad.dec_param_req(data)["params"])
        else:
            d = lad.dec_data_req(data)
            data = lad.enc_data_req(d["type"], d["lbn"], d["count"], d["data"], d["flags"])
        body = last.enc_data_req(q["slot"], q["seq"], q["maxseg"], q["curseg"], data,
                                 q["cmd"], q["trans"])
    elif st == last.DATA_RSP:
        q = last.dec_data_rsp(rb)
        data = q["data"]
        if lad.msg_type(data) == lad.PARAM_RSP:
            d = lad.dec_param_rsp(data)
            pad = len(data) - len(lad.enc_param_rsp(d["status"], d["params"]))
            data = lad.enc_param_rsp(d["status"], d["params"]) + bytes(pad)
        body = last.enc_data_rsp(q["slot"], q["seq"], q["maxseg"], q["curseg"], data)
    elif st == last.DISC_REQ:
        body = last.enc_disc(last.dec_disc(rb)["reason"])
    elif st == last.DISC_RSP:
        d = last.dec_disc(rb)
        body = last.enc_disc(d["reason"], d["desc"])
    return pk(last.enc_run(st, r["dst_asb"], r["appref"], body, r["mode"]))


MASK = {"rating", "sid"}


def canon(m):
    """Comparable form of a server message: fields that depend on load,
    free space, data or local ids are left out."""
    h = last.unpack(m)
    t, b = h["type"], h["body"]
    out = [last.MSG_NAMES[t], h["dst_cir"], h["flags"]]
    if t == last.STACK:
        out.append(sorted(last.dec_start(b).items()))
    elif t == last.STOP:
        out.append(b)
    elif t == last.SOLICIT_RSP:
        d = last.dec_solicit(b)
        lt = lad.msg_type(d["desc"])
        q = lad.dec_solicit_rsp(d["desc"]) if lt == lad.SOLICIT_RSP else {}
        q["params"] = [(c, v if c == lad.SR_ACCESS else len(v)) for c, v in q.get("params", [])]
        out += [d["flags"], d["rating"], d["incarnation"], d["ver"], d["low"], d["high"],
                d["seq"], sorted((k, v) for k, v in q.items() if k not in MASK)]
    else:
        r = last.dec_run(b)
        out += [last.RUN_NAMES[r["subtype"]], r["dst_asb"], r["appref"], U16(m, 0)]
        if r["subtype"] == last.CONNECT_RSP:
            q = last.dec_connect_rsp(r["body"])
            c = lad.dec_connect_rsp(q["data"])
            c["params"] = [(k, v if k not in (lad.CR_RATING, lad.CR_FREE, lad.CR_QUOTA)
                            else len(v)) for k, v in c["params"]]
            out += [q["segsize"], q["max_slots"], q["service"], sorted(c.items())]
        elif r["subtype"] == last.DATA_RSP:
            q = last.dec_data_rsp(r["body"]) if len(r["body"]) >= 8 else {}
            data = r["body"][8:]
            out += [r["body"][:4]]
            if r["body"][3] == 1 and data[:1] == bytes([lad.PARAM_RSP]):
                out.append(lad.dec_param_rsp(data))
            elif r["body"][3] == 1:
                out.append(data[:8])
        else:
            out.append(r["body"])
    return repr(out)


class Reference(unittest.TestCase):
    """Frames captured from an InfoServer 150 (testdata/is150_session.txt)."""

    def test_decode_reencode(self):
        n = 0
        for d, mc, ln, m, whole in ref_frames():
            if not whole:
                continue
            h = last.unpack(m)
            if h["type"] == last.SOLICIT_REQ and lad.msg_type(last.dec_solicit(h["body"])
                                                              ["desc"]) == lad.SUMMARY_REQ:
                continue          # the capture client's own guess at this message
            self.assertEqual(reencode(m).hex(), m.hex())
            n += 1
        self.assertGreater(n, 80)

    def test_replay_matches_infoserver(self):
        """Our server's answers to the captured client messages, against
        the InfoServer's answers."""
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        kit = os.path.join(tmp.name, "kit")
        os.makedirs(kit)
        for name, blocks in (("VXT021KT10.SYS", 9886), ("VXTEX020A.SYS", 2382),
                             ("VXT_V2_1.FNT", 15432)):
            with open(os.path.join(kit, name), "wb") as f:
                f.truncate(blocks * 512)
        for name, text in (("VXT.PWD", b"*" * 180), ("VXT_G_.XRM", b"Vxt.a: 1Vxt.b: 2"),
                           ("VXT_VER_021.DAT", b"Vxt.vxt_loader: VXTLDR.SYS")):
            with open(os.path.join(kit, name), "wb") as f:
                f.write(text)
        a = infoserver.parser().parse_args(["--kit", kit, "--pagedir",
                                            os.path.join(tmp.name, "pages")])
        infoserver.log = lambda *x: None
        disk, srv, _, _, _ = infoserver.build(a, REF_SRV)
        srv.log = disk.log = lambda *x: None
        srv.incarnation, srv.cir_base = 1, 4
        t = 1000.0
        ours, theirs = [], []
        asb = 0
        for d, mc, ln, m, whole in ref_frames():
            if d == "S":
                theirs.append(canon(m + bytes(ln - len(m))))
                continue
            if not whole:      # write request cut in the capture: refill its data
                h = last.unpack(m + bytes(ln - len(m)))
                r = last.dec_run(h["body"])
                q = last.DATA_REQ_B.unpack_from(r["body"])
                w = lad.dec_data_req(r["body"][8:])
                data = lad.enc_data_req(w["type"], w["lbn"], w["count"], bytes(w["count"]))
                m = last.pack(0, h["node"], last.enc_run(0, r["dst_asb"], r["appref"],
                              last.enc_data_req(*q[:4], data, q[4], q[5])), h["dst_cir"])
            h = last.unpack(m)
            if h["type"] == last.RUN and U16(h["body"], 2):
                # the InfoServer's ASB id (4) -> ours
                r = last.dec_run(h["body"])
                m = last.pack(0, h["node"], last.enc_run(r["subtype"], asb, r["appref"],
                                                         r["body"]), h["dst_cir"])
            srv.receive(last.eth(last.MCAST if mc else REF_SRV, REF_CLI, m), t)
            t += 6
            srv.tick(t)
            for f in srv.poll(t):
                ours.append(canon(f[14:]))
                r = last.unpack(f[14:])
                if r["type"] == last.RUN and r["body"][0] == last.CONNECT_RSP:
                    asb = U16(r["body"], 8)
        self.assertEqual(sorted(ours), sorted(theirs))


if __name__ == "__main__":
    unittest.main()
