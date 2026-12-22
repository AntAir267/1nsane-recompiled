#!/bin/bash
# every function check (the last part of fullchecks.sh alone); pass: "2799 pass", 7 FAIL lines (the known ones)
cd ~/DevWork/1nsane-native
make -j"${T7_JOBS:-4}" build/1nsane build/fncheck > work/fnchecks.make 2>&1 || { echo "make failed (work/fnchecks.make)"; exit 1; }
U=work/as-fnc; rm -rf $U; mkdir -p $U
nice -n 10 timeout 900 build/fncheck --game ~/.local/share/1nsane-native/game --user $U > work/as-fncheck.log 2>&1
tail -1 work/as-fncheck.log; echo "FAIL lines: $(grep -c '^FAIL' work/as-fncheck.log)"
