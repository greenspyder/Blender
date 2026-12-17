# Loop 7f110ada — mãos cheias, lados estreitos, patch pálido

Base: `7f110ada`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem regredir
patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,16→1,24, curl de sample
  -0,06/-0,09/-0,06→-0,03/-0,05/-0,03, alvo do punho
  x140/y968/z-98→x136/y960/z-92 mm — mãos um pouco mais
  cheias/baixas descendo a lateral, perfil com mão mais legível.
- candB: + `DEF-ass` 0,85/0,88/0,83→0,82/0,90/0,81,
  `DEF-thigh` escala 0,98→0,96 e giro ±0,14→±0,16, cintura
  1,04→1,02 — lados levemente mais estreitos, coxas mais
  juntas (fio mais curto), perfil sem regressão visível.
- candC: + contato sob os dedos 0,11→0,16, normal radial da
  face inferior 0,18→0,12 (base+morph) e patch opening
  1,72/1,54→1,90/1,66 — patch um pouco mais pálido no palco,
  diagonal sem piorar. Ficou candC.

Leitura da folha inteira: mãos mais cheias, lados menos
largos, patch menos blob escuro no palco. Residuais honestos:
mãos ainda pálidas/fragmentadas contra b1/81, diagonal ainda
lê no zoom/palco, fio preto segue sob o patch, patch ainda
blob no zoom máximo/palco, lados ainda com quina na fechada.
Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x133/y851 mm, indicador x125/y868,
mindinho x153/y868, polegar x98/y931.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray`, `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
