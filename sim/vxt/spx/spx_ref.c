/* Reference model for vxt_spx_engine: the SPX register, FIFO and drawing
   code of open-simh VAX/vax4xx_ve.c, cut down to what the engine implements
   (no display, Bt459, debug output or event scheduling).

   Original: Copyright (c) 2019, Matt Burke.  Permission notice of the
   original file:

   Permission is hereby granted, free of charge, to any person obtaining a
   copy of this software and associated documentation files (the "Software"),
   to deal in the Software without restriction, including without limitation
   the rights to use, copy, modify, merge, publish, distribute, sublicense,
   and/or sell copies of the Software, and to permit persons to whom the
   Software is furnished to do so, subject to the following conditions:

   The above copyright notice and this permission notice shall be included in
   all copies or substantial portions of the Software.

   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
   THE AUTHOR BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
   IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
   CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

   Changes from the original:
   - an MPC write runs ve_micro_svc at once (originally 200 instructions later);
   - FIFO pointers wrap at FIFO_LEN >> 2 longwords (originally FIFO_LEN, past
     the end of buf);
   - ve_buf is 32 MB so that op addresses past 2.5 MB stay in bounds;
   - ref_drain() is the FIFO packet loop of ve_svc;
   - an unknown MPC entry sets done (cp_int_status bit 1), as the RTL does.
*/

#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "spx_ref.h"

typedef uint32_t uint32;
typedef int32_t int32;
typedef uint8_t uint8;

#define L_BYTE 1
#define L_WORD 2
#define L_LONG 4

#define PUTL(b,x,v)     b[x+3] = (v >> 24) & 0xFF; \
                        b[x+2] = (v >> 16) & 0xFF; \
                        b[x+1] = (v >> 8) & 0xFF; \
                        b[x] = v & 0xFF
#define PUTW(b,x,v)     b[x+1] = (v >> 8) & 0xFF; \
                        b[x] = v & 0xFF
#define GETL(b,x)       ((b[x+3] << 24) | (b[x+2] << 16) | (b[x+1] << 8) | b[x])

#define VE_BXSIZE       1280
#define VE_BYSIZE       2048

#define TBC_CMD_F0EN    0x00000001
#define TBC_CMD_F0DS    0x00000002
#define TBC_CMD_F0OP    0x00000004
#define TBC_CMD_F0IN    0x00000008
#define TBC_CMD_FIFOEN(x)  (TBC_CMD_F0EN << ((x * 5) + ((x == 3) ? 1 : 0)))
#define TBC_CMD_FIFODIS(x) (TBC_CMD_F0DS << ((x * 5) + ((x == 3) ? 1 : 0)))
#define TBC_CMD_FIFOOUT(x) (TBC_CMD_F0OP << ((x * 5) + ((x == 3) ? 1 : 0)))
#define TBC_CMD_FIFOIN(x)  (TBC_CMD_F0IN << ((x * 5) + ((x == 3) ? 1 : 0)))
#define TBC_CMD_STRW    0x40000000
#define TBC_CMD_STRR    0x80000000
#define TBC_CSR_F0DR    0x00100000
#define TBC_CSR_F0EN    0x00010000
#define TBC_CSR_FIFODIR(x) (TBC_CSR_F0DR << x)
#define TBC_CSR_FIFOEN(x)  (TBC_CSR_F0EN << x)
#define TBC_CSR_STRDIR   0x00000400
#define TBC_CSR_STRSTAT  0x00000800

#define GET_FIFO(x)     ((x >> 3) - 2)
#define FIFO_LEN        0x4000

struct fifo_reg_t {
    uint32 buf[FIFO_LEN >> 2];
    uint32 put_ptr, get_ptr, count, threshold, semaphore;
};

static uint32 cp_fb_format, cp_int_status, cp_int_mask, gf_fb_format;
static uint32 spx_xstart, spx_ystart, spx_xend, spx_yend, spx_dstpix, spx_srcpix;
static uint32 spx_fg, spx_cmd, spx_rmask, spx_wmask, spx_smask, spx_dmask;
static uint32 spx_strx, spx_stry, spx_destloop, spx_upc, spx_status, tbc_csr;
static struct fifo_reg_t tbc_fifo[4];
uint8 *ve_buf = NULL;
uint32 ref_unknown_mpc = 0;

static void ve_put_fifo (uint32 id, uint32 data)
{
if (tbc_fifo[id].count > 0) {
    tbc_fifo[id].buf[tbc_fifo[id].put_ptr++] = data;
    if (tbc_fifo[id].put_ptr == (FIFO_LEN >> 2))
        tbc_fifo[id].put_ptr = 0;
    tbc_fifo[id].count = tbc_fifo[id].count - 4;
    }
}

