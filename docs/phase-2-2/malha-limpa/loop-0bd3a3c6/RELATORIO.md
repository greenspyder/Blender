# Loop 0bd3a3c6 — mãos cheias, lados menos pontiagudos, patch pálido

Base: `0bd3a3c6`. Critério: folha ref b1/81 em cima,
antes/depois mesma câmera/luz, sem roupa; só sobe se ganhar
visivelmente da base sem regredir patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,18→1,32 + curl 0,05/0,08/0,05→
  0,16/0,22/0,16 — mãos mais cheias na fechada/perfil,
  menos cacos pálidos.
- candB: + `DEF-thigh` 1,10→1,04 e `DEF-ass`
  0,88/0,80/0,84→0,92/0,82/0,86 — lados da fechada em
  arco menos pontiagudo, patch junto, perfil sem regressão.
- candC: + patch/interior/canal mais pálidos só na opening
  — blob escuro do palco um pouco menos vermelho.
- candD: + sombra de contato sob os dedos recentrada
  (ax 0,165/y 0,940, k 0,22) e normal radial da face
  inferior 0,22→0,30 (base+morph) — diagonal um pouco
  mais suave. Ficou candD.

Leitura da folha inteira: mãos mais cheias descendo a
lateral, lados menos pontiagudos, patch menos escuro.
Residuais honestos: mãos ainda pálidas/fragmentadas
contra b1/81, diagonal ainda lê no zoom, fio preto segue
sob o patch, patch ainda blob no zoom máximo/palco.
Não é fechamento de bunda/vagina/ânus.

## Medidas/testes
Canal igual à base: ride 88 mm/lateral 2,5; amazon
55/13,7; ass 42/9,6; boner 66/25,1. Pontas abertas:
médio x169/y848 mm, indicador x161/y865, mindinho
x184/y866, polegar x125/y907.
Base/ride/amazon/ass/boner sem roupa renderizadas e
lidas: sem regressão visível nova (pair quebrado
pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
