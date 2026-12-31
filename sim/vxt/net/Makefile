# SGEC and frame ring with a random driver, Main's side of the ring and another
# DMA master: make test SEEDS=20 ROUNDS=12; make lint; mutants.py DIR
# ka49_net.v and ka49_dma.v are the bench's wrapper and DMA arbiter.
O = obj
R = $(abspath ../../../rtl/vxt)
SRC = $(CURDIR)/ka49_net.v $(R)/vxt_sgec.v $(R)/vxt_netring.v
SEEDS = 8
ROUNDS = 12
$(O)/Vnet_tb: $(SRC) ka49_dma.v net_tb.v tb_net.cpp
	nice -n 15 verilator --cc --exe --build -j 2 -O3 --x-initial unique -Wno-fatal -Wno-WIDTH --top-module net_tb -Mdir $(O) $(SRC) $(CURDIR)/ka49_dma.v $(CURDIR)/net_tb.v \
		$(CURDIR)/tb_net.cpp -CFLAGS "-O2 -w" -o Vnet_tb
test: $(O)/Vnet_tb
	@for s in $$(seq 1 $(SEEDS)); do timeout 600 nice -n 15 $(O)/Vnet_tb +seed=$$s +rounds=$(ROUNDS) || exit 1; done
lint:
	verilator --lint-only -Wall -Wno-fatal --top-module ka49_net $(SRC)
.PHONY: test lint
