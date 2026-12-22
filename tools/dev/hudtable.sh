#!/bin/bash
# the race HUD's opponent table in a Jamboree at 1920x1080 (issue #25), racing and paused
cd ~/DevWork/1nsane-native
make -j"$T7_JOBS" build/1nsane > work/ht.make.log 2>&1 || exit 1
O=work/ht; rm -rf $O; mkdir -p $O/f
[ -n "$OPTS" ] && export OPTS
MORE_KEYS="${KEYS:-2700:ESCAPE*4}" SIZE=${SIZE:-1920x1080} INSANE_DUMP_FRAMES=$O/f INSANE_DUMP_EVERY=150 INSANE_DUMP_FROM=2300 \
  tools/dev/race.sh $O/r 3 algeria original ${FRAMES:-2800} | head -1
