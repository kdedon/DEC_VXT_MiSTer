# Verilator unit test for rtl/vxt/vxt_netring.v:  make -C sim/vxt/netring run
# frames from the ring one byte per clock, not at line rate
# override for another host, e.g. make TASKSET= JOBS=4 run
NICE    ?= nice -n 15
TASKSET ?= taskset -c 0,1
JOBS    ?= 2

obj/Vvxt_netring: ../../../rtl/vxt/vxt_netring.v tb_netring.cpp
	$(NICE) $(TASKSET) verilator --cc --exe --build -j $(JOBS) -O2 -Wall \
	  --top-module vxt_netring -GPOLL_CYCLES=50 -GBYTE_CYCLES=6\'d1 -Mdir obj \
	  ../../../rtl/vxt/vxt_netring.v tb_netring.cpp \
	  -CFLAGS "-O1 -w" -o Vvxt_netring

run: obj/Vvxt_netring
	timeout 120 ./obj/Vvxt_netring

clean:
	rm -rf obj

.PHONY: run clean
