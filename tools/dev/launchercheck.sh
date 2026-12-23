#!/bin/bash
# a launcher hand-off (work/launcher/1nsane-VERSION): the standard race's hashes, as tools/smoke.sh
cd ~/DevWork/1nsane-native; U=work/lc.user; rm -rf $U; mkdir -p $U
INSANE_KEYS="900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*900" timeout 300 work/launcher/1nsane-$1 --game ~/.local/share/1nsane-native/game \
  --user $U --test --frames 3200 --hash work/lc.hash --logfile work/lc.log > /dev/null 2>&1; echo "race exit $?"
awk '$1==400||$1==3200{print $1,$3}' work/lc.hash
