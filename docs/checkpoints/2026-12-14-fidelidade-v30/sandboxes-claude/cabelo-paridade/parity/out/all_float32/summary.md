# Resumo — fonte: **reference_port** — limiares v1

> Porta de referência em C (double), fora do Godot. CPU não representativa e C7 não avaliado. Não é veredito do Godot.

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive | REPROVA | 133.91 | 53.6 | 19.1 | 0.72 | 0.57 | 0.000 | 2 | 57.2 | 40.4 | 393 | 0.00 | 0.019 / 0.040 |
| B_spring_si | REPROVA | 0.00 | 180.0 | 164.2 | 3.92 | 2.96 | 1.113 | 2 | 56.8 | 68.0 | 665 | 0.00 | 0.125 / 0.224 |
| C_spring_cone | REPROVA | 0.00 | 118.9 | 3.0 | 2.05 | 7.61 | 0.057 | 2 | 56.6 | 61.1 | 708 | 0.00 | 0.129 / 0.187 |
| D_cone_weak | REPROVA | 0.15 | 119.2 | 46.7 | não assenta | 1.48 | 0.546 | 2 | 61.1 | 64.3 | 905 | 0.00 | 0.127 / 0.228 |
| C_F1 | REPROVA | 0.00 | 118.9 | 3.0 | 2.05 | 7.61 | 0.057 | 2 | 56.2 | 26.0 | 708 | 0.00 | 0.136 / 0.217 |
| C_F2 | REPROVA | 0.00 | 118.9 | 3.0 | 2.05 | 7.61 | 0.057 | 0 | 0.9 | 68.3 | 708 | 0.00 | 0.134 / 0.261 |
| D_F1 | REPROVA | 0.15 | 119.2 | 46.7 | não assenta | 1.48 | 0.546 | 2 | 60.8 | 26.0 | 905 | 0.00 | 0.124 / 0.206 |
| D_F2 | REPROVA | 0.15 | 119.2 | 46.7 | não assenta | 1.48 | 0.546 | 0 | 8.0 | 68.3 | 905 | 0.00 | 0.123 / 0.224 |
| C_F2_process (controle) | REPROVA | 0.00 | 118.9 | 3.0 | 2.05 | 7.61 | 0.057 | 0 | 0.9 | 68.3 | 708 | 0.00 | 0.138 / 0.270 |
| D_F2_process (controle) | REPROVA | 0.15 | 119.2 | 46.7 | não assenta | 1.48 | 0.546 | 0 | 8.0 | 68.3 | 905 | 0.00 | 0.115 / 0.182 |
| B_spring_si_v2 | REPROVA | 0.00 | 151.6 | 125.3 | 2.03 | 1.90 | 0.374 | 2 | 58.0 | 62.0 | 390 | 0.00 | 0.196 / 0.285 |
| C_spring_cone_v2 | REPROVA | 0.00 | 113.6 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.7 | 57.5 | 415 | 0.00 | 0.213 / 0.398 |
| D_cone_weak_v2 | REPROVA | 0.00 | 130.7 | 136.1 | não assenta | 1.65 | 1.663 | 2 | 61.1 | 60.2 | 816 | 0.00 | 0.194 / 0.324 |
| C_F1_v2 | REPROVA | 0.00 | 113.6 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.4 | 26.4 | 415 | 0.00 | 0.206 / 0.338 |
| C_F2_v2 | REPROVA | 0.00 | 113.6 | 2.9 | 1.98 | 1.92 | 0.004 | 0 | 0.8 | 67.6 | 415 | 0.00 | 0.213 / 0.316 |
| D_F1_v2 | REPROVA | 0.00 | 130.7 | 136.1 | não assenta | 1.65 | 1.663 | 2 | 60.8 | 26.4 | 816 | 0.00 | 0.180 / 0.251 |
| D_F2_v2 | REPROVA | 0.00 | 130.7 | 136.1 | não assenta | 1.65 | 1.663 | 0 | 7.6 | 67.6 | 816 | 0.00 | 0.194 / 0.273 |
| C_F2_v2_process (controle) | REPROVA | 0.00 | 113.6 | 2.9 | 1.98 | 1.92 | 0.004 | 0 | 0.8 | 67.6 | 415 | 0.00 | 0.221 / 0.413 |
| D_F2_v2_process (controle) | REPROVA | 0.00 | 130.7 | 136.1 | não assenta | 1.65 | 1.663 | 0 | 7.6 | 67.6 | 816 | 0.00 | 0.197 / 0.295 |
| B_spring_si_v3 | REPROVA | 0.00 | 110.5 | 125.0 | 2.02 | 1.38 | 0.391 | 2 | 59.1 | 61.2 | 390 | 0.00 | 0.200 / 0.306 |
| C_spring_cone_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 2 | 58.2 | 57.6 | 414 | 0.00 | 0.217 / 0.323 |
| D_cone_weak_v3 | REPROVA | 0.00 | 127.5 | 136.6 | não assenta | 0.70 | 1.642 | 2 | 61.4 | 59.8 | 808 | 0.00 | 0.196 / 0.308 |
| C_F1_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 2 | 56.4 | 26.4 | 414 | 0.00 | 0.210 / 0.326 |
| C_F2_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 0 | 0.8 | 67.6 | 414 | 0.00 | 0.211 / 0.300 |
| D_F1_v3 | REPROVA | 0.00 | 127.5 | 136.6 | não assenta | 0.70 | 1.642 | 2 | 59.7 | 26.4 | 808 | 0.00 | 0.224 / 0.366 |
| D_F2_v3 | REPROVA | 0.00 | 127.5 | 136.6 | não assenta | 1.06 | 1.642 | 0 | 6.6 | 67.6 | 808 | 0.00 | 0.202 / 0.284 |
| C_F2_v3_process (controle) | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 0 | 0.8 | 67.6 | 414 | 0.00 | 0.210 / 0.266 |
| D_F2_v3_process (controle) | REPROVA | 0.00 | 127.5 | 136.6 | não assenta | 1.06 | 1.642 | 0 | 6.6 | 67.6 | 808 | 0.00 | 0.207 / 0.353 |
| B_spring_si_v4 | REPROVA | 0.00 | 118.7 | 125.8 | 1.28 | 0.73 | 1.372 | 2 | 58.8 | 53.1 | 139 | 0.00 | 0.245 / 0.316 |
| C_spring_cone_v4 | REPROVA | 0.00 | 96.3 | 2.9 | 1.23 | 3.82 | 0.198 | 2 | 58.3 | 51.4 | 185 | 0.00 | 0.258 / 0.337 |
| C_F2_v4 | REPROVA | 0.00 | 96.3 | 2.9 | 1.23 | 3.82 | 0.198 | 0 | 0.1 | 67.6 | 185 | 0.00 | 0.261 / 0.425 |
| D_F2_v4 | REPROVA | 0.00 | 130.9 | 156.1 | não assenta | 1.22 | 29.760 | 17 | 16.7 | 67.6 | 874 | 0.00 | 0.241 / 0.465 |
| C_F2_v4_process (controle) | REPROVA | 0.00 | 96.3 | 2.9 | 1.23 | 3.82 | 0.198 | 0 | 0.1 | 67.6 | 185 | 0.00 | 0.253 / 0.402 |
| C_F2_v5_geom | REPROVA | 0.08 | 87.4 | 26.6 | 2.12 | 2.25 | 0.005 | 0 | 0.7 | 67.6 | 515 | 0.00 | 0.314 / 0.523 |
| C_F2_v5 | REPROVA | 0.06 | 76.7 | 26.6 | 1.85 | 2.19 | 0.008 | 0 | 0.0 | 35.8 | 86 | 0.00 | 0.346 / 0.592 |
| C_F2_v5_a25 | REPROVA | 0.08 | 82.9 | 26.6 | 2.38 | 2.21 | 0.013 | 0 | 0.1 | 49.6 | 169 | 0.00 | 0.292 / 0.541 |
| C_F2_v5_a75 | REPROVA | 0.05 | 69.5 | 26.6 | 1.22 | 0.79 | 0.008 | 0 | 0.0 | 18.5 | 60 | 0.00 | 0.299 / 0.509 |
| C_F2_v5_z07 | REPROVA | 0.08 | 91.7 | 26.6 | 1.88 | 2.28 | 0.004 | 0 | 0.6 | 40.0 | 258 | 0.00 | 0.306 / 0.517 |
| C_F2_v5_process (controle) | REPROVA | 0.06 | 76.7 | 26.6 | 1.85 | 2.19 | 0.008 | 0 | 0.0 | 35.8 | 86 | 0.00 | 0.329 / 0.515 |

Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.

