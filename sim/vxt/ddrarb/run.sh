#!/bin/bash
# vxt_ddr_arb reset recovery against the DDRAM model.
set -e -o pipefail
cd "$(dirname "$0")"
nice -n 15 verilator --binary -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD --top-module tb_ddrarb \
  -Mdir obj tb_ddrarb.v ../sys/ddr_model.v ../../../rtl/vxt/vxt_ddr_arb.v
timeout 60 ./obj/Vtb_ddrarb | tee obj/run.log
grep -q '^PASS' obj/run.log
