#!/bin/bash
# Um Godot neste projeto (/proc exe/cwd), Xvfb, nunca headless, sem pkill amplo.
# OUT_DIR=v22 conferido: render_v22.gd OUT=.../maos-v22-2026-12-14/renders
# Espera nomeada: nadegas22rec/bracos21/pelve30rec - conferir DONE; se nao
# fechadas, nao bloquear p/ sempre: registrar e so rodar sem outro Godot
# neste projeto, nice, quota conferida (decisao registrada no RELATORIO).
cd ~/workspace/scratch/maos-v22-2026-12-14
grep -q 'maos-v22-2026-12-14/renders' proj/render_v22.gd || { echo "OUT_DIR errado"; exit 3; }
for p in /proc/[0-9]*; do c=$(readlink $p/cwd 2>/dev/null); case "$c" in *maos-v22*) if tr '\0' ' ' < $p/cmdline 2>/dev/null | grep -q 'Godot_v4'; then echo "JA RODANDO Godot neste projeto: $p"; exit 1; fi;; esac; done
for f in nadegas-pose-deformacao-v22-2026-12-14 titjob-bracos-v21-2026-12-14 pelve-v30-2026-12-14; do
  echo "espera $f DONE=$([ -f ~/workspace/scratch/$f/DONE ] && echo sim || echo nao)"; done
df -h ~/workspace | tail -1
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
MODE=${1:-main}
if [ -z "$SKIP_IMPORT" ]; then timeout 1200 nice -n 10 xvfb-run -a $G --path proj --rendering-driver opengl3 --import --quit > logs/import.log 2>&1; echo IMPORT_EXIT=$?; fi
ls -la --time-style=+%H:%M:%S proj/*.glb > logs/mtime_scn_glb.txt 2>&1
ls -la --time-style=+%H:%M:%S proj/.godot/imported/*.scn >> logs/mtime_scn_glb.txt 2>&1; cat logs/mtime_scn_glb.txt
timeout 1800 nice -n 10 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_v22.gd -- --mode=$MODE > logs/render_$MODE.log 2>&1; echo RENDER_EXIT=$?
grep -E "\[probe\]|\[done\]|SCRIPT ERROR" logs/render_$MODE.log | head -n 60
ls renders | wc -l
