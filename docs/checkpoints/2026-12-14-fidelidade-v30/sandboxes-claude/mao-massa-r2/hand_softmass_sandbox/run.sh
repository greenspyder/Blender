#!/usr/bin/env sh
# Uso: GODOT=/caminho/godot ./run.sh            (diagnóstico + ablação + validação r2)
#      GODOT=... ./run.sh valida                (só validação r2: sessões A, B, C, 60 s cada)
#      GODOT=... ./run.sh ablacao               (só ablação, sessão A, 60 s por variante)
set -eu
GODOT="${GODOT:-godot}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/results"
"$GODOT" --headless --path "$HERE" --import
MODE="${1:-tudo}"
if [ "$MODE" = "tudo" ] || [ "$MODE" = "ablacao" ]; then
  "$GODOT" --headless --path "$HERE" -s res://tools/run_ablation.gd -- --session=A --seconds=60 --out="$OUT"
fi
if [ "$MODE" = "tudo" ] || [ "$MODE" = "valida" ]; then
  "$GODOT" --headless --path "$HERE" -s res://tools/run_sessions.gd -- --preset=r2 --trace --out="$OUT"
fi
