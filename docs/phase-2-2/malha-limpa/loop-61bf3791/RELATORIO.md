# Loop 61bf3791 — mãos compactas, lados redondos, diagonal/patch suaves

Base: `61bf3791`. Critério: folha ref b1/81 em cima,
antes/depois mesma câmera/luz, sem roupa; só sobe se ganhar
visivelmente da base sem regredir patch/mãos/canal.

## Variantes renderizadas e lidas
- candA: mão escala 1,32→1,08, curl menor e alvo do punho
  mais medial/alto/frente — mãos mais compactas, polegar
  menos pendurado e perfil menos espetado.
- candB: sombra de contato sob os dedos mais estreita/fraca,
  normal radial da face inferior 0,30→0,18 (base+morph) e
  patch/interior/canal mais pálidos só na opening — diagonal
  um pouco menos marcada.
- candC: `DEF-ass` 0,92/0,82/0,86→0,88/0,84/0,84,
  `DEF-thigh` 1,04→1,00, cintura 1,10→1,06 e patch ainda
  mais pálido — lados da fechada mais estreitos/redondos.
- candD: coxas mais juntas, giro da mão e adução menores —
  mão aberta menos pendurada no perfil. Ficou candD.

Isolamento do patch: pintar materiais com `patch` de verde
mostrou a primitiva anatômica cobrindo a região do blob;
`skin.patch.interior` não tem primitiva no GLB atual. No GLB,
a parte visível do patch (alfa > 0,35) mede cerca de
22×107 mm em repouso e a faixa y=0,85–0,88 tem cor média
escura (0,406; 0,162; 0,175), por isso a escala de albedo
sozinha só clareia um pouco.

Leitura da folha inteira: mãos mais compactas descendo a
lateral, lados menos pontiagudos na fechada, diagonal e
patch um pouco mais suaves. Residuais honestos: mãos ainda
pálidas/fragmentadas contra b1/81, diagonal ainda lê no
zoom/palco, fio preto segue sob o patch, patch ainda blob
escuro no zoom máximo/palco. Não é fechamento de
bunda/vagina/ânus.

## Medidas/testes
Canal igual à base: ride 88 mm/lateral 2,5; amazon
55/13,7; ass 42/9,6; boner 66/25,1. Pontas abertas:
médio x156/y890 mm, indicador x147/y905, mindinho
x171/y900, polegar x121/y945.
Base/ride/amazon/ass/boner sem roupa renderizadas e
lidas: sem regressão visível nova (pair quebrado
pré-existente).
PASS: `internal_anatomy`, `teste_controles_02`,
`blow_grossa_xray` (FAILURES 0), `male_body_toggle`,
`v4_contact_limit`; 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no Galaxy S25; 0.1 segue aberto.
