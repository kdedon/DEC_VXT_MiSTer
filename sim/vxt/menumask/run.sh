#!/bin/bash
# dec_vax.sv status_menumask: the RELEASE / SPX_GREY localparams and the
# mask expression, taken from the source, evaluated for vt-net absent and
# present against the bits the CONF_STR prefixes expect.
set -e -o pipefail
cd "$(dirname "$0")"
SRC=../../../dec_vax.sv
mkdir -p obj
rel=$(grep -E '^localparam( \[0:0\])? +RELEASE ' $SRC)
grey=$(grep -E '^localparam( \[0:0\])? +SPX_GREY ' $SRC)
expr=$(sed -n 's/.*\.status_menumask(\(.*\)),.*/\1/p' $SRC)
r=$(echo "$rel" | sed 's/.*= *\([^;]*\);.*/\1/')
g=$(echo "$grey" | sed 's/.*= *\([^;]*\);.*/\1/')
cat > obj/tb_menumask.v <<V
module tb_menumask;
$rel
$grey
reg vtnet_present;
wire [15:0] mm = $expr;
// D0 greyed iff SPX_GREY, H1 hidden iff RELEASE, D2 greyed iff no vt-net
function [15:0] want(input p);
	want = {13'd0, ~p, (($r) != 0) ? 1'b1 : 1'b0, (($g) != 0) ? 1'b1 : 1'b0};
endfunction
integer fails = 0;
initial begin
	vtnet_present = 0; #1;
	\$display("vt-net absent:  mask %04x, want %04x", mm, want(0));
	if (mm !== want(0)) fails = fails + 1;
	vtnet_present = 1; #1;
	\$display("vt-net present: mask %04x, want %04x", mm, want(1));
	if (mm !== want(1)) fails = fails + 1;
	if (fails == 0) \$display("PASS"); else \$display("FAIL %0d", fails);
	\$finish;
end
endmodule
V
iverilog -g2012 -o obj/tb_menumask.vvp obj/tb_menumask.v
vvp -n obj/tb_menumask.vvp | tee obj/run.log
grep -q '^PASS' obj/run.log
