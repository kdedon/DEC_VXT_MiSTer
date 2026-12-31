# Verilator unit test for rtl/vxt/vxt_sgec.v:  make -C sim/vxt/sgec run
# override for another host, e.g. make TASKSET= JOBS=4 run
NICE    ?= nice -n 15
TASKSET ?= taskset -c 0,1
JOBS    ?= 2

obj/Vvxt_sgec: ../../../rtl/vxt/vxt_sgec.v tb_sgec.cpp
	$(NICE) $(TASKSET) verilator --cc --exe --build -j $(JOBS) -O2 -Wall -Wno-UNUSEDSIGNAL \
	  --top-module vxt_sgec -GREV=5\'d1 -Mdir obj ../../../rtl/vxt/vxt_sgec.v tb_sgec.cpp \
	  -CFLAGS "-O1 -w" -o Vvxt_sgec

run: obj/Vvxt_sgec
	timeout 120 ./obj/Vvxt_sgec

clean:
	rm -rf obj

.PHONY: run clean
