// Unit test for rtl/vxt/vxt_qsc.v: the qsc.c init sequence, loopback at
// 9600 and 4800 baud on every channel, overrun, local loop, break, RX and TX
// interrupts through ISR/CIR/global registers, and the counter/timers and the
// change-of-state interrupt with the VXT boot ROM's register sequences.
#include "Vvxt_qsc.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>

static Vvxt_qsc *m;
static uint64_t cyc;
static int fails;
static bool loop_ext[4] = {true, true, true, true};
static int start_len[4];        // shortest low pulse on txd, in clocks
static int fall_at[4], prev_txd[4];
static int io1a_half;           // half period of the clock on I/O1a, 0 = none

#define CHECK(c, ...) do { if (!(c)) { printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); fails++; } } while (0)

static void tick() {
	for (int i = 0; i < 4; i++) {
		int t = (m->txd >> i) & 1;
		if (prev_txd[i] && !t) fall_at[i] = (int)cyc;
		if (!prev_txd[i] && t && (start_len[i] == 0 || (int)cyc - fall_at[i] < start_len[i])) start_len[i] = (int)cyc - fall_at[i];
		prev_txd[i] = t;
	}
	uint8_t rx = 0;
	for (int i = 0; i < 4; i++) rx |= (loop_ext[i] ? ((m->txd >> i) & 1) : 1) << i;
	m->rxd = rx;
	if (io1a_half && cyc % io1a_half == 0) m->ipr_ab ^= 0x02;
	m->clk = 0; m->eval();
	m->clk = 1; m->eval();
	cyc++;
}
static void run(int n) { while (n--) tick(); }

static void wr(int reg, int val) {
	m->sel = 1; m->wr = 1; m->addr = reg; m->be = 1; m->wdata = val & 0xff;
	do tick(); while (!m->ack);
	m->sel = 0; m->wr = 0;
	tick();
}
static int rd(int reg) {
	m->sel = 1; m->wr = 0; m->addr = reg; m->be = 1;
	do tick(); while (!m->ack);
	int v = m->rdata & 0xff;
	m->sel = 0;
	tick();
	return v;
}

// qscreg.h
enum { MR = 0, SR = 1, CSR = 1, CR = 2, FIFO = 3 };
enum { ACRAB = 4, ISRAB = 5, IMRAB = 5, ISRCD = 0x15, IMRCD = 0x15,
       BIDCRA = 0x20, CIR = 0x28, GICR = 0x29, IVR = 0x29, GBICR = 0x2a, UCIR = 0x2a,
       GFIFO = 0x2b, ICR = 0x2c };
enum { MRONE = 0x10, RXRESET = 0x20, TXRESET = 0x30, ERRRESET = 0x40, BRKINTRESET = 0x50,
       BRKSTART = 0x60, BRKSTOP = 0x70, MRZERO = 0xb0, TXDIS = 8, TXEN = 4, RXDIS = 2, RXEN = 1 };
enum { RBRK = 0x80, FRERR = 0x40, PERR = 0x20, ROVRN = 0x10, TXEMT = 8, TXRDY = 4, FFULL = 2, RXRDY = 1 };
enum { RXRTS = 0x80, PARDIS = 0x10, ODDPAR = 4, PAREN = 0, CL8 = 3, SB1 = 7, BD9600 = 0xbb, BD4800 = 0x99 };
static int creg(int line, int r) { return line * 8 + r; }

static const int mr1v[4] = { PARDIS | RXRTS | CL8, PARDIS | RXRTS | CL8, PARDIS | RXRTS | CL8, ODDPAR | PAREN | RXRTS | CL8 };

static void qsc_init() {
	for (int line = 0; line < 4; line++) {
		wr(creg(line, CR), RXRESET | TXDIS | RXDIS); run(50);
		wr(creg(line, CR), TXRESET | TXDIS | RXDIS); run(50);
		wr(creg(line, CR), ERRRESET | TXDIS | RXDIS); run(50);
		wr(creg(line, CR), BRKINTRESET | TXDIS | RXDIS); run(50);
		wr(creg(line, CR), MRZERO | TXDIS | RXDIS); run(50);
		wr(creg(line, MR), 0);
		wr(creg(line, MR), mr1v[line]);
		wr(creg(line, MR), SB1);
		wr(creg(line, CSR), line < 2 ? BD9600 : BD4800);
		wr(creg(line, CR), TXEN | RXEN); run(50);
	}
	wr(IMRAB, 0); wr(IMRCD, 0);
	wr(ICR, 0);
	for (int r = BIDCRA; r <= BIDCRA + 3; r++) wr(r, 0);
	wr(IVR, 0x200 >> 2);
}

