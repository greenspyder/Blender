# Loop f21120b9 — mãos cheias, lados estreitos, diagonal suave

Base: `f21120b9`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem regredir
patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,24→1,36, curl de sample
  -0,03/-0,05/-0,03→-0,10/-0,14/-0,10, alvo do punho
  x136/y960/z-92→x132/y952/z-88 mm — mãos visivelmente mais
  cheias e dedos mais longos descendo a lateral, perfil com mão
  mais legível.
- candB: + `DEF-ass` 0,82/0,90/0,81→0,78/0,96/0,78 e
  `DEF-thigh` escala 0,96→1,02 — lados um pouco menos largos,
  coxa mais cheia na transição, perfil sem regressão visível.
- candC: + contato sob os dedos 0,16→0,22, normal radial da
  face inferior 0,12→0,30 (base+morph) e patch opening
  1,90/1,66→2,05/1,78 — diagonal um pouco mais suave no
  zoom/palco, patch sem piorar. Ficou candC.

Leitura da folha inteira: mãos mais cheias/longas, lados menos
largos, diagonal mais suave. Residuais honestos: mãos ainda
pálidas/fragmentadas contra b1/81, diagonal ainda lê no
zoom/palco, fio preto segue sob o patch, patch ainda blob no
zoom máximo/palco, lados ainda com quina na fechada.
Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x121/y827 mm, indicador x112/y846,
mindinho x144/y847, polegar x86/y924.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray`, `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
