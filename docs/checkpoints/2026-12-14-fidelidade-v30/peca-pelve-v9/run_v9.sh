#!/bin/bash
cd ~/workspace/scratch/peca-pelve-v9-2026-12-14 || exit 1
for p in /proc/[0-9]*/cmdline; do
  c=$(tr '\0' ' ' < "$p" 2>/dev/null)
  case "$c" in *Godot_v4.7.2*peca-pelve-v9*|*peca-pelve-v9/game*Godot*) echo "JA TEM Godot neste projeto: $p $c"; exit 1;; esac
done
TAG=$1; shift
echo "=== $TAG $* $(date +%T)"
timeout 1800 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --path game --script res://tools_proto9/harness.gd -- "$@" > run_${TAG}.log 2>&1
echo "exit=$? $TAG script_errors=$(grep -c 'SCRIPT ERROR' run_${TAG}.log)"
grep -E "\[proto9\] (DONE|ALL_DONE)" run_${TAG}.log | tail -n 40
