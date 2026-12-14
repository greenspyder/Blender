#!/bin/bash
# Um Godot neste projeto (guard /proc por cwd); nunca matar processo alheio.
# Contencao global: espera janela (load<28 ou timeout de espera) - prioridade rosto.
set -u
cd "$(dirname "$0")"
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p logs renders sheets out
check() {
  for p in /proc/[0-9]*/cmdline; do
    exe=$(readlink "${p%/cmdline}/exe" 2>/dev/null || true)
    case "$exe" in *Godot*) ;; *) continue;; esac
    cwd=$(readlink "${p%/cmdline}/cwd" 2>/dev/null || true)
    case "$cwd" in *rosto-prioridade*) echo "ja ha Godot neste projeto: $cwd"; exit 3;; esac
  done
}
check
for i in $(seq 1 60); do
  load=$(cut -d' ' -f1 /proc/loadavg); ng=$(for p in /proc/[0-9]*/exe; do readlink "$p" 2>/dev/null; done | grep -c Godot || true)
  echo "[rosto] espera janela load=$load godots=$ng $(date -u +%FT%TZ)"
  awk "BEGIN{exit !($load < 28)}" && break
  sleep 20
done
check; echo "[rosto] import $(date -u +%FT%TZ) load $(cut -d' ' -f1-3 /proc/loadavg)"
nice -n 5 timeout 2400 xvfb-run -a "$GODOT" --path proj --import --quit > logs/import.log 2>&1; imp=$?
echo "[rosto] import exit=$imp $(date -u +%FT%TZ)"
# reimport/mtime conferidos: .import mais novo que os GLB
ls -la --time-style=+%FT%T proj/rosto_*.glb proj/rosto_*.glb.import 2>/dev/null || true
check; echo "[rosto] render $(date -u +%FT%TZ) load $(cut -d' ' -f1-3 /proc/loadavg)"
nice -n 5 timeout 2400 xvfb-run -a "$GODOT" --path proj --script res://render_rosto.gd > logs/render.log 2>&1; ren=$?
echo "[rosto] render exit=$ren $(date -u +%FT%TZ) renders=$(ls renders/*.png 2>/dev/null | wc -l)"
grep -c "SCRIPT ERROR" logs/import.log logs/render.log || true
grep -h "^\[render\]" logs/render.log | wc -l
[ "$imp" -eq 0 ] && [ "$ren" -eq 0 ]
