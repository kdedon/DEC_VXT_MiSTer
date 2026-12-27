#!/bin/bash
# Build and run the vxt_spx_engine bench (ROM vectors, reference and ROM-semantics models).
set -e -o pipefail
cd "$(dirname "$0")"
mkdir -p obj
python3 -I gen_rom_vectors.py rom_vectors.json > obj/rom_vectors.inc
nice -n 15 verilator --cc --exe --build -j 4 -O2 -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL \
	--top-module vxt_spx_engine -GSPX_DEBUG=1 -Mdir obj ../../../rtl/vxt/vxt_spx_engine.v \
	tb_spx.cpp spx_ref.c -CFLAGS "-O2 -I$(pwd)/obj" -o Vvxt_spx_engine
timeout 1200 nice -n 15 ./obj/Vvxt_spx_engine "$@" | tee obj/run.log
grep -q '^PASS' obj/run.log
