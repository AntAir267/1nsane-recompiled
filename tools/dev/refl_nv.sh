#!/bin/bash
# issue #21 on a real NVIDIA card: 83rang's replay with work/minipack's cars (send with --also work/minipack --gpu nvidia
# --vk-validate), with a grid of 16 and nearly alone; the card and any validation message from the game's logs
cd ~/DevWork/1nsane-native; [ -e third_party/sdl3 ] || ln -s ~/.local/share/antistatic/sdl3 third_party/sdl3
export FANDIR=$PWD/work/minipack INSANE_VK_VALIDATE=1
RUNS="base alone norefl alone-norefl" bash tools/dev/replay_83.sh
grep -h -m1 'Vulkan: ' work/t83/base.log | cut -c1-120
echo "validation messages: $(cat work/t83/*.log | grep -c 'VUID-\|Validation Error\|SYNC-HAZARD')"
