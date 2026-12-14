#!/bin/bash
cd /home/hatch/workspace/scratch/pelve-v14-2026-12-14
GODOT=$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for d in /proc/[0-9]*; do
  exe=$(readlink "$d/exe" 2>/dev/null)
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$d/cwd" 2>/dev/null)
    case "$cwd" in /home/hatch/workspace/scratch/pelve-v14-2026-12-14*) echo "JA RODANDO $d cwd=$cwd"; exit 1;; esac;; esac
done
N=0; FAIL=0
run() { if [ -f "out/${1}_${2}_${3}.png" ] && [ -f "logs_${1}_${2}_${3}.log" ] && grep -q "loader v6 OK" "logs_${1}_${2}_${3}.log"; then echo "SKIP pronto $1 $2 $3"; return; fi; N=$((N+1)); echo "=== $1 $2 $3 $(date +%T)"; timeout 300 xvfb-run -a "$GODOT" --path game --script res://tools_proto/proto_harness.gd -- render "$1" "$2" "$3" > "logs_${1}_${2}_${3}.log" 2>&1; ec=$?; echo "exit=$ec"; [ $ec -ne 0 ] && FAIL=$((FAIL+1)); grep -E "loader v6|body_010 normativo|DIAG hide|SCRIPT ERROR|hidden=|hidden_close" "logs_${1}_${2}_${3}.log" | head -6; }
for t in v14b v14c v14d; do run amazon $t rear; run amazon $t below; run amazon $t rearlow; done
run amazon v14b wide; run amazon v14b midwide; run amazon v14b readlow; run amazon v14b readmid
for pose in base ride ass cum; do for v in rear rearlow below readlow readmid midwide wide; do run $pose v14 $v; done; done
run amazon diagv14b rear
run ride v14syn0 below; run ride v14synp8 below; for t in v14bsyn0 v14bsynp8 v14bsynm8; do run amazon $t below; done
N=$((N+1)); timeout 300 xvfb-run -a "$GODOT" --path game --script res://tools_proto/proto_harness.gd -- loader_test amazon > logs_loader_test_amazon_v14.log 2>&1; ec=$?; echo "loader_test exit=$ec"; [ $ec -ne 0 ] && FAIL=$((FAIL+1)); grep -E "loader_test|SCRIPT ERROR" logs_loader_test_amazon_v14.log
echo "V14_DONE total=$N fail=$FAIL"
[ $FAIL -eq 0 ]
