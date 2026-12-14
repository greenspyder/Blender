#!/usr/bin/env bash
# Roda as configurações no Godot 4.7.2 (headless) nas 3 taxas de render + escala de custo, e analisa.
# Uso (na pasta do sandbox):  GODOT=/caminho/godot ./tools/run_all.sh
# Subconjunto:                 GODOT=... CONFIGS="C_F2_v2 C_F2_v3" ./tools/run_all.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --version | grep -q "^4\.7" || { echo "ERRO: precisa Godot 4.7.x (achei: $("$GODOT" --version))"; exit 1; }
mkdir -p results/godot
ALL=$(python3 -c "import json;print(' '.join(json.load(open('config/configs.json'))['configs']))")
CONFIGS="${CONFIGS:-$ALL}"
SCALE_CFGS=$(python3 -c "import json;c=json.load(open('config/configs.json'))['cost_scaling'];print(' '.join(c['configs']))")
for c in $CONFIGS; do
  for r in 30 60 120; do
    "$GODOT" --headless --path . --fixed-fps "$r" -- --config="$c" --rate="$r" --scale=1 --out=results/godot
  done
done
for c in $SCALE_CFGS; do
  case " $CONFIGS " in *" $c "*) ;; *) continue ;; esac
  for s in 2 4 8; do
    "$GODOT" --headless --path . --fixed-fps 60 -- --config="$c" --rate=60 --scale="$s" --out=results/godot
  done
done
python3 tools/analyze.py results/godot
echo "Veredito: results/godot/summary.md"
