// vxt_spx_engine bench.
//  * ROM vectors: the SPX option ROM's own trapezoid/vector self-test results
//    (rom_vectors.json, from tools/spx_rom_vectors.py), plus its mask,
//    stipple, opaque-stipple, GX and stream checks.
//  * the reference model (spx_ref.c) for register/FIFO/stream/direct-access
//    behaviour and for the fills/copies where it agrees with the ROM: GXcopy,
//    full masks, per-lane-equal FG, pitch 1280, Y increment, XE <= 1280,
//    YE <= 2048, no in-row overlap.  The model adds y*1280+x to DSTPIX and
//    zeroes it when COMMAND bit 10 is set; the bench hands it
//    DSTPIX - (YS*1280+XS) with bit 10 clear so both address the same pixels.
//  * m2_*: a model of the ROM-derived semantics (header of the RTL) for
//    everything the reference model gets wrong: STRIDE, directions, all 16 GX functions,
//    32-bit masks and lanes, stipples, trapezoids, vectors, no clipping,
//    memmove within a row.
#include "Vvxt_spx_engine.h"
#include "verilated.h"
#include "spx_ref.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <vector>
#include "rom_vectors.inc"

static Vvxt_spx_engine *t;
static uint64_t cyc;
static uint8_t *mem;
static const uint32_t CMP = 0x400000;      // compared bytes
static const uint32_t AM = REF_BUFSIZE - 1;

// ---- memory model ----
static int p_busy = 20, lat_min = 4, lat_max = 12, p_gap = 20;
struct Rd { uint32_t a; int n; uint64_t ready; };
static std::deque<Rd> rq;
static bool wb_on; static uint32_t wb_a; static int wb_left;
static int fails;
static int unk_pulses; static uint16_t unk_last;

static uint32_t rnd() { return (uint32_t)random(); }

static void tick() {
    t->fb_busy = (rnd() % 100) < (unsigned)p_busy;
    t->fb_dout_ready = 0;
    if (!rq.empty() && rq.front().ready <= cyc && (rnd() % 100) >= (unsigned)p_gap) {
        Rd &r = rq.front();
        uint64_t d; memcpy(&d, mem + ((size_t)r.a << 3), 8);
        t->fb_dout = d; t->fb_dout_ready = 1;
        r.a++; if (--r.n == 0) rq.pop_front();
    }
    t->clk = 0; t->eval();
    if (!t->fb_busy) {
        if (t->fb_rd) {
            if (wb_on) { printf("FAIL rd during write burst\n"); fails++; }
            rq.push_back({t->fb_addr, t->fb_burstcnt ? t->fb_burstcnt : 1,
                          cyc + lat_min + rnd() % (lat_max - lat_min + 1)});
        }
        if (t->fb_we) {
            if (!wb_on) { wb_on = true; wb_a = t->fb_addr; wb_left = t->fb_burstcnt; }
            uint8_t *p = mem + ((size_t)wb_a << 3);
            for (int i = 0; i < 8; i++)
                if (t->fb_be >> i & 1) p[i] = (uint8_t)(t->fb_din >> (8 * i));
            wb_a++;
            if (--wb_left == 0) wb_on = false;
        }
    }
    if (t->dbg_unk_mpc) { unk_pulses++; unk_last = t->dbg_mpc; }
    t->clk = 1; t->eval();
    cyc++;
}

// ---- bus ----
static uint32_t bus(bool w, uint32_t pa, uint32_t d, int be = 0xF) {
    t->sel = 1; t->wr = w; t->addr = (pa - 0x38000000u) >> 2; t->be = be; t->wdata = d;
    int n = 0;
    do { tick(); if (++n > 2000000) { printf("FAIL bus hang %08x\n", pa); exit(1); } } while (!t->ack);
    uint32_t r = t->rdata;
    t->sel = 0; tick();
    return r;
}

// ---- ROM-semantics model ----
static uint32_t sh[256];           // scanproc registers as written
static uint32_t m2_int;            // its cp_int_status bit 1
static bool ref_mode = true;      // MPC writes go to the reference model (else to m2)
enum { R_MAIN3 = 0x67, R_XS = 0x74, R_YS, R_XE, R_YE, R_DST, R_SRC, R_STRIDE, R_CMD, R_SM, R_DM,
       R_MPC = 0x7F, R_FG = 0x98, R_BG = 0x99, R_DL = 0x9C, R_SL = 0xF2, R_SR = 0xF3 };
static int s16(uint32_t v) { return (int16_t)(v >> 16); }
static uint8_t lanev(uint32_t v, uint32_t a) { return v >> (8 * (a & 3)); }
static uint8_t gx8(int f, uint8_t s, uint8_t d) {
    uint8_t r = 0;
    if (f & 1) r |= s & d;
    if (f & 2) r |= s & ~d;
    if (f & 4) r |= ~s & d;
    if (f & 8) r |= ~s & ~d;
    return r;
}
static void m2_pix(uint32_t a, uint8_t s, uint32_t K, int f) {
    a &= AM; uint8_t d = ve_buf[a], k = lanev(K, a);
    ve_buf[a] = (d & ~k) | (gx8(f, s, d) & k);
}
// SRCMASK masks with COMMAND bit 17, DSTMASK with bit 24
static uint32_t m2_k() {
    return (sh[R_CMD] >> 17 & 1 ? sh[R_SM] : 0xFFFFFFFF) & (sh[R_CMD] >> 24 & 1 ? sh[R_DM] : 0xFFFFFFFF);
}
static void m2_rect(bool copy) {
    uint32_t cmd = sh[R_CMD];
    bool xdec = cmd & 1, ydec = cmd & 2;
    int xs = s16(sh[R_XS]), ys = s16(sh[R_YS]), xe = s16(sh[R_XE]), ye = s16(sh[R_YE]);
    int W = xdec ? xs - xe : xe - xs, H = ydec ? ys - ye : ye - ys;
    int64_t dp = sh[R_STRIDE] & 0xFFFF, sp = sh[R_STRIDE] >> 16;
    uint32_t D = sh[R_DST] & 0xFFFFFF, S = sh[R_SRC] & 0xFFFFFF;
    int f = sh[R_DL] & 15;
    uint32_t cls = sh[R_DL] >> 16;
    uint32_t K = m2_k();
    // COMMAND bit 5: clip to 0x21C0 .. 0x21C4-1 in the XS / YS frame
    bool clip = cmd >> 5 & 1;
    int cx0 = (int16_t)sh[0x70], cy0 = s16(sh[0x70]), cx1 = (int16_t)sh[0x71], cy1 = s16(sh[0x71]);
    if (W <= 0 || H <= 0) return;
    std::vector<uint8_t> row(W);
    for (int r = 0; r < H; r++) {
        int64_t yo = ydec ? -(r + 1) : r;
        int64_t x0 = xdec ? -W : 0;
        if (copy) for (int i = 0; i < W; i++) row[i] = ve_buf[(S + yo * sp + x0 + i) & AM];
        for (int i = 0; i < W; i++) {
            int px = xs + (int)x0 + i, py = ys + (int)yo;
            if (clip && (px < cx0 || px >= cx1 || py < cy0 || py >= cy1)) continue;
            uint32_t a = (D + yo * dp + x0 + i) & AM;
            uint8_t fg = lanev(sh[R_FG], a), bg = lanev(sh[R_BG], a), m3 = lanev(sh[R_MAIN3], a);
            if (!copy) m2_pix(a, fg, K, f);
            else if (cls & 4) m2_pix(a, (row[i] & m3) ? fg : bg, K, f);
            else if (cls & 2) { if (row[i] & m3) m2_pix(a, fg, K, f); }
            else m2_pix(a, row[i], K, f);
        }
    }
}
// trapezoid, as the ROM checker at 0x4170 (tools/spx_rom_vectors.py)
static void m2_trap() {
    uint32_t XS = sh[R_XS], XE = sh[R_XE], YS = sh[R_YS], YE = sh[R_YE], S1 = sh[R_SL], S2 = sh[R_SR];
    uint32_t cmd = sh[R_CMD];
    int xs0 = s16(XS), ys0 = s16(YS);
    if (cmd & 1) { uint32_t x = XS; XS = XE; XE = x; x = S1; S1 = S2; S2 = x; }
    int xlf = XS & 0xFFFF, xl = s16(XS), xrf = XE & 0xFFFF, xr = s16(XE);
    int wl = YS & 0xFFFF, y = s16(YS), wr = YE & 0xFFFF, ye = s16(YE);
    int s1f = S1 & 0xFFFF, s1i = s16(S1), s2f = S2 & 0xFFFF, s2i = s16(S2);
    bool up = cmd & 2;
    int h = up ? y - ye : ye - y, cl = 0, cr = 0;
    auto step = [](int &f, int &i, int &c, int sf, int si, int w) {
        int t;
        if (c == 0) { t = f + sf; c = t >> 16 ? 1 : 0; }
        else { t = f - w; c = t < 0 ? 0 : 1; }
        f = t & 0xFFFF; i = (int16_t)(i + si + c);
    };
    if (h <= 0) return;
    if (up) { step(xlf, xl, cl, s1f, s1i, wl); step(xrf, xr, cr, s2f, s2i, wr); y--; }
    int64_t dp = sh[R_STRIDE] & 0xFFFF;
    uint32_t D = sh[R_DST] & 0xFFFFFF;
    for (int k = 0; k < h; k++) {
        for (int x = xl; x < xr; x++) {
            uint32_t a = (D + (int64_t)(y - ys0) * dp + (x - xs0)) & AM;
            m2_pix(a, lanev(sh[R_FG], a), m2_k(), sh[R_DL] & 15);
        }
        step(xlf, xl, cl, s1f, s1i, wl); step(xrf, xr, cr, s2f, s2i, wr);
        y += up ? -1 : 1;
    }
}
// vector, as the ROM checker at 0x4630
static void m2_line() {
    int x0 = s16(sh[R_XS]), x1 = s16(sh[R_XE]), y0 = s16(sh[R_YS]), y1 = s16(sh[R_YE]);
    int XS = x0, YS = y0;
    uint32_t cmd = sh[R_CMD];
    int skf = cmd >> 11 & 1, skl = cmd >> 10 & 1;
    int dx = x1 - x0; bool swp = false, neg = false;
    if (dx < 0) { dx = -dx; std::swap(x0, x1); std::swap(y0, y1); std::swap(skf, skl); }
    int dy = y1 - y0;
    if (dy < 0) { dy = -dy; y0 = -y0; y1 = -y1; neg = true; }
    if (dy > dx) { std::swap(dx, dy); std::swap(x0, y0); std::swap(x1, y1); swp = true; }
    int err = 2 * dy - dx - 1;
    int64_t dp = sh[R_STRIDE] & 0xFFFF;
    uint32_t D = sh[R_DST] & 0xFFFFFF;
    auto plot = [&](int a, int b) {
        int X, Y;
        if (swp) { X = b; Y = neg ? -a : a; } else { X = a; Y = neg ? -b : b; }
        uint32_t ad = (D + (int64_t)(Y - YS) * dp + (X - XS)) & AM;
        m2_pix(ad, lanev(sh[R_FG], ad), m2_k(), sh[R_DL] & 15);
    };
    if (!skf) plot(x0, y0);
    int end = x1 - skl, a = x0, b = y0;
    while (a < end) {
        a++;
        if (err < 0) err += 2 * dy; else { b++; err += 2 * dy - 2 * dx; }
        plot(a, b);
    }
}
static void m2_mpc(uint32_t v) {
    switch (v & 0xFFFF) {
        case 0x2019: case 0x23AE: if (sh[R_CMD] & 0x8000) m2_trap(); else m2_rect(false); m2_int |= 2; break;
        case 0x201A: case 0x23CB: case 0x00A9: m2_rect(true); m2_int |= 2; break;
        case 0x2099: m2_line(); m2_int |= 2; break;
        case 0x2153: case 0x23C0: case 0x03C0: break;
        default: m2_int |= 2; break;             // unknown: reported, done at once
    }
}

