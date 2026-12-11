#!/usr/bin/env python3
"""Unit test for vxtboot.py: plays the ROM's side of a MOP load with
constructed frames, and the system image's BOOTP, RARP, LASTport and
TFTP requests.  Uses VXTLDR021.SYS from VXT_FILES if set, else a
synthetic VMS image.   python3 test_vxtboot.py"""
import argparse
import os
import signal
import socket
import struct
import sys
import tempfile
import threading
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vxtboot as vb  # noqa: E402
import vxtfonts  # noqa: E402

ME = bytes.fromhex("02000000aa01")
VXT = bytes.fromhex("08002b112233")
MCAST = bytes.fromhex("ab0000010000")


def vms_image(body, xfer=0x80000000):
    h = bytearray(b"\xff" * 512)
    h[0:0xB0] = bytes(0xB0)
    struct.pack_into("<HH", h, 0, 0xB0, 0x30)
    h[16] = 1
    struct.pack_into("<I", h, 0x30, xfer)
    struct.pack_into("<HHI", h, 0xB0, 0x10, len(body) // 512, 0x00400000)
    return bytes(h) + body


def rpr(dst, name, bufsz=None, trans=vb.ETHER):
    m = bytes([vb.C_RPR, 0x25, 4, 0, len(name)]) + name.encode() + bytes([0])
    if bufsz:
        m += struct.pack("<HBH", 401, 2, bufsz)
    m += b"\0\0"
    return vb.frame(dst, VXT, m, trans)


def rml(num, trans=vb.ETHER):
    return vb.frame(ME, VXT, bytes([vb.C_RML, num, 0]), trans)


class T(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        real = os.path.join(os.environ.get("VXT_FILES", ""), "VXTLDR021.SYS")
        if os.environ.get("VXT_FILES") and os.path.isfile(real):
            self.img = open(real, "rb").read()
        else:
            self.img = vms_image(bytes((i * 7) & 0xFF for i in range(512 * 9)))
        open(os.path.join(self.tmp.name, "VXTLDR021.SYS"), "wb").write(self.img)
        self.logs = []
        self.srv = vb.MopServer(self.tmp.name, ME, {}, lambda *a: self.logs.append(a))

    def tearDown(self):
        self.tmp.cleanup()

    def boot(self, trans, bufsz=None, drop=()):
        r = self.srv.handle(rpr(MCAST, "VXTLDR", bufsz, trans))
        self.assertEqual(len(r), 1)
        p = vb.parse(r[0])
        self.assertEqual(p[0], trans)
        self.assertEqual(p[1], VXT)
        self.assertEqual(p[3], bytes([vb.C_ASV]))
        out = self.srv.handle(rpr(ME, "VXTLDR", bufsz, trans))
        mem = {}
        num = 0
        while True:
            self.assertEqual(len(out), 1)
            f = out[0]
            self.assertGreaterEqual(len(f), 60)
            self.assertLessEqual(len(f), 1514)
            m = vb.parse(f)[3]
            self.assertEqual(m[1], num)
            if m[0] == vb.C_MLD:
                addr = struct.unpack_from("<I", m, 2)[0]
                mem[addr] = m[6:]
            else:
                self.assertEqual(m[0], vb.C_PLT)
                xfer = struct.unpack("<I", m[-4:])[0]
                break
            if num in drop:          # lost block: ROM asks again
                drop = tuple(d for d in drop if d != num)
                out = self.srv.handle(rml(num, trans))
                continue
            num = (num + 1) & 0xFF
            out = self.srv.handle(rml(num, trans))
        self.assertEqual(self.srv.handle(rml((num + 1) & 0xFF, trans)), [])
        data = b"".join(mem[a] for a in sorted(mem))
        self.assertEqual(sorted(mem)[0], 0)
        return data, xfer, max(len(v) for v in mem.values())

    def test_ether(self):
        data, xfer, bs = self.boot(vb.ETHER, drop=(1, 3))
        self.assertEqual(data, self.img[512:])
        self.assertEqual(xfer, 0)
        self.assertEqual(bs, 1492)

    def test_8023_bufsz(self):
        data, _, bs = self.boot(vb.IEEE8023, bufsz=1030)
        self.assertEqual(data, self.img[512:])
        self.assertEqual(bs, 992)

    def test_not_found(self):
        self.assertEqual(self.srv.handle(rpr(MCAST, "VXTLDR1")), [])
        self.assertTrue(any("NOT FOUND" in str(a) for a in self.logs))

    def test_anon(self):
        self.srv.anon = "VXTLDR021.SYS"
        self.assertEqual(len(self.srv.handle(rpr(MCAST, ""))), 1)
        with mock.patch.object(vb, "TERMS", {}):
            self.assertEqual(self.srv.handle(rpr(MCAST, "")), [])

    def test_map(self):
        self.srv.maps = {"VXTLDR1": "VXTLDR021.SYS"}
        self.assertEqual(len(self.srv.handle(rpr(MCAST, "VXTLDR1"))), 1)

    def test_find_file(self):
        d = self.tmp.name
        self.assertTrue(vb.find_file(d, "vxtldr021.sys", {}).endswith("VXTLDR021.SYS"))
        self.assertTrue(vb.find_file(d, "/tftpboot/VXTLDR", {}).endswith("VXTLDR021.SYS"))
        self.assertIsNone(vb.find_file(d, "VXTLDR1", {}))

    def test_bootp(self):
        req = bytearray(300)
        req[0] = 1
        req[28:34] = VXT
        r, what = vb.bootp_reply(bytes(req), self.tmp.name, {}, "VXTLDR")
        self.assertEqual(r[108:121], b"VXTLDR021.SYS")
        self.assertEqual(r[16:20], bytes([10, 0, 9, 2]))

    def test_bootp_address_only(self):
        req = bytearray(300)
        req[0] = 1
        req[4:8] = b"\x12\x34\x56\x78"
        req[28:34] = VXT
        r, what = vb.bootp_reply(bytes(req), self.tmp.name, {}, "NOSUCH")
        self.assertEqual(r[0], 2)
        self.assertEqual(r[4:8], b"\x12\x34\x56\x78")
        self.assertEqual(r[16:20], bytes([10, 0, 9, 2]))
        self.assertEqual(r[20:24], bytes([10, 0, 9, 1]))
        self.assertEqual(r[28:34], VXT)
        self.assertEqual(r[108], 0)
        self.assertEqual(r[236:246], b"\x63\x82\x53\x63\x01\x04\xff\xff\xff\x00")
        self.assertIsNone(vb.bootp_reply(bytes(req[:200]), self.tmp.name, {}, "")[0])

    def test_rarp(self):
        arp = struct.pack(">HHBBH", 1, 0x0800, 6, 4, 3) + VXT + bytes(4) + VXT + bytes(4)
        req = b"\xff" * 6 + VXT + b"\x80\x35" + arp
        r = vb.rarp_reply(req + bytes(60 - len(req)), ME)
        self.assertEqual(len(r), 60)
        self.assertEqual(r[0:6], VXT)
        self.assertEqual(r[6:12], ME)
        self.assertEqual(r[12:14], b"\x80\x35")
        self.assertEqual(struct.unpack_from(">HHBBH", r, 14), (1, 0x0800, 6, 4, 4))
        self.assertEqual(r[22:28], ME)
        self.assertEqual(r[28:32], bytes([10, 0, 9, 1]))
        self.assertEqual(r[32:38], VXT)
        self.assertEqual(r[38:42], bytes([10, 0, 9, 2]))
        reply = req[:20] + b"\x00\x04" + req[22:]
        self.assertIsNone(vb.rarp_reply(reply, ME))          # not a request
        self.assertIsNone(vb.rarp_reply(req[:6] + ME + req[12:], ME))  # our own

    def test_last_solicit(self):
        body = (bytes([3, 1, 3, 3, 1, 6]) + b"VXT123" + bytes(10) + b"\x01\x02\x03\x04"
                + struct.pack("<HHH", 1, 0, 0x55) + bytes([9]) + b"VXT$FONTS"
                + struct.pack("<H", 2) + b"\xab\xcd")
        hdr = struct.pack("<HBBH", 16 + len(body), 6, 0, 0) + VXT + bytes(4)
        f = MCAST + VXT + b"\x80\x41" + hdr + body
        d = vb.last_parse(f)
        self.assertEqual(d["name"], "Solicit Request")
        self.assertEqual(d["node"], "VXT123")
        self.assertEqual(d["class"], 1)
        self.assertEqual(d["service"], "VXT$FONTS")
        self.assertEqual(d["descriptor"], b"\xab\xcd")
        self.assertIn("'VXT$FONTS'", vb.last_text(d))
        run = MCAST + VXT + b"\x80\x41" + struct.pack("<HBBH", 20, 0, 0, 0) + VXT + bytes(8)
        d = vb.last_parse(run)
        self.assertEqual(d["name"], "Run")
        self.assertNotIn("service", d)
        self.assertIsNone(vb.last_parse(f[:12] + b"\x60\x04" + f[14:]))

    def test_tftp_path(self):
        d = self.tmp.name
        os.makedirs(os.path.join(d, "vxt", "fonts", "misc"))
        fd = os.path.join(d, "vxt", "fonts", "misc", "fonts.dir")
        open(fd, "w").write("0\n")
        self.assertEqual(vb.tftp_path(d, "/vxt/fonts/misc/fonts.dir", {}), fd)
        self.assertEqual(vb.tftp_path(d, "/tftpboot/vxt/fonts/misc/fonts.dir", {}), fd)
        self.assertEqual(vb.tftp_path(d, "fonts.dir", {}), None)
        self.assertIsNone(vb.tftp_path(d, "../etc/passwd", {}))
        self.assertTrue(vb.tftp_path(d, "/x/VXTLDR", {}).endswith("VXTLDR021.SYS"))
        open(os.path.join(d, "fonts.dir"), "w").write("0\n")
        self.assertEqual(vb.tftp_path(d, "fonts.dir", {}), os.path.join(d, "fonts.dir"))
        self.assertIsNone(vb.tftp_path(d, "/vxt/fonts/dec/fonts.dir", {}))
        self.assertIsNone(vb.tftp_path(d, "/vxt/fonts/misc/fonts.alias", {}))
        self.assertEqual(vb.tftp_rrq(b"\0\x01vxtterminals.xrm\0octet\0"),
                         ("vxtterminals.xrm", "octet"))
        self.assertIsNone(vb.tftp_rrq(b"\0\x02x\0octet\0"))
        self.assertEqual(vb.netascii(b"a\nb\rc"), b"a\r\nb\r\0c")

    def tftp_get(self, name, mode="octet", drop=()):
        """Run tftp_send on loopback against a client that drops the
        listed block numbers once; returns (result, data, error)."""
        srv = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        cli = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        srv.bind(("127.0.0.1", 0))
        cli.bind(("127.0.0.1", 0))
        cli.settimeout(5)
        res = []
        t = threading.Thread(target=lambda: res.append(vb.tftp_send(
            srv, self.tmp.name, {}, cli.getsockname(), name, mode,
            lambda *a: self.logs.append(a), wait=0.2)))
        t.start()
        data, err, drop = b"", None, set(drop)
        while True:
            m, peer = cli.recvfrom(600)
            op, n = struct.unpack("!HH", m[:4])
            if op == 5:
                err = n
                break
            if n in drop:
                drop.discard(n)
                continue
            data += m[4:]
            cli.sendto(struct.pack("!HH", 4, n), peer)
            if len(m) < 516:
                break
        t.join(5)
        srv.close()
        cli.close()
        return res[0], data, err

    def test_tftp_send(self):
        ok, data, err = self.tftp_get("VXTLDR021.SYS", drop=(2,))
        self.assertTrue(ok)
        self.assertEqual(data, self.img)
        open(os.path.join(self.tmp.name, "vxtterminals.xrm"), "wb").write(b"Vxt.a: 1\n")
        self.assertEqual(self.tftp_get("vxtterminals.xrm", "netascii")[1], b"Vxt.a: 1\r\n")
        ok, data, err = self.tftp_get("vxt08002b112233.xrm")
        self.assertFalse(ok)
        self.assertEqual(err, 1)

    def test_truncated_401(self):
        m = bytes([vb.C_RPR, 0x25, 4, 0, 6]) + b"VXTLDR\0" + struct.pack("<HB", 401, 2) + b"\x01"
        f = vb.frame(MCAST, VXT, m, vb.ETHER)[:16 + len(m)]
        self.assertEqual(len(self.srv.handle(f)), 1)

    def test_small_bufsz_refused(self):
        self.assertEqual(self.srv.handle(rpr(ME, "VXTLDR", 8, vb.IEEE8023)), [])
        self.assertTrue(any("too small" in str(a) for a in self.logs))
        self.assertEqual(self.srv.loads, {})

    def test_check_dir(self):
        with self.assertRaises(SystemExit) as e:
            vb.check_dir(os.path.join(self.tmp.name, "nope"))
        self.assertIn("no such directory", str(e.exception))
        vb.check_dir(self.tmp.name)
        self.assertIsNone(vb.find_file(os.path.join(self.tmp.name, "nope"), "VXTLDR", {}))

    def test_tftp_symlink_escape(self):
        d = self.tmp.name
        out = tempfile.TemporaryDirectory()
        self.addCleanup(out.cleanup)
        open(os.path.join(out.name, "secret"), "w").write("x")
        os.symlink(out.name, os.path.join(d, "l"))
        os.symlink(os.path.join(out.name, "secret"), os.path.join(d, "s.xrm"))
        self.assertIsNone(vb.tftp_path(d, "l/secret", {}))
        self.assertIsNone(vb.tftp_path(d, "/l/secret", {}))
        os.makedirs(os.path.join(d, "sub"))
        os.symlink(out.name, os.path.join(d, "sub", "l"))
        self.assertIsNone(vb.tftp_path(d, "sub/l/secret", {}))
        # a linked file in the served tree is the operator's choice
        self.assertEqual(vb.tftp_path(d, "s.xrm", {}), os.path.join(d, "s.xrm"))

    def test_bootp_long_name(self):
        name = "V" * 140 + ".SYS"
        open(os.path.join(self.tmp.name, name), "wb").write(b"x")
        req = bytearray(300)
        req[0] = 1
        r, what = vb.bootp_reply(bytes(req), self.tmp.name, {"X": name}, "X")
        self.assertEqual(len(r), 300)
        self.assertEqual(r[108], 0)
        self.assertEqual(r[236:240], b"\x63\x82\x53\x63")

    def test_tftp_write_refused(self):
        self.assertEqual(vb.tftp_reject(b"\0\x02x\0octet\0"),
                         b"\0\x05\0\x02write not supported\0")
        self.assertIsNone(vb.tftp_reject(b"\0\x01x\0octet\0"))

    def test_link_reopen(self):
        class Raw:
            def __init__(self, fail):
                self.fail, self.closed = fail, False

            def recvfrom(self, n):
                if self.fail:
                    raise OSError(100, "Network is down")
                return b"\xff" * 6 + VXT + b"\x60\x04" + bytes(46), ("tap0", 4, 0)

            def send(self, f):
                raise OSError(19, "No such device")

            def close(self):
                self.closed = True

        class Ip:
            def __init__(self, iface, root, maps, bootfile, me):
                self.me, self.socks, self.closed = me, [], False

            def close(self):
                self.closed = True

        raws = [Raw(True), Raw(False)]
        macs = [ME, VXT]
        logs = []
        with mock.patch.object(vb, "raw_socket", lambda i, mr: raws.pop(0)), \
                mock.patch.object(vb, "read_mac", lambda i: macs.pop(0)), \
                mock.patch.object(vb, "iface_exists", lambda i: True), \
                mock.patch.object(vb, "IpServices", Ip), \
                mock.patch.object(vb.time, "sleep", lambda t: None):
            link = vb.Link("tap0", (self.tmp.name, {}, "VXTLDR"), logf=logs.append)
            old, oldip = link.raw, link.ip
            self.assertIsNone(link.recv())
            self.assertTrue(old.closed and oldip.closed)
            self.assertEqual(link.me, VXT)
            self.assertEqual(link.ip.me, VXT)
            self.assertIsNotNone(link.recv())
            link.send(b"x")
            self.assertTrue(any("No such device" in t for t in logs))

    def test_signals_stop(self):
        old = {s: signal.getsignal(s) for s in (signal.SIGTERM, signal.SIGHUP)}
        try:
            vb.stop_on_signals()
            for s in old:
                with self.assertRaises(KeyboardInterrupt):
                    os.kill(os.getpid(), s)
        finally:
            for s, h in old.items():
                signal.signal(s, h)

    def test_fonts_bad_directory(self):
        d = bytearray(b"VXT 2000 Font File Format V2.0".ljust(64, b"\0"))
        struct.pack_into("<I", d, 4, 64)
        d += (b"../../evil.pcf.Z x\nzz.pcf.Z y\n40.pcf.Z z\nffffffff.pcf.Z w\n"
              b"ffffff.pcf.Z v\0")
        out = os.path.join(self.tmp.name, "fonts")
        good, keep, bad = vxtfonts.unpack(bytes(d), out)
        self.assertEqual((good, keep), (set(), []))
        self.assertEqual(len(bad), 4)
        self.assertEqual(os.listdir(out), ["fonts.dir"])
        self.assertFalse(os.path.exists(os.path.join(self.tmp.name, "evil.pcf")))
    def test_lan_terminals(self):
        two = b"\x08\x00\x2b\x00\x00\x02"
        other = b"\x02\x11\x22\x33\x44\x55"
        terms = {VXT: "192.168.1.81", two: "192.168.1.82"}
        def bootp(m):
            req = bytearray(300)
            req[0] = 1
            req[28:34] = m
            return vb.bootp_reply(bytes(req), self.tmp.name, {}, "VXTLDR")[0]
        def rarp(m):
            arp = struct.pack(">HHBBH", 1, 0x0800, 6, 4, 3) + m + bytes(4) + m + bytes(4)
            f = b"\xff" * 6 + m + b"\x80\x35" + arp
            return vb.rarp_reply(f + bytes(60 - len(f)), ME)
        with mock.patch.object(vb, "TERMS", terms), mock.patch.object(vb, "SRV", "192.168.1.10"):
            self.assertEqual(bootp(VXT)[16:20], bytes([192, 168, 1, 81]))
            self.assertEqual(bootp(two)[16:20], bytes([192, 168, 1, 82]))
            self.assertEqual(bootp(two)[20:24], bytes([192, 168, 1, 10]))
            self.assertIsNone(bootp(other))
            self.assertEqual(rarp(two)[38:42], bytes([192, 168, 1, 82]))
            self.assertIsNone(rarp(other))

    def test_lan_args(self):
        ap = argparse.ArgumentParser()
        vb.lan_args(ap)
        with mock.patch.object(vb, "TERMS", None), mock.patch.object(vb, "SRV", vb.SRV), \
                mock.patch.object(vb, "ADD_SRV", True):
            vb.lan_check(ap, ap.parse_args(["--lan", "192.168.1.10", "--terminal",
                                            "08-00-2B-05-06-07=192.168.1.81"]))
            self.assertEqual(vb.TERMS, {bytes.fromhex("08002b050607"): "192.168.1.81"})
            self.assertFalse(vb.ADD_SRV)
            with mock.patch("sys.stderr"), self.assertRaises(SystemExit):
                vb.lan_check(ap, ap.parse_args(["--terminal", "08002B050607=192.168.1.81"]))
            with mock.patch("sys.stderr"), self.assertRaises(SystemExit):
                vb.lan_check(ap, ap.parse_args(["--lan", "192.168.1.10", "--terminal", "nonsense"]))

    def test_frame_errors_logged(self):
        class Bad:
            def handle(self, f):
                raise ValueError("boom")
        logs = []
        with mock.patch.object(vb, "log", lambda *a: logs.append(a)):
            vb.serve_frame(rpr(ME, "VXTLDR"), Bad(), None, set())
            ip = object.__new__(vb.IpServices)
            ip.bs = mock.Mock()
            ip.bs.recvfrom.side_effect = OSError(100, "Network is down")
            ip.ts = None
            ip.handle([ip.bs])
            tftp = vb.TftpServer("vxtnone0", self.tmp.name, {})
            tftp.busy.add(("10.0.9.2", 1))
            tftp.run(("10.0.9.2", 1), "x", "octet")
        self.assertIn("boom", str(logs[0]))
        self.assertIn("Network is down", str(logs[1]))
        self.assertIn("failed", str(logs[2]))
        self.assertEqual(tftp.busy, set())


if __name__ == "__main__":
    unittest.main()
