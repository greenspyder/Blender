# Loop 06397e73 — laterais das bandas redondas, sem ponta

Base: `06397e73`. Lucas: lados da bunda ainda pontiagudos demais.
Critério: só sobe se a folha (ref b1/81 em cima, antes/depois
mesma câmera/luz, sem roupa) mostrar lados visivelmente redondos
atrás/perfil/palco, sem massa derretida nem regredir
patch/mãos/canal.

## Diagnóstico

A ponta lateral na fechada vinha da escala da coxa na pose
(`DEF-thigh` 1,18) somada ao canto lateral da casca. Escala da
banda menor (candB, `DEF-ass` x0,80) partia o patch em dois
lóbulos separados — descartada. Geometria sozinha no canto
(candC/D/E, campo centrado y0,93→0,84) mudava 2,5–6 mil pixels
e a ponta seguia. Coxa 1,06 (candF) arredondava o lado mas
abria vão central no patch.

## O que ficou (candH)

- `hibana_opening.gd`: `DEF-thigh` 1,18 → 1,10 (só opening).
- `hibana.glb` via `editar_laterais_redondas.py` força 1,4
  (reproduz o GLB a partir da base): canto lateral posterior
  redistribuído — ponta puxada para dentro, arco enchido
  acima/abaixo, canto inferior sobe; patch (mesh3 prim3)
  estreitado x0,80 base+morph, fechando o vão central.
  1.500 vértices >1 mm, máx 35,8 mm.

Leitura da folha inteira: fechada com lados em arco, sem a
ponta; aberta/palco patch mais estreito e junto; perfil sem
regressão. Residuais honestos: mãos ainda pálidas/fragmentadas
contra b1/81, diagonal ainda lê no zoom, fio preto segue sob
o patch, patch ainda blob escuro no zoom máximo. Não é
fechamento de bunda/vagina/ânus.

## Medidas/testes

Canal igual à base: ride 88 mm/lateral 2,5 mm; amazon 55/13,7;
ass 42/9,6; boner 66/25,1. Base/ride/amazon/ass/boner sem
roupa renderizadas e lidas: sem regressão visível nova
(pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
