// Unit test for vxt_netring: a DDRAM model (random busy, random read
// latency, burst checks) whose window is serviced by a model of Main's
// generic bridge, and SGEC line-side models.
#include "Vvxt_netring.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <deque>
#include <vector>

typedef std::vector<uint8_t> Frame;

static Vvxt_netring *t;
static uint64_t cyc;
static int fails;

#define CHECK(c, ...) do { if (!(c)) { printf("FAIL %s:%d @%llu: ", __FILE__, __LINE__, \
	(unsigned long long)cyc); printf(__VA_ARGS__); printf("\n"); fails++; } } while (0)

static unsigned rng = 777;
static unsigned rnd() { rng = rng * 1103515245 + 12345; return (rng >> 16) & 0x7fff; }

static const uint32_t BASE = 0x06080000;
static const uint64_t MAGIC = 0x3154454E5254534DULL;
static const uint32_t SLOTS = 8;
static uint64_t win[0x2000];	// 64 KB window, word-addressed

// ---------------- DDRAM model ----------------
static int wr_left;		// beats left in the write burst
static uint32_t wr_addr, wr_cnt;
static struct Rd { uint32_t addr; int n; } rd_cur;
static std::deque<Rd> rd_q;
static int rd_wait;
static bool busy_pct;

static uint64_t &wword(uint32_t a)
{
	static uint64_t dummy;
	CHECK(a >= BASE && a < BASE + 0x2000, "DDR address %08x outside the window", a);
	return (a >= BASE && a < BASE + 0x2000) ? win[a - BASE] : dummy;
}

static int magic_writes;

static void ddr_pre_edge()
{
	bool busy = busy_pct && (rnd() % 4 == 0);
	t->ddr_busy = busy;
	t->ddr_dout_ready = 0;
	// read data return
	if (rd_cur.n == 0 && !rd_q.empty()) { rd_cur = rd_q.front(); rd_q.pop_front(); rd_wait = 2 + rnd() % 8; }
	if (rd_cur.n) {
		if (rd_wait) rd_wait--;
		else if (rnd() % 5) {
			t->ddr_dout = wword(rd_cur.addr++);
			t->ddr_dout_ready = 1;
			rd_cur.n--;
		}
	}
	if (busy) return;
	CHECK(t->ddr_be == 0xFF, "byte enables %02x", t->ddr_be);
	CHECK(!(t->ddr_we && t->ddr_rd), "rd and we together");
	if (t->ddr_we) {
		if (!wr_left) {
			CHECK(t->ddr_burstcnt != 0, "zero burst");
			wr_left = t->ddr_burstcnt; wr_addr = t->ddr_addr; wr_cnt = t->ddr_burstcnt;
		} else
			CHECK(t->ddr_addr == wr_addr && t->ddr_burstcnt == wr_cnt, "address/count changed in a burst");
		if (wr_addr + (wr_cnt - wr_left) == BASE + 7) magic_writes++;
		wword(wr_addr + (wr_cnt - wr_left)) = t->ddr_din;
		wr_left--;
	} else if (t->ddr_rd) {
		CHECK(!wr_left, "read inside a write burst");
		CHECK(t->ddr_burstcnt != 0, "zero read burst");
		rd_q.push_back({t->ddr_addr, t->ddr_burstcnt});
	} else
		CHECK(!wr_left, "write burst broken off");
}

// ---------------- Main model ----------------
static bool main_on = true;
static uint32_t m_tx_rd, m_rx_wr, m_epoch = 0x100;
static std::deque<Frame> to_guest;	// frames Main will put in RX slots
static std::vector<Frame> from_guest;

