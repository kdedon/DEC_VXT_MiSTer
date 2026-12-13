// tb_cd.cpp - random traffic through the memory port of the VXT core
// (vax_cpuport, vxt_io's grant and muxes, vax_cache) with a checking
// reference memory.
//
//   ./obj/Vtb_cd [seed=N] [cycles=N] [dis=0|1] [trace=N]
//
// Masters: the CPU (fast path, or the chain to vxt_io for references
// the fast path cannot take: con, the 21000000 window, the ROM), the
// SGEC DMA and the video fetch. The SDRAM side is a model with random
// latency that also chains writes through nxt_* as vax_sdram does.
//
// Ordering: every memory reference takes effect at the clock its master
// sees its acknowledge (the cache serialises the two ports and holds both
// while it answers), so writes update the reference memory and reads are
// checked against it in that order. At the end the write buffer is
// drained, every hot line is read back through the cache, and the SDRAM
// image must equal the reference memory.

#include "Vtb_cd.h"
#include "verilated.h"
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <vector>
#include <string>

static uint64_t rs = 1;
static inline uint64_t rnd() {
	rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}
static inline uint32_t rn(uint32_t n) { return (uint32_t)(rnd() % n); }
static inline bool pct(uint32_t p) { return rn(100) < p; }

static const uint32_t MEMSZ   = 1u << 25;           // array, bytes
static const uint32_t RAM_END = 18u << 20;
static const uint32_t ROM_BA  = 0x1C00000, FB_BA = 0x1C80000, WIN_SZ = 0x40000;

static std::vector<uint8_t> sd(MEMSZ), ref(MEMSZ);

static Vtb_cd *t;
static uint64_t cyc;
static uint32_t traceN = 40;

// ------------------------------------------------------------ trace ring
struct Tr {
	uint64_t cyc;
	uint8_t g, mstb, mwe, mack, cst, fstb, ffwd, fack, fmiss, fwe, iostb, ioack, wbv, dw;
	uint32_t madr, mpre, mwdat, msel, mrdat, ixq, fla, frix, ioadr;
	uint8_t creq, cwe, cdone, crstb, cridx, cnxtv;
	uint32_t cadr, cdat, csel, crdat;
	uint8_t cstb, cack, cwe_cpu; uint32_t cadr_cpu, crdat_cpu;
	uint8_t sreq, swr, sack; uint32_t saddr, sbe, swd, srd;
	uint8_t vreq, vack; uint32_t vaddr, vburst, vrd;
};
static std::vector<Tr> ring(256);

static void record() {
	Tr &r = ring[cyc % ring.size()];
	r.cyc = cyc;
	r.g = t->d_g; r.mstb = t->d_mstb; r.mwe = t->d_mwe; r.mack = t->d_mack;
	r.cst = t->d_cstate; r.fstb = t->d_fstb; r.ffwd = t->d_ffwd; r.fack = t->d_fack;
	r.fmiss = t->d_fmiss; r.fwe = t->d_fwe; r.iostb = t->d_iostb; r.ioack = t->d_ioack;
	r.wbv = t->d_wbv; r.dw = t->d_dw;
	r.madr = t->d_madr; r.mpre = t->d_mpre; r.mwdat = t->d_mwdat; r.msel = t->d_msel;
	r.mrdat = t->d_mrdat; r.ixq = t->d_ixq; r.fla = t->d_fla; r.frix = t->d_frix;
	r.ioadr = t->d_ioadr;
	r.creq = t->c_req; r.cwe = t->c_we; r.cdone = t->c_done; r.crstb = t->c_rstb;
	r.cridx = t->c_ridx; r.cnxtv = t->c_nxt_v; r.cadr = t->c_adr; r.cdat = t->c_dat;
	r.csel = t->c_sel; r.crdat = t->c_rdat;
	r.cstb = t->cpu_stb; r.cack = t->cpu_ack; r.cwe_cpu = t->cpu_we;
	r.cadr_cpu = t->cpu_adr; r.crdat_cpu = t->cpu_rdat;
	r.sreq = t->sg_req_i; r.swr = t->sg_wr_i; r.sack = t->sg_ack_o;
	r.saddr = t->sg_addr_i << 2; r.sbe = t->sg_be_i; r.swd = t->sg_wdata_i; r.srd = t->sg_rdata_o;
	r.vreq = t->vd_req_i; r.vack = t->vd_ack_o; r.vaddr = t->vd_addr_i << 2;
	r.vburst = t->vd_burst_i; r.vrd = t->vd_rdata_o;
}

