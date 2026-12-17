# Loop 296a66f — massa baixa, coxa, mãos, fio, patch no palco

Base: `296a66f`. Residuais da rodada anterior: massa baixa ainda
fundindo com a coxa, mãos pálidas/fragmentadas no zoom, fio preto
sob o patch, palco 3/4 com patch deslocado. Critério: só sobe se a
folha (ref b1/81 em cima, antes/depois mesma câmera/luz, sem roupa)
ganhar da base atrás/perfil/palco, sem regredir patch/mãos/canal.

## Variantes renderizadas e descartadas

- CandA (geometria 1,0 + mãos agrupadas + câmera palco traseira):
  palco ganhou muito (patch centrado), zoom/perfil ainda pediam mais.
- CandC (giro de mão z ±0,85): pontas x 38–55 mm, mãos fragmentadas
  no centro — descartada. Intermediário z ±0,40 com alvo lateral
  (candD) agrupou os dedos descendo a coroa.

## Variante aceita (candD)

- `hibana.glb` via `editar_massa_baixa_coxa.py` (script ao lado;
  duas passadas 1,0 + 0,7 sobre a base reproduzem o GLB byte a
  byte): casca + roupa, fora patch/canal/centro. Massa baixa
  (y~0,80) levanta, estreita e vem para a frente — underside
  redondo em vez de derreter na coxa; coxa posterior enche
  (y~0,66) para a transição não ler talo fino; borda interna da
  coxa fecha o vão mais alto, fio preto encurta. Base + morph
  `opening` juntos. 2.722 vértices >1 mm na 1ª passada (máx.
  46,6 mm), 2.591 na 2ª (máx. 31,4 mm).
- `hibana_opening.gd`: `DEF-ass` escala 0,88/0,80/0,84 (massa menos
  ovo), `DEF-thigh` 1,18 com giro z ∓0,05 (coxas juntas, fio
  encurta), adução maior, curl menor (0,22/0,30/0,22), mão escala
  1,12 e giro z ±0,40 — dedos agrupados descendo. Câmera do palco
  mais traseira (eye 0,30/0,86/−0,80, look y 0,90): patch centrado
  no palco em vez de deslocado na vista 3/4.
- `pose_stage.gd`: alvo das mãos x 140 mm, y 936, z −88 (pontas
  abertas x 96–106 mm, y 904–928 mm); patch/interior mais pálidos
  (interior 1,00/0,84/0,86; patch 1,06/0,94/0,95).

Leitura da folha inteira: palco patch centrado com as duas bandas
e mãos dos dois lados; perfil massa menor/redonda e coxa cheia;
zoom trás massa baixa menos derretida e fio mais curto. Residuais
honestos: mãos ainda pálidas contra b1/81, diagonal ainda lê no
zoom, fio encurtou mas não sumiu, patch ainda blob vermelho no
zoom máximo. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes

Canal igual à base: ride 88 mm/lateral 2,5 mm; amazon 55/13,7;
ass 42/9,6; boner 66/25,1. Base/ride/amazon/ass/boner sem roupa
renderizadas e lidas antes/depois: sem regressão visível nova
(pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`, `blow_grossa_xray`
(FAILURES 0), `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
