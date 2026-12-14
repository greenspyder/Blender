#!/usr/bin/env bash
# Rodada de paridade réplica × engine (Godot 4.7.2). Um processo de engine por vez (CPU só vale assim).
# Uso (na pasta do sandbox):  GODOT=/caminho/godot [MISSING_CONFIGS="C_F2_v5_a75"] ./tools/run_parity_godot.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --version | grep -q "^4\.7" || { echo "ERRO: precisa Godot 4.7.x (achei: $("$GODOT" --version))"; exit 1; }
CFG=$(python3 -c "import json;print(json.load(open('parity/tolerances.json'))['reference_config'])")
UNTIL=$(python3 -c "import json;print(json.load(open('parity/tolerances.json'))['trace_until_s'])")
# 1) réplica (double e float32, corrigido e antigo) com rastro — precisa gcc
python3 parity/run_parity_replica.py
# 2) engine: escada de isolamento, corrigido e antigo
python3 -c "import json;[print(r['id'],r['collide'],r['guard'],r['inelastic'],r['mask']) for r in json.load(open('parity/tolerances.json'))['ladder']]" |
while read -r ID COL GUA INE MASK; do
  C=$([ "$COL" = "0" ] && echo 0 || echo -1); G=$([ "$GUA" = "0" ] && echo 0 || echo -1)
  for MODE in godot godot_legacy; do
    OUT="parity/out/$MODE/$ID"; LEG=$([ "$MODE" = "godot_legacy" ] && echo 1 || echo 0)
    "$GODOT" --headless --path . --fixed-fps 60 -- --config="$CFG" --rate=60 --scale=1 --out="$OUT" \
      --trace="$OUT/$CFG.trace.csv" --trace_until="$UNTIL" --collide="$C" --guard="$G" --inelastic="$INE" --mask="$MASK" --legacy_inelastic="$LEG"
  done
done
# 3) invariância de taxa na engine (L6 corrigido)
for R in 30 120; do
  "$GODOT" --headless --path . --fixed-fps "$R" -- --config="$CFG" --rate="$R" --scale=1 --out="parity/out/godot/L6_referencia_r$R"
done
# 4) relatório + gate; só depois da paridade roda as configurações que faltaram na engine
if python3 parity/report.py --gate; then
  echo "Paridade OK."
  if [ -n "${MISSING_CONFIGS:-}" ]; then CONFIGS="$MISSING_CONFIGS" GODOT="$GODOT" ./tools/run_all.sh; fi
else
  echo "Paridade NÃO fechou: veja parity/out/PARITY_REPORT.md (configurações pendentes NÃO foram rodadas)."
  exit 2
fi
