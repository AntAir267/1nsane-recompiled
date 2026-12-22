#!/bin/bash
# issue #2: a car's headlights when the race starts at night vs a day race with the lights switched on (Right Ctrl,
# keyboard controls); INSANE_HL_LOG lines in work/dn_{night,day}/r.log; frames from the in-car camera (F1)
# VEHICLE (mbuggy)
cd ~/DevWork/1nsane-native
make -j"$T7_JOBS" build/1nsane > work/dn.make.log 2>&1 || { grep -m3 error work/dn.make.log; exit 1; }
V=${VEHICLE:-mbuggy}
for run in night day; do
  O=work/dn_$run; rm -rf $O; mkdir -p $O/f $O/r.user
  printf 'cars %s\n' ~/.local/share/1nsane-native/modcache/Vehicles > $O/r.user/mods.txt
  if [ $run = night ]; then MV=2; K="2500:F1*4,2600:F1*4,2700:F1*4,2800:F1*4,2900:F1*4,3000:F1*4"; else MV=0; K="2700:RCTRL*4,2500:F1*4,2600:F1*4,2800:F1*4,2900:F1*4,3000:F1*4,3100:RCTRL*4,3150:RCTRL*4"; fi
  KBD=1 KEEP=1 INSANE_MODS=1 INSANE_HL_LOG=1 VEHICLE=$V MAPVAR=$MV OPTS="headlights = on; shadows = raytraced; mods = on" \
    MORE_KEYS="$K" SIZE=1920x1080 INSANE_DUMP_FRAMES=$O/f INSANE_DUMP_LIST=2480,2580,2680,2780,2880,2980,3080 \
    tools/dev/race.sh $O/r 3 algeria original 3100 | head -1
done
