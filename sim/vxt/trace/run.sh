#!/bin/bash
# Build and run the vxt_trace unit test (Verilator).
set -e -o pipefail
cd "$(dirname "$0")"
nice -n 15 verilator --cc --exe --build -j 4 -O2 -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	-GAW=4 --top-module vxt_trace -Mdir obj ../../../rtl/vxt/vxt_trace.v tb_trace.cpp \
	-CFLAGS "-O1" -o Vvxt_trace
timeout 600 ./obj/Vvxt_trace | tee obj/run.log
grep -q '^PASS' obj/run.log
