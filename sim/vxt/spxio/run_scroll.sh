#!/bin/bash
# vxt_io with the SPX engine: the X server's FIFO stream through the CPU bus.
set -e -o pipefail
cd "$(dirname "$0")"
V=../../../rtl/vxt
nice -n 15 verilator --binary -j 4 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD --top-module tb_spxscroll \
  -Mdir obj_scroll tb_spxscroll.v ../sys/ddr_model.v $V/vxt_sysmap.v $V/vxt_qsc.v $V/vxt_ser.v \
  $V/vxt_dmouse.v $V/vxt_sgec.v $V/vxt_netring.v $V/vxt_bt459.v $V/vxt_vid_sync.v $V/vxt_video.v \
  $V/vxt_mfb.v $V/vxt_trace.v $V/vxt_lpt.v $V/vxt_ddr_arb.v $V/vxt_spx_mem.v $V/vxt_spx_stub.v \
  $V/vxt_spx_engine.v $V/vxt_spx_wlog.v $V/vxt_spx.v $V/vxt_io.v $V/vxt_vid_variant.v
timeout 600 nice -n 15 ./obj_scroll/Vtb_spxscroll "$@" | tee obj_scroll/run.log
grep -q '^PASS scroll' obj_scroll/run.log
