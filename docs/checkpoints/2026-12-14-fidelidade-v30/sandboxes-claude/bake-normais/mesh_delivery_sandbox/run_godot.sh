#!/usr/bin/env bash
# Executa o checklist no Godot 4.7.x (precisa de GPU/janela; em servidor use xvfb-run).
# 1) roda o checklist (exporta glTF, inclusive godot_sandbox/_import/limpo.gltf)
# 2) importa pelo importador do editor (gera LODs automáticos)
# 3) roda de novo para medir o item C1-LOD
set -euo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")"
"$GODOT" --path godot_sandbox -s res://sandbox/run_checklist.gd
"$GODOT" --headless --path godot_sandbox --import
"$GODOT" --path godot_sandbox -s res://sandbox/run_checklist.gd
echo "Saídas: results/godot/"
