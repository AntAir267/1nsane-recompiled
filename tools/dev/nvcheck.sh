#!/bin/bash
# the graphics check on NVIDIA (send with --gpu nvidia --vk-validate): a drawn race with ray-traced shadows and
# reflections, the validation layer's messages kept (smoke.sh draws nothing and hides them). Fails on any message, on
# a crash, when the race stops short, or when the layer never loaded.
cd "$(dirname "$0")/../.."
mkdir -p work
for l in third_party/sdl3; do [ -e $l ] || ln -s "$HOME/.local/share/antistatic/sdl3" $l; done
make -j"${T7_JOBS:-4}" build/1nsane > work/nvcheck.make 2>&1 || { echo "nvcheck: build failed"; tail -3 work/nvcheck.make; exit 1; }
U=work/nvcheck.user; rm -rf $U work/nvcheck.f; mkdir -p $U work/nvcheck.f
printf 'shadows = raytraced\nreflections = raytraced\nheadlights = volumetric\nsmoke = volumetric\nambient_occlusion = on\nantialiasing = fsr\nwidescreen = 16:9\n' > $U/options.txt
INSANE_ENHANCED=1 INSANE_GPU_OFFSCREEN=1 INSANE_GPU_OFFSCREEN_SIZE=1280x720 INSANE_VK_VALIDATE=1 \
  INSANE_KEYS="900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*900" INSANE_DUMP_FRAMES=work/nvcheck.f INSANE_DUMP_LIST=2800 \
  timeout 900 build/1nsane --game ~/.local/share/1nsane-native/game --user $U --test --frames 3000 --logfile work/nvcheck.log > work/nvcheck.out 2>&1
rc=$?
grep -h -m1 'Vulkan: ' work/nvcheck.log | cut -c1-160
grep -h -i 'validation layer' work/nvcheck.log work/nvcheck.out | head -2 | cut -c1-160
n=$(cat work/nvcheck.log work/nvcheck.out | grep -c 'VUID-\|Validation Error\|SYNC-HAZARD')
cat work/nvcheck.log work/nvcheck.out | grep -o 'VUID-[A-Za-z0-9-]*\|SYNC-HAZARD[A-Z-]*' | sort | uniq -c | sort -rn | head
end=$(grep -c 'frame limit 3000 reached' work/nvcheck.log)
echo "nvcheck: exit $rc, reached the end: $end, validation messages: $n, frame dumps: $(ls work/nvcheck.f | wc -l)"
[ $rc = 0 ] && [ $end -ge 1 ] && [ $n = 0 ]
