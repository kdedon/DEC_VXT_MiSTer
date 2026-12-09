// unit_tb.cpp - unit test for vax_kbd.
//   unit kbd <events.txt> es  feed "code pressed ext" lines, print bytes (hex)
#include <cstdio>
#include <cstring>
#include "Vunit_top.h"
#include "verilated.h"

static Vunit_top *t;
static void tick() { t->clk = 1; t->eval(); t->clk = 0; t->eval(); }
static void run(int n) { while (n--) tick(); }

int main(int argc, char **argv) {
	Verilated::commandArgs(argc, argv);
	t = new Vunit_top;
	t->rst = 1; t->ps2_key = 0; t->kbd_es = argc > 3 && !strcmp(argv[3], "es");
	run(10);
	t->rst = 0;
	run(3000);

	{
		FILE *f = fopen(argv[2], "r");
		int code, pr, ext, tog = 0;
		while (fscanf(f, "%x %d %d", &code, &pr, &ext) == 3) {
			tog ^= 1;
			t->ps2_key = (tog << 10) | (pr << 9) | (ext << 8) | code;
			for (int i = 0; i < 20; i++) {
				tick();
				if (t->kbd_valid) printf("%02X ", t->kbd_data);
			}
		}
		printf("\n");
	}
	delete t;
	return 0;
}
