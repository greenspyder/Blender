# Comparação de render — **FAIL**

- referência: `work/ref.png`
- atual: `work/crease_120.png`
- config sha256: `sem-arquivo…` (limiares fixados antes do teste)
- tempo: 4723 ms

## Veredito por região

| região | checagem | valor | limite | resultado |
|---|---|---|---|---|
| _imagem_inteira | flip_max_local | 0.6145 | ≤ 0.5 | **FAIL** |
| silhueta | IoU | 1.0000 | ≥ 0.98 | PASS |

## Estatísticas — FLIP

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0003 | 0.0000 | 0.0000 | 0.7552 | 0.6145 | 0.0004 |

## Estatísticas — SSIM

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0003 | 0.0000 | 0.0000 | 0.5568 | 0.5061 | 0.0005 |

## Imagens

![errmap_flip.png](errmap_flip.png)
![errmap_ssim.png](errmap_ssim.png)
![triptych.png](triptych.png)
![silhouette.png](silhouette.png)