static bool wait_for(bool (*cond)(), int max) {
	for (int i = 0; i < max; i++) { if (cond()) return true; tick(); }
	return false;
}
static bool irq_hi() { return m->irq; }
static bool irq_lo() { return !m->irq; }

static void loopback(int csr, int baud) {
	for (int l = 0; l < 4; l++) { wr(creg(l, CSR), csr); start_len[l] = 0; }
	for (int k = 0; k < 8; k++)
		for (int l = 0; l < 4; l++) {
			CHECK(rd(creg(l, SR)) & TXRDY, "ch%d TXRDY before byte %d", l, k);
			wr(creg(l, FIFO), (0x35 * k + 0x51 * l + 0x80 * (k & 1)) & 0xff);
		}
	int bit = 50000000 / baud;
	run(bit * 10 * 9 + bit * 4);
	for (int l = 0; l < 4; l++) {
		int sr = rd(creg(l, SR));
		CHECK(sr == (TXEMT | TXRDY | FFULL | RXRDY), "ch%d %d baud SR=%02x", l, baud, sr);
		CHECK(abs(start_len[l] - bit) < bit / 32 + 2, "ch%d %d baud bit %d clocks, want %d", l, baud, start_len[l], bit);
		for (int k = 0; k < 8; k++) {
			int s = rd(creg(l, SR));
			int d = rd(creg(l, FIFO));
			int want = (0x35 * k + 0x51 * l + 0x80 * (k & 1)) & 0xff;
			CHECK((s & 0xf1) == RXRDY && d == want, "ch%d %d baud byte %d: SR=%02x data=%02x want %02x", l, baud, k, s, d, want);
		}
		CHECK(rd(creg(l, SR)) == (TXEMT | TXRDY), "ch%d %d baud SR after drain", l, baud);
	}
	printf("loopback %d baud: bit time %d/%d/%d/%d clocks (nominal %d)\n", baud,
	       start_len[0], start_len[1], start_len[2], start_len[3], bit);
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	m = new Vvxt_qsc;
	m->reset = 1; m->ipr_ab = 0; m->ipr_cd = 0; m->iack = 0;
	for (int i = 0; i < 4; i++) prev_txd[i] = 1;
	run(10);
	m->reset = 0;
	run(10);

	// --- init sequence (qsc_attach)
	qsc_init();
	for (int l = 0; l < 4; l++) {
		int sr = rd(creg(l, SR));
		CHECK(sr == (TXEMT | TXRDY), "ch%d SR after init %02x", l, sr);
		wr(creg(l, CR), MRZERO);
		int a = rd(creg(l, MR)), b = rd(creg(l, MR)), c = rd(creg(l, MR)), d = rd(creg(l, MR));
		CHECK(a == 0x0f && b == mr1v[l] && c == SB1 && d == SB1, "ch%d MR readback %02x %02x %02x %02x", l, a, b, c, d);
	}
	CHECK(rd(ISRAB) == 0x11 && rd(ISRCD) == 0x11, "ISR after init");
	CHECK(!m->irq, "irq after init");
	printf("init: ok\n");

	// --- loopback at both rates on every channel (channel D odd parity)
	loopback(BD9600, 9600);
	loopback(BD4800, 4800);

	// --- overrun: 10 characters into channel B at 9600 without reading
	wr(creg(1, CSR), BD9600);
	for (int k = 0; k < 10; k++) {
		while (!(rd(creg(1, SR)) & TXRDY)) run(100);
		wr(creg(1, FIFO), k);
	}
	run(5208 * 10 * 11);
	{
		int sr = rd(creg(1, SR));
		CHECK((sr & (ROVRN | FFULL | RXRDY)) == (ROVRN | FFULL | RXRDY), "overrun SR=%02x", sr);
		int got[9];
		for (int k = 0; k < 9; k++) got[k] = rd(creg(1, FIFO));
		for (int k = 0; k < 8; k++) CHECK(got[k] == k, "overrun byte %d = %d", k, got[k]);
		CHECK(got[8] == 9, "held byte after overrun = %d (want 9, 8 was lost)", got[8]);
		wr(creg(1, CR), ERRRESET);
		CHECK(rd(creg(1, SR)) == (TXEMT | TXRDY), "SR after ERRRESET");
	}
	printf("overrun: ok\n");

	// --- local loop on channel A, line disconnected
	wr(creg(0, CSR), BD9600);
	loop_ext[0] = false;
	wr(creg(0, CR), MRONE);
	wr(creg(0, MR), mr1v[0]);
	wr(creg(0, MR), 0x80 | SB1);
	wr(creg(0, FIFO), 0xa5);
	{
		bool txd_low = false;
		for (int i = 0; i < 5208 * 12; i++) { if (!(m->txd & 1)) txd_low = true; tick(); }
		CHECK(!txd_low, "txd toggled in local loop");
		CHECK(rd(creg(0, SR)) & RXRDY, "local loop no RXRDY");
		CHECK(rd(creg(0, FIFO)) == 0xa5, "local loop data");
	}
	wr(creg(0, CR), MRONE);
	wr(creg(0, MR), mr1v[0]);
	wr(creg(0, MR), SB1);
	loop_ext[0] = true;
	printf("local loop: ok\n");

	// --- break on channel A
	wr(creg(0, CR), BRKSTART);
	run(5208 * 25);
	wr(creg(0, CR), BRKSTOP);
	run(5208 * 3);
	{
		int sr = rd(creg(0, SR));
		CHECK((sr & (RBRK | RXRDY)) == (RBRK | RXRDY), "break SR=%02x", sr);
		CHECK(rd(creg(0, FIFO)) == 0, "break char");
		CHECK(rd(ISRAB) & 0x04, "ISR delta break A");
		wr(creg(0, CR), BRKINTRESET);
		wr(creg(0, CR), ERRRESET);
		CHECK(!(rd(ISRAB) & 0x04), "delta break after reset");
		CHECK(!(rd(creg(0, SR)) & (RBRK | RXRDY)), "SR after break clear");
	}
	printf("break: ok\n");

	// --- CR command D is reserved: status stays per character
	wr(creg(0, CR), 0xd0);
	wr(creg(0, FIFO), 0x55);
	run(5208 * 11);
	wr(creg(0, CR), BRKSTART);
	run(5208 * 25);
	wr(creg(0, CR), BRKSTOP);
	run(5208 * 3);
	{
		int sr = rd(creg(0, SR));
		CHECK((sr & (RBRK | FFULL | RXRDY)) == RXRDY, "cmd D: SR=%02x with good char on top", sr);
		CHECK(rd(creg(0, FIFO)) == 0x55, "cmd D: first char");
		CHECK(rd(creg(0, SR)) & RBRK, "cmd D: break at top");
		CHECK(rd(creg(0, FIFO)) == 0, "cmd D: break char");
		wr(creg(0, CR), BRKINTRESET);
		wr(creg(0, CR), ERRRESET);
		CHECK(!(rd(creg(0, SR)) & (RBRK | RXRDY)), "cmd D: SR after clear");
	}
	printf("cr command d: ok\n");

	// --- RX interrupt, keyboard line C
	run(5000);
	CHECK(!m->irq, "irq before RX test");
	wr(IMRCD, 0x02);                                  // IRXRDYA of pair CD
	run(10);
	CHECK(!m->irq, "irq with empty RX FIFO");
	wr(creg(2, FIFO), 0x3c);
	CHECK(wait_for(irq_hi, 10417 * 12), "no RX interrupt");
	CHECK(rd(ISRCD) == 0x13, "ISRCD on RX irq");
	wr(UCIR, 0);
	{
		int cir = rd(CIR);
		CHECK(cir == 0x2e, "CIR RX = %02x (want 2e)", cir);
		CHECK(rd(GICR) == 2, "GICR RX");
		CHECK(rd(GBICR) == 1, "GBICR RX");
		m->iack = 1; m->eval();
		CHECK(m->ivec == 0x80, "ivec IVC=00 = %02x", m->ivec);
		tick(); m->iack = 0;
		wr(ICR, 0x01);
		m->eval();
		CHECK(m->ivec == 0x82, "ivec IVC=01 = %02x", m->ivec);
		wr(ICR, 0x02);
		m->eval();
		CHECK(m->ivec == 0x8e, "ivec IVC=10 = %02x", m->ivec);
		wr(ICR, 0x00);
		CHECK(rd(GFIFO) == 0x3c, "GRxFIFO data");
		CHECK(wait_for(irq_lo, 10), "RX irq not withdrawn");
	}
	wr(IMRCD, 0);
	printf("rx interrupt: ok\n");

	// --- TX interrupt, serial line A (qscstart / qscxint)
	wr(IMRAB, 0x01);                                  // ITXRDYA
	CHECK(wait_for(irq_hi, 10), "no TX interrupt with empty FIFO");
	wr(UCIR, 0);
	CHECK(rd(CIR) == 0xe8, "CIR TX");
	wr(GFIFO, 0x11);                                  // GTxFIFO -> channel A
	wr(creg(0, FIFO), 0x22);
	CHECK(wait_for(irq_lo, 10), "TX irq not withdrawn");
	run(100);
	CHECK(!m->irq, "TX irq while FIFO holds a byte");
	CHECK(wait_for(irq_hi, 5208 * 12), "TX irq not raised when FIFO empties");
	wr(IMRAB, 0);
	run(5208 * 22);
	CHECK(rd(creg(0, FIFO)) == 0x11 && rd(creg(0, FIFO)) == 0x22, "TX irq loopback data");
	printf("tx interrupt: ok\n");

	// --- bidding: an empty TX FIFO (bid 7a) outbids one received byte (bid 2e)
	wr(creg(2, FIFO), 0x77);
	run(10417 * 12);
	wr(IMRCD, 0x03);
	run(10);
	wr(UCIR, 0);
	CHECK(rd(CIR) == 0xea, "TX of C wins: CIR=%02x", rd(CIR));
	CHECK(rd(GFIFO) == 0xff, "GRxFIFO with TX winner");
	wr(IMRCD, 0x02);
	run(10);
	wr(UCIR, 0);
	CHECK(rd(CIR) == 0x2e, "then RX of C: CIR=%02x", rd(CIR));
	CHECK(rd(GFIFO) == 0x77, "GRxFIFO 2");
	wr(IMRCD, 0);
	run(10);
	wr(UCIR, 0);
	CHECK(rd(CIR) == 0x00 && !m->irq, "no interrupt: CIR=%02x", rd(CIR));   // type 000 (ROM QDZ test)
	printf("bidding: ok\n");

	// --- counter/timers, power-up sequence of the boot ROM (R:1AF6)
	enum { CTUAB = 6, CTLAB = 7, CTUCD = 0x16, CTLCD = 0x17, ACRCD = 0x14,
	       STARTAB = 0x0e, STOPAB = 0x0f, STARTCD = 0x1e, STOPCD = 0x1f };
	io1a_half = 50;                                    // 500 kHz on I/O1a
	rd(STOPCD); rd(STOPAB);
	wr(IMRAB, 0); wr(IMRCD, 0); wr(ACRAB, 0); wr(ACRCD, 0x60);
	wr(CTUAB, 0xff); wr(CTLAB, 0xff); wr(CTUCD, 0x48); wr(CTLCD, 0x00);
	wr(ICR, 0x3e); wr(IVR, 0x80);
	rd(STOPCD); rd(STOPAB); rd(STARTCD);
	uint64_t ab0 = cyc;
	rd(STARTAB);
	CHECK(!(rd(ISRCD) & 8) && !(rd(ISRAB) & 8), "C/T ready after start");

	// delay(ms) at R:184AC: stop, start, stop, then poll ISRcd[3]; restart per tick
	rd(STOPCD); rd(STARTCD); uint64_t t0 = cyc; rd(STOPCD);
	for (int k = 0; k < 3; k++) {
		while (!(rd(ISRCD) & 8)) {}
		uint64_t t1 = cyc;
		double ms = (t1 - t0) / 50000.0;
		printf("C/T cd tick %d: %.4f ms\n", k, ms);
		CHECK(ms > 9.9 && ms < 10.1, "C/T cd tick %.4f ms", ms);
		rd(STARTCD); t0 = cyc; rd(STOPCD);
	}
	CHECK(!m->irq, "C/T irq below ICR threshold");

	// free-running timer: ISR[3] again 10 ms after a stop, which does not stop it
	rd(STOPCD); t0 = cyc;
	while (!(rd(ISRCD) & 8)) {}
	CHECK(abs((int)(cyc - t0) - 500000) < 5000, "timer keeps running after stop: %d", (int)(cyc - t0));

	// interrupt: ICR 2, IMRcd[3]; bid {BCRd[1:0], 0101, 11}
	wr(ICR, 0x02); rd(STOPCD); wr(IMRCD, 0x08);
	CHECK(wait_for(irq_hi, 600000), "C/T cd interrupt");
	wr(UCIR, 0);
	CHECK(rd(CIR) == 0x17, "C/T cd CIR=%02x", rd(CIR));
	rd(STOPCD); run(10);
	CHECK(!m->irq, "C/T cd interrupt cleared by stop");
	wr(IMRCD, 0); wr(ICR, 0x3e);

	// C/T ab counts I/O1a edges down from 0xFFFF; the ROM reads CTU, CTL, CTU (R:17A5C)
	int u = rd(CTUAB), l = rd(CTLAB), u2 = rd(CTUAB);
	int cnt = u == u2 ? (u << 8 | l) : -1;
	int want = 0xffff - (int)((cyc - ab0) / 100);
	CHECK(abs(cnt - want) <= 2, "C/T ab count %04x want %04x", cnt, want);
	// counter mode terminal count sets ISRab[3]; stop stops and clears it
	wr(CTUAB, 0); wr(CTLAB, 0x10); rd(STARTAB);
	run(100 * 15);
	CHECK(!(rd(ISRAB) & 8), "C/T ab ready early");
	run(100 * 2 + 10);
	CHECK(rd(ISRAB) & 8, "C/T ab ready at terminal count");
	rd(STOPAB);
	u = rd(CTUAB); l = rd(CTLAB);
	run(1000);
	CHECK(!(rd(ISRAB) & 8) && rd(CTUAB) == u && rd(CTLAB) == l && u == 0xff, "C/T ab stopped at %02x%02x", u, l);
	// X1/16 timer, preset 2: ISR[3] after 4 * 16 crystal clocks
	wr(ACRAB, 0x70); wr(CTUAB, 0); wr(CTLAB, 2); rd(STARTAB); t0 = cyc;
	while (!(rd(ISRAB) & 8)) {}
	CHECK(abs((int)(cyc - t0) - 868) < 30, "X1/16 timer %d clocks", (int)(cyc - t0));
	rd(STOPAB);
	printf("counter/timers: ok\n");

	// --- change of state, the ROM's parallel port interrupt test (R:A580):
	// ACK on I/O0c (ipr_cd[0]); ICR 2, ACRcd |= 1, IMRcd = 80; vector 0x218
	// (IVR 0x80, type 001, channel c); the handler (R:A6E6) reads CIR, GIBCR,
	// GICR, then IPCRcd, and expects type 1, one or two interrupts and IPCR[4].
	io1a_half = 0;
	wr(ACRAB, 0); wr(ACRCD, 0x60); wr(IMRAB, 0); wr(IMRCD, 0); wr(ICR, 0x3e);
	m->ipr_ab = 0x00; m->ipr_cd = 0x7f;                // ACK high: data latch D4 = 0
	run(10000);
	rd(ACRAB); rd(ACRCD);                              // IPCR ab/cd: clear the detectors
	CHECK(rd(ACRCD) == 0x0f, "IPCRcd idle %02x", rd(ACRCD));
	// a short glitch (under one 26 us sample period) is not a change
	m->ipr_cd = 0x7e; run(200); m->ipr_cd = 0x7f; run(10000);
	CHECK(rd(ACRCD) == 0x0f, "IPCRcd after glitch");
	// a change sets IPCR[4] but not ISR[7] while ACR[0] is 0
	m->ipr_cd = 0x7e; run(6000);
	CHECK(!(rd(ISRCD) & 0x80), "ISRcd[7] with ACR[0] = 0");
	int ip = rd(ACRCD);
	CHECK(ip == 0x1e, "IPCRcd after ACK fall %02x", ip);
	CHECK(rd(ACRCD) == 0x0e, "IPCRcd cleared by read");

	int n_int = 0, last_ipcr = 0, bad = 0, va;
	auto service = [&]() {
		if (!m->irq) return;
		m->iack = 1; m->eval();
		int vec = m->ivec;
		tick(); m->iack = 0;
		int cir = rd(CIR); rd(GBICR); rd(GICR);
		if (((cir >> 2) & 7) == 1) { last_ipcr = rd(ACRCD); n_int++; }
		else bad++;
		CHECK(vec == 0x86 && cir == 0x06, "COS vector %02x CIR %02x", vec, cir);
		run(20);
		CHECK(!m->irq, "COS irq cleared by IPCR read");
	};
	auto delay = [&](int ms) { for (int k = 0; k < ms * 50000; k += 100) { run(100); service(); } };

	m->ipr_ab = 0; m->ipr_cd = 0x7f; run(10000);
	m->ipr_cd = 0x7e;                                  // R:A5C6: data 0xFF, ACK low
	rd(ACRCD);                                         // R:A5D0
	wr(ICR, 0x02); wr(ACRCD, 0x61); wr(IMRAB, 0); wr(IMRCD, 0x80);   // R:A748
	delay(10);                                         // the late change interrupts here
	n_int = 0;                                         // R:A628
	m->ipr_cd = 0x7f; delay(20);                       // data 0, ACK high
	m->ipr_cd = 0x7e; delay(10);                       // data 0xFF, ACK low
	CHECK(bad == 0 && (n_int == 1 || n_int == 2) && (last_ipcr & 0x10), "PRL COS: %d interrupts, %d bad, IPCR %02x", n_int, bad, last_ipcr);
	CHECK(n_int == 2, "PRL COS: %d interrupts", n_int);
	wr(IMRCD, 0); wr(ACRCD, 0x60); rd(ACRCD);

	// SPX interrupt on I/O0d (ipr_cd[2], active low), the VXT kernel's setup
	// (K:3B538): ICR 2, ACRcd 0x64, IVR 0x80, IMRcd 0x80; vector 0x218, IPCR[6]
	wr(ICR, 0x02); wr(ACRCD, 0x64); wr(IMRCD, 0x80); rd(ACRCD);
	m->ipr_cd = 0x7a; run(6000);
	CHECK(m->irq, "SPX COS irq");
	m->iack = 1; m->eval(); va = m->ivec; tick(); m->iack = 0;
	CHECK(va == 0x86, "SPX COS vector %02x", va);
	ip = rd(ACRCD);
	CHECK(ip == 0x4a, "SPX IPCRcd %02x", ip);
	run(20);
	CHECK(!m->irq, "SPX COS cleared");
	m->ipr_cd = 0x7e; run(6000);
	CHECK(m->irq && rd(ACRCD) == 0x4e, "SPX COS on release");
	wr(IMRCD, 0); wr(ACRCD, 0x60); wr(ICR, 0x3e); run(20);

	// I/O0a on DUART ab: vector 0x84, BCRa[4:2] raises the bid
	wr(ACRAB, 0x01); wr(IMRAB, 0x80); wr(0x20, 0x1c);
	m->ipr_ab = 0x01; run(6000);
	CHECK(rd(ISRAB) & 0x80, "ISRab[7]");
	CHECK(m->irq, "COS ab irq");
	m->iack = 1; m->eval(); va = m->ivec; tick(); m->iack = 0;
	CHECK(va == 0x84 && rd(CIR) == 0xe4, "COS ab vector %02x CIR %02x", va, rd(CIR));
	CHECK(rd(ACRAB) == 0x11, "IPCRab");
	run(10);
	CHECK(!(rd(ISRAB) & 0x80) && !m->irq, "COS ab cleared");
	wr(IMRAB, 0); wr(ACRAB, 0); wr(0x20, 0); wr(ICR, 0x3e);
	printf("change of state: ok\n");

	printf("%s (%d failures, %llu cycles)\n", fails ? "FAIL" : "PASS", fails, (unsigned long long)cyc);
	delete m;
	return fails ? 1 : 0;
}
