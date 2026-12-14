#!/bin/bash
# v26 render: so janela livre (load baixo + poucos Godot alheios), um Godot neste projeto, sem pkill
set -u
cd "$(dirname "$0")"
mkdir -p logs renders
for i in $(seq 1 90); do
  load=$(cut -d' ' -f1 /proc/loadavg)
  n=0
  for p in /proc/[0-9]*/exe; do t=$(readlink "$p" 2>/dev/null); case "$t" in *Godot*) n=$((n+1));; esac; done
  echo "janela? load=$load godot_exe=$n tentativa=$i $(date -u +%H:%M:%S)" >> logs/janela.log
  ok=$(python3 -c "print(1 if float('$load')<9 and $n<=9 else 0)")
  [ "$ok" = "1" ] && break
  sleep 20
done
# guard: nenhum Godot neste proj
for p in /proc/[0-9]*/cwd; do c=$(readlink "$p" 2>/dev/null); if [ "$c" = "$PWD/proj" ]; then echo "ja ha processo neste proj: $p" >&2; exit 3; fi; done
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
timeout 600 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --import --quit > logs/import_v26.log 2>&1; echo "import_exit=$?" >> logs/janela.log
timeout 1200 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render_v26.gd > logs/render_v26.log 2>&1
ec=$?; echo "render_exit=$ec" >> logs/janela.log; tail -n 30 logs/render_v26.log; exit $ec
