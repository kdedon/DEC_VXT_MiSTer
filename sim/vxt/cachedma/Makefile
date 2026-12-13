# Random DMA/CPU traffic through vax_cpuport, vxt_io's memory port and
# vax_cache, checked against a reference memory:
#   make -C sim/vxt/cachedma run [SEEDS="1 2 3"] [CYCLES=5000000] [DIS=0]
R = ../../../rtl
# CACHE_V/IO_V/OBJ: build against a modified copy (mutation checks)
CACHE_V ?= $(R)/mister/vax_cache.v
IO_V    ?= $(R)/vxt/vxt_io.v
OBJ     ?= obj
SRC = $(CACHE_V) $(IO_V) $(R)/mister/vax_cpuport.v \
      $(addprefix $(R)/vxt/,vxt_sysmap.v vxt_qsc.v vxt_lpt.v vxt_bt459.v \
        vxt_mfb.v vxt_trace.v vxt_spx.v vxt_spx_stub.v vxt_spx_engine.v vxt_spx_mem.v \
        vxt_spx_wlog.v vxt_vid_sync.v vxt_ddr_arb.v) \
      stubs.v tb_cd.v
SEEDS  ?= 1 2 3 4
CYCLES ?= 5000000
DIS    ?= 0

$(OBJ)/Vtb_cd: $(SRC) tb_cd.cpp
	nice -n 15 verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH \
	  -Wno-TIMESCALEMOD -Wno-MULTITOP --top-module tb_cd -Mdir $(OBJ) $(SRC) $(CURDIR)/tb_cd.cpp \
	  -CFLAGS "-O2 -w" -o Vtb_cd

run: $(OBJ)/Vtb_cd
	@for s in $(SEEDS); do $(OBJ)/Vtb_cd seed=$$s cycles=$(CYCLES) dis=$(DIS) || exit 1; done

clean:
	rm -rf obj

.PHONY: run clean
