// Bt459 register sequence (as lcspx.c and the SPX ROM drive it), then one
// rendered frame per display variant from a memory model, dumped as PPM and
// compared pixel by pixel; raster totals are measured from hs/vs.
#include "Vtb_vxt_display.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>

static Vtb_vxt_display *t;
static uint64_t now;                 // ps
static const uint64_t CLK_HALF = 10000;   // 50 MHz
static uint64_t PIX_HALF;
static uint64_t next_clk, next_pix;
static int fails;

#define CHECK(c, ...) do { if (!(c)) { fails++; printf("FAIL: " __VA_ARGS__); printf("\n"); } } while (0)

// ---- framebuffer memory model ------------------------------------------
static const uint32_t FB_BASE = 0x00100000;   // byte address of fb_base
static int W, H;
static uint8_t fb_pat(int x, int y) { return (uint8_t)((x >> 3) + (y >> 3) * 7); }
static uint32_t mem_word(uint32_t baddr) {
    uint32_t v = 0;
    for (int i = 0; i < 4; i++) {
        uint32_t o = baddr + i - FB_BASE;
        uint8_t bt = 0xEE;
        if (o < (uint32_t)(W * H)) bt = fb_pat(o % W, o / W);
        v |= (uint32_t)bt << (8 * i);
    }
    return v;
}

struct Case {
    int variant, rb, w, h, htot, vtot; uint64_t pix_half; bool planes2, grey;
    const char *name;
};
static const Case cases[] = {
    {0, 0, 1280, 1024, 1696, 1063, 3822, false, false, "AA colour 1280x1024 72Hz 130.8MHz"},
    {0, 1, 1280, 1024, 1360, 1063, 5263, false, false, "AA colour 1280x1024 66Hz short line 95MHz"},
    {1, 0, 1280, 1024, 1696, 1063, 3822, false, true,  "AA grey 1280x1024"},
    {2, 0, 1024,  768, 1296,  797, 6723, false, false, "AB colour 1024x768 72Hz 74.4MHz"},
    {3, 0, 1280, 1024, 1696, 1063, 3822, true,  true,  "AC mono 2-plane 1280x1024"},
    {4, 0, 1024,  864, 1248,  896, 7452, true,  true,  "AD mono 2-plane 1024x864 60Hz 67.1MHz"},
    {5, 0, 1024,  768, 1296,  797, 6723, true,  true,  "VX225 mono 2-plane 1024x768"},
};

struct Dma {
    bool busy = false;
    uint32_t addr = 0; int n = 0, cnt = 0, delay = 0;
    long bursts = 0, words = 0;
} dma;

// Called after each clk posedge: drive dma_ack/rdata for the next edge.
static void dma_model() {
    t->dma_ack = 0;
    if (dma.busy) {
        CHECK(t->dma_req && t->dma_addr == dma.addr && t->dma_burst == dma.n,
              "dma request changed mid-burst");
    } else if (t->dma_req) {
        dma.busy = true; dma.addr = t->dma_addr; dma.n = t->dma_burst;
        dma.cnt = 0; dma.delay = 2 + rand() % 7; dma.bursts++;
        CHECK(dma.n > 0 && (dma.addr & 1) == 0, "bad burst %d at %x", dma.n, dma.addr);
        return;
    }
    if (!dma.busy) return;
    if (dma.delay > 0) { dma.delay--; return; }
    if (rand() % 10 == 0) return;                 // occasional wait cycle
    t->dma_ack = 1;
    // colour: two longwords per ack
    uint32_t b = (dma.addr + 2 * dma.cnt) * 4;
    t->dma_rdata = (uint64_t)mem_word(b + 4) << 32 | mem_word(b);
    dma.cnt++; dma.words += 2;
    if (dma.cnt == dma.n) dma.busy = false;
}

// ---- frame capture -------------------------------------------------------
static std::vector<uint8_t> frame;
static int vs_edges, cap_x, cap_y, cap_frame = 2;
static bool vs_prev, de_prev, captured, hs_prev;
static long pclk_n, last_hs, h_meas, lines_n, v_meas;

static void pix_capture() {
    pclk_n++;
    if (t->hs_o && !hs_prev) {
        if (last_hs) h_meas = pclk_n - last_hs;
        last_hs = pclk_n; lines_n++;
    }
    hs_prev = t->hs_o;
    if (t->vs_o && !vs_prev) {
        if (vs_edges > 0) v_meas = lines_n;
        lines_n = 0; vs_edges++; cap_y = 0;
    }
    vs_prev = t->vs_o;
    if (vs_edges == cap_frame - 1 && !captured) {
        if (t->de_o) {
            if (cap_x < W && cap_y < H) {
                uint8_t *p = &frame[(cap_y * W + cap_x) * 3];
                p[0] = t->r; p[1] = t->g; p[2] = t->b;
            }
            cap_x++;
        } else if (de_prev) {
            CHECK(cap_x == W, "line %d had %d pixels", cap_y, cap_x);
            cap_x = 0; cap_y++;
            if (cap_y == H) captured = true;
        }
    }
    de_prev = t->de_o;
}

