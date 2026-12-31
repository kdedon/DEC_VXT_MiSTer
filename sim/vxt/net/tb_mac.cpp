// net_mac with a stand-in for Main: it gives its address some time after ours is not given.
#include "Vnet_mac.h"
#include <cstdio>
#include <cstdint>
static Vnet_mac d; static int bad = 0, n = 0;
static const uint64_t MAIN = 0x024D11223344ull, OURS = 0x08002B000000ull;
static int late;            // Main's delay in clocks; -1: never
static int since = 0;
static void tick() {
	// as Main does: our address once we give one, else its own after a while
	if (!d.iface) { since = 0; d.main_mac_ok = 0; }
	else if (d.ok) { since = 0; d.main_mac_ok = 1; d.main_mac = d.mac; }
	else if (late >= 0 && ++since > late) { d.main_mac_ok = 1; d.main_mac = MAIN; }
	else if (since == 1) d.main_mac_ok = 0;
	d.clk = 0; d.eval(); d.clk = 1; d.eval();
}
static void run(int c) { while (c--) tick(); }
static void ck(const char *what, bool ok, uint64_t mac) {
	n++; if (d.ok != ok || d.mac != mac) { bad++; printf("FAIL %s: ok %d mac %012llx\n", what, d.ok, (unsigned long long)d.mac); }
}
static void power(int iface, int l) { late = l; since = 0; d.main_mac_ok = 0; d.main_mac = 0; d.iface = iface; d.run = 0; d.hold = 0; d.rst = 1; run(3); d.rst = 0; d.run = 1; }
static void reset(int c) { d.hold = 1; d.run = 0; run(c); d.hold = 0; d.run = 1; }
int main() {
	const uint64_t GOT = OURS | (MAIN & 0xffffff);
	power(1, 50); run(20); ck("the CPU waits", false, OURS); run(100); ck("eth0 from the start", true, GOT);
	reset(20); ck("Reset keeps it", true, GOT); d.iface = 0; reset(20); run(10); ck("Off keeps it", true, GOT);
	power(0, 50); run(10); ck("Off from the start", true, OURS); reset(20); run(10); ck("Reset with Off", true, OURS);
	d.iface = 1; run(300); ck("turned on, no Reset", true, OURS);
	reset(20); ck("Reset: the CPU waits again", false, OURS); run(200); ck("and gets the address", true, GOT);
	power(0, 5); run(10); d.iface = 1; run(20); reset(500); run(10); ck("a long Reset", true, GOT);
	power(1, -1); run(200); ck("before 3 s", false, OURS); run(200); ck("Main never answers", true, OURS);
	reset(20); run(400); ck("nor after a Reset", true, OURS); late = 5; reset(20); run(50); ck("late Main, Reset", true, GOT);
	printf("mac: %d checks, %d wrong, %s\n", n, bad, bad || n != 14 ? "FAIL" : "PASS");
	return bad || n != 14;
}
