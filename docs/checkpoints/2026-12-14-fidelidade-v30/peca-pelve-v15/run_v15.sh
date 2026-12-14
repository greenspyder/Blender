#!/bin/bash
cd ~/workspace/scratch/peca-pelve-v15-2026-12-14 || exit 1
for p in /proc/[0-9]*; do
  exe=$(readlink "$p/exe" 2>/dev/null || true)
  case "$exe" in *Godot*) ;; *) continue;; esac
  cwd=$(readlink "$p/cwd" 2>/dev/null || true)
  case "$cwd" in *peca-pelve-v15-2026-12-14*) echo "JA TEM Godot neste projeto: $p $cwd"; exit 1;; esac
done
TAG=$1; shift
echo "=== $TAG $* $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
if [ "$TAG" = "probe" ]; then
  timeout 600 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --path game --script res://tools_proto15/probe.gd > run_probe.log 2>&1
else
  timeout 2400 xvfb-run -a ~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --path game --script res://tools_proto15/harness.gd -- "$HOME/workspace/scratch/peca-pelve-v15-2026-12-14/out_v15" "$@" > run_${TAG}.log 2>&1
fi
echo "exit=$? $TAG script_errors=$(grep -c 'SCRIPT ERROR' run_${TAG}.log)"
grep -E "\[proto15\] (DONE|ALL_DONE)|\[probe15\]" run_${TAG}.log | tail -n 60
