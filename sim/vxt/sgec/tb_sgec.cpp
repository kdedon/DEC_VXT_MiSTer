// Unit test for vxt_sgec: memory model with variable DMA latency, line-side
// models, and a driver sequence as VXT software programs the SGEC.
#include "Vvxt_sgec.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <deque>
#include <vector>

typedef std::vector<uint8_t> Frame;

static Vvxt_sgec *t;
static uint64_t cyc;
static int fails;

#define CHECK(c, ...) do { if (!(c)) { printf("FAIL %s:%d: ", __FILE__, __LINE__); \
	printf(__VA_ARGS__); printf("\n"); fails++; } } while (0)

// ---------------- memory and DMA model ----------------
static const uint32_t MEMSZ = 0x40000;
static uint8_t mem[MEMSZ];
static int dma_wait = -1;
static int dma_extra;		// added to each DMA latency
static unsigned rng = 12345;
static unsigned rnd() { rng = rng * 1103515245 + 12345; return (rng >> 16) & 0x7fff; }

static uint32_t rd32(uint32_t a) { return mem[a] | mem[a+1] << 8 | mem[a+2] << 16 | (uint32_t)mem[a+3] << 24; }
static void wr32(uint32_t a, uint32_t v) { for (int i = 0; i < 4; i++) mem[a+i] = v >> (8*i); }
static uint16_t rd16(uint32_t a) { return mem[a] | mem[a+1] << 8; }
static void wr16(uint32_t a, uint16_t v) { mem[a] = v; mem[a+1] = v >> 8; }

// ---------------- line models ----------------
static std::deque<Frame> tx_seen;
static Frame tx_cur;
static std::deque<Frame> rx_queue;
static size_t rx_pos;
static int rx_gap;
static bool honor_room;		// start a frame only with rx_room, as vxt_netring does
static bool force_line;		// one byte every clock, rx_room ignored
static bool guard;		// DMA writes only to the rings and RX buffers
static bool runts;		// frames under 60 bytes not padded, as after a collision
static size_t rx_len(const Frame &f) { return (runts || f.size() >= 60) ? f.size() : 60; }
static bool dma_wr_ok(uint32_t a);

static void tick() {
	// inputs for this cycle (set before the edge)
	bool ack = false;
	if (t->dma_req) {
		if (dma_wait < 0) dma_wait = rnd() % 6 + dma_extra;
		if (dma_wait == 0) ack = true; else dma_wait--;
	}
	t->dma_ack = ack;
	if (ack) {
		uint32_t a = (uint32_t)t->dma_addr << 2;
		CHECK(a + 4 <= MEMSZ, "DMA out of range %08x", a);
		if (t->dma_wr) {
			CHECK(!guard || dma_wr_ok(a), "DMA write to %08x", a);
			for (int i = 0; i < 4; i++)
				if (t->dma_be & (1 << i)) mem[a+i] = t->dma_wdata >> (8*i);
		} else
			t->dma_rdata = rd32(a);
	}
	t->tx_ready = (rnd() % 4) != 0;
	t->rx_valid = 0;
	t->rx_last = 0;
	if (!rx_queue.empty()) {
		if (rx_gap > 0) rx_gap--;
		else if (honor_room && !force_line && rx_pos == 0 && !t->rx_room) {}
		else if (honor_room || force_line || rnd() % 3 != 0) {
			Frame &f = rx_queue.front();
			t->rx_valid = 1;
			t->rx_data = rx_pos < f.size() ? f[rx_pos] : 0;
			t->rx_last = rx_pos + 1 == rx_len(f);
		}
	}
	t->clk = 0; t->eval();
	// sample handshakes at the edge
	bool txx = t->tx_valid && t->tx_ready;
	uint8_t txd = t->tx_data; bool txl = t->tx_last;
	bool rxv = t->rx_valid;
	t->clk = 1; t->eval();
	cyc++;
	if (ack) dma_wait = -1;
	if (txx) {
		tx_cur.push_back(txd);
		if (txl) { tx_seen.push_back(tx_cur); tx_cur.clear(); }
	}
	if (rxv) {
		if (++rx_pos == rx_len(rx_queue.front())) {
			rx_queue.pop_front(); rx_pos = 0; rx_gap = (honor_room || force_line) ? 16 : 3 + rnd() % 20;
		}
	}
	t->sel = 0; t->wr = 0;
}

// ---------------- CSR access ----------------
static const uint32_t SGEC = 0x20008000;
static void wcsr(int off, uint32_t v) {
	t->sel = 1; t->wr = 1; t->addr = off >> 2; t->be = 0xf; t->wdata = v;
	tick();
	for (int i = 0; i < 3; i++) tick();
}
static uint32_t rcsr(int off) {
	t->sel = 1; t->wr = 0; t->addr = off >> 2; t->be = 0xf;
	t->clk = 0; t->eval();
	uint32_t v = t->rdata;
	tick();
	return v;
}
static void delay(int n) { while (n--) tick(); }

