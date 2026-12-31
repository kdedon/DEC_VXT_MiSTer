// tb_vxt.cpp - VXT 2000 full-system simulation driver.
//
//   sim/obj_vxt/Vtb_vxt +rom=<vxt_rom.bin> [+mem=0..7] [+disp=0..2] [+gfx]
//       [+test] [+max_ms=N] [+idle_ms=N] [+after_ms=N] [+ppm=file]
//       [+pc_ms=N] [+scan=file] [+kbdtap] [+trace=N [+trace_ms=T]] [+qscr=T]
//       [+trace_en] [+trace_test] [+type=STR] [+net=DIR[,NAME=FILE...]] [+dump=file]
//       [+spx=1|2 +spxrom=<VXT_SPX.bin>] [+spxspeed=0..2] [+spxlog] [+pcwatch=A]
//       [+kbdrom=<23-LK401.BIN>] [+junk_ms=N] [+sglog] [+netsave] [+lose=N]
//       [+fwlo=<23-249E8.e35>] [+fwhi=<23-250E8.e36>] [+fwexp=FILE [+fwheld]]
//   (+rom=- sends no boot ROM)
//
// +osdtake (with +kbdrom): once the CPU runs, loads the keyboard ROM again,
// which must not hold the CPU, then mounts an NVR image, which must hold it
// and release it; prints OSDTAKE PASS/FAIL.
//
// +type: typed on channel A (with a CR) at the first ">>>" (prompt
// detection then rearms). +net: enables the network ring and plays Main's
// side of it in DDRAM, serving MOP loads from DIR through mopsrv.py (each
// NAME=FILE a --map). +dump: RAM 0-18 MB to a file at the end.
//
// Plays hps_io: SDRAM size, the ROM download (ioctl index 0), then runs
// until the console prompt ">>>" (plus after_ms), max_ms of simulated
// time, or idle_ms without an LED change or console character. Prints the
// LED codes and channel A's output (tb_vxt.v); with +pc_ms the CPU's PC
// every N ms. At the end the mono frame buffer window (in RAM) goes to a
// PPM, 2048 pixels a line (the raw 1 bit per pixel layout), and one frame
// of the video output (the active area) to +scan (default vxt_scan.ppm).
// +spx selects the SPX board (1 colour, 2 greyscale); its option ROM is
// downloaded as boot1.rom (index 0x40). +kbdrom: the LK401 ROM, as
// boot2.rom (index 0x80). Missing ROMs are sent empty so the CPU starts.
// +fwlo/+fwhi: the boot ROM's EPROM dumps, sent before the ROM as Main
// sends remembered OSD picks (index 4, 5). +fwexp: once the CPU leaves
// reset (or 50 ms after the downloads with +fwheld, which expects it held)
// the boot ROM image in SDRAM must equal FILE; prints FWCHECK PASS/FAIL.

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <deque>
#include <map>
#include <unistd.h>
#include <sys/wait.h>
#include "Vtb_vxt.h"
#include "Vtb_vxt___024root.h"
#include "verilated.h"
#ifdef SAVABLE
#include "verilated_save.h"
#endif

static Vtb_vxt *tb;
static uint64_t cycles;

// channel A's receive line: characters sent at 9600 baud, 8N1
static std::deque<char> txq;
static int tx_bit = -1;              // -1 idle, 0 start, 1-8 data, 9 stop
static uint32_t tx_clk;
static uint8_t tx_ch;
static const uint32_t BIT_CLKS = 50000000 / 9600;

static bool net_on;
static uint64_t lose_at;	// +lose=N: drop the server's Nth reply
static void ddr_step(Vtb_vxt *t);

// +sglog: SGEC CSR writes, SGEC DMA (consecutive addresses as one range),
// CPU writes to the first 64 bytes of the mono frame buffer
static bool sglog;
static uint32_t dr_lo, dr_hi; static int dr_wr = -1; static uint64_t dr_cyc;
static void dma_flush() {
	if (dr_wr >= 0)
		printf("[%llu] sg %s %08x-%08x\n", (unsigned long long)dr_cyc, dr_wr ? "W" : "R", dr_lo, dr_hi + 3);
	dr_wr = -1;
}
static void sg_watch() {
	auto *R = tb->rootp;
#define IO(x) R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__##x
	if (IO(sgec__DOT__sel) && IO(sgec__DOT__wr)) {
		static uint64_t last; uint64_t c = cycles;
		if (c != last + 1) {
			dma_flush();
			printf("[%llu] CSR%d <= %08x\n", (unsigned long long)c, IO(sgec__DOT__addr), IO(sgec__DOT__wdata));
		}
		last = c;
	}
	if (IO(sg_ack) && IO(sg_req)) {
		uint32_t a = IO(sg_addr) << 2; int w = IO(sg_wr);
		if (dr_wr == w && a == dr_hi + 4) dr_hi = a;
		else { dma_flush(); dr_wr = w; dr_lo = dr_hi = a; dr_cyc = cycles; }
	}
	if (IO(sm_xstb) && IO(sm_xwe) && IO(cpu_ack) && (IO(sm_xadr) << 2) < 64)
		printf("[%llu] FB+%02x <= %08x pc %08x\n", (unsigned long long)cycles, IO(sm_xadr) << 2,
		       IO(sm_xwdat), R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc);
#undef IO
}

static void tick() {
	if (net_on) ddr_step(tb);
	if (sglog) sg_watch();
	if (tx_bit < 0 && !txq.empty()) {
		tx_ch = txq.front(); txq.pop_front();
		tx_bit = 0; tx_clk = 0;
	}
	if (tx_bit >= 0) {
		tb->uart_rxd = tx_bit == 0 ? 0 : tx_bit <= 8 ? (tx_ch >> (tx_bit - 1)) & 1 : 1;
		if (++tx_clk >= BIT_CLKS) {
			tx_clk = 0;
			// two stop bits' time between characters
			if (++tx_bit > 10) tx_bit = -1;
		}
	} else
		tb->uart_rxd = 1;
	tb->clk = 1; tb->eval();
	tb->clk = 0; tb->eval();
	cycles++;
}

static const uint64_t MS = 50000;
static std::string conout;           // channel A output while capturing
static bool capturing;

