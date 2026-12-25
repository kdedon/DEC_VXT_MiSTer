// tb_sysmap.cpp - unit test for vxt_sysmap.v: every region is reached
// once per reference, the simple registers, the NVR on both ports, the
// Ethernet address ROM, the SIMM register, the reset and Ethernet port
// latches, the cache diagnostic space, unmapped addresses and interrupt
// routing.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include "Vvxt_sysmap.h"
#include "verilated.h"

static Vvxt_sysmap *d;
static int fails = 0;
static uint32_t ram[1024];
static int m_cnt, m_lat;         // memory port model: answers after m_lat
static int nsel[8];              // selects seen (rising), per device

#define CHECK(c, ...) do { if (!(c)) { printf("FAIL: " __VA_ARGS__); printf("\n"); fails++; } } while (0)

// combinational peripherals: ack in the cycle of the select
static void periph() {
	d->sgec_ack = d->sel_sgec; d->sgec_rdata = 0x5E000000 | (d->pio_addr & 0xF);
	d->qsc_ack = d->sel_qsc;   d->qsc_rdata = 0x05C00000 | d->pio_addr;
	d->bt459_ack = d->sel_bt459; d->bt459_rdata = 0xB7000000 | d->pio_addr;
}

static int prev_sel[8];
static void tick() {
	d->clk = 0; d->eval(); periph(); d->eval();
	int s[8] = { d->m_stb, d->rom_stb, d->fb_stb, d->sel_sgec, d->sel_qsc, d->x21_stb, d->sel_bt459, 0 };
	for (int i = 0; i < 7; i++) {
		if (s[i] && !prev_sel[i]) nsel[i]++;
		prev_sel[i] = s[i];
	}
	// memories: registered answer m_lat clocks after the strobe
	bool mem = d->m_stb || d->rom_stb || d->fb_stb || d->x21_stb;
	bool ackn = mem && m_cnt == m_lat;
	uint32_t rd = 0;
	if (ackn) {
		if (d->m_stb) {
			uint32_t i = (d->m_adr >> 2) & 1023;
			if (d->m_we) ram[i] = d->m_wdat; else rd = ram[i];
		} else if (d->rom_stb) rd = 0x40000000 | d->rom_adr;
		else if (d->x21_stb) rd = 0x21000000 | d->x21_adr;
		else rd = 0xFB000000 | d->fb_adr;
	}
	m_cnt = mem && !ackn ? m_cnt + 1 : 0;
	d->clk = 1; d->eval();
	d->m_ack = d->rom_ack = d->fb_ack = d->x21_ack = 0;
	if (ackn) {
		if (d->m_stb || prev_sel[0]) { d->m_ack = 1; d->m_rdat = rd; }
		else if (prev_sel[1]) { d->rom_ack = 1; d->rom_rdat = rd; }
		else if (prev_sel[5]) { d->x21_ack = 1; d->x21_rdat = rd; }
		else { d->fb_ack = 1; d->fb_rdat = rd; }
	}
	d->eval(); periph(); d->eval();
}

// one reference, as vcache makes it: strobe until ack (or io_err), then
// drop it and wait for ack to drop
static bool ref(bool we, uint32_t a, uint32_t wd, uint32_t &rd, int sel = 0xF) {
	d->stb = 1; d->we = we; d->adr = a; d->wdat = wd; d->sel = sel;
	d->eval(); periph(); d->eval();
	bool ok = false;
	for (int i = 0; i < 50; i++) {
		if (d->io_err) break;
		if (d->ack) { rd = d->rdat; ok = true; break; }
		tick();
	}
	tick();
	d->stb = 0;
	for (int i = 0; i < 5; i++) tick();
	return ok;
}
static uint32_t rd32(uint32_t a) { uint32_t v = 0xDEADBEEF; if (!ref(false, a, 0, v)) v = 0xEEEEEEEE; return v; }
static bool wr32(uint32_t a, uint32_t v, int sel = 0xF) { uint32_t x; return ref(true, a, v, x, sel); }

