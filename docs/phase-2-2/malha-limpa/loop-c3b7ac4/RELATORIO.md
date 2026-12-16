# Loop c3b7ac4 — blush grande, saliva brilho largo, veias no palco, boca pálida (2026-12-16)

Base: `c3b7ac4` (autorizada pelo Lucas após aviso). Folha lida antes de anunciar:
`scratch/loop-c3b7ac4-2026-12-16/folha_ref_antes_depois.jpg` (referência
`d9988248` em cima, antes/depois palco t25/t75, zoom perfil t75 OFF).

## Diagnóstico (folha c3b7ac4)
Blush era manchinha rosa em cada bochecha; na referência cobre bochechas e
ponte do nariz continuamente. Saliva lia fio branco fino, sem brilho molhado
largo. Veias em relevo sem cor apareciam no zoom OFF e sumiam no palco.
Boca pequena e vermelha contra lábios pálidos selados da referência.
Perna/massa dele dominando a esquerda.

## Mudanças (`pose_stage.gd`, comentário em `hibana_blow_grossa.gd`)
- Blush: elipsoides 38×22 → 48×27 mm, alpha 0,52 → 0,50 com falloff mais
  macio, cor mais pálida, e terceiro blush na ponte do nariz unindo as
  bochechas. Variante 56×32/alpha 0,58 rejeitada no print: nuvem rosa
  flutuando ao lado do rosto.
- Saliva: 4 → 6 elementos. Brilho molhado largo ao longo da haste (duas
  faixas, material próprio translúcido alpha 0,26 — alpha 0,54 lia placa
  branca colada, rejeitado), fio do lábio inferior mais grosso, gota maior,
  ponte lábio→haste mais grossa e fio novo escorrendo do queixo, seguindo
  vaivém e lubrificação. Alpha/emissão dos fios maiores.
- Boca pálida: lábio (0,87/0,52/0,50) → (0,92/0,70/0,66), interior e língua
  dessaturados, lábio superior clareado 0,08 → 0,38 em direção à pele.
  Projeção só na retirada (sucção) intacta.
- Veias no palco: `normal_scale` da haste 2,60 → 3,30, roughness
  0,85 → 0,95 e `metallic_specular` 1,0 → 0,65 (wash branco apagava o
  relevo). Albedo continua branco puro, sem cor na veia.
- Câmera: variante olho x 0,14 → 0,24 cortando ele à esquerda rejeitada no
  print (massa preta no quadro em t25); câmera mantida.

## Medidas
32 renders finais ON/OFF no Godot real, 0 `SCRIPT ERROR`, folha lida.
Canal sem regressão nas 4 fases: profundidade 18,9/22,8/23,6/17,8 mm,
lateral 10,3/14,3/20,9/7,3 mm, iguais ao antes.

## Testes
PASS: `blow_grossa_xray_test` 14/14, `v4_contact_limit_test`,
`internal_anatomy_test`, `teste_controles_02`, `male_body_toggle_test` 9/9.
`erection_model_test`: 2 falhas pré-existentes (blow dura desde o quadro),
não afrouxadas.

## Residual honesto
Melhorou, não fechou. Blush contínuo mas ainda mancha sob os olhos, menor
que o da referência; saliva legível mas discreta no palco; veias leem linhas
fracas no palco e melhor no zoom; boca ainda arco avermelhado embaixo e
lábio superior atrás da glande no mergulho; perna dele domina a esquerda
com corpo ON (OFF resolve). Sem prova no S25; 0.1 segue aberto.