static bool is_scn(uint32_t pa) { return pa >= 0x39000000 && pa < 0x39B00000 && ((pa >> 12) & 0xF) <= 2; }
static const uint32_t TBC = 0x39B00000;

// both DUT and model
static void W(uint32_t pa, uint32_t v) {
    bus(true, pa, v);
    if (is_scn(pa)) {
        uint32_t rg = (pa >> 2) & 0xFF;
        sh[rg] = v;
        if (rg == R_MPC) {
            if (!ref_mode) { m2_mpc(v); return; }
            uint32_t m = v & 0xFFFF;
            if (m == 0x201F) m = 0x001F;
            if (m == 0x201E) m = 0x0053;
            int xs = s16(sh[R_XS]), ys = s16(sh[R_YS]);
            ref_wr(0x393021E0, (sh[R_DST] & 0xFFFFFF) - (ys * 1280 + xs), 4);
            ref_wr(0x393021EC, sh[R_CMD] & ~0x400u, 4);
            ref_wr(pa, m, 4);
            return;
        }
    }
    if (pa == TBC + 0x18) m2_int &= ~v;
    ref_wr(pa, v, 4);
}
static uint32_t R(uint32_t pa) { return bus(false, pa, 0); }

static void idle() {
    int n = 0;
    do { tick(); if (++n > 50000000) { printf("FAIL engine hang\n"); exit(1); } } while (t->busy);
    for (int i = 0; i < 4; i++) tick();
}

static void check(const char *what) {
    idle();
    if (memcmp(mem, ve_buf, CMP)) {
        uint32_t i = 0; while (mem[i] == ve_buf[i]) i++;
        int n = 0; for (uint32_t j = 0; j < CMP; j++) n += mem[j] != ve_buf[j];
        printf("FAIL %s: fb differs at %06x (x %u y %u): rtl %02x ref %02x, %d bytes\n",
               what, i, i % 1280, i / 1280, mem[i], ve_buf[i], n);
        fails++;
        memcpy(mem, ve_buf, CMP);
    }
}

// ---- register helpers (0x39302000 window) ----
enum { CMD = 0x1EC, XS = 0x1D0, YS = 0x1D4, XE = 0x1D8, YE = 0x1DC, DST = 0x1E0, SRC = 0x1E4,
       STRIDE = 0x1E8, SMASK = 0x1F0, DMASK = 0x1F4, MPC = 0x1FC, FG = 0x260, BG = 0x264,
       DLOOP = 0x270, MAIN3 = 0x19C, SRC1 = 0x0E4, DST1 = 0x0E0, SLL = 0x3C8, SLR = 0x3CC };
static void S(uint32_t off, uint32_t v) { W(0x39302000 + off, v); }

static void done_check(const char *what) {
    uint32_t r = R(TBC + 0x18) & 2, m = (ref_cp_int_status() | m2_int) & 2;
    if (r != m) { printf("FAIL %s: cp_int_status bit1 rtl %x ref %x\n", what, r, m); fails++; }
    W(TBC + 0x18, 0xFFFFFFFF);
}

// host driver block fill / copy sequences
static void nb_fill(int x, int y, int w, int h, int c, uint32_t mpc) {
    uint32_t temp = ((R(TBC + 0x10) & 0xc0) << 24) | ((R(TBC + 0x10) & 0x3f) << 24);
    S(CMD, 0x84884608); S(XS, x << 16); S(YS, y << 16); S(XE, (x + w) << 16); S(YE, (y + h) << 16);
    S(STRIDE, (1280 << 16) | 1280); S(DLOOP, 0x20102003); S(SMASK, 0xFFFFFFFF);
    S(DST, temp + y * 1280 + x); S(FG, c * 0x01010101u); S(MPC, mpc);
    W(TBC + 0x18, 0xFFFFFFFF);   // clear status right after MPC
    int n = 0; while (!(R(TBC + 0x18) & 2)) if (++n > 10000000) { printf("FAIL fill done\n"); fails++; break; }
}
static void nb_copy(int sx, int sy, int dx, int dy, int w, int h, uint32_t mpc, uint32_t dir = 0) {
    uint32_t temp = ((R(TBC + 0x10) & 0xc0) << 24) | ((R(TBC + 0x10) & 0x3f) << 24);
    S(CMD, 0x84884648 | dir); S(XS, (uint32_t)dx << 16); S(YS, (uint32_t)dy << 16);
    S(XE, (uint32_t)(dx + w) << 16); S(YE, (uint32_t)(dy + h) << 16);
    S(DST, temp + dy * 1280 + dx); S(SRC, temp + sy * 1280 + sx); S(SRC1, 0);
    S(STRIDE, (1280 << 16) | 1280); S(SMASK, 0xffffffff); S(DMASK, 0xffffffff);
    S(DLOOP, 0x00112003); S(MPC, mpc);
    W(TBC + 0x18, 0xFFFFFFFF);
    int n = 0; while (!(R(TBC + 0x18) & 2)) if (++n > 10000000) { printf("FAIL copy done\n"); fails++; break; }
}
// spx_blkcpy: direction bits and one-past-the-edge start for overlapping copies
static void nb_blkcpy(int sx, int sy, int dx, int dy, int w, int h) {
    uint32_t dir = 0;
    if (sx < dx) { dir |= 1; sx += w; dx += w; w = -w; }
    if (sy < dy) { dir |= 2; sy += h; dy += h; h = -h; }
    nb_copy(sx, sy, dx, dy, w, h, 0x201A, dir);
}