// the station address ROM: address, checksum, reversed copy, copy, pattern
static void check_ea(uint64_t na) {
	uint8_t ea[32], mac[6];
	for (int i = 0; i < 6; i++) mac[i] = na >> (40 - 8 * i);
	for (int i = 0; i < 32; i++) ea[i] = rd32(0x200C4000 + 4 * i) & 0xFF;
	for (int i = 0; i < 6; i++) CHECK(ea[i] == mac[i], "ea[%d] %02X", i, ea[i]);
	unsigned k = 0;
	for (int i = 0; i < 3; i++) {
		k <<= 1; if (k > 0xFFFF) k -= 0xFFFF;
		k += (mac[2 * i] << 8) | mac[2 * i + 1]; if (k > 0xFFFF) k -= 0xFFFF;
	}
	if (k == 0xFFFF) k = 0;
	CHECK(ea[6] == (k >> 8) && ea[7] == (k & 0xFF), "checksum %02X%02X want %04X", ea[6], ea[7], k);
	for (int i = 0; i < 8; i++) CHECK(ea[8 + i] == ea[7 - i] && ea[16 + i] == ea[i], "ea copies %d", i);
	static const uint8_t pat[8] = { 0xFF, 0, 0x55, 0xAA, 0xFF, 0, 0x55, 0xAA };
	for (int i = 0; i < 8; i++) CHECK(ea[24 + i] == pat[i], "ea pattern %d", i);
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	d = new Vvxt_sysmap;
	d->cfg_gfx = 1; d->cfg_nospx = 1; d->cfg_b65 = 2; d->cfg_b3 = 1;
	d->mfb_id = 5; d->spx_major = 0xA; d->res_code = 6;
	d->simm_cfg = 0x3F;
	d->par2_in = 0x40; d->par3_in = 0x3C; d->stat_in = 0x0C;
	d->niaddr = 0x08002B000000ull;
	d->reset = 1;
	for (int i = 0; i < 4; i++) tick();
	d->reset = 0;
	tick();

	// RAM, with a memory that answers late (and once with no latency)
	for (m_lat = 0; m_lat < 3; m_lat++) {
		int n0 = nsel[0];
		CHECK(wr32(0x100 + 4 * m_lat, 0x1234500 + m_lat), "ram write lat %d", m_lat);
		CHECK(rd32(0x100 + 4 * m_lat) == 0x1234500u + m_lat, "ram read lat %d", m_lat);
		CHECK(nsel[0] - n0 == 2, "ram selects %d", nsel[0] - n0);
	}
	m_lat = 1;
	CHECK(rd32(0x00FFFFFC) != 0xEEEEEEEE, "top of 16 MB is RAM");
	CHECK(rd32(0x01000000) == 0xEEEEEEEE, "above 16 MB: no memory");
	// ROM and SIE
	CHECK(rd32(0x20040000) == 0x40000000, "rom 0: %08X", rd32(0x20040000));
	CHECK(rd32(0x20040004) == 0x08000000, "SIE: %08X", rd32(0x20040004));
	CHECK(rd32(0x2007FFFC) == (0x40000000 | 0xFFFF), "rom top");
	CHECK(wr32(0x20040010, 1), "rom write ignored, answered");
	CHECK(rd32(0x20080000 - 0) != 0xEEEEEEEE, "20080000 decoded");
	// peripherals, each selected once per reference
	int n3 = nsel[3], n4 = nsel[4], n5 = nsel[5], n6 = nsel[6];
	CHECK(rd32(0x20008004) == 0x5E000001, "sgec csr1: %08X", rd32(0x20008004));
	CHECK(wr32(0x200A0008, 0x41), "qsc write");
	CHECK(rd32(0x200A00FC) == 0x05C0003F, "qsc last reg");
	CHECK(rd32(0x39B14000) == 0xB7001000, "bt459: %08X", rd32(0x39B14000));
	CHECK(rd32(0x21000000) == 0x21000000, "x21 0");
	CHECK(rd32(0x2107FFFC) == (0x21000000 | 0x1FFFF), "x21 top");
	CHECK(rd32(0x21080000) == 0x21000000, "x21 alias past 512 KB");
	CHECK(rd32(0x22000000) == 0xEEEEEEEE, "past x21");
	CHECK(nsel[3] - n3 == 1 && nsel[4] - n4 == 2 && nsel[5] - n5 == 3 && nsel[6] - n6 == 1,
	      "selects %d %d %d %d", nsel[3] - n3, nsel[4] - n4, nsel[5] - n5, nsel[6] - n6);
	CHECK(rd32(0x20008040) == 0xEEEEEEEE, "past the SGEC CSRs");
	// framebuffer: with no SPX part of the stub (writes ignored, reads 0)
	int n2 = nsel[2];
	CHECK(rd32(0x38000000) == 0 && wr32(0x383FFFFC, 1), "no SPX: fb reads 0");
	CHECK(nsel[2] == n2, "no SPX: fb not selected");
	d->cfg_nospx = 0;
	CHECK(rd32(0x38000000) == 0xFB000000, "fb 0");
	CHECK(rd32(0x383FFFFC) == (0xFB000000 | 0xFFFFF), "fb top");
	CHECK(rd32(0x38400000) == 0xEEEEEEEE, "past the fb");
	d->cfg_nospx = 1;
	// configuration, LEDs, PARCTL, invalidate filter
	CHECK(rd32(0x200C0000) == 0xCA, "cfg %02X", rd32(0x200C0000));
	d->cfg_gfx = 0; d->cfg_nospx = 0; d->cfg_b65 = 1; d->cfg_b3 = 0;
	CHECK(rd32(0x200C0000) == 0x20, "cfg %02X", rd32(0x200C0000));
	d->cfg_b0 = 1; d->cfg_b4 = 1;
	CHECK(rd32(0x200C0000) == 0x31, "cfg %02X", rd32(0x200C0000));
	CHECK(rd32(0x200C0010) == 0, "200C0010 %02X", rd32(0x200C0010));
	d->cfg_b0 = 0; d->cfg_b4 = 0;
	// 256 KB mono framebuffer: the upper half aliases
	CHECK(rd32(0x2107FFFC) == (0x21000000 | 0xFFFF), "x21 256 KB alias");
	// SIMM register
	CHECK(rd32(0x20020000) == 0x3F, "simm %02X", rd32(0x20020000));
	d->simm_cfg = 0x1C;
	CHECK(rd32(0x20020000) == 0x1C, "simm %02X", rd32(0x20020000));
	CHECK(wr32(0x20020000, 0) && rd32(0x20020000) == 0x1C, "simm read only");
	CHECK(rd32(0x20020004) == 0xEEEEEEEE, "past the SIMM register");
	CHECK(d->leds == 0, "leds off after reset %04X", d->leds);
	CHECK(wr32(0x200C1000, 0xA55A, 0x3), "led write");
	CHECK(rd32(0x200C1000) == 0xA55A && d->leds == 0x5AA5, "leds %04X", d->leds);
	// parallel port, status, 20150800
	CHECK(rd32(0x200C2000) == 0x40 && rd32(0x200C3000) == 0x3C, "par in");
	CHECK(wr32(0x200C2000, 8) && wr32(0x200C3000, 0xC), "par write");
	CHECK(d->par2_out == 8 && d->par3_out == 0xC, "par out %X %X", d->par2_out, d->par3_out);
	CHECK(rd32(0x200C5000) == 0x0C, "status");
	// I/O reset: 0 three times then FF three times (R:1ACC), one pulse
	int pulses = 0;
	for (int i = 0; i < 6; i++) {
		uint32_t x;
		d->stb = 1; d->we = 1; d->adr = 0x200C6000; d->wdat = i < 3 ? 0 : 0xFF; d->sel = 1;
		for (int k = 0; k < 8; k++) { tick(); pulses += d->io_rst; if (k == 3) d->stb = 0; }
		(void)x;
	}
	CHECK(pulses == 1, "io_rst pulses %d", pulses);
	CHECK(rd32(0x200C6000) == 0xFF, "reset latch");
	// Ethernet port select
	CHECK(d->eth_port == 0, "eth port after reset");
	CHECK(wr32(0x200C7000, 7) && rd32(0x200C7000) == 7 && d->eth_port == 7, "eth port 7");
	CHECK(wr32(0x200C7000, 5) && (rd32(0x200C7000) & 2) == 0 && d->eth_port == 5, "eth port 5");
	CHECK(rd32(0x200C8000) == 0xEEEEEEEE, "200C8000 unmapped");
	// cache diagnostic space as the CACHE test uses it (R:11124, R:11220):
	// per bank, fill data and tags, read back, complement bytewise
	for (int b = 0; b < 8; b++) {
		CHECK(wr32(0x20150800, 1u << b), "bank select");
		for (int i = 0; i < 256; i++) wr32(0x20150400 + 4 * i, 0x01010101u * (b + 1) ^ i);
		for (int i = 0; i < 128; i++) wr32(0x20150000 + 8 * i, 0x5A5A5C00u ^ (b << 10) ^ (i << 13));
	}
	for (int b = 7; b >= 0; b--) {
		wr32(0x20150800, 1u << b);
		bool okd = true, okt = true;
		for (int i = 0; i < 256; i++) okd &= rd32(0x20150400 + 4 * i) == (0x01010101u * (b + 1) ^ i);
		for (int i = 0; i < 128; i++) okt &= rd32(0x20150000 + 8 * i) == (0x5A5A5C00u ^ (b << 10) ^ (i << 13));
		CHECK(okd && okt, "cache bank %d data %d tags %d", b, okd, okt);
	}
	wr32(0x20150800, 4);
	CHECK(wr32(0x20150402, 0x00AB0000, 4) && rd32(0x20150400) == ((0x03030303u & 0xFF00FFFF) | 0xAB0000), "cache byte write");
	CHECK(wr32(0x20150800, 0xFF) && rd32(0x20150400 + 4) == (0x01010101u ^ 1), "mask FF selects bank 0");
	CHECK(wr32(0x20150800, 0x12345678) && rd32(0x20150800) == 0x12345678, "20150800");
	CHECK(rd32(0x20150A00) == 0xEEEEEEEE, "past 20150800");
	// mfb timing block
	for (int i = 0; i < 21; i++) CHECK(wr32(0x200B0000 + 4 * i, 0xF0 | (i & 0xF)), "mfb write %d", i);
	CHECK(wr32(0x200B004C, 3), "mfb enable");
	for (int i = 0; i < 21; i++) {
		unsigned want = i == 19 ? 3 : (i & 0xF);
		CHECK(rd32(0x200B0000 + 4 * i) == want, "mfb read %d", i);
		CHECK(((d->mfb_tim[i / 8] >> (4 * (i % 8))) & 0xF) == want, "mfb_tim %d", i);
	}
	CHECK(rd32(0x200B0190) == 5, "mfb id");
	CHECK(rd32(0x200B0054) == 0 && rd32(0x200BFFFC) == 0, "mfb rest reads 0");
	// SPX stub, resolution
	CHECK(rd32(0x39302100) == 0xA0000000, "spx major %08X", rd32(0x39302100));
	CHECK(wr32(0x39B00010, 0x400) && wr32(0x3930212C, 1), "spx writes");
	CHECK(rd32(0x39B00014) == 0x00888810, "spx poll");
	CHECK(rd32(0x3930FFFC) == 0 && rd32(0x39B0FFFC) == 0, "spx reads 0");
	CHECK(rd32(0x39BC0000) == (6u << 17), "res code %08X", rd32(0x39BC0000));
	CHECK(rd32(0x39310000) == 0xEEEEEEEE, "past spx");
	CHECK(wr32(0x20080014, 0x03000101), "parctl write");
	CHECK(rd32(0x20080014) == 0x03000101, "parctl");
	CHECK(wr32(0x20200000, 0xFFFFFFFF), "invflt write");
	CHECK(rd32(0x20203FFC) == 0, "invflt reads 0");
	// Ethernet address ROM: the default, then a unit's own address
	check_ea(0x08002B000000ull);
	d->niaddr = 0x08002BA1B2C3ull; tick();
	check_ea(0x08002BA1B2C3ull);
	d->niaddr = 0x08002BFFFFFFull; tick();
	check_ea(0x08002BFFFFFFull);
	CHECK(rd32(0x200C4080) == 0xEEEEEEEE, "past the address ROM");
	// NVR: a byte a longword, both ports
	CHECK(wr32(0x20090000, 0x11223344), "nvr write");
	CHECK(wr32(0x20097FFC, 0x000000A5), "nvr write top");
	CHECK(rd32(0x20090000) == 0x44, "nvr 0: %08X", rd32(0x20090000));
	CHECK(rd32(0x20097FFC) == 0xA5, "nvr top");
	d->nv_addr = 0x1FFF; tick(); tick();
	CHECK(d->nv_dout == 0xA5, "nvr port b read %02X", d->nv_dout);
	d->nv_addr = 5; d->nv_din = 0x77; d->nv_we = 1; tick(); d->nv_we = 0; tick();
	CHECK(rd32(0x20090014) == 0x77, "nvr port b write");
	CHECK(rd32(0x20098000) == 0xEEEEEEEE, "past the NVR");
	// unmapped
	CHECK(rd32(0x20000000) == 0xEEEEEEEE, "20000000 unmapped");
	CHECK(rd32(0x30000000) == 0xEEEEEEEE, "30000000 unmapped");
	// interrupts
	d->qsc_irq = 1; d->qsc_ivec = 0x80; d->eval();
	CHECK(d->io_ipl == 0x14 && d->io_vec == 0x200, "qsc irq %X %X", d->io_ipl, d->io_vec);
	d->sgec_irq = 1; d->sgec_ipl = 0; d->sgec_ivec = 0x2A0; d->eval();
	CHECK(d->io_ipl == 0x14 && d->io_vec == 0x200, "qsc first at 14");
	d->io_iack = 1; d->eval();
	CHECK(d->qsc_iack && !d->sgec_iack, "iack to qsc");
	d->io_iack = 0; d->qsc_irq = 0; d->eval();
	CHECK(d->io_ipl == 0x14 && d->io_vec == 0x2A0, "sgec");
	d->qsc_irq = 1; d->sgec_ipl = 1; d->eval();
	CHECK(d->io_ipl == 0x15 && d->io_vec == 0x2A0, "sgec at 15 first");
	d->io_iack = 1; d->eval();
	CHECK(d->sgec_iack && !d->qsc_iack, "iack to sgec");
	d->io_iack = 0; d->qsc_irq = 0; d->sgec_irq = 0; d->eval();
	CHECK(d->io_ipl == 0, "no request");
	// the SGEC goes above the QSC after the CPU took the QSC's level 14
	d->qsc_irq = 1; tick(); tick();
	d->io_ihold = 1; d->sgec_irq = 1; d->sgec_ipl = 1; tick(); tick();
	CHECK(d->io_ipl == 0x15, "sgec requests 15");
	CHECK(d->io_vec == 0x200, "held: qsc vector %X", d->io_vec);
	d->io_iack = 1; d->eval();
	CHECK(d->qsc_iack && !d->sgec_iack, "held: iack to qsc");
	d->io_iack = 0; d->qsc_irq = 0; tick(); d->io_ihold = 0; d->eval();
	CHECK(d->io_ipl == 0x15 && d->io_vec == 0x2A0, "released: sgec");
	d->sgec_irq = 0; tick(); tick();

	printf("%s (%d failures)\n", fails ? "FAIL" : "PASS", fails);
	delete d;
	return fails ? 1 : 0;
}
