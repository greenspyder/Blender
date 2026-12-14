#!/bin/bash
# Saia v7 render v2: baixa prioridade (Lucas priorizou perna/bracos/maos/rosto).
# So janela livre: load1<8 duas vezes seguidas (max 2400s; godot_outros so log - conta wrappers parados na fila, medido 30 com load 3);
# import com retry (sem .import o render falha: loader GLB ausente, medido
# 2026-12-14 17:10). nice -n 10. Hide dress_001*+panties_001*; DIAG separado.
set -u
cd "$(dirname "$0")"
mkdir -p renders logs
cp -f ../saia-v6-2026-12-14/out/v6a.glb proj/v6a.glb; cp -f out/v7a.glb proj/v7a.glb; cp -f out/v7b.glb proj/v7b.glb
# reimportar por mtime: .import velho nao pode mascarar GLB novo (target ride novo)
rm -f proj/v6a.glb.import proj/v7a.glb.import proj/v7b.glb.import; touch proj/v6a.glb proj/v7a.glb proj/v7b.glb
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
espera_janela() {
  local waited=0 ok=0
  while [ $waited -lt 2400 ]; do
    load1=$(awk '{print $1}' /proc/loadavg)
    outros=$(pgrep -fc 'Godot_v4' || true)
    echo "fila saia-v7 load1=$load1 godot_outros=$outros waited=${waited}s $(date +%H:%M:%S)" | tee -a logs/fila.log
    if awk "BEGIN{exit !($load1 < 8)}"; then ok=$((ok+1)); else ok=0; fi
    [ $ok -ge 2 ] && return 0
    sleep 30; waited=$((waited+30))
  done
  return 1
}
import_ok=0
for tent in 1 2; do
  espera_janela || true
  nice -n 5 timeout 1800 xvfb-run -a "$GODOT" --path proj --import --quit > logs/import.log 2>&1
  rc=$?; echo "import tent=$tent exit=$rc" | tee -a logs/fila.log
  if [ $rc -eq 0 ] && [ -f proj/v7a.glb.import ] && [ -f proj/v7b.glb.import ] && [ -f proj/v6a.glb.import ]; then import_ok=1; break; fi
done
[ $import_ok -eq 1 ] || { echo "import falhou 2x"; exit 1; }
espera_janela || true
nice -n 10 timeout 1500 xvfb-run -a "$GODOT" --path proj --script res://render_v7.gd > logs/render.log 2>&1
echo "render exit=$?" | tee -a logs/fila.log
ls renders/*.png | wc -l
python3 scripts/manifesto_renders.py
