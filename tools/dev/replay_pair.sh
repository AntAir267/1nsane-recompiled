#!/bin/bash
# the same replay (replay_check.sh; 83rang, one opponent, dense dumps) drawn by two builds: OLD (a binary) and build/1nsane;
# work/t83p/{old,new}. A replay under --test is the same frame for frame, so what differs is the drawing.
cd ~/DevWork/1nsane-native; rm -rf work/t83p; mkdir -p work/t83p
export MAP=${MAP:-austral} VEHICLE=${VEHICLE:-83rang} PAINT=${PAINT:-5} OPP=${OPP:-1} DUMPS=$(seq -s, ${FROM:-6210} ${STEP:-15} ${TO:-6690})
for v in old new; do
  [ $v = old ] && export BIN=${OLD:-work/launcher/1nsane-0.2.10-alpha} || unset BIN
  bash tools/dev/replay_check.sh; mkdir work/t83p/$v; mv work/t21/f/*.ppm work/t83p/$v/
done
ls work/t83p/*/ | grep -c ppm