// ---------------- driver ----------------
enum {
	CSR0 = 0, CSR1 = 4, CSR2 = 8, CSR3 = 12, CSR4 = 16, CSR5 = 20, CSR6 = 24, CSR10 = 40,
	NICSR0_MBO = 0x1fff0003, NICSR5_ID = 0x80000000, NICSR5_SF = 0x40000000,
	NICSR5_TS = 0x03000000, TS_STOP = 0, TS_RUN = 0x01000000, TS_SUSP = 0x02000000,
	NICSR5_RS = 0x00c00000, NICSR5_OM = 0x00060000, OM_ILBK = 0x00020000,
	NICSR5_RU = 8, NICSR5_RI = 4, NICSR5_TI = 2, NICSR5_IS = 1,
	NICSR6_RE = 0x80000000, NICSR6_IE = 0x40000000, NICSR6_BL_8 = 0x10000000,
	NICSR6_ST = 0x800, NICSR6_SR = 0x400, NICSR6_OM_ILBK = 0x100, NICSR6_DC = 0x80,
	NICSR6_AF = 6, AF_PROM = 2, NICSR6_FC = 0x40, NICSR6_OM = 0x300, NICSR6_OM_ELBK = 0x200,
	NICSR6_PB = 8, RDES0_RF = 0x800,
	OW = 0x8000, RDES0_ES = 0x8000, RDES0_DT = 0x3000, RDES0_FS = 0x200, RDES0_LS = 0x100,
	RDES1_CA = 0x80,
	TDES1_CA = 0x8000, TDES1_DT_SETUP = 0x2000, TDES1_FS = 0x400, TDES1_LS = 0x200,
	TDES1_IC = 0x100,
};
static const int RXDESCS = 4, TXDESCS = 8;
static const uint32_t RXRING = 0x1000, TXRING = 0x2000, SETUP = 0x3000;
static const uint32_t RXBUF = 0x10000, TXBUF = 0x20000;
static const uint8_t enaddr[6] = { 0x08, 0x00, 0x2b, 0x12, 0x34, 0x56 };
static const uint8_t mcast[6] = { 0x01, 0x00, 0x5e, 0x00, 0x00, 0x01 };

static int nexttx, inq, lastack, nextrx;
static int n_ti, n_ri, n_irq;
static std::deque<Frame> rx_got;
static std::deque<uint16_t> rx_got_rdes0;
static bool promisc;

static uint32_t rdesc(int i) { return RXRING + 16*i; }
static uint32_t tdesc(int i) { return TXRING + 16*i; }

static void wait_csr5(uint32_t mask, uint32_t val, bool eq) {
	for (int i = 0; i < 20000; i++) {
		bool m = (rcsr(CSR5) & mask) == val;
		if (m == eq) return;
		delay(5);
	}
	CHECK(0, "timeout waiting CSR5 mask %08x %s %08x", mask, eq ? "==" : "!=", val);
}

static int zereset() {
	wcsr(CSR6, NICSR6_RE);
	delay(200);
	uint32_t c5 = rcsr(CSR5);
	CHECK(c5 & NICSR5_ID, "init not done, csr5 %08x", c5);
	if (c5 & NICSR5_SF) return 1;
	uint32_t reg = 0 | 0x1f0 /* vector */ | NICSR0_MBO;
	int i = 10;
	do {
		if (i-- == 0) { CHECK(0, "CSR0 init"); return 1; }
		wcsr(CSR0, reg);
	} while (rcsr(CSR0) != reg);
	CHECK(t->ivec == 0x1f0, "ivec %x", t->ivec);
	wcsr(CSR3, RXRING);
	wcsr(CSR4, TXRING);
	return 0;
}

static void add_rxbuf(int i) {
	wr16(rdesc(i) + 10, 2046);
	wr32(rdesc(i) + 12, RXBUF + 0x800*i + 2);
	wr32(rdesc(i), 0);
	wr16(rdesc(i) + 2, OW);
}

static void zekick() {
	uint32_t csr5 = rcsr(CSR5);
	if ((csr5 & NICSR5_TS) == TS_RUN) {
		wcsr(CSR6, rcsr(CSR6) & ~NICSR6_ST);
		wait_csr5(NICSR5_TS, TS_STOP, true);
	}
	wcsr(CSR4, tdesc(nexttx));
	wcsr(CSR1, 0xffffffff);
	if ((csr5 & NICSR5_TS) == TS_RUN) {
		wcsr(CSR6, rcsr(CSR6) | NICSR6_ST);
		wait_csr5(NICSR5_TS, TS_STOP, false);
	}
}

static void ze_setup() {
	memset(mem + SETUP, 0xff, 128);
	memcpy(mem + SETUP, enaddr, 6);
	memcpy(mem + SETUP + 16, mcast, 6);	// j = 16, one multicast
	uint32_t reg = rcsr(CSR6);
	wcsr(CSR6, reg & ~NICSR6_SR);
	wait_csr5(NICSR5_RS, 0, true);
	reg &= ~NICSR6_AF;
	if (promisc) reg |= AF_PROM;
	wcsr(CSR6, reg);
	wait_csr5(NICSR5_RS, 0, false);
	if (!promisc) {
		int idx = nexttx;
		wr16(tdesc(idx) + 6, TDES1_DT_SETUP);
		wr16(tdesc(idx) + 10, 128);
		wr32(tdesc(idx) + 12, SETUP);
		wr32(tdesc(idx), 0);
		wr16(tdesc(idx) + 2, OW);
		zekick();
		inq++;
		if (++nexttx == TXDESCS) nexttx = 0;
	}
}

static void zeinit() {
	zereset();
	nexttx = inq = lastack = 0;
	for (int i = 0; i < TXDESCS; i++) wr16(tdesc(i) + 2, 0);
	for (int i = 0; i < RXDESCS; i++) wr16(rdesc(i) + 2, OW);
	nextrx = 0;
	wcsr(CSR6, NICSR6_IE | NICSR6_BL_8 | NICSR6_ST | NICSR6_SR | NICSR6_DC);
	ze_setup();
}

// one frame from a list of (address, length) segments
static uint16_t tx_flags;	// extra TDES1<31:16> bits for the first segment
static bool ilbk;		// internal loopback: TDES0 NC and LO expected
static uint16_t tx_last_tdes0;
static void zestart(const std::vector<std::pair<uint32_t, int>> &segs) {
	int idx = nexttx;
	uint16_t orword = TDES1_FS | tx_flags;
	for (size_t s = 0; s < segs.size(); s++) {
		if (s + 1 == segs.size()) orword |= TDES1_LS;
		wr16(tdesc(idx) + 10, segs[s].second);
		wr32(tdesc(idx) + 12, segs[s].first);
		wr16(tdesc(idx) + 6, orword | TDES1_IC);
		wr16(tdesc(idx) + 2, OW);
		if (++idx == TXDESCS) idx = 0;
		inq++;
		orword = 0;
	}
	zekick();
	nexttx = idx;
}

