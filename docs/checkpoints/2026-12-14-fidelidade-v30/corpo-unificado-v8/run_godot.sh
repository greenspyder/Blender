#!/bin/bash
set -u
cd "$(dirname "$0")"
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
check() {
for p in /proc/[0-9]*/cmdline; do
  exe=$(readlink "${p%/cmdline}/exe" 2>/dev/null || true)
  case "$exe" in *Godot*) ;; *) continue;; esac
  c=$(tr '\0' ' ' < "$p" 2>/dev/null || true)
  case "$c" in *corpo-unificado-v8*) echo "ja ha Godot neste projeto: $c"; exit 3;; esac
  # cwd do processo tambem identifica o projeto (cmdline usa --path proj relativo)
  cwd=$(readlink "${p%/cmdline}/cwd" 2>/dev/null || true)
  case "$cwd" in *corpo-unificado-v8*) echo "ja ha Godot neste projeto (cwd): $cwd $c"; exit 3;; esac
done
}
check; echo "[run] import $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
timeout 1500 xvfb-run -a "$GODOT" --path proj --import --quit > logs_import.txt 2>&1; imp=$?
echo "[run] import exit=$imp $(date +%T)"
check; echo "[run] render $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
timeout 1500 xvfb-run -a "$GODOT" --path proj --script res://render_v8.gd > logs_render.txt 2>&1; ren=$?
echo "[run] render exit=$ren $(date +%T)"
grep -c "SCRIPT ERROR" logs_import.txt logs_render.txt || true
ls renders/*.png 2>/dev/null | wc -l
[ "$imp" -eq 0 ] && [ "$ren" -eq 0 ]
