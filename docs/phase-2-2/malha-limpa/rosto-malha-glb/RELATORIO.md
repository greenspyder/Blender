# Rosto na malha — mandíbula/bochecha (2026-12-18)

Base `92ee802e`; branch temática `rose/malha-rosto-blow`. Referências
`blow_novas/folha_d9988248.jpg` e `folha_5edcd3fc.jpg`. Sem Galaxy S25;
o item 0.1 continua aberto.

## Fonte e medida por faixa

`Plane.011`, primitiva `skin.face.003`, tinha 255,2 mm de largura máxima.
`editar_rosto.py` reduz 24% do x somente fora do centro, entre mandíbula e
têmpora, com queda suave no queixo/crânio. Não altera boca, canal nem outras
primitivas.

| Faixa y (m) | Antes (mm) | Depois (mm) |
|---|---:|---:|
| 1,540–1,560 | 85,5 | 84,2 |
| 1,560–1,580 | 129,3 | 103,4 |
| 1,580–1,600 | 151,2 | 114,9 |
| 1,600–1,620 | 212,1 | 161,2 |
| 1,620–1,640 | 239,9 | 182,3 |
| 1,640–1,660 | 255,2 | 194,0 |
| 1,660–1,680 | 253,3 | 192,5 |
| 1,680–1,700 | 212,0 | 197,7 |
| 1,700–1,720 | 211,7 | 207,6 |

GLB antes `c3a55c688c3ed464ef685eec26c568ba569c9ecfcee5fc23c797aad577127f7c`;
depois `8de53b8b23db6baf7e62ee42e501471781853fdf7af93af6a8e82d93eccf31eb`.

## Contato no mesmo instrumento R8, oito fases

Antes/depois da fonte estreita, todos os valores são idênticos:

| Fase | Profundidade (mm) | Lateral (mm) | Dobra (graus) |
|---|---:|---:|---:|
| 0,00 | 44,5 | 0,5 | 1,1 |
| 0,25 | 85,3 | 0,2 | 3,0 |
| 0,45 | 141,8 | 0,0 | 3,1 |
| 0,50 | 144,9 | 0,0 | 3,1 |
| 0,60 | 132,7 | 0,0 | 3,1 |
| 0,75 | 85,5 | 0,1 | 3,0 |
| 0,90 | 49,4 | 0,3 | 1,2 |
| 0,95 | 45,4 | 0,4 | 0,9 |

A leitura frontal estreitou. Na primeira combinação, o taper runtime antigo
(45 mm máximo) somou-se à fonte e gerou cacos na bochecha; foi zerado e a
mesma fase 0,50 ficou limpa. O bulge de contato e o selo continuam ativos.
`blow_grossa_xray_test`: `FAILURES 0`; import do GLB: exit 0.

## Estado malha × remendo

- Mandíbula e largura externa da bochecha: **malha GLB**.
- Volume local da bochecha ao redor da haste: **física de contato**, preservada.
- Olho, franja, mechas, blush, nariz e arco labial: ainda em avaliação; nenhum
  destes é declarado convertido neste commit.
- Selo, garganta e canal: física/malha dinâmica preservada, números acima.
