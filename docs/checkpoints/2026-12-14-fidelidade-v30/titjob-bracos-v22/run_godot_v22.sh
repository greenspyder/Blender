#!/bin/bash
# v22: um Godot por projeto (/proc/*/exe+cwd), Xvfb, NUNCA headless,
# sem pkill amplo. Sem disputar nadegas22rec/maos22: espera SO
# essas duas liberarem o Godot (ate 1800s; depois sai 3 p/ rerun
# retomavel). Outras frentes = um Godot por projeto, como v21.
# semroupa=1: excecao rotulada body_010* + hide dress_001*+panties_001*.
# OUT_DIR=v22 conferido. Retomavel: import so se .scn mais velho que
# GLB; variante completa (7 vistas + probe) nao re-renderiza.
cd "$(dirname "$0")"
grep -q 'titjob-bracos-v22-2026-12-14/renders' proj/render_bracos2.gd || { echo "OUT_DIR ERRADO"; exit 4; }
waited=0
while :; do
  busy=""
  for p in /proc/[0-9]*; do
    exe=$(readlink "$p/exe" 2>/dev/null) || continue
    case "$exe" in *Godot_v4*)
      cwd=$(readlink "$p/cwd" 2>/dev/null)
      case "$cwd" in *titjob-bracos-v22*) echo "OCUPADO proprio $p $cwd"; exit 3;;
      *nadegas-pose-deformacao-v23*|*maos-v22*) busy="$busy $p:$cwd";; esac;; esac
  done
  [ -z "$busy" ] && break
  if [ "$waited" -ge 1800 ]; then echo "GODOT ALHEIO ocupado apos ${waited}s:$busy"; exit 3; fi
  echo "esperando Godot alheio (${waited}s):$busy"; sleep 30; waited=$((waited+30))
done
GODOT=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
mkdir -p logs renders
need_import=0
for g in cage_fundido_prop_massa cage_fundido_comb_massa cage_fundido_prop_massa_dedos cage_fundido_comb_massa_dedos cage_fundido_prop_massa_dedos_palma cage_fundido_comb_massa_dedos_palma; do
  scn=$(ls proj/.godot/imported/$g.glb-*.scn 2>/dev/null | head -1)
  [ -z "$scn" ] || [ "proj/$g.glb" -nt "$scn" ] && need_import=1
done
if [ "$need_import" = 1 ]; then
  timeout 1500 nice -n 10 xvfb-run -a "$GODOT" --path proj --import --quit > logs/import.log 2>&1; echo "import exit=$?"
else echo "import pulado: .scn mais novos que GLB"; fi
ls -l --time-style=full-iso proj/cage_fundido_prop_massa_dedos_palma.glb proj/.godot/imported/cage_fundido_prop_massa_dedos_palma*.scn proj/cage_fundido_comb_massa_dedos_palma.glb proj/.godot/imported/cage_fundido_comb_massa_dedos_palma*.scn 2>/dev/null | tee logs/mtime_scn_glb.txt
run1() { # cage tag fshort fvol palma
  ok=1; for v in front quarter profile gripclose f080close face groin; do [ -s "renders/OP$2_$v.png" ] || ok=0; done
  [ -s "probe_OP$2.json" ] || ok=0
  if [ "$ok" = 1 ]; then echo "OP$2 pulado (completo)"; return; fi
  timeout 900 nice -n 10 xvfb-run -a "$GODOT" --path proj --rendering-driver opengl3 --script res://render_bracos2.gd -- cage=res://$1 dict=depois_bracosOP$2v22 tag=OP$2 breast=b2 thigh=a semroupa=1 fshort=$3 fvol=$4 palma=$5 > logs/render_OP$2.log 2>&1
  echo "OP$2 exit=$? $(grep -c 'SCRIPT ERROR' logs/render_OP$2.log) script_errors"
}
run1 cage_fundido_prop_massa.glb AY 1.0 1.0 0.0
run1 cage_fundido_comb_massa.glb AZ 1.0 1.0 0.0
run1 cage_fundido_comb_massa.glb BA 1.0 1.0 0.0
run1 cage_fundido_prop_massa_dedos.glb BB 1.0 0.5 0.0
run1 cage_fundido_comb_massa_dedos.glb BC 1.0 0.5 0.0
run1 cage_fundido_comb_massa_dedos.glb BD 1.0 0.5 0.0
run1 cage_fundido_prop_massa_dedos_palma.glb BE 1.0 0.5 1.0
run1 cage_fundido_comb_massa_dedos_palma.glb BF 1.0 0.5 1.0
run1 cage_fundido_comb_massa_dedos_palma.glb BG 1.0 0.5 1.0
run1 cage_fundido_prop_massa_dedos_palma.glb BH 1.0 0.5 1.0
run1 cage_fundido_comb_massa_dedos_palma.glb BI 1.0 0.5 1.0
run1 cage_fundido_comb_massa_dedos_palma.glb BJ 1.0 0.5 1.0
ls renders/*.png | wc -l
