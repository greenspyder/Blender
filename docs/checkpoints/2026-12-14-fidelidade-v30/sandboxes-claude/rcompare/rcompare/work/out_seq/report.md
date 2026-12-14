# Comparação de sequência — **FAIL**

- referência: `/home/hatch/workspace/claude-sandbox/rcompare/rcompare/work/seq_ref`  atual: `/home/hatch/workspace/claude-sandbox/rcompare/rcompare/work/seq_cur`
- frames pareados: 100  (faltando no atual: 0, sobrando: 0)
- config sha256: `672dcd7e410bfbdf…`
- tempo: 156.9 s (1569 ms/frame, 4 processos)

## Veredito por região

| região | resultado | frames reprovados | pior frame | checagens no pior frame |
|---|---|---|---|---|
| _imagem_inteira | **FAIL** | 5 | `frame_0043.png` | flip_max_local=0.615✗; flip_mean=0.000; flip_p95=0.000 |
| rosto | PASS | 0 | — (erro zero) | flip_max_local=0.000; flip_mean=0.000; flip_p95=0.000 |
| tronco | **FAIL** | 5 | `frame_0043.png` | flip_max_local=0.615✗; flip_mean=0.004; flip_p95=0.000 |
| quadril | PASS | 0 | — (erro zero) | flip_max_local=0.000; flip_mean=0.000; flip_p95=0.000 |
| silhueta (IoU) | PASS | 0 | `frame_0000.png` | IoU mín=1.0000 (≥ 0.98) |

## Imagens

![series.png](series.png)
![worst_frame_0000_triptych.png](worst_frame_0000_triptych.png)
![worst_frame_0000_silhouette.png](worst_frame_0000_silhouette.png)
![worst_frame_0043_triptych.png](worst_frame_0043_triptych.png)
![worst_frame_0043_silhouette.png](worst_frame_0043_silhouette.png)
