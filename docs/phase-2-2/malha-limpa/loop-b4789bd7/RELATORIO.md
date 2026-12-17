# Loop b4789bd7 — mãos menores, asa menor, patch pálido

Base: `b4789bd7`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem regredir
patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,38→1,24, curl de sample
  -0,08/-0,10/-0,08→-0,14/-0,17/-0,14, adução menor
  (-0,10/0/0,08/0,12), alvo do punho x122/y950/z-80→
  x130/y962/z-88 mm — mãos menores e mais agrupadas, menos
  cacos brancos sobre a banda.
- candB: + `DEF-ass` 0,70/1,01/0,70→0,72/0,96/0,72, giro da
  coxa 0,11→0,07 e `DEF-thigh` escala 1,09→1,03 — asa/lado
  fechado menos pontudo, perfil intacto.
- candC: + contato sob os dedos 0,32→0,26, normal radial da
  face inferior 0,50→0,58 (base+morph), patch opening
  2,25/1,94→2,42/2,08 e interior 1,68/1,54→1,80/1,64 —
  diagonal um pouco mais suave, patch menos blob no palco.
  Ficou candC.

Leitura da folha inteira: mãos menores/agrupadas, asa fechada
menor, patch mais pálido. Residuais honestos: mãos ainda
pálidas/fragmentadas contra b1/81, diagonal ainda lê no zoom,
fio preto segue sob o patch, patch ainda blob no palco/zoom
máximo, lados ainda com quina/asa na fechada. Não é fechamento
de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x118/y847 mm, indicador x109/y865,
mindinho x140/y864, polegar x87/y940.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray`, `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
