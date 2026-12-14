# Resumo — fonte: **reference_port** — limiares v1

> Porta de referência em C (double), fora do Godot. CPU não representativa e C7 não avaliado. Não é veredito do Godot.

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive | REPROVA | 133.90 | 53.6 | 19.1 | 0.72 | 0.57 | 0.000 | 2 | 57.2 | 40.4 | 0.00 | 0.014 / 0.027 |
| B_spring_si | REPROVA | 0.00 | 180.0 | 165.0 | não assenta | 2.96 | 1.113 | 2 | 56.8 | 68.0 | 0.00 | 0.072 / 0.093 |
| C_spring_cone | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.6 | 61.1 | 0.00 | 0.077 / 0.095 |
| D_cone_weak | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 61.1 | 64.3 | 0.00 | 0.072 / 0.090 |
| C_F1 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 2 | 56.2 | 26.0 | 0.00 | 0.077 / 0.097 |
| C_F2 | REPROVA | 0.00 | 118.9 | 3.1 | 2.05 | 7.61 | 0.057 | 0 | 0.9 | 68.3 | 0.00 | 0.076 / 0.096 |
| D_F1 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 2 | 60.8 | 26.0 | 0.00 | 0.075 / 0.100 |
| D_F2 | REPROVA | 0.14 | 119.2 | 46.0 | 5.17 | 1.48 | 0.519 | 0 | 8.0 | 68.3 | 0.00 | 0.073 / 0.093 |
| C_F2_process (controle) | REPROVA | 0.00 | 122.4 | 3.4 | 3.23 | 7.89 | 0.057 | 0 | 1.0 | 64.0 | 384.93 | 0.078 / 0.097 |
| D_F2_process (controle) | REPROVA | 0.14 | 140.8 | 67.1 | não assenta | 1.51 | 1.174 | 0 | 9.4 | 64.0 | 315.70 | 0.075 / 0.101 |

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

## Escala de custo

- C_F2: 31 mechas: 0.076 ms, 62 mechas: 0.154 ms, 124 mechas: 0.298 ms, 248 mechas: 0.620 ms — teto @1.0 ms: None
- D_F2: 31 mechas: 0.073 ms, 62 mechas: 0.149 ms, 124 mechas: 0.298 ms, 248 mechas: 0.593 ms — teto @1.0 ms: None
- C_F2_v2:  — teto @1.0 ms: None
- D_F2_v2:  — teto @1.0 ms: None
- C_F2_v3:  — teto @1.0 ms: None
- D_F2_v3:  — teto @1.0 ms: None
- C_F2_v4:  — teto @1.0 ms: None
- D_F2_v4:  — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa (porta de referência)

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2: reprova 3 critério(s) C2a, C3, C4; violação normalizada 11.349
- A_vrm_naive: reprova 4 critério(s) C1, C4, C6a, C6b; violação normalizada 24.261
- C_spring_cone: reprova 5 critério(s) C2a, C3, C4, C6a, C6b; violação normalizada 24.349
- C_F1: reprova 5 critério(s) C2a, C3, C4, C6a, C6b; violação normalizada 24.349
- D_F2: reprova 6 critério(s) C2a, C2b, C3, C4, C5a, C6b; violação normalizada 13.461
