# Resumo — fonte: **reference_port** — limiares v1

> Porta de referência em C (double), fora do Godot. CPU não representativa e C7 não avaliado. Não é veredito do Godot.

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive | REPROVA | 133.90 | 53.6 | 19.1 | 0.72 | 0.57 | 0.000 | 2 | 57.2 | 40.4 | 393 | 0.00 | 0.017 / 0.032 |
| B_spring_si | REPROVA | 0.00 | 180.0 | 165.0 | não assenta | 2.96 | 1.113 | 2 | 56.8 | 68.0 | 665 | 0.00 | 0.094 / 0.151 |
| C_spring_cone | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.6 | 61.1 | 708 | 0.00 | 0.111 / 0.198 |
| D_cone_weak | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 61.1 | 64.3 | 904 | 0.00 | 0.117 / 0.221 |
| C_F1 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.2 | 26.0 | 708 | 0.00 | 0.117 / 0.209 |
| C_F2 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 0 | 0.9 | 68.3 | 708 | 0.00 | 0.111 / 0.182 |
| D_F1 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 60.8 | 26.0 | 904 | 0.00 | 0.108 / 0.184 |
| D_F2 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 0 | 8.0 | 68.3 | 904 | 0.00 | 0.102 / 0.174 |
| C_F2_process (controle) | REPROVA | 0.00 | 122.4 | 3.4 | 3.23 | 7.89 | 0.057 | 0 | 1.0 | 64.0 | 589 | 384.93 | 0.109 / 0.170 |
| D_F2_process (controle) | REPROVA | 0.14 | 140.8 | 67.1 | não assenta | 1.51 | 1.174 | 0 | 9.4 | 64.0 | 808 | 315.70 | 0.103 / 0.151 |
| B_spring_si_v2 | REPROVA | 0.00 | 150.9 | 124.7 | 2.03 | 1.90 | 0.376 | 2 | 58.0 | 62.0 | 390 | 0.00 | 0.189 / 0.301 |
| C_spring_cone_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.7 | 57.5 | 415 | 0.00 | 0.188 / 0.250 |
| D_cone_weak_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 2 | 61.1 | 60.2 | 819 | 0.00 | 0.187 / 0.301 |
| C_F1_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.4 | 26.4 | 415 | 0.00 | 0.211 / 0.328 |
| C_F2_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 0 | 0.8 | 67.6 | 415 | 0.00 | 0.194 / 0.332 |
| D_F1_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 2 | 60.8 | 26.4 | 819 | 0.00 | 0.175 / 0.265 |
| D_F2_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 0 | 7.6 | 67.6 | 819 | 0.00 | 0.182 / 0.224 |
| C_F2_v2_process (controle) | REPROVA | 0.00 | 116.8 | 3.2 | 2.06 | 2.20 | 0.081 | 0 | 0.9 | 61.7 | 338 | 153.63 | 0.184 / 0.214 |
| D_F2_v2_process (controle) | REPROVA | 0.00 | 143.6 | 136.1 | não assenta | 1.88 | 1.648 | 0 | 7.7 | 61.7 | 770 | 357.23 | 0.185 / 0.237 |
| B_spring_si_v3 | REPROVA | 0.00 | 107.2 | 124.5 | 2.02 | 1.44 | 0.378 | 2 | 59.1 | 61.3 | 390 | 0.00 | 0.177 / 0.289 |
| C_spring_cone_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 2 | 58.2 | 57.6 | 414 | 0.00 | 0.196 / 0.298 |
| D_cone_weak_v3 | REPROVA | 0.00 | 120.4 | 136.7 | não assenta | 0.70 | 1.641 | 2 | 61.3 | 59.8 | 808 | 0.00 | 0.186 / 0.302 |
| C_F1_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 2 | 56.4 | 26.4 | 414 | 0.00 | 0.197 / 0.312 |
| C_F2_v3 | REPROVA | 0.00 | 114.3 | 2.9 | 1.98 | 2.00 | 0.004 | 0 | 0.8 | 67.6 | 414 | 0.00 | 0.170 / 0.230 |
| D_F1_v3 | REPROVA | 0.00 | 120.4 | 136.7 | não assenta | 0.70 | 1.641 | 2 | 59.7 | 26.4 | 808 | 0.00 | 0.194 / 0.311 |
| D_F2_v3 | REPROVA | 0.00 | 120.4 | 136.7 | não assenta | 1.06 | 1.641 | 0 | 6.6 | 67.6 | 808 | 0.00 | 0.186 / 0.314 |
| C_F2_v3_process (controle) | REPROVA | 0.00 | 114.3 | 3.2 | 2.07 | 2.20 | 0.081 | 0 | 1.5 | 61.3 | 336 | 153.63 | 0.201 / 0.390 |
| D_F2_v3_process (controle) | REPROVA | 0.00 | 177.3 | 136.7 | não assenta | 1.14 | 1.641 | 0 | 6.9 | 61.3 | 777 | 338.35 | 0.205 / 0.350 |
| B_spring_si_v4 | REPROVA | 0.00 | 118.6 | 126.5 | 1.28 | 0.73 | 1.368 | 2 | 58.8 | 53.1 | 139 | 0.00 | 0.270 / 0.472 |
| C_spring_cone_v4 | REPROVA | 0.00 | 96.4 | 2.9 | 1.23 | 3.82 | 0.198 | 2 | 58.3 | 51.4 | 185 | 0.00 | 0.290 / 0.454 |
| C_F2_v4 | REPROVA | 0.00 | 96.4 | 2.9 | 1.23 | 3.82 | 0.198 | 0 | 0.1 | 67.6 | 185 | 0.00 | 0.279 / 0.397 |
| D_F2_v4 | REPROVA | 0.74 | 113.4 | 157.0 | não assenta | 1.21 | 29.737 | 17 | 16.9 | 67.6 | 876 | 0.00 | 0.248 / 0.386 |
| C_F2_v4_process (controle) | REPROVA | 0.00 | 121.9 | 3.2 | 2.00 | 3.82 | 0.198 | 0 | 0.3 | 61.3 | 120 | 126.82 | 0.246 / 0.362 |
| C_F2_v5_geom | REPROVA | 0.08 | 87.4 | 26.6 | 2.12 | 2.25 | 0.005 | 0 | 0.7 | 67.6 | 515 | 0.00 | 0.271 / 0.483 |
| C_F2_v5 | REPROVA | 0.06 | 76.7 | 26.6 | 1.85 | 2.19 | 0.008 | 0 | 0.0 | 35.8 | 86 | 0.00 | 0.269 / 0.466 |
| C_F2_v5_a25 | REPROVA | 0.08 | 82.9 | 26.6 | 2.38 | 2.21 | 0.013 | 0 | 0.1 | 49.6 | 169 | 0.00 | 0.360 / 0.539 |
| C_F2_v5_a75 | REPROVA | 0.05 | 69.5 | 26.6 | 1.22 | 0.79 | 0.008 | 0 | 0.0 | 18.5 | 60 | 0.00 | 0.311 / 0.467 |
| C_F2_v5_z07 | REPROVA | 0.08 | 91.7 | 26.6 | 1.88 | 2.28 | 0.004 | 0 | 0.6 | 40.0 | 258 | 0.00 | 0.255 / 0.370 |
| C_F2_v5_process (controle) | REPROVA | 0.09 | 110.4 | 26.6 | 1.93 | 2.19 | 0.011 | 0 | 0.2 | 30.1 | 77 | 95.55 | 0.262 / 0.422 |

Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.

