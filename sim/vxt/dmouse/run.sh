#!/bin/bash
# Build and run the vxt_dmouse unit test (Verilator).
set -e -o pipefail
cd "$(dirname "$0")"
nice -n 15 verilator --binary --timing -j 4 -Wno-fatal -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	--top-module tb_dmouse -Mdir obj ../../../rtl/vxt/vxt_ser.v ../../../rtl/vxt/vxt_dmouse.v \
	tb_dmouse.sv -o Vtb_dmouse > obj.log 2>&1 || { cat obj.log; exit 1; }
timeout 600 ./obj/Vtb_dmouse | tee obj/run.log
grep -q '^PASS' obj/run.log
