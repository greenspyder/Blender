#!/bin/bash
# Um Godot por projeto: confere /proc antes, sem matar processo alheio.
cd "$(dirname "$0")"
for p in /proc/[0-9]*/cmdline; do
  if tr '\0' ' ' < "$p" 2>/dev/null | grep -q "Godot.*panties-pele-v11-2026-12-14/proj"; then
    echo "ABORT: Godot ja rodando neste projeto: $p"; exit 3
  fi
done
GODOT=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
timeout 600 xvfb-run -a "$GODOT" --headless --path proj --import > logs/import_v11.log 2>&1; echo "import exit=$?"
timeout 1500 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render_v11.gd > logs/render_v11.log 2>&1; echo "render exit=$?"
ls renders | wc -l; ls renders_diag | wc -l; tail -n 5 logs/render_v11.log