static void main_poll()
{
	if (!main_on || win[7] != MAGIC) return;
	uint32_t tx_wr = (uint32_t)win[1], rx_rd = (uint32_t)win[4];
	if ((win[0] & 0xFF) != m_epoch || tx_wr - m_tx_rd > SLOTS || m_rx_wr - rx_rd > SLOTS) {
		m_epoch = win[0] & 0xFF;
		uint32_t c = (uint32_t)win[2];
		m_tx_rd = (tx_wr - c <= SLOTS) ? c : tx_wr;
		m_rx_wr = rx_rd;
		win[2] = m_tx_rd; win[3] = m_rx_wr;
	}
	for (; m_tx_rd != tx_wr; m_tx_rd++) {
		uint64_t *s = win + 0x200 + (m_tx_rd & (SLOTS - 1)) * 0x100;
		uint32_t len = s[0] & 0xFFFF;
		uint8_t *p = (uint8_t *)(s + 1);
		from_guest.push_back(Frame(p, p + len));
	}
	win[2] = m_tx_rd;
	while (!to_guest.empty() && m_rx_wr - rx_rd < SLOTS) {
		Frame &f = to_guest.front();
		uint64_t *s = win + 0xA00 + (m_rx_wr & (SLOTS - 1)) * 0x100;
		memcpy(s + 1, f.data(), f.size());
		s[0] = f.size();
		to_guest.pop_front();
		win[3] = ++m_rx_wr;
	}
}

// ---------------- SGEC models ----------------
static std::deque<Frame> tx_q;		// frames the SGEC sends
static size_t tx_pos;
static std::vector<Frame> rx_seen;	// frames the SGEC received
static Frame rx_cur;
static int tx_stall_cycles;
static int abort_on_last;		// raise tx_abort with the last byte of a frame
// receive FIFO drained at 4 bytes per 20 clocks, slower than the line
static int rx_fifo, rx_fifo_max, rx_room_waits;

static void sgec_pre_edge()
{
	t->tx_valid = 0;
	t->tx_last = 0;
	t->rx_room = rx_fifo <= 4096 - 1540;
	if (!t->rx_room) rx_room_waits++;
	if (!tx_q.empty()) {
		Frame &f = tx_q.front();
		t->tx_valid = 1;
		t->tx_data = f[tx_pos];
		t->tx_last = (tx_pos == f.size() - 1);
	}
	if (abort_on_last) t->tx_abort = t->tx_valid && t->tx_last;
}

static void sgec_post_edge(bool took)
{
	if (took) {
		if (++tx_pos == tx_q.front().size()) { tx_q.pop_front(); tx_pos = 0; }
	}
	if (cyc % 20 == 0) rx_fifo -= rx_fifo < 4 ? rx_fifo : 4;
	if (t->rx_valid) {
		if (++rx_fifo > rx_fifo_max) rx_fifo_max = rx_fifo;
		rx_cur.push_back(t->rx_data);
		if (t->rx_last) { rx_seen.push_back(rx_cur); rx_cur.clear(); }
	} else
		CHECK(!t->rx_last, "rx_last without rx_valid");
}

static void tick()
{
	ddr_pre_edge();
	sgec_pre_edge();
	t->clk = 0; t->eval();
	bool took = t->tx_valid && t->tx_ready;
	if (t->tx_valid && !t->tx_ready) tx_stall_cycles++;
	t->clk = 1; t->eval();
	sgec_post_edge(took);
	if (cyc % (20 + rnd() % 40) == 0) main_poll();
	cyc++;
}

static void run(int n) { while (n--) tick(); }

static Frame mkframe(int len, int seed)
{
	Frame f(len);
	for (int i = 0; i < len; i++) f[i] = (uint8_t)(seed * 31 + i * 7);
	return f;
}

static void reset_core()
{
	t->reset = 1; run(4); t->reset = 0;
}

static uint64_t cfg_word(int iface, bool mac_ok, uint64_t mac)
{
	uint64_t c = 1 | 3u << 8 | (uint64_t)iface << 12 | (uint64_t)mac_ok << 15;
	for (int i = 0; i < 6; i++) c |= ((mac >> (40 - 8 * i)) & 0xFF) << (16 + 8 * i);
	return c;
}

