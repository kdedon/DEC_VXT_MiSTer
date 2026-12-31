#!/usr/bin/env python3
"""mutants.py DIR [NUMBER...]: plant one bug at a time in a copy; the bench
must fail each. Prints the first seed that does."""
import os, shutil, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)) + '/../../..'; w = os.path.abspath(sys.argv[1]); pick = sys.argv[2:]
slot = os.environ.get('SLOT', '').split()   # goes before each run
G, R, N = 'rtl/vxt/vxt_sgec.v', 'rtl/vxt/vxt_netring.v', 'sim/vxt/net/ka49_net.v'
B = [
 ('none: must pass', G, '', ''),
 ('no look at the next descriptor after a frame', G, "					rs <= PS_RUN;\n					rx_check <= 1'b1;", "					rs <= PS_RUN;\n					rx_check <= 1'b0;"),
 ('TI at once', G, "					ti_ic <= td1[8];\n", "					ti <= ti | td1[8];\n", 2),
 ('IC ignored', G, "				if (ti_ic)\n					ti <= 1'b1;\n", ""),
 ('two filter slots short', G, "cmp_idx == 4'd15", "cmp_idx == 4'd13"),
 ('hash row off', G, "ri_hash[8:6]}", "ri_hash[8:7], 1'b0}"),
 ('hash table catches physical addresses', G, "(hp & ri_dst[0]) ?", "hp ?"),
 ('filter word half written', G, "(so_cnt[2:0] == 3'd7);\n", "(so_cnt[2:0] == 3'd6);\n"),
 ('frame list entry read in the clock after its write', G, "wire        rxl_rdy = (rxl_used != 5'd0) & ~rxl_new;", "wire        rxl_rdy = (rxl_used != 5'd0);"),
 ('transmit list entry read too early', G, "txl_used != 5'd0 && !txl_new", "txl_used != 5'd0"),
 ('receive FIFO never full', G, "ri_full = rf_used[11];", "ri_full = 1'b0;"),
 ('line frames taken without room', G, "(rf_used <= 12'd2048 - 12'd1540)", "(rf_used <= 12'd2048)"),
 ('second frame queued over the first', G, "(tf_used == 12'd0) &&", "(tf_used <= 12'd2048) &&"),
 ('loopback does not wait for room', G, "(~lb_any | rx_room | (rs != PS_RUN))", "1'b1"),
 ('missed frames not counted', G, "mfc_clr ? 16'd1 : mfc + 16'd1", "16'd0"),
 ('missed frames for others counted', G, "ri_lost & ri_pass &", "ri_lost &"),
 ('missed frame count kept after a read', G, "		else if (mfc_clr)\n			mfc <= 16'd0;\n", ""),
 ('frame without a buffer not counted', G, "						rx_drop <= 1'b1;\n", ""),
 ('frame without a buffer waits', G, "if (rxl_rdy) begin	// no buffer", "if (1'b0) begin	// no buffer"),
 ('its bytes stay in the FIFO', G, "f_true, f_rem} <= rxl_mem[rxl_rptr[3:0]];\n						rxl_rptr", "f_true} <= rxl_mem[rxl_rptr[3:0]] >> 12;\n						rxl_rptr"),
 ('no RU after a buffer found by a frame', G, "					rx_check <= 1'b1;\n					ru_arm <= 1'b1;\n", "					rx_check <= 1'b1;\n"),
 ('a frame does not wake the process', G, "(rs != PS_STOP && rxl_rdy)", "(rs == PS_RUN && rxl_rdy)"),
 ('old descriptor taken for the new list', G, "if (rx_redo || csr3_we)", "if (1'b0)"),
 ('new list in the last clock missed', G, "if (rx_redo || csr3_we)", "if (rx_redo)"),
 ('cut frame without LE', G, "r_le <= ~dma_rdata[31];", "r_le <= 1'b0;"),
 ('next buffer not looked for', G, "state <= S_RN0;\n			end\n		end\n", "r_lastseg <= 1'b0; state <= S_RWB;\n			end\n		end\n"),
 ('chain descriptor taken for a buffer', G, "state <= dma_rdata[31] ? S_RN3 : S_RWB;", "state <= S_RWB;"),
 ('receive limit two bytes off', G, "ri_len[13:1]} + 16'd4)", "ri_len[13:1]} + 16'd5)"),
 ('smallest limit 44', G, "16'd45 : t", "16'd44 : t"),
 ('small limits as written', G, "t < 16'd45", "t < 16'd1"),
 ('RW not set', G, "						rw <= 1'b1;", "						rw <= 1'b0;"),
 ('LE missing after the watchdog', G, "(r_le | f_wd)", "r_le"),
 ('rest of a cut frame taken', G, "				ri_drop <= 1'b1;	// the rest", "				ri_drop <= 1'b0;	// the rest"),
 ('transmit limit two bytes off', G, "- 17'd8;	// preamble", "- 17'd6;	// preamble"),
 ('FCS not in the time', G, "tx_to <= tx_wd_end && tx_fin && !tx_ac;", "tx_to <= 1'b0;"),
 ('FCS in the time with AC', G, "tx_fin && !tx_ac;", "tx_fin;"),
 ('TO missing', G, "					      tx_to, tx_se", "					      1'b0, tx_se"),
 ('TW not set', G, "					tw <= 1'b1;", "					tw <= 1'b0;"),
 ('transmit goes on after TW', G, "om_ok && !tx_halt)", "om_ok)"),
 ('frame sent in spite of TW', G, "end else if (tx_to) begin", "end else if (tx_to && !td1[9]) begin"),
 ('CSR9 written while running', G, "if (ts == PS_STOP)\n					csr9_q", "if (1'b1)\n					csr9_q"),
 ('CSR9 zero after a reset', G, "csr9_q <= CSR9_INIT;", "csr9_q <= 32'd0;"),
 ('ID before the reset is done', G, "if (!id_done && !rst_pend)", "if (!id_done)"),
 ('line at the clock rate', R, "BYTE_CYCLES = 6'd40", "BYTE_CYCLES = 6'd1"),
 ('ring buffer loaded while its frame streams out', R, "live && rx_pend && rx_idle && rx_room", "live && rx_pend && rx_room"),
 ('memory error not reported', G, "			me <= 1'b1;\n", ""),
 ('processes run on after a memory error', G, "			ts <= PS_STOP;\n			rs <= PS_STOP;\n			csr3_set", "			csr3_set"),
 ('ME raises no interrupt', G, "ti | ri | ru | me | rw | tw;", "ti | ri | ru | rw | tw;"),
 ('ME not readable', G, "8'hff, 1'b0, tw, rw, me,", "8'hff, 1'b0, tw, rw, 1'b0,"),
 ('RU not set', G, "						ru <= 1'b1;\n", ""),
 ('valid bit of a PTE ignored', G, "if (p_vt && dma_rdata[31]) begin", "if (p_vt) begin"),
 ('PTE address of the wrong kind taken', G, "wire        p_vt = p_rx ? r_vt : td1[7];", "wire        p_vt = 1'b1;"),
 ('next page not looked up, transmit', G, "if (t_va && t_addr[8:0] == 9'h1ff && t_rem != 15'd1)", "if (1'b0)"),
 ('PTE read past the end, transmit', G, "t_addr[8:0] == 9'h1ff && t_rem != 15'd1)", "t_addr[8:0] == 9'h1ff)"),
 ('next page not looked up, receive', G, "(r_va && r_addr[8:0] == 9'd0 && r_rem != 15'd0 && f_rem != 12'd0) ? S_PTE", "1'b0 ? S_PTE"),
 ('PTE read past the end, receive', G, "r_addr[8:0] == 9'd0 && r_rem != 15'd0 &&", "r_addr[8:0] == 9'd0 &&"),
 ('same PTE again', G, "p_ptr <= p_ptr + 30'd1;", ""),
 ('page offset lost, transmit', G, "					t_addr[8:0] <= dma_rdata[8:0];\n", ""),
 ('page offset lost, receive', G, "					r_addr[8:0] <= dma_rdata[8:0];\n", ""),
 ('page frame a bit short', G, "t_addr[31:9] <= {2'b00, dma_rdata[20:0]}", "t_addr[31:9] <= {2'b00, dma_rdata[20:1], 1'b0}"),
 ('TN missing in TDES0', G, "5'd0, tx_tn, 2'b00", "8'h00"),
 ('part of a frame kept after TN', G, "					tf_wptr <= tf_fstart;\n					state <= S_TWB;", "					state <= S_TWB;"),
 ('diagnostic descriptor taken as a filter', G, "if (!tx_se && !td1[12])", "if (!tx_se)"),
 ('inverse filtering ignored', G, "flt_inv <= td1[10];", "flt_inv <= 1'b0;"),
 ('BO missing', G, "				r_bo <= 1'b1;\n", ""),
 ('part of a frame kept over a reset', R, "tx_abort && !(tx_take && tx_last)", "1'b0"),
 ('old answer taken after a reset', N, "d_ack && !old", "d_ack"),
 ('reference dropped by a reset', N, "dma_req || old", "dma_req"),
 ('registers swapped', N, ".addr(a)", ".addr({a[5:4], a[2], a[3]})"),
 ('byte enables ignored in memory', N, ".dma_be(d_sel)", ".dma_be()"),
 ('network not switched off', N, "iface != 3'd0", "1'b1"),
 ('MAC not passed on', N, ".mac(mac)", ".mac(48'd0)"),
]
miss = []
for k, m in enumerate(B):
    name, f, a, b = m[:4]; n = m[4] if len(m) > 4 else 1
    if pick and str(k) not in pick: continue
    d = w + '/mut'
    for x in ('rtl/vxt', 'sim/vxt/net'): shutil.copytree(here + '/' + x, d + '/' + x, dirs_exist_ok=True, ignore=shutil.ignore_patterns('obj'))
    s = open(d + '/' + f).read(); assert not a or s.count(a) == n, (name, s.count(a))
    if a: open(d + '/' + f, 'w').write(s.replace(a, b))
    sh = 'make -C %s/sim/vxt/net O=%s/o > %s/log 2>&1 || exit 2; for s in $(seq 1 8); do timeout 60 %s/o/Vnet_tb +seed=$s > %s/log 2>&1 || { echo "seed $s: $(grep -m1 FAIL %s/log || echo hangs)"; exit 1; }; done' % (d, d, d, d, d, d)
    r = subprocess.run(slot + ['sh', '-c', sh], capture_output=True, text=True)
    if r.returncode not in (0, 1): print(k, name, ': does not build, or run stopped'); miss.append(k); continue
    print('%2d %-50s %s' % (k, name, r.stdout.strip()[:100] or 'NOT CAUGHT'), flush=True)
    if (r.returncode == 0) == bool(a): miss.append(k)
print('wrong:', miss)
