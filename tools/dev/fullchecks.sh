#!/bin/bash
# the full suite (before a merge, toolkit move or release): lockstep over 3200 frames, hashes, every function check;
# pass: IDENTICAL, HASHES-SAME-AS-BRANCH, 7 FAIL lines (the known ones)
cd ~/DevWork/1nsane-native
make -j"${T7_JOBS:-4}" build/1nsane build/1nsane_ref build/fncheck > work/fullchecks.make 2>&1 || { echo "make failed (work/fullchecks.make)"; exit 1; }
nice -n 10 .venv/bin/python tools/lockstep.py --game ~/.local/share/1nsane-native/game --keys "900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*900" --frames 3200 --work work/as-lockstep 2>&1 | tail -1
awk '{print $1,$2,$3}' work/as-lockstep/nat.hash > work/as-nat3.txt; awk '{print $1,$2,$3}' work/leona1n-back/hash1.txt > work/as-base3.txt
diff -q work/as-nat3.txt work/as-base3.txt >/dev/null && echo HASHES-SAME-AS-BRANCH || { echo HASHES-DIFFER; diff work/as-nat3.txt work/as-base3.txt | head -3; }
U=work/as-fnc; rm -rf $U; mkdir -p $U
nice -n 10 timeout 590 build/fncheck --game ~/.local/share/1nsane-native/game --user $U > work/as-fncheck.log 2>&1
tail -1 work/as-fncheck.log; echo "FAIL lines: $(grep -c '^FAIL' work/as-fncheck.log)"
