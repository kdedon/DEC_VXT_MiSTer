#!/bin/sh
# Build and run the vxt_sysmap unit test (Verilator).
set -e
cd "$(dirname "$0")"
nice -n 15 verilator --cc --exe --build -j 4 -O2 -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	--top-module vxt_sysmap -Mdir obj ../../../rtl/vxt/vxt_sysmap.v tb_sysmap.cpp -CFLAGS "-O1" -o Vvxt_sysmap
timeout 600 ./obj/Vvxt_sysmap
