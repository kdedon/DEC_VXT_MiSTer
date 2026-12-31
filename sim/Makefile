# Verilator simulations (run from the project root).
#
# The VXT 2000 system (sim/vxt/sys): vax_system, the SDRAM model, the boot
# ROM downloaded as Main does it:
#   make -C sim vxt
#   sim/obj_vxt/Vtb_vxt +rom=<vxt_rom_v1.5.bin> [+mem=0..7] [+gfx] [+test] ...
# (options in sim/vxt/sys/tb_vxt.cpp)
MISTER = vax_uart.v vax_kbd.v vax_msg.v vax_selftest.v net_mac.v \
         vax_sdram.v vax_cache.v vax_cpuport.v vax_core.v vax_system.v
VXT = vxt_sysmap.v vxt_qsc.v vxt_ser.v vxt_kbd401.v vxt_dmouse.v vxt_sgec.v vxt_netring.v vxt_bt459.v vxt_vid_sync.v \
      vxt_video.v vxt_mfb.v vxt_trace.v vxt_lpt.v vxt_ddr_arb.v vxt_spx_mem.v vxt_spx_stub.v vxt_spx_engine.v vxt_spx_wlog.v vxt_spx.v vxt_io.v vxt_vtnet.v
RVAX = div.v ucode.v intrpt.v intclk.v constx.v consrx.v cons86.v console.v mmu.v \
       argdecode.v alu.v vcache.v decunit.v fpunit.v cmdecode.v cpu.v
SRC = $(addprefix ../rtl/,$(RVAX)) $(addprefix ../rtl/mister/,$(MISTER)) \
      $(addprefix ../rtl/vxt/,$(VXT)) sdram_model.v vxt/sys/ddr_model.v vxt/sys/tb_vxt.v \
      ../rtl/vtnet/mstr_serial_ring.sv $(LK)
LK = $(addprefix ../rtl/mcs51/,mcs51_tmr.sv mcs51_uart.sv mcs51.sv) \
     $(addprefix ../rtl/lk201/,lk201.sv ps2_lk201.sv)

obj_vxt/Vtb_vxt: $(SRC) vxt/sys/tb_vxt.cpp
	verilator --cc --exe --build -j 4 -O3 --x-assign fast --x-initial fast \
	  -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD -DMISTER -DCLKPERBIT=16 -DCACHEIDX=10 \
	  --public-flat-rw -I../rtl -I../rtl/lk201 --top-module tb_vxt -Mdir obj_vxt $(SRC) \
	  vxt/sys/tb_vxt.cpp -CFLAGS "-O2 -w" -o Vtb_vxt

vxt: obj_vxt/Vtb_vxt

# the same with Verilator save/restore (+save, +restore in tb_vxt.cpp)
obj_vxts/Vtb_vxt: $(SRC) vxt/sys/tb_vxt.cpp
	verilator --cc --exe --build -j 4 -O3 --x-assign fast --x-initial fast --savable \
	  -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD -DMISTER -DCLKPERBIT=16 -DCACHEIDX=10 \
	  --public-flat-rw -I../rtl -I../rtl/lk201 --top-module tb_vxt -Mdir obj_vxts $(SRC) \
	  vxt/sys/tb_vxt.cpp -CFLAGS "-O2 -w -DSAVABLE" -o Vtb_vxt

vxts: obj_vxts/Vtb_vxt

# CPU-level test bench (cpu, vcache, mmu, plain memory) for tests/mmu
CPUTB = $(addprefix ../rtl/,$(RVAX)) cpu_tb/vax_sbi.v cpu_tb/vax_uba.v \
        cpu_tb/vax_mba.v \
        cpu_tb/vax_rp07.v cpu_tb/vax_io.v cpu_tb/ubdev.v cpu_tb/tb_cpu.v

cputb: obj_cpu/Vtb_cpu

# strings interrupted again 0 to 150 clocks after each resume with PSL<FPD>:
# fails if one resumes without a step (FPDIRQ of cpu_tb/tb_cpu.cpp); wants REFSIM
strstep: obj_cpu/Vtb_cpu
	cd .. && FPDIRQ=0:150 python3 tests/mmu/run.py tests/mmu/t143_strstep.s
.PHONY: strstep

obj_cpu/Vtb_cpu: $(CPUTB) cpu_tb/tb_cpu.cpp hpsdisk.h
	verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  -DMISTER -DCLKPERBIT=16 --public-flat-rw -I../rtl --top-module tb_cpu \
	  -Mdir obj_cpu $(CPUTB) cpu_tb/tb_cpu.cpp -CFLAGS "-O1 -w" -o Vtb_cpu

unit: obj_unit/Vunit_top

# unit test of the decimal unit against a C model of its operations
dutb: obj_du/Vdecunit

obj_du/Vdecunit: ../rtl/decunit.v du_tb/du_tb.cpp
	verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  --top-module decunit -Mdir obj_du ../rtl/decunit.v du_tb/du_tb.cpp \
	  -CFLAGS "-O1 -w" -o Vdecunit

