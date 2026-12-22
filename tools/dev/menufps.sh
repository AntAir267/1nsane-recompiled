#!/bin/bash
# issue #27: the main menu's real frame rate (not --test; off-screen, silent) in BINS, at the frame limit a 240 Hz
# screen gets (237), from the log's summary each 500 frames; OLD=1 builds 0.2.8 (work/rel) first; NEW=1: only build/1nsane
cd ~/DevWork/1nsane-native
if [ -n "${OLD:-}" ]; then (cd work/rel && make -j"$T7_JOBS" build/1nsane > ../menufps.make 2>&1) || { echo "0.2.8: make failed"; exit 1; }; cp work/rel/build/1nsane work/launcher/1nsane-0.2.8-alpha; fi
one() {   # name binary options
  U=work/mf_$1; rm -rf $U; mkdir -p $U
  printf 'frame_limit = 237\nvideos = off\nvsync = off\n%b' "$3" > $U/options.txt
  INSANE_ENHANCED=1 INSANE_GPU_OFFSCREEN=1 INSANE_GPU_OFFSCREEN_SIZE=1280x720 SDL_AUDIODRIVER=dummy \
    timeout -s INT 25 $2 --game ~/.local/share/1nsane-native/game --user $U --logfile $U/log.txt > $U/out.txt 2>&1
  echo "$1: $(grep 'frame limit:' $U/log.txt | sed 's/.*frame/frame/') | $(awk '/draw summary \(every/{for(i=1;i<=NF;i++) if($i=="frames,") f=$(i+1); if(p) n=n sprintf(" %.0f", 500/($1-p)); p=$1} END{print "fps per 500 frames:" n}' $U/log.txt)"
}
if [ -n "${NEW:-}" ]; then make -j"$T7_JOBS" build/1nsane > work/menufps.make 2>&1 || { echo "make failed"; exit 1; }; one now build/1nsane ""; one now-60 build/1nsane "menu_fps = 60\n"; exit; fi
one 0.2.8 work/launcher/1nsane-0.2.8-alpha ""
one 0.2.9 work/launcher/1nsane-0.2.9-alpha ""
one 0.2.9-menu_fps=0 work/launcher/1nsane-0.2.9-alpha "menu_fps = 0\n"
