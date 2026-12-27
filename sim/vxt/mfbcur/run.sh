#!/bin/bash
# Build and run the mono cursor unit test. Output: sim/obj_vxt_mfbcur/cur_<n>.pbm
set -e -o pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
obj="$root/sim/obj_vxt_mfbcur"
mkdir -p "$obj"
nice -n 15 verilator --cc --exe --build -O2 -j 4 -Wall -Wno-UNUSEDSIGNAL \
    --top-module tb_vxt_mfbcur -Mdir "$obj" \
    "$here/tb_vxt_mfbcur.v" "$root/rtl/vxt/vxt_mfb.v" "$root/rtl/vxt/vxt_video.v" \
    "$root/rtl/vxt/vxt_vid_sync.v" "$here/tb_vxt_mfbcur.cpp" -o Vtb
timeout 900 nice -n 15 "$obj/Vtb" "$obj/cur" | tee "$obj/run.log"
grep -q '^PASSED' "$obj/run.log"