int main(int argc, char **argv)
{
	Verilated::commandArgs(argc, argv);
	t = new Vvxt_netring;
	const uint64_t mac = 0x08002B123456ULL;
	t->enable = 1; t->iface = 1; t->mac_ok = 1; t->mac = mac;
	busy_pct = true;
	reset_core();
	run(300);

	// header after a start
	CHECK((win[0] >> 32) == 0x4D4E4554 && (win[0] & 0xFF) == 1, "word 0 %016llx", (unsigned long long)win[0]);
	CHECK(win[6] == cfg_word(1, true, mac), "word 6 %016llx", (unsigned long long)win[6]);
	CHECK(win[7] == MAGIC, "magic");
	CHECK(((uint8_t *)win)[0x32] == 0x08 && ((uint8_t *)win)[0x37] == 0x56, "MAC bytes in memory order");

	// Main's MAC reaches the core
	win[5] = 0x8000000000000000ULL | 0x0302012B0008ULL;
	run(300);
	CHECK(t->main_mac_ok && t->main_mac == 0x08002B010203ULL, "main_mac %012llx", (unsigned long long)t->main_mac);
	// as Main writes it without a guest MAC: 02-4D and eth0 bytes 2-5
	{
		uint8_t mb[8] = { 0x02, 0x4D, 0x22, 0x33, 0x44, 0x55, 0, 0x80 };
		memcpy(&win[5], mb, 8);
	}
	run(300);
	CHECK(t->main_mac_ok && t->main_mac == 0x024D22334455ULL, "main_mac %012llx", (unsigned long long)t->main_mac);

	// TX: random lengths in order, runts and giants dropped
	std::vector<Frame> tx_ref;
	for (int i = 0; i < 40; i++) {
		int len = (i % 9 == 0) ? 1536 : 14 + rnd() % 1500;
		Frame f = mkframe(len, i);
		tx_q.push_back(f);
		tx_ref.push_back(f);
		if (i == 10) tx_q.push_back(mkframe(10, 99));
		if (i == 20) tx_q.push_back(mkframe(1600, 98));
	}
	// RX at the same time
	std::vector<Frame> rx_ref;
	for (int i = 0; i < 40; i++) {
		int len = (i % 7 == 0) ? 1536 : 1 + rnd() % 1536;
		Frame f = mkframe(len, 100 + i);
		to_guest.push_back(f);
		if (f.size() < 60) f.resize(60, 0);	// as a sender pads it
		rx_ref.push_back(f);
	}
	for (int i = 0; i < 400000 && (!tx_q.empty() || from_guest.size() < tx_ref.size() || rx_seen.size() < rx_ref.size()); i++) tick();
	run(2000);
	CHECK(from_guest.size() == tx_ref.size(), "TX frames %zu of %zu", from_guest.size(), tx_ref.size());
	for (size_t i = 0; i < tx_ref.size() && i < from_guest.size(); i++)
		CHECK(from_guest[i] == tx_ref[i], "TX frame %zu differs (len %zu vs %zu)", i, from_guest[i].size(), tx_ref[i].size());
	CHECK(rx_seen.size() == rx_ref.size(), "RX frames %zu of %zu", rx_seen.size(), rx_ref.size());
	for (size_t i = 0; i < rx_ref.size() && i < rx_seen.size(); i++)
		CHECK(rx_seen[i] == rx_ref[i], "RX frame %zu differs (len %zu vs %zu)", i, rx_seen[i].size(), rx_ref[i].size());
	CHECK(tx_stall_cycles > 0, "TX backpressure never exercised");
	CHECK(rx_room_waits > 0, "RX backpressure never exercised");
	CHECK(rx_fifo_max <= 4096, "receive FIFO overran: %d bytes", rx_fifo_max);

	// a bad RX length is skipped
	{
		uint32_t rx_rd = (uint32_t)win[4];
		uint64_t *s = win + 0xA00 + (m_rx_wr & (SLOTS - 1)) * 0x100;
		s[0] = 0;
		win[3] = ++m_rx_wr;
		size_t n = rx_seen.size();
		run(500);
		CHECK((uint32_t)win[4] == rx_rd + 1 && rx_seen.size() == n, "zero-length slot not skipped");
	}

	// declared once: no rewrites while the header is intact
	{
		int n = magic_writes;
		run(20000);
		CHECK(magic_writes == n, "header rewritten without cause");
	}

	// Main's first-pass purge: the next poll restores the magic
	win[7] = 0;
	run(300);
	CHECK(win[7] == MAGIC, "purged magic not restored");
	win[6] = 0;
	run(300);
	CHECK(win[6] != 0 && win[7] == MAGIC, "purged configuration not restored");

	// a new interface is declared at once
	t->iface = 4; t->mac_ok = 0;
	run(200);
	CHECK(win[6] == cfg_word(4, false, mac), "word 6 after the change %016llx", (unsigned long long)win[6]);

	// Main restart under the running core: counters adopted, traffic goes on
	m_tx_rd = 0; m_rx_wr = 0; m_epoch = 0x100;
	from_guest.clear(); rx_seen.clear();
	tx_q.push_back(mkframe(64, 1)); to_guest.push_back(mkframe(65, 2));
	run(3000);
	CHECK(from_guest.size() == 1 && from_guest[0] == mkframe(64, 1), "TX after Main restart");
	CHECK(rx_seen.size() == 1 && rx_seen[0] == mkframe(65, 2), "RX after Main restart");

	// SGEC reset inside a frame: the part taken is dropped, the next frame is whole
	{
		from_guest.clear();
		tx_q.push_back(mkframe(300, 6));
		for (int i = 0; i < 20000 && tx_pos < 150; i++) tick();
		CHECK(tx_pos >= 150, "cut frame not taken");
		tx_q.pop_front(); tx_pos = 0;		// the SGEC stops sending
		t->tx_abort = 1; run(8); t->tx_abort = 0;
		tx_q.push_back(mkframe(100, 7));
		run(3000);
		CHECK(from_guest.size() == 1 && from_guest[0] == mkframe(100, 7),
		      "frame after a reset inside a frame: %zu frames, len %zu", from_guest.size(),
		      from_guest.empty() ? 0 : from_guest[0].size());
		// reset with nothing in progress, and one held in the same clock as
		// the last byte: both frames kept
		from_guest.clear();
		t->tx_abort = 1; run(8); t->tx_abort = 0;
		tx_q.push_back(mkframe(80, 8));
		abort_on_last = 1;
		run(3000);
		abort_on_last = 0; t->tx_abort = 0;
		tx_q.push_back(mkframe(90, 9));
		run(3000);
		CHECK(from_guest.size() == 2 && from_guest[0] == mkframe(80, 8) && from_guest[1] == mkframe(90, 9),
		      "frames around an idle reset: %zu", from_guest.size());
	}

	// disable: magic withdrawn, TX dropped without stalling
	t->enable = 0;
	run(200);
	CHECK(win[7] == 0, "magic not withdrawn");
	from_guest.clear();
	tx_q.push_back(mkframe(100, 3));
	run(500);
	CHECK(tx_q.empty() && from_guest.empty(), "TX while disabled");

	// a core reset: new epoch, counters from 0, declared again
	t->enable = 1;
	reset_core();
	run(400);
	CHECK((win[0] & 0xFF) == 2 && (uint32_t)win[1] == 0 && (uint32_t)win[4] == 0 && win[7] == MAGIC,
	      "restart header %016llx", (unsigned long long)win[0]);
	from_guest.clear(); rx_seen.clear();
	tx_q.push_back(mkframe(200, 4)); to_guest.push_back(mkframe(201, 5));
	run(3000);
	CHECK(from_guest.size() == 1 && from_guest[0] == mkframe(200, 4), "TX after restart");
	CHECK(rx_seen.size() == 1 && rx_seen[0] == mkframe(201, 5), "RX after restart");

	printf("%s: %d failures, %llu cycles\n", fails ? "FAIL" : "PASS", fails, (unsigned long long)cyc);
	delete t;
	return fails ? 1 : 0;
}