# unit test of the floating point unit against the exact model in
# fpu_tb/vaxfp.py:  make -C sim fputb && python3 sim/fpu_tb/vaxfp.py v.txt
# 20000 && sim/obj_fpu/Vfpunit v.txt
fputb: obj_fpu/Vfpunit

obj_fpu/Vfpunit: ../rtl/fpunit.v fpu_tb/fpu_tb.cpp
	verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  --top-module fpunit -Mdir obj_fpu ../rtl/fpunit.v fpu_tb/fpu_tb.cpp \
	  -CFLAGS "-O1 -w" -o Vfpunit

clean:
	rm -rf obj_vxt obj_vxts obj_unit obj_cpu obj_du obj_fpu obj_cpux obj_cpuf obj_cpufm

UNIT = ../rtl/mister/vax_kbd.v unit_top.v

obj_unit/Vunit_top: $(UNIT) unit_tb.cpp
	verilator --cc --exe --build -j 4 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  --public-flat-rw --top-module unit_top \
	  -Mdir obj_unit $(UNIT) unit_tb.cpp -CFLAGS "-O1 -w" -o Vunit_top

# Power-up state. These builds start every register that has no initial
# value with random contents (and the all-ones or random choice is made when
# they run: +verilator+rand+reset+1 or +verilator+rand+reset+2 with
# +verilator+seed+n, after the other arguments), where the builds above
# start them at zero. Whatever processor initialization leaves undefined and
# the machine then depends on shows up as a failing test; on the board such
# a register is at the mercy of how Quartus implements it.
#   RTLBIN="sim/obj_cpux/Vtb_cpu" with tests/mmu/run.py (RTLARGS for the
#   plusargs).
obj_cpux/Vtb_cpu: $(CPUTB) cpu_tb/tb_cpu.cpp hpsdisk.h
	verilator --cc --exe --build -j 4 -O2 --x-initial unique --x-assign unique \
	  -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  -DMISTER -DCLKPERBIT=16 --public-flat-rw -I../rtl --top-module tb_cpu \
	  -Mdir obj_cpux $(CPUTB) cpu_tb/tb_cpu.cpp -CFLAGS "-O1 -w" -o Vtb_cpu

cputbx: obj_cpux/Vtb_cpu

# the same with a cache-hit model beside vcache (FASTMEM in tb_cpu.v), for
# clock counts close to the system's
obj_cpufm/Vtb_cpu: $(CPUTB) cpu_tb/tb_cpu.cpp hpsdisk.h
	verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  -DMISTER -DCLKPERBIT=16 -DFASTMEM --public-flat-rw -I../rtl --top-module tb_cpu \
	  -Mdir obj_cpufm $(CPUTB) cpu_tb/tb_cpu.cpp -CFLAGS "-O1 -w" -o Vtb_cpu

cputbfm: obj_cpufm/Vtb_cpu

# The CPU bench with the translation buffer's RAM as Quartus builds it: the
# altsyncram instance of rtl/mmu.v (TB_ALTSYNCRAM, which files.qip defines
# for Quartus) on a model of the megafunction, altsyncram_model.v. The tests
# must pass here as on obj_cpu (RTLBIN="sim/obj_cpuf/Vtb_cpu" with
# tests/mmu/run.py). It also takes a fault in that RAM: +TBFAULT=100+k
# (bit k of the word written stuck at 1) or +TBFAULT=200+k (stuck at 0),
# after the other arguments; tests/diag/tbfault.py runs mmudiag.bin with
# every fault and checks what the diagnostic says.
obj_cpuf/Vtb_cpu: $(CPUTB) altsyncram_model.v cpu_tb/tb_cpu.cpp hpsdisk.h
	verilator --cc --exe --build -j 4 -O2 -Wno-fatal -Wno-WIDTH -Wno-TIMESCALEMOD \
	  -DMISTER -DCLKPERBIT=16 -DTBFAULT -DTB_ALTSYNCRAM --public-flat-rw -I../rtl \
	  --top-module tb_cpu -Mdir obj_cpuf $(CPUTB) altsyncram_model.v \
	  cpu_tb/tb_cpu.cpp -CFLAGS "-O1 -w" -o Vtb_cpu

cputbf: obj_cpuf/Vtb_cpu

# a strict second opinion on the Verilog: Icarus Verilog must compile it all
lint:
	iverilog -g2012 -o /dev/null -I../rtl -I../rtl/lk201 -DMISTER -DCLKPERBIT=16 -DCACHEIDX=10 \
	  -s tb_vxt $(SRC)
	iverilog -g2012 -o /dev/null -I../rtl -DMISTER -s decunit ../rtl/decunit.v
	iverilog -g2012 -o /dev/null -I../rtl -DMISTER -s fpunit ../rtl/fpunit.v
