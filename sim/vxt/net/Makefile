# SGEC and frame ring with a random driver, Main's side of the ring and another
# DMA master: make test SEEDS=20 ROUNDS=12; make mac; make lint; mutants.py DIR
# ka49_net.v and ka49_dma.v are the bench's wrapper and DMA arbiter.
O = obj
R = $(abspath ../../../rtl/vxt)
M = $(abspath ../../../rtl/mister)
SRC = $(CURDIR)/ka49_net.v $(R)/vxt_sgec.v $(R)/vxt_netring.v
SEEDS = 8
ROUNDS = 12
$(O)/Vnet_tb: $(SRC) ka49_dma.v net_tb.v tb_net.cpp
	nice -n 15 verilator --cc --exe --build -j 2 -O3 --x-initial unique -Wno-fatal -Wno-WIDTH --top-module net_tb -Mdir $(O) $(SRC) $(CURDIR)/ka49_dma.v $(CURDIR)/net_tb.v \
		$(CURDIR)/tb_net.cpp -CFLAGS "-O2 -w" -o Vnet_tb
test: $(O)/Vnet_tb
	@for s in $$(seq 1 $(SEEDS)); do timeout 600 nice -n 15 $(O)/Vnet_tb +seed=$$s +rounds=$(ROUNDS) || exit 1; done
mac:                # the machine's address, 3 s being 300 clocks; then without the renewal at Reset, which must fail
	mkdir -p $(O)/mac $(O)/macbug
	verilator --cc --exe --build -Wall -Wno-WIDTHTRUNC -GCLK_HZ=100 --Mdir $(O)/mac -o tb $(M)/net_mac.v $(CURDIR)/tb_mac.cpp > $(O)/mac/log 2>&1 || (tail -20 $(O)/mac/log; false)
	$(O)/mac/tb
	sed 's/if (hold \&\& iface/if (1'"'"'b0 \&\& hold \&\& iface/' $(M)/net_mac.v > $(O)/macbug/net_mac.v; ! cmp -s $(O)/macbug/net_mac.v $(M)/net_mac.v
	verilator --cc --exe --build -Wno-WIDTHTRUNC -GCLK_HZ=100 --Mdir $(O)/macbug -o tb $(O)/macbug/net_mac.v $(CURDIR)/tb_mac.cpp > $(O)/macbug/log 2>&1
	! $(O)/macbug/tb > $(O)/macbug/out; grep -q FAIL $(O)/macbug/out && tail -2 $(O)/macbug/out
lint:
	verilator --lint-only -Wall -Wno-fatal --top-module ka49_net $(SRC)
.PHONY: test mac lint
