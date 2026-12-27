#!/bin/bash
# Build and run the vxt_qsc unit test (Verilator).
set -e -o pipefail
cd "$(dirname "$0")"
nice -n 15 verilator --cc --exe --build -j 4 -O2 -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	--top-module vxt_qsc -Mdir obj ../../../rtl/vxt/vxt_qsc.v tb_qsc.cpp -CFLAGS "-O1" -o Vvxt_qsc
timeout 600 ./obj/Vvxt_qsc | tee obj/run.log
grep -q '^PASS' obj/run.log