static void ve_get_fifo (uint32 id, uint32 *data)
{
if (tbc_fifo[id].count < FIFO_LEN) {
    *data = tbc_fifo[id].buf[tbc_fifo[id].get_ptr++];
    if (tbc_fifo[id].get_ptr == (FIFO_LEN >> 2))
        tbc_fifo[id].get_ptr = 0;
    tbc_fifo[id].count = tbc_fifo[id].count + 4;
    }
else
    *data = 0;
}

static void ve_clear_fifo (uint32 id)
{
tbc_fifo[id].put_ptr = 0;
tbc_fifo[id].get_ptr = 0;
tbc_fifo[id].count = FIFO_LEN;
}

static void ve_micro_svc (void);

static int32 tbc_rd (int32 rg)
{
uint32 data = 0;
switch (rg) {
    case 0x0: data = tbc_csr; break;
    case 0x4: data = cp_fb_format; break;
    case 0x5: data = cp_int_mask; break;
    case 0x6: data = cp_int_status; break;
    case 0x8: data = gf_fb_format; break;
    case 0x10: case 0x18: case 0x20: case 0x28:
        ve_get_fifo (GET_FIFO(rg), &data);
        break;
    case 0x11: case 0x19: case 0x21: case 0x29:
        data = tbc_fifo[GET_FIFO(rg)].put_ptr; break;
    case 0x12: case 0x1A: case 0x22: case 0x2A:
        data = tbc_fifo[GET_FIFO(rg)].get_ptr; break;
    case 0x13: case 0x1B: case 0x23: case 0x2B:
        data = tbc_fifo[GET_FIFO(rg)].count; break;
    case 0x14: case 0x1C: case 0x24: case 0x2C:
        data = tbc_fifo[GET_FIFO(rg)].threshold; break;
    default: break;
    }
return data;
}

static void tbc_wr (int32 rg, int32 val, int32 lnt)
{
uint32 i;
(void)lnt;
switch (rg) {
    case 0x1:
        for (i = 0; i < 4; i++) {
            if (val & TBC_CMD_FIFOEN(i))
                tbc_csr |= TBC_CSR_FIFOEN(i);
            else if (val & TBC_CMD_FIFODIS(i))
                tbc_csr &= ~TBC_CSR_FIFOEN(i);
            if (val & TBC_CMD_FIFOOUT(i))
                tbc_csr |= TBC_CSR_FIFODIR(i);
            else if (val & TBC_CMD_FIFOIN(i))
                tbc_csr &= ~TBC_CSR_FIFODIR(i);
            }
        if (val & 0x800000)
            tbc_csr = (tbc_csr & ~0x3) | ((val >> 21) & 0x3);
        if (val & 0x4000000)
            tbc_csr = (tbc_csr & ~0x300) | ((val >> 16) & 0x300);
        if (val & TBC_CMD_STRW) {
            tbc_csr |= TBC_CSR_STRDIR;
            tbc_csr |= TBC_CSR_STRSTAT;
            }
        else if (val & TBC_CMD_STRR) {
            tbc_csr &= ~TBC_CSR_STRDIR;
            tbc_csr |= TBC_CSR_STRSTAT;
            }
        else {
            tbc_csr &= ~TBC_CSR_STRDIR;
            tbc_csr &= ~TBC_CSR_STRSTAT;
            }
        break;
    case 0x3:
        if (val & 0x10) {
            for (i = 0; i < 4; i++)
                ve_clear_fifo (i);
            }
        else if (val & 0x1) ve_clear_fifo (0);
        else if (val & 0x2) ve_clear_fifo (1);
        else if (val & 0x4) ve_clear_fifo (2);
        else if (val & 0x8) ve_clear_fifo (3);
        break;
    case 0x4: cp_fb_format = val; break;
    case 0x5: cp_int_mask = val; break;
    case 0x6: cp_int_status = (cp_int_status & ~val); break;
    case 0x8: gf_fb_format = val; break;
    case 0x10: case 0x18: case 0x20: case 0x28:
        ve_put_fifo (GET_FIFO(rg), val);
        break;
    case 0x11: case 0x19: case 0x21: case 0x29:
        tbc_fifo[GET_FIFO(rg)].put_ptr = val; break;
    case 0x13: case 0x1B: case 0x23: case 0x2B:
        tbc_fifo[GET_FIFO(rg)].count = val; break;
    case 0x14: case 0x1C: case 0x24: case 0x2C:
        tbc_fifo[GET_FIFO(rg)].threshold = val; break;
    case 0x15: case 0x1D: case 0x25: case 0x2D:
        tbc_fifo[GET_FIFO(rg)].semaphore = val; break;
    default: break;
    }
}

