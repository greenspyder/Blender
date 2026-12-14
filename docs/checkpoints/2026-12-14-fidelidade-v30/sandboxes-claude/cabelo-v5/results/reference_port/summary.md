# Resumo — fonte: **reference_port** — limiares v1

> Porta de referência em C (double), fora do Godot. CPU não representativa e C7 não avaliado. Não é veredito do Godot.

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive | REPROVA | 133.90 | 53.6 | 19.1 | 0.72 | 0.57 | 0.000 | 2 | 57.2 | 40.4 | 393 | 0.00 | 0.013 / 0.026 |
| B_spring_si | REPROVA | 0.00 | 180.0 | 165.0 | não assenta | 2.96 | 1.113 | 2 | 56.8 | 68.0 | 665 | 0.00 | 0.073 / 0.097 |
| C_spring_cone | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.6 | 61.1 | 708 | 0.00 | 0.082 / 0.105 |
| D_cone_weak | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 61.1 | 64.3 | 904 | 0.00 | 0.078 / 0.100 |
| C_F1 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.2 | 26.0 | 708 | 0.00 | 0.082 / 0.102 |
| C_F2 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 0 | 0.9 | 68.3 | 708 | 0.00 | 0.084 / 0.117 |
| D_F1 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 60.8 | 26.0 | 904 | 0.00 | 0.079 / 0.104 |
| D_F2 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 0 | 8.0 | 68.3 | 904 | 0.00 | 0.098 / 0.118 |
| C_F2_process (controle) | REPROVA | 0.00 | 122.4 | 3.4 | 3.23 | 7.89 | 0.057 | 0 | 1.0 | 64.0 | 589 | 384.93 | 0.083 / 0.110 |
| D_F2_process (controle) | REPROVA | 0.14 | 140.8 | 67.1 | não assenta | 1.51 | 1.174 | 0 | 9.4 | 64.0 | 808 | 315.70 | 0.078 / 0.102 |
| B_spring_si_v2 | REPROVA | 0.00 | 150.9 | 124.7 | 2.03 | 1.90 | 0.376 | 2 | 58.0 | 62.0 | 390 | 0.00 | 0.137 / 0.159 |
| C_spring_cone_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.7 | 57.5 | 415 | 0.00 | 0.146 / 0.168 |
| D_cone_weak_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 2 | 61.1 | 60.2 | 819 | 0.00 | 0.144 / 0.187 |
| C_F1_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 2 | 56.4 | 26.4 | 415 | 0.00 | 0.146 / 0.169 |
| C_F2_v2 | REPROVA | 0.00 | 113.7 | 2.9 | 1.98 | 1.92 | 0.004 | 0 | 0.8 | 67.6 | 415 | 0.00 | 0.145 / 0.167 |
| D_F1_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 2 | 60.8 | 26.4 | 819 | 0.00 | 0.146 / 0.176 |
| D_F2_v2 | REPROVA | 0.00 | 130.4 | 136.1 | não assenta | 1.65 | 1.648 | 0 | 7.6 | 67.6 | 819 | 0.00 | 0.145 / 0.172 |
| C_F2_v2_process (controle) | REPROVA | 0.00 | 116.8 | 3.2 | 2.06 | 2.20 | 0.081 | 0 | 0.9 | 61.7 | 338 | 153.63 | 0.148 / 0.188 |
| D_F2_v2_process (controle) | REPROVA | 0.00 | 143.6 | 136.1 | não assenta | 1.88 | 1.648 | 0 | 7.7 | 61.7 | 770 | 357.23 | 0.143 / 0.173 |
| B_spring_si_v3 | REPROVA | 0.00 | 147.1 | 113.0 | 2.02 | 1.79 | 0.394 | 2 | 59.3 | 61.0 | 375 | 0.00 | 0.143 / 0.208 |
| C_spring_cone_v3 | REPROVA | 0.00 | 114.6 | 2.9 | 1.98 | 1.98 | 0.004 | 2 | 58.4 | 57.4 | 408 | 0.00 | 0.148 / 0.173 |
| D_cone_weak_v3 | REPROVA | 0.00 | 139.3 | 119.4 | não assenta | 0.88 | 1.665 | 2 | 61.3 | 59.4 | 856 | 0.00 | 0.148 / 0.170 |
| C_F1_v3 | REPROVA | 0.00 | 114.6 | 2.9 | 1.98 | 1.98 | 0.004 | 2 | 56.5 | 26.3 | 408 | 0.00 | 0.148 / 0.170 |
| C_F2_v3 | REPROVA | 0.00 | 114.6 | 2.9 | 1.98 | 1.98 | 0.004 | 0 | 0.9 | 68.2 | 408 | 0.00 | 0.149 / 0.170 |
| D_F1_v3 | REPROVA | 0.00 | 139.3 | 119.4 | não assenta | 0.88 | 1.665 | 2 | 59.8 | 26.3 | 856 | 0.00 | 0.148 / 0.168 |
| D_F2_v3 | REPROVA | 0.00 | 139.3 | 119.4 | não assenta | 1.06 | 1.665 | 0 | 6.1 | 68.2 | 856 | 0.00 | 0.146 / 0.168 |
| C_F2_v3_process (controle) | REPROVA | 0.00 | 117.1 | 3.2 | 2.07 | 2.20 | 0.091 | 0 | 1.4 | 61.0 | 325 | 153.63 | 0.148 / 0.171 |
| D_F2_v3_process (controle) | REPROVA | 0.00 | 139.3 | 119.4 | não assenta | 1.14 | 1.665 | 0 | 8.9 | 61.0 | 771 | 338.38 | 0.147 / 0.170 |
| B_spring_si_v4 | REPROVA | 0.00 | 118.5 | 100.0 | 1.28 | 2.39 | 1.247 | 2 | 59.0 | 52.9 | 149 | 0.00 | 0.186 / 0.221 |
| C_spring_cone_v4 | REPROVA | 0.00 | 108.1 | 2.9 | 1.23 | 3.82 | 0.194 | 2 | 58.3 | 51.1 | 185 | 0.00 | 0.194 / 0.231 |
| C_F2_v4 | REPROVA | 0.00 | 108.1 | 2.9 | 1.23 | 3.82 | 0.194 | 0 | 0.1 | 68.2 | 185 | 0.00 | 0.194 / 0.226 |
| D_F2_v4 | REPROVA | 0.00 | 122.3 | 161.8 | não assenta | 1.08 | 29.637 | 16 | 17.4 | 68.2 | 861 | 0.00 | 0.192 / 0.223 |
| C_F2_v4_process (controle) | REPROVA | 0.00 | 117.4 | 3.2 | 2.00 | 3.82 | 0.194 | 0 | 0.3 | 61.0 | 121 | 126.42 | 0.190 / 0.215 |
| C_F2_v5_geom | REPROVA | 0.07 | 90.2 | 26.6 | 2.12 | 2.25 | 0.005 | 0 | 0.8 | 68.2 | 512 | 0.00 | 0.251 / 0.421 |
| C_F2_v5 | REPROVA | 0.06 | 81.5 | 26.6 | 1.85 | 2.17 | 0.008 | 0 | 0.0 | 35.8 | 86 | 0.00 | 0.228 / 0.372 |
| C_F2_v5_a25 | REPROVA | 0.08 | 74.6 | 26.6 | 2.38 | 2.21 | 0.013 | 0 | 0.1 | 49.6 | 167 | 0.00 | 0.331 / 0.492 |
| C_F2_v5_a75 | REPROVA | 0.05 | 69.5 | 26.6 | 1.22 | 0.79 | 0.008 | 0 | 0.0 | 18.5 | 61 | 0.00 | 0.224 / 0.385 |
| C_F2_v5_z07 | REPROVA | 0.08 | 103.3 | 26.6 | 1.88 | 2.28 | 0.004 | 0 | 0.7 | 40.0 | 256 | 0.00 | 0.362 / 0.548 |
| C_F2_v5_process (controle) | REPROVA | 0.09 | 107.7 | 26.6 | 1.93 | 2.17 | 0.011 | 0 | 0.1 | 30.1 | 77 | 95.55 | 0.406 / 0.533 |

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
  - detalhes: C2a dobra 147.1° @30; C2b farpa 113.0° @30; C3 settle 2.02 s @30; C4 overshoot 1.79 @30; C5a jitter 0.394 mm @30; C6a olhos assentado 2 @30; C6b olhos 59.3% @30; C2a dobra 147.1° @60; C2b farpa 113.0° @60; C3 settle 2.02 s @60; C4 overshoot 1.79 @60; C5a jitter 0.394 mm @60 …
