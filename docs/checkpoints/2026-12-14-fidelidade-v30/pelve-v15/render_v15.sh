#!/bin/bash
# Pelve v15 render SUBSET baixa prioridade (esperar perna/bracos/maos/rosto):
# rear/rearlow/below/readlow/midwide; wide/readmid omitidos (v14 tem contexto).
cd /home/hatch/workspace/scratch/pelve-v15-2026-12-14
GODOT=$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for d in /proc/[0-9]*; do
  exe=$(readlink "$d/exe" 2>/dev/null)
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$d/cwd" 2>/dev/null)
    case "$cwd" in /home/hatch/workspace/scratch/pelve-v15-2026-12-14*) echo "JA RODANDO $d cwd=$cwd"; exit 1;; esac;; esac
done
# Baixa prioridade: esperar Godot de perna/bracos/maos/rosto (teto 25 min, declarado)
WAITED=0
while [ $WAITED -lt 1500 ]; do
  BUSY=0
  for d in /proc/[0-9]*; do exe=$(readlink "$d/exe" 2>/dev/null); case "$exe" in *Godot_v4*)
    cwd=$(readlink "$d/cwd" 2>/dev/null); case "$cwd" in *perna*|*titjob-bracos*|*maos-*|*rosto*) BUSY=1;; esac;; esac; done
  [ $BUSY -eq 0 ] && break
  echo "esperando prioridade perna/bracos/maos/rosto waited=${WAITED}s $(date +%T)"; sleep 60; WAITED=$((WAITED+60))
done
echo "render v15 comeca waited=${WAITED}s $(date +%T)"
N=0; FAIL=0
run() { if [ -f "out/${1}_${2}_${3}.png" ] && [ -f "logs_${1}_${2}_${3}.log" ] && grep -q "loader v6 OK" "logs_${1}_${2}_${3}.log"; then echo "SKIP pronto $1 $2 $3"; return; fi; N=$((N+1)); echo "=== $1 $2 $3 $(date +%T)"; timeout 300 xvfb-run -a "$GODOT" --path game --script res://tools_proto/proto_harness.gd -- render "$1" "$2" "$3" > "logs_${1}_${2}_${3}.log" 2>&1; ec=$?; echo "exit=$ec"; [ $ec -ne 0 ] && FAIL=$((FAIL+1)); grep -E "loader v6|body_010 normativo|DIAG hide|SCRIPT ERROR|hidden=|hidden_close" "logs_${1}_${2}_${3}.log" | head -6; }
for v in rear rearlow below readlow midwide; do run amazon v15b $v; done
for t in v15c v15d; do run amazon $t rear; run amazon $t below; run amazon $t rearlow; done
for pose in base ride ass cum; do for v in rear rearlow below readlow midwide; do run $pose v15 $v; done; done
run amazon diagv15b rear
N=$((N+1)); timeout 300 xvfb-run -a "$GODOT" --path game --script res://tools_proto/proto_harness.gd -- loader_test amazon > logs_loader_test_amazon_v15.log 2>&1; ec=$?; echo "loader_test exit=$ec"; [ $ec -ne 0 ] && FAIL=$((FAIL+1)); grep -E "loader_test|SCRIPT ERROR" logs_loader_test_amazon_v15.log
echo "V15_DONE total=$N fail=$FAIL"
[ $FAIL -eq 0 ]
