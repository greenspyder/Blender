#!/bin/bash
# Render v6 alem F10: P3long12,5/15 quad/quad75tor + yaw tornozelo.
# 1 Godot neste projeto (guard /proc exe+cwd), janela unica, sem pkill amplo.
cd ~/workspace/scratch/perna-titjob-aplicacao-v6-2026-12-14
grep -q 'perna-titjob-aplicacao-v6-2026-12-14/renders' proj/render_perna.gd || { echo "OUT_DIR ERRADO"; exit 9; }
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
guard(){ for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $p/cwd 2>/dev/null); case "$cwd" in *perna-titjob-aplicacao-v6-2026-12-14*) echo "ja ha Godot neste projeto: $p $cwd"; return 1;; esac;; esac; done; return 0; }
others(){ n=0; for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) n=$((n+1));; esac; done; echo $n; }
wait_free(){ t=0; while [ "$(others)" -ge 8 ] && [ $t -lt 1200 ]; do echo "aguardando janela livre: $(others) Godots"; sleep 45; t=$((t+45)); done; echo "janela: $(others) Godots apos ${t}s"; }
run(){ tag=$1; cage=$2; shift 2; guard || exit 3; wait_free; echo "== $tag $cage $*"; timeout 900 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_perna.gd -- cage=res://$cage tag=$tag "$@" > logs/render${tag}.log 2>&1; echo "$tag exit=$? script_err=$(grep -c 'SCRIPT ERROR' logs/render${tag}.log) renders=$(ls renders/${tag}_*.png 2>/dev/null | wc -l) hidden=$(grep -o 'hidden_n=[0-9]*' logs/render${tag}.log | head -1)"; }
BASE="breast=b2 thigh=a hands=res://hands_pov_Q10.glb dose=1.0 qdose=1.0 rdose=1.0 rthigh=1.0 ndose=1.0 sdose=1.0 bdose=1.0 npdose=1.0 thdose=1.0 udose=1.0 vdose=1.0 xdose=0.0 legstack=0.0 rotula=1.0 legdose=0.0 canela=1.0"
mkdir -p logs renders proj/.godot/imported import_proj
if [ "$1" = import ]; then
  cp proj/project.godot import_proj/ 2>/dev/null
  for f in hands_pov_Q10.glb penis_hibana.glb cage_perna_p5.glb; do
    guard || exit 3; wait_free
    cp proj/$f import_proj/
    timeout 900 xvfb-run -a $G --path import_proj --import --quit > logs/import_${f}.log 2>&1; echo "import $f exit=$?"
    cp import_proj/.godot/imported/* proj/.godot/imported/ 2>/dev/null
    cp import_proj/*.import proj/ 2>/dev/null
    rm -f import_proj/$f
  done
  ls -la --time-style=full-iso proj/.godot/imported/ | head -30; exit 0
fi
run E_f10q75 cage_perna_p5.glb dict=depoisO1_p3long10_quad75tor $BASE cauda=0.0
run E_f10q75yaw20 cage_perna_p5.glb dict=depoisO1_p3long10_0_quad75tor_yaw20 $BASE cauda=0.0
run E_f125sem cage_perna_p5.glb dict=depoisO1_p3long12_5 $BASE cauda=0.0
run E_f125quad cage_perna_p5.glb dict=depoisO1_p3long12_5_quad $BASE cauda=0.0
run E_f125q75 cage_perna_p5.glb dict=depoisO1_p3long12_5_quad75tor $BASE cauda=0.0
run E_f125q75yaw10 cage_perna_p5.glb dict=depoisO1_p3long12_5_quad75tor_yaw10 $BASE cauda=0.0
run E_f125q75yaw20 cage_perna_p5.glb dict=depoisO1_p3long12_5_quad75tor_yaw20 $BASE cauda=0.0
run E_f15quad cage_perna_p5.glb dict=depoisO1_p3long15_0_quad $BASE cauda=0.0
run E_f125q90 cage_perna_p5.glb dict=depoisO1_p3long12_5_quad90tor $BASE cauda=0.0
run E_f125q90yaw20 cage_perna_p5.glb dict=depoisO1_p3long12_5_quad90tor_yaw20 $BASE cauda=0.0
run E_f15q90 cage_perna_p5.glb dict=depoisO1_p3long15_0_quad90tor $BASE cauda=0.0
run E_f15q90yaw20 cage_perna_p5.glb dict=depoisO1_p3long15_0_quad90tor_yaw20 $BASE cauda=0.0
echo DONE_V6_RENDER
