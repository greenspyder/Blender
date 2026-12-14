# Relatório de paridade — C_F2_v3 (gerado por parity/report.py)

Tolerâncias pré-registradas: parity/tolerances.json (hash em parity/PRE_RUN_HASHES.txt).

> **Engine não executada:** não há parity/out/godot/. Rode tools/run_parity_godot.sh com Godot 4.7.2.

### Réplica double × réplica float32 (gatilho inelástico corrigido)

| degrau | 1º passo > 1e-5 m | 1ª divergência > 1 mm | 1ª diferença de contato | máx |Δx| | métricas finais |
|---|---|---|---|---|---|
| L0_voo_livre | tick 14, mecha 20 k7 (col -1/-1) | — | — | 0.00035 m | PARIDADE |
| L1_so_cabeca | tick 21, mecha 13 k8 (col -1/-1) | — | — | 0.00042 m | PARIDADE |
| L2_so_pescoco | tick 12, mecha 20 k8 (col -1/-1) | — | — | 0.00078 m | PARIDADE |
| L3_so_tronco | tick 12, mecha 20 k8 (col -1/-1) | tick 25, mecha 20 k9 (col 2/-1) | tick 25, mecha 20 k8 (col 2/-1) | 0.2 m | PARIDADE |
| L4_so_ombros | tick 5, mecha 1 k9 (col -1/-1) | tick 28, mecha 11 k9 (col -1/-1) | tick 27, mecha 19 k8 (col -1/3) | 0.21 m | PARIDADE |
| L5_todos_sem_inelastico | tick 4, mecha 1 k9 (col -1/-1) | tick 30, mecha 13 k9 (col -1/-1) | tick 35, mecha 14 k9 (col 2/-1) | 0.0043 m | PARIDADE |
| L6_referencia | tick 5, mecha 1 k9 (col -1/-1) | tick 30, mecha 13 k9 (col -1/-1) | tick 35, mecha 15 k9 (col 2/-1) | 0.0043 m | PARIDADE |

### Réplica double × réplica float32 (gatilho antigo — reproduz a divergência)

| degrau | 1º passo > 1e-5 m | 1ª divergência > 1 mm | 1ª diferença de contato | máx |Δx| | métricas finais |
|---|---|---|---|---|---|
| L0_voo_livre | tick 14, mecha 20 k7 (col -1/-1) | — | — | 0.00035 m | PARIDADE |
| L1_so_cabeca | tick 1, mecha 27 k3 (col -1/-1) | tick 2, mecha 11 k1 (col -1/-1) | tick 2, mecha 27 k1 (col 0/-1) | 0.6 m | DIVERGE (settle_max_s, overshoot_max, eye_frames_fraction, bang_motion_mm, swing_long_mm) |
| L2_so_pescoco | tick 1, mecha 27 k3 (col -1/-1) | tick 2, mecha 11 k1 (col -1/-1) | tick 18, mecha 20 k5 (col 1/-1) | 0.61 m | DIVERGE (kink_max_deg, settle_max_s, overshoot_max, jitter_rms_mm, eye_frames_fraction, bang_motion_mm, swing_long_mm) |
| L3_so_tronco | tick 1, mecha 27 k3 (col -1/-1) | tick 2, mecha 11 k1 (col -1/-1) | tick 18, mecha 20 k7 (col 2/-1) | 0.61 m | DIVERGE (pen_max_mm, kink_max_deg, free_tip_max_deg, settle_max_s, overshoot_max, eye_frames_fraction, bang_motion_mm, swing_long_mm) |
| L4_so_ombros | tick 1, mecha 1 k9 (col -1/-1) | tick 1, mecha 1 k9 (col -1/-1) | tick 2, mecha 0 k7 (col 3/-1) | 0.61 m | DIVERGE (kink_max_deg, settle_max_s, overshoot_max, jitter_rms_mm, eye_frames_fraction, bang_motion_mm, swing_long_mm) |
| L5_todos_sem_inelastico | tick 4, mecha 1 k9 (col -1/-1) | tick 30, mecha 13 k9 (col -1/-1) | tick 35, mecha 14 k9 (col 2/-1) | 0.0043 m | PARIDADE |
| L6_referencia | tick 1, mecha 1 k9 (col -1/-1) | tick 1, mecha 1 k9 (col -1/-1) | tick 2, mecha 0 k7 (col 3/-1) | 0.6 m | DIVERGE (kink_max_deg, free_tip_max_deg, settle_max_s, overshoot_max, jitter_rms_mm, eye_frames_fraction, bang_motion_mm, swing_long_mm) |

#### Métricas finais, L6 (réplica double × réplica float32)

| métrica | réplica double | réplica float32 | dif. | tolerância | ok |
|---|---|---|---|---|---|
| pen_max_mm | 0 | 0 | 0 | ±0.1 | ✓ |
| kink_max_deg | 114.3 | 114.3 | 0.001 | ±2 | ✓ |
| free_tip_max_deg | 2.907 | 2.904 | 0.003 | ±2 | ✓ |
| settle_max_s | 1.983 | 1.983 | 0 | ±0.05 | ✓ |
| overshoot_max | 1.997 | 1.997 | 0.000165 | ±0.05 | ✓ |
| jitter_rms_mm | 0.003559 | 0.003574 | 1.55e-05 | ±0.01 | ✓ |
| eye_frames_fraction | 0.0075 | 0.0075 | 0 | ±0.005 | ✓ |
| eye_settled_max | 0 | 0 | 0 | ±0 | ✓ |
| bang_motion_mm | 67.61 | 67.61 | 0.00181 | ±2 | ✓ |
| swing_long_mm | 413.8 | 413.8 | 1.81e-05 | ±5% | ✓ |

**Paridade das métricas finais: SIM**

#### Métricas finais, L6 (double (antigo) × float32 (antigo))

| métrica | double (antigo) | float32 (antigo) | dif. | tolerância | ok |
|---|---|---|---|---|---|
| pen_max_mm | 0 | 0 | 0 | ±0.1 | ✓ |
| kink_max_deg | 114.6 | 136.3 | 21.7 | ±2 | ✗ |
| free_tip_max_deg | 2.907 | 5.675 | 2.77 | ±2 | ✗ |
| settle_max_s | 1.983 | 3.317 | 1.33 | ±0.05 | ✗ |
| overshoot_max | 1.985 | 7.017 | 5.03 | ±0.05 | ✗ |
| jitter_rms_mm | 0.003576 | 0.287 | 0.283 | ±0.01 | ✗ |
| eye_frames_fraction | 0.008611 | 0.02 | 0.0114 | ±0.005 | ✗ |
| eye_settled_max | 0 | 0 | 0 | ±0 | ✓ |
| bang_motion_mm | 68.18 | 87.79 | 19.6 | ±2 | ✗ |
| swing_long_mm | 407.7 | 734 | 0.8 | ±5% | ✗ |

**Paridade das métricas finais: NÃO**

