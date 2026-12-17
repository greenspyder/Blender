# Loop bac7ac5a — lóbulos do patch, mãos, diagonal, fio, asa

Base: `bac7ac5a`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base.

## Diagnóstico/variantes renderizadas e lidas
- Patch medido no GLB: x ±22 mm, cauda inferior até y0,81;
  os lóbulos vermelhos nas coxas internas são a cauda do patch
  visível entre as coxas (pesos já testados nas rodadas anteriores).
- candA cauda estreita/recolhida leve (x-45%, z+18mm, y+12mm
  abaixo de y0,92): quase nada mudou; descartada.
- candB (ficou) cauda forte: x-65%, z+35mm, y+25mm abaixo de
  y0,92, base+morph juntos (`editar_patch_lobulos.py`, reproduz
  o GLB byte a byte a partir da base). Vermelho dos lóbulos
  quase sumiu atrás/fechada/palco; restam pontos brancos.
- candC (ficou): mão 1,42->1,34, curl -0,02/-0,03/-0,02 ->
  -0,06/-0,08/-0,06, adução pela metade; normal radial da face
  inferior 0,55->0,35 (base+blend); `DEF-ass` 0,74/0,80/0,74 ->
  0,70/0,82/0,70 (asa fechada menor); coxas giro z +-0,02 ->
  +-0,04 (vão/fio mais fechado).

Leitura da folha inteira: lóbulos bem menos vermelhos, mãos
menores e menos fragmentadas, asa fechada um pouco menor,
diagonal semelhante. Residuais honestos: pontos brancos do
patch nas coxas, mãos ainda pálidas/fragmentadas contra b1/81,
diagonal ainda lê no zoom, fio preto segue sob o patch, asa
fechada ainda existe. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x131/y838 mm, indicador x120/y859,
mindinho x156/y852, polegar x95/y931.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
