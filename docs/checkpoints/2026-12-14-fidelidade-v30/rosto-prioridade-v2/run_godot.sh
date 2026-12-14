#!/bin/bash
# Um Godot neste projeto (guard /proc por cwd); nunca matar processo alheio.
# Prioridade: perna/braços/mãos renderizam antes se competirem - espera
# limitada (max ~20 min) por Godot nesses cwds, depois segue declarando.
set -u
cd "$(dirname "$0")"
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p logs renders sheets out
check() {
  for p in /proc/[0-9]*/cmdline; do
    exe=$(readlink "${p%/cmdline}/exe" 2>/dev/null || true)
    case "$exe" in *Godot*) ;; *) continue;; esac
    cwd=$(readlink "${p%/cmdline}/cwd" 2>/dev/null || true)
    case "$cwd" in *rosto-prioridade-v2*) echo "ja ha Godot neste projeto: $cwd"; exit 3;; esac
  done
}
prioritarios() {
  n=0
  for p in /proc/[0-9]*/exe; do
    exe=$(readlink "$p" 2>/dev/null || true)
    case "$exe" in *Godot*) ;; *) continue;; esac
    cwd=$(readlink "${p%/exe}/cwd" 2>/dev/null || true)
    case "$cwd" in *perna-titjob*|*titjob-bracos*|*maos-v*) n=$((n+1));; esac
  done
  echo $n
}
check
for i in $(seq 1 60); do
  load=$(cut -d' ' -f1 /proc/loadavg); np=$(prioritarios)
  echo "[rosto-v2] espera janela load=$load godots_prioritarios=$np $(date -u +%FT%TZ)"
  if [ "$np" -eq 0 ] && awk "BEGIN{exit !($load < 28)}"; then break; fi
  sleep 20
done
check; echo "[rosto-v2] import $(date -u +%FT%TZ) load $(cut -d' ' -f1-3 /proc/loadavg) prioritarios=$(prioritarios)"
nice -n 5 timeout 2400 xvfb-run -a "$GODOT" --path proj --import --quit > logs/import.log 2>&1; imp=$?
echo "[rosto-v2] import exit=$imp $(date -u +%FT%TZ)"
# reimport/mtime: .import e .scn importado mais novos que os GLB
ls -la --time-style=+%FT%T proj/rosto_*.glb proj/rosto_*.glb.import 2>/dev/null || true
find proj/.godot/imported -name '*.scn' -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -8 || true
check; echo "[rosto-v2] render $(date -u +%FT%TZ) load $(cut -d' ' -f1-3 /proc/loadavg) prioritarios=$(prioritarios)"
nice -n 5 timeout 2400 xvfb-run -a "$GODOT" --path proj --script res://render_rosto_v2.gd > logs/render.log 2>&1; ren=$?
echo "[rosto-v2] render exit=$ren $(date -u +%FT%TZ) renders=$(ls renders/*.png 2>/dev/null | wc -l)"
grep -c "SCRIPT ERROR" logs/import.log logs/render.log || true
grep -h "^\[render\]" logs/render.log | wc -l
ls -la --time-style=+%FT%T renders/*.png | head -5; ls -la --time-style=+%FT%T renders/*.png | tail -5
[ "$imp" -eq 0 ] && [ "$ren" -eq 0 ]
