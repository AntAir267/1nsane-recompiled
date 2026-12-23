#!/bin/bash
# the reflections' cost: GPU time a frame on a full grid of fan cars standing close (the worst scene), ray-traced
# reflections, 1920x1080: OLD (0.2.10) and build/1nsane, twice each, taking turns. Send it unlabelled (the whole PC).
cd ~/DevWork/1nsane-native; make -j"$T7_JOBS" build/1nsane > work/rt.make 2>&1 || exit 1
for r in 1 2; do for v in old new; do
  [ $v = old ] && export BIN=work/launcher/1nsane-0.2.10-alpha || unset BIN
  FANDIR=$PWD/work/minipack VEHICLE=83rang PAINT=5 OPP=15 SIZE=1920x1080 INSANE_SH_TIME=1 \
    OPTS="shadows = raytraced; reflections = raytraced; ambient_occlusion = on; antialiasing = fsr; widescreen = 16:9; start_camera = f5" \
    tools/dev/race.sh work/rt_$v$r 1 austral original 2700 > /dev/null 2>&1
  echo "$v$r: $(grep 'vk: per frame' work/rt_$v$r.log | tail -3 | tr '\n' '~' | cut -c1-700)"
done; done
