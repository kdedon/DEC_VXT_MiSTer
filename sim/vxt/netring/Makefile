# Verilator unit test for rtl/vxt/vxt_netring.v:  make -C sim/vxt/netring run
obj/Vvxt_netring: ../../../rtl/vxt/vxt_netring.v tb_netring.cpp
	nice -n 15 taskset -c 0,1 verilator --cc --exe --build -j 2 -O2 -Wall \
	  --top-module vxt_netring -GPOLL_CYCLES=50 -Mdir obj \
	  ../../../rtl/vxt/vxt_netring.v tb_netring.cpp \
	  -CFLAGS "-O1 -w" -o Vvxt_netring

run: obj/Vvxt_netring
	timeout 120 ./obj/Vvxt_netring

clean:
	rm -rf obj

.PHONY: run clean