// run until the console's output ends with s (or ms of time)
static bool wait_for(Vtb_vxt *t, const char *s, uint64_t ms) {
	auto *R = t->rootp;
	uint64_t end = cycles + ms * MS;
	size_t n = strlen(s);
	std::string tail;
	while (cycles < end) {
		tick();
		if (R->tb_vxt__DOT__con_valid) {
			// con_valid lasts one clock
			char c = R->tb_vxt__DOT__con_data;
			tail.push_back(c);
			if (capturing) conout.push_back(c);
			if (tail.size() > 64) tail.erase(0, tail.size() - 64);
			if (tail.size() >= n && tail.compare(tail.size() - n, n, s) == 0)
				return true;
		}
	}
	return false;
}

static void type(const char *s) { while (*s) txq.push_back(*s++); }

// the longwords of an EXAMINE listing: "P 200F0010 2004A3B2" lines
static std::vector<std::pair<uint32_t, uint32_t>> parse_ex(const std::string &o) {
	std::vector<std::pair<uint32_t, uint32_t>> v;
	size_t i = 0;
	while (i < o.size()) {
		size_t e = o.find('\n', i);
		if (e == std::string::npos) e = o.size();
		std::string l = o.substr(i, e - i);
		unsigned a, d;
		char sp;
		if (sscanf(l.c_str(), " %c %x %x", &sp, &a, &d) == 3 && sp == 'P')
			v.push_back({a, d});
		i = e + 1;
	}
	return v;
}

// +trace_test: halt from the OSD at the prompt, then read the trace
// through the console and compare it with tb_vxt.v's reference log
static int trace_test(Vtb_vxt *t) {
	auto *R = t->rootp;
	printf("\n[%llu ms] trace test: external halt\n", (unsigned long long)(cycles / MS));
	t->halt_osd = 1; tick(); t->halt_osd = 0;
	if (!wait_for(t, ">>>", 2000)) { printf("FAIL: no prompt after the halt\n"); return 1; }
	uint32_t refn = R->tb_vxt__DOT__ref_n;
	printf("\n[%llu ms] reference: %u events, stopped %d\n",
	       (unsigned long long)(cycles / MS), refn, R->tb_vxt__DOT__ref_stop);
	capturing = true; conout.clear();
	type("E/P/L/N:3 200F0000\r");
	if (!wait_for(t, ">>>", 3000)) { printf("FAIL: no header listing\n"); return 1; }
	auto h = parse_ex(conout);
	if (h.size() != 4 || h[0].first != 0x200F0000) {
		printf("FAIL: header listing (%zu longwords)\n", h.size()); return 1;
	}
	uint32_t csr = h[0].second, held = h[3].second;
	printf("\ntrace: CSR %08x write index %u count %u held %u\n", csr, h[1].second,
	       h[2].second, held);
	if ((csr >> 24) != 0x54 || !(csr & 1) || held < 16) { printf("FAIL: header\n"); return 1; }
	const unsigned N = 8;
	uint32_t base = 0x200F0010 + 16 * (held - N);
	char cmd[64];
	snprintf(cmd, sizeof cmd, "E/P/L/N:%X %08X\r", 4 * N - 1, base);   // the count is hex
	conout.clear();
	type(cmd);
	if (!wait_for(t, ">>>", 20000)) { printf("FAIL: no entry listing\n"); return 1; }
	auto v = parse_ex(conout);
	if (v.size() != 4 * N) { printf("FAIL: %zu longwords listed\n", v.size()); return 1; }
	// the trace's instruction and halt entries, newest last, against the
	// reference's newest entries
	std::vector<int> idx;
	for (unsigned e = 0; e < N; e++) {
		uint32_t tag = v[4 * e + 2].second;
		printf("  %08x PC %08x PSL %08x tag %08x n %u\n", v[4 * e].first,
		       v[4 * e].second, v[4 * e + 1].second, tag, v[4 * e + 3].second);
		if ((tag >> 28) == 1 || (tag >> 28) == 3) idx.push_back(e);
	}
	int bad = 0;
	for (size_t k = 0; k < idx.size(); k++) {
		unsigned e = idx[idx.size() - 1 - k];
		uint32_t r = (refn - 1 - k) & 4095;
		uint32_t pc = R->tb_vxt__DOT__ref_pc[r], psl = R->tb_vxt__DOT__ref_psl[r],
		    tag = R->tb_vxt__DOT__ref_tag[r];
		if (v[4 * e].second != pc || v[4 * e + 1].second != psl ||
		    v[4 * e + 2].second != tag) {
			printf("  mismatch: entry %u, reference PC %08x PSL %08x tag %08x\n", e,
			       pc, psl, tag);
			bad++;
		}
	}
	uint32_t last = v[4 * (N - 1) + 2].second;
	if ((last >> 28) != 3 || (last & 0xFF) != 2) { printf("FAIL: last entry not the halt\n"); bad++; }
	printf("%s: %zu entries compared\n", bad ? "FAIL" : "PASS", idx.size());
	return bad ? 1 : 0;
}

// the value of +name=value (a copy: the match is a static buffer)
static const char *plus(const char *name) {
	const char *v = Verilated::commandArgsPlusMatch(name);
	if (!v || !*v) return nullptr;
	v += 1 + strlen(name);          // "+name"
	if (*v == '=') v++;
	return strdup(v);               // a flag: ""
}

// ---- Main's side of the network ring (vxt_netring) in DDRAM
static const uint32_t NBASE = 0x06080000;
static std::map<uint32_t, uint64_t> ddr;    // word address -> data
static uint32_t wr_base, wr_k, wr_n;          // write burst in progress
static std::deque<uint64_t> rd_q;            // read beats to return
static FILE *mop_in, *mop_out;                // to / from mopsrv.py
static uint32_t m_tx_rd, m_rx_wr;
static uint64_t net_frames_tx, net_frames_rx;
static uint64_t xfer_at;                      // when a MOP transfer message went out

static void mop_start(const char *arg) {
	std::string a(arg), cmd = "exec python3 -I sim/vxt/sys/mopsrv.py --dir ";
	size_t c = a.find(',');
	cmd += a.substr(0, c);
	while (c != std::string::npos) {
		size_t n = a.find(',', c + 1);
		cmd += " --map " + a.substr(c + 1, n == std::string::npos ? n : n - c - 1);
		c = n;
	}
	int to[2], from[2];
	if (pipe(to) || pipe(from)) { perror("pipe"); exit(1); }
	if (fork() == 0) {
		dup2(to[0], 0); dup2(from[1], 1);
		close(to[1]); close(from[0]);
		execl("/bin/sh", "sh", "-c", cmd.c_str(), (char *)0);
		_exit(127);
	}
	close(to[0]); close(from[1]);
	mop_in = fdopen(to[1], "wb");
	mop_out = fdopen(from[0], "rb");
}

