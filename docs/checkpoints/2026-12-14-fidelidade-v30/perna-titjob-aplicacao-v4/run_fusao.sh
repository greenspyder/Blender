#!/bin/bash
# Render fusao P3long5/10 x P5 cauda0/0,5/1 (apos fusao P3+P4 fechar 19:07 UTC).
# 1 Godot neste projeto (guard /proc), sem pkill amplo, OUT_DIR conferido.
cd ~/workspace/scratch/perna-titjob-aplicacao-v4-2026-12-14
grep -q 'perna-titjob-aplicacao-v4-2026-12-14/renders' proj/render_perna.gd || { echo "OUT_DIR ERRADO"; exit 9; }
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
guard(){ for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $p/cwd 2>/dev/null); case "$cwd" in *perna-titjob-aplicacao-v4-2026-12-14*) echo "ja ha Godot neste projeto: $p $cwd"; return 1;; esac;; esac; done; return 0; }
others(){ n=0; for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) n=$((n+1));; esac; done; echo $n; }
wait_free(){ t=0; while [ "$(others)" -ge 8 ] && [ $t -lt 900 ]; do echo "aguardando janela livre: $(others) Godots"; sleep 45; t=$((t+45)); done; echo "janela: $(others) Godots apos ${t}s"; }
run(){ tag=$1; cage=$2; shift 2; guard || exit 3; wait_free; echo "== $tag $cage $*"; timeout 900 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_perna.gd -- cage=res://$cage tag=$tag "$@" > logs/render${tag}.log 2>&1; echo "$tag exit=$? script_err=$(grep -c 'SCRIPT ERROR' logs/render${tag}.log) renders=$(ls renders/${tag}_*.png 2>/dev/null | wc -l)"; }
BASE="breast=b2 thigh=a hands=res://hands_pov_Q10.glb dose=1.0 qdose=1.0 rdose=1.0 rthigh=1.0 ndose=1.0 sdose=1.0 bdose=1.0 npdose=1.0 thdose=1.0 udose=1.0 vdose=1.0 xdose=0.0 legstack=0.0 rotula=1.0 legdose=0.0 canela=1.0"
mkdir -p logs renders
run D_f5_cauda0 cage_perna_p5.glb dict=depoisO1_p3long5 $BASE cauda=0.0
run D_f5_cauda05 cage_perna_p5.glb dict=depoisO1_p3long5 $BASE cauda=0.5
run D_f5_cauda1 cage_perna_p5.glb dict=depoisO1_p3long5 $BASE cauda=1.0
run D_f10_cauda0 cage_perna_p5.glb dict=depoisO1_p3long10 $BASE cauda=0.0
run D_f10_cauda05 cage_perna_p5.glb dict=depoisO1_p3long10 $BASE cauda=0.5
run D_f10_cauda1 cage_perna_p5.glb dict=depoisO1_p3long10 $BASE cauda=1.0
echo DONE_V4_FUSAO
