# Veredito (pela letra: PASSA só se 100% dos casos passam)

Critérios declarados em 2026-12-13 (CRITERIA.md / src/criteria.gd).

| Critério | Passou/Total | Veredito |
|---|---|---|
| 1a_contato | 9/16 | FALHA |
| 1b_pen_fechar | 4/16 | FALHA |
| 1c_para_na_superficie | 3/16 | FALHA |
| 2a_forca_por_dedo | 1/16 | FALHA |
| 2b_volume_segurar | 2/16 | FALHA |
| 2c_bojo | 8/16 | FALHA |
| 2d_sem_cratera | 7/16 | FALHA |
| 3a_escorregamento | 0/16 | FALHA |
| 3b_levantou | 7/16 | FALHA |
| 3c_strain_max | 3/16 | FALHA |
| 3d_strain_frac | 2/16 | FALHA |
| 3e_pen_mover | 7/16 | FALHA |
| 4a_freq | 2/16 | FALHA |
| 4b_amort | 3/16 | FALHA |
| 4c_assentamento | 2/16 | FALHA |
| 4d_sem_pop | 2/16 | FALHA |
| 5a_volume_corrida | 0/2 | FALHA |
| 5b_custo_desktop_p95 | 0/1 | FALHA |
| 5c_custo_celular_estimado | 0/1 | FALHA |

5c usa fator celular/desktop = 4.0 **assumido** (não medido em aparelho).

## Custo por sessão

| Sessão | Resolução | step p50 | step p95 | step máx | arrays de malha p95 | medição p95 |
|---|---|---|---|---|---|---|
| C | high | 429.396 | 2013.266 | 9126.267 | 64.949 | 688.720 |
