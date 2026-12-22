#!/bin/bash
# a release's downloads from the release worktree (work/rel, detached at the release's commit), then the AppImage checked:
# its audit, its setup from the game copy, the standard race's hashes (400 e48431c5bb876f9a, 3200 fc7072c9bf6ae5ca)
M=~/DevWork/1nsane-native
cd $M/work/rel && JOBS="$T7_JOBS" bash tools/release/linux.sh ../rel-out > ../rel-linux.log 2>&1; echo "linux.sh exit $?"
cd $M/work/rel && TP=$M/third_party JOBS="$T7_JOBS" bash tools/release/windows.sh ../rel-out-win > ../rel-win.log 2>&1; echo "windows.sh exit $?"
bash $M/work/relcheck.sh
cd $M/work; sha256sum rel-out/* rel-out-win/* | sed "s#rel-out[a-z-]*/##"
