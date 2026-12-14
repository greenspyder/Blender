#!/bin/bash
# render v2: um Godot neste projeto (conferido via /proc), reimport antes
set -u
cd "$(dirname "$0")"
mkdir -p logs renders out
for p in /proc/[0-9]*/cwd; do c=$(readlink "$p" 2>/dev/null); if [ "$c" = "$PWD/proj" ]; then echo "ja ha processo neste proj: $p" >&2; exit 3; fi; done
echo "load=$(cut -d' ' -f1 /proc/loadavg) godots=$(for p in /proc/[0-9]*/exe; do t=$(readlink "$p" 2>/dev/null); case "$t" in *Godot*) echo x;; esac; done | wc -l) $(date -u +%H:%M:%S)" >> logs/janela.log
ls -l --time-style=full-iso proj/v11_unificado.glb >> logs/janela.log
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
timeout 900 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --import --quit > logs/import.log 2>&1; echo "import_exit=$?" >> logs/janela.log
ls -l --time-style=full-iso proj/.godot/imported/v11_unificado.glb-*.scn >> logs/janela.log 2>&1 || true
timeout 1500 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render_v2.gd > logs/render.log 2>&1
ec=$?; echo "render_exit=$ec" >> logs/janela.log; tail -n 20 logs/render.log; exit $ec
