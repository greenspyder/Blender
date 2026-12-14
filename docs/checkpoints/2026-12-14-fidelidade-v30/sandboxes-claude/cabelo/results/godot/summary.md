# Resumo — fonte: **godot** — limiares v1

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive | REPROVA | 133.91 | 53.6 | 19.1 | 0.72 | 0.57 | 0.000 | 2 | 57.2 | 40.4 | 0.00 | 5.771 / 80.583 |
| B_spring_si | REPROVA | 0.00 | 180.0 | 164.2 | 3.92 | 2.96 | 1.113 | 2 | 56.8 | 68.0 | 0.00 | 112.650 / 331.975 |
| C_F2_v2 | REPROVA | 0.00 | 113.6 | 2.9 | 1.98 | 1.92 | 0.004 | 0 | 0.8 | 67.6 | 0.00 | 203.951 / 606.172 |

Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.

## Reprovações

- **A_vrm_naive**: C1 penetração; C4; C6a olhos; C6b; C7 CPU média; C7 CPU p99
  - detalhes: C1 penetração 133.91 mm @30; C4 overshoot 0.57 @30; C6a olhos assentado 2 @30; C6b olhos 57.2% @30; C7 CPU média 5.347 ms @30; C7 CPU p99 79.871 ms @30; C1 penetração 133.91 mm @60; C4 overshoot 0.57 @60; C6a olhos assentado 2 @60; C6b olhos 57.2% @60; C7 CPU média 5.771 ms @60; C7 CPU p99 80.583 ms @60 …
- **B_spring_si**: C2a; C2b; C3 settle; C4; C5a jitter; C6a olhos; C6b; C7 CPU média; C7 CPU p99; faltam taxas
  - detalhes: C2a dobra 180.0° @30; C2b farpa 164.2° @30; C3 settle 3.92 s @30; C4 overshoot 2.96 @30; C5a jitter 1.113 mm @30; C6a olhos assentado 2 @30; C6b olhos 56.8% @30; C7 CPU média 98.500 ms @30; C7 CPU p99 291.516 ms @30; C2a dobra 180.0° @60; C2b farpa 164.2° @60; C3 settle 3.92 s @60 …
- **C_F2_v2**: C2a; C3 settle; C4; C7 CPU média; C7 CPU p99; faltam taxas
  - detalhes: C2a dobra 113.6° @60; C3 settle 1.98 s @60; C4 overshoot 1.92 @60; C7 CPU média 203.951 ms @60; C7 CPU p99 606.172 ms @60; faltam taxas de render

## Escala de custo

- C_F2:  — teto @1.0 ms: None
- D_F2:  — teto @1.0 ms: None
- C_F2_v2: 31 mechas: 203.951 ms — teto @1.0 ms: < 31
- D_F2_v2:  — teto @1.0 ms: None
- C_F2_v3:  — teto @1.0 ms: None
- D_F2_v3:  — teto @1.0 ms: None
- C_F2_v4:  — teto @1.0 ms: None
- D_F2_v4:  — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v2: reprova 4 critério(s) C2a, C3, C4, C7; violação normalizada 9.877
- A_vrm_naive: reprova 5 critério(s) C1, C4, C6a, C6b, C7; violação normalizada 30.261
- B_spring_si: reprova 8 critério(s) C2a, C2b, C3, C4, C5a, C6a, C6b, C7; violação normalizada 43.303
