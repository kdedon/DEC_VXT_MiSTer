#!/bin/sh
# Build and run the vxt_lk401 unit test (Verilator).
set -e
cd "$(dirname "$0")"
nice -n 15 verilator --binary --timing -j 4 -Wno-fatal -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	--top-module tb_lk401 -Mdir obj ../../../rtl/vxt/vxt_ser.v ../../../rtl/vxt/vxt_lk401.v \
	tb_lk401.sv -o Vtb_lk401 > obj.log 2>&1 || { cat obj.log; exit 1; }
timeout 600 ./obj/Vtb_lk401
