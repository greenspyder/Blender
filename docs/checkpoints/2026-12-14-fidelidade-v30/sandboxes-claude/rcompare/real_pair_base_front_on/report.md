# Comparação de render — **PASS**

- referência: `/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/persistent-validator/pv44/renders44/before/p44b_base_front.png`
- atual: `/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/persistent-validator/pv45/renders45/after/p45a_base_front.png`
- config sha256: `sem-arquivo…` (limiares fixados antes do teste)
- tempo: 2886 ms

## Veredito por região

| região | checagem | valor | limite | resultado |
|---|---|---|---|---|
| _imagem_inteira | flip_max_local | 0.4170 | ≤ 0.5 | PASS |
| silhueta | IoU | 1.0000 | ≥ 0.98 | PASS |

## Estatísticas — FLIP

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0009 | 0.0000 | 0.0047 | 0.6224 | 0.4170 | 0.0004 |

## Estatísticas — SSIM

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0008 | 0.0000 | 0.0000 | 0.5293 | 0.4639 | 0.0006 |

## Imagens

![errmap_flip.png](errmap_flip.png)
![errmap_ssim.png](errmap_ssim.png)
![triptych.png](triptych.png)
![silhouette.png](silhouette.png)
