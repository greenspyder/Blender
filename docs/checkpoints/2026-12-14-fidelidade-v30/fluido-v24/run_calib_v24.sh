#!/bin/bash
cd ~/workspace/scratch/fluido-v24-2026-12-14
calib(){ # nome ROOT_ATT ROOT_END CUM_TUBE_ATT CUM_BEAD_SCALE
  echo "=== calib $1 root=$2 end=$3 cumt=$4 bead=$5"
  python3 edit_v24.py $2 $3 $4 $5 || exit 1
  FLUID_MODE=v24 ./run_godot.sh res://fluid_proto_render.tscn -- pose=blow out=$PWD/renders/calib_$1 times=10 cams=frontal fdist=0.66 fup=0.07 > calib_$1_t10.log 2>&1
  grep -E "\[harness\] (hide|DONE)|SCRIPT ERROR|godot rc" calib_$1_t10.log | tail -n 4
  FLUID_MODE=v24 ./run_godot.sh res://fluid_proto_render.tscn -- pose=cum out=$PWD/renders/calib_$1 times=13 cams=close > calib_$1_cum.log 2>&1
  grep -E "\[harness\] (hide|DONE)|SCRIPT ERROR|godot rc" calib_$1_cum.log | tail -n 4
}
calib v24a1 0.060 0.45 0.030 0.975
calib v24b1 0.085 0.50 0.045 0.965
calib v24c1 0.110 0.55 0.060 0.955
calib v24d1 0.085 0.35 0.045 0.965
calib v24e1 0.085 0.65 0.045 0.965
calib v24f1 0.140 0.50 0.045 0.965
python3 calib_measure.py v22 v23 calib_v24a1 calib_v24b1 calib_v24c1 calib_v24d1 calib_v24e1 calib_v24f1 | tee sheets/calib_v24_1.json
echo CALIB1_DONE
