#!/bin/bash
# the Linux download on a farm PC (no release worktree there): built from a clean worktree of the sent commit (work/relc), then
# checked as work/relcheck.sh does (audit, setup, the race's hashes), and the Vulkan functions it takes from the loader.
# Send it with --also 1nsane-native/third_party/<each of NEED below>; --back work/rel-out
cd ~/DevWork/1nsane-native; M=$PWD
NEED="zig-x86_64-linux-0.17.0 python-standalone pack-venv sdl3-rel innoextract FidelityFX-FSR2 SDL3-3.4.18 appimage-runtime-x86_64 appimagetool-x86_64.AppImage"
for f in third_party/appimage-tools/*; do [ -e third_party/$(basename $f) ] || ln -s appimage-tools/$(basename $f) third_party/; done   # (--also takes folders only)
for n in $NEED; do [ -e third_party/$n ] || { echo "missing third_party/$n"; exit 1; }; done
[ -d .venv ] || { python3 -m venv .venv && .venv/bin/pip install -q --no-index --find-links ~/.local/share/arr-wheels capstone==5.0.9 unicorn==2.1.4; }
# (a worktree, not a clone: audit.sh finds the names to look for beside the main checkout, through git's common folder)
rm -rf work/relc work/rel-out; mkdir -p work; git worktree prune; git worktree add -q --detach work/relc HEAD || exit 1
rm -rf work/relc/third_party/antistatic; cp -a third_party/antistatic work/relc/third_party/
for n in third_party/*; do b=$(basename $n); [ -e work/relc/third_party/$b ] || ln -s $M/$n work/relc/third_party/$b; done
ln -s $M/.venv work/relc/.venv
echo "commit $(git -C work/relc rev-parse --short HEAD), toolkit differs from its tag in: $(git -C third_party/antistatic status --short 2>/dev/null | wc -l) files, version $(cat work/relc/tools/release/VERSION)"
(cd work/relc && JOBS="${T7_JOBS:-8}" bash tools/release/linux.sh ../rel-out > ../rel-linux.log 2>&1); rc=$?; echo "linux.sh exit $rc"; [ $rc = 0 ] || { tail -15 work/rel-linux.log; exit 1; }
cd work; rm -rf relx relu relu1; mkdir -p relx relu1
f=$(ls rel-out/1NSANE_Recompiled-*-x86_64.AppImage); (cd relx && "../$f" --appimage-extract >/dev/null 2>&1); bash ../tools/release/audit.sh relx; echo "audit exit $?"
INSANE_USER=$PWD/relu "$f" --setup-from "$HOME/.local/share/1nsane-native/game" --no-launch > relsetup.txt 2>&1; echo "setup exit $?"
INSANE_KEYS="900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*900" relu/bin/1nsane --game relu/game --user relu1 --test --frames 3200 --hash relhash.txt --logfile rellog.txt >/dev/null 2>&1; echo "race exit $?"
awk '$1==400||$1==3200{print $1,$3}' relhash.txt
echo "vk from the loader: $(nm -D relu/bin/1nsane | awk '$1=="U" && $2 ~ /^vk/{print $2}' | tr '\n' ' ')"
sha256sum rel-out/*.AppImage; rm -rf rel-out/AppDir
