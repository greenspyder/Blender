#!/bin/bash
cd ~/workspace/scratch/titjob-protoU-2026-12-14
G=~/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
guard(){ for p in /proc/[0-9]*; do exe=$(readlink $p/exe 2>/dev/null); case "$exe" in *Godot*) cwd=$(readlink $p/cwd 2>/dev/null); case "$cwd" in *titjob-protoU-2026-12-14*) echo "ja ha Godot neste projeto: $p $cwd"; return 1;; esac;; esac; done; return 0; }
run(){ tag=$1; shift; guard || exit 3; echo "== $tag $*"; timeout 900 xvfb-run -a $G --path proj --rendering-driver opengl3 --script res://render_protoU.gd -- cage=res://cage_U20.glb tag=$tag "$@" > render${tag}.log 2>&1; echo "$tag exit=$? script_err=$(grep -c 'SCRIPT ERROR' render${tag}.log) renders=$(ls renders/${tag}_*.png 2>/dev/null | wc -l)"; }
ONLY=$1
BASE="dict=depoisO1 breast=b2 thigh=a hands=res://hands_pov_Q10.glb dose=1.0 qdose=1.0 rdose=1.0 rthigh=1.0 ndose=1.0 sdose=1.0 bdose=1.0 npdose=1.0 thdose=1.0"
if [ "$1" = import ]; then guard || exit 3; timeout 900 xvfb-run -a $G --path proj --import --quit > import_u.log 2>&1; echo "import exit=$?"; ls proj/.godot/imported/cage_U20* 2>/dev/null; exit 0; fi
[ -n "$ONLY" ] && [ "$ONLY" != Uud0vd0 ] || run Uud0vd0 $BASE udose=0.0 vdose=0.0
[ -n "$ONLY" ] && [ "$ONLY" != U10b2 ] || run U10b2 $BASE udose=1.0 vdose=1.0
[ -n "$ONLY" ] && [ "$ONLY" != Uud06 ] || run Uud06 $BASE udose=0.6 vdose=1.0
[ -n "$ONLY" ] && [ "$ONLY" != Uud14 ] || run Uud14 $BASE udose=1.4 vdose=1.0
[ -n "$ONLY" ] && [ "$ONLY" != Uvd0 ] || run Uvd0 $BASE udose=1.0 vdose=0.0
[ -n "$ONLY" ] && [ "$ONLY" != Uvd06 ] || run Uvd06 $BASE udose=1.0 vdose=0.6
[ -n "$ONLY" ] && [ "$ONLY" != Uvd14 ] || run Uvd14 $BASE udose=1.0 vdose=1.4
[ -n "$ONLY" ] && [ "$ONLY" != UDIAG ] || run UDIAG $BASE udose=1.0 vdose=1.0 diag=1
echo DONE_U