## Reprovações

- **A_vrm_naive**: C1 penetração; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C1 penetração 133.91 mm @60; C4 overshoot 0.57 @60; C6a olhos assentado 2 @60; C6b olhos 57.2% @60; faltam taxas de render
- **B_spring_si**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 180.0° @60; C2b farpa 164.2° @60; C3 settle 3.92 s @60; C4 overshoot 2.96 @60; C5a jitter 1.113 mm @60; C6a olhos assentado 2 @60; C6b olhos 56.8% @60; faltam taxas de render
- **C_spring_cone**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C6a olhos assentado 2 @60; C6b olhos 56.6% @60; faltam taxas de render
- **D_cone_weak**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 119.2° @60; C2b farpa 46.7° @60; C3 settle inf s @60; C4 overshoot 1.48 @60; C5a jitter 0.546 mm @60; C6a olhos assentado 2 @60; C6b olhos 61.1% @60; faltam taxas de render
- **C_F1**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C6a olhos assentado 2 @60; C6b olhos 56.2% @60; faltam taxas de render
- **C_F2**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; faltam taxas de render
- **D_F1**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 119.2° @60; C2b farpa 46.7° @60; C3 settle inf s @60; C4 overshoot 1.48 @60; C5a jitter 0.546 mm @60; C6a olhos assentado 2 @60; C6b olhos 60.8% @60; faltam taxas de render
- **D_F2**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 119.2° @60; C2b farpa 46.7° @60; C3 settle inf s @60; C4 overshoot 1.48 @60; C5a jitter 0.546 mm @60; C6b olhos 8.0% @60; faltam taxas de render
- **C_F2_process**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; faltam taxas de render
- **D_F2_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 119.2° @60; C2b farpa 46.7° @60; C3 settle inf s @60; C4 overshoot 1.48 @60; C5a jitter 0.546 mm @60; C6b olhos 8.0% @60; faltam taxas de render
- **B_spring_si_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 151.6° @60; C2b farpa 125.3° @60; C3 settle 2.03 s @60; C4 overshoot 1.90 @60; C5a jitter 0.374 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.0% @60; faltam taxas de render
- **C_spring_cone_v2**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 113.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C6a olhos assentado 2 @60; C6b olhos 56.7% @60; faltam taxas de render
- **D_cone_weak_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 130.7° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.663 mm @60; C6a olhos assentado 2 @60; C6b olhos 61.1% @60; faltam taxas de render
- **C_F1_v2**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 113.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C6a olhos assentado 2 @60; C6b olhos 56.4% @60; faltam taxas de render
- **C_F2_v2**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 113.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; faltam taxas de render
- **D_F1_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 130.7° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.663 mm @60; C6a olhos assentado 2 @60; C6b olhos 60.8% @60; faltam taxas de render
- **D_F2_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 130.7° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.663 mm @60; C6b olhos 7.6% @60; faltam taxas de render
- **C_F2_v2_process**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 113.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; faltam taxas de render
- **D_F2_v2_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 130.7° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.663 mm @60; C6b olhos 7.6% @60; faltam taxas de render
- **B_spring_si_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 110.5° @60; C2b farpa 125.0° @60; C3 settle 2.02 s @60; C4 overshoot 1.38 @60; C5a jitter 0.391 mm @60; C6a olhos assentado 2 @60; C6b olhos 59.1% @60; faltam taxas de render
- **C_spring_cone_v3**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C6a olhos assentado 2 @60; C6b olhos 58.2% @60; faltam taxas de render
- **D_cone_weak_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 127.5° @60; C2b farpa 136.6° @60; C3 settle inf s @60; C4 overshoot 0.70 @60; C5a jitter 1.642 mm @60; C6a olhos assentado 2 @60; C6b olhos 61.4% @60; faltam taxas de render
- **C_F1_v3**: C2a; C3 settle; C4; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C6a olhos assentado 2 @60; C6b olhos 56.4% @60; faltam taxas de render
- **C_F2_v3**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; faltam taxas de render
- **D_F1_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 127.5° @60; C2b farpa 136.6° @60; C3 settle inf s @60; C4 overshoot 0.70 @60; C5a jitter 1.642 mm @60; C6a olhos assentado 2 @60; C6b olhos 59.7% @60; faltam taxas de render
- **D_F2_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 127.5° @60; C2b farpa 136.6° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.642 mm @60; C6b olhos 6.6% @60; faltam taxas de render
- **C_F2_v3_process**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; faltam taxas de render
- **D_F2_v3_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; faltam taxas
  - detalhes: C2a dobra 127.5° @60; C2b farpa 136.6° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.642 mm @60; C6b olhos 6.6% @60; faltam taxas de render
