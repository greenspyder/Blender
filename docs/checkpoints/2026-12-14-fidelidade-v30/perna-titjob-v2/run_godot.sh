#!/bin/bash
# 1 Godot neste projeto (guard /proc exe+cwd), sem pkill. Espera janela
# se houver >=8 Godots alheios (nao competir), ate 20 min.
cd ~/workspace/scratch/perna-titjob-v2-2026-12-14
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
guard(){ for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $p/cwd 2>/dev/null); case "$cwd" in *perna-titjob-v2-2026-12-14*) echo "ja ha Godot neste projeto: $p $cwd"; return 1;; esac;; esac; done; return 0; }
others(){ n=0; for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) n=$((n+1));; esac; done; echo $n; }
wait_free(){ [ -f logs/.janela_ok ] && return 0; t=0; while [ "$(others)" -ge 8 ] && [ $t -lt 900 ]; do echo "aguardando janela livre: $(others) Godots"; sleep 45; t=$((t+45)); done; echo "janela: $(others) Godots apos ${t}s"; touch logs/.janela_ok; }
run(){ tag=$1; cage=$2; shift 2; guard || exit 3; wait_free; echo "== $tag $cage $*"; timeout 900 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_perna.gd -- cage=res://$cage tag=$tag "$@" > logs/render${tag}.log 2>&1; echo "$tag exit=$? script_err=$(grep -c 'SCRIPT ERROR' logs/render${tag}.log) renders=$(ls renders/${tag}_*.png 2>/dev/null | wc -l)"; }
BASE="breast=b2 thigh=a hands=res://hands_pov_Q10.glb dose=1.0 qdose=1.0 rdose=1.0 rthigh=1.0 ndose=1.0 sdose=1.0 bdose=1.0 npdose=1.0 thdose=1.0 udose=1.0 vdose=1.0 xdose=0.0"
mkdir -p logs renders proj/.godot/imported import_proj
if [ "$1" = import ]; then
  cp proj/project.godot import_proj/ 2>/dev/null
  for f in hands_pov_Q10.glb penis_hibana.glb cage_V20_t10.glb cage_perna_p012.glb cage_perna_v2.glb; do
    guard || exit 3; wait_free
    cp proj/$f import_proj/
    timeout 900 xvfb-run -a $G --path import_proj --import --quit > logs/import_${f}.log 2>&1; echo "import $f exit=$?"
    cp import_proj/.godot/imported/* proj/.godot/imported/ 2>/dev/null
    cp import_proj/*.import proj/ 2>/dev/null
    rm -f import_proj/$f
  done
  ls proj/.godot/imported/ | head -30; exit 0
fi
# base/stack preservados (renders A_* copiados da aplicacao, mesmo GLB/dict)
run Vp3_5 cage_perna_p012.glb $BASE dict=depoisO1_p3long5 legstack=0.0
run Vp3_10 cage_perna_p012.glb $BASE dict=depoisO1_p3long10 legstack=0.0
run Vp3_5s05 cage_perna_p012.glb $BASE dict=depoisO1_p3long5 legstack=0.5
run Vfull5 cage_perna_v2.glb $BASE dict=depoisO1_p3long5 legstack=0.0 seam=1.0 knee=1.0
run VDIAG cage_perna_v2.glb $BASE dict=depoisO1_p3long5 legstack=0.0 seam=1.0 knee=1.0 diag=1
echo DONE_V2