- **C_spring_cone_v3**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 114.6° @30; C3 settle 1.98 s @30; C4 overshoot 1.98 @30; C6a olhos assentado 2 @30; C6b olhos 58.4% @30; C2a dobra 114.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.98 @60; C6a olhos assentado 2 @60; C6b olhos 58.4% @60; C2a dobra 114.6° @120; C3 settle 1.98 s @120 …
- **D_cone_weak_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 139.3° @30; C2b farpa 119.4° @30; C3 settle inf s @30; C4 overshoot 0.88 @30; C5a jitter 1.665 mm @30; C6a olhos assentado 2 @30; C6b olhos 61.3% @30; C2a dobra 139.3° @60; C2b farpa 119.4° @60; C3 settle inf s @60; C4 overshoot 0.88 @60; C5a jitter 1.665 mm @60 …
- **C_F1_v3**: C2a; C3 settle; C4; C6a olhos; C6b
  - detalhes: C2a dobra 114.6° @30; C3 settle 1.98 s @30; C4 overshoot 1.98 @30; C6a olhos assentado 2 @30; C6b olhos 56.5% @30; C2a dobra 114.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.98 @60; C6a olhos assentado 2 @60; C6b olhos 56.5% @60; C2a dobra 114.6° @120; C3 settle 1.98 s @120 …
