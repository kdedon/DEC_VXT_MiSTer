# Verilator unit test for rtl/vxt/vxt_sgec.v:  make -C sim/vxt/sgec run
obj/Vvxt_sgec: ../../../rtl/vxt/vxt_sgec.v tb_sgec.cpp
	nice -n 15 taskset -c 0,1 verilator --cc --exe --build -j 2 -O2 -Wall -Wno-UNUSEDSIGNAL \
	  --top-module vxt_sgec -Mdir obj ../../../rtl/vxt/vxt_sgec.v tb_sgec.cpp \
	  -CFLAGS "-O1 -w" -o Vvxt_sgec

run: obj/Vvxt_sgec
	timeout 120 ./obj/Vvxt_sgec

clean:
	rm -rf obj

.PHONY: run clean