static void scn_wr (int32 rg, int32 val, int32 lnt)
{
(void)lnt;
switch (rg) {
    case 0x40: spx_status = (spx_status & ~val); break;
    case 0x7F: spx_upc = val & 0xFFFF; ve_micro_svc (); break;
    case 0x7B: spx_cmd = val; break;
    case 0xF4: case 0x74: spx_xstart = val; break;
    case 0xF5: case 0x75: spx_ystart = val; break;
    case 0xF6: case 0x76: spx_xend = val; break;
    case 0xF7: case 0x77: spx_yend = val; break;
    case 0x78: spx_dstpix = val; break;
    case 0x79: spx_srcpix = val; break;
    case 0x7C: spx_smask = val; break;
    case 0x7D: spx_dmask = val; break;
    case 0xD8: case 0x98: spx_fg = val; break;
    case 0x9C: spx_destloop = val; break;
    default: break;
    }
}

static void spx_fill_rect (void)
{
uint32 xstart, xend, ystart, yend, dstpix, x, y;
xstart = (spx_xstart >> 16);
ystart = (spx_ystart >> 16);
xend = (spx_xend >> 16);
yend = (spx_yend >> 16);
if (spx_cmd & 0x400)
    dstpix = 0;
else
    dstpix = spx_dstpix & 0xFFFFFF;
if (xend > VE_BXSIZE) xend = VE_BXSIZE;
if (yend > VE_BYSIZE) yend = VE_BYSIZE;
if ((spx_destloop & 0xFFFF) != 0x2006) {
    for (y = ystart; y < yend; y++)
        for (x = xstart; x < xend; x++)
            ve_buf[((y * 1280) + x + dstpix)] = (spx_fg & 0xFF);
    }
cp_int_status |= 0x2;
}

static void spx_copy_rect (void)
{
uint32 xstart, xend, ystart, yend, srcpix, dstpix, x, y;
xstart = (spx_xstart >> 16);
ystart = (spx_ystart >> 16);
xend = (spx_xend >> 16);
yend = (spx_yend >> 16);
srcpix = spx_srcpix & 0xFFFFFF;
if (spx_cmd & 0x400)
    dstpix = 0;
else
    dstpix = spx_dstpix & 0xFFFFFF;
if (xend > VE_BXSIZE) xend = VE_BXSIZE;
if (yend > VE_BYSIZE) yend = VE_BYSIZE;
for (y = ystart; y < yend; y++)
    for (x = xstart; x < xend; x++)
        ve_buf[((y * 1280) + x + dstpix)] =
            (ve_buf[((y * 1280) + x + dstpix)] & ~spx_dmask) |
            (ve_buf[(((y - ystart) * 1280) + (x - xstart) + srcpix)] & spx_smask);
cp_int_status |= 0x2;
}

static void spx_stream_data (void)
{
uint32 xstart, xend, ystart, yend, dstpix, data, i;
xstart = (spx_xstart >> 16);
ystart = (spx_ystart >> 16);
xend = (spx_xend >> 16);
yend = (spx_yend >> 16);
if (spx_cmd & 0x400)
    dstpix = 0;
else
    dstpix = spx_dstpix & 0xFFFFFF;
spx_strx = xstart;
spx_stry = ystart;
if (tbc_csr & TBC_CSR_STRDIR) {
    while (tbc_fifo[0].count < FIFO_LEN) {
        ve_get_fifo (0, &data);
        for (i = 0; i < 4; i++) {
            ve_buf[((spx_stry * 1280) + spx_strx + dstpix)] = ((data >> (i << 3)) & 0xFF);
            spx_strx++;
            if (spx_strx > xend) {
                spx_strx = xstart;
                spx_stry++;
                }
            if (spx_stry > yend) {
                cp_int_status |= 0x2;
                spx_status |= 0x100;
                tbc_csr &= ~TBC_CSR_STRSTAT;
                return;
                }
            }
        }
    }
else {
    while (tbc_fifo[0].count > 0) {
        data = 0;
        for (i = 0; i < 4; i++) {
            if (spx_strx > xend) {
                spx_strx = xstart;
                spx_stry++;
                }
            if (spx_stry > yend) break;
            data |= (((ve_buf[((spx_stry * 1280) + spx_strx + dstpix)]) & spx_rmask & 0xFF) << (i << 3));
            spx_strx++;
            if (spx_stry > yend) {
                cp_int_status |= 0x2;
                return;
                }
            }
        ve_put_fifo (0, data);
        }
    }
}

