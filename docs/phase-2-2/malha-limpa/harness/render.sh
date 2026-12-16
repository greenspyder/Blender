#!/bin/bash
# Harness render malha limpa Hibana — 1 comando.
# Uso:
#   ./render.sh                      # base, jogo+forma, GLB auto
#   ./render.sh todas                # 8 poses, jogo+forma, GLB auto
#   ./render.sh base,ride jogo       # poses/variante explicitas
#   ./render.sh base ambas atual     # forca GLB atual ce3b786 (controle)
#   ./render.sh base ambas /caminho/hibana_limpa.glb
# GLB auto = ../export/hibana_limpa.glb se existir, senao o atual da wt
# (controle corretivos-desligados). Saida: folha_<rotulo>_<variante>/
# + folha_<rotulo>.png (montagem Blender|jogo|forma p/ base;
#   grade poses x vistas jogo/forma p/ varias poses) via folha.py.
# Corretivos: patch scratch desligar_corretivos.patch so na wt/
# (reaplicado se faltar; nunca commitado). Restaurar wt:
#   git -C wt checkout -- DynamicInteraction/game/ui/menu_v2/pose_stage.gd DynamicInteraction/game/assets/hibana.glb
set -e
H=$(cd "$(dirname "$0")" && pwd)
GODOT=~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64
POSES=${1:-base}; VAR=${2:-ambas}; GLBARG=${3:-auto}
[ "$POSES" = "todas" ] && POSES="base,ass,ride,amazon,boner,cum,blow,titjob"
GAME=$H/wt/DynamicInteraction/game
[ -d "$GAME" ] || { echo "ERRO wt ausente: $H/wt"; exit 2; }
echo "HEAD wt: $(git -C $H/wt rev-parse HEAD)"

# --- GLB alvo ---
LIMPO=$H/../export/hibana_limpa.glb
if [ "$GLBARG" = "auto" ]; then
  if [ -f "$LIMPO" ]; then GLB=$(readlink -f "$LIMPO"); ROTULO=limpa
  else GLB=""; ROTULO=controle-ce3b786-semcorretivo; echo "AVISO export/hibana_limpa.glb nao existe -> controle GLB atual ce3b786, corretivos desligados"; fi
elif [ "$GLBARG" = "atual" ]; then GLB=""; ROTULO=controle-ce3b786-semcorretivo
else GLB=$(readlink -f "$GLBARG"); ROTULO=limpa; fi

# --- lock: um Godot por vez (flock /tmp/godot.lock do nadegas7 +
# mkdir ~/workspace/scratch/.godot-render.lock do nadegas6/prova) ---
exec 9>/tmp/godot.lock
flock -w 900 9 || { echo "LOCK TIMEOUT flock"; exit 9; }
for i in $(seq 1 170); do mkdir ~/workspace/scratch/.godot-render.lock 2>/dev/null && break; sleep 5; done
[ -d ~/workspace/scratch/.godot-render.lock ] || { echo "SCRATCH LOCK TIMEOUT"; exit 9; }
trap 'rmdir ~/workspace/scratch/.godot-render.lock 2>/dev/null' EXIT

# --- patch corretivos OFF (so wt, idempotente) ---
if ! grep -q "LIMPA-OFF" "$GAME/ui/menu_v2/pose_stage.gd"; then
  git -C $H/wt apply $H/desligar_corretivos.patch && echo "patch corretivos OFF aplicado na wt"
fi
grep -c "LIMPA-OFF" "$GAME/ui/menu_v2/pose_stage.gd" | xargs echo "chamadas corretivo desligadas (esperado 5):"

# --- trocar GLB (so wt) ---
if [ -n "$GLB" ]; then
  cp "$GLB" "$GAME/assets/hibana.glb"; echo "GLB trocado na wt <- $GLB"
else
  git -C $H/wt checkout -- DynamicInteraction/game/assets/hibana.glb; echo "GLB atual ce3b786 restaurado na wt"
fi
sha256sum "$GAME/assets/hibana.glb" | tee $H/glb-usado.sha256
stat -c '%s bytes' "$GAME/assets/hibana.glb"

mkdir -p "$GAME/tools_poses"
cp "$H/render_limpa.gd" "$GAME/tools_poses/render_limpa.gd"
cd "$GAME"
HASH=$(sha256sum assets/hibana.glb ui/menu_v2/pose_stage.gd tools_poses/render_limpa.gd | sha256sum | cut -d' ' -f1)
if [ ! -d .godot/imported ] || [ "$(cat .godot/malha-limpa-stamp 2>/dev/null)" != "$HASH" ]; then
  echo "importando (hash mudou)..."
  timeout 280 xvfb-run -a -s "-screen 0 1280x960x24" "$GODOT" --path . --import --quit > $H/import.log 2>&1 || true
  mkdir -p .godot; echo "$HASH" > .godot/malha-limpa-stamp; tail -2 $H/import.log
fi

VARS="jogo forma"; [ "$VAR" != "ambas" ] && VARS=$VAR
for V in $VARS; do
  OUT=$H/folha_${ROTULO}_$V; mkdir -p "$OUT"
  timeout 280 xvfb-run -a -s "-screen 0 1280x960x24" "$GODOT" --path . --resolution 640x800 \
    -s res://tools_poses/render_limpa.gd -- "$OUT" "$POSES" "$V" > $H/render-$ROTULO-$V.log 2>&1 || true
  echo "== $V: $(ls $OUT | wc -l) PNG em $OUT"
  grep -E "RENDER|LIMPA|SCRIPT ERROR" $H/render-$ROTULO-$V.log | head -n 60
  echo "-- prova corretivos OFF (esperado: nenhuma linha abaixo) --"
  grep -E "buttock fix|buttock clothes|hair front|chest fix|ButtockRoundness|ButtockFlexion" $H/render-$ROTULO-$V.log || echo "(nenhum corretivo aplicou) OK"
done
python3 $H/folha.py "$ROTULO" "$POSES" || echo "AVISO folha.py falhou (PNGs individuais ok)"
ls -lh $H/folha_${ROTULO}*.png 2>/dev/null || true
