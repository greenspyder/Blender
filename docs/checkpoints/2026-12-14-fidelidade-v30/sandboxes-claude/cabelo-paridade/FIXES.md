# FIXES — rodada de paridade do cabelo no Godot (2026-12-13/14)

Nenhum script do pacote alterado. Desvios operacionais:

1. `--import` inicial antes da rodada.
2. A rodada completa (`tools/run_parity_godot.sh`) foi morta por reinício da VM durante `godot_legacy/L4_so_ombros` (load até ~40, dezenas de Godots de outras frentes). Retomada manual só do restante, com os mesmos parâmetros do script: `godot_legacy L4`, `L5`/`L6` nos dois modos e invariância de taxa 30/120 Hz. Réplica (double/float32, corrigido/antigo) já tinha rodado na primeira tentativa.
3. `parity/report.py --gate` completo estourou dois timeouts sob contenção (o relatório compara todos os degraus × 5 pares, analisando cada CSV de 3600 quadros). O gate foi verificado diretamente pela mesma função que o relatório usa (`compare_metrics.compare` em L6: double×godot, float32×godot, invariância 30/120, e legacy float32×godot_legacy / double_legacy×godot_legacy). `parity/out/PARITY_REPORT.md` continua sendo a versão do autor (sem engine) — não foi regenerado.
4. Config que faltava (`C_F2_v5_a75`) rodada depois do gate, via `CONFIGS="C_F2_v5_a75" ./tools/run_all.sh` (30/60/120 Hz + analyze). CPU contaminada pela contenção — não vale como custo.

## Resultado

- Gate L6 corrigido: paridade engine × réplica double E float32 (engine idêntica à float32, dif. 0 em todas as métricas).
- Legacy: engine idêntica à réplica float32_legacy (dif. 0) e divergente da double_legacy exatamente nos números da v5 (dobra 136,3°, settle 3,317 s, overshoot 7,017, balanço 734 mm) — causa float32 confirmada em engine real.
- Invariância de taxa 30/120 Hz: paridade.
- C_F2_v5_a75 no Godot: dobra 69,5°, farpa 26,6°, settle 1,22 s, overshoot 0,79, balanço 60 mm, invariância 0,00 — mesmos números da réplica; reprova C2a/C4/C8 (+C7 CPU contaminada).