## Reprovações

- **A_vrm_naive**: C1 penetração; C4; C6a olhos; C6b
  - detalhes: C1 penetração 133.90 mm @30; C4 overshoot 0.57 @30; C6a olhos assentado 2 @30; C6b olhos 57.2% @30; C1 penetração 133.90 mm @60; C4 overshoot 0.57 @60; C6a olhos assentado 2 @60; C6b olhos 57.2% @60; C1 penetração 133.90 mm @120; C4 overshoot 0.57 @120; C6a olhos assentado 2 @120; C6b olhos 57.2% @120
- **B_spring_si**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 180.0° @30; C2b farpa 165.0° @30; C3 settle inf s @30; C4 overshoot 2.96 @30; C5a jitter 1.113 mm @30; C6a olhos assentado 2 @30; C6b olhos 56.8% @30; C2a dobra 180.0° @60; C2b farpa 165.0° @60; C3 settle inf s @60; C4 overshoot 2.96 @60; C5a jitter 1.113 mm @60 …
- **C_spring_cone**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 118.9° @30; C3 settle 2.05 s @30; C4 overshoot 7.61 @30; C6a olhos assentado 2 @30; C6b olhos 56.6% @30; C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C6a olhos assentado 2 @60; C6b olhos 56.6% @60; C2a dobra 118.9° @120; C3 settle 2.05 s @120 …
- **D_cone_weak**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 119.2° @30; C2b farpa 46.0° @30; C3 settle 5.17 s @30; C4 overshoot 1.48 @30; C5a jitter 0.519 mm @30; C6a olhos assentado 2 @30; C6b olhos 61.1% @30; C2a dobra 119.2° @60; C2b farpa 46.0° @60; C3 settle 5.17 s @60; C4 overshoot 1.48 @60; C5a jitter 0.519 mm @60 …
- **C_F1**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 118.9° @30; C3 settle 2.05 s @30; C4 overshoot 7.61 @30; C6a olhos assentado 2 @30; C6b olhos 56.2% @30; C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C6a olhos assentado 2 @60; C6b olhos 56.2% @60; C2a dobra 118.9° @120; C3 settle 2.05 s @120 …
- **C_F2**: C2a; C3 settle; C4
  - detalhes: C2a dobra 118.9° @30; C3 settle 2.05 s @30; C4 overshoot 7.61 @30; C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C2a dobra 118.9° @120; C3 settle 2.05 s @120; C4 overshoot 7.61 @120
