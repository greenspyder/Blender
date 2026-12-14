#!/bin/bash
# Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
cd "$(dirname "$0")"
GODOT=$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for p in /proc/[0-9]*/cwd; do t=$(readlink "$p" 2>/dev/null); if [ "$t" = "$PWD/proj" ]; then echo "JA HA GODOT NESTE PROJETO $p"; exit 3; fi; done
echo "=== import $(date -u)"
timeout 1200 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --import --quit > logs/import.log 2>&1
echo "import exit=$?"
for p in /proc/[0-9]*/cwd; do t=$(readlink "$p" 2>/dev/null); if [ "$t" = "$PWD/proj" ]; then echo "JA HA GODOT NESTE PROJETO $p"; exit 3; fi; done
echo "=== render $(date -u)"
timeout 1800 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render.gd > logs/render.log 2>&1
echo "render exit=$?"
grep -c '^\[render\]' logs/render.log; grep -c 'SCRIPT ERROR' logs/render.log; ls renders/y*.png renders/diag_y*.png 2>/dev/null | wc -l
