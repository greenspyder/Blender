# Sintonia local R5–R7 — abertura, câmera e temporização rejeitadas

Base comum: ganho R4 `d72fa7dc`, já integrado em `rose/menu-v2`.
Cada rodada mudou um único eixo e foi revertida depois da folha e das métricas.
Nenhum código destas três variantes permanece na árvore.

Método comum: Godot 4.7.2, GL Compatibility, llvmpipe/Xvfb, palco real,
mesma câmera/ciclo por par A/B, sete fases e guardas de profundidade, lateral e
rosto neutro. As folhas têm 1080×874 e cerca de 140 KiB cada.

## R5 — escala visual da abertura, `1,00 -> 1,05`

[Folha R5](FOLHA_SINTONIA_LOCAL_R5_AB.jpg). Só o valor visual de `boca_abre`
em `blow_grossa`; física, mandíbula, toro R4 e ciclo intactos.

| Medida | Base R4 | R5 |
|---|---:|---:|
| Altura da fonte, funda | 58,73 mm | 60,62 mm (+3,2%) |
| Altura da fonte, retirada | 51,46 mm | 53,44 mm (+3,8%) |
| Morph, funda | 0,8604 | 0,9025 |
| MAE radial, funda / retirada | 23,32 / 12,60 mm | 23,32 / 12,60 mm |
| Profundidade, funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm |

Não houve melhora legível; a cavidade ficou ligeiramente mais aberta. Rosto
neutro com 0 pixels alterados. **Rejeitada e revertida.**

## R6 — azimute da câmera principal, `X 0,00 -> −0,06`

[Folha R6](FOLHA_SINTONIA_LOCAL_R6_AB.jpg), incluindo o quadro principal e os
mesmos zooms de contato. A variante não remove peça, boca ou contato do quadro.

| Medida | Base R4 | R6 |
|---|---:|---:|
| Boca projetada, funda | 98,10 px | **90,42 px (−7,8%)** |
| Boca projetada, retirada | 99,53 px | **89,36 px (−10,2%)** |
| MAE radial, funda | 23,32 mm | 23,32 mm |
| Profundidade, funda / retirada | 125,93 / 45,90 mm | 125,93 / 45,90 mm |
| Lateral | 0,00 mm | 0,00 mm |

A câmera ficou mais de perfil e a boca menor/menos legível. Rosto neutro com
0 pixels alterados. **Rejeitada e revertida**, não usada para esconder residual.

## R7 — hold de sucção, `0,35 -> 0,45`

[Folha R7](FOLHA_SINTONIA_LOCAL_R7_AB.jpg), com o meio da retirada (`t=0,62`),
a funda e a retirada rasa. Escopo somente em `blow_grossa`.

| Medida em t=0,62 | Base R4 | R7 |
|---|---:|---:|
| Morph exibido | 0,6973 | 0,6975 |
| Altura da fonte | 51,56 mm | 51,56 mm |
| MAE radial | 25,28 mm | 25,28 mm |
| Profundidade / lateral | 115,76 / 0,00 mm | 115,76 / 0,00 mm |

O contato físico dominou o valor exibido e a mudança temporal não produziu
ganho geométrico nem visual. Rosto neutro com 0 pixels alterados.
**Rejeitada e revertida.**

## Fechamento desta sequência

R4 forneceu o ganho interno validado e integrado. R5–R7 completam as quatro
novas rodadas pedidas e acrescentam evidência visual e numérica de três eixos
sem ganho. Não houve teste no Android/Galaxy S25 nem aprovação da experiência.
