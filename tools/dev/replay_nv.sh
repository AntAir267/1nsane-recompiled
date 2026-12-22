#!/bin/bash
# issue #21 on NVIDIA: replay_check.sh as shipped, without the reflections' half-size sharing, without reflection tracing
cd ~/DevWork/1nsane-native
rm -rf work/t21nv; mkdir -p work/t21nv
for v in base share0 trace0; do
  case $v in share0) export INSANE_REFL_SHARE=0;; trace0) unset INSANE_REFL_SHARE; export INSANE_REFL_TRACE=0;; esac
  bash tools/dev/replay_check.sh > /dev/null 2>&1
  mkdir -p work/t21nv/$v; cp work/t21/f/*.ppm work/t21nv/$v/ 2>/dev/null
done
ls work/t21nv/*
