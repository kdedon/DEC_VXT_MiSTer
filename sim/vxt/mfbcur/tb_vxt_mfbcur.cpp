// Mono cursor: the ROM's cursor register sequence (pattern loaded, cursor
// off), then the VXT kernel's (V2.1 cursor load and move, VXT branch) at
// several positions, for monitor IDs 3 (1024x768), 1 (1280x1024, also with
// the NVR centring), 7 (1024x864) and 5 (1024x867), each with configuration <3> = 0 and 1
// and the kernel's cursor bias for that case (K:3AC20); each frame is
// rendered from a 1 bpp memory model and compared pixel by pixel with the
// DC503 rule (video & ~B) ^ A.
#include "Vtb_vxt_mfbcur.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>

static Vtb_vxt_mfbcur *t;
static uint64_t now;
static const uint64_t CLK_HALF = 10000, PIX_HALF = 6723;
static uint64_t next_clk, next_pix;
static int fails;
#define CHECK(c, ...) do { if (!(c)) { fails++; printf("FAIL: " __VA_ARGS__); printf("\n"); } } while (0)

// timing registers (register n in nibble n) and the kernel cursor bias
static const struct Cfg {
    const char *name; int id, b3, w, h, bx, by; uint8_t tim[21];
} cfgs[] = {
    {"ID 3 <3>=0", 3, 0, 1024, 768, 243, 29,
     {0xB,1,3, 0xA,1,3, 4, 0xA,1, 0xB,4, 0xF,4, 0xD,4, 6,0, 0xD,0, 3, 0}},
    {"ID 3 <3>=1", 3, 1, 1024, 768, 276, 29,
     {0xB,1,3, 0xA,1,3, 4, 0xA,1, 0xB,4, 0xF,4, 0xD,4, 6,0, 0xD,0, 3, 0}},
    {"ID 1 <3>=0", 1, 0, 1280, 1024, 372, 37,
     {5,2,4, 2,2,4, 1, 2,2, 4,6, 8,6, 5,6, 8,0, 5,1, 3, 1}},
    {"ID 1 <3>=0 centred +1", 1, 0, 1280, 1024, 372 + 16, 37,
     {5,2,4, 2,2,4, 1, 2,2, 4,6, 8,6, 6,6, 8,0, 6,1, 3, 1}},
    {"ID 1 <3>=1", 1, 1, 1280, 1024, 204, 37,
     {5,2,4, 2,2,4, 1, 2,2, 4,6, 8,6, 6,6, 8,0, 6,1, 3, 1}},
    {"ID 7 <3>=0", 7, 0, 1024, 864, 0, 0,
     {0xE,7,3, 0xD,7,3, 1, 0xD,1, 9,4, 0xC,4, 0xB,4, 4,0, 0xB,0, 3, 0}},
    {"ID 7 <3>=1", 7, 1, 1024, 864, 92, 30,
     {0xE,7,3, 0xD,7,3, 1, 0xD,1, 9,4, 0xC,4, 0xB,4, 4,0, 0xB,0, 3, 0}},
    {"ID 5 <3>=0", 5, 0, 1024, 867, 0, 0,
     {7,8,3, 4,8,3, 1, 1,2, 0,0, 0xF,4, 0xE,4, 6,0, 0xE,0, 3, 0}},
    {"ID 5 <3>=1", 5, 1, 1024, 867, 112, 33,
     {7,8,3, 4,8,3, 1, 1,2, 0,0, 0xF,4, 0xE,4, 6,0, 0xE,0, 3, 0}},
};
static int W, H;

// kernel default cursor (K:3F804): 16 rows of mask, then 16 rows of image
static const uint16_t kcur[32] = {
    0x0007, 0x001F, 0x007F, 0x01FE, 0x07FE, 0x1FFC, 0x7FFC, 0xFFF8,
    0x3FF8, 0x1FF0, 0x1FF0, 0x3FE0, 0x7FE0, 0xF9C0, 0xF0C0, 0x6080,
    0x0000, 0x0006, 0x001E, 0x007C, 0x01FC, 0x07F8, 0x1FF8, 0x07F0,
    0x03F0, 0x07E0, 0x0EE0, 0x1C40, 0x3840, 0x7000, 0x2000, 0x0000};

static int fb_bit(int x, int y) { return ((x >> 3) + (y >> 3)) & 1; }
static uint32_t mem_word(uint32_t la) {       // longword address
    uint32_t lw = W / 32, o = W > 1024 ? 64 : 32;
    uint32_t line = (la - 0x40000) / o, w = (la - 0x40000) % o, v = 0;
    if (w >= lw) return 0;
    for (int i = 0; i < 32; i++)
        if (line < (uint32_t)H && fb_bit(w * 32 + i, line)) v |= 1u << i;
    return v;
}

static struct { bool busy; uint32_t addr; int n, cnt, delay; } dma;
static void dma_model() {
    t->dma_ack = 0;
    if (!dma.busy && t->dma_req) {
        dma.busy = true; dma.addr = t->dma_addr; dma.n = t->dma_burst;
        dma.cnt = 0; dma.delay = 2 + rand() % 5;
        return;
    }
    if (!dma.busy) return;
    if (dma.delay > 0) { dma.delay--; return; }
    t->dma_ack = 1;
    t->dma_rdata = mem_word(dma.addr + dma.cnt);
    if (++dma.cnt == dma.n) dma.busy = false;
}

