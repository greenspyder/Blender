#!/bin/bash
cd ~/workspace/scratch/fluido-v19-2026-12-14
run(){ echo "=== $1 $2"; FLUID_MODE=$1 ./run_godot.sh res://fluid_proto_render.tscn -- $2 > $3 2>&1; grep -E "\[harness\] (hide|DONE)|mode=|canal dir|ERROR|SCRIPT ERROR" $3 | tail -n 6; }
run v19 "pose=blow out=$PWD/renders/v19 times=7,10,13 cams=frontal,stage fdist=0.66 fup=0.07" v19_blow.log
run v19a "pose=blow out=$PWD/renders/v19a times=7,10,13 cams=frontal,stage fdist=0.66 fup=0.07" v19a_blow.log
run v19 "pose=blow out=$PWD/renders/v19 times=10 cams=frontal fdist=0.66 fup=0.07 depthsmm=-20,0,20" v19_depth.log
run v19 "pose=cum out=$PWD/renders/v19 times=6,13 cams=close,stage" v19_cum.log
run v19a "pose=cum out=$PWD/renders/v19a times=6,13 cams=close,stage" v19a_cum.log
echo ALL_DONE