- **B_spring_si_v4**: C2a; C2b; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 118.7° @60; C2b farpa 125.8° @60; C4 overshoot 0.73 @60; C5a jitter 1.372 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.8% @60; faltam taxas de render
- **C_spring_cone_v4**: C2a; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 96.3° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.3% @60; faltam taxas de render
- **C_F2_v4**: C2a; C4; C5a jitter; faltam taxas
  - detalhes: C2a dobra 96.3° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; faltam taxas de render
- **D_F2_v4**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; faltam taxas
  - detalhes: C2a dobra 130.9° @60; C2b farpa 156.1° @60; C3 settle inf s @60; C4 overshoot 1.22 @60; C5a jitter 29.760 mm @60; C6a olhos assentado 17 @60; C6b olhos 16.7% @60; faltam taxas de render
- **C_F2_v4_process**: C2a; C4; C5a jitter; faltam taxas
  - detalhes: C2a dobra 96.3° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; faltam taxas de render
- **C_F2_v5_geom**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 87.4° @60; C3 settle 2.12 s @60; C4 overshoot 2.25 @60; faltam taxas de render
- **C_F2_v5**: C2a; C3 settle; C4; C8 balanço; faltam taxas
  - detalhes: C2a dobra 76.7° @60; C3 settle 1.85 s @60; C4 overshoot 2.19 @60; C8 balanço 85.8 mm @60; faltam taxas de render