static uint64_t dget(uint32_t a) { auto i = ddr.find(a); return i == ddr.end() ? 0 : i->second; }

// a frame to the RX ring; false if full
static bool rx_put(const std::vector<uint8_t> &r) {
	uint32_t rx_rd = (uint32_t)dget(NBASE + 4);
	if (m_rx_wr - rx_rd >= 8) { printf("[net] RX ring full, frame dropped\n"); return false; }
	uint32_t slot = NBASE + 0xA00 + 0x100 * (m_rx_wr & 7);
	ddr[slot] = r.size();
	for (size_t j = 0; j < r.size(); j += 8) {
		uint64_t w = 0;
		for (int b = 0; b < 8 && j + b < r.size(); b++) w |= (uint64_t)r[j + b] << (8 * b);
		ddr[slot + 1 + j / 8] = w;
	}
	ddr[NBASE + 3] = ++m_rx_wr;
	net_frames_rx++;
	return true;
}

// +junk_ms: LAN broadcasts N ms apart on average while the ring is declared
static uint64_t junk_cyc, junk_next;
static uint64_t net_frames_junk;
static void junk_poll() {
	if (!junk_cyc || cycles < junk_next) return;
	static uint32_t lfsr = 0xACE1u;
	lfsr = lfsr * 1103515245u + 12345u;
	junk_next = cycles + junk_cyc / 2 + (lfsr >> 8) % junk_cyc;	// mean junk_cyc
	std::vector<uint8_t> f(60, 0);
	for (int i = 0; i < 6; i++) f[i] = 0xFF;
	const uint8_t src[6] = {0x02, 0x11, 0x22, 0x33, 0x44, 0x55};
	memcpy(&f[6], src, 6);
	f[12] = 0x88; f[13] = 0xB5;
	if (rx_put(f)) net_frames_junk++;
}

// one frame from the VXT: to the server, its replies to the RX ring
static void net_frame(const std::vector<uint8_t> &f) {
	net_frames_tx++;
	if (net_frames_tx <= 20 || net_frames_tx % 256 == 0)
		printf("\n[%llu ms] [net] frame %llu out, %zu bytes, type %02x%02x\n",
		       (unsigned long long)(cycles / 50000), (unsigned long long)net_frames_tx,
		       f.size(), f.size() > 13 ? f[12] : 0, f.size() > 13 ? f[13] : 0);
	uint8_t h[2] = {(uint8_t)f.size(), (uint8_t)(f.size() >> 8)};
	fwrite(h, 1, 2, mop_in); fwrite(f.data(), 1, f.size(), mop_in); fflush(mop_in);
	int n = fgetc(mop_out);
	for (int i = 0; i < n; i++) {
		int lo = fgetc(mop_out), hi = fgetc(mop_out);
		std::vector<uint8_t> r(lo | hi << 8);
		if (fread(r.data(), 1, r.size(), mop_out) != r.size()) exit(1);
		static uint64_t replies;
		if (lose_at && ++replies == lose_at) { printf("[net] reply %llu lost\n", (unsigned long long)replies); continue; }
		if (!rx_put(r)) continue;
		bool dl = r.size() > 16 && r[12] == 0x60 && r[13] == 0x01;
		uint8_t code = dl ? r[16] : r.size() > 22 ? r[22] : 0xFF;
		if (code == 0 || code == 20) {
			xfer_at = cycles;
			printf("\n[%llu ms] MOP transfer message sent\n", (unsigned long long)(cycles / 50000));
		}
	}
}

// Main opens the link once it has released reset (net_open_at), then
// every 100 ms while the magic is there, and writes word 5: the guest MAC,
// else 02-4D and bytes 2-5 of eth0 (00-11-22-33 here).  A new word 6
// reopens it.
static uint64_t net_open_at, net_cfg;
static bool net_up;

static void main_poll() {
	if (!net_open_at || cycles < net_open_at || (!net_up && cycles % 5000000)) return;
	uint64_t c = dget(NBASE + 6);
	if (dget(NBASE + 7) != 0x3154454E5254534Dull) { net_up = false; return; }
	if (net_up && c == net_cfg) return;
	net_up = (c & 0xFF) == 1 && ((c >> 12) & 7) >= 1 && ((c >> 12) & 7) <= 5;
	if (!net_up) return;
	net_cfg = c;
	ddr[NBASE + 5] = (1ull << 63) |
	    ((c & 0x8000) ? (c >> 16) & 0xFFFFFFFFFFFFull : 0x332211004D02ull);
	printf("\n[%llu ms] [net] Main opens the link, word 5 %016llx\n",
	       (unsigned long long)(cycles / 50000), (unsigned long long)ddr[NBASE + 5]);
}

// before a clock edge: accept the beat the ring presents, return read data
static void ddr_step(Vtb_vxt *t) {
	main_poll();
	if (dget(NBASE + 7) == 0x3154454E5254534Dull) junk_poll();
	t->ddr_dout_ready = 0;
	if (!rd_q.empty()) {
		t->ddr_dout = rd_q.front(); rd_q.pop_front();
		t->ddr_dout_ready = 1;
	}
	if (t->ddr_we) {
		if (wr_n == 0) { wr_base = t->ddr_addr; wr_k = 0; wr_n = t->ddr_burstcnt ? t->ddr_burstcnt : 1; }
		uint32_t a = wr_base + wr_k;
		ddr[a] = t->ddr_din;
		if (++wr_k == wr_n) wr_n = 0;
		if (a == NBASE + 1) {         // tx_wr: take the new frames
			uint32_t tx_wr = (uint32_t)t->ddr_din;
			while (m_tx_rd != tx_wr) {
				uint32_t slot = NBASE + 0x200 + 0x100 * (m_tx_rd & 7);
				uint32_t len = (uint32_t)dget(slot) & 0xFFF;
				std::vector<uint8_t> f(len);
				for (uint32_t j = 0; j < len; j++) f[j] = dget(slot + 1 + j / 8) >> (8 * (j & 7));
				m_tx_rd++;
				ddr[NBASE + 2] = m_tx_rd;
				net_frame(f);
			}
		}
		static uint64_t decl = 0;
		if (a == NBASE + 7 && (t->ddr_din != 0) != decl && (decl = t->ddr_din != 0, true))
			printf("\n[%llu ms] [net] ring %s\n", (unsigned long long)(cycles / 50000),
			       t->ddr_din ? "declared" : "undeclared");
		if (a == NBASE && wr_n == 0) {   // a new epoch: the ring was reset
			m_tx_rd = m_rx_wr = 0;
			ddr[NBASE + 2] = ddr[NBASE + 3] = 0;
		}
	} else if (t->ddr_rd) {
		uint32_t n = t->ddr_burstcnt ? t->ddr_burstcnt : 1;
		for (uint32_t j = 0; j < n; j++) rd_q.push_back(dget(t->ddr_addr + j));
	}
}