- **C_F2_v3**: C2a; C3 settle; C4
  - detalhes: C2a dobra 114.6° @30; C3 settle 1.98 s @30; C4 overshoot 1.98 @30; C2a dobra 114.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.98 @60; C2a dobra 114.6° @120; C3 settle 1.98 s @120; C4 overshoot 1.98 @120
- **D_F1_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 139.3° @30; C2b farpa 119.4° @30; C3 settle inf s @30; C4 overshoot 0.88 @30; C5a jitter 1.665 mm @30; C6a olhos assentado 2 @30; C6b olhos 59.8% @30; C2a dobra 139.3° @60; C2b farpa 119.4° @60; C3 settle inf s @60; C4 overshoot 0.88 @60; C5a jitter 1.665 mm @60 …
- **D_F2_v3**: C2a; C2b; C3 settle; C4; C5a jitter; C6b
  - detalhes: C2a dobra 139.3° @30; C2b farpa 119.4° @30; C3 settle inf s @30; C4 overshoot 1.06 @30; C5a jitter 1.665 mm @30; C6b olhos 6.1% @30; C2a dobra 139.3° @60; C2b farpa 119.4° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.665 mm @60; C6b olhos 6.1% @60 …
- **C_F2_v3_process**: C2a; C3 settle; C4; C5b invariância
  - detalhes: C2a dobra 117.1° @30; C3 settle 2.00 s @30; C4 overshoot 1.90 @30; C2a dobra 114.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.98 @60; C2a dobra 113.7° @120; C3 settle 2.07 s @120; C4 overshoot 2.20 @120; C5b invariância 153.63 mm