static std::vector<uint8_t> frame;
static int vs_edges, cap_x, cap_y, cap_at = -1;
static bool vs_prev, de_prev, captured;
static void pix_capture() {
    if (t->vs && !vs_prev) { vs_edges++; cap_y = 0; cap_x = 0; }
    vs_prev = t->vs;
    if (vs_edges == cap_at && !captured) {
        if (t->de) {
            if (cap_x < W && cap_y < H) frame[cap_y * W + cap_x] = t->pix;
            cap_x++;
        } else if (de_prev) {
            cap_x = 0;
            if (++cap_y == H) captured = true;
        }
    }
    de_prev = t->de;
}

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
static void clk_cycle() { do step(); while (!(t->clk && now == next_clk - CLK_HALF)); }

static void wr(unsigned off, uint32_t v, unsigned be = 0xF) {
    t->sel = 1; t->wr = 1; t->addr = off >> 2; t->be = be; t->wdata = v;
    int n = 0;
    do { clk_cycle(); n++; } while (!t->ack && n < 10);
    CHECK(t->ack, "no ack at %03X", off);
    t->sel = 0; t->wr = 0;
    clk_cycle();
}

static void capture_next() {
    cap_at = vs_edges + 2;                   // one whole frame after the writes
    captured = false;
    while (!captured) step();
}

static void dump(const char *base, int n) {
    char fn[512];
    snprintf(fn, sizeof fn, "%s_%d.pbm", base, n);
    FILE *f = fopen(fn, "wb");
    if (!f) return;
    fprintf(f, "P1\n%d %d\n", W, H);
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) fputc(frame[y * W + x] ? '0' : '1', f);
        fputc('\n', f);
    }
    fclose(f);
}

// expected: cursor at screen (cx, cy), planes B = first 16 words, A = last 16
static int check_frame(bool on, int cx, int cy, const uint16_t *img) {
    int bad = 0, curpix = 0;
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            int v = fb_bit(x, y), c = x - cx, r = y - cy;
            if (on && c >= 0 && c < 16 && r >= 0 && r < 16) {
                int b = (img[r] >> c) & 1, a = (img[16 + r] >> c) & 1;
                v = (v & !b) ^ a;
                curpix++;
            }
            if ((frame[y * W + x] != 0) != (v != 0)) {
                if (bad < 5) printf("  pixel (%d,%d) = %02X, want %d\n", x, y, frame[y * W + x], v);
                bad++;
            }
        }
    return bad;
}

static int n;

static void run_cfg(const char *base, const Cfg &c) {
    W = c.w; H = c.h;
    frame.assign(W * H, 0);
    for (int i = 0; i < 3; i++) t->tim[i] = 0;
    for (int i = 0; i < 21; i++) t->tim[i / 8] |= (uint32_t)c.tim[i] << (i % 8 * 4);
    t->mon_id = c.id;
    t->cur_b3 = c.b3;
    t->reset = 1;
    for (int i = 0; i < 20; i++) clk_cycle();
    t->reset = 0;
    for (int i = 0; i < 20; i++) clk_cycle();
    printf("%s (%dx%d, bias %d,%d)\n", c.name, W, H, c.bx, c.by);

    // ROM (R:1F7BC ff.): command 9000, 32 words AAAA, command 8000, X/Y
    wr(0x080, 0x9000);
    for (int i = 0; i < 32; i++) wr(0x0BC, 0xAAAA);
    wr(0x080, 0x8000);
    wr(0x084, 300); wr(0x088, 200);
    capture_next(); dump(base, n++);
    int bad = check_frame(false, 0, 0, kcur);
    CHECK(bad == 0, "%s ROM sequence: %d pixels differ (cursor must be off)", c.name, bad);

    // kernel (K:3B084): command C505+1000, 16 words mask, 16 words
    // mask & image, command C505; then K:3B0F4: X, Y plus the bias
    uint16_t img[32];
    for (int i = 0; i < 16; i++) { img[i] = kcur[i]; img[16 + i] = kcur[i] & kcur[16 + i]; }
    wr(0x080, 0xD505, 0x3);
    for (int i = 0; i < 32; i++) wr(0x0BC, img[i], 0x3);
    wr(0x080, 0xC505, 0x3);
    const int pos[][2] = {{100, 50}, {0, 0}, {-5, -7}, {W - 9, H - 8}, {W / 2 + 5, H / 2 - 1}};
    for (auto &p : pos) {
        if (p[0] + c.bx < 0 || p[1] + c.by < 0) continue;   // register is unsigned
        wr(0x084, p[0] + c.bx, 0x3);
        wr(0x088, p[1] + c.by, 0x3);
        capture_next(); dump(base, n++);
        bad = check_frame(true, p[0], p[1], img);
        CHECK(bad == 0, "%s cursor at (%d,%d): %d pixels differ", c.name, p[0], p[1], bad);
        printf("  cursor at (%d,%d): %s\n", p[0], p[1], bad ? "differs" : "ok");
    }

    // screen blank on the VS3100 path: C50C (force B, enable B, A off)
    wr(0x080, 0xC50C, 0x3);
    capture_next(); dump(base, n++);
    {
        uint16_t blk[32];
        for (int i = 0; i < 16; i++) { blk[i] = 0xFFFF; blk[16 + i] = 0; }
        bad = check_frame(true, pos[4][0], pos[4][1], blk);
        CHECK(bad == 0, "%s force B: %d pixels differ", c.name, bad);
    }
    // load bit hides the cursor
    wr(0x080, 0xD505, 0x3);
    capture_next(); dump(base, n++);
    bad = check_frame(false, 0, 0, kcur);
    CHECK(bad == 0, "%s load bit: %d pixels differ", c.name, bad);
}

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    const char *base = argc > 1 ? argv[1] : "cur";
    t = new Vtb_vxt_mfbcur;
    next_clk = CLK_HALF; next_pix = PIX_HALF;
    for (auto &c : cfgs) run_cfg(base, c);
    printf("%s (%d frames)\n", fails ? "FAILED" : "PASSED", n);
    delete t;
    return fails ? 1 : 0;
}
