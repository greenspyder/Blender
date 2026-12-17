# Loop a681f8b3 — mãos laterais, diagonal suave, patch pálido

Base: `a681f8b3`. Residuais: mãos pálidas/fragmentadas no centro
da coroa, diagonal ainda lendo no zoom, fio preto sob o patch,
patch blob vermelho no zoom máximo. Critério: só sobe se a folha
(ref b1/81 em cima, antes/depois mesma câmera/luz, sem roupa)
ganhar da base atrás/perfil/palco, sem regredir patch/canal.

## Variantes renderizadas e descartadas

- CandA (alvo lateral x165 + curl forte): mãos laterais, mas
  perfil virou garra e dedos horizontais no zoom.
- CandB (punho x +0,85): pontas x79–93 mm no centro, garra
  fantasma pior que a base.
- CandC (punho x −0,60): mão desceu pela lateral, mas fora da
  silhueta (pontas x194–205 mm).
- CandD aceita: punho x −0,35/z ±0,25, alvo x155+10·amt,
  y975, z−105; pontas abertas x168–176 mm, y873–920 mm —
  dedos descendo a lateral da coroa como ref 81, menos fantasma
  no centro; perfil mão descendo sem garra central.

## O que mudou

- `hibana_opening.gd`: OPEN_PULL mão x 0,25→−0,35, z 0,40→0,25;
  escala da mão 1,12→1,18 (mão mais cheia, ref b1/81).
- `pose_stage.gd`: alvo das mãos x140→155 mm, y936→975,
  z−88→−105; patch/interior mais pálidos (interior
  1,04/0,90/0,92; patch 1,08/0,99/1,00).
- `buttock_sulco.gd` (opening): envelope da face inferior mais
  largo (sigma 0,17→0,22) e radial mais fraco (0,55→0,35) —
  diagonal vira gradiente mais suave; sombra de contato segue a
  mão lateral (ax 0,175, k 0,26→0,18).

Leitura da folha inteira: atrás mãos laterais descendo e diagonal
mais suave; fechada sem regressão; perfil mão descendo; palco
patch centrado e um pouco menos vermelho. Residuais honestos:
mãos ainda pálidas contra b1/81, diagonal ainda lê no zoom,
fio preto segue sob o patch, patch ainda blob no zoom máximo.
Não é fechamento de bunda/vagina/ânus.

## Medidas/testes

Canal igual à base: ride 88 mm/lateral 2,5 mm; amazon 55/13,7;
ass 42/9,6; boner 66/25,1. Base/ride/amazon/ass/boner sem roupa
renderizadas e lidas: sem regressão visível nova.
PASS: `internal_anatomy`, `teste_controles_02`, `blow_grossa_xray`
(FAILURES 0), `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
