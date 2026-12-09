// tb_trace.cpp - vxt_trace unit test: events in, the window read back
// against a model (16 entries, AW=4).
#include <cstdio>
#include <cstdint>
#include <vector>
#include "Vvxt_trace.h"
#include "verilated.h"

static Vvxt_trace *t;
static int fails;

static void tick() { t->clk = 1; t->eval(); t->clk = 0; t->eval(); }

static uint32_t rd(uint32_t off) {
	t->sel = 1; t->wr = 0; t->addr = off >> 2; t->be = 0xF;
	int n = 0;
	for (;;) {
		t->eval();
		if (t->ack) break;
		tick();
		if (++n > 4) { printf("no ack\n"); fails++; break; }
	}
	uint32_t d = t->rdata;
	tick();
	t->sel = 0; tick();
	return d;
}

static void wrw(uint32_t off, uint32_t d) {
	t->sel = 1; t->wr = 1; t->addr = off >> 2; t->be = 0xF; t->wdata = d;
	t->eval();
	while (!t->ack) { tick(); t->eval(); }
	tick();
	t->sel = 0; t->wr = 0; tick();
}

struct Ent { uint32_t pc, psl, tag, n; };
static std::vector<Ent> model;
static uint32_t cnt;

static void check(const char *e, uint32_t got, uint32_t want) {
	if (got != want) { printf("FAIL %s: %08x, want %08x\n", e, got, want); fails++; }
}

static void insn(uint32_t pc, uint32_t psl, uint32_t op, bool rec) {
	t->oldpc = pc; t->oldpsl = psl; t->op = op; t->istart = 1; tick();
	t->istart = 0; tick();
	if (rec) model.push_back({pc, psl, 0x10000000u | op, cnt});
	cnt++;
}

static void verify(const char *what) {
	size_t held = model.size() > 16 ? 16 : model.size();
	check(what, rd(0xC), held);
	check(what, rd(0x8), cnt);
	for (size_t i = 0; i < 17; i++) {
		const Ent *m = i < held ? &model[model.size() - held + i] : nullptr;
		uint32_t b = 0x10 + 16 * i;
		check(what, rd(b), m ? m->pc : 0);
		check(what, rd(b + 4), m ? m->psl : 0);
		check(what, rd(b + 8), m ? m->tag : 0);
		check(what, rd(b + 12), m ? m->n : 0);
	}
}

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	t = new Vvxt_trace;
	t->en = 1; t->halt = 1; t->haltcode = 3;
	for (int i = 0; i < 4; i++) tick();
	t->halt = 0; tick();
	check("csr", rd(0), 0x54040100);

	// a few instructions, then wrap the ring
	for (int i = 0; i < 5; i++) insn(0x20040000 + 3 * i, 0x041F0000, i, true);
	verify("5 entries");
	for (int i = 0; i < 30; i++) insn(0x1000 + i, 0x03C00000 | i, 0x1FD, true);
	verify("wrapped");
	check("csr", rd(0), 0x54040102);

	// SCB base, then an interrupt's vector read (first physical read with
	// the exception microcode running), a second read not logged
	t->ipr_we = 1; t->ipr_adr = 0x11; t->ipr_dat = 0x00010000; tick(); t->ipr_we = 0;
	t->pc = 0x2222; t->psl = 0x00140000; t->intr = 1; tick();
	t->cpu_stb = 1; t->cpu_pmem = 1; t->cpu_adr = 0x000100F8; tick(); tick();
	t->cpu_stb = 0; tick();
	t->cpu_stb = 1; t->cpu_adr = 0x00010004; tick(); t->cpu_stb = 0; t->intr = 0; tick();
	model.push_back({0x2222, 0x00140000, 0x200000F8, cnt});
	// a machine check: logged, does not freeze by default
	t->intr = 1; t->pc = 0x3333; tick();
	t->cpu_stb = 1; t->cpu_adr = 0x00010004; tick(); t->cpu_stb = 0; t->intr = 0; tick();
	model.push_back({0x3333, 0x00140000, 0x40000004, cnt});
	verify("exceptions");
	check("csr", rd(0) & 1, 0);

	// a halt (code 6) freezes; later instructions only count
	t->pc = 0x4444; t->psl = 0x041F0000; t->haltcode = 6; t->halt = 1; tick();
	t->halt = 0; tick(); tick();
	model.push_back({0x4444, 0x041F0000, 0x30000006, cnt});
	insn(0x5555, 0, 1, false);
	verify("frozen");
	check("csr", rd(0), 0x54040103);

	// re-arm with machine-check freeze, empty the ring
	wrw(0, 0x304);
	model.clear(); cnt = 0;
	check("csr", rd(0), 0x54040300);
	insn(0x6000, 0, 2, true);
	t->intr = 1; t->pc = 0x6001; tick();
	t->cpu_stb = 1; t->cpu_adr = 0x00010004; tick(); t->cpu_stb = 0; t->intr = 0; tick();
	model.push_back({0x6001, 0x041F0000, 0x40000004, cnt});
	insn(0x6002, 0, 3, false);
	verify("mcheck freeze");
	check("csr", rd(0) & 1, 1);

	// off: reads zero, nothing recorded
	t->en = 0;
	check("off", rd(0), 0);
	check("off", rd(0x10), 0);

	printf("%s\n", fails ? "FAIL" : "PASS");
	delete t;
	return fails ? 1 : 0;
}
