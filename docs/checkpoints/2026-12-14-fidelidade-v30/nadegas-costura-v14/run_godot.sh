#!/bin/bash
# Um Godot neste projeto (conferido via /proc cwd, nunca pkill amplo).
cd "$(dirname "$0")"
for p in /proc/[0-9]*; do
  exe=$(readlink "$p/exe" 2>/dev/null) || continue
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$p/cwd" 2>/dev/null)
    case "$cwd" in *nadegas-costura-v14-2026-12-14*) echo "JA TEM Godot neste projeto $p $cwd"; exit 3;; esac;;
  esac
done
echo "load: $(cut -d' ' -f1-3 /proc/loadavg)"
ls -lt game14/.godot/imported/hibana.glb-*.scn game14/assets/hibana.glb
mkdir -p renders logs
GODOT=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for pose in ass ride; do
  echo "=== render $pose v14 $(date +%H:%M:%S)"
  SPEC_DIR=$PWD/out nice -n 5 timeout 1200 xvfb-run -a "$GODOT" --path game14 \
    --script res://tools_costura/harness.gd -- $pose v14 $PWD/renders \
    > logs/render_${pose}_v14.log 2>&1
  echo "$pose exit=$? DONE=$(grep -c 'DONE' logs/render_${pose}_v14.log) SCRIPT_ERROR=$(grep -c 'SCRIPT ERROR' logs/render_${pose}_v14.log)"
  grep -E "hidden=|DONE" logs/render_${pose}_v14.log | head -3
done
ls -la renders/