static std::vector<uint8_t> read_file(const char *fn) {
	std::vector<uint8_t> v;
	FILE *f = fopen(fn, "rb");
	if (!f) { perror(fn); exit(1); }
	int c;
	while ((c = fgetc(f)) != EOF) v.push_back((uint8_t)c);
	fclose(f);
	return v;
}

// cpu_held is when the OSD takes the options read at start
static int osdtake(const std::vector<uint8_t> &kb) {
	uint64_t dl = 0, held = 0;
	auto step = [&] {
		tick();
		if (tb->ioctl_download) dl++;
		if (tb->cpu_held) held++;
	};
	auto fail = [](const char *s) { printf("OSDTAKE FAIL: %s\n", s); return 1; };
	for (int i = 0; tb->cpu_held; i++) {
		if (i == 2500000) return fail("CPU still held 50 ms after the downloads");
		tick();
	}
	for (int i = 0; i < 50000; i++) tick();
	if (tb->cpu_held) return fail("CPU did not stay running");

	tb->ioctl_index = 3;
	tb->ioctl_download = 1;
	for (int i = 0; i < 4; i++) step();
	for (size_t i = 0; i < kb.size(); i++) {
		for (int w = 0; tb->ioctl_wait; w++) {
			if (w == 2500000) return fail("keyboard ROM download stuck");
			step();
		}
		tb->ioctl_addr = i;
		tb->ioctl_dout = kb[i];
		tb->ioctl_wr = 1; step();
		tb->ioctl_wr = 0; step();
	}
	step();
	tb->ioctl_download = 0;
	for (int i = 0; i < 50000; i++) step();
	printf("keyboard ROM again (index 3, %zu bytes): download high %llu clocks, CPU held %llu\n",
	       kb.size(), (unsigned long long)dl, (unsigned long long)held);
	printf("  (taking options on any download would have taken them here)\n");
	if (!dl) return fail("no download seen");
	if (held) return fail("the keyboard ROM download held the CPU");

	tb->nv_mounted = 1; tick(); tb->nv_mounted = 0;
	for (int i = 0; !tb->cpu_held; i++) {
		if (i == 100) return fail("the NVR mount did not hold the CPU");
		tick();
	}
	int blocks = 0;
	for (int i = 0; tb->cpu_held; i++) {
		if (i == 100000) return fail("CPU still held after the NVR mount");
		if (tb->nv_rd && !tb->nv_ack) {
			tb->nv_ack = 1;
			for (int k = 0; k < 512; k++) { tb->nv_buff_addr = k; tb->nv_buff_wr = 1; tick(); }
			tb->nv_buff_wr = 0; tick();
			tb->nv_ack = 0;
			blocks++;
		}
		tick();
	}
	printf("NVR mount: CPU held, %d blocks read, released\n", blocks);
	if (blocks != 16) return fail("image not read in full");
	printf("OSDTAKE PASS\n");
	return 0;
}

