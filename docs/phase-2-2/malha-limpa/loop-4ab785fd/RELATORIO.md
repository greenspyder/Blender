# Loop 4ab785fd — mãos longas, diagonal suave, lados redondos

Base: `4ab785fd`. Critério: folha ref b1/81 em cima,
antes/depois mesma câmera/luz, sem roupa; só sobe se ganhar
visivelmente da base sem regredir patch/mãos/canal.

## Variantes renderizadas
- candA: mão escala 1,20, curl -0,08/-0,12/-0,08, punho
  -0,30/±0,20, `DEF-ass` 0,84/0,88/0,82, alvo x138/y965,
  contato 0,11, radial inferior 0,18, patch 1,72/1,54.
  Dedos longos e lados estreitos, perfil pontudo demais.
- candB (ficou): refino — mão 1,16, curl -0,06/-0,09/-0,06,
  punho -0,28/±0,18, `DEF-ass` 0,85/0,88/0,83, alvo
  x140/y968/z-98 mm. Mãos mais longas/agrupadas descendo a
  lateral, diagonal mais suave, lados menos pontiagudos,
  patch menos blob, perfil sem regressão visível.

## O que mudou
- `hibana_opening.gd`: punho, escala da banda, curl negativo
  maior e mão escala 1,16 (dedos longos, não cacos pálidos).
- `pose_stage.gd`: alvo das mãos x140/y968/z-98 mm; patch
  opening mais pálido/rosa (1,72/1,54/1,54).
- `buttock_sulco.gd` (opening): sombra de contato sob os
  dedos 0,06→0,11; normal radial da face inferior
  0,26→0,18 na base e no morph (diagonal vira gradiente).

Residuais honestos: mãos ainda pálidas contra b1/81,
diagonal ainda lê no zoom/palco, fio segue sob o patch,
patch ainda blob no zoom máximo/palco, lados ainda com
quina na fechada. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x137/y866 mm, indicador x129/y882,
mindinho x155/y881, polegar x104/y944.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon
55/13,7; ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