static void op_fill(uint32_t cmd, uint32_t xs, uint32_t ys, uint32_t xe, uint32_t ye, uint32_t dst,
                    uint32_t fg, uint32_t dloop, uint32_t mpc) {
    S(CMD, cmd); S(XS, xs << 16 | (rnd() & 0xFFFF)); S(YS, ys << 16); S(XE, xe << 16 | (rnd() & 0xFFFF));
    S(YE, ye << 16); S(DST, dst); S(FG, fg); S(DLOOP, dloop); S(MPC, mpc);
}
static void op_copy(uint32_t cmd, uint32_t xs, uint32_t ys, uint32_t xe, uint32_t ye, uint32_t dst,
                    uint32_t src, uint32_t sm, uint32_t dm, uint32_t mpc) {
    S(CMD, cmd); S(XS, xs << 16); S(YS, ys << 16); S(XE, xe << 16); S(YE, ye << 16);
    S(DST, dst); S(SRC, src); S(SMASK, sm); S(DMASK, dm); S(DLOOP, 0x00112003); S(MPC, mpc);
}
static void fbset(uint32_t a, uint8_t v, uint32_t n) { memset(mem + a, v, n); memset(ve_buf + a, v, n); }
static uint32_t rnd_mask() {
    switch (rnd() % 4) {
        case 0: return 0xFFFFFFFF;
        case 1: { uint32_t m = 0; for (int i = 0; i < 4; i++) if (rnd() & 1) m |= 0xFFu << (8 * i); return m; }
        default: return rnd() | (rnd() << 16);
    }
}

