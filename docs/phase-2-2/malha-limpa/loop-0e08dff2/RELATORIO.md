# Loop 0e08dff2 — mãos mais cheias, diagonal mais suave

Base: `0e08dff2`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base.

## Diagnóstico/variantes renderizadas e lidas
- Isolamento por material: lóbulos vermelhos nas coxas internas são
  superfície visível do patch (verde no HIDE_MAT=patch), não canal/pele.
- candA patch 100% DEF-spine: pior — patch pendurado no centro e
  saliente no perfil; GLB restaurado/reimportado.
- candB pesos ass/thigh x0,35 p/ spine: diff <=0,007% dos pixels,
  leitura igual; GLB restaurado/reimportado.
- candC (ficou): mão 1,32->1,42, curl -0,05/-0,07/-0,05 ->
  -0,02/-0,03/-0,02, adução maior, alvo do punho
  x148/y985/z-88 -> x142/y995/z-80 mm, coxas menos afastadas
  (giro z +-0,06 -> +-0,02). Mãos mais cheias/agrupadas na coroa,
  vão entre coxas um pouco mais estreito.
- candD (ficou): normal radial da face inferior 0,95->0,55
  (base+blend) e sombra de contato sob dedos 0,20->0,28.
  Diagonal mais suave no zoom/palco, mão pressionando na fechada.

Leitura da folha inteira: ganho nas mãos abertas/fechadas e
diagonal um pouco menos reta. Residuais honestos: lóbulos do patch
seguem nas coxas, mãos ainda pálidas/fragmentadas contra b1/81,
diagonal ainda lê no zoom, fio preto segue sob o patch, asa
fechada ainda existe. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x134/y827 mm, indicador x123/y848,
mindinho x157/y842, polegar x94/y920.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