static void rxintr() {
	while ((rd16(rdesc(nextrx) + 2) & OW) == 0) {
		uint16_t rdes0 = rd16(rdesc(nextrx));
		int len = rd16(rdesc(nextrx) + 2);
		uint32_t ba = rd32(rdesc(nextrx) + 12);
		rx_got.push_back(Frame(mem + ba, mem + ba + len));
		rx_got_rdes0.push_back(rdes0);
		add_rxbuf(nextrx);
		if (++nextrx == RXDESCS) nextrx = 0;
	}
}

static void txintr() {
	while ((rd16(tdesc(lastack) + 2) & OW) == 0) {
		if (lastack == nexttx) break;
		uint16_t tdes0 = rd16(tdesc(lastack));
		tx_last_tdes0 = tdes0;
		uint16_t ok = ilbk ? 0x8c00 : 0x0000;
		CHECK(tx_flags || tdes0 == ok, "tx error tdes0 %04x desc %d", tdes0, lastack);
		inq--;
		if (++lastack == TXDESCS) lastack = 0;
	}
}

static void intr() {
	uint32_t csr = rcsr(CSR5);
	if (!(csr & NICSR5_IS)) return;
	n_irq++;
	wcsr(CSR5, csr);
	if (csr & NICSR5_RI) { n_ri++; rxintr(); }
	if (csr & NICSR5_TI) { n_ti++; txintr(); }
}

static void run(int n) {
	for (int i = 0; i < n; i++) {
		tick();
		if (t->irq) intr();
	}
}

static Frame mkframe(const uint8_t *dst, int len, int seed) {
	Frame f(len);
	memcpy(&f[0], dst, 6);
	memcpy(&f[6], enaddr, 6);
	f[12] = 0x08; f[13] = 0x00;
	for (int i = 14; i < len; i++) f[i] = (uint8_t)(seed * 31 + i * 7);
	return f;
}

static bool dma_wr_ok(uint32_t a) {
	return (a >= RXRING && a < RXRING + 16 * (RXDESCS + 1)) ||
	       (a >= TXRING && a < TXRING + 16 * (TXDESCS + 1)) ||
	       (a >= RXBUF && a < RXBUF + 0x800 * RXDESCS);
}

static bool same(const Frame &a, const Frame &b) { return a.size() == b.size() && !memcmp(&a[0], &b[0], a.size()); }

static uint32_t crc32(const Frame &f) {
	uint32_t c = 0xffffffff;
	for (uint8_t b : f)
		for (int k = 0; k < 8; k++)
			c = ((c ^ (b >> k)) & 1) ? (c >> 1) ^ 0xedb88320 : c >> 1;
	return ~c;
}