- **D_F1**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 119.2° @30; C2b farpa 46.0° @30; C3 settle 5.17 s @30; C4 overshoot 1.48 @30; C5a jitter 0.519 mm @30; C6a olhos assentado 2 @30; C6b olhos 60.8% @30; C2a dobra 119.2° @60; C2b farpa 46.0° @60; C3 settle 5.17 s @60; C4 overshoot 1.48 @60; C5a jitter 0.519 mm @60 …
- **D_F2**: C2a; C2b; C3 settle; C4; C5a jitter; C6b
  - detalhes: C2a dobra 119.2° @30; C2b farpa 46.0° @30; C3 settle 5.17 s @30; C4 overshoot 1.48 @30; C5a jitter 0.519 mm @30; C6b olhos 8.0% @30; C2a dobra 119.2° @60; C2b farpa 46.0° @60; C3 settle 5.17 s @60; C4 overshoot 1.48 @60; C5a jitter 0.519 mm @60; C6b olhos 8.0% @60 …
- **C_F2_process**: C2a; C3 settle; C4; C5b invariância
  - detalhes: C2a dobra 119.6° @30; C3 settle 3.23 s @30; C4 overshoot 4.08 @30; C2a dobra 118.9° @60; C3 settle 2.05 s @60; C4 overshoot 7.61 @60; C2a dobra 122.4° @120; C3 settle 2.10 s @120; C4 overshoot 7.89 @120; C5b invariância 384.93 mm
- **D_F2_process**: C2a; C3 settle; C4; C6b; C2b; C5a jitter; C5b invariância
  - detalhes: C2a dobra 119.2° @30; C3 settle 4.43 s @30; C4 overshoot 1.48 @30; C6b olhos 8.1% @30; C2a dobra 119.2° @60; C2b farpa 46.0° @60; C3 settle 5.17 s @60; C4 overshoot 1.48 @60; C5a jitter 0.519 mm @60; C6b olhos 8.0% @60; C2a dobra 140.8° @120; C2b farpa 67.1° @120 …
- **B_spring_si_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 150.9° @30; C2b farpa 124.7° @30; C3 settle 2.03 s @30; C4 overshoot 1.90 @30; C5a jitter 0.376 mm @30; C6a olhos assentado 2 @30; C6b olhos 58.0% @30; C2a dobra 150.9° @60; C2b farpa 124.7° @60; C3 settle 2.03 s @60; C4 overshoot 1.90 @60; C5a jitter 0.376 mm @60 …
- **C_spring_cone_v2**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 113.7° @30; C3 settle 1.98 s @30; C4 overshoot 1.92 @30; C6a olhos assentado 2 @30; C6b olhos 56.7% @30; C2a dobra 113.7° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C6a olhos assentado 2 @60; C6b olhos 56.7% @60; C2a dobra 113.7° @120; C3 settle 1.98 s @120 …
- **D_cone_weak_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 130.4° @30; C2b farpa 136.1° @30; C3 settle inf s @30; C4 overshoot 1.65 @30; C5a jitter 1.648 mm @30; C6a olhos assentado 2 @30; C6b olhos 61.1% @30; C2a dobra 130.4° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.648 mm @60 …
- **C_F1_v2**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 113.7° @30; C3 settle 1.98 s @30; C4 overshoot 1.92 @30; C6a olhos assentado 2 @30; C6b olhos 56.4% @30; C2a dobra 113.7° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C6a olhos assentado 2 @60; C6b olhos 56.4% @60; C2a dobra 113.7° @120; C3 settle 1.98 s @120 …
- **C_F2_v2**: C2a; C3 settle; C4
  - detalhes: C2a dobra 113.7° @30; C3 settle 1.98 s @30; C4 overshoot 1.92 @30; C2a dobra 113.7° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C2a dobra 113.7° @120; C3 settle 1.98 s @120; C4 overshoot 1.92 @120
