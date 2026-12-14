#!/bin/bash
cd "$(dirname "$0")"
GODOT=/home/hatch/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64
attempt=0
deadline=$((SECONDS + 3000))
best_max=999
while [ $SECONDS -lt $deadline ]; do
  while :; do
    n=$(pgrep -ic '^godot_v'); n=${n:-0}
    [ "$n" -eq 0 ] && break
    [ $SECONDS -ge $deadline ] && break 2
    sleep 0.2
  done
  attempt=$((attempt + 1))
  echo "[fila] tentativa $attempt janela limpa $(date +%T) load1=$(cut -d' ' -f1 /proc/loadavg) pgrep_bruto=$(pgrep -ic godot)"
  timeout 1800 "$GODOT" --headless --fixed-fps 240 --path . res://bench/final.tscn -- --load_k=3118 > final_240_run.log 2>&1 &
  pid=$!
  maxn=1
  while kill -0 $pid 2>/dev/null; do
    n=$(pgrep -ic '^godot_v'); n=${n:-0}
    if [ "$n" -gt $maxn ]; then
      maxn=$n
      echo "[fila] tentativa $attempt max_godots=$maxn em $(date +%T)"
    fi
    sleep 1
  done
  wait $pid; rc=$?
  echo "[fila] tentativa $attempt rc=$rc max_godots=$maxn fim $(date +%T) load1=$(cut -d' ' -f1 /proc/loadavg)"
  if [ $rc -eq 0 ] && [ -f results/final_240hz.md ]; then
    cp results/final_240hz.md "results/final_tentativa${attempt}_max${maxn}.md"
    cp results/final_240hz.csv "results/final_tentativa${attempt}_max${maxn}.csv" 2>/dev/null
    cp final_240_run.log "final_tentativa${attempt}_max${maxn}.log"
    if [ $maxn -lt $best_max ]; then best_max=$maxn; fi
    if [ $maxn -eq 1 ]; then
      echo "[fila] SUCESSO LIMPO tentativa $attempt"
      exit 0
    fi
  fi
  if [ $attempt -ge 6 ]; then
    echo "[fila] orcamento de tentativas esgotado; melhor max_godots=$best_max"
    exit 3
  fi
  sleep 3
done
echo "[fila] timeout; melhor max_godots=$best_max"
exit 2
