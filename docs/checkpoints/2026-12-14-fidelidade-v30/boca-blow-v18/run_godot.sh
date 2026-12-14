#!/bin/bash
# um Godot por projeto: checa /proc/*/exe+cwd deste scratch, sem matar nada
for d in /proc/[0-9]*; do
  exe=$(readlink "$d/exe" 2>/dev/null)
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$d/cwd" 2>/dev/null)
    case "$cwd" in *boca-blow-v18-2026-12-14*) echo "JA RODANDO $d cwd=$cwd"; exit 1;; esac;;
  esac
done
cd ~/workspace/scratch/boca-blow-v18-2026-12-14/proj
if [ "$1" = "--import" ]; then
  timeout 900 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import
  exit $?
fi
timeout 1200 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --path . --resolution 720x720 --script "res://$1" -- "${@:2}"