- **D_F1_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 130.4° @30; C2b farpa 136.1° @30; C3 settle inf s @30; C4 overshoot 1.65 @30; C5a jitter 1.648 mm @30; C6a olhos assentado 2 @30; C6b olhos 60.8% @30; C2a dobra 130.4° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.648 mm @60 …
- **D_F2_v2**: C2a; C2b; C3 settle; C4; C5a jitter; C6b
  - detalhes: C2a dobra 130.4° @30; C2b farpa 136.1° @30; C3 settle inf s @30; C4 overshoot 1.65 @30; C5a jitter 1.648 mm @30; C6b olhos 7.6% @30; C2a dobra 130.4° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.648 mm @60; C6b olhos 7.6% @60 …
- **C_F2_v2_process**: C2a; C3 settle; C4; C5b invariância
  - detalhes: C2a dobra 113.5° @30; C3 settle 2.00 s @30; C4 overshoot 1.85 @30; C2a dobra 113.7° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C2a dobra 116.8° @120; C3 settle 2.06 s @120; C4 overshoot 2.20 @120; C5b invariância 153.63 mm
- **D_F2_v2_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; C5b invariância
  - detalhes: C2a dobra 118.8° @30; C2b farpa 37.0° @30; C3 settle 5.77 s @30; C4 overshoot 1.40 @30; C5a jitter 0.201 mm @30; C2a dobra 130.4° @60; C2b farpa 136.1° @60; C3 settle inf s @60; C4 overshoot 1.65 @60; C5a jitter 1.648 mm @60; C6b olhos 7.6% @60; C2a dobra 143.6° @120 …
- **B_spring_si_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 107.2° @30; C2b farpa 124.5° @30; C3 settle 2.02 s @30; C4 overshoot 1.44 @30; C5a jitter 0.378 mm @30; C6a olhos assentado 2 @30; C6b olhos 59.1% @30; C2a dobra 107.2° @60; C2b farpa 124.5° @60; C3 settle 2.02 s @60; C4 overshoot 1.44 @60; C5a jitter 0.378 mm @60 …
- **C_spring_cone_v3**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 114.3° @30; C3 settle 1.98 s @30; C4 overshoot 2.00 @30; C6a olhos assentado 2 @30; C6b olhos 58.2% @30; C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C6a olhos assentado 2 @60; C6b olhos 58.2% @60; C2a dobra 114.3° @120; C3 settle 1.98 s @120 …
- **D_cone_weak_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 120.4° @30; C2b farpa 136.7° @30; C3 settle inf s @30; C4 overshoot 0.70 @30; C5a jitter 1.641 mm @30; C6a olhos assentado 2 @30; C6b olhos 61.3% @30; C2a dobra 120.4° @60; C2b farpa 136.7° @60; C3 settle inf s @60; C4 overshoot 0.70 @60; C5a jitter 1.641 mm @60 …
- **C_F1_v3**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 114.3° @30; C3 settle 1.98 s @30; C4 overshoot 2.00 @30; C6a olhos assentado 2 @30; C6b olhos 56.4% @30; C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C6a olhos assentado 2 @60; C6b olhos 56.4% @60; C2a dobra 114.3° @120; C3 settle 1.98 s @120 …
- **C_F2_v3**: C2a; C3 settle; C4
  - detalhes: C2a dobra 114.3° @30; C3 settle 1.98 s @30; C4 overshoot 2.00 @30; C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C2a dobra 114.3° @120; C3 settle 1.98 s @120; C4 overshoot 2.00 @120
