#!/bin/bash
# Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao `max_local`; Lucas/PC/S25 portao final.
# v22 fan REAL: pa/pb x base/ass/ride/amazon rear+profile afastado; body_010*(casaco excecao Lucas)+dress_001*+panties_001* hide normativo +body_009*(sapatos excecao rotulada provada no probe) ocultos.
# ctrl/antes pb v21: renders v21 reutilizados pelo build (mesmo GLB/camera/luz/hide).
# Um Godot desta frente por vez via /proc/*/exe+cwd, nunca matar processo alheio, Xvfb (headless nao renderiza).
set -u; cd "$(dirname "$0")"
grep -q 'nadegas-pose-deformacao-v24-2026-12-14/renders' proj/render_v24.gd || { echo "[run] OUT_DIR herdado errado"; exit 3; }
GODOT=/home/hatch/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64
wait_free(){ local waited=0; while :; do local busy=0
  for p in /proc/[0-9]*/exe; do exe=$(readlink "$p" 2>/dev/null||true); case "$exe" in *Godot*) cwd=$(readlink "${p%/exe}/cwd" 2>/dev/null||true); case "$cwd" in *nadegas-pose-deformacao-v24*) busy=1;; esac;; esac; done
  load1=$(cut -d' ' -f1 /proc/loadavg)
  if [ "$busy" = 0 ] && awk "BEGIN{exit !($load1 < 16)}"; then echo "[run] janela ok load $(cut -d' ' -f1-3 /proc/loadavg)"; return 0; fi
  [ "$waited" -ge 900 ] && { echo "[run] timeout janela (busy=$busy load=$load1), seguindo nice"; return 0; }
  sleep 20; waited=$((waited+20)); echo "[run] aguardando janela ${waited}s busy=$busy load $(cut -d' ' -f1-3 /proc/loadavg)"; done; }
need_import=0
for g in pa pb; do scn=$(ls proj/.godot/imported/$g.glb-*.scn 2>/dev/null | head -1); if [ -z "$scn" ] || [ ! "$scn" -nt proj/$g.glb ]; then need_import=1; fi; done
if [ "$need_import" = 0 ]; then echo "[run] import skip .scn mais novos que GLBs"; ls -lt proj/.godot/imported/*.scn | head -3;
else wait_free || exit 4; echo "[run] import $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
nice -n 10 timeout 1500 xvfb-run -a "$GODOT" --path proj --import --quit > logs_import.txt 2>&1; echo "import exit=$?"; fi
for v in pa pb; do
  # renders mais novos que GLB e .scn contam; velhos sao refeitos
  fresh=0; for f in renders/${v}_*.png; do [ -e "$f" ] && [ "$f" -nt proj/$v.glb ] && fresh=$((fresh+1)); done
  if [ "$fresh" -ge 8 ]; then echo "[skip] $v ja tem $fresh renders novos"; else
    wait_free || exit 4; echo "[chunk] $v $(date +%T) load $(cut -d' ' -f1-3 /proc/loadavg)"
    nice -n 10 timeout 1500 xvfb-run -a "$GODOT" --path proj --script res://render_v24.gd -- variant=$v poses=base,ass,ride,amazon >> logs_render.txt 2>&1; echo "chunk $v exit=$?"; ls renders/$v_*.png 2>/dev/null | wc -l; fi
done
grep -c "SCRIPT ERROR" logs_render.txt || true; ls renders/*.png | wc -l
