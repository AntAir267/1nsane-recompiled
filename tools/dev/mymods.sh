#!/bin/bash
# the installed game (or BIN) with Ant's own mods.txt, in a user folder of its own: a start and a race
cd ~/DevWork/1nsane-native
O=work/mymods; rm -rf $O.user; mkdir -p $O.user; cp ~/.local/share/1nsane-native/mods.txt $O.user/
INSANE_MODS=1 KEEP=1 OPP=15 OPTS="mods = on" BIN=${BIN:-$HOME/.local/opt/1nsane-native/1nsane} tools/dev/race.sh $O 1 ireland original 2700 > $O.out 2>&1
head -1 $O.out; grep -h 'mods:\|FATAL\|frame limit' $O.log | cut -c1-170
rm -rf $O.user   # (1.5 GB of unpacked cars)
