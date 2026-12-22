#!/bin/bash
# starts with the whole unpacked fan pack, into a race: its cars alone, and cars and maps (side by side); a crash's place in the code
cd ~/DevWork/1nsane-native
make -j"$T7_JOBS" build/1nsane > work/fullp.make 2>&1 || { echo make failed; exit 1; }
P=$PWD/work/fanpack/x
FANDIR=$P/Cars OPP=15 tools/dev/race.sh work/fullp_cars 1 ireland original 2700 > work/fullp_cars.out 2>&1 &
FANDIR=$P/Cars FANMAPS=$P/Maps OPP=15 tools/dev/race.sh work/fullp_both 1 ireland original 2700 > work/fullp_both.out 2>&1 &
wait
for r in cars both; do
  echo "$r: $(head -1 work/fullp_$r.out)"; grep -h 'game lists\|FATAL\|frame limit' work/fullp_$r.log | cut -c1-140
  a=$(grep -m1 -o 'F_[0-9a-f]*_orig+0x[0-9a-f]*' work/fullp_$r.log) || continue
  s=$(nm build/1nsane | awk -v f="${a%%+*}" '$3==f{print $1}')
  addr2line -i -e build/1nsane $(printf '0x%x' $((0x$s + ${a##*+})))
done
