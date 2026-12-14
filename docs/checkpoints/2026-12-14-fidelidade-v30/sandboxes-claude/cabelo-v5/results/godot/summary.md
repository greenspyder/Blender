# Resumo — fonte: **godot** — limiares v1

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| C_F2_v3 | REPROVA | 0.00 | 136.3 | 5.7 | 3.32 | 7.02 | 0.287 | 0 | 2.0 | 87.8 | 734 | 0.00 | 48.171 / 171.674 |
| C_F2_v5_geom | REPROVA | 0.07 | 100.1 | 26.6 | 3.13 | 6.70 | 0.005 | 0 | 1.5 | 87.5 | 730 | 0.00 | 61.653 / 187.865 |
| C_F2_v5 | REPROVA | 0.10 | 113.2 | 26.6 | 2.87 | 6.21 | 0.010 | 0 | 0.0 | 53.4 | 184 | 0.00 | 131.982 / 478.479 |

Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.

## Reprovações

- **C_F2_v3**: C2a; C3 settle; C4; C5a jitter; C7 CPU média; C7 CPU p99
  - detalhes: C2a dobra 136.3° @30; C3 settle 3.32 s @30; C4 overshoot 7.02 @30; C5a jitter 0.287 mm @30; C7 CPU média 69.249 ms @30; C7 CPU p99 233.904 ms @30; C2a dobra 136.3° @60; C3 settle 3.32 s @60; C4 overshoot 7.02 @60; C5a jitter 0.287 mm @60; C7 CPU média 48.171 ms @60; C7 CPU p99 171.674 ms @60 …
- **C_F2_v5_geom**: C2a; C3 settle; C4; C7 CPU média; C7 CPU p99
  - detalhes: C2a dobra 100.1° @30; C3 settle 3.13 s @30; C4 overshoot 6.70 @30; C7 CPU média 99.595 ms @30; C7 CPU p99 301.777 ms @30; C2a dobra 100.1° @60; C3 settle 3.13 s @60; C4 overshoot 6.70 @60; C7 CPU média 61.653 ms @60; C7 CPU p99 187.865 ms @60; C2a dobra 100.1° @120; C3 settle 3.13 s @120 …
- **C_F2_v5**: C2a; C3 settle; C4; C7 CPU média; C7 CPU p99; C8 balanço
  - detalhes: C2a dobra 113.2° @30; C3 settle 2.87 s @30; C4 overshoot 6.21 @30; C7 CPU média 134.352 ms @30; C7 CPU p99 490.117 ms @30; C2a dobra 113.2° @60; C3 settle 2.87 s @60; C4 overshoot 6.21 @60; C7 CPU média 131.982 ms @60; C7 CPU p99 478.479 ms @60; C2a dobra 113.2° @120; C3 settle 2.87 s @120 …

## Escala de custo

- C_F2:  — teto @1.0 ms: None
- D_F2:  — teto @1.0 ms: None
- C_F2_v2:  — teto @1.0 ms: None
- D_F2_v2:  — teto @1.0 ms: None
- C_F2_v3: 31 mechas: 48.171 ms — teto @1.0 ms: < 31
- D_F2_v3:  — teto @1.0 ms: None
- C_F2_v4:  — teto @1.0 ms: None
- D_F2_v4:  — teto @1.0 ms: None
- C_F2_v5: 31 mechas: 131.982 ms — teto @1.0 ms: < 31

## Recomendação

- None — nenhuma passa

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v5_geom: reprova 4 critério(s) C2a, C3, C4, C7; violação normalizada 17.757
- C_F2_v5: reprova 5 critério(s) C2a, C3, C4, C7, C8; violação normalizada 17.909
- C_F2_v3: reprova 5 critério(s) C2a, C3, C4, C5a, C7; violação normalizada 20.352
