#!/bin/bash
for p in /proc/[0-9]*/exe; do
  exe=$(readlink "$p" 2>/dev/null)
  case "$exe" in *Godot*|*godot*)
    pid=$(basename $(dirname "$p"))
    if tr '\0' ' ' < /proc/$pid/cmdline 2>/dev/null | grep -q "fluido-v19"; then echo "GODOT JA RODANDO neste proj pid=$pid"; exit 9; fi;;
  esac
done
cd ~/workspace/scratch/fluido-v19-2026-12-14/proj
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
xvfb-run -a -s "-screen 0 1280x960x24" timeout 300 $G --path . --resolution 960x720 "$@"
echo "godot rc=$?"