// ---- clocking ------------------------------------------------------------
static void step() {
    if (next_clk <= next_pix) {
        now = next_clk; next_clk += CLK_HALF;
        t->clk = !t->clk; t->eval();
        if (t->clk) dma_model();
    } else {
        now = next_pix; next_pix += PIX_HALF;
        t->clk_pix = !t->clk_pix; t->eval();
        if (t->clk_pix) pix_capture();
    }
    t->eval();
}

static void clk_cycle() {             // run to just after the next clk posedge
    do step(); while (!(t->clk && now == next_clk - CLK_HALF));
}

// ---- Bt459 bus access ----------------------------------------------------
enum { ADDR_LO = 0, ADDR_HI = 1, IREG = 2, CMAP = 3 };

static uint32_t bus(int port, bool wr, uint8_t data) {
    t->sel = 1; t->wr = wr; t->addr = (port * 0x4000) >> 2;
    t->be = 1; t->wdata = wr ? data : 0;
    int n = 0;
    do { clk_cycle(); n++; } while (!t->ack && n < 20);
    CHECK(t->ack, "no ack");
    uint32_t r = t->rdata;
    t->sel = 0; t->wr = 0;
    clk_cycle();
    return r & 0xFF;
}
static void wraddr(unsigned a) { bus(ADDR_LO, true, a & 0xFF); bus(ADDR_HI, true, (a >> 8) & 0xFF); }
static void setreg(unsigned a, uint8_t v) { wraddr(a); bus(IREG, true, v); }
static uint8_t getreg(unsigned a) { wraddr(a); return bus(IREG, false, 0); }

static uint8_t cmap[256][3];
static const uint8_t ccol[4][3] = {{0,0,0},{255,0,0},{0,255,0},{0,0,255}};
static int cur_code(int r, int c) { return ((r >> 4) + (c >> 4)) & 3; }

