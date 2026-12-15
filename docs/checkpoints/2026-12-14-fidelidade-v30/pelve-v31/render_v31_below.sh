#!/bin/bash
# Pelve v31 forma topo taper_top9/7: below normativo (body_010 visivel, hide so dress_001/panties_001) v31a/v31b + ass rear.
# Controles v19f/v27x/v28a/v29a/v30b: renders v30 reutilizados hash-identicos (declarado), nao re-renderizados.
cd /home/hatch/workspace/scratch/pelve-v31-2026-12-14
export PYTHONDONTWRITEBYTECODE=1
GODOT=$HOME/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
for d in /proc/[0-9]*; do
  exe=$(readlink "$d/exe" 2>/dev/null)
  case "$exe" in *Godot_v4*)
    cwd=$(readlink "$d/cwd" 2>/dev/null)
    case "$cwd" in /home/hatch/workspace/scratch/pelve-v31-2026-12-14*) echo "JA RODANDO $d cwd=$cwd"; exit 1;; esac;; esac
done
echo "render v31 below comeca $(date +%T) godots_ativos=$(for d in /proc/[0-9]*; do exe=$(readlink $d/exe 2>/dev/null); case "$exe" in *Godot_v4*) echo x;; esac; done | wc -l)"

# Prioridade BAIXA atras nadegas22/bracos21/maos22: aguardar janela sem Godot de outra frente antes de cada render.
# Espera estrita faminta declarada: 05:03-05:43 BRT so 1/8 below renderizou (frentes encadeando Godot, janela zero nunca abriu apos o 1o);
# espera limitada a 180s/render declarada aqui/no log, depois UM render no proprio projeto com nice -n 10 (licao v29 diag).
espera_janela() { local t=0; while :; do local outros=0; for d in /proc/[0-9]*; do exe=$(readlink "$d/exe" 2>/dev/null); case "$exe" in *Godot_v4*) cwd=$(readlink "$d/cwd" 2>/dev/null); case "$cwd" in /home/hatch/workspace/scratch/pelve-v31-2026-12-14*) ;; *) outros=$((outros+1));; esac;; esac; done; [ "$outros" -eq 0 ] && return 0; [ $t -ge 180 ] && { echo "JANELA NAO ABRIU em 180s godots_outros=$outros; prioridade baixa ja aguardou estrito 05:03-05:43 BRT, prosseguindo UM render no proprio projeto nice"; return 0; }; [ $((t % 300)) -eq 0 ] && echo "aguardando janela render prioridade baixa $(date +%T) godots_outros=$outros"; sleep 20; t=$((t+20)); done; }
N=0; FAIL=0
run() { if [ -f "out/${1}_${2}_${3}.png" ] && [ -f "logs_${1}_${2}_${3}.log" ] && grep -q "loader v6 OK" "logs_${1}_${2}_${3}.log" && [ "out/${1}_${2}_${3}.png" -nt "data/${2#diag}_${1}.json" ] && [ "out/${1}_${2}_${3}.png" -nt "game/tools_proto/proto_harness.gd" ]; then echo "SKIP pronto $1 $2 $3"; return; fi; espera_janela || { FAIL=$((FAIL+1)); return; }; N=$((N+1)); echo "=== $1 $2 $3 $(date +%T)"; timeout 300 nice -n 10 xvfb-run -a "$GODOT" --path game --script res://tools_proto/proto_harness.gd -- render "$1" "$2" "$3" > "logs_${1}_${2}_${3}.log" 2>&1; ec=$?; echo "exit=$ec"; [ $ec -ne 0 ] && FAIL=$((FAIL+1)); grep -E "loader v6|body_010 normativo|DIAG hide|hidden_far|SCRIPT ERROR|hidden=" "logs_${1}_${2}_${3}.log" | head -6; }
for pose in base ride ass; do
  for tag in v31a v31b; do run $pose $tag below; done
done
for tag in v31a v31b; do run ass $tag rear; done
OK=$(grep -l "loader v6 OK" logs_*_v31a_below.log logs_*_v31b_below.log logs_ass_v31a_rear.log logs_ass_v31b_rear.log 2>/dev/null | wc -l); echo "loader v6 OK v31 below+rear logs=$OK esperado=8"; [ "$OK" -ge 8 ] || FAIL=$((FAIL+1))
ERR=$(grep -l "SCRIPT ERROR" logs_*v31*.log 2>/dev/null | wc -l); echo "SCRIPT ERROR v31 logs=$ERR"; [ "$ERR" -eq 0 ] || FAIL=$((FAIL+1))
echo "V31_BELOW_DONE total=$N fail=$FAIL"
[ $FAIL -eq 0 ]
