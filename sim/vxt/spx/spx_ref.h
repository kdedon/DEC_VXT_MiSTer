/* Reference model of the SPX drawing core, from open-simh vax4xx_ve.c (licence in spx_ref.c). */
#ifndef SPX_REF_H
#define SPX_REF_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
#define REF_BUFSIZE 0x2000000
extern uint8_t *ve_buf;
extern uint32_t ref_unknown_mpc;
void ref_reset(void);
void ref_drain(void);
uint32_t ref_rd(uint32_t pa);
void ref_wr(uint32_t pa, uint32_t val, int lnt);
uint32_t ref_cp_int_status(void);
uint32_t ref_status(void);
uint32_t ref_csr(void);
uint32_t ref_fifo_count(int i);
#ifdef __cplusplus
}
#endif
#endif
