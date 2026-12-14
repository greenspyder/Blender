# Ablação — sessão A, 60 s contínuos por variante

| variante | retidos | pen med/máx (mm) | pen r1-métrica med | overshoot med | vol segurar med/máx | vol corrida máx | strain med | slip med (mm) | jiggle f med | eixo dentro (eventos) | critérios | step p95 (ms) | subpassos |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| r2 | 0/16 | 0.19 / 23.01 | 0.19 | 0.40 | 1.1% / 1.5% | 1.6% | 0.309 | 190.9 | nan | 6 | 95/256 | 1176.27 | 7.7 |

Leitura: uma correção é **necessária** se `r2-sem-X` volta a falhar; é **suficiente** se `r1+X` sozinha resolve.

Primeiro agarre por variante:

- r2: { "esquerda": "pen 0.1 mm, ov 0.10, vol 0.6%, slip 187 mm", "direita": "pen 0.2 mm, ov 1.02, vol 1.0%, slip 189 mm" }