- **D_F1_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 120.4° @30; C2b farpa 136.7° @30; C3 settle inf s @30; C4 overshoot 0.70 @30; C5a jitter 1.641 mm @30; C6a olhos assentado 2 @30; C6b olhos 59.7% @30; C2a dobra 120.4° @60; C2b farpa 136.7° @60; C3 settle inf s @60; C4 overshoot 0.70 @60; C5a jitter 1.641 mm @60 …
- **D_F2_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6b
  - detalhes: C2a dobra 120.4° @30; C2b farpa 136.7° @30; C3 settle inf s @30; C4 overshoot 1.06 @30; C5a jitter 1.641 mm @30; C6b olhos 6.6% @30; C2a dobra 120.4° @60; C2b farpa 136.7° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.641 mm @60; C6b olhos 6.6% @60 …
- **C_F2_v3_process**: C2a; C3 settle; C4; C5b invariância
  - detalhes: C2a dobra 113.7° @30; C3 settle 2.00 s @30; C4 overshoot 1.91 @30; C2a dobra 114.3° @60; C3 settle 1.98 s @60; C4 overshoot 2.00 @60; C2a dobra 112.1° @120; C3 settle 2.07 s @120; C4 overshoot 2.20 @120; C5b invariância 153.63 mm
- **D_F2_v3_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; C5b invariância
  - detalhes: C2a dobra 177.3° @30; C2b farpa 37.6° @30; C3 settle 5.77 s @30; C4 overshoot 0.90 @30; C5a jitter 0.198 mm @30; C2a dobra 120.4° @60; C2b farpa 136.7° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.641 mm @60; C6b olhos 6.6% @60; C2a dobra 110.3° @120 …
- **B_spring_si_v4**: C2a; C2b; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 118.6° @30; C2b farpa 126.5° @30; C4 overshoot 0.73 @30; C5a jitter 1.368 mm @30; C6a olhos assentado 2 @30; C6b olhos 58.8% @30; C2a dobra 118.6° @60; C2b farpa 126.5° @60; C4 overshoot 0.73 @60; C5a jitter 1.368 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.8% @60 …
- **C_spring_cone_v4**: C2a; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 96.4° @30; C4 overshoot 3.82 @30; C5a jitter 0.198 mm @30; C6a olhos assentado 2 @30; C6b olhos 58.3% @30; C2a dobra 96.4° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.3% @60; C2a dobra 96.4° @120; C4 overshoot 3.82 @120 …
- **C_F2_v4**: C2a; C4; C5a jitter
  - detalhes: C2a dobra 96.4° @30; C4 overshoot 3.82 @30; C5a jitter 0.198 mm @30; C2a dobra 96.4° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; C2a dobra 96.4° @120; C4 overshoot 3.82 @120; C5a jitter 0.198 mm @120
- **D_F2_v4**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 113.4° @30; C2b farpa 157.0° @30; C3 settle inf s @30; C4 overshoot 1.21 @30; C5a jitter 29.737 mm @30; C6a olhos assentado 17 @30; C6b olhos 16.9% @30; C2a dobra 113.4° @60; C2b farpa 157.0° @60; C3 settle inf s @60; C4 overshoot 1.21 @60; C5a jitter 29.737 mm @60 …
- **C_F2_v4_process**: C2a; C3 settle; C4; C5a jitter; C5b invariância
  - detalhes: C2a dobra 121.9° @30; C3 settle 2.00 s @30; C4 overshoot 1.69 @30; C5a jitter 0.171 mm @30; C2a dobra 96.4° @60; C4 overshoot 3.82 @60; C5a jitter 0.198 mm @60; C2a dobra 109.2° @120; C4 overshoot 3.56 @120; C5a jitter 0.134 mm @120; C5b invariância 126.82 mm
- **C_F2_v5_geom**: C2a; C3 settle; C4
  - detalhes: C2a dobra 87.4° @30; C3 settle 2.12 s @30; C4 overshoot 2.25 @30; C2a dobra 87.4° @60; C3 settle 2.12 s @60; C4 overshoot 2.25 @60; C2a dobra 87.4° @120; C3 settle 2.12 s @120; C4 overshoot 2.25 @120
- **C_F2_v5**: C2a; C3 settle; C4; C8 balanço
  - detalhes: C2a dobra 76.7° @30; C3 settle 1.85 s @30; C4 overshoot 2.19 @30; C2a dobra 76.7° @60; C3 settle 1.85 s @60; C4 overshoot 2.19 @60; C2a dobra 76.7° @120; C3 settle 1.85 s @120; C4 overshoot 2.19 @120; C8 balanço 85.8 mm @30; C8 balanço 85.8 mm @60; C8 balanço 85.8 mm @120
