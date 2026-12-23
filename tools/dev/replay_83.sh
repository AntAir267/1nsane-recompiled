#!/bin/bash
# issue #21's own car: the 83' Ford Ranger (83rang, purple paint) in a replay on Australia, seen by the TV cameras, on
# NVIDIA: as he plays, without ray-traced reflections, without ray-traced shadows; frames in work/t83/<which>
cd ~/DevWork/1nsane-native
[ -e "${FANDIR:-$HOME/.local/share/1nsane-native/modcache/Vehicles}/83rang.idf" ] || { echo "no fan cars on this PC"; exit 1; }
rm -rf work/t83; mkdir -p work/t83
export MAP=${MAP:-austral} VEHICLE=83rang PAINT=${PAINT:-5} DUMPS=$(seq -s, 5850 40 6690)
for v in ${RUNS:-base norefl noshad}; do
  unset EXTRA OPP INSANE_REFL_DEBUG
  case $v in alone*) export OPP=1;; dbg*) export INSANE_REFL_DEBUG=${v#dbg};; esac
  case $v in norefl|alone-norefl) export EXTRA="reflections = off";; noshad) export EXTRA="shadows = original";; esac
  bash tools/dev/replay_check.sh; mkdir -p work/t83/$v; cp work/t21/f/*.ppm work/t83/$v/; cp work/t21/r.log work/t83/$v.log
  echo "$v: $(ls work/t83/$v | wc -l) frames, $(grep -c FATAL work/t83/$v.log) crashes"
done
cd work/t83 && for f in */*.ppm; do ffmpeg -v error -y -i $f -vf scale=1600:-2 ${f%.ppm}.png && rm $f; done