- **C_F2_v5_a25**: C2a; C3 settle; C4; C8 balanço; faltam taxas
  - detalhes: C2a dobra 82.9° @60; C3 settle 2.38 s @60; C4 overshoot 2.21 @60; C8 balanço 168.8 mm @60; faltam taxas de render
- **C_F2_v5_a75**: C2a; C4; C8 balanço; faltam taxas
  - detalhes: C2a dobra 69.5° @60; C4 overshoot 0.79 @60; C8 balanço 60.2 mm @60; faltam taxas de render
- **C_F2_v5_z07**: C2a; C3 settle; C4; faltam taxas
  - detalhes: C2a dobra 91.7° @60; C3 settle 1.88 s @60; C4 overshoot 2.28 @60; faltam taxas de render
- **C_F2_v5_process**: C2a; C3 settle; C4; C8 balanço; faltam taxas
  - detalhes: C2a dobra 76.7° @60; C3 settle 1.85 s @60; C4 overshoot 2.19 @60; C8 balanço 85.8 mm @60; faltam taxas de render

## Escala de custo

- C_F2: 31 mechas: 0.134 ms — teto @1.0 ms: None
- D_F2: 31 mechas: 0.123 ms — teto @1.0 ms: None
- C_F2_v2: 31 mechas: 0.213 ms — teto @1.0 ms: None
- D_F2_v2: 31 mechas: 0.194 ms — teto @1.0 ms: None
- C_F2_v3: 31 mechas: 0.211 ms — teto @1.0 ms: None
- D_F2_v3: 31 mechas: 0.202 ms — teto @1.0 ms: None
- C_F2_v4: 31 mechas: 0.261 ms — teto @1.0 ms: None
- D_F2_v4: 31 mechas: 0.241 ms — teto @1.0 ms: None
- C_F2_v5: 31 mechas: 0.346 ms — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa (porta de referência)

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v5_a75: reprova 3 critério(s) C2a, C4, C8; violação normalizada 4.714
- C_F2_v2: reprova 3 critério(s) C2a, C3, C4; violação normalizada 7.877
- C_F2_v3: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.215
- C_F2_v5_geom: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.851
- C_F2_v5_z07: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.900
