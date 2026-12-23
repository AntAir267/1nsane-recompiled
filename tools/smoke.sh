#!/bin/bash
# The farm's smoke route (.t7-needs): build, run the standard quick race 3200 frames off-screen under --test and
# compare its frame hashes at 400 and 3200 with the reference (the game as shipped). Exit 0 only when they match.
cd "$(dirname "$0")/.."
# a scratch copy (t7 cross-check) lacks the git-ignored libraries: link them from this PC's main checkout
for l in third_party/sdl3 third_party/DLSS third_party/FidelityFX-FSR2; do
  [ -e "$l" ] || [ ! -e "$HOME/DevWork/1nsane-native/$l" ] || ln -s "$HOME/DevWork/1nsane-native/$l" "$l"
done
# (a farm PC without our SDL3 has the toolkit's own copy, the same build)
[ -e third_party/sdl3 ] || [ ! -e "$HOME/.local/share/antistatic/sdl3" ] || ln -s "$HOME/.local/share/antistatic/sdl3" third_party/sdl3
mkdir -p work
# SMOKE_BIN: a built game to judge instead (a download's own, tools/release/clean_check.py), GAME: its game folder
BIN=${SMOKE_BIN:-build/1nsane} G=${GAME:-$HOME/.local/share/1nsane-native/game}
[ -n "${SMOKE_BIN:-}" ] || make -j"${T7_JOBS:-4}" build/1nsane > work/smoke.make.log 2>&1 || { echo "smoke: build failed (work/smoke.make.log)"; exit 1; }
U=$PWD/work/smoke.user; rm -rf "$U"; mkdir -p "$U"
INSANE_KEYS="900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*900" \
  timeout 600 "$BIN" --game "$G" --user "$U" --test --frames 3200 \
  --hash "$PWD/work/smoke.hash" --logfile "$PWD/work/smoke.log" > /dev/null 2>&1 || { echo "smoke: the race stopped (work/smoke.log)"; exit 1; }
# (a crash, a freeze or frames that stopped: the farm's shared judge)
RC=$HOME/DevWork/Games/tools/run-check
[ ! -x "$RC" ] || "$RC" work/smoke.log --ended --count 'frame limit 3200 reached' 1 > work/smoke.runcheck 2>&1 || { echo "smoke: run-check: $(tail -1 work/smoke.runcheck)"; exit 1; }
got=$(awk '$1==400||$1==3200{print $1, $3}' work/smoke.hash | tr '\n' ' ')
want="400 e48431c5bb876f9a 3200 fc7072c9bf6ae5ca "
[ "$got" = "$want" ] && { echo "smoke: same"; exit 0; }
echo "smoke: hashes differ: $got (want $want)"; exit 1
