#!/bin/bash
# vxt_spx_engine -> vxt_spx_mem -> vxt_ddr_arb -> DDRAM model (run from sim/)
set -e -o pipefail
verilator --binary -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD --top-module tb_spxmem \
  -Mdir obj_spxmem vxt/spxmem/tb_spxmem.v ../rtl/vxt/vxt_spx_engine.v \
  ../rtl/vxt/vxt_spx_mem.v ../rtl/vxt/vxt_ddr_arb.v vxt/sys/ddr_model.v
obj_spxmem/Vtb_spxmem | tee obj_spxmem/run.log
grep -q '^PASS' obj_spxmem/run.log
# video fetch: a burst abandoned mid-read, then a burst elsewhere
verilator --binary -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD --top-module tb_vdrop \
  -Mdir obj_vdrop vxt/spxmem/tb_vdrop.v ../rtl/vxt/vxt_spx_mem.v ../rtl/vxt/vxt_ddr_arb.v \
  vxt/sys/ddr_model.v
obj_vdrop/Vtb_vdrop | tee obj_vdrop/run.log
grep -q '^PASS' obj_vdrop/run.log
