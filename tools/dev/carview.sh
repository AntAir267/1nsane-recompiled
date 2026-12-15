#!/bin/bash
# tools/dev/carview.sh OUT [N] (BG=light|dark, FAN=1: the fan cars too; SIZE=WxH): the car view (enhanced.c
# INSANE_CARVIEW): the vehicle screen's car held still on plain grey, seen from the front, both sides and the
# back, for N cars in the menus' order (CHANGE), one frame each: OUT/frame_NNNNN.ppm, and OUT.cars: each
# frame's car file name (from the log's "car view:" lines). Off-screen, --test with Enhanced on.
out=$1 n=${2:-20}
rm -rf "$out" "$out.user"; mkdir -p "$out" "$out.user"
cp ~/.local/share/1nsane-native/registry.txt "$out.user/"
{ grep -v -e '^widescreen' -e '^cheat_cars' -e '^mods' ~/.local/share/1nsane-native/options.txt
  echo "widescreen = off"; echo "cheat_cars = on"; echo "mods = ${FAN:+on}${FAN:-off}"; } > "$out.user/options.txt"
[ -n "${FAN:-}" ] && printf 'cars %s\n' ~/.local/share/1nsane-native/modcache/Vehicles > "$out.user/mods.txt"
keys="900:RETURN*10" list=""
for ((i = 0; i < n; i++)); do f=$((1100 + 90 * i)); keys="$keys,$f:RIGHT*4"; list="$list${list:+,}$((f + 80))"; done
env ${FAN:+INSANE_MODS=1} INSANE_CARVIEW=tools/dev/carview-${BG:-light}.cfg INSANE_ENHANCED=1 INSANE_GPU_OFFSCREEN=1 \
  INSANE_GPU_OFFSCREEN_SIZE=${SIZE:-1600x1200} INSANE_KEYS="$keys" INSANE_DUMP_FRAMES="$out" INSANE_DUMP_LIST="$list" \
  timeout 3000 ${BIN:-build/1nsane} --game ~/.local/share/1nsane-native/game --user "$out.user" --test \
  --frames $((1100 + 90 * n + 10)) --logfile "$out.log" >/dev/null 2>&1
echo "$out: exit $?"
# each dumped frame's car: the last "car view:" line logged before that frame
python3 - "$out" "$list" <<'PY'
import re, sys
out, frames = sys.argv[1], [int(x) for x in sys.argv[2].split(',')]
seen = []      # (frame, car)
frame = 0
for line in open(out + '.log', errors='replace'):
    m = re.search(r'frame (\d+)', line)
    c = re.search(r'car view: (.*)', line)
    if c: seen.append((frame, c.group(1).strip()))
with open(out + '.cars', 'w') as f:
    for k, fr in enumerate(frames):
        f.write('frame_%05d %s\n' % (fr, seen[min(k + 1, len(seen) - 1)][1] if seen else '?'))
PY
