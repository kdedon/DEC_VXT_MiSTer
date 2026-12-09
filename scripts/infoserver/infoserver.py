#!/usr/bin/env python3
"""DEC InfoServer emulator for the VXT 2000: LASTport/Disk virtual disks
plus the MOP load of the VXTLDR secondary loader.

    sudo python3 infoserver.py --if eth0 --kit KIT --pagedir PAGES

serves VXTLDR021.SYS by MOP, VXT.SYS/VXT021.SYS (VXT021KT10.SYS) and
VXTEX.SYS/VXTEX020.SYS (VXTEX020A.SYS) in name space 8, VXT_V2_1.FNT and
VXT.PWD, and creates page files (VXT$PAGEFILE_<mac>, name space 10) and
other client-created services as sparse files under PAGES, with
VXT.PWD and the work group and terminal files writable there.  More
services: --config FILE or --service "NAME NAMESPACE ro|rw FILE".
--ip adds BOOTP/RARP/TFTP from vxtboot.py (10.0.9.1 on the interface;
for tap0 or an isolated segment).  Needs root (raw sockets).  The
interface is reopened when it goes away and returns (a core reload).
"""
import argparse
import os
import select
import socket
import struct
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, "..", "mister"))
import lad  # noqa: E402
import last  # noqa: E402
import vxtboot as vb  # noqa: E402

log = vb.log


def group_mcast(code):
    """LASTport work group multicast address (LASTport spec Table 3-1)."""
    return bytes.fromhex("09002b04") + struct.pack("<H", code)


def build(a, me):
    services = []
    if a.kit:
        services += lad.kit_services(a.kit)
    if a.config:
        services += lad.load_config(a.config)
    for s in a.service:
        services.append(lad.parse_service_line(s, os.getcwd()))
    for s in services:
        if not os.path.isfile(s.path):
            sys.exit("service %s: %s not found" % (s.name, s.path))
        if s.writable and not os.access(s.path, os.W_OK):
            sys.exit("service %s: %s is not writable" % (s.name, s.path))
    disk = lad.DiskServer(me, services, a.pagedir, a.rating, a.page_quota, a.page_limit,
                          a.page_timeout, log, a.workgroup, a.open_group,
                          a.terminal_files, not a.read_only_password)
    disk.restore(time.time())
    srv = last.Server(me, disk, a.name, a.rating, gap=a.gap_us / 1e6,
                      force_checksum=a.checksum, logf=log)
    srv.groups = [group_mcast(a.group)]
    mopdir = a.mop_dir or a.kit
    maps = vb.parse_maps(a.map)
    if mopdir and "VXTLDR1" not in maps and os.path.isfile(os.path.join(mopdir, "VXTLDR021.SYS")):
        maps["VXTLDR1"] = "VXTLDR021.SYS"
    anon = a.mop_default if a.mop_default is not None else (
        maps.get("VXTLDR1") or "VXTLDR")
    mop = vb.MopServer(mopdir, me, maps, log, anon or None) if mopdir and not a.no_mop else None
    if mop:
        # An InfoServer's Parameter Load carries only host name and address.
        mop.host, mop.clock = disk.server.encode(), False
    return disk, srv, mop, mopdir, maps


def parser():
    ap = argparse.ArgumentParser(description="DEC InfoServer emulator (LASTport/Disk, MOP)")
    ap.add_argument("--if", dest="iface", default="eth0", help="interface (eth0, tap0, ...)")
    ap.add_argument("--kit", help="VXT V2.1 kit directory: default services and MOP files")
    ap.add_argument("--config", help="service table: lines 'NAME NAMESPACE ro|rw FILE'")
    ap.add_argument("--service", action="append", default=[], metavar="'NAME NS MODE FILE'",
                    help="one more service (NS a number or *)")
    ap.add_argument("--pagedir", help="writable directory for page files and created services")
    ap.add_argument("--page-quota", type=int, default=131072,
                    help="largest created service, blocks (default 64 MB)")
    ap.add_argument("--page-limit", type=int, help="total for created services, blocks")
    ap.add_argument("--page-timeout", type=int, default=60,
                    help="minutes before an unconnected page file is deleted when the "
                         "client gives no timeout")
    ap.add_argument("--workgroup", default="",
                    help="work group of new terminals (default: Unregistered Terminals)")
    ap.add_argument("--open-group", action="store_true",
                    help="new work group file lets terminals save settings and create "
                         "their terminal files without the configuration manager")
    ap.add_argument("--read-only-password", action="store_true",
                    help="serve the kit's VXT.PWD read-only (the VXT Manager password "
                         "check then fails)")
    ap.add_argument("--terminal-files", action="store_true",
                    help="make an empty terminal file for a terminal that has none "
                         "(else create it with the configuration manager)")
    ap.add_argument("--rating", type=int, default=65535, help="service rating (0-65535)")
    ap.add_argument("--group", type=int, default=0, help="LASTport work group (0-1023)")
    ap.add_argument("--name", help="server name (default LAD_<MAC>)")
    ap.add_argument("--checksum", action="store_true", help="require LAST checksums")
    ap.add_argument("--gap-us", type=int, default=0,
                    help="minimum gap between data frames to one client, microseconds")
    ap.add_argument("--no-mop", action="store_true", help="leave MOP to another server")
    ap.add_argument("--mop-default", metavar="FILE",
                    help="MOP file for a request with no name (default the VXT loader; "
                         "'' for none)")
    ap.add_argument("--mop-dir", help="MOP load directory (default --kit)")
    ap.add_argument("--map", action="append", default=[], metavar="NAME=FILE",
                    help="MOP: serve FILE for NAME (default VXTLDR1=VXTLDR021.SYS)")
    ap.add_argument("--ip", action="store_true",
                    help="also BOOTP/RARP/TFTP (adds %s/24 to the interface)" % vb.SRV)
    vb.lan_args(ap)
    ap.add_argument("-v", "--verbose", action="store_true", help="log every LAST frame")
    return ap


