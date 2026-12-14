#!/bin/bash
set -e
cd ~/workspace/scratch/boca-blow-v18-2026-12-14
./run_godot.sh render_v18.gd --mode=fases --cand=V18F --prefix=v18final_ > logs/v18_final.log 2>&1
tail -n 5 logs/v18_final.log
