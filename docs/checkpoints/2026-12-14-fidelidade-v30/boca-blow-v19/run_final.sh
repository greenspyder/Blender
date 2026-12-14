#!/bin/bash
set -e
cd ~/workspace/scratch/boca-blow-v19-2026-12-14
./run_godot.sh render_v19.gd --mode=fases --cand=V19F --prefix=v19final_ > logs/v19_final.log 2>&1
tail -n 5 logs/v19_final.log
