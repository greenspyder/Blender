#!/bin/bash
# Render v8: refino F10 hip50 tor2eq yaw20 + controles matriz.
# 1 Godot neste projeto (guard /proc exe+cwd), OUT_DIR v8, sem pkill amplo.
# Espera cortesia: Godot de nadegas22/ bracos21/ maos22 ou >=5 Godots.
cd ~/workspace/scratch/perna-titjob-aplicacao-v8-2026-12-14
grep -q 'perna-titjob-aplicacao-v8-2026-12-14/renders' proj/render_perna.gd || { echo "OUT_DIR ERRADO"; exit 9; }
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
guard(){ for gp in /proc/[0-9]*; do exe=$(readlink $gp/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $gp/cwd 2>/dev/null); case "$cwd" in *perna-titjob-aplicacao-v8-2026-12-14*) echo "ja ha Godot neste projeto: $gp $cwd"; return 1;; esac;; esac; done; return 0; }
others(){ on=0; for op in /proc/[0-9]*; do exe=$(readlink $op/exe 2>/dev/null); case "$exe" in *Godot*) on=$((on+1));; esac; done; echo $on; }
priority_busy(){ for op in /proc/[0-9]*; do exe=$(readlink $op/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $op/cwd 2>/dev/null); case "$cwd" in *nadegas-pose-deformacao-v22*|*titjob-bracos-v21*|*maos-v22*) echo "$cwd"; return 0;; esac;; esac; done; return 1; }
wait_free(){ wt=0; while { [ "$(others)" -ge 5 ] || priority_busy >/dev/null; } && [ $wt -lt 1500 ]; do echo "aguardando janela (nadegas22/bracos21/maos22): $(others) Godots prioridade=$(priority_busy)"; sleep 45; wt=$((wt+45)); done; echo "janela: $(others) Godots apos ${wt}s prioridade=$(priority_busy || echo livre)"; }
run(){ tag=$1; cage=$2; dict=$3; shift 3; if [ ! -f "proj/dicts/${dict}.json" ]; then echo "SKIP $tag dict ausente ${dict} (tor2eq sem solucao, rotulado na folha)"; return 0; fi; if [ -f probe_${tag}.json ] && [ -f renders/${tag}_front.png ] && [ -f renders/${tag}_quarter.png ] && [ -f renders/${tag}_profile.png ] && [ -f renders/${tag}_groin.png ]; then echo "SKIP $tag ja completo (probe+front/quarter/profile/groin; vistas extras apagadas por quota regeneravel)"; return 0; fi; guard || exit 3; wait_free; echo "== $tag $cage dict=$dict $*"; timeout 900 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_perna.gd -- cage=res://$cage tag=$tag dict=$dict "$@" > logs/render${tag}.log 2>&1; ec=$?; echo "$tag exit=$ec script_err=$(grep -c 'SCRIPT ERROR' logs/render${tag}.log) renders=$(ls renders/${tag}_*.png 2>/dev/null | wc -l) hidden=$(grep -o 'hidden_n=[0-9]*' logs/render${tag}.log | head -1)"; rm -f renders/${tag}_face.png renders/${tag}_chestprof.png renders/${tag}_nipclose.png renders/${tag}_gripclose.png renders/${tag}_f080close.png; }
BASE="breast=b2 thigh=a hands=res://hands_pov_Q10.glb dose=1.0 qdose=1.0 rdose=1.0 rthigh=1.0 ndose=1.0 sdose=1.0 bdose=1.0 npdose=1.0 thdose=1.0 udose=1.0 vdose=1.0 xdose=0.0 legstack=0.0 rotula=1.0 legdose=0.0 canela=1.0 cauda=0.0"
mkdir -p logs renders proj/.godot/imported import_proj
if [ "$1" = import ]; then
  cp proj/project.godot import_proj/ 2>/dev/null
  for f in hands_pov_Q10.glb penis_hibana.glb cage_perna_p5.glb; do
    if ls proj/.godot/imported/${f}-*.scn >/dev/null 2>&1 && [ "$(ls -t proj/.godot/imported/${f}-*.scn | head -1)" -nt proj/$f ]; then echo "SKIP import $f (.scn mais novo que GLB)"; continue; fi
    guard || exit 3; wait_free
    cp proj/$f import_proj/
    timeout 900 xvfb-run -a $G --path import_proj --import --quit > logs/import_${f}.log 2>&1; echo "import $f exit=$?"
    cp import_proj/.godot/imported/* proj/.godot/imported/ 2>/dev/null
    cp import_proj/*.import proj/ 2>/dev/null
    rm -f import_proj/$f
  done
  ls -la --time-style=full-iso proj/.godot/imported/ | head -30; exit 0
fi
# controles matriz quad90tor yaw20
run C_f5y20 cage_perna_p5.glb depoisO1_p3long5_0_quad90tor_yaw20_v8 $BASE
run C_f10q90y20 cage_perna_p5.glb depoisO1_p3long10_0_quad90tor_yaw20_v8 $BASE
run C_f125y20 cage_perna_p5.glb depoisO1_p3long12_5_quad90tor_yaw20_v8 $BASE
run C_f15y20 cage_perna_p5.glb depoisO1_p3long15_0_quad90tor_yaw20_v8 $BASE
# candidato yaw15/20/25
run R_h50y15 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw15_v8 $BASE
run R_h50y20 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw20_v8 $BASE
run R_h50y25 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw25_v8 $BASE
# fracao quadril
run R_h25y20 cage_perna_p5.glb depoisO1_p3long10_0_hip25canelator2eq_yaw20_v8 $BASE
run R_h375y20 cage_perna_p5.glb depoisO1_p3long10_0_hip37_5canelator2eq_yaw20_v8 $BASE
run R_h625y20 cage_perna_p5.glb depoisO1_p3long10_0_hip62_5canelator2eq_yaw20_v8 $BASE
run R_h75y20 cage_perna_p5.glb depoisO1_p3long10_0_hip75canelator2eq_yaw20_v8 $BASE
# P3long em torno de 10
run R_f75h50y20 cage_perna_p5.glb depoisO1_p3long7_5_hip50canelator2eq_yaw20_v8 $BASE
run R_f875h50y20 cage_perna_p5.glb depoisO1_p3long8_75_hip50canelator2eq_yaw20_v8 $BASE
run R_f1125h50y20 cage_perna_p5.glb depoisO1_p3long11_25_hip50canelator2eq_yaw20_v8 $BASE
run R_f125h50y20 cage_perna_p5.glb depoisO1_p3long12_5_hip50canelator2eq_yaw20_v8 $BASE
# pitch alvo extremos
run R_h50p12 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw20_pitch12_0_v8 $BASE
run R_h50p5 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw20_pitch5_0_v8 $BASE
# sem casaco (excecao rotulada, sem roupa verdade)
run S_h50y20 cage_perna_p5.glb depoisO1_p3long10_0_hip50canelator2eq_yaw20_v8 $BASE hidecoat=1
run S_f10q90y20 cage_perna_p5.glb depoisO1_p3long10_0_quad90tor_yaw20_v8 $BASE hidecoat=1
run S_f125y20 cage_perna_p5.glb depoisO1_p3long12_5_quad90tor_yaw20_v8 $BASE hidecoat=1
echo DONE_V8_RENDER
