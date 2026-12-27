# vt-net serial ring benches:  make -C sim/vtnet
#   ring   the ring engine against a scripted vt-netd (one 4 KB port)
#   vtnet  QSC channel A through vxt_vtnet
VERILATOR ?= verilator
# a failing sim fails the target, not only the grep after tee
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c
VFLAGS := --binary --timing --timescale 1ns/1ps -O2 -Wno-fatal -Wno-lint -Wno-style
RTL := ../../rtl

.PHONY: all ring vtnet clean
all: ring vtnet

ring: obj_ring/Vtb_ring
	nice -n 15 ./obj_ring/Vtb_ring | tee ring.log
	@grep -q '^PASS' ring.log && echo "ring: PASS"

obj_ring/Vtb_ring: $(RTL)/vtnet/mstr_serial_ring.sv tb_ring.sv
	nice -n 15 $(VERILATOR) $(VFLAGS) --Mdir obj_ring --top-module tb_ring -GN=1 -GSZ=2 $^ > build_ring.log 2>&1 || (tail -30 build_ring.log; false)

vtnet: obj_vtnet/Vtb_vtnet
	nice -n 15 ./obj_vtnet/Vtb_vtnet | tee vtnet.log
	@grep -q '^PASS' vtnet.log && echo "vtnet: PASS"

obj_vtnet/Vtb_vtnet: $(RTL)/vtnet/mstr_serial_ring.sv $(RTL)/vxt/vxt_vtnet.v $(RTL)/vxt/vxt_qsc.v $(RTL)/mister/vax_uart.v tb_vtnet.sv
	nice -n 15 $(VERILATOR) $(VFLAGS) --Mdir obj_vtnet --top-module tb_vtnet $^ > build_vtnet.log 2>&1 || (tail -30 build_vtnet.log; false)

clean:
	rm -rf obj_ring obj_vtnet *.log
