#!/bin/bash
# the smoke test, then the Vulkan functions build/1nsane takes from the system's loader at start (nm -D ... U vk): an older
# loader without one of them stops the game before it starts (AntiStatic v0.2.69; only what the FSR 2 code calls is left)
cd ~/DevWork/1nsane-native; tools/smoke.sh; echo "smoke exit $?"
grep -h 'discovery:\|WARN\|warning: .*handler' work/smoke.make.log | head -4
nm -D build/1nsane | awk '$1=="U" && $2 ~ /^vk/{print $2}' | tr '\n' ' '; echo "<- vk functions from the loader"