static void run_case(const Case &c, const char *outbase) {
    int fails0 = fails;
    W = c.w; H = c.h; PIX_HALF = c.pix_half;
    now = 0; next_clk = CLK_HALF; next_pix = PIX_HALF;
    frame.assign(W * H * 3, 0);
    vs_edges = cap_x = cap_y = 0;
    vs_prev = de_prev = captured = hs_prev = false;
    pclk_n = last_hs = h_meas = lines_n = v_meas = 0;
    dma = Dma();
    t = new Vtb_vxt_display;
    t->variant = c.variant; t->rb = c.rb;
    t->reset = 1;
    for (int i = 0; i < 20; i++) clk_cycle();
    t->reset = 0;
    clk_cycle();

    // SPX ROM-style setup (values from the NetBSD SPX driver).
    setreg(0x0201, 0x48);       // cmd0: 4:1 mux, 8 bpp
    setreg(0x0202, 0x00);
    setreg(0x0203, 0xC0);       // cmd2
    // lcspx_setup_screen: plane mask.
    wraddr(0x0204);
    bus(IREG, true, 0xFF);

    // lcspx_resetcmap / lcspx_loadcmap: address rewritten for every entry.
    for (int i = 0; i < 256; i++) {
        cmap[i][0] = i; cmap[i][1] = 255 - i; cmap[i][2] = (i * 37) & 0xFF;
        wraddr(i);
        for (int c = 0; c < 3; c++) bus(CMAP, true, cmap[i][c]);
    }

    // Cursor colours, cursor RAM (auto-increment), position and enable.
    wraddr(0x0181);
    for (int k = 1; k < 4; k++) for (int c = 0; c < 3; c++) bus(IREG, true, ccol[k][c]);
    wraddr(0x0400);
    for (int r = 0; r < 64; r++)
        for (int cb = 0; cb < 16; cb++) {
            uint8_t v = 0;
            for (int p = 0; p < 4; p++) v |= cur_code(r, cb * 4 + p) << (6 - 2 * p);
            bus(IREG, true, v);
        }
    const int CX = 100, CY = 200;
    setreg(0x0301, (CX + 360) & 0xFF); setreg(0x0302, (CX + 360) >> 8);
    setreg(0x0303, (CY + 37) & 0xFF);  setreg(0x0304, (CY + 37) >> 8);
    setreg(0x0300, 0xC0);       // both cursor planes, no cross-hair, no blink

    // Read-back.
    CHECK(getreg(0x0200) == 0x4A, "ID");
    CHECK(getreg(0x0204) == 0xFF, "pixel read mask");
    CHECK(getreg(0x0201) == 0x48, "cmd0");
    wraddr(0x0204); bus(IREG, false, 0);
    CHECK(bus(ADDR_LO, false, 0) == 0x05 && bus(ADDR_HI, false, 0) == 0x02, "auto-increment");
    wraddr(5);
    uint8_t rr = bus(CMAP, false, 0), rg = bus(CMAP, false, 0), rb = bus(CMAP, false, 0);
    CHECK(rr == cmap[5][0] && rg == cmap[5][1] && rb == cmap[5][2], "palette 5 readback %02x %02x %02x", rr, rg, rb);
    CHECK(bus(ADDR_LO, false, 0) == 6, "palette address increments after blue");
    wraddr(0x0182);
    rr = bus(IREG, false, 0); rg = bus(IREG, false, 0); rb = bus(IREG, false, 0);
    CHECK(rr == 0 && rg == 255 && rb == 0, "cursor colour 2 readback");
    wraddr(0x0400 + 16 * 17 + 1);
    {
        uint8_t v = 0;
        for (int p = 0; p < 4; p++) v |= cur_code(17, 4 + p) << (6 - 2 * p);
        CHECK(bus(IREG, false, 0) == v, "cursor RAM readback");
    }

    // Render until the frame is captured and one full frame has been timed.
    uint64_t limit = 0;
    while ((!captured || v_meas == 0) && limit++ < 40000000ULL) step();
    CHECK(captured, "no frame captured");
    CHECK(!t->fetch_late, "fetch late");
    CHECK(h_meas == c.htot, "h total %ld want %d", h_meas, c.htot);
    CHECK(v_meas == c.vtot, "v total %ld want %d", v_meas, c.vtot);

    char out[512];
    snprintf(out, sizeof out, "%s_%d%s.ppm", outbase, c.variant, c.rb ? "rb" : "");
    FILE *f = fopen(out, "wb");
    if (f) { fprintf(f, "P6\n%d %d\n255\n", W, H); fwrite(frame.data(), 1, frame.size(), f); fclose(f); }

    auto want = [&](int x, int y, uint8_t *e) {
        const uint8_t *s;
        int dx = x - CX, dy = y - CY;
        if (dx >= 0 && dx < 64 && dy >= 0 && dy < 64 && cur_code(dy, dx))
            s = ccol[cur_code(dy, dx)];
        else
            s = cmap[fb_pat(x, y) & (c.planes2 ? 3 : 0xFF)];
        for (int k = 0; k < 3; k++) e[k] = c.grey ? s[1] : s[k];
    };
    auto expect = [&](int x, int y, const char *what) {
        uint8_t e[3];
        want(x, y, e);
        const uint8_t *p = &frame[(y * W + x) * 3];
        CHECK(p[0] == e[0] && p[1] == e[1] && p[2] == e[2],
              "%s (%d,%d) got %02x%02x%02x want %02x%02x%02x", what, x, y,
              p[0], p[1], p[2], e[0], e[1], e[2]);
    };
    expect(0, 0, "top-left");
    expect(W - 1, H - 1, "bottom-right");
    expect(W / 2 + 1, H / 2 + 1, "centre");
    expect(5, 3, "palette");
    expect(CX, CY, "cursor transparent");
    expect(CX + 16, CY, "cursor colour 1");
    expect(CX + 32, CY + 1, "cursor colour 2");
    expect(CX + 63, CY + 63, "cursor corner");
    expect(CX + 48, CY, "cursor colour 3");
    expect(CX + 64, CY, "right of cursor");
    expect(CX - 1, CY + 20, "left of cursor");
    expect(CX + 20, CY + 64, "below cursor");
    // Full compare.
    int bad = 0;
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            uint8_t e[3];
            want(x, y, e);
            const uint8_t *p = &frame[(y * W + x) * 3];
            if (p[0] != e[0] || p[1] != e[1] || p[2] != e[2]) bad++;
        }
    CHECK(bad == 0, "%d pixels differ", bad);

    printf("%-40s h %ld v %ld, bursts %ld words %ld, %s: %s\n", c.name, h_meas,
           v_meas, dma.bursts, dma.words, out, fails == fails0 ? "ok" : "FAIL");
    delete t;
}

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    const char *outbase = argc > 1 ? argv[1] : "frame";
    for (const Case &c : cases) run_case(c, outbase);
    printf(fails ? "FAILED (%d)\n" : "PASS\n", fails);
    return fails ? 1 : 0;
}
