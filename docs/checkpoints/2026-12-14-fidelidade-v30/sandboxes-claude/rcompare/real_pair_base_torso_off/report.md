# Comparação de render — **FAIL**

- referência: `/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/persistent-validator/pv44/renders44/before/p44b_base_off_torso_front.png`
- atual: `/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/persistent-validator/pv45/renders45/after/p45a_base_off_torso_front.png`
- config sha256: `sem-arquivo…` (limiares fixados antes do teste)
- tempo: 3210 ms

## Veredito por região

| região | checagem | valor | limite | resultado |
|---|---|---|---|---|
| _imagem_inteira | flip_max_local | 0.7700 | ≤ 0.5 | **FAIL** |
| silhueta | IoU | 1.0000 | ≥ 0.98 | PASS |

## Estatísticas — FLIP

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0060 | 0.0090 | 0.1839 | 0.9691 | 0.7700 | 0.0054 |

## Estatísticas — SSIM

| região | média | p95 | p99 | máx | máx local | frac>τ |
|---|---|---|---|---|---|---|
| _imagem_inteira | 0.0049 | 0.0003 | 0.2153 | 0.7272 | 0.6521 | 0.0064 |

## Imagens

![errmap_flip.png](errmap_flip.png)
![errmap_ssim.png](errmap_ssim.png)
![triptych.png](triptych.png)
![silhouette.png](silhouette.png)