- **C_F2_v5_a25**: C2a; C3 settle; C4; C8 balanço
  - detalhes: C2a dobra 82.9° @30; C3 settle 2.38 s @30; C4 overshoot 2.21 @30; C2a dobra 82.9° @60; C3 settle 2.38 s @60; C4 overshoot 2.21 @60; C2a dobra 82.9° @120; C3 settle 2.38 s @120; C4 overshoot 2.21 @120; C8 balanço 168.8 mm @30; C8 balanço 168.8 mm @60; C8 balanço 168.8 mm @120
- **C_F2_v5_a75**: C2a; C4; C8 balanço
  - detalhes: C2a dobra 69.5° @30; C4 overshoot 0.79 @30; C2a dobra 69.5° @60; C4 overshoot 0.79 @60; C2a dobra 69.5° @120; C4 overshoot 0.79 @120; C8 balanço 60.2 mm @30; C8 balanço 60.2 mm @60; C8 balanço 60.2 mm @120
- **C_F2_v5_z07**: C2a; C3 settle; C4
  - detalhes: C2a dobra 91.7° @30; C3 settle 1.88 s @30; C4 overshoot 2.28 @30; C2a dobra 91.7° @60; C3 settle 1.88 s @60; C4 overshoot 2.28 @60; C2a dobra 91.7° @120; C3 settle 1.88 s @120; C4 overshoot 2.28 @120
- **C_F2_v5_process**: C2a; C3 settle; C4; C8 balanço; C5b invariância
  - detalhes: C2a dobra 70.9° @30; C3 settle 1.93 s @30; C4 overshoot 1.86 @30; C2a dobra 76.7° @60; C3 settle 1.85 s @60; C4 overshoot 2.19 @60; C2a dobra 110.4° @120; C3 settle 1.82 s @120; C4 overshoot 2.10 @120; C8 balanço 77.0 mm @30; C8 balanço 85.8 mm @60; C8 balanço 124.1 mm @120 …

## Escala de custo

- C_F2: 31 mechas: 0.111 ms, 62 mechas: 0.214 ms, 124 mechas: 0.442 ms, 248 mechas: 0.948 ms — teto @1.0 ms: None
- D_F2: 31 mechas: 0.102 ms, 62 mechas: 0.218 ms, 124 mechas: 0.425 ms, 248 mechas: 0.853 ms — teto @1.0 ms: None
- C_F2_v2: 31 mechas: 0.194 ms, 62 mechas: 0.393 ms, 124 mechas: 0.781 ms, 248 mechas: 1.539 ms — teto @1.0 ms: None
- D_F2_v2: 31 mechas: 0.182 ms, 62 mechas: 0.386 ms, 124 mechas: 0.745 ms, 248 mechas: 1.511 ms — teto @1.0 ms: None
- C_F2_v3: 31 mechas: 0.170 ms, 62 mechas: 0.386 ms, 124 mechas: 0.800 ms, 248 mechas: 1.581 ms — teto @1.0 ms: None
- D_F2_v3: 31 mechas: 0.186 ms, 62 mechas: 0.391 ms, 124 mechas: 0.812 ms, 248 mechas: 1.595 ms — teto @1.0 ms: None
- C_F2_v4: 31 mechas: 0.279 ms, 62 mechas: 0.501 ms, 124 mechas: 0.999 ms, 248 mechas: 2.011 ms — teto @1.0 ms: None
- D_F2_v4: 31 mechas: 0.248 ms, 62 mechas: 0.498 ms, 124 mechas: 0.976 ms, 248 mechas: 2.008 ms — teto @1.0 ms: None
- C_F2_v5: 31 mechas: 0.269 ms, 62 mechas: 0.600 ms, 124 mechas: 1.110 ms, 248 mechas: 2.166 ms — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa (porta de referência)

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v5_a75: reprova 3 critério(s) C2a, C4, C8; violação normalizada 4.714
- C_F2_v2: reprova 3 critério(s) C2a, C3, C4; violação normalizada 7.878
- C_F2_v3: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.214
- C_F2_v5_geom: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.851
- C_F2_v5_z07: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.899