- **D_F2_v3_process**: C2a; C2b; C3 settle; C4; C5a jitter; C6b; C5b invariância
  - detalhes: C2a dobra 124.7° @30; C2b farpa 35.8° @30; C3 settle 5.77 s @30; C4 overshoot 0.90 @30; C5a jitter 0.120 mm @30; C2a dobra 139.3° @60; C2b farpa 119.4° @60; C3 settle inf s @60; C4 overshoot 1.06 @60; C5a jitter 1.665 mm @60; C6b olhos 6.1% @60; C2a dobra 114.1° @120 …
- **B_spring_si_v4**: C2a; C2b; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 118.5° @30; C2b farpa 100.0° @30; C4 overshoot 2.39 @30; C5a jitter 1.247 mm @30; C6a olhos assentado 2 @30; C6b olhos 59.0% @30; C2a dobra 118.5° @60; C2b farpa 100.0° @60; C4 overshoot 2.39 @60; C5a jitter 1.247 mm @60; C6a olhos assentado 2 @60; C6b olhos 59.0% @60 …
- **C_spring_cone_v4**: C2a; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 108.1° @30; C4 overshoot 3.82 @30; C5a jitter 0.194 mm @30; C6a olhos assentado 2 @30; C6b olhos 58.3% @30; C2a dobra 108.1° @60; C4 overshoot 3.82 @60; C5a jitter 0.194 mm @60; C6a olhos assentado 2 @60; C6b olhos 58.3% @60; C2a dobra 108.1° @120; C4 overshoot 3.82 @120 …
- **C_F2_v4**: C2a; C4; C5a jitter
  - detalhes: C2a dobra 108.1° @30; C4 overshoot 3.82 @30; C5a jitter 0.194 mm @30; C2a dobra 108.1° @60; C4 overshoot 3.82 @60; C5a jitter 0.194 mm @60; C2a dobra 108.1° @120; C4 overshoot 3.82 @120; C5a jitter 0.194 mm @120
- **D_F2_v4**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b
  - detalhes: C2a dobra 122.3° @30; C2b farpa 161.8° @30; C3 settle inf s @30; C4 overshoot 1.08 @30; C5a jitter 29.637 mm @30; C6a olhos assentado 16 @30; C6b olhos 17.4% @30; C2a dobra 122.3° @60; C2b farpa 161.8° @60; C3 settle inf s @60; C4 overshoot 1.08 @60; C5a jitter 29.637 mm @60 …
- **C_F2_v4_process**: C2a; C3 settle; C4; C5a jitter; C5b invariância
  - detalhes: C2a dobra 117.4° @30; C3 settle 2.00 s @30; C4 overshoot 1.69 @30; C5a jitter 0.171 mm @30; C2a dobra 108.1° @60; C4 overshoot 3.82 @60; C5a jitter 0.194 mm @60; C2a dobra 111.0° @120; C4 overshoot 3.56 @120; C5a jitter 0.143 mm @120; C5b invariância 126.42 mm
- **C_F2_v5_geom**: C2a; C3 settle; C4
  - detalhes: C2a dobra 90.2° @30; C3 settle 2.12 s @30; C4 overshoot 2.25 @30; C2a dobra 90.2° @60; C3 settle 2.12 s @60; C4 overshoot 2.25 @60; C2a dobra 90.2° @120; C3 settle 2.12 s @120; C4 overshoot 2.25 @120
- **C_F2_v5**: C2a; C3 settle; C4; C8 balanço
  - detalhes: C2a dobra 81.5° @30; C3 settle 1.85 s @30; C4 overshoot 2.17 @30; C2a dobra 81.5° @60; C3 settle 1.85 s @60; C4 overshoot 2.17 @60; C2a dobra 81.5° @120; C3 settle 1.85 s @120; C4 overshoot 2.17 @120; C8 balanço 86.3 mm @30; C8 balanço 86.3 mm @60; C8 balanço 86.3 mm @120
- **C_F2_v5_a25**: C2a; C3 settle; C4; C8 balanço
  - detalhes: C2a dobra 74.6° @30; C3 settle 2.38 s @30; C4 overshoot 2.21 @30; C2a dobra 74.6° @60; C3 settle 2.38 s @60; C4 overshoot 2.21 @60; C2a dobra 74.6° @120; C3 settle 2.38 s @120; C4 overshoot 2.21 @120; C8 balanço 167.5 mm @30; C8 balanço 167.5 mm @60; C8 balanço 167.5 mm @120
