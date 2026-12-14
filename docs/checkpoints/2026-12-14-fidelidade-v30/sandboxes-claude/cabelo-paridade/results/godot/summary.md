# Resumo — fonte: **godot** — limiares v1

| config | veredito | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos assent. | olhos % | franja mm | balanço mm | invar. mm | CPU ms (média/p99) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| C_F2_v5_a75 | REPROVA | 0.05 | 69.5 | 26.6 | 1.22 | 0.79 | 0.008 | 0 | 0.0 | 18.5 | 60 | 0.00 | 283.936 / 961.772 |

Valores: pior caso entre 30/60/120 Hz (franja: mínimo). CPU: taxa 60.

## Reprovações

- **C_F2_v5_a75**: C2a; C4; C7 CPU média; C7 CPU p99; C8 balanço
  - detalhes: C2a dobra 69.5° @30; C4 overshoot 0.79 @30; C7 CPU média 381.724 ms @30; C7 CPU p99 1175.047 ms @30; C2a dobra 69.5° @60; C4 overshoot 0.79 @60; C7 CPU média 283.936 ms @60; C7 CPU p99 961.772 ms @60; C2a dobra 69.5° @120; C4 overshoot 0.79 @120; C7 CPU média 176.440 ms @120; C7 CPU p99 622.954 ms @120 …

## Escala de custo

- C_F2:  — teto @1.0 ms: None
- D_F2:  — teto @1.0 ms: None
- C_F2_v2:  — teto @1.0 ms: None
- D_F2_v2:  — teto @1.0 ms: None
- C_F2_v3:  — teto @1.0 ms: None
- D_F2_v3:  — teto @1.0 ms: None
- C_F2_v4:  — teto @1.0 ms: None
- D_F2_v4:  — teto @1.0 ms: None
- C_F2_v5:  — teto @1.0 ms: None

## Recomendação

- None — nenhuma passa

Mais próximas (regra 3 — NÃO aprovadas):

- C_F2_v5_a75: reprova 4 critério(s) C2a, C4, C7, C8; violação normalizada 10.714
