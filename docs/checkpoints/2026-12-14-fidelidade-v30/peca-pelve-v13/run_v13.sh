#!/bin/bash
cd ~/workspace/scratch/peca-pelve-v13-2026-12-14 || exit 1
for p in /proc/[0-9]*; do
  exe=$(readlink "$p/exe" 2>/dev/null || true)
  case "$exe" in *Godot*) ;; *) continue;; esac
  cwd=$(readlink "$p/cwd" 2>/dev/null || true)
  case "$cwd" in *peca-pelve-v13-2026-12-14*) echo "JA TEM Godot neste projeto: $p $cwd"; exit 1;; esac
done
TAG=$1; shift
echo "=== $TAG $* $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
timeout 2400 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --path game --script res://tools_proto13/harness.gd -- "$HOME/workspace/scratch/peca-pelve-v13-2026-12-14/out_v13" "$@" > run_${TAG}.log 2>&1
echo "exit=$? $TAG script_errors=$(grep -c 'SCRIPT ERROR' run_${TAG}.log)"
grep -E "\[proto13\] (DONE|ALL_DONE|diag)" run_${TAG}.log | tail -n 40
