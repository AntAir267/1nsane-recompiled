#!/bin/bash
# tools/dev/race.sh OUT MODE MAP DRAWDIST [FRAMES] [extra args] (KEEP=1: keep OUT.user, e.g. a generated map put there): a scripted quick race (off-screen, --test,
# Enhanced on; OPP opponents, 15 by default) with the race type MODE (0 Free Roam, 1 Off-Road Race, 2 Pathfinder, 3 Jamboree, ...),
# map MAP (e.g. ireland) and Enhanced draw_distance DRAWDIST, throttle held; 15 opponents.
# OPTS="antialiasing = off; distance_fade = on" options for this run; BIN=... another build; VEHICLE=name the player's car; MAPVAR=n the map's variation (2: night); MORE_KEYS=... more scripted keys. Writes OUT.log and OUT.user/; prints the exit code and the last frame the log reached.
out=$1 mode=$2 map=$3 dd=$4 frames=${5:-9000}; shift 4; [ $# -gt 0 ] && shift
[ -n "${KEEP:-}" ] || rm -rf "$out.user"; mkdir -p "$out.user"
hex=$(printf '%s' "$map" | od -An -tx1 | tr -d ' \n')00
veh=${VEHICLE:+$(printf '%s' "$VEHICLE" | od -An -tx1 | tr -d ' \n')00}
{ grep -v -e Quick_GameMode -e Quick_Map -e Quick_Opponents ${veh:+-e Quick_Vehicle} ${PAINT:+-e Quick_VhcVariation} ${KBD:+-e 'Insane	Control1	' -e 'Insane	GameKeys	'} ~/.local/share/1nsane-native/registry.txt
  [ -n "$veh" ] && printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_Vehicle\t1\t%s\n' "$veh"
  printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_GameMode\t4\t%02x000000\n' "$mode"
  printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_Map\t1\t%s\n' "$hex"
  printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_MapVar\t4\t%02x000000\n' "${MAPVAR:-0}"
  [ -n "${PAINT:-}" ] && printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_VhcVariation\t4\t%02x000000\n' "$PAINT"   # PAINT=n: its paint job
  # KBD=1: the keyboard's controls (Ant's own may be a controller's, which a test can't press)
  [ -n "${KBD:-}" ] && grep -P '^HKLM\\Software\\1NSANE native\\Controls\\Keyboard\t(Control1|GameKeys)\t' ~/.local/share/1nsane-native/registry.txt | sed 's/1NSANE native\\Controls\\Keyboard/Codemasters\\Insane/'
  printf 'HKLM\\Software\\Codemasters\\Insane\tQuick_Opponents\t4\t%02x000000\n' "${OPP:-15}"; } > "$out.user/registry.txt"
grep -v -e '^draw_distance' -e '^display' ~/.local/share/1nsane-native/options.txt > "$out.user/options.txt"
echo "draw_distance = $dd" >> "$out.user/options.txt"
[ -n "${FANDIR:-}" ] && { export INSANE_MODS=1; printf 'cars %s\n' "$FANDIR" > "$out.user/mods.txt"; [ -z "${FANMAPS:-}" ] || printf 'maps %s\n' "$FANMAPS" >> "$out.user/mods.txt"; sed -i "/^mods *=/d" "$out.user/options.txt"; echo "mods = on" >> "$out.user/options.txt"; }   # FANDIR=folder: its fan cars (VEHICLE= one of them)
if [ -n "${OPTS:-}" ]; then   # OPTS="key = value; ...": options set for this run (in place of Ant's)
  printf '%s\n' "$OPTS" | tr ';' '\n' | sed 's/^ *//; /^$/d' | tac | awk -F' *= *' '!seen[$1]++' | tac > "$out.user/opts.extra"   # (a key given twice: the last)
  grep -v -F -f <(sed 's/ *=.*//' "$out.user/opts.extra") "$out.user/options.txt" > "$out.user/opts.base"
  cat "$out.user/opts.base" "$out.user/opts.extra" > "$out.user/options.txt"; rm "$out.user/opts.base" "$out.user/opts.extra"
fi
INSANE_ENHANCED=1 INSANE_GPU_OFFSCREEN=1 INSANE_GPU_OFFSCREEN_SIZE=${SIZE:-1280x720} INSANE_VK_STATS=1 \
  INSANE_KEYS="900:RETURN*10,1000:DOWN*10,1100:RETURN*10,1600:RETURN*10,2200:UP*$frames${MORE_KEYS:+,$MORE_KEYS}" \
  timeout ${TIMEOUT:-1200} ${BIN:-build/1nsane} --game ~/.local/share/1nsane-native/game --user "$out.user" --test \
  --frames "$frames" --logfile "$out.log" "$@" >/dev/null 2>&1
echo "$out: exit $?"; grep -c 'vk: per frame' "$out.log"; tail -2 "$out.log"
