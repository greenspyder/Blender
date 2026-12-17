# Loop 55eeb4c3 — mãos cheias, lados estreitos, diagonal suave

Base: `55eeb4c3`. Lucas dormindo, loop da noite; GLM em paralelo.
Critério: folha ref b1/81 em cima, antes/depois mesma câmera/luz,
sem roupa; só sobe se ganhar visivelmente da base sem regredir
patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,36→1,44, curl de sample
  -0,10/-0,14/-0,10→-0,16/-0,20/-0,16, alvo do punho
  x132/y952/z-88→x128/y958/z-84 mm — mãos visivelmente mais
  cheias e dedos mais longos descendo a lateral, palco com mão
  próxima mais legível.
- candB: + `DEF-ass` 0,78/0,96/0,78→0,74/0,99/0,74, giro da
  coxa 0,16→0,13 e `DEF-thigh` escala 1,02→1,06 — lados um
  pouco menos largos/pontiagudos, coxa mais cheia na transição,
  perfil sem regressão visível.
- candC: + contato sob os dedos 0,22→0,28, normal radial da
  face inferior 0,30→0,42 (base+morph), patch opening
  2,05/1,78→2,15/1,86 e interior 1,55/1,42→1,62/1,48 —
  diagonal um pouco mais suave no zoom/palco, patch mais pálido
  no palco. Ficou candC.

Leitura da folha inteira: mãos mais cheias/longas, lados menos
largos, diagonal mais suave, patch menos blob. Residuais
honestos: mãos ainda pálidas/fragmentadas contra b1/81,
diagonal ainda lê no zoom/palco, fio preto segue sob o patch,
patch ainda blob no zoom máximo/palco, lados ainda com quina
na fechada. Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Pontas abertas: médio x110/y812 mm, indicador x100/y832,
mindinho x136/y832, polegar x76/y922.
Canal sem regressão: ride 88 mm/lateral 2,5; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas:
sem regressão visível nova (pair quebrado pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray`, `male_body_toggle`, `v4_contact_limit`;
0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