def follow_mac(link, disk, srv, mop):
    """Give the servers the interface's address after a reopen."""
    disk.node = srv.me = link.me
    if mop:
        mop.me = link.me


def main():
    ap = parser()
    a = ap.parse_args()
    if not (a.kit or a.config or a.service):
        ap.error("give --kit, --config or --service")
    for d, what in ((a.kit, "--kit"), (a.mop_dir, "--mop-dir")):
        if d:
            vb.check_dir(d, what)
    vb.lan_check(ap, a)
    if a.lan:
        a.ip = True
    if not vb.iface_exists(a.iface):
        log("waiting for " + a.iface)
        while not vb.iface_exists(a.iface):
            time.sleep(1)
    me = vb.iface_mac(a.iface)
    disk, srv, mop, mopdir, maps = build(a, me)

    vb.stop_on_signals()
    # all multicast: LAST groups, MOP
    link = vb.Link(a.iface, (mopdir or ".", maps, "VXTLDR") if a.ip else None, mr=2, logf=log)
    follow_mac(link, disk, srv, mop)
    log("InfoServer %s on %s %s, work group %d" % (disk.server, a.iface, vb.mac(link.me),
                                                   a.group))
    for s in disk.services:
        log("  %-24s ns %-3s %s %6d blocks  %s" % (s.name, "*" if s.ns is None else s.ns,
                                                  "rw" if s.writable else "ro", s.blocks, s.path))
    if a.pagedir:
        log("  created services in %s, %d blocks free" % (a.pagedir, disk.free_blocks()))
    if mop:
        log("  MOP from %s" % os.path.abspath(mopdir))

    def send(f):
        if a.verbose and f[12:14] == b"\x80\x41":
            verbose(f)
        link.send(f)

    srv.advertise(time.time())
    next_tick = 0.0
    try:
        while True:
            now = time.time()
            try:
                for f in srv.poll(now):
                    send(f)
                if now >= next_tick:
                    next_tick = now + 1.0
                    srv.tick(now)
            except Exception as e:
                log("timer: %r" % e)
            due = srv.next_due()
            wait = max(0.0, min(next_tick, due if due is not None else next_tick) - time.time())
            rd, _, _ = select.select(link.socks(), [], [], wait)
            if link.raw in rd:
                f = link.recv()
                follow_mac(link, disk, srv, mop)
                if f is not None:
                    serve_frame(f, a, srv, mop, link, send)
            if link.ip:
                link.ip.handle(rd)
    except KeyboardInterrupt:
        pass
    finally:
        link.close()


def serve_frame(f, a, srv, mop, link, send):
    """Handle one received frame; an error is logged, not raised."""
    try:
        frame_in(f, a, srv, mop, link, send)
    except Exception as e:
        log("frame from %s: %r" % (vb.mac(f[6:12]), e))


def frame_in(f, a, srv, mop, link, send):
    et = struct.unpack_from(">H", f, 12)[0]
    if et == last.ETYPE:
        if a.verbose:
            verbose(f)
        srv.receive(f, time.time())
        for r in srv.poll(time.time()):
            send(r)
    elif mop and vb.parse(f) is not None:
        for r in mop.handle(f):
            send(r)
    elif link.ip and et == vb.RARP:
        link.ip.rarp(f, send)


def verbose(f):
    try:
        h = last.unpack(f[14:])
    except last.Bad as e:
        log("LAST from %s: %s" % (vb.mac(f[6:12]), e))
        return
    t = last.MSG_NAMES[h["type"]] if h["type"] < 8 else str(h["type"])
    extra = ""
    if h["type"] == last.RUN and len(h["body"]) >= 8:
        st = h["body"][0]
        extra = " " + (last.RUN_NAMES[st] if st < 8 else str(st))
    log("LAST %s%s from %s to %s len %d: %s" % (t, extra, vb.mac(f[6:12]), vb.mac(f[0:6]),
                                                len(h["body"]) + 16,
                                                f[14:14 + len(h["body"]) + 16].hex()))


if __name__ == "__main__":
    socket.setdefaulttimeout(None)
    main()
