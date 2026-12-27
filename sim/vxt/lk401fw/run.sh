#!/bin/bash
# vxt_kbd401 with the LK401 ROM (not in this repository):
#   KROM=<23-LK401.BIN> sim/vxt/lk401fw/run.sh
#   or BLAZE=<checkout> with the ROM at crates/lk201/src/hardware/23-LK401.BIN
set -e -o pipefail
cd "$(dirname "$0")"
KROM=${KROM:-$BLAZE/crates/lk201/src/hardware/23-LK401.BIN}
[ -f "$KROM" ] || { echo "set KROM or BLAZE"; exit 1; }
R=../../../rtl
nice -n 15 verilator --binary --timing -j 4 -O3 -Wno-fatal -Wno-lint -Wno-style \
	--top-module tb_kbd401 -I$R/lk201 -Mdir obj \
	$R/mcs51/mcs51_tmr.sv $R/mcs51/mcs51_uart.sv $R/mcs51/mcs51.sv $R/lk201/lk201.sv \
	$R/lk201/ps2_lk201.sv $R/vxt/vxt_kbd401.v tb_kbd401.sv > obj.log 2>&1 || { tail -30 obj.log; exit 1; }
timeout 1200 nice -n 15 ./obj/Vtb_kbd401 +rom="$KROM" | tee run.log
grep -q '^PASS' run.log