// a frame as received: padded to 60 bytes, with its FCS
static Frame fcs(Frame f, bool pad = true) {
	if (pad && f.size() < 60) f.resize(60, 0);
	uint32_t c = crc32(f);
	for (int k = 0; k < 4; k++) f.push_back(c >> (8*k));
	return f;
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	t = new Vvxt_sgec;
	t->reset = 1;
	delay(5);
	t->reset = 0;
	delay(100);

	// attach: rings with a chain descriptor at the end
	memset(mem, 0, sizeof mem);
	for (int i = 0; i < RXDESCS; i++) add_rxbuf(i);
	wr16(rdesc(RXDESCS) + 2, OW);
	mem[rdesc(RXDESCS) + 7] = RDES1_CA;
	wr32(rdesc(RXDESCS) + 12, RXRING);
	wr16(tdesc(TXDESCS) + 2, OW);
	wr16(tdesc(TXDESCS) + 6, TDES1_CA);
	wr32(tdesc(TXDESCS) + 12, TXRING);

	zeinit();
	run(3000);
	CHECK(inq == 0, "setup frame not completed, inq %d", inq);
	CHECK(n_ti > 0, "no transmit interrupt");
	CHECK(tx_seen.empty(), "setup frame went to the line");

	// transmit: 42-byte frame (padded to 60) and a 2-segment frame
	Frame fa = mkframe(mcast, 42, 1);
	Frame fb = mkframe(enaddr, 114, 2);
	memcpy(mem + TXBUF + 1, &fa[0], 42);
	memcpy(mem + TXBUF + 0x103, &fb[0], 14);
	memcpy(mem + TXBUF + 0x201, &fb[14], 100);
	zestart({{TXBUF + 1, 42}});
	zestart({{TXBUF + 0x103, 14}, {TXBUF + 0x201, 100}});
	run(5000);
	CHECK(tx_seen.size() == 2, "tx frames on line: %zu", tx_seen.size());
	if (tx_seen.size() == 2) {
		Frame pa = fa; pa.resize(60, 0);
		CHECK(same(tx_seen[0], pa), "frame A mismatch (len %zu)", tx_seen[0].size());
		CHECK(same(tx_seen[1], fb), "frame B mismatch (len %zu)", tx_seen[1].size());
	}
	CHECK(inq == 0, "tx descriptors outstanding %d", inq);

	// receive: own address, filtered unicast, broadcast, multicast, filtered multicast
	static const uint8_t other[6] = { 0x08, 0x00, 0x2b, 0x99, 0x99, 0x99 };
	static const uint8_t bcast[6] = { 0xff, 0xff, 0xff, 0xff, 0xff, 0xff };
	static const uint8_t omc[6] = { 0x01, 0x00, 0x5e, 0x00, 0x00, 0x02 };
	Frame r1 = mkframe(enaddr, 64, 3), r2 = mkframe(other, 70, 4), r3 = mkframe(bcast, 342, 5);
	Frame r4 = mkframe(mcast, 42, 6), r5 = mkframe(omc, 60, 7);
	int ri0 = n_ri;
	for (auto &f : { r1, r2, r3, r4, r5 }) rx_queue.push_back(f);
	run(20000);
	CHECK(rx_got.size() == 3, "rx frames: %zu", rx_got.size());
	if (rx_got.size() == 3) {
		CHECK(same(rx_got[0], fcs(r1)), "r1 mismatch");
		CHECK(same(rx_got[1], fcs(r3)), "r3 mismatch");
		CHECK(same(rx_got[2], fcs(r4)), "r4 mismatch");
		for (auto d : rx_got_rdes0)
			CHECK((d & (RDES0_FS | RDES0_LS | RDES0_ES | RDES0_DT)) == (RDES0_FS | RDES0_LS),
			      "rdes0 %04x", d);
	}
	CHECK(n_ri > ri0, "no receive interrupt");

	// promiscuous: the filtered unicast now arrives; ring wraps through the chain
	promisc = true;
	ze_setup();
	rx_got.clear(); rx_got_rdes0.clear();
	rx_queue.push_back(r2);
	rx_queue.push_back(r1);
	run(10000);
	CHECK(rx_got.size() == 2, "promisc rx frames: %zu", rx_got.size());
	if (rx_got.size() == 2) {
		CHECK(same(rx_got[0], fcs(r2)), "promisc r2 mismatch");
		CHECK(same(rx_got[1], fcs(r1)), "promisc r1 mismatch");
	}
	promisc = false;
	ze_setup();
	run(3000);

	// internal loopback
	wcsr(CSR6, rcsr(CSR6) & ~(NICSR6_ST | NICSR6_SR));
	wait_csr5(NICSR5_TS | NICSR5_RS, 0, true);
	wcsr(CSR6, rcsr(CSR6) | NICSR6_OM_ILBK);
	wcsr(CSR6, rcsr(CSR6) | NICSR6_ST | NICSR6_SR);
	ilbk = true;
	delay(20);
	CHECK((rcsr(CSR5) & NICSR5_OM) == OM_ILBK, "loopback mode not set");
	rx_got.clear(); rx_got_rdes0.clear();
	size_t txs = tx_seen.size();
	Frame lb = mkframe(enaddr, 99, 8);
	memcpy(mem + TXBUF + 0x400, &lb[0], 99);
	zestart({{TXBUF + 0x400, 99}});
	run(5000);
	CHECK(tx_seen.size() == txs, "loopback frame reached the line");
	CHECK(rx_got.size() == 1, "loopback rx frames: %zu", rx_got.size());
	if (rx_got.size() == 1) {
		CHECK(same(rx_got[0], fcs(lb)), "loopback data mismatch");
		CHECK((rx_got_rdes0[0] & RDES0_DT) == 0x1000, "loopback rdes0 %04x", rx_got_rdes0[0]);
	}

	// software CRC (TDES1<AC>): good, then bad
	Frame sw = fcs(mkframe(enaddr, 80, 9));
	for (int bad = 0; bad < 2; bad++) {
		Frame f = sw;
		if (bad) f[80] ^= 0xff;
		memcpy(mem + TXBUF + 0x400, &f[0], f.size());
		rx_got.clear(); rx_got_rdes0.clear();
		tx_flags = 0x0800;
		zestart({{TXBUF + 0x400, (int)f.size()}});
		run(5000);
		tx_flags = 0;
		CHECK(tx_last_tdes0 == 0x8c00, "AC tdes0 %04x", tx_last_tdes0);
		CHECK(rx_got.size() == 1, "AC rx frames: %zu", rx_got.size());
		if (rx_got.size() == 1) {
			CHECK(same(rx_got[0], f), "AC data mismatch");
			uint16_t want = bad ? (RDES0_ES | 0x0002) : 0;
			CHECK((rx_got_rdes0[0] & (RDES0_ES | 0x0002)) == want, "AC%s rdes0 %04x",
			      bad ? " bad" : "", rx_got_rdes0[0]);
		}
	}

	// forced collision: excessive collisions, nothing received
	wcsr(CSR6, rcsr(CSR6) | NICSR6_FC);
	rx_got.clear(); rx_got_rdes0.clear();
	tx_flags = 0x0001;	// status checked here
	zestart({{TXBUF + 0x400, 99}});
	run(5000);
	tx_flags = 0;
	CHECK(tx_last_tdes0 == 0x8d00, "FC tdes0 %04x", tx_last_tdes0);
	CHECK(rx_got.empty(), "FC rx frames: %zu", rx_got.size());
	wcsr(CSR6, rcsr(CSR6) & ~NICSR6_FC);

	// external loopback: to the line without FCS and back to receive
	wcsr(CSR6, rcsr(CSR6) & ~(NICSR6_ST | NICSR6_SR));
	wait_csr5(NICSR5_TS | NICSR5_RS, 0, true);
	wcsr(CSR6, (rcsr(CSR6) & ~NICSR6_OM) | NICSR6_OM_ELBK);
	wcsr(CSR6, rcsr(CSR6) | NICSR6_ST | NICSR6_SR);
	ilbk = false;
	delay(20);
	rx_got.clear(); rx_got_rdes0.clear();
	txs = tx_seen.size();
	memcpy(mem + TXBUF + 0x400, &lb[0], 99);
	zestart({{TXBUF + 0x400, 99}});
	run(5000);
	CHECK(tx_seen.size() == txs + 1 && same(tx_seen.back(), lb), "external loopback line frame %zu %zu",
	      tx_seen.size() - txs, tx_seen.back().size());
	CHECK(rx_got.size() == 1, "external loopback rx frames: %zu", rx_got.size());
	if (rx_got.size() == 1) {
		CHECK(same(rx_got[0], fcs(lb)), "external loopback data mismatch");
		CHECK((rx_got_rdes0[0] & (RDES0_DT | RDES0_ES)) == 0x2000, "external loopback rdes0 %04x",
		      rx_got_rdes0[0]);
	}

	// imperfect filtering setup frame (SDES1<25>): hash table + one physical address
	wcsr(CSR6, rcsr(CSR6) & ~(NICSR6_ST | NICSR6_SR));
	wait_csr5(NICSR5_TS | NICSR5_RS, 0, true);
	wcsr(CSR6, rcsr(CSR6) & ~NICSR6_OM);
	wcsr(CSR6, rcsr(CSR6) | NICSR6_ST | NICSR6_SR);
	delay(20);
	{
		memset(mem + SETUP, 0, 128);
		uint32_t c = 0xffffffff;
		for (int i = 0; i < 6; i++)
			for (int k = 0; k < 8; k++)
				c = ((c ^ (mcast[i] >> k)) & 1) ? (c >> 1) ^ 0xedb88320 : c >> 1;
		int hsh = c & 0x1ff;
		mem[SETUP + hsh / 8] |= 1 << (hsh % 8);
		memcpy(mem + SETUP + 64, enaddr, 6);
		int idx = nexttx;
		wr16(tdesc(idx) + 6, TDES1_DT_SETUP | TDES1_LS);
		wr16(tdesc(idx) + 10, 128);
		wr32(tdesc(idx) + 12, SETUP);
		wr32(tdesc(idx), 0);
		wr16(tdesc(idx) + 2, OW);
		zekick();
		inq++;
		if (++nexttx == TXDESCS) nexttx = 0;
		run(3000);
		rx_got.clear(); rx_got_rdes0.clear();
		for (auto &f : { r4, r5, r1, r2 }) rx_queue.push_back(f);
		run(20000);
		CHECK(rx_got.size() == 2, "hash rx frames: %zu", rx_got.size());
		if (rx_got.size() == 2) {
			CHECK(same(rx_got[0], fcs(r4)), "hash r4 mismatch");
			CHECK(same(rx_got[1], fcs(r1, false)), "hash r1 mismatch");
		}
	}

	CHECK((rcsr(CSR10) & 0xffff) == 0, "missed frames");
	CHECK((rcsr(CSR10) >> 16 & 0x1f) == 1, "CSR10 revision %u, want the VXT's 1", rcsr(CSR10) >> 16 & 0x1f);

	// boot-load stress: a request, then a 1022-byte reply, LAN broadcasts
	// and multicasts in between, the driver answering late
	{
		int iters = getenv("STRESS") ? atoi(getenv("STRESS")) : 2000;
		int slow = getenv("SLOW") ? atoi(getenv("SLOW")) : 64;	// 1/N chance per clock to service
		int burst = getenv("BURST") ? atoi(getenv("BURST")) : 3;
		if (getenv("SEED")) rng = atoi(getenv("SEED"));
		promisc = false;
		honor_room = true;
		zeinit();
		run(3000);
		rx_got.clear(); rx_got_rdes0.clear(); tx_seen.clear();
		guard = true;
		const uint8_t bcast[6] = { 0xff, 0xff, 0xff, 0xff, 0xff, 0xff };
		std::deque<Frame> want;
		int lost = -1;
		for (int i = 0; i < iters && lost < 0; i++) {
			Frame req = mkframe(bcast, 60, 1000 + i);
			memcpy(mem + TXBUF, &req[0], 60);
			zestart({{TXBUF, 60}});
			size_t n0 = rx_got.size();
			int junk = rnd() % 4 == 0 ? 1 + rnd() % burst : 0;
			int before = junk ? rnd() % (junk + 1) : 0;
			auto lan = [&](int k) {
				Frame j = mkframe(k & 1 ? bcast : mcast, 60 + rnd() % 400, 50000 + i * 4 + k);
				j[6] = 0x02;		// not our address
				rx_queue.push_back(j); want.push_back(fcs(j));
			};
			for (int k = 0; k < before; k++) lan(k);
			Frame rep = mkframe(enaddr, 1022, i);
			rep[12] = 0x60; rep[13] = 0x01;
			rx_queue.push_back(rep); want.push_back(fcs(rep));
			for (int k = before; k < junk; k++) lan(k);
			size_t need = n0 + junk + 1;
			int c = 0;
			while (rx_got.size() < need && c < 400000) {
				tick(); c++;
				if (t->irq && rnd() % slow == 0) intr();
			}
			if (rx_got.size() < need) lost = i;
		}
		CHECK(lost < 0, "stress: frame lost at iteration %d (got %zu)", lost, rx_got.size());
		size_t bad = 0;
		for (size_t k = 0; k < want.size() && k < rx_got.size(); k++)
			if (!same(rx_got[k], want[k])) { if (!bad++) printf("stress: first mismatch at frame %zu, len %zu want %zu, rdes0 %04x\n", k, rx_got[k].size(), want[k].size(), rx_got_rdes0[k]); }
		CHECK(bad == 0, "stress: %zu frames differ", bad);
		CHECK(rx_got.size() == want.size(), "stress: got %zu frames, want %zu", rx_got.size(), want.size());
		CHECK((rcsr(CSR10) & 0xffff) == 0, "stress: missed frames");
		guard = false;
		printf("stress: %d iterations, %zu frames received\n", iters, rx_got.size());
	}
	// receive list of one descriptor, CSR3 written again after each frame
	const uint32_t ONEDESC = 0x1800;
	auto rx_stop_at = [&](uint32_t d) {
		wcsr(CSR6, rcsr(CSR6) & ~NICSR6_SR);
		wait_csr5(NICSR5_RS, 0, true);
		wcsr(CSR3, d);
		wcsr(CSR6, rcsr(CSR6) | NICSR6_SR);
	};
	{
		honor_room = true;
		zeinit();
		run(3000);
		memset(mem + ONEDESC, 0, 32);
		wr16(ONEDESC + 10, 2046);
		wr32(ONEDESC + 12, RXBUF);
		wr16(ONEDESC + 2, OW);
		rx_stop_at(ONEDESC);
		// a frame at a time, the next once the buffer is given back (boot replies)
		std::deque<Frame> want;
		for (int i = 0; i < 20; i++) want.push_back(fcs(mkframe(enaddr, 60 + 37 * i, 300 + i)));
		rx_queue.push_back(mkframe(enaddr, 60, 300));
		std::deque<Frame> got;
		int unsusp = 0;
		for (int c = 0; c < 400000 && got.size() < want.size(); c++) {
			tick();
			if (!t->irq) continue;
			wcsr(CSR5, rcsr(CSR5));
			if (rd16(ONEDESC + 2) & OW) continue;
			int len = rd16(ONEDESC + 2);
			got.push_back(Frame(mem + RXBUF, mem + RXBUF + len));
			// as the boot ROM: wait until the list is seen used up
			int k = 0;
			while (k < 400 && (rcsr(CSR5) & NICSR5_RS) != 0x00800000) { delay(5); k++; }
			if (k == 400) unsusp++;
			wr32(ONEDESC, 0);
			wr16(ONEDESC + 2, OW);
			wcsr(CSR3, ONEDESC);
			wcsr(CSR2, 1);
			int i = got.size();
			if (i < 20) rx_queue.push_back(mkframe(enaddr, 60 + 37 * i, 300 + i));
		}
		CHECK(unsusp == 0, "one-buffer ring: %d times not suspended after the frame", unsusp);
		size_t ok = 0;
		for (size_t k = 0; k < got.size() && k < want.size(); k++) ok += same(got[k], want[k]);
		CHECK(got.size() == want.size() && ok == want.size(), "one-buffer ring: %zu frames, %zu right, of %zu",
		      got.size(), ok, want.size());
		rx_queue.clear(); rx_pos = 0;
	}

	// missed frame count: each frame for this station without a buffer
	{
		static const uint8_t other[6] = { 0x08, 0x00, 0x2b, 0x99, 0x99, 0x99 };
		honor_room = false; force_line = true;
		zeinit();
		run(3000);
		memset(mem + ONEDESC, 0, 32);		// not owned
		rx_stop_at(ONEDESC);
		delay(100);
		rcsr(CSR10);
		for (int i = 0; i < 16; i++) rx_queue.push_back(mkframe(enaddr, 60, 400 + i));
		for (int i = 0; i < 5; i++) rx_queue.push_back(mkframe(other, 60, 420 + i));
		for (int i = 0; i < 3; i++) rx_queue.push_back(mkframe(enaddr, 60, 430 + i));
		while (!rx_queue.empty()) tick();
		delay(20);
		uint32_t m = rcsr(CSR10) & 0xffff;
		CHECK(m == 19, "missed frames %u, want 19 (frames for others left out)", m);
		// a frame lost in the clock of the read
		rx_queue.push_back(mkframe(enaddr, 60, 440));
		while (rx_pos < 59) tick();
		tick();				// the last byte; the FCS's last 4 clocks later
		delay(3);
		m = rcsr(CSR10) & 0xffff;		// in the clock the frame ends
		CHECK(m == 0, "missed frames %u at the read", m);
		delay(20);
		m = rcsr(CSR10) & 0xffff;
		CHECK(m == 1, "missed frames %u, the loss in the read clock", m);
		force_line = false;
		rx_queue.clear(); rx_pos = 0;
	}

	// perfect filter: all 16 setup frame entries
	{
		honor_room = true;
		zeinit();
		run(3000);
		memset(mem + SETUP, 0, 128);
		for (int k = 0; k < 16; k++) {
			uint8_t a[6] = { 0x09, 0x00, 0x2b, 0x00, 0x01, (uint8_t)k };
			memcpy(mem + SETUP + 8 * k, k ? a : enaddr, 6);
		}
		int idx = nexttx;
		wr16(tdesc(idx) + 6, TDES1_DT_SETUP);
		wr16(tdesc(idx) + 10, 128);
		wr32(tdesc(idx) + 12, SETUP);
		wr32(tdesc(idx), 0);
		wr16(tdesc(idx) + 2, OW);
		zekick();
		inq++;
		if (++nexttx == TXDESCS) nexttx = 0;
		run(3000);
		rx_got.clear(); rx_got_rdes0.clear();
		std::deque<Frame> want;
		for (int k : { 13, 14, 15, 16, 0 }) {
			uint8_t a[6] = { 0x09, 0x00, 0x2b, 0x00, 0x01, (uint8_t)k };
			Frame f = mkframe(k ? a : enaddr, 64, 500 + k);
			rx_queue.push_back(f);
			if (k != 16) want.push_back(fcs(f));
		}
		run(20000);
		size_t ok = 0;
		for (size_t k = 0; k < rx_got.size() && k < want.size(); k++) ok += same(rx_got[k], want[k]);
		CHECK(rx_got.size() == want.size() && ok == want.size(), "16 filter entries: %zu frames, %zu right, of %zu",
		      rx_got.size(), ok, want.size());
		{	// shortest runt kept with CSR6<PB>, at one byte a clock: entry 16 decided in time
			rx_got.clear(); rx_got_rdes0.clear();
			runts = true;
			wcsr(CSR6, rcsr(CSR6) | NICSR6_PB);
			uint8_t a[6] = { 0x09, 0x00, 0x2b, 0x00, 0x01, 15 };
			Frame f = mkframe(a, 20, 520), g = mkframe(a, 19, 521);
			rx_queue.push_back(f); rx_queue.push_back(g);
			run(20000);
			CHECK(rx_got.size() == 1 && same(rx_got[0], fcs(f, false)), "PB: %zu frames, want the 24-byte one", rx_got.size());
			if (rx_got.size() == 1)
				CHECK((rx_got_rdes0[0] & (RDES0_ES | RDES0_RF | RDES0_LS)) == (RDES0_ES | RDES0_RF | RDES0_LS),
				      "PB: rdes0 %04x, want ES and RF", rx_got_rdes0[0]);
			wcsr(CSR6, rcsr(CSR6) & ~NICSR6_PB);
			rx_got.clear(); rx_got_rdes0.clear();
			rcsr(CSR10);
			rx_queue.push_back(f);
			rx_queue.push_back(mkframe(a, 59, 522));
			Frame h = mkframe(a, 60, 523);
			rx_queue.push_back(h);
			run(20000);
			CHECK(rx_got.size() == 1 && same(rx_got[0], fcs(h)), "runts: %zu frames kept, want only the 64-byte one", rx_got.size());
			CHECK((rcsr(CSR10) & 0xffff) == 0, "runts counted as missed");
			runts = false;
		}
		CHECK((rcsr(CSR10) & 0xffff) == 0, "filter: missed frames");
	}

	// internal loopback selected while a line frame is arriving: the mode
	// changes after that frame, which is dropped, and the loopback frame is whole
	{
		zeinit();
		run(3000);
		wcsr(CSR6, rcsr(CSR6) & ~(NICSR6_ST | NICSR6_SR));
		wait_csr5(NICSR5_TS | NICSR5_RS, 0, true);
		rx_got.clear(); rx_got_rdes0.clear();
		size_t txs = tx_seen.size();
		rx_queue.push_back(mkframe(enaddr, 1000, 600));
		while (rx_pos < 300) tick();
		wcsr(CSR6, rcsr(CSR6) | NICSR6_OM_ILBK);
		wcsr(CSR6, rcsr(CSR6) | NICSR6_ST | NICSR6_SR);
		ilbk = true;
		Frame lb = mkframe(enaddr, 99, 601);
		memcpy(mem + TXBUF + 0x400, &lb[0], 99);
		zestart({{TXBUF + 0x400, 99}});
		run(5000);
		CHECK(rx_queue.empty(), "line frame not sent");
		CHECK((rcsr(CSR5) & NICSR5_OM) == OM_ILBK, "loopback mode not set");
		CHECK(tx_seen.size() == txs, "mid-frame loopback: frame reached the line");
		CHECK(rx_got.size() == 1, "mid-frame loopback: rx frames %zu", rx_got.size());
		if (rx_got.size() == 1)
			CHECK(same(rx_got[0], fcs(lb)), "mid-frame loopback: data mismatch (len %zu)", rx_got[0].size());
		CHECK(inq == 0, "mid-frame loopback: tx descriptors outstanding %d", inq);
		ilbk = false;
	}

	// internal loopback selected while a committed frame drains to the line:
	// the frame goes out whole, then the mode changes
	{
		zeinit();
		run(3000);
		rx_got.clear(); rx_got_rdes0.clear();
		size_t txs = tx_seen.size();
		Frame big = mkframe(mcast, 1500, 602);
		memcpy(mem + TXBUF + 0x400, &big[0], 1500);
		zestart({{TXBUF + 0x400, 1500}});
		for (int i = 0; i < 20000 && tx_cur.size() < 100; i++) run(1);
		CHECK(tx_seen.size() == txs, "drain case: frame finished before the switch");
		wcsr(CSR6, rcsr(CSR6) & ~(NICSR6_ST | NICSR6_SR));
		wait_csr5(NICSR5_TS | NICSR5_RS, 0, true);
		run(200);	// the TI of the frame's descriptor comes once the process stops
		wcsr(CSR6, rcsr(CSR6) | NICSR6_OM_ILBK);
		wcsr(CSR6, rcsr(CSR6) | NICSR6_ST | NICSR6_SR);
		ilbk = true;
		run(5000);
		CHECK(tx_seen.size() == txs + 1 && same(tx_seen.back(), big),
		      "drain case: %zu line frames, last %zu bytes, %zu unterminated",
		      tx_seen.size() - txs, tx_seen.size() > txs ? tx_seen.back().size() : 0, tx_cur.size());
		CHECK((rcsr(CSR5) & NICSR5_OM) == OM_ILBK, "drain case: loopback mode not set");
		rx_got.clear(); rx_got_rdes0.clear();
		txs = tx_seen.size();
		Frame lb = mkframe(enaddr, 99, 603);
		memcpy(mem + TXBUF + 0x400, &lb[0], 99);
		zestart({{TXBUF + 0x400, 99}});
		run(5000);
		CHECK(tx_seen.size() == txs, "drain case: loopback frame reached the line");
		CHECK(rx_got.size() == 1 && same(rx_got[0], fcs(lb)), "drain case: loopback rx frames %zu",
		      rx_got.size());
		ilbk = false;
		tx_cur.clear();
	}

	// reset while a frame is copied: ID comes after the reset is done, and a
	// register written once ID is seen keeps its value
	{
		honor_room = true;
		zeinit();
		run(3000);
		rx_queue.push_back(mkframe(enaddr, 1500, 700));
		while (!rx_queue.empty()) tick();
		delay(10);
		wcsr(CSR6, NICSR6_RE);
		int k = 0;
		while (k < 20000 && !(rcsr(CSR5) & NICSR5_ID)) k++;
		CHECK(k < 20000, "reset in frame: no ID");
		wcsr(CSR3, ONEDESC);
		uint32_t c3 = rcsr(CSR3);
		CHECK(c3 == ONEDESC, "reset in frame: CSR3 %08x after ID, want %08x", c3, ONEDESC);
		delay(8000);
		rx_queue.clear(); rx_pos = 0;
	}

	// CSR3 written while the suspended receiver looks at its list
	{
		const uint32_t D2 = 0x1840;
		honor_room = true;
		zeinit();
		run(3000);
		memset(mem + ONEDESC, 0, 32);		// not owned
		rx_stop_at(ONEDESC);
		wait_csr5(NICSR5_RS, 0x00800000, true);
		memset(mem + D2, 0, 32);
		wr16(D2 + 10, 2046);
		wr32(D2 + 12, RXBUF);
		wr16(D2 + 2, OW);
		wcsr(CSR5, rcsr(CSR5));
		// the poll's descriptor read is under way when CSR3 is written
		dma_extra = 16;
		t->sel = 1; t->wr = 1; t->addr = CSR2 >> 2; t->be = 0xf; t->wdata = 1;
		delay(4);
		t->sel = 1; t->wr = 1; t->addr = CSR3 >> 2; t->be = 0xf; t->wdata = D2;
		delay(4);
		dma_extra = 0;
		uint32_t c3 = rcsr(CSR3);
		CHECK(c3 == D2, "CSR3 at the look: %08x, want %08x", c3, D2);
		delay(200);
		CHECK(!(rcsr(CSR5) & NICSR5_RU), "CSR3 at the look: RU from the old list");
		Frame f = mkframe(enaddr, 200, 710);
		rx_queue.push_back(f);
		delay(3000);			// less than the suspended process's own re-look
		CHECK(!(rd16(D2 + 2) & OW), "CSR3 at the look: new list not used");
		if (!(rd16(D2 + 2) & OW)) {
			int len = rd16(D2 + 2);
			CHECK(same(Frame(mem + RXBUF, mem + RXBUF + len), fcs(f)), "CSR3 at the look: data (len %d)", len);
		}
		CHECK(rd32(ONEDESC) == 0, "CSR3 at the look: old descriptor written");
		rx_queue.clear(); rx_pos = 0;
	}

	// RU each time the list is used up, also after a refill without a poll
	{
		honor_room = true;
		zeinit();
		run(3000);
		rx_got.clear(); rx_got_rdes0.clear();
		wcsr(CSR5, rcsr(CSR5));
		rcsr(CSR10);
		for (int i = 0; i < RXDESCS + 1; i++) rx_queue.push_back(mkframe(enaddr, 60, 720 + i));
		delay(10000);
		uint32_t c5 = rcsr(CSR5);
		CHECK(c5 & NICSR5_RU, "RU: not set at the first use-up, csr5 %08x", c5);
		wcsr(CSR5, c5);
		rxintr();			// buffers given back, no poll
		CHECK(rx_got.size() == RXDESCS, "RU: %zu frames, want %d", rx_got.size(), RXDESCS);
		CHECK((rcsr(CSR10) & 0xffff) == 1, "RU: the frame without a buffer not counted");
		for (int i = 0; i < RXDESCS; i++) rx_queue.push_back(mkframe(enaddr, 60, 730 + i));
		delay(20000);
		c5 = rcsr(CSR5);
		CHECK((c5 & NICSR5_RS) == 0x00800000, "RU: not suspended again, csr5 %08x", c5);
		CHECK(c5 & NICSR5_RU, "RU: not set after the refill, csr5 %08x", c5);
		wcsr(CSR5, c5);
		rxintr();
		CHECK(rx_got.size() == 2 * RXDESCS, "RU: %zu frames, want %d", rx_got.size(), 2 * RXDESCS);
		rx_queue.clear(); rx_pos = 0;
	}

	// data chaining: next buffer through a chain descriptor; then no next buffer,
	// directly and through the chain, so the frame ends in the first with LS and LE
	{
		const uint32_t D1 = 0x1800, DC = 0x1810, D2 = 0x1840, LE = 0x4000;
		honor_room = true;
		zeinit();
		run(3000);
		for (int pass = 0; pass < 3; pass++) {
			memset(mem + D1, 0, 0x60);
			wr16(D1 + 10, 256);
			wr32(D1 + 12, RXBUF);
			wr16(D1 + 2, OW);
			if (pass != 1) {
				wr16(DC + 2, OW);
				mem[DC + 7] = RDES1_CA;
				wr32(DC + 12, D2);
				wr16(D2 + 10, 2046);
				wr32(D2 + 12, RXBUF + 0x800);
				wr16(D2 + 2, pass ? 0 : OW);
			}
			wcsr(CSR6, rcsr(CSR6) & ~NICSR6_SR);
			wait_csr5(NICSR5_RS, 0, true);
			wcsr(CSR6, rcsr(CSR6) & ~NICSR6_DC);
			wcsr(CSR3, D1);
			wcsr(CSR6, rcsr(CSR6) | NICSR6_SR);
			Frame f = fcs(mkframe(enaddr, 600, 740 + pass));
			rx_queue.push_back(mkframe(enaddr, 600, 740 + pass));
			delay(10000);
			uint16_t r0 = rd16(D1), o1 = rd16(D1 + 2);
			if (pass == 0) {
				uint16_t r2 = rd16(D2), o2 = rd16(D2 + 2);
				CHECK(!(o1 & OW) && (r0 & (RDES0_FS | RDES0_LS | RDES0_ES)) == RDES0_FS,
				      "chain: first rdes0 %04x %04x", r0, o1);
				CHECK(!(o2 & OW) && (r2 & (RDES0_FS | RDES0_LS | RDES0_ES)) == RDES0_LS,
				      "chain: second rdes0 %04x %04x", r2, o2);
				Frame g(mem + RXBUF, mem + RXBUF + 256);
				g.insert(g.end(), mem + RXBUF + 0x800, mem + RXBUF + 0x800 + f.size() - 256);
				CHECK(same(g, f) && o2 == f.size(), "chain: data, length %u", o2);
				CHECK(rd32(DC) == 0x80000000u, "chain: chain descriptor written %08x", rd32(DC));
			} else {
				CHECK(!(o1 & OW) && (r0 & (RDES0_FS | RDES0_LS | RDES0_ES | LE)) ==
				      (RDES0_FS | RDES0_LS | RDES0_ES | LE), "no next buffer: rdes0 %04x %04x", r0, o1);
				CHECK(rd32(DC) == (pass == 2 ? 0x80000000u : 0), "no next buffer: next descriptor written %08x", rd32(DC));
				CHECK(rd32(D2) == 0, "no next buffer: buffer after the chain written %08x", rd32(D2));
			}
		}
		rx_queue.clear(); rx_pos = 0;
	}

	printf("cycles %llu, irqs %d (TI %d, RI %d)\n", (unsigned long long)cyc, n_irq, n_ti, n_ri);
	printf(fails ? "FAILED (%d)\n" : "PASS\n", fails);
	delete t;
	return fails ? 1 : 0;
}
