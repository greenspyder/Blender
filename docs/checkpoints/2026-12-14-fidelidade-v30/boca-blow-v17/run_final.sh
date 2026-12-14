#!/bin/bash
set -e
cd ~/workspace/scratch/boca-blow-v17-2026-12-14
./run_godot.sh render_v17.gd --mode=fases --cand=V17F --prefix=v17final_ > logs/v17_final.log 2>&1
tail -n 5 logs/v17_final.log