static void ve_micro_svc (void)
{
switch (spx_upc) {
    case 0x23AE: case 0x2019: spx_fill_rect (); break;
    case 0x1F: case 0x239C: case 0x23A2: case 0x53: spx_stream_data (); break;
    case 0x23CB: case 0xA9: spx_copy_rect (); break;
    case 0x2153: break;
    default: ref_unknown_mpc++; cp_int_status |= 0x2; break;   /* RTL: UNKNOWN_DONE */
    }
}

void ref_drain (void)
{
uint32 i, rg, val;
for (i = 0; i < 4; i++) {
    if (tbc_csr & TBC_CSR_FIFOEN(i)) {
        if ((tbc_fifo[i].count & 1) == 0) {
            while (tbc_fifo[i].count < FIFO_LEN) {
                if ((tbc_csr & TBC_CSR_STRSTAT) == 0) {
                    ve_get_fifo (i, &rg);
                    switch ((rg >> 20) & 0x3) {
                        case 0:
                        case 1:
                            rg = (rg >> 2) & 0xFF;
                            ve_get_fifo (i, &val);
                            scn_wr (rg, val, L_LONG);
                            break;
                        case 2:
                            rg = (rg >> 2) & 0xFF;
                            ve_get_fifo (i, &val);
                            tbc_wr (rg, val, L_LONG);
                            break;
                        }
                    }
                else
                    return;     /* the original spins here */
                }
            }
        }
    }
}

void ref_reset (void)
{
uint32 i;
if (ve_buf == NULL)
    ve_buf = (uint8 *) calloc (REF_BUFSIZE, 1);
cp_fb_format = cp_int_status = cp_int_mask = gf_fb_format = 0;
spx_xstart = spx_ystart = spx_xend = spx_yend = spx_dstpix = spx_srcpix = 0;
spx_fg = spx_cmd = spx_rmask = spx_wmask = spx_smask = spx_dmask = 0;
spx_strx = spx_stry = spx_destloop = spx_status = tbc_csr = 0;
for (i = 0; i < 4; i++)
    ve_clear_fifo (i);
}

uint32 ref_rd (uint32 pa)
{
int32 rg = ((pa - 0x38000000) >> 2);
if (pa >= 0x39bc0000)
    return 0xC0000202;
if (pa >= 0x39b20000) {
    rg = rg & 0xFFF;
    if (pa >= 0x39b21000) return 0;
    return tbc_fifo[0].buf[rg];
    }
if (pa >= 0x39b00000)
    return tbc_rd (rg & 0xFF);
if ((pa & 0xFF000000) >= 0x39000000) {
    rg = rg & 0xFF;
    if ((pa & 0xFF00FFFF) > 0x39003000) return 0;
    if ((pa & 0xFF00FFFF) > 0x39002000 && rg == 0x40) return spx_status;
    return 0;
    }
rg = pa & 0x3FFFFF;
return (GETL (ve_buf, rg) & spx_rmask);
}

void ref_wr (uint32 pa, uint32 val, int lnt)
{
int32 rg = ((pa - 0x38000000) >> 2);
if (pa >= 0x39b20000) {
    rg = rg & 0xFFF;
    if (pa < 0x39b21000)
        tbc_fifo[0].buf[rg] = val;
    return;
    }
if (pa >= 0x39b10000)
    return;
if (pa >= 0x39b00000) {
    tbc_wr (rg & 0xFF, val, lnt);
    return;
    }
if (pa >= 0x39300000) {
    rg = rg & 0xFF;
    if (pa > 0x39303000) {
        if (rg == 0x5C) spx_wmask = val;
        if (rg == 0x5D) spx_rmask = val;
        }
    else
        scn_wr (rg, val, lnt);
    return;
    }
if (pa >= 0x39000000) {
    scn_wr (rg & 0xFF, val, lnt);
    return;
    }
rg = pa & 0x3FFFFF;
/* the plane write mask is a per-bit write enable: masked planes keep their value */
for (int i = 0; i < lnt; i++) {
    uint32 a = (pa & 3) + i;
    uint8 m = (uint8)(spx_wmask >> (8 * a)), v = (uint8)(val >> (8 * i));
    ve_buf[rg + i] = (ve_buf[rg + i] & ~m) | (v & m);
    }
}

uint32 ref_cp_int_status (void) { return cp_int_status; }
uint32 ref_status (void) { return spx_status; }
uint32 ref_csr (void) { return tbc_csr; }
uint32 ref_fifo_count (int i) { return tbc_fifo[i].count; }