static void download(int idx, const std::vector<uint8_t> &d) {
	for (int i = 0; i < 16; i++) tick();
	tb->ioctl_index = idx;
	tb->ioctl_download = 1;
	for (int i = 0; i < 4; i++) tick();
	for (size_t i = 0; i < d.size(); i++) {
		while (tb->ioctl_wait) tick();
		tb->ioctl_addr = i;
		tb->ioctl_dout = d[i];
		tb->ioctl_wr = 1; tick();
		tb->ioctl_wr = 0; tick();
	}
	while (tb->ioctl_wait) tick();
	tick();
	tb->ioctl_download = 0;
	for (int i = 0; i < 16; i++) tick();
	printf("[%llu] index %d loaded (%zu bytes)\n", (unsigned long long)cycles, idx, d.size());
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	setvbuf(stdout, nullptr, _IOLBF, 0);
	tb = new Vtb_vxt;
	auto *R = tb->rootp;

	const char *rom = plus("rom");
	if (!rom) { fprintf(stderr, "+rom=<file> needed\n"); return 1; }
	std::vector<uint8_t> img;
	if (strcmp(rom, "-")) {
		FILE *f = fopen(rom, "rb");
		if (!f) { perror(rom); return 1; }
		int c;
		while ((c = fgetc(f)) != EOF) img.push_back((uint8_t)c);
		fclose(f);
	}
	int mem = plus("mem") ? atoi(plus("mem")) : 0;
	int disp = plus("disp") ? atoi(plus("disp")) : 0;
	uint64_t max_ms = plus("max_ms") ? strtoull(plus("max_ms"), 0, 0) : 20000;
	uint64_t idle_ms = plus("idle_ms") ? strtoull(plus("idle_ms"), 0, 0) : 10000;
	uint64_t after_ms = plus("after_ms") ? strtoull(plus("after_ms"), 0, 0) : 20;
	uint64_t pc_ms = plus("pc_ms") ? strtoull(plus("pc_ms"), 0, 0) : 0;
	const char *ppm = plus("ppm") ? plus("ppm") : "vxt_fb.ppm";

	tb->rst_mem = 1; tb->rst_sys = 1;
	tb->ioctl_download = 0; tb->ioctl_wr = 0; tb->ioctl_index = 0;
	tb->mem_opt = mem; tb->disp_opt = disp;
	tb->gfx_opt = plus("spx=") ? atoi(plus("spx=")) : 0;   // not +spxrom
	tb->spx_speed = plus("spxspeed=") ? atoi(plus("spxspeed=")) : 0;
	tb->gfx_console = Verilated::commandArgsPlusMatch("gfx")[0] != 0;
	tb->full_test = Verilated::commandArgsPlusMatch("test")[0] != 0;
	tb->halt_osd = 0; tb->uart_rxd = 1; tb->sdram_sz = 0;
	tb->trace_en = plus("trace_en") || plus("trace_test");
	tb->net_iface = 0; tb->ddr_busy = 0; tb->ddr_dout_ready = 0;
	const char *net = plus("net");
	sglog = plus("sglog");
	lose_at = plus("lose") ? strtoull(plus("lose"), 0, 0) : 0;
	if (net) {
		mop_start(net);
		junk_cyc = plus("junk_ms") ? 50000 * strtoull(plus("junk_ms"), 0, 0) : 0;
		tb->net_iface = 4;
		net_on = true;
		// left in DDR3 by an earlier run
		ddr[NBASE + 5] = 0x8000000000000000ull | 0xCCBBAA2B0008ull;
	}
	const char *type_s = plus("type");
	// +nvmount_tx=N: mount a blank NVR image after N frames sent, as Main
	// does when its OSD gets to the image after the ROM has started a boot
	uint64_t nvm_tx = plus("nvmount_tx") ? strtoull(plus("nvmount_tx"), 0, 0) : 0;
	// +mountrace: mount an image, serve three blocks, then mount another while
	// the fourth request waits; the request must drop and a read of the new
	// image start at block 0
	int nvrace = plus("mountrace") ? 1 : 0;
	// +pchist=N: the last N PCs (each change of curpc) with SP, at the end
	struct H { uint32_t pc, sp; uint64_t cyc; };
	size_t hist_n = plus("pchist") ? atoi(plus("pchist")) : 0, hist_i = 0;
	std::vector<H> hist(hist_n ? hist_n : 1, H{0, 0, 0});
#ifdef SAVABLE
	// +save=file [+save_pc=hex]: the whole state when curpc first equals
	// save_pc, after the first network frame (+netsave), or just after a
	// MOP transfer message went out, then stop;
	// +restore=file: start from such a state
	const char *save = plus("save");
	uint32_t save_pc = plus("save_pc") ? strtoul(plus("save_pc"), 0, 16) : 0;
	const char *restore = plus("restore");
	const char *save_prompt = plus("save_prompt");
	bool save_net = plus("netsave");	// save after the VXT's first network frame
	if (restore) {
		VerilatedRestore rs;
		rs.open(restore);
		rs >> *tb;
		uint32_t n;
		rs >> cycles >> m_tx_rd >> m_rx_wr >> n;
		for (uint32_t i = 0; i < n; i++) { uint32_t a; uint64_t d; rs >> a >> d; ddr[a] = d; }
		rs.close();
		printf("[%llu] restored %s\n", (unsigned long long)cycles, restore);
		tb->trace_en = plus("trace_en") || plus("trace_test");
		// a read burst in flight at the save: its remaining beats
#define NR(x) R->tb_vxt__DOT__sys__DOT__netring__DOT__##x
		uint32_t st = NR(state), k = NR(k), rxa = NBASE + 0xA00 + 0x100 * (NR(rx_rd) & 7);
		uint32_t rn = (NR(rx_len) + 7) / 8;
		if (st == 9) for (uint32_t j = k; j < 4; j++) rd_q.push_back(dget(NBASE + 2 + j));
		if (st == 11) rd_q.push_back(dget(rxa));
		if (st == 13) for (uint32_t j = k; j < rn; j++) rd_q.push_back(dget(rxa + 1 + j));
		tb->eval();
		if (tb->ddr_we && k) { wr_base = tb->ddr_addr; wr_k = k; wr_n = tb->ddr_burstcnt; }
		printf("ring state %u k %u: %zu read beats resent\n", st, k, rd_q.size());
		goto run;
	}
#endif
	for (int i = 0; i < 20; i++) tick();
	// +nvblank: an all-zero NVR, as a freshly made image mounted before the ROM
	if (plus("nvblank"))
		for (int i = 0; i < 8192; i++) R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__map__DOT__nvr[i] = 0;
	// +nvr=FILE: an NVR image in place before the ROM starts
	if (plus("nvr")) {
		FILE *f = fopen(plus("nvr"), "rb");
		if (!f) { printf("FAIL: cannot open %s\n", plus("nvr")); return 1; }
		for (int i = 0, c; i < 8192 && (c = fgetc(f)) != EOF; i++)
			R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__map__DOT__nvr[i] = c;
		fclose(f);
	}
	tb->rst_mem = 0;
	// Main holds the core in reset (status[0]) until its downloads end
	while (!R->tb_vxt__DOT__sys__DOT__mem_ready) tick();
	// hps_io takes no command while ioctl_wait is high
	for (int i = 0; tb->ioctl_wait; i++) {
		if (i == 1000) { printf("FAIL: ioctl_wait held before the SDRAM size\n"); return 1; }
		tick();
	}
	tb->sdram_sz = 0x8001;
	printf("[%llu] SDRAM ready; memory option %d, display %d%s%s\n",
	       (unsigned long long)cycles, mem, disp,
	       tb->gfx_console ? ", graphics console" : "",
	       tb->full_test ? ", full self-test" : "");

	if (plus("fwlo")) download(4, read_file(plus("fwlo")));
	if (plus("fwhi")) download(5, read_file(plus("fwhi")));
	// the ROM, as Main sends boot.rom: index 0, a byte per ioctl_wr
	// (+ldidx=0x41: as an MGL or OSD load of a .bin; +rom=-: none)
	tb->ioctl_index = plus("ldidx") ? strtoul(plus("ldidx"), 0, 0) : 0;
	tb->ioctl_download = !img.empty();
	for (int i = 0; i < 4; i++) tick();
	for (size_t i = 0; i < img.size(); i++) {
		for (uint64_t w = 0; tb->ioctl_wait; w++) {
			if (w == 200000000) { printf("FAIL: ROM download held for 4 s\n"); return 1; }
			tick();
		}
		tb->ioctl_addr = i;
		tb->ioctl_dout = img[i];
		tb->ioctl_wr = 1; tick();
		tb->ioctl_wr = 0; tick();
	}
	while (tb->ioctl_wait) tick();
	tick();
	tb->ioctl_download = 0;
	printf("[%llu] ROM loaded (%zu bytes)\n", (unsigned long long)cycles, img.size());
	// +netopen_ms: Main releases reset after the ROM, then opens the link
	net_open_at = cycles + 50000 * (plus("netopen_ms") ? strtoull(plus("netopen_ms"), 0, 0) : 300);
	if (plus("spxrom")) {
		const char *fn = plus("spxrom");
		std::vector<uint8_t> sp;
		FILE *f = fopen(fn, "rb");
		if (!f) { perror(fn); return 1; }
		int c;
		while ((c = fgetc(f)) != EOF) sp.push_back((uint8_t)c);
		fclose(f);
		// +spx_late_ms=N: the option ROM N ms after the ROM, as an MGL sends it
		// while the CPU runs
		if (plus("spx_late_ms")) {
			tb->rst_sys = 0;
			uint64_t end = cycles + MS * strtoull(plus("spx_late_ms"), 0, 0);
			while (cycles < end) tick();
		}
		for (int i = 0; i < 16; i++) tick();
		tb->ioctl_index = 0x40;
		tb->ioctl_download = 1;
		for (int i = 0; i < 4; i++) tick();
		for (size_t i = 0; i < sp.size(); i++) {
			while (tb->ioctl_wait) tick();
			tb->ioctl_addr = i;
			tb->ioctl_dout = sp[i];
			tb->ioctl_wr = 1; tick();
			tb->ioctl_wr = 0; tick();
		}
		while (tb->ioctl_wait) tick();
		tick();
		tb->ioctl_download = 0;
		printf("[%llu] SPX ROM loaded (%zu bytes)\n", (unsigned long long)cycles, sp.size());
	}
	if (plus("kbdrom")) {
		const char *fn = plus("kbdrom");
		std::vector<uint8_t> kb;
		FILE *f = fopen(fn, "rb");
		if (!f) { perror(fn); return 1; }
		int c;
		while ((c = fgetc(f)) != EOF) kb.push_back((uint8_t)c);
		fclose(f);
		for (int i = 0; i < 16; i++) tick();
		tb->ioctl_index = 0x80;
		tb->ioctl_download = 1;
		for (int i = 0; i < 4; i++) tick();
		for (size_t i = 0; i < kb.size(); i++) {
			while (tb->ioctl_wait) tick();
			tb->ioctl_addr = i;
			tb->ioctl_dout = kb[i];
			tb->ioctl_wr = 1; tick();
			tb->ioctl_wr = 0; tick();
		}
		tick();
		tb->ioctl_download = 0;
		printf("[%llu] keyboard ROM loaded (%zu bytes)\n", (unsigned long long)cycles, kb.size());
	}
	// the CPU waits for all three ROMs: an empty download stands in for
	// one not given
	for (int k = 0; k < 2; k++) {
		if (plus(k ? "kbdrom" : "spxrom")) continue;
		tb->ioctl_index = k ? 0x80 : 0x40;
		tb->ioctl_download = 1;
		for (int i = 0; i < 4; i++) tick();
		tb->ioctl_download = 0;
		tick();
	}
	tb->rst_sys = 0;
	fflush(stdout);
	if (plus("osdtake")) {
		if (!plus("kbdrom")) { printf("OSDTAKE FAIL: needs +kbdrom\n"); return 1; }
		int r = osdtake(read_file(plus("kbdrom")));
		tb->final();
		return r;
	}
	if (plus("fwexp")) {
		std::vector<uint8_t> exp = read_file(plus("fwexp"));
		bool held = plus("fwheld") != nullptr;
		uint64_t end = cycles + 50 * 50000;
		while (R->tb_vxt__DOT__sys__DOT__rst_cpu && cycles < end) tick();
		bool run = !R->tb_vxt__DOT__sys__DOT__rst_cpu;
		size_t bad = 0, first = 0;
		for (size_t k = 0; k < exp.size(); k++) {
			uint16_t w = R->tb_vxt__DOT__sdram__DOT__mem[0xE00000 + k / 2];
			if ((uint8_t)(w >> (8 * (k & 1))) != exp[k] && !bad++) first = k;
		}
		printf("CPU %s; %zu of %zu ROM bytes differ", run ? "running" : "held", bad, exp.size());
		if (bad) printf(" (first at 0x%zx)", first);
		printf("\nFWCHECK %s\n", (run != held && !bad) ? "PASS" : "FAIL");
		return (run != held && !bad) ? 0 : 1;
	}
#ifdef SAVABLE
run:
#endif

	if (plus("tap")) R->tb_vxt__DOT__tap = 1;
	if (plus("qscw")) R->tb_vxt__DOT__qscw = 1;
	uint64_t qscr_ms = plus("qscr") ? strtoull(plus("qscr"), 0, 0) : ~0ull;
	if (plus("kbdtap")) R->tb_vxt__DOT__kbdtap = 1;
	uint32_t trace_n = plus("trace") ? atoi(plus("trace")) : 0;
	uint64_t trace_ms = plus("trace_ms") ? strtoull(plus("trace_ms"), 0, 0) : 0;
	if (!trace_ms) R->tb_vxt__DOT__trace = trace_n;
	// +pctrace=file [+pcmax=N]: each new curpc with R0-R14 (first N)
	FILE *pct = plus("pctrace") ? fopen(plus("pctrace"), "w") : nullptr;
	uint32_t pct_last = 0; uint64_t pct_n = 0;
	uint64_t pct_max = plus("pcmax") ? strtoull(plus("pcmax"), 0, 0) : 2000000;
	// +pcram: only PCs in RAM (below 0x20000000), e.g. option ROM code copied there
	bool pct_ram = plus("pcram");
	// +stop_pc=hex: stop when curpc first equals it
	uint32_t stop_pc = plus("stop_pc") ? strtoul(plus("stop_pc"), 0, 16) : 0;
	bool stop_halt = plus("stop_halt");
	if (plus("spxlog")) R->tb_vxt__DOT__spxlog = 1;
	if (plus("pcwatch")) R->tb_vxt__DOT__pcwatch = strtoul(plus("pcwatch"), 0, 16);
	const uint64_t MS = 50000;
	if (plus("sgdump")) {	// the SGEC's mode and address filter, once at the start
		auto *R = tb->rootp;
#define SG(x) R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__sgec__DOT__##x
		printf("SGEC csr6 %08x valid %d hash %d om %d\n", (unsigned)SG(csr6_q), SG(flt_valid), SG(flt_hash), SG(om_q));
		for (int i = 0; i < 16; i++) printf(" flt[%d] %012llx\n", i, (unsigned long long)SG(flt_mem)[i]);
#undef SG
	}
	uint64_t start = cycles, prompt_at = 0;
	const char *why = "max_ms";
	for (;;) {
		tick();
		uint64_t t = cycles - start;
		static bool ea_shown = false;
		if (!ea_shown && !R->tb_vxt__DOT__sys__DOT__rst_cpu) {
			uint32_t lo = R->tb_vxt__DOT__sys__DOT__niaddr & 0xFFFFFF;
			printf("\n[%llu ms] CPU out of reset, Ethernet address 08-00-2B-%02X-%02X-%02X\n",
			       (unsigned long long)(cycles / MS), lo >> 16, (lo >> 8) & 0xFF, lo & 0xFF);
			ea_shown = true;
		}
		if (trace_ms && t == trace_ms * MS) R->tb_vxt__DOT__trace = trace_n;
		if (qscr_ms != ~0ull && t == qscr_ms * MS) R->tb_vxt__DOT__qscr = 1;
#ifdef SAVABLE
		if (save && (save_pc ? R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc == save_pc
		                     : save_net ? net_frames_tx >= 1 : xfer_at && cycles == xfer_at + 16)) {
			VerilatedSave sv;
			sv.open(save);
			sv << *tb;
			uint32_t n = ddr.size();
			sv << cycles << m_tx_rd << m_rx_wr << n;
			for (auto &kv : ddr) sv << kv.first << kv.second;
			sv.close();
			printf("\n[%llu] saved %s at PC %08x\n", (unsigned long long)cycles, save, save_pc);
			why = "saved";
			break;
		}
#endif
		// +stop_halt: stop at a halt other than the power-up one (code 3)
		if (stop_halt && R->tb_vxt__DOT__sys__DOT__core__DOT__dbg_halt &&
		    R->tb_vxt__DOT__sys__DOT__core__DOT__dbg_haltcode != 3) {
			printf("\n[%llu ms] halt code %u\n", (unsigned long long)(cycles / MS),
			       (unsigned)R->tb_vxt__DOT__sys__DOT__core__DOT__dbg_haltcode);
			why = "halt";
			break;
		}
		if (stop_pc && R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc == stop_pc) {
			why = "stop_pc";
			break;
		}
		if (pct) {
			uint32_t pc = R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc;
			if (pc != pct_last && (!pct_ram || pc < 0x20000000)) {
				pct_last = pc;
				fprintf(pct, "%08x", pc);
				for (int r = 0; r < 15; r++)
					fprintf(pct, " %08x", R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__general_reg[r]);
				fputc('\n', pct);
				if (++pct_n >= pct_max) { fclose(pct); pct = nullptr; }
			}
		}
		if (hist_n) {
			uint32_t pc = R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc;
			if (pc != hist[(hist_i + hist_n - 1) % hist_n].pc) {
				hist[hist_i].pc = pc;
				hist[hist_i].sp = R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__general_reg[14];
				hist[hist_i].cyc = cycles;
				hist_i = (hist_i + 1) % hist_n;
			}
		}
#ifdef SAVABLE
		if (save_prompt && R->tb_vxt__DOT__prompt && !prompt_at && !restore) {
			VerilatedSave sv;
			sv.open(save_prompt);
			sv << *tb;
			uint32_t n = ddr.size();
			sv << cycles << m_tx_rd << m_rx_wr << n;
			for (auto &kv : ddr) sv << kv.first << kv.second;
			sv.close();
			printf("\n[%llu] saved %s at the prompt\n", (unsigned long long)cycles, save_prompt);
			restore = "";
		}
#endif
		if (nvm_tx && net_frames_tx >= nvm_tx) {
			printf("\n[%llu ms] mounting a blank NVR image\n", (unsigned long long)(cycles / MS));
			tb->nv_mounted = 1; tick(); tb->nv_mounted = 0;
			nvm_tx = 0;
		}
		if (nvrace == 1) {
			tb->nv_mounted = 1; tick(); tb->nv_mounted = 0;
			nvrace = 2;
		}
		if (nvrace == 5 && tb->nv_rd && !tb->nv_ack) {
			// Main holds the mount strobe for many clocks
			tb->nv_mounted = 1; tick();
			bool dropped = !tb->nv_rd, held = true;
			for (int i = 0; i < 50; i++) {
				tick();
				dropped = dropped && !tb->nv_rd;
				held = held && R->tb_vxt__DOT__sys__DOT__rst_cpu;
			}
			tb->nv_mounted = 0; tick(); tick();
			unsigned blk = R->tb_vxt__DOT__sys__DOT__nv_blk;
			held = held && R->tb_vxt__DOT__sys__DOT__rst_cpu;
			bool ok = dropped && held && tb->nv_rd && blk == 0;
			printf("%s: mountrace dropped %d, CPU held %d, then read %d at block %u\n",
			       ok ? "PASS" : "FAIL", dropped, held, tb->nv_rd, blk);
			tb->final();
			return ok ? 0 : 1;
		}
		if (tb->nv_rd && !tb->nv_ack) {
			if (nvrace) nvrace++;
			tb->nv_ack = 1;
			for (int i = 0; i < 512; i++) { tb->nv_buff_addr = i; tb->nv_buff_wr = 1; tick(); }
			tb->nv_buff_wr = 0; tick();
			tb->nv_ack = 0;
		}
		if (type_s && R->tb_vxt__DOT__prompt && !prompt_at) {
			type(type_s);
			type("\r");
			printf("\n[%llu ms] typing \"%s\"\n", (unsigned long long)(cycles / MS), type_s);
			type_s = nullptr;
			R->tb_vxt__DOT__prompt = 0;
			continue;
		}
		if (pc_ms && t % (pc_ms * MS) == 0) {
			printf("\n[%llu ms] PC %08x", (unsigned long long)(cycles / MS),
			       R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc);
			for (int r = 0; r < 15; r++)
				printf(" %08x", R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__general_reg[r]);
			// saved PCs of the CALLS frames (FP chain), MAPEN off
			auto rd32 = [&](uint32_t a) -> uint32_t {
				if (a >= (32u << 20)) return 0;
				return R->tb_vxt__DOT__sdram__DOT__mem[a >> 1] |
				       (uint32_t)R->tb_vxt__DOT__sdram__DOT__mem[(a >> 1) + 1] << 16;
			};
			uint32_t fp = R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__general_reg[13];
			printf(" calls");
			for (int k = 0; k < 8 && fp && fp < (32u << 20); k++) {
				printf(" %08x", rd32(fp + 16));
				fp = rd32(fp + 12);
			}
			printf("\n");
			fflush(stdout);
		}
		if (R->tb_vxt__DOT__prompt && !prompt_at) prompt_at = cycles;
		if (prompt_at && cycles - prompt_at >= after_ms * MS) { why = "prompt"; break; }
		if (t >= max_ms * MS) break;
		if ((cycles & 0xFFFF) == 0 &&
		    cycles - R->tb_vxt__DOT__last_out > idle_ms * MS &&
		    cycles - start > idle_ms * MS) { why = "idle"; break; }
	}
	printf("\n[%llu ms] stop (%s); LEDs %02x, PC %08x\n",
	       (unsigned long long)(cycles / MS), why, (uint8_t)tb->leds,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__curpc);

	// +timdump: the raster the video block runs (after the ROM set it)
	if (plus("timdump")) {
#define VR(x) R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__video__DOT__##x
		printf("raster: ok %d h %u %u %u %u  v %u %u %u %u\n", (int)VR(g_ok),
		       VR(h_act), VR(h_ss), VR(h_se), VR(h_end), VR(v_act), VR(v_ss), VR(v_se), VR(v_end));
	}
	if (plus("trace_test")) {
		int rc = trace_test(tb);
		tb->final();
		delete tb;
		return rc;
	}

	for (size_t j = 0; j < hist_n; j++) {
		const H &h = hist[(hist_i + j) % hist_n];
		if (h.cyc) printf("pc %08x sp %08x @%llu\n", h.pc, h.sp, (unsigned long long)h.cyc);
	}
	if (net)
		printf("network: %llu frames sent, %llu received (%llu broadcasts)\n",
		       (unsigned long long)net_frames_tx, (unsigned long long)net_frames_rx,
		       (unsigned long long)net_frames_junk);
	{
		auto *C = R;
#define CPU(x) C->tb_vxt__DOT__sys__DOT__core__DOT__cpu__DOT__##x
		printf("regs:");
		for (int r = 0; r < 16; r++) printf(" %08x", CPU(general_reg)[r]);
		printf("\nIS %d CUR %d IPL %02x MAPEN %d curpc %08x hwint %04x swint %04x vec %04x\nIPR:",
		       CPU(psl_is), CPU(cur_mod), CPU(psl_ipl), CPU(ipr_mapen), CPU(curpc),
		       CPU(hwint), CPU(swint), CPU(IO_VEC_I));
		for (int r = 0; r < 64; r++) printf("%s%02x=%08x", r % 8 ? " " : "\n ", r, CPU(ipr_reg)[r]);
		printf("\n");
	}
	if (plus("dump")) {
		FILE *df = fopen(plus("dump"), "wb");
		for (uint32_t a = 0; df && a < 0x1200000; a += 2) {
			uint16_t w = R->tb_vxt__DOT__sdram__DOT__mem[a >> 1];
			fputc(w & 0xFF, df); fputc(w >> 8, df);
		}
		if (df) fclose(df);
	}
	printf("QSC ICR %02x IVR %02x IMRab %02x IMRcd %02x\n",
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__icr,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__ivr,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__imr[0],
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__imr[1]);
	printf("channel A shortest low pulse %u clocks; brg_hi %d\n",
	       R->tb_vxt__DOT__lo_min, R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__brg_hi);
	printf("QSC A: MR0 %02x MR1 %02x MR2 %02x CSR %02x ACRab %02x\n",
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__g_ch__BRA__0__KET____DOT__u_ch__DOT__mr0,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__g_ch__BRA__0__KET____DOT__u_ch__DOT__mr1,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__g_ch__BRA__0__KET____DOT__u_ch__DOT__mr2,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__g_ch__BRA__0__KET____DOT__u_ch__DOT__csr,
	       R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__qsc__DOT__acr[0]);
	printf("NVR 68-6F (failed devices):");
	for (int i = 0x68; i < 0x70; i++)
		printf(" %02x", R->tb_vxt__DOT__sys__DOT__core__DOT__io__DOT__map__DOT__nvr[i]);
	printf("\n");
	// the frame buffer: 256 KB (512 KB with an option board) at 1C80000
	bool b3 = mem == 0 || mem == 6 || mem == 7;
	uint32_t base = 0x1C80000;
	uint32_t size = b3 ? 0x80000 : 0x40000;
	const int W = 2048;
	int H = size * 8 / W;
	FILE *pf = fopen(ppm, "wb");
	if (pf) {
		fprintf(pf, "P6\n%d %d\n255\n", W, H);
		for (uint32_t o = 0; o < size; o++) {
			uint32_t a = base + o;
			uint16_t w = R->tb_vxt__DOT__sdram__DOT__mem[a >> 1];
			uint8_t byte = (a & 1) ? (w >> 8) : (w & 0xFF);
			for (int k = 0; k < 8; k++) {
				uint8_t v = (byte >> k & 1) ? 255 : 0;
				fputc(v, pf); fputc(v, pf); fputc(v, pf);
			}
		}
		fclose(pf);
		printf("frame buffer %06x-%06x -> %s (%dx%d)\n", base, base + size - 1,
		       ppm, W, H);
	}
	// one frame of the scan-out: from a rising vs to the next
	{
		const char *scan = plus("scan") ? plus("scan") : "vxt_scan.ppm";
		std::vector<std::vector<uint8_t>> rows;
		std::vector<uint8_t> row;
		bool rgb = tb->gfx_opt != 0;
		int vs_q = R->tb_vxt__DOT__sys__DOT__vvs, de_q = 0, edges = 0;
		for (uint64_t n = 0; n < 8000000 && edges < 2; n++) {
			tick();
			int vs = R->tb_vxt__DOT__sys__DOT__vvs, de = R->tb_vxt__DOT__sys__DOT__vde;
			if (vs && !vs_q) edges++;
			if (edges == 1) {
				if (de) {
					if (rgb) row.push_back(R->tb_vxt__DOT__sys__DOT__vr);
					row.push_back(R->tb_vxt__DOT__sys__DOT__vg);
					if (rgb) row.push_back(R->tb_vxt__DOT__sys__DOT__vb);
				}
				else if (de_q) { rows.push_back(row); row.clear(); }
			}
			vs_q = vs; de_q = de;
		}
		size_t w = rows.empty() ? 0 : rows[0].size() / (rgb ? 3 : 1);
		FILE *sf = fopen(scan, "wb");
		if (sf && w) {
			fprintf(sf, "P6\n%zu %zu\n255\n", w, rows.size());
			for (auto &r : rows)
				for (size_t x = 0; x < w; x++) {
					if (rgb) {
						for (int k = 0; k < 3; k++)
							fputc(3 * x + k < r.size() ? r[3 * x + k] : 0, sf);
					} else {
						uint8_t v = x < r.size() ? r[x] : 0;
						fputc(v, sf); fputc(v, sf); fputc(v, sf);
					}
				}
		}
		if (sf) fclose(sf);
		printf("scan-out %zux%zu -> %s\n", w, rows.size(), scan);
	}
	tb->final();
	delete tb;
	return 0;
}