- **C_F2_v5_a75**: C2a; C4; C8 balanço
  - detalhes: C2a dobra 69.5° @30; C4 overshoot 0.79 @30; C2a dobra 69.5° @60; C4 overshoot 0.79 @60; C2a dobra 69.5° @120; C4 overshoot 0.79 @120; C8 balanço 60.6 mm @30; C8 balanço 60.6 mm @60; C8 balanço 60.6 mm @120
- **C_F2_v5_z07**: C2a; C3 settle; C4
  - detalhes: C2a dobra 103.3° @30; C3 settle 1.88 s @30; C4 overshoot 2.28 @30; C2a dobra 103.3° @60; C3 settle 1.88 s @60; C4 overshoot 2.28 @60; C2a dobra 103.3° @120; C3 settle 1.88 s @120; C4 overshoot 2.28 @120
- **C_F2_v5_process**: C2a; C3 settle; C4; C8 balanço; C5b invariância
  - detalhes: C2a dobra 70.9° @30; C3 settle 1.93 s @30; C4 overshoot 1.87 @30; C2a dobra 81.5° @60; C3 settle 1.85 s @60; C4 overshoot 2.17 @60; C2a dobra 107.7° @120; C3 settle 1.82 s @120; C4 overshoot 2.09 @120; C8 balanço 77.3 mm @30; C8 balanço 86.3 mm @60; C8 balanço 121.1 mm @120 …

## Escala de custo

- C_F2: 31 mechas: 0.084 ms, 62 mechas: 0.165 ms, 124 mechas: 0.330 ms, 248 mechas: 0.665 ms — teto @1.0 ms: None
- D_F2: 31 mechas: 0.098 ms, 62 mechas: 0.158 ms, 124 mechas: 0.311 ms, 248 mechas: 0.625 ms — teto @1.0 ms: None
- C_F2_v2: 31 mechas: 0.145 ms, 62 mechas: 0.290 ms, 124 mechas: 0.585 ms, 248 mechas: 1.155 ms — teto @1.0 ms: None
- D_F2_v2: 31 mechas: 0.145 ms, 62 mechas: 0.284 ms, 124 mechas: 0.569 ms, 248 mechas: 1.139 ms — teto @1.0 ms: None
- C_F2_v3: 31 mechas: 0.149 ms, 62 mechas: 0.296 ms, 124 mechas: 0.594 ms, 248 mechas: 1.172 ms — teto @1.0 ms: None
- D_F2_v3: 31 mechas: 0.146 ms, 62 mechas: 0.290 ms, 124 mechas: 0.594 ms, 248 mechas: 1.173 ms — teto @1.0 ms: None
- C_F2_v4: 31 mechas: 0.194 ms, 62 mechas: 0.377 ms, 124 mechas: 0.755 ms, 248 mechas: 1.521 ms — teto @1.0 ms: None
- D_F2_v4: 31 mechas: 0.192 ms, 62 mechas: 0.385 ms, 124 mechas: 0.770 ms, 248 mechas: 1.534 ms — teto @1.0 ms: None
- C_F2_v5: 31 mechas: 0.228 ms, 62 mechas: 0.463 ms, 124 mechas: 1.022 ms, 248 mechas: 1.955 ms — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa (porta de referência)

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v5_a75: reprova 3 critério(s) C2a, C4, C8; violação normalizada 4.693
- C_F2_v2: reprova 3 critério(s) C2a, C3, C4; violação normalizada 7.878
- C_F2_v3: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.171
- C_F2_v5_geom: reprova 3 critério(s) C2a, C3, C4; violação normalizada 8.898
- C_F2_v5_z07: reprova 3 critério(s) C2a, C3, C4; violação normalizada 9.094
