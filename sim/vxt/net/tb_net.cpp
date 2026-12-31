// tb_net.cpp - the KA49's Ethernet: registers, a driver on random descriptor
// lists, the frame ring's other side, another device's DMA. Every frame,
// status and byte of memory is compared; memory in full at the end of each
// round. Any FAIL line fails the run. +seed=N +rounds=N +v
#include "Vnet_tb.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <cstdarg>
#include <deque>
#include <vector>
typedef uint8_t u8; typedef uint32_t u32; typedef uint64_t u64;
typedef std::vector<u8> Fr;
static Vnet_tb *t; static u64 cyc; static int fails, verb;
static u64 rs = 88172645463325252ull;
static u32 rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs >> 20; }
static u32 rn(u32 n) { return rnd() % n; }
static void fail(const char *f, ...) {
	va_list v; va_start(v, f); printf("FAIL %llu: ", (unsigned long long)cyc); vprintf(f, v); printf("\n"); va_end(v);
	if (++fails > 12) { printf("FAILED\n"); exit(1); }
}
#define CK(c, ...) do { if (!(c)) fail(__VA_ARGS__); } while (0)

// ------------------------------------------------ memory, shadow, the DMA port
static const u32 MEM = 0x100000, OTH = 0x80000;
static u8 mem[MEM], sh[MEM];
static u32 r32(u32 a) { u32 v; memcpy(&v, mem + a, 4); return v; }
static void w32(u32 a, u32 v) { memcpy(mem + a, &v, 4); memcpy(sh + a, &v, 4); }
static int slow = 6, dwait = -1, dst; static u64 ndma;
static bool o_on; static u32 o_a, o_d; static bool o_w; static u8 o_s;
// ------------------------------------------------ DDRAM and Main
static const u32 RW = 1 << 13; static u64 ddr[RW]; static const u32 BASE = 0x06080000;
static int wl, rl, rlat; static u32 wa, ra;
static bool mainup = true; static int epoch = -1; static u32 m_txrd, m_rxwr; static int mgap;
static std::deque<Fr> wire_in;                  // frames for the VAX
struct Tx { Fr f; bool opt; };
static std::deque<Tx> tx_exp; static u64 ntx, nrx, nloop, nsetup, nrst;
static void main_step() {
	if (!mainup || (ddr[0] >> 32) != 0x4D4E4554 || ddr[7] != 0x3154454E5254534Dull) return;
	if ((int)(ddr[0] & 0xFF) != epoch) {
		epoch = ddr[0] & 0xFF; m_txrd = ddr[1]; m_rxwr = ddr[4]; ddr[2] = m_txrd; ddr[3] = m_rxwr; ddr[5] = 0x80000000563412ull << 8 | 2;
		ddr[5] |= 1ull << 63; return;
	}
	if ((u32)ddr[1] != m_txrd) {
		CK((u32)ddr[1] - m_txrd <= 8, "ring: tx_wr %u, taken %u", (u32)ddr[1], m_txrd);
		u32 s = 0x200 + (m_txrd & 7) * 0x100; u32 n = ddr[s]; Fr f(n <= 1536 ? n : 0); memcpy(f.data(), &ddr[s + 1], f.size());
		while (!tx_exp.empty() && tx_exp.front().opt && tx_exp.front().f != f) tx_exp.pop_front();
		if (tx_exp.empty()) fail("ring: a frame of %u bytes nobody sent", n);
		else {
			Fr &e = tx_exp.front().f;
			if (e != f) { size_t i = 0; while (i < f.size() && i < e.size() && f[i] == e[i]) i++; fail("sent frame: %zu bytes, want %zu, differs at %zu", f.size(), e.size(), i); }
			tx_exp.pop_front(); ntx++;
		}
		ddr[2] = ++m_txrd;
	}
	if (!wire_in.empty() && m_rxwr - (u32)ddr[4] < 8 && rn(3)) {
		Fr &f = wire_in.front(); u32 s = 0xA00 + (m_rxwr & 7) * 0x100;
		for (int i = 0; i < 193; i++) ddr[s + i] = ((u64)rnd() << 32) ^ rnd();
		ddr[s] = f.size() == 1 ? (rn(2) ? 0 : 1700) : f.size(); memcpy(&ddr[s + 1], f.data(), f.size());
		ddr[3] = ++m_rxwr; wire_in.pop_front();
	}
}
static int irqd;
static void tick() {
	bool ack = false; u32 a = t->d_adr & ~3u;
	if (dst == 1) { if (!t->d_stb) dst = 0; }
	else if (t->d_stb) {
		if (dwait < 0) dwait = rn(slow) + (rn(40) == 0 ? rn(150) : 0);
		if (dwait-- == 0) { ack = true; dst = 1; dwait = -1; ndma++; }
	}
	t->d_ack = ack; t->d_err = ack && a >= MEM; t->d_rdat = t->d_err ? 0 : rnd() * 65537u;
	if (ack && a < MEM) {
		if (t->d_we) { for (int i = 0; i < 4; i++) if (t->d_sel >> i & 1) mem[a + i] = t->d_dat >> 8 * i; }
		else memcpy(&t->d_rdat, mem + a, 4);
	}
	// the other device
	if (!o_on && !t->rst && rn(30) == 0) { o_on = true; o_a = OTH + (rn(0x1000) << 2); o_w = rn(2); o_d = rnd(); o_s = 1 + rn(15); }
	t->o_stb = o_on && !t->rst; t->o_adr = o_a; t->o_we = o_w; t->o_dat = o_d; t->o_sel = o_s;
	// DDRAM
	t->nt_busy = rl > 0 || rn(4) == 0; t->nt_dout_ready = 0; t->ddr_dout = ((u64)rnd() << 32) | rnd();
	if (rl > 0) { if (rlat > 0) rlat--; else if (rn(4)) { t->nt_dout_ready = 1; t->ddr_dout = ddr[ra++ % RW]; rl--; } }
	t->clk = 0; t->eval();
	bool bw = t->nt_we && !t->nt_busy, br = t->nt_rd && !t->nt_busy; u32 na = t->nt_addr - BASE; u64 nd = t->nt_din; int bc = t->nt_burstcnt;
	if (bw && !wl) { wa = na; wl = bc; }
	if (bw) { CK(wa < RW, "DDRAM write at %x", wa); CK(t->nt_be == 0xFF, "DDRAM be"); ddr[wa++ % RW] = nd; wl--; }
	if (br) { CK(na + bc <= RW, "DDRAM read at %x", na); CK(!wl, "read in a write burst"); ra = na; rl = bc; rlat = 5 + rn(20); }
	bool oa = t->o_ack;
	if (oa && o_on) {
		if (o_w) { for (int i = 0; i < 4; i++) if (o_s >> i & 1) sh[o_a + i] = o_d >> 8 * i; }
		else { u32 v; memcpy(&v, sh + o_a, 4); CK(v == t->m_rdat, "other device read %x got %x want %x", o_a, t->m_rdat, v); }
	}
	t->clk = 1; t->eval(); cyc++;
	if (oa) o_on = false;
	if (t->bad) fail(t->bad & 0x80 ? "DMA request dropped" : "RAM entry used too early: %02x", t->bad);
	if (--mgap <= 0) { main_step(); mgap = 1 + rn(400); }
}
static void run(int n) { while (n-- > 0) tick(); }
// ------------------------------------------------ registers
static u32 rc(int n) {
	t->a = n; t->we = 0; t->be = 15; tick(); t->go = 1; t->clk = 0; t->eval(); u32 v = t->rdat; tick(); t->go = 0; run(2 + rn(3)); return v;
}
static void wc(int n, u32 v, int be = 15) {
	t->a = n; t->we = 1; t->be = be; t->d = v; tick(); t->go = 1; tick(); t->go = 0; run(2 + rn(3)); t->d = rnd(); t->we = rn(2);
}
enum { VA = 1u << 30, RVT = 1u << 29, TVT = 1u << 23, IE = 1u << 30, BL = 8u << 25, ST = 0x800, SR = 0x400, ILB = 0x100, ELB = 0x200, DC = 0x80, FC = 0x40, ALLM = 4, PROM = 2, OW = 1u << 31 };
// ------------------------------------------------ frames
static u32 crcn(const u8 *p, size_t n) { u32 c = ~0u; while (n--) { c ^= *p++; for (int k = 0; k < 8; k++) c = c & 1 ? c >> 1 ^ 0xEDB88320 : c >> 1; } return c; }
static Fr fcs(Fr f) { u32 c = ~crcn(f.data(), f.size()); for (int k = 0; k < 4; k++) f.push_back(c >> 8 * k); return f; }
// a frame from the ring as the SGEC gets it: padded to 60 bytes, its FCS
static Fr wfcs(Fr f) { if (f.size() < 60) f.resize(60, 0); return fcs(f); }
struct Filt { bool valid, hash, inv, prom, allm; u8 a[128]; } flt;
static bool passes(const Fr &f) {
	if (flt.prom || (flt.allm && (f[0] & 1))) return true;
	if (!flt.valid) return false;
	if (flt.hash) { if (!(f[0] & 1)) return !memcmp(&f[0], flt.a + 64, 6); u32 h = crcn(&f[0], 6) & 511; return flt.a[h >> 3] >> (h & 7) & 1; }
	bool inv = flt.inv && !flt.allm;
	for (int i = 0; i < 16; i++) if (!memcmp(&f[0], flt.a + 8 * i, 6)) return !inv;
	return inv;
}
static u8 pool[24][6];
static Fr mk(int n) {
	Fr f(n); for (auto &b : f) b = rnd();
	const u8 *d = pool[rn(24)]; u8 bc[6] = {255, 255, 255, 255, 255, 255}; if (rn(6) == 0) d = bc;
	if (flt.valid && !flt.hash && rn(3)) d = flt.a + 8 * rn(16);
	if (flt.valid && flt.hash && rn(3) == 0) d = flt.a + 64;
	for (int i = 0; i < 6 && i < n; i++) f[i] = d[i];
	if (n > 13 && rn(2)) { f[12] = rn(8); }
	return f;
}
static int flen() { switch (rn(8)) { case 0: return 14 + rn(50); case 1: return 1500 + rn(15); case 2: return 20 + rn(5); case 3: return 60 + rn(5); case 4: return 1514; default: return 20 + rn(400); } }
// ------------------------------------------------ the driver
static u32 csr6, rxr, txr; static int nr, nt, rp, tp, tl; static bool lb, elb, dc, holdrx;
static int bs, mode; static u32 tbp;
struct Seg { u32 want; bool last; Fr loop; }; static std::deque<Seg> txs;
static std::deque<Fr> rx_exp;
static const u32 RB = 0x10000, TB = 0x40000;
// a buffer: physical, or pages in any order behind a vector of PTEs. The entry
// after the last is not valid: nobody may read past the end.
static bool virt; static u32 rba[32], rpo[32]; static bool rva[32]; static u8 rperm[32][8];
static u32 rxpa(int i, u32 o) { if (!rva[i]) return rba[i] + o; o += rpo[i]; return RB + 0x1000 * i + 512 * rperm[i][o >> 9] + (o & 511); }
static void shuffle(u8 *q, int n) { for (int i = 0; i < n; i++) q[i] = i; for (int i = n - 1; i > 0; i--) std::swap(q[i], q[rn(i + 1)]); }
static u32 vec(u32 v, const u8 *q, u32 base, u32 len) {
	v += 4 * rn(4); int n = (len + 511) / 512; for (int i = 0; i < n; i++) w32(v + 4 * i, 1u << 31 | (rnd() & 0x3FF) << 21 | (base >> 9) + q[i]);
	w32(v + 4 * n, rnd() & 0x7FFFFFFF); return v;
}
static void rxd(int i) {
	u32 p = rxr + 16 * i, j = rnd() & 0x00FFFFFF; rva[i] = virt && rn(3);
	if (rva[i]) { rpo[i] = rn(3) ? rn(512) : 512 - (bs & 511) & 511; shuffle(rperm[i], 8); w32(p + 12, vec(0x5000 + 64 * i, rperm[i], RB + 0x1000 * i, rpo[i] + bs)); w32(p + 8, bs << 16 | rpo[i]); j |= VA | RVT; }
	else { rba[i] = RB + 0x1000 * i + rn(4); w32(p + 12, rba[i]); w32(p + 8, bs << 16 | rnd() & 0x81FF); }
	w32(p + 4, j); w32(p, OW);
}
static bool rxeq(int i, const Fr &f) { for (size_t k = 0; k < f.size() && k < (size_t)bs; k++) if (mem[rxpa(i, k)] != f[k]) return false; return true; }
static bool lossy; static int nlost; static u64 tlost, tdry, nwd;
static int isr_ti, isr_ri, isr_n;
static void rxwork() {
	while (!(r32(rxr + 16 * rp) & OW)) {
		if (rx_exp.empty()) { fail("frame received that must not: %08x", r32(rxr + 16 * rp)); return; }
		if (lossy) while (rx_exp.size() > 1 && (rx_exp.front().size() != (r32(rxr + 16 * rp) >> 16 & 0x7FFF) || !rxeq(rp, rx_exp.front()))) { rx_exp.pop_front(); nlost++; }
		Fr f = rx_exp.front(); rx_exp.pop_front(); size_t L = f.size(), done = 0; bool ce = crcn(f.data(), L) != 0xDEBB20E3, first = true, last;
		do {
			u32 p = rxr + 16 * rp; for (int i = 0; (r32(p) & OW) && i < 100000; i++) tick();
			size_t n = L - done < (size_t)bs ? L - done : bs; for (size_t k = 0; k < n; k++) sh[rxpa(rp, k)] = f[done + k]; done += n; last = done == L || dc;
			bool tlg = L > 1518; u32 w = L << 16 | (tlg || (last && ce)) << 15 | (lb ? 1 : elb ? 2 : 0) << 12 | (dc && done < L) << 10 | first << 9 | last << 8 | tlg << 7 | ((f[12] << 8 | f[13]) > 1500) << 5 | (last && ce) << 1;
			CK(r32(p) == w, "RDES0 %08x want %08x (%zu bytes)", r32(p), w, L); memcpy(sh + p, &w, 4);
			CK(!memcmp(mem + RB + 0x1000 * rp, sh + RB + 0x1000 * rp, 0x1000), "received data differ, %zu bytes, buffer %d", L, bs);
			if (fails) memcpy(mem + RB + 0x1000 * rp, sh + RB + 0x1000 * rp, 0x1000);
			rxd(rp); rp = (rp + 1) % nr; first = false;
		} while (!last);
		nrx++;
	}
}
static void txwork() {
	while (tl != tp && !(r32(txr + 16 * tl) & OW)) {
		u32 p = txr + 16 * tl; Seg s = txs.front(); txs.pop_front();
		CK(r32(p) == s.want, "TDES0 %08x want %08x", r32(p), s.want); memcpy(sh + p, &s.want, 4); tl = (tl + 1) % nt;
	}
}
static void isr() { u32 c = rc(5); if (!(c & 1)) return; isr_n++; isr_ti += c >> 1 & 1; isr_ri += c >> 2 & 1; wc(5, c); if (holdrx && rn(8)) return; rxwork(); txwork(); }
static void work(int n) { while (n-- > 0) { tick(); if (t->irq && rn(20) == 0) isr(); if (holdrx && rn(20000) == 0) { rxwork(); txwork(); } } }
static int txfree() { return (tl + nt - tp - 1) % nt; }
static void desc(u32 a, int n, u32 d1, u32 want, u32 po = 0) { u32 p = txr + 16 * tp; w32(p + 12, a); w32(p + 8, n << 16 | po); w32(p + 4, d1); Seg s = {want, true, Fr()}; txs.push_back(s); tp = (tp + 1) % nt; }
static void kick(int first) { w32(txr + 16 * first, OW); run(rn(8)); wc(1, ~0u); }
static u32 tbuf(int n) { if (tbp + n + 8 > TB + 0x30000) tbp = TB; u32 a = tbp + rn(4); tbp = (a + n + 3) & ~3u; return a; }
// n bytes into memory for descriptor tp: its xDES3, page offset, bits of xDES1
static u32 tput(const u8 *q, int n, u32 &d1, u32 &po) {
	if (!virt || !rn(3)) { u32 a = tbuf(n); memcpy(mem + a, q, n); memcpy(sh + a, q, n); po = rnd() & 0x81FF; return a; }
	po = rn(3) ? rn(512) : 512 - (n & 511) & 511; if (tbp + n + 1600 > TB + 0x30000) tbp = TB;
	u32 b = (tbp + 511) & ~511u; u8 z[8]; int np = (po + n + 511) / 512; shuffle(z, np); tbp = b + 512 * np;
	for (int k = 0; k < n; k++) { u32 o = po + k, a = b + 512 * z[o >> 9] + (o & 511); mem[a] = sh[a] = q[k]; }
	d1 |= VA | TVT; return vec(0x6000 + 64 * tp, z, b, po + n);
}
static void send(Fr f, u32 ac = 0) {
	int k = 1 + rn(4); if ((int)f.size() < k * 4) k = 1; while (txfree() < k) work(20);
	int first = tp; size_t at = 0;
	for (int i = 0; i < k; i++) {
		size_t n = i == k - 1 ? f.size() - at : 1 + rn((f.size() - at) / 2); u32 v = 0, po, a = tput(&f[at], n, v, po); at += n;
		bool l = i == k - 1; u32 w = l && lb ? (csr6 & FC ? 0x8d00 : 0x8c00) : 0;
		int me = tp; desc(a, n, (i == 0) << 26 | l << 25 | (l && rn(2)) << 24 | (i == 0 ? ac << 27 : 0) | v, w, po); if (i) w32(txr + 16 * me, OW);
	}
	Fr p = f; if (p.size() < 60) p.resize(60, 0);
	if (!lb && p.size() <= 1536) { Tx x = {p, false}; tx_exp.push_back(x); }
	if ((lb && !(csr6 & FC)) || elb) { Fr r = ac ? p : fcs(p); if (passes(r)) rx_exp.push_back(r); nloop++; }
	kick(first);
}
static void setup(bool hash, bool inv = false) {
	while (txfree() < 1) work(20);
	u32 a = 0x4000; Filt n = flt; n.valid = true; n.hash = hash; n.inv = inv;
	for (auto &b : n.a) b = rnd();
	if (hash) for (int i = 0; i < 64; i++) n.a[i] = rnd() & rnd(); else for (int i = 0; i < 16; i++) memcpy(n.a + 8 * i, pool[rn(24)], 6);
	if (hash) n.a[64] &= 0xFE;
	memcpy(mem + a, n.a, 128); memcpy(sh + a, n.a, 128); int first = tp; desc(a, 128, 2u << 28 | inv << 26 | hash << 25 | rn(2) << 24, 0); kick(first);
	for (int i = 0; tl != tp && i < 200000; i++) work(1); CK(tl == tp, "setup frame not done: CSR5 %08x CSR6 %08x CSR4 %08x descriptor %d of %d at %x: %08x", rc(5), rc(6), rc(4), tl, nt, txr + 16 * tl, r32(txr + 16 * tl)); flt = n; nsetup++;
}
// the ring is empty, and the line had time for its last frame
static void feed(const Fr &f, bool in) { wire_in.push_back(f); if (in) rx_exp.push_back(wfcs(f)); }
static void lineidle() { for (int i = 0; i < 4000000 && (!wire_in.empty() || (u32)ddr[4] != m_rxwr); i++) work(1); work(75000); }
static void drain(const char *w) {
	if (lossy) { lineidle(); rxwork(); nlost += rx_exp.size(); rx_exp.clear(); }
	for (int i = 0; i < 4000000 && (tl != tp || !rx_exp.empty() || !wire_in.empty() || !tx_exp.empty() || (u32)ddr[4] != m_rxwr); i++) work(1);
	CK(tl == tp, "%s: transmit list stands", w); CK(rx_exp.empty(), "%s: %zu frames not received", w, rx_exp.size());
	CK(tx_exp.empty(), "%s: %zu frames not sent", w, tx_exp.size()); CK(wire_in.empty(), "%s: ring not taken", w); work(70000);
}
static void waitid() { int i; for (i = 0; i < 9000 && !(rc(5) & OW); i++); CK(i < 9000, "no ID after reset"); }
// lists, buffers; the chip is reset and its processes stopped
static void lists(int n_r, int n_t, int size) {
	nr = n_r; nt = n_t; bs = size; rp = tp = tl = 0; txs.clear(); rx_exp.clear(); rxr = 0x1000 + 16 * rn(16); txr = 0x2000 + 16 * rn(16);
	for (int i = 0; i < nr; i++) rxd(i); for (int i = 0; i < nt; i++) { w32(txr + 16 * i, 0); w32(txr + 16 * i + 4, 0); }
	w32(rxr + 16 * nr + 4, OW); w32(rxr + 16 * nr + 12, rxr); w32(rxr + 16 * nr, OW);
	w32(txr + 16 * nt + 4, OW); w32(txr + 16 * nt + 12, txr); w32(txr + 16 * nt, OW);
}
static void memcheck(const char *w) {
	for (int i = 0; i < 2000 && o_on; i++) tick();
	if (memcmp(mem, sh, MEM)) { u32 i = 0; while (mem[i] == sh[i]) i++; fail("%s: memory differs at %x: %02x want %02x", w, i, mem[i], sh[i]); memcpy(sh, mem, MEM); }
}
static void reset(int kind) {
	nrst++; nlost = 0; for (auto &x : tx_exp) x.opt = true;
	if (kind == 0) wc(6, OW);
	else if (kind == 1) { t->iorst = 1; run(1 + rn(60)); t->iorst = 0; }
	else { u32 a = o_a; t->rst = 1; o_on = false; run(1 + rn(60)); t->rst = 0; dst = 0; dwait = -1; run(3); memcpy(sh + a, mem + a, 4); }
	wire_in.clear(); waitid(); flt.valid = false; flt.inv = false; CK((rc(5) & 0x03C000FF) == 0, "CSR5 %08x after reset", rc(5));
	for (int i = 0; i < 600000 && (u32)ddr[4] != m_rxwr; i++) tick(); run(9000);
	while (!tx_exp.empty() && tx_exp.front().opt) tx_exp.pop_front();
	// what was under way may have been written
	for (u32 a = 0x1000; a < 0x3000; a += 4) memcpy(sh + a, mem + a, 4);
	memcpy(sh + RB, mem + RB, 0x20000);
}
static void start(u32 m) { csr6 = IE | BL | m; lb = (m & 0x300) == ILB; elb = (m & 0x300) == ELB; dc = m & DC; flt.prom = m & PROM; flt.allm = m & ALLM; wc(6, csr6 | ST | SR); }
static void lists_to_chip() { wc(0, 0x104 | 0x1fff0003); CK(rc(0) == 0x1fff0107, "CSR0 %08x", rc(0)); CK(t->vec == 0x104, "vector %x", t->vec); wc(3, rxr); wc(4, txr); }

