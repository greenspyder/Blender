# Loop fcf2ef84 — pontos brancos do patch, mãos, diagonal, fio, asa

Base: `fcf2ef84`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base.

## Diagnóstico/variantes renderizadas e lidas
- Isolamento: pintar o material `patch` de verde cobre os
  lóbulos das coxas internas e some com os pontos brancos;
  esconder canal não muda. Os pontos são a cor do patch
  estourada pela escala de albedo da opening (4,50/4,00/4,00),
  não o canal.
- candA escala patch 2,75/2,50/2,50 e interior
  2,55/2,35/2,38: branco menor, ainda presente.
- candB (ficou) patch 2,05/1,88/1,88 e interior
  1,95/1,80/1,84: pontos brancos quase somem atrás/fechada/
  palco, lóbulos leem rosa pálido.
- candC mãos 1,34->1,27, curl -0,06/-0,08/-0,06 ->
  -0,10/-0,13/-0,10, alvo do punho mais medial/alto/atrás
  (x136/y1005/z-95 mm), `DEF-ass` 0,70/0,82/0,70 ->
  0,66/0,84/0,66, coxas giro z +-0,04 -> +-0,06, normal
  radial da face inferior 0,35->0,18 (base+blend), sombra de
  contato 0,28->0,38. Mãos/asa ganharam; contato virou mancha
  escura no palco.
- candD (ficou) contato 0,38->0,30, radial 0,18->0,10,
  gradiente do topo 0,18->0,10, `DEF-ass` ->
  0,64/0,85/0,64, coxas giro z +-0,07.

Leitura da folha inteira: pontos brancos quase sumiram,
mãos menores e mais agrupadas sobre a coroa, asa fechada
menor, diagonal um pouco mais suave. Residuais honestos:
mãos ainda pálidas/fragmentadas contra b1/81, diagonal
ainda lê no zoom, fio preto segue sob o patch, asa fechada
ainda existe, mancha de contato ainda lê no palco. Não é
fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x121/y855 mm, indicador x111/y875,
mindinho x146/y866, polegar x90/y949.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
