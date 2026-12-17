# Loop e556c03a — mão sem exagero, lados estreitos, diagonal suave

Base: `e556c03a`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem exagerar a
mão e sem regredir patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,44→1,38 (sem exagerar), curl de sample
  -0,16/-0,20/-0,16→-0,08/-0,10/-0,08, adução maior
  (-0,18/0/0,13/0,20), alvo do punho x128/y958/z-84→
  x122/y950/z-80 mm — dedos menos cacos, mais agrupados
  descendo a lateral.
- candB: + `DEF-ass` 0,74/0,99/0,74→0,70/1,01/0,70, giro da
  coxa 0,13→0,11 e `DEF-thigh` escala 1,06→1,09 — lados
  menos largos/pontiagudos, coxa mais cheia, perfil intacto.
- candC: + contato sob os dedos 0,28→0,32, normal radial da
  face inferior 0,42→0,50 (base+morph), patch opening
  2,15/1,86→2,25/1,94 e interior 1,62/1,48→1,68/1,54 —
  diagonal mais suave no palco, patch um pouco menos blob.
  Ficou candC.

Leitura da folha inteira: lados mais estreitos, dedos menos
fragmentados sem mão maior, diagonal mais suave, patch menos
vermelho. Residuais honestos: mãos ainda pálidas/fragmentadas
contra b1/81, diagonal ainda lê no zoom, fio preto segue sob o
patch, patch ainda blob no palco/zoom máximo, lados ainda com
quina/asa na fechada. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x110/y823 mm, indicador x103/y841,
mindinho x132/y844, polegar x75/y918.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray`, `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