static void dump_trace() {
	static const char *gn[4] = {"CPU", "SG ", "VD ", "?? "};
	printf("\n  cycle    g   | m_stb we adr      pre    wdat     sel ack rdat     | st ixq dw wbv | "
	       "fstb fwd fack fmiss fla    frix | iostb ack | cpu stb we adr      rdat     | "
	       "sg req wr addr     be wdata    ack rdata    | vd req addr     n  ack rdata    | "
	       "sd req we adr      dat      sel done rstb idx rdat     nxtv\n");
	uint64_t from = cyc + 1 > traceN ? cyc + 1 - traceN : 0;
	for (uint64_t c = from; c <= cyc; c++) {
		Tr &r = ring[c % ring.size()];
		if (r.cyc != c) continue;
		printf("  %-8llu %s | %d %d %08x %06x %08x %x %d %08x | %d %03x %d %d | "
		       "%d %d %d %d %06x %03x | %d %d | %d %d %08x %08x | "
		       "%d %d %08x %x %08x %d %08x | %d %08x %3u %d %08x | "
		       "%d %d %08x %08x %x %d %d %d %08x %d\n",
		       (unsigned long long)c, gn[r.g & 3],
		       r.mstb, r.mwe, r.madr, r.mpre, r.mwdat, r.msel, r.mack, r.mrdat,
		       r.cst, r.ixq, r.dw, r.wbv,
		       r.fstb, r.ffwd, r.fack, r.fmiss, r.fla, r.frix, r.iostb, r.ioack,
		       r.cstb, r.cwe_cpu, r.cadr_cpu, r.crdat_cpu,
		       r.sreq, r.swr, r.saddr, r.sbe, r.swd, r.sack, r.srd,
		       r.vreq, r.vaddr, r.vburst, r.vack, r.vrd,
		       r.creq, r.cwe, r.cadr << 2, r.cdat, r.csel, r.cdone, r.crstb, r.cridx, r.crdat, r.cnxtv);
	}
}

