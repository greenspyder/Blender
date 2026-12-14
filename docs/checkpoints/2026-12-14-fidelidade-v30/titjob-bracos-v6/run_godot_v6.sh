#!/bin/bash
cd "$(dirname "$0")"
for p in /proc/[0-9]*; do
  exe=$(readlink "$p/exe" 2>/dev/null) || continue
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$p/cwd" 2>/dev/null)
    case "$cwd" in *titjob-bracos-v6*) echo "OCUPADO $p $cwd"; exit 3;; esac;; esac
done
GODOT=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p logs renders
timeout 600 xvfb-run -a "$GODOT" --headless --path proj --import > logs/import.log 2>&1; echo "import exit=$?"
ls -l --time-style=full-iso proj/cage_O20_taper.glb proj/.godot/imported/cage_O20_taper*.scn 2>/dev/null
for spec in "depois_bracosOHv6 OHv6 0" "depois_bracosOJv6 OJv6 0" "depois_bracosOHv6b OHv6b 0" "depois_bracosOJv6b OJv6b 0" "depois_bracosOHv6 OHv6diag 1" "depois_bracosOHv6b OHv6bdiag 1"; do
  set -- $spec
  timeout 300 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render_bracos2.gd -- cage=res://cage_O20_taper.glb dict=$1 tag=$2 breast=b2 thigh=a diag=$3 > logs/render_$2.log 2>&1
  echo "$2 exit=$? $(grep -c 'SCRIPT ERROR' logs/render_$2.log) script_errors"
done
ls renders/*v6*.png | wc -l
