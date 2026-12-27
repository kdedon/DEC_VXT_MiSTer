#!/bin/bash
# Build and run the VXT display unit test, one frame per display variant.
# Output: sim/obj_vxt_video/frame_<n>.ppm
set -e -o pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
obj="$root/sim/obj_vxt_video"
mkdir -p "$obj"
nice -n 15 verilator --cc --exe --build -O2 -j 4 -Wall -Wno-UNUSEDSIGNAL \
    --top-module tb_vxt_display -Mdir "$obj" \
    "$here/tb_vxt_display.v" "$root/rtl/vxt/vxt_video.v" \
    "$root/rtl/vxt/vxt_bt459.v" "$root/rtl/vxt/vxt_vid_sync.v" \
    "$root/rtl/vxt/vxt_vid_variant.v" \
    "$here/tb_vxt_display.cpp" -o Vtb
timeout 1800 nice -n 15 "$obj/Vtb" "$obj/frame" | tee "$obj/run.log"
grep -q '^PASS' "$obj/run.log"
