#!/bin/bash
cd ~/workspace/scratch/fluido-v24-2026-12-14
python3 edit_v24.py || exit 1
run(){ echo "=== $1 $2"; FLUID_MODE=$1 ./run_godot.sh res://fluid_proto_render.tscn -- $2 > $3 2>&1; grep -E "\[harness\] (hide|DONE)|SCRIPT ERROR|godot rc" $3 | tail -n 4; }
run v24 "pose=blow out=$PWD/renders/v24 times=7,10,13 cams=frontal,stage fdist=0.66 fup=0.07" v24_blow.log
run v24a "pose=blow out=$PWD/renders/v24a times=7,10,13 cams=frontal,stage fdist=0.66 fup=0.07" v24a_blow.log
run v24 "pose=blow out=$PWD/renders/v24 times=10 cams=frontal fdist=0.66 fup=0.07 depthsmm=-20,0,20" v24_depth.log
run v24 "pose=cum out=$PWD/renders/v24 times=6,13 cams=close,stage" v24_cum.log
run v24a "pose=cum out=$PWD/renders/v24a times=6,13 cams=close,stage" v24a_cum.log
echo ALL_DONE
