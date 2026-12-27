# LK201 bench: keyboard ROM (user supplied) on the 8051 model.
#   make          power-up report and commands
#   make cells    plus the full matrix sweep, checked against the reference map
#   make fn       PS/2 path: F12 and the Fn layer (ps2_lk201)
#   make common   LEDs, keyclick, bell (checked)
#   make lk401    LK401 ROM: power-up, ID, extra keys, common, fn (checked)
#   make cells401 LK401 sweep after E9, checked against the ROM's key table
VERILATOR ?= verilator
# a failing sim fails the target, not only the grep after tee
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c
ROOT := ../..
# BLAZE: a checkout holding the keyboard ROMs (not part of this repository)
BLAZE ?= $(error set BLAZE)
KROM ?= $(BLAZE)/crates/lk201/src/hardware/23-004M2-00.BIN
KROM401 ?= $(BLAZE)/crates/lk201/src/hardware/23-LK401.BIN
SRCS := $(ROOT)/rtl/mcs51/mcs51_tmr.sv $(ROOT)/rtl/mcs51/mcs51_uart.sv $(ROOT)/rtl/mcs51/mcs51.sv $(ROOT)/rtl/lk201/lk201.sv $(ROOT)/rtl/lk201/ps2_lk201.sv tb_lk201.sv
.PHONY: run cells fn common lk401 cells401
run: obj_dir/Vtb_lk201 obj_dir/krom.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom.hex | tee run.log
cells: obj_dir/Vtb_lk201 obj_dir/krom.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom.hex +cells | tee run.log
	python3 -I check_map.py run.log $(BLAZE)/crates/lk201/src/hardware/lk201.rs
fn: obj_dir/Vtb_lk201 obj_dir/krom.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom.hex +fn | tee fn.log
	grep -q '^FN PASS' fn.log
common: obj_dir/Vtb_lk201 obj_dir/krom.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom.hex +common | tee common.log
	grep -q '^COMMON PASS' common.log
lk401: obj_dir/Vtb_lk201 obj_dir/krom401.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom401.hex +lk401 +ext +common | tee lk401.log
	grep -q '^POWERUP.* 01 00 00 00$$' lk401.log && grep -q '^FD -> 01 00 00 00$$' lk401.log
	grep -q '^EXT PASS' lk401.log && grep -q '^COMMON PASS' lk401.log
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom401.hex +lk401 +e9 +fn | tee fn401.log
	grep -q '^FN PASS' fn401.log
cells401: obj_dir/Vtb_lk201 obj_dir/krom401.hex
	nice -n 15 ./obj_dir/Vtb_lk201 +rom=obj_dir/krom401.hex +lk401 +e9 +cells | tee run401.log
	python3 -I check401.py run401.log $(KROM401)
obj_dir/Vtb_lk201: $(SRCS)
	$(VERILATOR) --binary --timing --timescale 1ps/1ps -O3 -j 4 --top-module tb_lk201 -I$(ROOT)/rtl/lk201 -Wno-fatal -Wno-lint -Wno-style --Mdir obj_dir $(SRCS) > build.log 2>&1 || (tail -30 build.log; false)
obj_dir/krom.hex: $(KROM)
	@mkdir -p obj_dir
	python3 -I mkhex.py $< $@
obj_dir/krom401.hex: $(KROM401)
	@mkdir -p obj_dir
	python3 -I mkhex.py $< $@
