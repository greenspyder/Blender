# Comparação de render — **FAIL**

- referência: `/home/hatch/workspace/claude-sandbox/rcompare/rcompare/work/ref.png`
- atual: `/home/hatch/workspace/claude-sandbox/rcompare/rcompare/work/crease_60.png`
- config sha256: `49ee433eb93c2135…` (limiares fixados antes do teste)
- tempo: 3201 ms

## Veredito por região

| região | checagem | valor | limite | resultado |
|---|---|---|---|---|
| _imagem_inteira | flip_max_local | 0.6138 | ≤ 0.35 | **FAIL** |
| _imagem_inteira | flip_mean | 0.0001 | ≤ 0.03 | PASS |
| _imagem_inteira | flip_p95 | 0.0000 | ≤ 0.15 | PASS |
| rosto | flip_max_local | 0.0000 | ≤ 0.25 | PASS |
| rosto | flip_mean | 0.0000 | ≤ 0.03 | PASS |
| rosto | flip_p95 | 0.0000 | ≤ 0.15 | PASS |
| tronco | flip_max_local | 0.6138 | ≤ 0.35 | **FAIL** |
| tronco | flip_mean | 0.0037 | ≤ 0.03 | PASS |
| tronco | flip_p95 | 0.0000 | ≤ 0.15 | PASS |
| quadril | flip_max_local | 0.0000 | ≤ 0.35 | PASS |
| quadril | flip_mean | 0.0000 | ≤ 0.03 | PASS |
| quadril | flip_p95 | 0.0000 | ≤ 0.15 | PASS |
| silhueta | IoU | 1.0000 | ≥ 0.98 | PASS |

## Estatísticas — FLIP

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0001 | 0.0000 | 0.0000 | 0.7530 | 0.6138 | 0.0002 |
| rosto | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 |
| tronco | 0.0037 | 0.0000 | 0.0854 | 0.7530 | 0.6138 | 0.0048 |
| quadril | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 |

## Estatísticas — SSIM

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0001 | 0.0000 | 0.0000 | 0.5386 | 0.4840 | 0.0003 |
| rosto | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 |
| tronco | 0.0033 | 0.0000 | 0.0272 | 0.5386 | 0.4840 | 0.0066 |
| quadril | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 |

## Imagens

![errmap_flip.png](errmap_flip.png)
![errmap_ssim.png](errmap_ssim.png)
![triptych.png](triptych.png)
![silhouette.png](silhouette.png)
