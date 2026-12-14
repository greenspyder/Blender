#!/bin/bash
# Um Godot por projeto: checa /proc (exe Godot + cwd deste scratch).
for p in /proc/[0-9]*/exe; do
  exe=$(readlink "$p" 2>/dev/null)
  case "$exe" in *Godot*|*godot*)
    pid=$(basename $(dirname "$p"))
    cwd=$(readlink "/proc/$pid/cwd" 2>/dev/null)
    case "$cwd" in *fluido-v24-2026-12-14*)
      echo "GODOT JA RODANDO neste proj pid=$pid cwd=$cwd"; exit 9;;
    esac;;
  esac
done
cd ~/workspace/scratch/fluido-v24-2026-12-14/proj
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
xvfb-run -a -s "-screen 0 1280x960x24" timeout 900 $G --path . --resolution 960x720 "$@"
echo "godot rc=$?"
