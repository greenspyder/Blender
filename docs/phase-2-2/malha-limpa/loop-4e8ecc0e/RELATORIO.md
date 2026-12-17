# Loop 4e8ecc0e — dedos longos, fio mais curto, patch pálido

Base: `4e8ecc0e`. Residuais: mãos pálidas/fragmentadas, diagonal
ainda lendo no zoom, fio preto sob o patch, patch blob vermelho.
Critério: só sobe se a folha (ref b1/81 em cima, antes/depois
mesma câmera/luz, sem roupa) ganhar da base atrás/perfil/palco,
sem regredir patch/canal.

## Diagnóstico

O morph `opening` não toca mão/braço (delta 0 nos vértices de
mão/dedos/polegar/antebraço, medido no GLB). A fragmentação vinha
do curl + adução somados à base: adução de até 0,47 rad torcia os
dedos em cacos brancos sobre a banda ao abrir.

## Variantes renderizadas e descartadas

- CandA (alvo do punho mais atrás, z −145 mm): mão um pouco mais
  visível atrás, mas perfil com braço descolado — revertida.
- CandB aceita: adução 0,65/0,45/0,75 → 0,16/0,11/0,19 e curl
  0,22/0,30/0,22 → 0,05/0,08/0,05 (dedos e polegar). Dedos longos
  agrupados descendo a lateral da coroa como ref 81, menos caco.
- CandC: patch/interior/canal mais pálidos (interior
  1,05/0,98/1,00; canal 0,95/0,75/0,82; patch 1,10/1,02/1,02) e
  normal radial da face inferior 0,35 → 0,22 (base + blend).
  Ganho pequeno na folha, sem regressão.
- CandD aceita: coxas mais juntas (giro z ±0,05 → ±0,09) — vão
  entre coxas fecha mais alto, fio preto encurta, perfil mais
  redondo.

Leitura da folha inteira: atrás dedos agrupados descendo e fio
mais curto; fechada sem regressão; perfil mão descendo e massa
redonda; palco patch centrado e um pouco menos vermelho.
Residuais honestos: mãos ainda pálidas contra b1/81, diagonal
ainda lê no zoom, fio segue sob o patch, patch ainda blob no
zoom máximo. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes

Pontas abertas: médio x161/y865/z−168 mm, indicador
x154/y880/z−169, mindinho x176/y883/z−134, polegar
x124/y930/z−191. Canal igual à base: ride 88 mm/lateral 2,5 mm;
amazon 55/13,7; ass 42/9,6; boner 66/25,1. Base/ride/amazon/
ass/boner sem roupa renderizadas e lidas: sem regressão visível
nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`, `blow_grossa_xray`
(FAILURES 0), `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