static void fail(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
static void fail(const char *fmt, ...) {
	va_list ap; va_start(ap, fmt);
	printf("FAIL at cycle %llu: ", (unsigned long long)cyc);
	vprintf(fmt, ap); va_end(ap); printf("\n");
	dump_trace();
	exit(1);
}

static uint32_t rd32(const std::vector<uint8_t> &m, uint32_t a) {
	a &= ~3u;
	return m[a] | m[a + 1] << 8 | m[a + 2] << 16 | (uint32_t)m[a + 3] << 24;
}
static void wr32(std::vector<uint8_t> &m, uint32_t a, uint32_t d, uint32_t sel) {
	a &= ~3u;
	for (int i = 0; i < 4; i++) if (sel >> i & 1) m[a + i] = d >> (8 * i);
}

// --------------------------------------------------------- address pools
// longword address = {tag[10:0], index[9:0], offset[1:0]}; byte = <<2
static uint32_t hot_idx[6], hot_ram_tag[6];
static int hotp = 60;                  // % of references to hot lines
static uint32_t line_of(uint32_t tag, uint32_t idx) { return tag << 14 | idx << 4; }

static uint32_t pick_ram() {           // byte address in RAM, longword aligned
	if (pct(hotp))
		return line_of(hot_ram_tag[rn(6)], hot_idx[rn(6)]) | rn(4) << 2;
	return rn(RAM_END) & ~3u;
}
static uint32_t pick_win_off() {       // byte offset in the 256 KB window
	if (pct(hotp))
		return (line_of(rn(WIN_SZ >> 14), hot_idx[rn(6)]) | rn(4) << 2) & (WIN_SZ - 1);
	return rn(WIN_SZ) & ~3u;
}

// --------------------------------------------------------------- stats
static uint64_t n_cpu_fast, n_cpu_chain, n_cpu_win, n_cpu_rom, n_sg, n_sg_nx, n_vd, n_sd_rd,
                n_sd_wr, n_sd_chain, n_ackclash;

// ------------------------------------------------------------------ CPU
struct Cpu {
	int st = 0;            // 0 gap, 1 pre, 2 busy
	int cnt = 0;
	bool we, pmem, con, map;
	int size, kind;        // kind 0 RAM, 1 window, 2 ROM
	uint32_t adr, arr, wdat;
	int xl_late, pf_late;
	uint64_t t0;
	bool stop = false;
	// outputs
	bool o_stb = 0, o_we = 0, o_pmem = 0, o_con = 0, o_map = 0, o_fresh = 1;
	uint32_t o_adr = 0, o_wdat = 0, o_size = 2, o_pf = 0, o_dly = 0;
} cpu;

static uint32_t mask_of(int size, uint32_t off) {
	uint32_t m = size == 0 ? 1 : size == 1 ? 3 : 15;
	return (m << off) & 15;
}

static void cpu_new() {
	int k = rn(100);
	cpu.kind = k < 78 ? 0 : k < 98 ? 1 : 2;
	cpu.pmem = pct(30);
	cpu.map  = pct(50);
	cpu.con  = cpu.kind == 0 && pct(15);
	cpu.we   = cpu.kind != 2 && pct(45);
	uint32_t base;
	if (cpu.kind == 0) { base = pick_ram(); cpu.adr = base; cpu.arr = base; }
	else if (cpu.kind == 1) { base = pick_win_off(); cpu.adr = 0x21000000 + base; cpu.arr = FB_BA + base; }
	else { base = rn(WIN_SZ) & ~3u; cpu.adr = 0x20040000 + base; cpu.arr = ROM_BA + base; }
	if (cpu.pmem) cpu.size = 2;
	else {
		cpu.size = rn(3);
		uint32_t off = cpu.size == 0 ? rn(4) : cpu.size == 1 ? rn(3) : 0;
		cpu.adr |= off;
	}
	cpu.wdat = (uint32_t)rnd();
	cpu.xl_late = pct(20) ? rn(3) + 1 : 0;
	cpu.pf_late = pct(20) ? rn(3) + 1 : 0;
}

static void cpu_drive_ref(bool stb) {
	cpu.o_stb = stb; cpu.o_we = cpu.we; cpu.o_adr = cpu.adr; cpu.o_wdat = cpu.wdat;
	cpu.o_size = cpu.size; cpu.o_pmem = cpu.pmem; cpu.o_con = cpu.con; cpu.o_map = cpu.map;
	cpu.o_fresh = cpu.xl_late == 0;
	uint32_t good = (cpu.adr >> 9) & 31;
	cpu.o_pf = cpu.pf_late ? (good ^ (1 + rn(31))) : good;
	if (cpu.xl_late) cpu.xl_late--;
	if (cpu.pf_late) cpu.pf_late--;
}

static void cpu_step(bool ack, uint32_t rdat) {
	if (cpu.st == 2) {
		if (ack) {
			uint32_t off = cpu.adr & 3;
			uint32_t m = mask_of(cpu.size, off);
			bool fast = !t->d_iostb;       // answered by the fast port
			if (cpu.kind == 0) (fast ? n_cpu_fast : n_cpu_chain)++;
			else if (cpu.kind == 1) n_cpu_win++; else n_cpu_rom++;
			if (cpu.we) {
				wr32(ref, cpu.arr, cpu.wdat << (8 * off), m);
			} else {
				uint32_t exp = rd32(ref, cpu.arr) >> (8 * off);
				uint32_t vm = cpu.size == 0 ? 0xFF : cpu.size == 1 ? 0xFFFF : 0xFFFFFFFF;
				if ((rdat & vm) != (exp & vm))
					fail("CPU %s read %s adr %08x (array %07x) size %d: got %08x expected %08x",
					     fast ? "fast-port" : "chain", cpu.kind == 0 ? "RAM" : cpu.kind == 1 ? "window" : "ROM",
					     cpu.adr, cpu.arr, cpu.size, rdat & vm, exp & vm);
			}
			cpu.st = 0; cpu.cnt = 1 + (pct(50) ? 0 : rn(4));
			cpu.o_stb = 0;
			// between references the address lines wander
			if (pct(50)) { cpu.o_adr = pick_ram(); cpu.o_pf = rn(32); }
			return;
		}
		if (cyc - cpu.t0 > 200000) fail("CPU reference %08x hangs", cpu.adr);
		cpu_drive_ref(true);
		return;
	}
	if (ack) fail("CPU ack without a reference");
	if (cpu.st == 0) {
		if (cpu.cnt > 0) { cpu.cnt--; return; }
		if (cpu.stop) return;
		cpu_new();
		cpu.cnt = pct(50) ? 0 : rn(3);
		cpu.o_dly = pct(50) ? 0 : rn(4);
		cpu.st = 1;
	}
	if (cpu.st == 1) {
		if (cpu.cnt > 0) { cpu.cnt--; cpu_drive_ref(false); return; }
		cpu.st = 2; cpu.t0 = cyc;
		cpu_drive_ref(true);
	}
}

// ------------------------------------------------------------------ SGEC
struct Sg {
	int st = 0, cnt = 0;
	bool wr; uint32_t addr, be, wd; uint64_t t0;
	bool stop = false;
	bool o_req = 0, o_wr = 0; uint32_t o_addr = 0, o_be = 0, o_wd = 0;
} sg;
static int sg_rate = 50, sg_gap = 8;

static void sg_step(bool ack, uint32_t rdat) {
	if (sg.st == 1) {
		if (ack) {
			bool ram = (sg.addr >> 20) < 18;
			if (ram) n_sg++; else n_sg_nx++;
			if (sg.wr) {
				if (ram) wr32(ref, sg.addr, sg.wd, sg.be);
			} else {
				uint32_t exp = ram ? rd32(ref, sg.addr) : 0;
				if (rdat != exp)
					fail("SGEC read %08x: got %08x expected %08x", sg.addr, rdat, exp);
			}
			sg.st = 0; sg.o_req = 0; sg.o_wr = 0;
			sg.cnt = pct(sg_rate) ? 0 : rn(sg_gap);
			return;
		}
		if (cyc - sg.t0 > 200000) fail("SGEC reference %08x hangs", sg.addr);
		return;
	}
	if (ack) fail("SGEC ack without a request");
	if (sg.cnt > 0) { sg.cnt--; return; }
	if (sg.stop) return;
	sg.wr = pct(55);
	if (pct(4)) {
		static const uint32_t nx[] = {FB_BA, ROM_BA, 0x1200000, 0x1C80010, 0x41C80000, 0x02000000};
		sg.addr = (nx[rn(6)] | (rn(64) << 2)) & ~3u;
	} else sg.addr = pick_ram();
	sg.be = pct(70) ? 15 : rn(16);
	sg.wd = (uint32_t)rnd();
	sg.st = 1; sg.t0 = cyc;
	sg.o_req = 1; sg.o_wr = sg.wr; sg.o_addr = sg.addr >> 2; sg.o_be = sg.be;
	sg.o_wd = sg.wd;
}

// ----------------------------------------------------------------- video
struct Vd {
	int st = 0, cnt = 0;
	uint32_t addr, burst, n; uint64_t t0;
	bool stop = false, sweep = false;
	bool o_req = 0; uint32_t o_addr = 0, o_burst = 1;
} vd;
static int vd_rate = 20, vd_gap = 40;
static std::vector<uint32_t> sweep_q;     // final read-back: start addresses

static void vd_step(bool ack, uint32_t rdat) {
	if (vd.st == 1) {
		if (ack) {
			uint32_t a = vd.addr + 4 * vd.n;
			uint32_t exp = rd32(ref, a);
			n_vd++;
			if (rdat != exp)
				fail("video read %07x (burst %07x, word %u of %u): got %08x expected %08x",
				     a, vd.addr, vd.n, vd.burst, rdat, exp);
			if (++vd.n == vd.burst) {
				vd.st = 0; vd.o_req = 0;
				vd.cnt = 1 + (vd.sweep || pct(vd_rate) ? 0 : rn(vd_gap));
			}
			return;
		}
		if (cyc - vd.t0 > 400000) fail("video burst %07x hangs", vd.addr);
		return;
	}
	if (ack) fail("video ack without a request");
	if (vd.cnt > 0) { vd.cnt--; return; }
	if (vd.sweep) {
		if (sweep_q.empty()) return;
		vd.addr = sweep_q.back(); sweep_q.pop_back(); vd.burst = 4;
	} else {
		if (vd.stop) return;
		vd.burst = pct(70) ? 1 + rn(8) : 1 + rn(64);
		if (pct(50)) vd.addr = FB_BA + (pick_win_off() & (WIN_SZ - 1 - 4 * 64));
		else vd.addr = pick_ram() % (RAM_END - 4 * 64);
	}
	vd.n = 0; vd.st = 1; vd.t0 = cyc;
	vd.o_req = 1; vd.o_addr = vd.addr >> 2; vd.o_burst = vd.burst;
}

// ----------------------------------------------------------------- SDRAM
struct Sd {
	int st = 0;            // 0 idle, 1 write latency, 2 read
	int cnt = 0, beat = 0, lat;
	uint32_t adr, dat, sel;
	bool chained = false;
	int beat_gap[4], done_gap;
	int wait = 0;
	bool o_done = 0, o_rstb = 0; uint32_t o_rdat = 0, o_ridx = 0;
} sdm;
static int sd_maxlat = 16, sd_chain = 50;

static void sd_step() {
	sdm.o_done = 0; sdm.o_rstb = 0;
	switch (sdm.st) {
	case 0:
		if (sdm.wait > 0) { sdm.wait--; break; }
		if (!t->c_req) break;
		sdm.adr = t->c_adr; sdm.dat = t->c_dat; sdm.sel = t->c_sel;
		sdm.chained = false;
		if (t->c_we) {
			sdm.st = 1; sdm.cnt = 1 + rn(sd_maxlat);
		} else {
			if (sdm.adr & 3) fail("line fill from unaligned %07x", sdm.adr << 2);
			sdm.st = 2; sdm.cnt = 1 + rn(sd_maxlat); sdm.beat = 0;
			for (int i = 0; i < 4; i++) sdm.beat_gap[i] = pct(70) ? 0 : rn(3);
			sdm.done_gap = pct(60) ? 0 : rn(3);
		}
		break;
	case 1:
		if (--sdm.cnt > 0) break;
		// the cache must still present this write (or, chained, it is
		// the head once the previous one is popped)
		if (!t->c_req || !t->c_we || t->c_adr != sdm.adr || t->c_dat != sdm.dat || t->c_sel != sdm.sel)
			fail("SDRAM write %07x/%08x/%x (%s) no longer at the head: req %d we %d %07x/%08x/%x",
			     sdm.adr << 2, sdm.dat, sdm.sel, sdm.chained ? "chained" : "plain",
			     t->c_req, t->c_we, t->c_adr << 2, t->c_dat, t->c_sel);
		wr32(sd, sdm.adr << 2, sdm.dat, sdm.sel);
		n_sd_wr++;
		if (sdm.chained) n_sd_chain++;
		sdm.o_done = 1;
		if (t->c_nxt_v && pct(sd_chain)) {
			sdm.adr = t->c_nxt_adr; sdm.dat = t->c_nxt_dat; sdm.sel = t->c_nxt_sel;
			sdm.chained = true; sdm.cnt = 2 + rn(3);
		} else {
			sdm.st = 0; sdm.wait = 1 + rn(4);
		}
		break;
	case 2:
		if (sdm.cnt > 0) { sdm.cnt--; break; }
		if (sdm.beat < 4) {
			if (sdm.beat_gap[sdm.beat] > 0) { sdm.beat_gap[sdm.beat]--; break; }
			sdm.o_rstb = 1; sdm.o_ridx = sdm.beat;
			sdm.o_rdat = rd32(sd, (sdm.adr << 2) + 4 * sdm.beat);
			sdm.beat++;
			if (sdm.beat < 4 || sdm.done_gap > 0) break;
		} else if (sdm.done_gap > 0 && --sdm.done_gap > 0) break;
		if (!t->c_req || t->c_we || t->c_adr != sdm.adr)
			fail("line fill %07x: request changed (req %d we %d adr %07x)", sdm.adr << 2,
			     t->c_req, t->c_we, t->c_adr << 2);
		n_sd_rd++;
		sdm.o_done = 1; sdm.st = 0; sdm.wait = 1 + rn(4);
		break;
	}
}

// ------------------------------------------------------------------ main
static void apply() {
	t->cpu_stb = cpu.o_stb; t->cpu_we = cpu.o_we; t->cpu_adr = cpu.o_adr; t->cpu_wdat = cpu.o_wdat;
	t->cpu_size = cpu.o_size; t->cpu_pmem = cpu.o_pmem; t->cpu_con = cpu.o_con; t->mapen = cpu.o_map;
	t->xl_fresh = cpu.o_fresh; t->xl_pfnlo = cpu.o_pf; t->chain_dly = cpu.o_dly;
	t->sg_req_i = sg.o_req; t->sg_wr_i = sg.o_wr; t->sg_addr_i = sg.o_addr; t->sg_be_i = sg.o_be;
	t->sg_wdata_i = sg.o_wd;
	t->vd_req_i = vd.o_req; t->vd_addr_i = vd.o_addr; t->vd_burst_i = vd.o_burst;
	t->c_done = sdm.o_done; t->c_rstb = sdm.o_rstb; t->c_rdat = sdm.o_rdat; t->c_ridx = sdm.o_ridx;
}

static void tick() {
	t->clk = 1; t->eval();
	apply();
	t->clk = 0; t->eval();
	cyc++;
	record();
	bool ca = t->cpu_ack, sa = t->sg_ack_o, va = t->vd_ack_o;
	// two memory references taking effect in one clock would make the
	// order ambiguous; the SGEC's answer outside RAM does not count
	bool sa_mem = sa && ((sg.addr >> 20) < 18);
	if ((ca + sa_mem + va) > 1) n_ackclash++;
	cpu_step(ca, t->cpu_rdat);
	sg_step(sa, t->sg_rdata_o);
	vd_step(va, t->vd_rdata_o);
	sd_step();
}

static void epoch() {
	hotp     = rn(100);
	sg_rate  = rn(100);
	vd_rate  = rn(100);
	static const int vg[] = {2, 40, 400, 4000};
	vd_gap   = vg[rn(4)];
	vd_rate  = vd_gap > 40 ? 0 : vd_rate;
	static const int sgg[] = {2, 8, 50};
	sg_gap   = sgg[rn(3)];
	sd_maxlat = 1 + rn(24);
	sd_chain = rn(100);
	if (pct(10)) {          // everything on one or two lines
		hot_idx[0] = hot_idx[1]; hotp = 95;
	}
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	uint64_t seed = 1, cycles = 2000000; int dis = 0;
	for (int i = 1; i < argc; i++) {
		if (!strncmp(argv[i], "seed=", 5)) seed = strtoull(argv[i] + 5, 0, 0);
		else if (!strncmp(argv[i], "cycles=", 7)) cycles = strtoull(argv[i] + 7, 0, 0);
		else if (!strncmp(argv[i], "dis=", 4)) dis = atoi(argv[i] + 4);
		else if (!strncmp(argv[i], "trace=", 6)) traceN = atoi(argv[i] + 6);
	}
	if (traceN > ring.size()) traceN = ring.size();
	rs = seed * 0x9E3779B97F4A7C15ull + 1;
	for (uint32_t i = 0; i < MEMSZ; i += 8) {
		uint64_t v = rnd();
		memcpy(&sd[i], &v, 8);
	}
	ref = sd;
	for (int i = 0; i < 6; i++) { hot_idx[i] = rn(1024); hot_ram_tag[i] = rn(RAM_END >> 14); }
	hot_idx[0] = 0;                    // the frame buffer's first line
	hot_ram_tag[0] = (RAM_END >> 14) - 1;   // the ROM's work area

	t = new Vtb_cd;
	t->dis = dis;
	t->rst = 1; t->clk = 0; t->eval();
	for (int i = 0; i < 8; i++) { t->clk = 1; t->eval(); t->clk = 0; t->eval(); }
	t->rst = 0;
	for (int i = 0; i < 1100; i++) { t->clk = 1; t->eval(); t->clk = 0; t->eval(); }

	for (uint64_t c = 0; c < cycles; c++) {
		if (c % 5000 == 0) epoch();
		tick();
	}
	// stop the traffic, drain, then read every hot line back
	cpu.stop = sg.stop = vd.stop = true;
	for (int i = 0; i < 100000 && (cpu.st || sg.st || vd.st); i++) tick();
	for (int h = 0; h < 6; h++)
		for (int i = 0; i < 6; i++) {
			sweep_q.push_back(line_of(hot_ram_tag[h], hot_idx[i]));
			for (uint32_t w = 0; w < WIN_SZ >> 14; w++)
				sweep_q.push_back(FB_BA + line_of(w, hot_idx[i]));
		}
	vd.stop = false; vd.sweep = true;
	for (int i = 0; i < 2000000 && (!sweep_q.empty() || vd.st); i++) tick();
	if (!sweep_q.empty() || vd.st) fail("final read-back did not finish");
	for (int i = 0; i < 2000 && (t->c_req || sdm.st); i++) tick();
	for (int i = 0; i < 100; i++) tick();
	if (t->c_req || sdm.st) fail("write buffer did not drain");
	for (uint32_t a = 0; a < MEMSZ; a += 4)
		if (rd32(sd, a) != rd32(ref, a))
			fail("SDRAM image differs at %07x: %08x, reference %08x", a, rd32(sd, a), rd32(ref, a));

	printf("PASS seed %llu, %llu cycles: CPU fast %llu chain %llu window %llu ROM %llu, "
	       "SGEC %llu (+%llu outside RAM), video %llu; SDRAM fills %llu writes %llu (chained %llu); "
	       "same-clock answers %llu\n",
	       (unsigned long long)seed, (unsigned long long)cyc,
	       (unsigned long long)n_cpu_fast, (unsigned long long)n_cpu_chain,
	       (unsigned long long)n_cpu_win, (unsigned long long)n_cpu_rom,
	       (unsigned long long)n_sg, (unsigned long long)n_sg_nx, (unsigned long long)n_vd,
	       (unsigned long long)n_sd_rd, (unsigned long long)n_sd_wr, (unsigned long long)n_sd_chain,
	       (unsigned long long)n_ackclash);
	delete t;
	return 0;
}