static void regs() {
	static const u32 mk[16] = {0xe000fffc, 0, 0, 0x3ffffffc, 0x3ffffffc, 0, 0x1e0803ce, 0x3ffffffc, 0, 0x7fc07fc0, 0, ~0u, ~0u, 0xff, 0, 0};
	reset(0);
	for (int n = 0; n < 16; n++) for (int i = 0; i < 64; i++) {
		u32 v = (i < 32 ? 1u << i : ~(1u << (i - 32))) & mk[n]; if (!mk[n]) continue;
		wc(n, v); u32 g = rc(n); CK((g & mk[n]) == v, "CSR%d %08x want %08x", n, g & mk[n], v);
	}
	wc(3, 0x11223344); wc(3, 0xAABBCCDD, 4); CK(rc(3) == 0x11BB3344, "CSR3 byte write %08x", rc(3));
	reset(0); CK((rc(6) & (IE | ST | SR | 0x300)) == 0, "CSR6 %08x after reset", rc(6));
}
// interrupts taken at once: two while the list starts up (setup frame with
// IC and the end of the list are one), then one for a frame looped back
static void intrs() {
	reset(0); lists(4, 4, 1600); lists_to_chip(); isr_ti = isr_ri = isr_n = 0;
	auto now = [&](int n) { while (n-- > 0) { tick(); if (t->irq) isr(); } };
	memset(mem + 0x4000, 0xFF, 128); memset(sh + 0x4000, 0xFF, 128); flt.valid = true; flt.hash = false; memset(flt.a, 0xFF, 128);
	desc(0x4000, 128, 2u << 28 | 1u << 24, 0); w32(txr, OW); csr6 = IE | BL; wc(6, csr6 | ST); now(3000);
	CK(isr_ti == 1 && isr_ri == 0, "setup frame: %d TI %d RI", isr_ti, isr_ri);
	wc(6, csr6); now(100); start(ILB | DC); now(2000); CK(isr_ti == 2, "start: %d TI", isr_ti);
	Fr f(80, 0x5A); memset(&f[0], 0xFF, 6); u32 a = tbuf(80); memcpy(mem + a, &f[0], 80); memcpy(sh + a, &f[0], 80); rx_exp.push_back(fcs(f));
	int first = tp; desc(a, 80, 7u << 24, 0x8c00); kick(first); now(6000);
	CK(isr_ti == 3 && isr_ri == 1 && isr_n == 4, "one frame: %d TI %d RI %d interrupts", isr_ti - 2, isr_ri, isr_n); CK(rx_exp.empty(), "frame lost");
	// two frames in the list, IC on the first: its TI, then that of the list's end
	first = tp; for (int i = 0; i < 2; i++) { rx_exp.push_back(fcs(f)); int me = tp; desc(a, 80, (i ? 6u : 7u) << 24, 0x8c00); if (i) w32(txr + 16 * me, OW); }
	kick(first); now(9000); CK(isr_ti == 5, "two frames: %d TI", isr_ti - 3); CK(rx_exp.empty(), "frame lost"); memcheck("interrupts");
}
// one buffer, the list written again for each frame, as the boot ROM does
static void bootrx() {
	reset(0); lists(1, 2, 1600); w32(rxr + 16, 0); w32(rxr + 20, 0); w32(rxr + 28, 0); w32(rxr, 0); lists_to_chip(); start(DC | PROM);
	for (int i = 0; i < 12; i++) {
		if (rn(2)) run(rn(9000)); wc(5, 0xFE); w32(rxr, OW); if (rn(2)) wire_in.push_back(mk(60 + rn(900))), rx_exp.push_back(wfcs(wire_in.back())); wc(3, rxr); wc(1, 1);
		if (rx_exp.empty()) wire_in.push_back(mk(60 + rn(900))), rx_exp.push_back(wfcs(wire_in.back()));
		int k; for (k = 0; k < 90000 && (r32(rxr) & OW); k++) tick(); CK(k < 90000, "one-buffer receive: frame %d not there", i); if (k == 90000) return;
		Fr f = rx_exp.front(); rx_exp.pop_front(); u32 w = f.size() << 16 | 0x300 | ((f[12] << 8 | f[13]) > 1500) << 5; CK(r32(rxr) == w, "RDES0 %08x want %08x", r32(rxr), w);
		CK(!memcmp(mem + rba[0], f.data(), f.size()), "one-buffer receive: data"); memcpy(sh + rba[0], f.data(), f.size()); memcpy(sh + rxr, &w, 4); run(400); CK((rc(5) & 0x00C00008) == 0x00800008, "list used up: CSR5 %08x", rc(5));
	}
	memcheck("one buffer");
}
// a list outside memory, given at the start, or when the receiver is
// suspended and a frame comes in: only ME; a frame that came in first is
// received once the lists are written again
static void memerr() {
	for (int k = 0; k < 3; k++) {
		reset(0); lists(4, 4, 1600); lists_to_chip();
		if (k < 2) { wc(k ? 4 : 3, MEM + 0x100); start(DC); run(2000); }
		else {
			w32(rxr, 0); start(PROM | DC); run(2000); wc(5, 0xFE); wc(3, MEM + 0x100); feed(mk(100), true);
			for (int i = 0; i < 90000 && (!wire_in.empty() || (u32)ddr[4] != m_rxwr); i++) tick(); run(20000);
		}
		u32 c = rc(5); CK((c & 0x03C0001F) == 0x11, "case %d: CSR5 %08x after a memory error", k, c); CK(t->irq, "no interrupt after a memory error");
		wc(5, 0x10); CK(!(rc(5) & 0x10), "ME stays"); memcheck("memory error");
		wc(6, csr6); wc(5, 0xFE); rxd(0); lists_to_chip(); start(PROM | DC); feed(mk(200), true); drain("after a memory error"); memcheck("after a memory error");
	}
}
// back-to-back frames: with the driver in time none is lost; with the receive
// list used up every loss is in the missed frame count, and nothing else is
static void burst(u32 m, bool dry) {
	virt = rn(2);
	reset(0); lists(dry ? 4 : 30, 41, 1700); lists_to_chip(); start(DC | m); setup(false); rc(10); wc(5, 0xFE); int n = 9 + rn(4); nlost = 0; lossy = dry;
	for (int i = 0; i < n; i++) {
		if (m) send(mk(rn(3) ? 1514 : flen()));
		else { Fr f = mk(rn(3) ? 1514 : flen()); if (passes(f)) rx_exp.push_back(wfcs(f)); wire_in.push_back(f); }
	}
	int all = rx_exp.size(); for (int i = 0; i < 2000 && ((rc(5) >> 24 & 3) != 2 || !wire_in.empty() || (u32)ddr[4] != m_rxwr); i++) run(1000); run(75000); u32 c = rc(5);
	if (dry && all > 4) CK((c & 9) == 9 && (c >> 22 & 3) == 2, "list used up: CSR5 %08x", c);
	int miss = rc(10) & 0xFFFF; CK((rc(10) & 0xFFFF) == 0, "missed frame count not cleared by the read");
	if (lossy) { work(200000); nlost += rx_exp.size(); rx_exp.clear(); if (all >= 9) CK(m ? nlost > 0 : nlost == all - 4, "%d lost of %d, list of 4", nlost, all); tlost += nlost; }
	lossy = false; tdry += dry; CK(miss == nlost, "%d frames lost, %d counted", nlost, miss); drain("burst"); CK((rc(10) & 0xFFFF) == 0, "missed frames after a burst"); memcheck("burst");
}
// the receive list used up on the line: every frame then is lost and counted at
// once; a buffer given back is found by the next frame, without a poll
static void dry() {
	virt = false; reset(0); lists(3, 2, 1700); lists_to_chip(); start(DC | PROM); run(2000); rc(10); u64 t0;
	for (int k = 0; k < 3; k++) {
		for (int i = 0; i < 3; i++) feed(mk(60 + rn(500)), true);
		for (int i = 0; i < 300000 && !(rc(5) & 8); i++) run(100);
		CK((rc(5) & 0x00C0000C) == 0x0080000C, "dry list %d: CSR5 %08x", k, rc(5)); wc(5, 0xFE);
		int n = 1 + rn(12); for (int i = 0; i < n; i++) feed(mk(60 + rn(300)), false);
		for (int i = 0; i < 4000 && (!wire_in.empty() || (u32)ddr[4] != m_rxwr); i++) run(100); run(20000);
		CK((rc(5) & 0x00C0000C) == 0x00800000, "frames dropped: CSR5 %08x", rc(5)); int m = rc(10) & 0xFFFF; CK(m == n, "%d frames without a buffer, %d counted", n, m); CK(!(rc(10) & 0xFFFF), "count not cleared");
		tlost += n; rxwork(); CK(rx_exp.empty(), "dry list: %zu frames missing", rx_exp.size());
	}
	// the line is one of 10 Mbit/s
	feed(Fr(1000, 0x11), true); for (int i = 0; i < 9000 && (u32)ddr[4] == m_rxwr; i++) tick(); t0 = cyc; for (int i = 0; i < 90000 && (r32(rxr + 16 * rp) & OW); i++) tick();
	CK(cyc - t0 > 39000 && cyc - t0 < 46000, "1000 bytes took %d clocks", (int)(cyc - t0)); rxwork(); memcheck("dry list");
	// a new list just as the frame looks at the old one, which goes nowhere
	for (int k = 0; k < 60; k++) {
		reset(0); lists(3, 2, 1700); w32(rxr, 0); w32(rxr + 4, OW); w32(rxr + 12, 0xFFFFC); u32 nl = 0x3000 + 16 * rn(8); for (int i = 0; i < 12; i++) w32(nl + 4 * i, i & 3 ? r32(rxr + 16 + 4 * i) : OW); w32(nl + 32, 0);
		lists_to_chip(); start(DC | PROM); run(2000); Fr f = mk(100), g = mk(110); wire_in.push_back(f); int i; for (i = 0; i < 90000 && !(t->d_stb && t->d_adr == rxr); i++) tick(); CK(i < 90000, "no look at the list");
		run(k % 12); t->a = 3; t->we = 1; t->be = 15; t->d = nl; t->go = 1; tick(); t->go = 0; run(12000); u32 miss = rc(10) & 0xFFFF; if (!miss && (r32(nl) & OW)) fail("frame neither counted nor received");
		wire_in.push_back(g); for (i = 0; i < 90000 && (r32(nl + (miss ? 0 : 16)) & OW); i++) tick(); run(300); CK((rc(5) & 0x10) == 0, "old and new list mixed"); u32 b = r32(nl + (miss ? 12 : 28)); CK(!memcmp(mem + b, &g[0], 110), "frame after a new list");
		if (!miss) CK(!memcmp(mem + r32(nl + 12), &f[0], 100), "frame in a new list"); memcpy(sh + 0x3000, mem + 0x3000, 0x100); memcpy(sh + RB, mem + RB, 0x20000); if (fails) return;
	}
	// the old one is good by then, the new one not
	for (int k = 0; k < 24; k++) {
		reset(0); lists(3, 2, 1700); w32(rxr, 0); u32 nl = 0x3000, w = rnd() & 0x7FFFFFFF; for (int i = 0; i < 4; i++) w32(nl + 4 * i, r32(rxr + 16 + 4 * i)); w32(nl, w);
		lists_to_chip(); start(DC | PROM); run(2000); w32(rxr, OW); wire_in.push_back(mk(100)); int i; for (i = 0; i < 90000 && !(t->d_stb && t->d_adr == rxr); i++) tick(); CK(i < 90000, "no look at the list");
		run(k % 12); t->a = 3; t->we = 1; t->be = 15; t->d = nl; t->go = 1; tick(); t->go = 0; run(12000); CK(r32(nl) == w, "buffer of the host taken"); CK(((rc(10) & 0xFFFF) != 0) == ((r32(rxr) & OW) != 0), "frame neither counted nor received");
		memcpy(sh + 0x1000, mem + 0x1000, 0x1000); memcpy(sh + RB, mem + RB, 0x20000); memcheck("new list"); if (fails) return;
	}
}
// a poll in the clocks in which a frame comes in: the frame is still counted once
static void pollrace() {
	virt = false; reset(0); lists(1, 2, 1700); w32(rxr, 0); lists_to_chip(); start(DC | PROM); run(3000); rc(10); int d = 0, n = 0, i;
	for (int k = 0; k < 80; k++, n++) {
		wire_in.push_back(mk(20)); u32 was = ddr[4]; for (i = 0; i < 9000 && (u32)ddr[4] == was; i++) tick(); CK(i < 9000, "frame not taken");
		if (k) { run(d - 14 + rn(14)); t->a = 2; t->we = 1; t->be = 15; t->go = 1; tick(); t->go = 0; run(1200); }
		else { for (; d < 9000 && !(t->d_stb && t->d_adr == rxr); d++) tick(); CK(d < 9000, "no look at the list"); run(1200); }
	}
	int m = rc(10) & 0xFFFF; CK(m == n, "%d frames without a buffer, %d counted", n, m); wc(5, 0xFE); memcheck("poll");
}
// loopback of a long frame while the one before is still in the FIFO: lost and counted
static void overrun() {
	virt = false; int s0 = slow; slow = 40; reset(0); lists(4, 8, 2060); wc(9, 0); lists_to_chip(); start(ILB | DC | PROM); run(3000); lossy = true;
	for (int k = 0; k < 4; k++) {
		int first = tp; for (int i = 0; i < 2; i++) { Fr f = mk(i ? 2040 : 490); u32 a = tbuf(f.size()); memcpy(mem + a, &f[0], f.size()); memcpy(sh + a, &f[0], f.size()); int me = tp; desc(a, f.size(), 3u << 25, 0x8c00); if (i) w32(txr + 16 * me, OW); rx_exp.push_back(fcs(f)); }
		kick(first); drain("overrun");
	}
	int m = rc(10) & 0xFFFF; CK(m == nlost && m, "%d frames lost, %d counted", nlost, m); tlost += m; lossy = false; memcheck("overrun");
	// the one lost is for another station: not counted
	reset(0); lists(4, 8, 2060); wc(9, 0); lists_to_chip(); start(ILB | DC); setup(false); rc(10);
	for (int k = 0; k < 4; k++) {
		int first = tp; for (int i = 0; i < 2; i++) {
			Fr f = mk(i ? 2040 : 490); if (i) do f[0] = rnd() & 0xFE, f[1] = rnd(), f[2] = rnd(); while (passes(f)); else memcpy(&f[0], flt.a, 6);
			u32 a = tbuf(f.size()); memcpy(mem + a, &f[0], f.size()); memcpy(sh + a, &f[0], f.size()); int me = tp; desc(a, f.size(), 3u << 25, 0x8c00); if (i) w32(txr + 16 * me, OW); else rx_exp.push_back(fcs(f));
		}
		kick(first); drain("overrun, others");
	}
	m = rc(10) & 0xFFFF; CK(!m, "%d frames for others counted", m); slow = s0; memcheck("overrun, others");
}
// a reset while a frame goes to the ring: the next one goes out alone
static void rsttx() {
	for (int k = 0; k < 10; k++) {
		virt = false; reset(0); lists(4, 8, 1700); lists_to_chip(); start(DC | PROM); run(2000); int first = tp; Fr f = mk(1500); u32 a = tbuf(1500); memcpy(mem + a, &f[0], 1500); memcpy(sh + a, &f[0], 1500);
		desc(a, 1500, 3u << 25, 0); Tx x = {f, false}; tx_exp.push_back(x); kick(first);
		int i; for (i = 0; i < 90000 && !(t->d_stb && t->d_adr >= a + 1496 && t->d_adr < a + 1504); i++) tick(); CK(i < 90000, "frame not read"); run(20 + 140 * k + rn(100)); reset(1 + (k & 1));
		lists(4, 8, 1700); lists_to_chip(); start(DC | PROM); run(2000); send(mk(100)); drain("frame after a reset"); memcheck("frame after a reset"); if (fails) return;
	}
}
// a frame longer than the buffers left ends in the last one with LE; k: a chain descriptor before the end
static void noroom() {
	virt = false;
	for (int k = 0; k < 2; k++) {
		reset(0); lists(4, 2, 300); int e = 2 + k; if (k) { w32(rxr + 32 + 4, OW); w32(rxr + 32 + 12, rxr + 48); } w32(rxr + 16 * e, 0); lists_to_chip(); start(PROM); run(2000);
		Fr f = mk(1000); wire_in.push_back(f); run(75000); u32 ft = ((f[12] << 8 | f[13]) > 1500) << 5, w0 = 1004 << 16 | 0x200, w1 = 1004 << 16 | 0xC100 | ft;
		CK((r32(rxr) & 0x8000C300) == 0x200, "first buffer: %08x", r32(rxr)); CK(r32(rxr + 16) == w1, "last buffer: %08x want %08x", r32(rxr + 16), w1); (void)w0;
		CK((rc(5) & 0x00C0000C) == 0x0080000C, "frame cut: CSR5 %08x", rc(5)); CK(!(rc(10) & 0xFFFF), "frame cut, and counted"); CK(!memcmp(mem + rba[0], &f[0], 300) && !memcmp(mem + rba[1], &f[300], 300), "frame cut: data");
		wc(5, 0xFE); rxd(e); Fr g = mk(200); wire_in.push_back(g); for (int i = 0; i < 90000 && (r32(rxr + 16 * e) & OW); i++) tick(); CK(!memcmp(mem + rba[e], &g[0], 200), "frame after a cut one"); CK((r32(rxr + 16 * e) & 0xFF00) == 0x300, "%08x", r32(rxr + 16 * e));
		memcpy(sh + 0x1000, mem + 0x1000, 0x1000); memcpy(sh + RB, mem + RB, 0x20000); memcheck("frame cut");
	}
}
static void wdog() {
	virt = false; reset(0); CK(rc(9) == 0x04E204E2, "CSR9 %08x after reset", rc(9));
	lists(4, 8, 1700); lists_to_chip(); start(DC | PROM); run(2000); wc(9, 0x00320032); CK(rc(9) == 0x04E204E2, "CSR9 written while running"); wc(6, IE | BL | DC); run(200); wc(9, 0x00320000); CK(rc(9) == 0x00320000, "CSR9 %08x", rc(9));
	// receive: 8 bytes of preamble, the frame, its FCS
	for (int k = 0; k < 24; k++) {
		static const int L[] = {45, 46, 200, 700, 1, 44, 0, 1250}; int rt = L[k & 7], lim = 2 * (rt && rt < 45 ? 45 : rt) - 8, n = rt == 0 || rt == 1250 ? 1536 : lim - 4 + (k >> 3) - 1 + (k >> 3 == 2 ? rn(700) : 0); if (n > 1536) n = 1536;
		reset(0); lists(4, 8, 1700); wc(9, rt << 16); lists_to_chip(); start(DC | PROM); run(2000); Fr f = mk(n), F = wfcs(f); wire_in.push_back(f); for (int i = 0; i < 90000 && (r32(rxr) & OW); i++) tick();
		bool cut = rt && n + 4 > lim; u32 c, d = r32(rxr); run(300); c = rc(5); int got = cut ? lim : n + 4; nwd += cut;
		CK((d & 0xD300) == (cut ? 0xC300 : got > 1518 ? 0x8300 : 0x300), "RT %d, %d bytes: RDES0 %08x", rt, n, d); CK((c & 0x00C0007D) == (cut ? 0x00400025u : 0x00400005u), "RT %d, %d bytes: CSR5 %08x", rt, n, c); CK((d >> 16) == got, "length %d want %d", d >> 16, got);
		CK(!memcmp(mem + rba[0], &F[0], got), "watchdog: data"); for (int i = got; i < got + 8; i++) CK(mem[rba[0] + i] == sh[rba[0] + i], "written after the end"); wc(5, 0x20); CK(!(rc(5) & 0x60), "RW stays");
		memcpy(sh + rxr, &d, 4); memcpy(sh + RB, mem + RB, 0x1000); rxd(0); rp = 1; feed(mk(60), true); if (rt) drain("after RW"); else { drain("RT 0"); } CK(!(rc(10) & 0xFFFF), "RW counted as missed"); memcheck("RW"); if (fails) return;
	}
	// transmit
	for (int k = 0; k < 24; k++) {
		static const int L[] = {45, 46, 200, 700, 1, 44, 0, 1250}; int tt = L[k & 7], lim = 2 * (tt && tt < 45 ? 45 : tt) - 8; u32 ac = rn(2); int n = tt == 0 ? 1536 : tt == 1250 ? (k >> 3 ? 2600 : 1500) : lim - (ac ? 0 : 4) + (k >> 3) - 1 + (k >> 3 == 2 ? rn(500) : 0);
		if (tt != 1250 && n > 1536) n = 1536; reset(0); lists(4, 8, 1700); wc(9, tt); lists_to_chip(); start(DC | PROM); run(3000); wc(5, 0xFE); bool cut = tt && n + (ac ? 0 : 4) > lim; Fr f = mk(n); int first = tp, p = rn(2) ? n / 3 : 0; nwd += cut;
		u32 a = tbuf(n); memcpy(mem + a, &f[0], n); memcpy(sh + a, &f[0], n); bool c0 = cut && p > lim;
		if (p) { desc(a, p, 1u << 26 | ac << 27, c0 ? 0xC000 : 0); int me = tp; desc(a + p, n - p, 1u << 25, cut ? 0xC000 : 0); w32(txr + 16 * me, OW); } else desc(a, n, 3u << 25 | ac << 27, cut ? 0xC000 : 0);
		if (!cut) { Tx x = {f, false}; tx_exp.push_back(x); } if (c0) { txs.pop_back(); tp = (tp + nt - 1) % nt; }
		kick(first); for (int i = 0; i < 100000 && (r32(txr + 16 * ((tp + nt - 1) % nt)) & OW); i++) tick(); run(3000); u32 c = rc(5);
		CK((c & 0x03000062) == (cut ? 0x40u : 0x02000002u), "TT %d, %d bytes: CSR5 %08x", tt, n, c); CK(t->irq, "no interrupt"); txwork(); CK(tl == tp, "TW: descriptor open");
		if (cut) { wc(1, 1); run(2000); CK(!(rc(5) & 0x03000000), "transmit goes on after TW"); wc(5, 0x40); CK(!(rc(5) & 0x60), "TW stays"); if (c0) { w32(txr + 16 * tp, 0); wc(4, txr + 16 * tp); } wc(6, csr6 | ST | SR); run(2000); }
		Fr g = mk(80); a = tbuf(80); memcpy(mem + a, &g[0], 80); memcpy(sh + a, &g[0], 80); Tx x = {g, false}; tx_exp.push_back(x); first = tp; desc(a, 80, 3u << 25, tt && 84 > lim ? 0xC000 : 0); if (tt && 84 > lim) tx_exp.pop_back(); kick(first); drain("after TW"); memcheck("TW"); if (fails) return;
	}
}
// a reset in the middle of a long frame: ID only when it is done
static void rstbusy() {
	for (int k = 0; k < 12; k++) {
		virt = false; reset(0); lists(4, 2, 1700); lists_to_chip(); start(DC | PROM); run(2000); wire_in.push_back(mk(1500)); int i; for (i = 0; i < 90000 && !(t->d_stb && t->d_we && t->d_adr >> 16 == RB >> 16); i++) tick(); CK(i < 90000, "no data"); run(rn(1500)); t->a = 6; reset(0);
	}
}
// IORESET while memory is slow to answer; the chip starts again before the answer comes
static void rstold() {
	for (int k = 0; k < 6; k++) {
		virt = false; reset(0); lists(2, 2, 1700); lists_to_chip(); start(DC | PROM); int i; for (i = 0; i < 2000 && !(t->d_stb && t->d_adr == rxr); i++) tick(); CK(i < 2000, "no read of the list");
		dwait = 700; run(3); t->iorst = 1; run(1 + rn(20)); t->iorst = 0; CK(t->d_stb && t->d_adr == rxr, "reference dropped by a reset");
		w32(rxr, 0); rxr = 0x3000; for (int j = 0; j < 2; j++) rxd(j); w32(rxr + 36, OW); w32(rxr + 44, rxr); w32(rxr + 32, OW); run(80); wc(0, 0x104); wc(3, rxr); wc(4, txr); start(DC | PROM); CK(dwait > 0, "answer too early for this test"); run(3000); CK((rc(5) & 0x00C00018) == 0x00400000, "CSR5 %08x after an old answer", rc(5));
		Fr f = mk(100); feed(f, true); for (i = 0; i < 90000 && (r32(rxr) & OW); i++) tick(); run(300); rxwork(); CK(rx_exp.empty(), "frame after an old answer"); memcheck("old answer"); if (fails) return;
	}
}
// a page not valid, a PTE address of the wrong kind; the frame after is good
static void badpte() {
	for (int k = 0; k < 4; k++) {
		reset(0); virt = true; lists(4, 8, 1700); lists_to_chip(); start(PROM | DC); run(3000);
		Fr f(700 + rn(700), 0x33); for (auto &b : f) b = rnd(); f[0] &= 0xFE; int first = tp, me = tp; u32 v, po, a, d; bool sv = k == 1;
		do { v = 0; a = tput(&f[0], f.size(), v, po); } while (!v);
		d = 7u << 24 | (sv ? v & ~TVT : v); if (!sv) w32(a + 4 * rn((po + f.size() - 1) / 512 + 1), 0x7FFFFFFF); desc(a, f.size(), d, 0x8004, po); w32(txr + 16 * me, OW); wc(1, 1);
		for (int i = 0; i < 40000 && tl != tp; i++) work(1); run(10); CK((rc(5) >> 24 & 3) == 2, "transmit goes on after TN"); (void)first;
		send(mk(300));
		// receive
		int bad = rp; run(2000); drain("transmit after TN");
		reset(0); lists(4, 4, 1700); do rxd(0); while (!rva[0]); u32 q = r32(rxr + 12); if (k & 1) w32(rxr + 4, VA); else w32(q + 4, 0); lists_to_chip(); start(PROM | DC);
		bad = 0; int po0 = rpo[0]; Fr g = fcs(mk(1000)); wire_in.push_back(Fr(g.begin(), g.end() - 4)); for (int i = 0; i < 60000 && (r32(rxr) & OW); i++) tick();
		u32 w = g.size() << 16 | 0x8308 | ((g[12] << 8 | g[13]) > 1500) << 5; CK(r32(rxr) == w, "RDES0 %08x want %08x, PTE not valid", r32(rxr), w); memcpy(sh + rxr, &w, 4);
		if (!(k & 1)) for (int i = 0; i < 512 - po0; i++) sh[rxpa(0, i)] = g[i];
		run(100); wc(5, 0xFE); rxd(0); rp = 1; Fr h = mk(500); rx_exp.push_back(wfcs(h)); wire_in.push_back(h); drain("receive after TN"); memcheck("TN"); (void)bad;
	}
}
// the order in which VMS starts the chip
static void vms() {
	virt = false; reset(0); lists(4, 8, 1700); lists_to_chip(); start(DC); setup(false); u8 last[6]; memcpy(last, flt.a, 6);
	reset(0); virt = true; lists(30, 8, 1514); CK((rc(5) >> 30 & 3) == 2, "ID"); CK((rc(10) >> 16 & 31) == 3, "revision %08x", rc(10));
	wc(0, 0x1FFF0107); CK(rc(0) == 0x1FFF0107, "CSR0"); u32 L = 0x7000; for (int i = 0; i < 8; i++) w32(L + 4 * i, 0); w32(L + 4, 0x30800000); w32(L + 8, 0xA22AA); w32(L + 12, 0x7100); w32(L, OW);
	wc(4, L); wc(6, 0x880 | BL | 0xB00); wc(14, 0xA2AA0717);
	int i; for (i = 0; i < 90000 && (r32(L) & OW); i++) tick(); CK(r32(L) == 0, "diagnostic descriptor %08x", r32(L)); w32(L, 0);
	wc(6, 0); for (i = 0; i < 20000 && (rc(5) & 0x03C00000); i++); CK(i < 20000, "does not stop"); CK(!flt.valid && !t->irq, "interrupt before the start");
	wc(3, rxr); wc(4, txr); wc(7, 0x12345678 & ~3); wc(9, 0x04E20000); CK(rc(9) == 0x04E20000, "CSR9"); wc(5, ~0u);
	csr6 = IE | BL | DC; lb = elb = false; dc = true; flt.prom = flt.allm = false;
	// no setup frame yet: an address of the last table must not pass
	wc(6, csr6 | ST | SR); { Fr f(100, 0xFF); memcpy(&f[0], last, 6); wire_in.push_back(f); } run(12000); CK(wire_in.empty() && r32(rxr) & OW, "frame passes without a setup frame");
	wc(6, csr6 | ST); for (i = 0; i < 20000 && (rc(5) & 0x00C00000); i++); setup(false);
	CK((rc(5) & 0x00C60000) == 0, "CSR5 %08x: receive runs, or mode not normal", rc(5)); wc(6, rc(6) | IE | ST | SR);
	for (i = 0; i < 40; i++) { if (rn(2)) send(mk(flen())); else { Fr f = mk(20 + rn(1495)); if (passes(f)) rx_exp.push_back(wfcs(f)); wire_in.push_back(f); } if (rn(3) == 0) wc(2, 1); work(rn(3000)); }
	drain("VMS"); memcheck("VMS");
	// new filter: receive stopped, setup frame, receive again
	wc(6, csr6 | ST); for (i = 0; i < 20000 && (rc(5) & 0x00C00000); i++); CK(i < 20000, "receive does not stop"); setup(true); wc(6, csr6 | ST | SR);
	for (i = 0; i < 20; i++) { Fr f = mk(20 + rn(1495)); if (passes(f)) rx_exp.push_back(wfcs(f)); wire_in.push_back(f); } drain("VMS, new filter"); memcheck("VMS, new filter"); virt = false;
}
// network off: frames leave and are gone
static void nonet() {
	virt = false;
	reset(0); lists(4, 8, 1700); lists_to_chip(); start(DC); setup(false); for (int i = 0; i < 5; i++) send(mk(flen())); tx_exp.clear();
	for (int i = 0; i < 100000 && tl != tp; i++) work(1); CK(tl == tp, "network off: transmit list stands"); run(3000); memcheck("network off");
}
static void round_(int r) {
	virt = rn(3); mode = rn(4); bool ch = rn(3) == 0; slow = rn(3) ? 6 : 30; holdrx = rn(3) == 0 && mode < 2; lossy = holdrx && !ch;
	reset(rn(3)); lists(ch ? 8 : 2 + rn(9), 5 + rn(12), ch ? 200 + rn(400) : rn(4) ? 1600 + rn(400) : 300 + rn(1200)); lists_to_chip();
	u32 af = rn(4) == 0 ? PROM : rn(4) == 0 ? ALLM : 0;
	start((mode == 2 ? ILB : mode == 3 ? ELB : 0) | (ch ? 0 : DC) | af | (mode == 2 && rn(4) == 0 ? FC : 0)); setup(rn(3) == 0, rn(5) == 0);
	int ops = 20 + rn(40), stop = rn(4) == 0 ? rn(ops) : -1;
	for (int i = 0; i < ops && !fails; i++) {
		if (i == stop) { reset(1 + rn(2)); lists(4, 6, ch ? 700 : 1700); lists_to_chip(); start(csr6 & ~(ST | SR | IE | BL)); setup(false); }
		if (rn(12) == 0) { drain("before a setup frame"); setup(rn(3) == 0, rn(5) == 0); }
		if (mode < 2 && rn(3)) {
			Fr f = mk(rn(12) == 0 ? (rn(2) ? 1 : 1 + rn(19)) : rn(20) == 0 ? 1515 + rn(22) : flen());
			Fr p = wfcs(f); if (f.size() > 2 && passes(p)) rx_exp.push_back(p);	// the SGEC filters it padded
			if (f.size() != 2) wire_in.push_back(f);
			if (ch) { for (int k = 0; k < 400000 && !rx_exp.empty(); k++) work(1); }
		} else {
			u32 ac = mode >= 2 && rn(3) == 0; Fr f = mk(ac ? 64 + rn(1400) : flen()); if (ac && rn(2)) { f.resize(f.size() - 4); f = fcs(f); }
			send(f, ac); if (mode >= 2) for (int k = 0; k < 400000 && !rx_exp.empty(); k++) work(1);
		}
		work(rn(3) ? rn(300) : rn(6000));
	}
	if (fails) return;
	drain("round"); CK((rc(5) >> 24 & 3) == 2, "transmit not suspended: CSR5 %08x", rc(5)); int miss = rc(10) & 0xFFFF; CK(miss == nlost, "%d frames lost, %d counted", nlost, miss); tlost += nlost; lossy = false; memcheck("round");
	if (verb) printf("round %d mode %d chain %d: ok\n", r, mode, ch);
}
int main(int c, char **v) {
	Verilated::commandArgs(c, v); int rounds = 12;
	for (int i = 1; i < c; i++) { if (!strncmp(v[i], "+seed=", 6)) rs ^= strtoull(v[i] + 6, 0, 0) * 0x9E3779B97F4A7C15ull; if (!strncmp(v[i], "+rounds=", 8)) rounds = atoi(v[i] + 8); if (!strcmp(v[i], "+v")) verb = 1; }
	t = new Vnet_tb; for (int i = 0; i < 10; i++) rnd();
	for (u32 i = 0; i < MEM; i++) mem[i] = sh[i] = rnd(); for (auto &x : ddr) x = ((u64)rnd() << 32) | rnd();
	for (auto &p : pool) { for (auto &b : p) b = rnd(); } tbp = TB;
	t->rst_pwr = t->rst = t->iorst = 1; t->mac = 0x08002B123456ull; run(10); t->rst_pwr = 0; run(5); t->rst = t->iorst = 0; run(100);
	nonet(); CK((ddr[7]) != 0x3154454E5254534Dull, "ring declared while off"); t->iface = 1; t->mac_ok = 1; run(3000);
	CK(ddr[6] == (0x5634122B0008ull << 16 | 0x8000 | 0x1000 | 0x300 | 1), "ring configuration %llx", (unsigned long long)ddr[6]); CK(t->main_mac_ok, "Main's address not seen");
	regs(); intrs(); bootrx(); memerr(); holdrx = false; badpte(); dry(); pollrace(); overrun(); noroom(); wdog(); rstbusy(); rsttx(); rstold(); vms(); for (int i = 0; i < 6; i++) burst(i % 3 == 0 ? 0 : i % 3 == 1 ? ILB : ELB, i > 2); for (int i = 0; i < rounds && !fails; i++) round_(i);
	printf("%llu clocks, %llu frames sent, %llu received, %llu looped, %llu setup, %llu resets, %llu dry lists, %llu frames missed, %llu cut by a watchdog\n", (unsigned long long)cyc, (unsigned long long)ntx, (unsigned long long)nrx, (unsigned long long)nloop, (unsigned long long)nsetup, (unsigned long long)nrst, (unsigned long long)tdry, (unsigned long long)tlost, (unsigned long long)nwd); CK(tlost > 10 && nwd > 10, "too little lost or cut");
	printf(fails ? "FAILED\n" : "PASS\n"); return fails != 0;
}