// ---- ROM self-test vectors ----
static const uint32_t PL = 0x100000;       // plane base for the ROM vectors
static int rom_trap(int i) {
    const TrapRec &r = rom_traps[i];
    fbset(PL - 0x20000, 0, 0x140000);
    std::vector<uint8_t> exp(mem, mem + CMP);
    for (int k = 0; k < r.n; k++) {
        int y = r.rows[3 * k], a = r.rows[3 * k + 1], b = r.rows[3 * k + 2];
        for (int x = a; x < b; x++) exp[PL + y * ROM_STRIDE + x] = 0xFF;
    }
    S(CMD, r.cmd); S(XS, r.xs); S(XE, r.xe); S(YS, r.ys); S(YE, r.ye); S(SLL, r.sl); S(SLR, r.sr);
    S(DST, PL + s16(r.ys) * ROM_STRIDE + s16(r.xs)); S(STRIDE, ROM_STRIDE << 16 | ROM_STRIDE);
    S(FG, 0); S(SMASK, 0xFFFFFFFF); S(DLOOP, 0x2010200F); S(MPC, 0x2019);
    idle();
    int bad = 0; for (uint32_t j = 0; j < CMP; j++) bad += mem[j] != exp[j];
    char what[48]; snprintf(what, sizeof what, "trapezoid %d vs model", i);
    check(what);
    return bad;
}
static int rom_vec(int i) {
    const VecRec &r = rom_vecs[i];
    fbset(PL - 0x20000, 0, 0x200000);
    std::vector<uint8_t> exp(mem, mem + CMP);
    for (int k = 0; k < r.n; k++) exp[PL + r.pts[2 * k + 1] * ROM_STRIDE + r.pts[2 * k]] = 0xFF;
    S(CMD, r.cmd); S(XS, r.xs); S(XE, r.xe); S(YS, r.ys); S(YE, r.ye);
    S(DST, PL + s16(r.ys) * ROM_STRIDE + s16(r.xs)); S(STRIDE, ROM_STRIDE << 16 | ROM_STRIDE);
    S(FG, 0); S(SMASK, 0xFFFFFFFF); S(DLOOP, 0x2010200F); S(MPC, 0x2099);
    idle();
    int bad = 0; for (uint32_t j = 0; j < CMP; j++) bad += mem[j] != exp[j];
    for (int k = 0; k < r.nn; k++) bad += mem[PL + r.off[2 * k + 1] * ROM_STRIDE + r.off[2 * k]] != 0;
    char what[48]; snprintf(what, sizeof what, "vector %d vs model", i);
    check(what);
    return bad;
}
static uint32_t lw(uint32_t a) { uint32_t v; memcpy(&v, mem + a, 4); return v; }

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    srandom(argc > 1 ? atoi(argv[1]) : 1);
    t = new Vvxt_spx_engine;
    mem = (uint8_t *)calloc(REF_BUFSIZE, 1);
    ref_reset();
    for (uint32_t i = 0; i < CMP; i++) mem[i] = ve_buf[i] = rnd();
    t->reset = 1; t->sel = 0; t->tick = 0; t->speed = 0;
    for (int i = 0; i < 8; i++) tick();
    t->reset = 0; tick();
    sh[R_DM] = 0xFFFFFFFF;

    // ---------------- ROM console text from reset (DSTMASK never written) ----------------
    {
        ref_mode = false;
        const uint32_t F = 0x200000;   // font: 12x21 glyphs, pitch 16, stride 336, plane 1
        for (uint32_t i = 0; i < 64 * 336 + 16; i++) fbset(F + i, (rnd() & ~2u) | (rnd() & 1 ? 2 : 0), 1);
        const int idx[] = {54, 56, 52, 0, 54, 17, 14, 21};   // "VXT V1.5"
        int tb = 0;
        for (int c = 0; c < 8; c++) {
            uint32_t dst = 0x3F000000 + F + 0x10000 + 44 * 1280 + 12 * c, src = 0x3F000000 + F + 336 * idx[c];
            S(CMD, 0x848A4648); S(XS, 0); S(YS, 0); S(XE, 12u << 16); S(YE, 22u << 16);
            S(FG, 0xFFFFFFFF); S(BG, 0); S(SMASK, 0x01010101); S(MAIN3, 0x02020202);
            S(DST, dst); S(DST1, 0xFF000000); S(SRC, src); S(SRC1, 0xFF000000);
            S(STRIDE, 16 << 16 | 1280); S(DLOOP, 0x20142003); S(MPC, 0x201A);
            if (R(0x39302100) & 0x100) { printf("FAIL STATUS bit 8 set while the op runs\n"); fails++; }
            check("rom text from reset");
            if (!(R(0x39302100) & 0x100)) { printf("FAIL STATUS bit 8 clear after the op\n"); fails++; }
            for (int y = 0; y < 22; y++) for (int x = 0; x < 12; x++)
                tb += (mem[(dst & 0xFFFFFF) + y * 1280 + x] & 1) != (mem[(src & 0xFFFFFF) + y * 16 + x] >> 1 & 1);
        }
        printf("rom text from reset: %d pixels bad\n", tb);
        fails += tb;
        ref_mode = true;
    }

    // ---------------- SPX ROM console scroll: copy up one row, then
    // bisb2 #2 on TBC+0x18, then poll bit 1 up to 0x1FFFE times
    {
        ref_mode = false;
        const uint32_t B = 0x300000, H = 22, ROWS = 46;
        for (uint32_t i = 0; i < 1280 * H * ROWS; i++) fbset(B + i, rnd(), 1);
        std::vector<uint8_t> want(mem + B + H * 1280, mem + B + H * 1280 + 1280 * H * (ROWS - 1));
        W(TBC + 0x18, 0xFFFFFFFF);
        S(CMD, 0x848A4648); S(XS, 0); S(YS, 0); S(XE, 1272u << 16); S(YE, (H * (ROWS - 1)) << 16);
        S(STRIDE, 1280u << 16 | 1280); S(DLOOP, 0x20112003);
        S(DST, 0x3F000000 + B); S(DST1, 0xFF000000); S(SMASK, 0x01010101);
        S(SRC, 0x3F000000 + B + H * 1280); S(SRC1, 0xFF000000);
        t->speed = getenv("SPEED") ? atoi(getenv("SPEED")) : 0;
        uint64_t c0 = cyc;
        S(MPC, 0x201A);
        uint64_t c1 = cyc;
        uint32_t v = R(TBC + 0x18);
        uint64_t c2 = cyc;
        bus(true, TBC + 0x18, (v & 0xFF) | 2, 1);
        int n = 0; bool done = false;
        // each poll costs about 50 clocks on the CPU bus (vxt_io SPX_RD_WS)
        while (n < 0x1FFFE) { if (R(TBC + 0x18) & 2) { done = true; break; } n++; for (int i = 0; i < 47; i++) tick(); }
        int bad = 0;
        for (uint32_t y = 0; y < H * (ROWS - 1); y++) for (uint32_t x = 0; x < 1272; x++)
            bad += (mem[B + y * 1280 + x] & 1) != (want[y * 1280 + x] & 1);
        printf("rom scroll: MPC write %llu clk, status read %llu clk (bit1 %d), done %s after %d polls (%llu clk), %d pixels bad\n",
               (unsigned long long)(c1 - c0), (unsigned long long)(c2 - c1), v >> 1 & 1,
               done ? "seen" : "NOT seen", n, (unsigned long long)(cyc - c2), bad);
        if (!done || bad) fails++;
        while (!(R(TBC + 0x18) & 2) && cyc - c0 < 20000000) ;
        printf("rom scroll: copy done after %llu clk\n", (unsigned long long)(cyc - c0));
        t->speed = 0;
        ref_mode = true;
        W(TBC + 0x18, 0xFFFFFFFF);
    }

    // ---------------- register readback ----------------
    {
        std::vector<uint32_t> regs = {
            0x39302000, 0x39302090, 0x39302190, 0x3930219C, 0x393021D0, 0x393021D4, 0x393021D8,
            0x393021DC, 0x393021E0, 0x393020E0, 0x393021E4, 0x393020E4, 0x393021E8, 0x393021EC,
            0x393021F0, 0x393021F4, 0x39302200, 0x39302208, 0x39302260, 0x39302264, 0x39302268,
            0x3930226C, 0x39302270, 0x39302274, 0x39302278, 0x3930227C, 0x39302360, 0x393011D0,
            0x3930316C, 0x39303170, 0x39303174,
            0x3900E7A4, 0x3900D7A4, 0x3900E0A0, 0x3900D0A0, 0x3900E3C0, 0x3900CE60, 0x39006040,
            0x39006054, 0x39005040, 0x39005054, 0x3900400C, 0x39004004,
            TBC + 0x10, TBC + 0x14, TBC + 0x20, TBC + 0x24, TBC + 0x28, TBC + 0x50, TBC + 0x54,
            TBC + 0x104, TBC + 0x108, TBC + 0x10C, TBC + 0x110, TBC + 0x114,
            TBC + 0x118, TBC + 0x11C, TBC + 0x140 };
        for (uint32_t off = 0x3C0; off <= 0x3E8; off += 4) regs.push_back(0x39302000 + off);
        std::vector<uint32_t> vals;
        for (uint32_t a : regs) { uint32_t v = rnd(); if (a == TBC + 0x10) v = 0x7BF; vals.push_back(v); W(a, v); }
        int bad = 0;
        for (size_t i = 0; i < regs.size(); i++) {
            uint32_t r = R(regs[i]);
            uint32_t want = vals[i];
            if (regs[i] >= TBC + 0x50 && regs[i] <= TBC + 0x54) want &= 0xFFFF;   // threshold/semaphore
            if (regs[i] == TBC + 0x54) want = vals[i];
            if (r != want) { printf("FAIL readback %08x: %08x want %08x\n", regs[i], r, want); bad++; }
        }
        uint32_t f = R(0x39BF0000);
        if (!(f & 2)) { printf("FAIL wide-decode write not flagged\n"); bad++; }
        printf("readback: %zu registers, %d bad, unknown-reg count %u last %08x\n", regs.size(), bad,
               R(0x39BF0008) >> 16, 0x38000000 + R(0x39BF000C));
        fails += bad;
        W(0x39BF0000, 0);
        // TBC init as the kernel does: FIFO resets, CMD 0x80 then 8, masks
        W(TBC + 0x0C, 0x1F); W(TBC + 0x0C, 0); W(TBC + 0x04, 0x80); W(TBC + 0x04, 8);
        W(TBC + 0x14, 0x00FFFF1F);
        W(0x39302000, 0x00FF0000); W(0x39302090, 0x00FF0000); W(0x39302190, 0x00080000);
        W(0x39302200, 0); W(0x39302208, 1);
        W(0x3930316C, 0x0E0E0000); W(0x39303170, 0x01010101); W(0x39303174, 0x01010101);
        uint32_t csr = R(TBC), rc = ref_csr();
        if (csr != rc) { printf("FAIL csr %08x ref %08x\n", csr, rc); fails++; }
    }

    // ---------------- microcode load (kernel table format) ----------------
    {
        ref_mode = false;
        uint64_t uw[64];
        for (int i = 0; i < 64; i++) {
            uw[i] = ((uint64_t)rnd() << 32 | rnd()) & 0xFFFFFFFFFFFFull;
            S(0x12C, (0x3C0 + i) << 16 | (uint32_t)(uw[i] >> 32)); S(0x3F8, (uint32_t)uw[i]);
        }
        S(0x12C, 0x3FE << 16 | 0x001F); S(0x3F8, 0x0000501C);
        S(0x12C, 0x3FF << 16 | 0x001F); S(0x3F8, 0x0000501B);
        int bad = 0;
        for (int i = 0; i < 62; i++) {
            S(0x12C, (0x3C0 + i) << 16);
            uint32_t lo = R(0x393023F8), hi = R(0x3930212C);
            if (lo != (uint32_t)uw[i] || hi != ((0x3C0u + i) << 16 | (uint32_t)(uw[i] >> 32))) bad++;
        }
        printf("microcode: 64 words, %d bad\n", bad);
        fails += bad;
        W(TBC + 0x18, 0xFFFFFFFF);
        unk_pulses = 0;
        W(0x391001FC, 0x23C0);          // kernel post-load entry: no-op, no done, not reported
        idle();
        W(0x39302000 + MPC, 0x03C0); idle();
        if (R(0x39BF0000) & 1 || unk_pulses) { printf("FAIL 0x23C0/0x03C0 reported\n"); fails++; }
        done_check("0x23C0 no done");
        W(0x393021FC, 0x2386);          // X server overlay symbol: reported, done
        idle();
        uint32_t f = R(0x39BF0000), last = R(0x39BF0004);
        if (!(f & 1) || last != 0x2386 || unk_pulses != 1 || unk_last != 0x2386) {
            printf("FAIL unknown MPC report: flags %x last %x pulses %d dbg %x\n", f, last, unk_pulses, unk_last);
            fails++;
        }
        done_check("unknown MPC done");
        W(0x39BF0000, 0);
        S(MPC, 0x2153); check("mpc 2153");
        done_check("2153 no done");
    }

    // ---------------- ROM self-test vectors ----------------
    {
        ref_mode = false;
        int tb05 = 0, tb67 = 0, vb = 0;
        for (int i = 0; i < 8; i++) {
            int b = rom_trap(i);
            if (b) printf("%s trapezoid %d (%X): %d bytes differ from ROM rows\n", i < 6 ? "FAIL" : "NOTE", i,
                          0xDA70 + 24 * i, b);
            (i < 6 ? tb05 : tb67) += b != 0;
        }
        for (int i = 0; i < 6; i++) {
            int b = rom_vec(i);
            if (b) printf("FAIL vector %d (%X): %d bytes differ from ROM points\n", i, 0xDB70 + 24 * i, b);
            vb += b != 0;
        }
        fails += tb05 + vb;
        printf("rom: trapezoids 0-5 %d bad, vectors 0-5 %d bad; trapezoids 6-7 (fractional slopes, doubtful) %s\n",
               tb05, vb, tb67 ? "DIFFER" : "match");
        // vector endpoint skips
        for (int k = 1; k < 4; k++) {
            S(CMD, 0x84880008 | k << 10); S(XS, 30u << 16); S(XE, 10u << 16); S(YS, 20u << 16); S(YE, 27u << 16);
            S(DST, PL + 20 * 1280 + 30); S(FG, 0x5A5A5A5A); S(DLOOP, 0x20102006); S(MPC, 0x2099);
            check("vector skip flags");
        }

        // mask test (ROM 8A06): copy 0xFF with SRCMASK or DSTMASK = 1<<i onto 0
        S(STRIDE, 1280 << 16 | 1280); S(DLOOP, 0x00112003);
        int mb = 0;
        for (int i = 0; i < 32; i++) for (int v = 0; v < 2; v++) {
            fbset(PL, 0xFF, 8 * 1280); fbset(PL + 0x10000, 0, 8 * 1280);
            S(CMD, v ? 0x85884648 : 0x848A4648); S(XS, 0); S(YS, 0); S(XE, 64u << 16); S(YE, 8u << 16);
            S(SRC, PL); S(DST, PL + 0x10000);
            S(SMASK, v ? 0xFFFFFFFF : 1u << i); S(DMASK, v ? 1u << i : 0xFFFFFFFF); S(MPC, 0x201A);
            check("mask test");
            for (int y = 0; y < 8; y++) for (int x = 0; x < 64; x += 4)
                mb += lw(PL + 0x10000 + y * 1280 + x) != 1u << i;
        }
        // console text after the X server left a link word in DSTMASK
        fbset(PL, 0xFF, 8 * 1280); fbset(PL + 0x10000, 0, 8 * 1280);
        S(CMD, 0x848A4648); S(SRC, PL); S(DST, PL + 0x10000);
        S(SMASK, 0x01010101); S(DMASK, 0x20222012); S(MPC, 0x201A);
        check("stale DSTMASK");
        for (int y = 0; y < 8; y++) for (int x = 0; x < 64; x += 4)
            mb += lw(PL + 0x10000 + y * 1280 + x) != 0x01010101u;
        // clip test (ROM 7323): fills and copies with COMMAND bit 5 stay
        // inside 0x21C0 .. 0x21C4-1; the X server's clip 0x23C0 is separate
        S(0x3C0, 0x00140014); S(0x3C4, 0x00180018);
        for (int k = 0; k < 8; k++) {
            int xd = k & 1, yd = k >> 1 & 1;
            fbset(PL, 0x5A, 40 * 1280); fbset(PL + 0x10000, 0, 40 * 1280);
            S(0x1C0, k & 4 ? 0x00100000 : 0x00100010); S(0x1C4, k & 4 ? 0x00200010 : 0x00200020);
            S(CMD, 0x84884628 | (k & 4 ? 0x40 : 0) | yd << 1 | xd);
            S(XS, (xd ? 24 : 8) << 16); S(XE, (xd ? 8 : 24) << 16);
            S(YS, (yd ? 24 : 8) << 16); S(YE, (yd ? 8 : 24) << 16);
            S(DST, PL + 0x10000 + (yd ? 24 : 8) * 1280 + (xd ? 24 : 8));
            S(SRC, PL + (yd ? 24 : 8) * 1280 + (xd ? 24 : 8));
            S(SMASK, 0xFFFFFFFF); S(FG, 0xC3C3C3C3); S(DLOOP, k & 4 ? 0x00112003 : 0x20102003);
            S(MPC, k & 4 ? 0x201A : 0x2019);
            check(k & 4 ? "clip copy" : "clip fill");
        }
        S(0x1C0, 0); S(0x1C4, 0x04000500);

        // stipple / opaque stipple (ROM 8CA8, 8E84): bands b = (1<<b)-1, MAIN3 = plane k
        int sb = 0;
        for (int op = 0; op < 2; op++) for (int k = 0; k < 8; k++) {
            for (int y = 0; y < 32; y++) fbset(PL + y * 1280, (1 << (y / 4)) - 1, 32);
            for (int y = 0; y < 32; y++) fbset(PL + (256 + y) * 1280, 0, 32);
            uint32_t fgc = op ? 0xAAAAAAAA : 0xFFFFFFFF, bgc = 0x55555555;
            S(CMD, 0x84884648); S(XS, 0); S(YS, 256u << 16); S(XE, 32u << 16); S(YE, 288u << 16);
            S(SRC, PL); S(DST, PL + 256 * 1280); S(SMASK, 0xFFFFFFFF); S(DMASK, 0xFFFFFFFF);
            S(FG, fgc); S(BG, bgc); S(MAIN3, 0x01010101u << k); S(DLOOP, op ? 0x20142003 : 0x20122003);
            S(MPC, 0x201A);
            check(op ? "opaque stipple" : "stipple");
            for (int y = 0; y < 32; y++) for (int x = 0; x < 32; x += 4) {
                uint32_t want = y < 4 * (k + 1) ? (op ? bgc : 0) : fgc;
                sb += lw(PL + (256 + y) * 1280 + x) != want;
            }
        }
        // GXinvert 65 times (ROM 9210), GXset with FG = 0
        std::vector<uint8_t> orig(mem + PL, mem + PL + 40 * 1280);
        for (int i = 0; i < 65; i++) {
            S(CMD, 0x84884608); S(XS, 3u << 16); S(YS, 0); S(XE, 1203u << 16); S(YE, 40u << 16);
            S(DST, PL + 3); S(FG, 0x12345678); S(SMASK, 0xFFFFFFFF); S(DLOOP, 0x2010200A); S(MPC, 0x2019);
            idle();
        }
        check("gx invert x65");
        int gb = 0;
        for (int y = 0; y < 40; y++) for (int x = 0; x < 1280; x++) {
            uint8_t o = orig[y * 1280 + x];
            gb += mem[PL + y * 1280 + x] != ((x >= 3 && x < 1203) ? (uint8_t)~o : o);
        }
        S(DLOOP, 0x2010200F); S(FG, 0); S(MPC, 0x2019); check("gx set");
        for (int y = 0; y < 40; y++) for (int x = 3; x < 1203; x++) gb += mem[PL + y * 1280 + x] != 0xFF;
        // console text (ROM 8B4): opaque, SRCMASK = plane 0, MAIN3 = plane 1, bit 10 set
        for (int y = 0; y < 16; y++) for (int x = 0; x < 8; x++) fbset(PL + 0x80000 + y * 8 + x, rnd() & 1 ? 0xFF : 0, 1);
        S(CMD, 0x848A4648); S(XS, 0); S(YS, 0); S(XE, 8u << 16); S(YE, 16u << 16);
        S(DST, PL + 100 * 1280 + 40); S(SRC, PL + 0x80000); S(STRIDE, 8 << 16 | 1280);
        S(SMASK, 0x01010101); S(DMASK, 0xFFFFFFFF); S(MAIN3, 0x02020202); S(FG, 0xFFFFFFFF); S(BG, 0);
        S(DLOOP, 0x20142003); S(MPC, 0x201A);
        check("console text");
        for (int y = 0; y < 16; y++) for (int x = 0; x < 8; x++)
            gb += (mem[PL + (100 + y) * 1280 + 40 + x] & 1) != (mem[PL + 0x80000 + y * 8 + x] & 1);
        fails += mb + sb + gb;
        printf("rom: mask %d bad, stipple %d bad, gx/text %d bad\n", mb, sb, gb);
        W(TBC + 0x18, 0xFFFFFFFF);
    }

    // ---------------- block fill / copy sequences (reference agrees) ----------------
    ref_mode = true;
    nb_fill(0, 0, 1280, 1024, 0x00, 0x2019);  check("nb fill screen");
    nb_fill(100, 50, 8, 16, 0x5A, 0x2019);    check("nb fill char");
    nb_fill(3, 900, 1277, 3, 0xC3, 0x23AE);   check("vms fill");
    nb_fill(0, 1024, 1280, 1024, 0x11, 0x2019); check("fill offscreen");
    nb_copy(0, 1024 + 16, 0, 1024, 1280, 1000, 0x23CB); check("nb scroll up");
    nb_copy(17, 1100, 5, 1200, 333, 77, 0x00A9);        check("nb copy");
    nb_copy(9, 300, 5, 300, 200, 20, 0x23CB);           check("copy overlap left");
    nb_copy(40, 400, 40, 401, 64, 30, 0x23CB);          check("copy overlap down, Y increment (smear)");
    // directions (the reference ignores them): block copy overlaps
    ref_mode = false;
    nb_blkcpy(5, 300, 9, 300, 200, 20);   check("blkcpy overlap right (X decrement)");
    nb_blkcpy(40, 400, 40, 401, 64, 30);  check("blkcpy overlap down (Y decrement)");
    nb_blkcpy(40, 500, 37, 520, 600, 30); check("blkcpy down-left");
    nb_copy(5, 300, 9, 300, 200, 20, 0x201A); check("copy overlap right, X increment (row memmove)");
    // GXxor (the reference skips DESTLOOP 0x2006)
    S(SMASK, 0xFFFFFFFF);
    op_fill(0x84884608, 10, 10, 300, 40, 10 * 1280 + 10, 0x77777777, 0x00002006, 0x2019); check("fill gx xor");
    done_check("fill xor done");

    // ---------------- random fills / copies where the reference agrees ----------------
    ref_mode = true;
    S(STRIDE, 1280 << 16 | 1280);
    int nf = 0, nc = 0;
    for (int it = 0; it < 300; it++) {
        t->speed = getenv("SPEED") ? atoi(getenv("SPEED")) : rnd() % 3;
        bool copy = rnd() & 1;
        uint32_t xs = rnd() % 1280, xe = xs + 1 + rnd() % (rnd() % 4 ? 40 : 1280 - xs);
        if (xe > 1280) xe = 1280;
        if (rnd() % 8 == 0) { xs = 0; xe = 1280; }
        uint32_t ys = rnd() % 900, ye = ys + 1 + rnd() % (rnd() % 3 ? 8 : 60);
        uint32_t w = xe - xs, h = ye - ys, span = (h - 1) * 1280 + w;
        uint32_t base = ys * 1280 + xs;
        uint32_t dst = base + rnd() % (CMP - span - base);
        uint32_t cmd = (copy ? 0x84884648 : 0x84884608) | (rnd() & 1 ? 0x400 : 0);
        dst |= rnd() & 0xFF000000;
        if (!copy) {
            S(SMASK, 0xFFFFFFFF);
            op_fill(cmd, xs, ys, xe, ye, dst, (rnd() & 0xFF) * 0x01010101u, 0x20102003, rnd() & 1 ? 0x2019 : 0x23AE);
            nf++;
        } else {
            uint32_t src;
            do {
                int32_t delta;
                switch (rnd() % 4) {
                    case 0: delta = (int32_t)(rnd() % 17) - 8; break;
                    case 1: delta = ((int32_t)(rnd() % 5) - 2) * 1280 + (int32_t)(rnd() % 33) - 16; break;
                    default: delta = (int32_t)(rnd() % 2000000) - 1000000; break;
                }
                int64_t s = (int64_t)(dst & 0xFFFFFF) - delta;
                if (s < 0) s = 0;
                if (s + span > CMP) s = CMP - span;
                src = (uint32_t)s;
                delta = (int32_t)((dst & 0xFFFFFF) - src);
                if (!(delta > 0 && (uint32_t)delta < w)) break;    // the reference smears in-row overlaps
            } while (1);
            src |= rnd() & 0xFF000000;
            op_copy(cmd, xs, ys, xe, ye, dst, src, 0xFFFFFFFF, 0xFFFFFFFF, rnd() & 1 ? 0x23CB : 0x00A9);
            nc++;
        }
        char what[64]; snprintf(what, sizeof what, "ref random %s #%d", copy ? "copy" : "fill", it);
        check(what);
        done_check(what);
        if (fails > 10) break;
    }
    printf("random vs ref: %d fills, %d copies\n", nf, nc);

    // ---------------- random ops vs the ROM-semantics model ----------------
    ref_mode = false;
    {
        int n[4] = {0, 0, 0, 0};
        for (int it = 0; it < 800; it++) {
            t->speed = getenv("SPEED") ? atoi(getenv("SPEED")) : rnd() % 3;
            int kind = rnd() % 8;               // 0-2 fill, 3-5 copy family, 6 trapezoid, 7 vector
            uint32_t dp, sp;
            switch (rnd() % 4) {
                case 0: dp = 1280; break;
                case 1: dp = 1024; break;
                default: dp = 1 + rnd() % 4000; break;
            }
            sp = rnd() % 3 ? dp : 1 + rnd() % 4000;
            S(STRIDE, sp << 16 | dp);
            S(FG, rnd()); S(BG, rnd()); S(MAIN3, rnd() % 2 ? 0x01010101u << (rnd() % 8) : rnd());
            S(SMASK, rnd_mask()); S(DMASK, rnd_mask());
            uint32_t gx = rnd() % 16;
            uint32_t cmd = 0x84884608 | (rnd() & 0x20403);
            int xs = (int)(rnd() % 400) - 100, ys = (int)(rnd() % 400) - 100;
            uint32_t mid = 0x200000 + rnd() % 0x10000;
            if (kind <= 5) {
                int W = rnd() % 8 == 0 ? 1 + rnd() % 4000 : 1 + rnd() % (rnd() % 3 ? 40 : 1300);
                int H = 1 + rnd() % (W > 2000 ? 6 : rnd() % 3 ? 8 : 50);
                if (rnd() % 30 == 0) W = -(int)(rnd() % 3);      // empty
                int xe = cmd & 1 ? xs - W : xs + W, ye = cmd & 2 ? ys - H : ys + H;
                uint32_t dst = mid - (rnd() % 0x80000), src = mid + 0x80000 - (rnd() % 0x100000);
                if (rnd() % 3 == 0) src = dst + (int)(rnd() % 4001) - 2000 + ((int)(rnd() % 5) - 2) * dp;
                if (W > 2032 && (src > dst ? src - dst : dst - src) < 0x40000) src = dst + 0x60000;
                S(CMD, cmd | (kind > 2 ? 0x40 : 0)); S(XS, xs << 16 | (rnd() & 0xFFFF)); S(YS, ys << 16 | (rnd() & 0xFFFF));
                S(XE, xe << 16 | (rnd() & 0xFFFF)); S(YE, ye << 16 | (rnd() & 0xFFFF));
                S(DST, dst | (rnd() & 0xFF000000)); S(SRC, src);
                uint32_t cls = kind <= 2 ? 0x2010 : kind == 3 ? (rnd() & 1 ? 0x0011 : 0x2011) : kind == 4 ? 0x2012 : 0x2014;
                S(DLOOP, cls << 16 | 0x2000 | gx);
                S(MPC, kind <= 2 ? (rnd() & 1 ? 0x2019 : 0x23AE) : 0x201A);
                n[kind <= 2 ? 0 : 1]++;
            } else if (kind == 6) {
                int H = 1 + rnd() % 40;
                int xa = xs, xb = xs + (int)(rnd() % 200) - 50;
                cmd = 0x84888608 | (xb < xa ? 1 : 0) | (rnd() & 1 ? 2 : 0) | (rnd() & 0x20000);
                int ye = cmd & 2 ? ys - H : ys + H;
                S(CMD, cmd); S(XS, xa << 16 | (rnd() & 0xFFFF)); S(XE, xb << 16 | (rnd() & 0xFFFF));
                S(YS, ys << 16 | (rnd() & 0xFFFF)); S(YE, ye << 16 | (rnd() & 0xFFFF));
                S(SLL, (((int)(rnd() % 7) - 3) << 16) | (rnd() % 3 ? rnd() & 0xFFFF : 0));
                S(SLR, (((int)(rnd() % 7) - 3) << 16) | (rnd() % 3 ? rnd() & 0xFFFF : 0));
                S(DST, mid); S(DLOOP, 0x20102000 | gx); S(MPC, 0x2019);
                n[2]++;
            } else {
                int x1 = xs + (int)(rnd() % 601) - 300, y1 = ys + (int)(rnd() % 601) - 300;
                if (rnd() % 8 == 0) y1 = ys;
                if (rnd() % 8 == 0) x1 = xs;
                if (dp > 1300) dp = 1300, S(STRIDE, sp << 16 | dp);
                S(CMD, 0x84880008 | (rnd() & 0x20C00)); S(XS, xs << 16 | (rnd() & 0xFFFF)); S(XE, x1 << 16 | (rnd() & 0xFFFF));
                S(YS, ys << 16 | (rnd() & 0xFFFF)); S(YE, y1 << 16 | (rnd() & 0xFFFF));
                S(DST, mid); S(DLOOP, 0x20102000 | gx); S(MPC, 0x2099);
                n[3]++;
            }
            char what[64]; snprintf(what, sizeof what, "model random kind %d gx %X #%d", kind, gx, it);
            check(what);
            done_check(what);
            if (fails > 10) break;
        }
        printf("random vs model: %d fills, %d copy/stipple, %d trapezoids, %d vectors\n", n[0], n[1], n[2], n[3]);
    }

    // ---------------- streams (the reference agrees with DSTPIX compensated) ----------------
    ref_mode = true;
    t->speed = 0;
    S(STRIDE, 1280 << 16 | 1280);
    W(TBC + 0x0C, 0x10);
    for (int it = 0; it < 40; it++) {
        t->speed = getenv("SPEED") ? atoi(getenv("SPEED")) : rnd() % 3;
        uint32_t xs = rnd() % 1200, ys = rnd() % 1000;
        uint32_t xe = xs + rnd() % 70, ye = ys + rnd() % 20;
        if (it == 0) { xe = xs + 3; ye = ys; }
        uint32_t dst = ys * 1280 + xs + rnd() % 0x100000;
        uint32_t npix = (xe - xs + 1) * (ye - ys + 1);
        uint32_t nw = (npix + 3) / 4 + (rnd() % 3);       // extra words stay in the FIFO
        bool wr = rnd() & 1;
        bool late = rnd() & 1;                             // data (write) / STRR (read) after MPC
        S(CMD, rnd() & 1 ? 0x400 : 0); S(XS, xs << 16); S(YS, ys << 16); S(XE, xe << 16); S(YE, ye << 16);
        S(DST, dst);
        W(0x39303174, rnd());
        if (wr) {
            uint32_t mpc = (it & 6) == 0 ? 0x001F : (it & 6) == 2 ? 0x23A2 : 0x201F;
            std::vector<uint32_t> d(nw); for (auto &x : d) x = rnd();
            if (!late) for (auto x : d) W(TBC + 0x40, x);
            W(TBC + 0x04, 0x40000000);
            if (late) {
                // DUT gets MPC before the data, the reference after
                bus(true, 0x39302000 + MPC, mpc);
                for (auto x : d) { bus(true, TBC + 0x40, x); ref_wr(TBC + 0x40, x, 4); }
                ref_mode = true;
                ref_wr(0x393021E0, dst - (ys * 1280 + xs), 4); ref_wr(0x393021EC, 0, 4);
                ref_wr(0x39302000 + MPC, 0x001F, 4);
            } else S(MPC, mpc);
            check("stream write");
            uint32_t st = R(0x39302100) & 0x100, rs = ref_status() & 0x100;
            uint32_t c = R(TBC + 0x4C), rcnt = ref_fifo_count(0);
            uint32_t csr = R(TBC) & 0xC00, rcs = ref_csr() & 0xC00;
            if (st != rs || c != rcnt || csr != rcs) {
                printf("FAIL stream write status %x/%x count %x/%x csr %x/%x\n", st, rs, c, rcnt, csr, rcs);
                fails++;
            }
        } else {
            if (late && (it & 2)) {
                // 0x201E as the ROM: MPC first, then STRR
                bus(true, 0x39302000 + MPC, 0x201E);
                for (int i = 0; i < 300; i++) tick();
                W(TBC + 0x04, 0x80000000);
                ref_wr(0x393021E0, dst - (ys * 1280 + xs), 4); ref_wr(0x393021EC, 0, 4);
                ref_wr(0x39302000 + MPC, 0x0053, 4);
            } else {
                W(TBC + 0x04, 0x80000000);
                S(MPC, (it & 6) == 0 ? 0x239C : (it & 6) == 2 ? 0x201E : 0x0053);
            }
            idle();
            uint32_t want = (npix + 3) / 4;
            int bad = 0;
            for (uint32_t i = 0; i < want; i++) {
                uint32_t a = R(TBC + 0x40), b = ref_rd(TBC + 0x40);
                if (a != b) { if (!bad) printf("FAIL stream read word %u: %08x ref %08x\n", i, a, b); bad++; }
            }
            fails += bad != 0;
            check("stream read");
        }
        W(TBC + 0x04, 0);
        W(TBC + 0x0C, 0x10);
        W(0x39302100, 0xFFFFFFFF);
        W(TBC + 0x18, 0xFFFFFFFF);
    }
    // ROM stream test (66E5 / 6A47): 256 longwords 1..256 out and back
    {
        S(CMD, 0x84884208); S(XS, 0); S(YS, 0); S(XE, 0x03FF0000); S(YE, 0); S(DST, 0x3F000000);
        W(0x39303174, 0xFFFFFFFF);
        W(TBC + 0x04, 0x40000000); bus(true, 0x39302000 + MPC, 0x201F);
        for (uint32_t i = 1; i <= 256; i++) W(TBC + 0x40, i);
        ref_wr(0x393021E0, 0, 4); ref_wr(0x39302000 + MPC, 0x001F, 4);
        check("rom stream write");
        W(TBC + 0x04, 0); W(TBC + 0x0C, 0x10); W(TBC + 0x18, 0xFFFFFFFF);
        bus(true, 0x39302000 + MPC, 0x201E); W(TBC + 0x04, 0x80000000);
        idle();
        int bad = 0;
        for (uint32_t i = 1; i <= 256; i++) bad += R(TBC + 0x40) != i;
        if (bad) { printf("FAIL rom stream read: %d words wrong\n", bad); fails++; }
        W(TBC + 0x04, 0); W(TBC + 0x0C, 0x10); W(0x39302100, 0xFFFFFFFF); W(TBC + 0x18, 0xFFFFFFFF);
        ref_reset();                     // the reference never saw the read; resync its FIFOs/CSR
        memcpy(ve_buf, mem, CMP);
        W(0x39303174, 0x01010101); W(0x39303170, 0x01010101);
    }
    printf("streams: 41 done\n");

    // ---------------- FIFO packets (ops the reference models) ----------------
    {
        W(TBC + 0x0C, 0x10);
        W(TBC + 0x04, 1);                       // FIFO 0 enable
        auto pk = [](uint32_t rg, uint32_t v, int tgt = 0) {
            bus(true, TBC + 0x40, (rg << 2) | (tgt << 20)); ref_wr(TBC + 0x40, (rg << 2) | (tgt << 20), 4);
            bus(true, TBC + 0x40, v); ref_wr(TBC + 0x40, v, 4);
        };
        pk(0x7A, 1280 << 16 | 1280); pk(0x7C, 0xFFFFFFFF); pk(0x7D, 0xFFFFFFFF);
        for (int it = 0; it < 30; it++) {
            uint32_t w = 1 + rnd() % 80, h = 1 + rnd() % 40;
            bool cp = it & 1;
            uint32_t dst = rnd() % 0x300000, src = (dst + 0x80000 + rnd() % 0x40000) % 0x300000;
            pk(0x7B, 0x84884208 | (cp ? 0x40 : 0));   // bit 10 clear: the reference zeroes DSTPIX pk(0x74, 0, 1); pk(0x75, 0);
            pk(0x76, w << 16); pk(0x77, h << 16); pk(0x98, (rnd() & 0xFF) * 0x01010101u);
            pk(0x78, dst); pk(0x79, src); pk(0x9C, cp ? 0x00112003 : 0x20102003);
            pk(0x7F, cp ? 0x23CB : 0x2019);
            if (it % 5 == 4) pk(0x06, 0xFFFFFFFF, 2);   // TBC write packet
            ref_drain();
            idle();
            check("packet op");
        }
        // direct FIFO RAM + count commit, as the X server does
        W(TBC + 0x0C, 0x10);
        uint32_t words[] = { 0x7B << 2, 0x84884208, 0x74 << 2, 0, 0x75 << 2, 0,
                             0x76 << 2, 350u << 16, 0x77 << 2, 10u << 16, 0x98 << 2, 0xA5A5A5A5,
                             0x78 << 2, 60 * 1280 + 50, 0x7F << 2, 0x2019 };
        for (int i = 0; i < 16; i++) W(0x39B20000 + 4 * i, words[i]);
        W(TBC + 0x4C, 0x4000 - 64);
        ref_drain();
        idle();
        check("fifo ram packets");
        // the VXT X server's commit: read put (bytes), fill
        // FIFO RAM there, write put; wait for the count to come back; append a
        // TBC reset packet (FIFO clear) and wait for put to read 0
        W(TBC + 0x0C, 0x10);
        uint32_t p0 = R(TBC + 0x44);
        for (int i = 0; i < 16; i++) {
            uint32_t v = words[i];
            if (i == 13) v = 80 * 1280 + 70;                // another DSTPIX
            W(0x39B20000 + p0 + 4 * i, v);
        }
        bus(true, TBC + 0x44, p0 + 64); ref_wr(TBC + 0x4C, 0x4000 - 64, 4);
        ref_drain();
        idle();
        check("fifo put commit");
        if (R(TBC + 0x4C) != 0x4000 || R(TBC + 0x48) != p0 + 64) {
            printf("FAIL put commit: count %x get %x\n", R(TBC + 0x4C), R(TBC + 0x48)); fails++;
        }
        bus(true, 0x39B20000 + p0 + 64, 0x0120000C); bus(true, 0x39B20000 + p0 + 68, 0xF);
        bus(true, TBC + 0x44, p0 + 72);
        for (int i = 0; i < 50 && R(TBC + 0x44) != 0; i++) {}
        if (R(TBC + 0x44) != 0 || R(TBC + 0x48) != 0 || R(TBC + 0x4C) != 0x4000) {
            printf("FAIL sync packet: put %x get %x count %x\n", R(TBC + 0x44), R(TBC + 0x48), R(TBC + 0x4C)); fails++;
        }
        // board state at the X server's final wait: it streams its overlay
        // table (header 0x008123C0, 64 microword pairs, 129 longwords) after
        // an overlay MPC and 0x39200004 <- 0x40000000: 0x200 bytes, wait for the
        // count, then the last longword (00005191) with the TBC reset packet
        bus(true, 0x393021EC, 0x848b4208); bus(true, 0x393023D0, 0); bus(true, 0x393023D4, 0);
        bus(true, 0x393023D8, 515u << 16); bus(true, 0x393023DC, 0);
        bus(true, 0x391001FC, 0x0391); bus(true, 0x39200004, 0x40000000);
        uint32_t p1 = R(TBC + 0x44);
        for (int i = 0; i < 128; i++)
            bus(true, 0x39B20000 + p1 + 4 * i, i == 0 ? 0x008123C0 : (i & 1) ? 0x03C00000 + ((i >> 1) << 16) : 0x80808080);
        bus(true, TBC + 0x44, p1 + 0x200);
        int ov_polls = 0;
        for (; ov_polls < 200 && R(TBC + 0x4C) != 0x4000; ov_polls++) for (int j = 0; j < 47; j++) tick();
        printf("overlay stream: count back after %d polls\n", ov_polls);
        if (R(TBC + 0x4C) != 0x4000) { printf("FAIL overlay stream: count %x\n", R(TBC + 0x4C)); fails++; }
        uint32_t p2 = R(TBC + 0x44);
        bus(true, 0x39B20000 + p2, 0x00005191); bus(true, 0x39B20000 + p2 + 4, 0x0120000C);
        bus(true, 0x39B20000 + p2 + 8, 0x0000000F);
        bus(true, TBC + 0x44, p2 + 12);
        idle();
        check("overlay stream");
        if (R(TBC + 0x44) != 0 || R(TBC + 0x48) != 0 || R(TBC + 0x4C) != 0x4000 || (R(TBC) & 0x800)) {
            printf("FAIL overlay stream: put %x get %x count %x csr %x\n",
                   R(TBC + 0x44), R(TBC + 0x48), R(TBC + 0x4C), R(TBC)); fails++;
        }
        W(0x39BF0000, 0);
        W(TBC + 0x04, 2);                       // FIFO 0 disable
        printf("packets: 31 groups\n");
    }

    // ---------------- direct framebuffer access ----------------
    {
        int bad = 0;
        for (int it = 0; it < 300; it++) {
            if (it % 50 == 0) { uint32_t wm = rnd(), rm = rnd(); W(0x39303170, wm); W(0x39303174, rm); }
            uint32_t a = 0x38000000 + (rnd() % CMP & ~3u);
            int kind = rnd() % 4;
            uint32_t v = rnd();
            if (kind == 0) W(a, v);
            else if (kind == 1) { uint32_t o = rnd() & 2; bus(true, a, (v & 0xFFFF) << (8 * o), 3 << o); ref_wr(a + o, v & 0xFFFF, 2); }
            else if (kind == 2) { uint32_t o = rnd() & 3; bus(true, a, (v & 0xFF) << (8 * o), 1 << o); ref_wr(a + o, v & 0xFF, 1); }
            else { uint32_t r = R(a), m = ref_rd(a); if (r != m) bad++; }
        }
        check("direct fb");
        fails += bad;
        printf("direct fb: 300 accesses, %d bad reads\n", bad);
    }

    // ---------------- frame tick status bits ----------------
    {
        W(TBC + 0x0C, 0x10); W(TBC + 0x04, 1); W(TBC + 0x50, 0x100);
        W(TBC + 0x18, 0xFFFFFFFF); W(0x39302100, 0xFFFFFFFF);
        t->tick = 1; tick(); t->tick = 0; tick();
        uint32_t c = R(TBC + 0x18), st = R(0x39302100);
        // ready, vblank, FIFO 0 >= threshold, FIFO 0-3 empty (guess)
        if (c != 0x00888911 || st != 0x200) { printf("FAIL tick bits %08x status %x\n", c, st); fails++; }
        W(TBC + 0x04, 2); W(TBC + 0x18, 0xFFFFFFFF); W(0x39302100, 0xFFFFFFFF);
        // the kernel's mask (vblank and FIFO empty): irq until the status is cleared
        W(TBC + 0x14, 0x00888810);
        if (t->irq) { printf("FAIL irq with status clear\n"); fails++; }
        t->tick = 1; tick(); t->tick = 0; tick(); tick();
        if (!t->irq) { printf("FAIL no irq after tick\n"); fails++; }
        c = R(TBC + 0x18) & R(TBC + 0x14);
        W(TBC + 0x18, c); tick();
        if (t->irq) { printf("FAIL irq after clear\n"); fails++; }
        W(TBC + 0x14, 0);
    }

    // ---------------- throughput (no busy, fixed latency) ----------------
    ref_mode = false;
    static const char *spname[3] = {"20 MHz", "25 MHz", "full"};
    for (int sp = 2; sp >= 0; sp--) {
        t->speed = sp;
        p_busy = 0; p_gap = 0; lat_min = lat_max = 10;
        S(STRIDE, 1280 << 16 | 1280); S(SMASK, 0xFFFFFFFF);
        S(MPC, 0x2153); idle();
        op_fill(0x84884608, 0, 0, 1280, 1024, 0, 0x33333333, 0x20102003, 0x2019);
        uint64_t c0 = cyc; idle(); uint64_t cf = cyc - c0;
        check("perf fill");
        op_copy(0x84884648, 0, 0, 1280, 1024, 0, 1280 * 1024, 0xFFFFFFFF, 0xFFFFFFFF, 0x201A);
        c0 = cyc; idle(); uint64_t cc = cyc - c0;
        check("perf copy");
        op_copy(0x84884648, 0, 0, 1280, 1024, 0, 1280 * 1024 + 3, 0xFFFFFFFF, 0x0F0F0F0F, 0x201A);
        c0 = cyc; idle(); uint64_t cm = cyc - c0;
        check("perf copy masked unaligned");
        op_copy(0x84884648, 0, 0, 1276, 512, 4, 0, 0xFFFFFFFF, 0xFFFFFFFF, 0x201A);
        c0 = cyc; idle(); uint64_t ch = cyc - c0;
        check("perf copy in-line overlap");
        S(CMD, 0x84880008); S(XS, 0); S(YS, 0); S(XE, 1000u << 16); S(YE, 300u << 16); S(DST, 0);
        S(FG, 0x77777777); S(DLOOP, 0x20102003); S(MPC, 0x2099);
        c0 = cyc; idle(); uint64_t cv = cyc - c0;
        check("perf vector");
        S(DLOOP, 0x20102006); S(MPC, 0x2099);
        c0 = cyc; idle(); uint64_t cx = cyc - c0;
        check("perf vector xor");
        // 10-pixel vectors from pre-filled FIFO 0 packets (XS YS XE YE DST MPC each);
        // the rate is the difference between two runs, so the final done delay cancels.
        uint64_t vc[2]; int vn[2] = {40, 320};
        S(DLOOP, 0x20102003);
        for (int r = 0; r < 2; r++) {
            W(TBC + 0x04, 2); W(TBC + 0x0C, 0x10);
            for (int i = 0; i < vn[r]; i++) {
                static const int dd[9][2] = {{9,0},{9,3},{9,6},{9,9},{6,9},{3,9},{0,9},{-9,4},{-4,-9}};
                int x0 = 100 + (i % 40) * 25, y0 = 100 + (i / 40) * 25;
                int x1 = x0 + dd[i % 9][0], y1 = y0 + dd[i % 9][1];
                uint32_t v[6][2] = {{0x74, (uint32_t)x0 << 16}, {0x75, (uint32_t)y0 << 16},
                                    {0x76, (uint32_t)x1 << 16}, {0x77, (uint32_t)y1 << 16},
                                    {0x78, (uint32_t)(y0 * 1280 + x0)}, {0x7F, 0x2099}};
                for (auto &e : v) {
                    bus(true, TBC + 0x40, e[0] << 2); bus(true, TBC + 0x40, e[1]);
                    sh[e[0]] = e[1];
                }
                m2_mpc(0x2099);
            }
            c0 = cyc; bus(true, TBC + 0x04, 1); idle(); vc[r] = cyc - c0;
            check("perf 10-pixel vectors");
        }
        W(TBC + 0x04, 2); W(TBC + 0x0C, 0x10); W(TBC + 0x18, 0xFFFFFFFF); m2_int = 0;
        double vclk = (double)(vc[1] - vc[0]) / (vn[1] - vn[0]);
        printf("throughput %s (latency 10, no stalls): fill %.2f px/clk, copy %.2f, masked unaligned copy %.2f, "
               "overlap copy %.2f, vector %.2f, xor vector %.2f; at 50 MHz fill %.2f Mpx/s, 10-px vectors %.1f clk = %.1f Kvec/s\n",
               spname[sp], 1310720.0 / cf, 1310720.0 / cc, 1310720.0 / cm, 1276.0 * 512 / ch, 1001.0 / cv,
               1001.0 / cx, 65.536 / cf * 1e6, vclk, 5e4 / vclk);
    }

    printf("%s (%d failures, %llu cycles)\n", fails ? "FAILED" : "PASS", fails, (unsigned long long)cyc);
    delete t;
    return fails ? 1 : 0;
}
