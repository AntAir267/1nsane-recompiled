#!/bin/bash
# issue #28: Anakin's Podracer (the fan pack's split car: anakin.idf + folder anakin) as the player's car, once in each
# of its six paint jobs (PAINTS; three runs at a time), from the chase camera F5: work/pod28/p<paint>/frame_*.ppm
cd ~/DevWork/1nsane-native
make -j"$T7_JOBS" build/1nsane > work/pod28/make.log 2>&1 || { echo make failed; exit 1; }
run() {
  rm -rf work/pod28/p$1; mkdir -p work/pod28/p$1
  PAINT=$1 OPTS="cheat_cars = on; start_camera = f5; ${EXTRA:-}" FANDIR=$PWD/work/fanpack/${PACK:-only} VEHICLE=anakin OPP=1 SIZE=1280x720 \
    INSANE_DUMP_FRAMES=work/pod28/p$1 INSANE_DUMP_EVERY=100 INSANE_DUMP_FROM=2700 \
    tools/dev/race.sh work/pod28/race$1 1 ${MAP:-ireland} original 2800 > work/pod28/race$1.out 2>&1
  echo "paint $1: $(ls work/pod28/p$1 | wc -l) frames, $(grep -c FATAL work/pod28/race$1.log) crashes, paint $(grep -a VhcVariation work/pod28/race$1.user/registry.txt | cut -f4)"
}
for p in ${PAINTS:-0 1 2 3 4 5}; do run $p & while [ $(jobs -rp | wc -l) -ge 3 ]; do wait -n; done; done; wait
