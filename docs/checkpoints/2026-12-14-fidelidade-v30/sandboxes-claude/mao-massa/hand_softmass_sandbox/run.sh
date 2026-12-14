#!/usr/bin/env sh
# Uso: GODOT=/caminho/godot ./run.sh [A|B|C]   (sem argumento: as 3 sessões)
set -eu
GODOT="${GODOT:-godot}"
HERE="$(cd "$(dirname "$0")" && pwd)"
"$GODOT" --headless --path "$HERE" --import
if [ $# -ge 1 ]; then
  "$GODOT" --headless --path "$HERE" -s res://tools/run_sessions.gd -- --session="$1" --out="$HERE/results"
else
  "$GODOT" --headless --path "$HERE" -s res://tools/run_sessions.gd -- --out="$HERE/results"
fi
