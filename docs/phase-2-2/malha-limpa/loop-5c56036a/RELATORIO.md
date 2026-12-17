# Loop 5c56036a — mãos cheias, contato, diagonal, fio (2026-12-17)

Base `5c56036a`, folha ref b1/81 × antes/depois mesma câmera/luz, sem roupa,
lida inteira antes do push. Critério: só sobe o que ganha visivelmente da base.

## Leitura
Mãos mais cheias e visíveis descendo a coroa (menos cacos brancos laterais),
sombra de contato sob os dedos pressionando, diagonal da face inferior um
pouco mais suave, vão entre coxas fechando mais alto (fio mais curto).
Fechada/perfil/palco sem regressão. Residual: mãos ainda pálidas contra
b1/81, diagonal ainda lê no zoom, fio segue sob o patch, asa lateral ainda
existe no palco, patch ainda blob no zoom máximo. Não é fechamento.

## Mudanças
- `pose_stage.gd`: alvo das mãos opening x136→128, y1005→1020, z-95→-115 mm.
- `hibana_opening.gd`: mão escala 1,27→1,38; curl dedos/polegar
  -0,10/-0,13/-0,10 → -0,04/-0,05/-0,04; coxas giro z ±0,07→±0,09.
- `buttock_sulco.gd` (opening): contato centro (0,150;0,925)→(0,132;0,950),
  sigma 0,050/0,060→0,055/0,070, k 0,30→0,38; normal radial face inferior
  0,10→0,18 (base+blend).

Pontas abertas: médio x113/y851, indicador x102/y873, mindinho x139/y860,
polegar x78/y947 mm (base: 121/855, 111/875, 146/866, 90/949).

## Verificação
Base/ride/amazon/ass/boner sem roupa renderizadas e lidas, sem regressão
nova. Canal: ride 88/lateral 2,5; amazon 55/13,7; ass 42/9,6; boner
66/25,1 mm. Testes PASS: internal_anatomy, teste_controles_02,
blow_grossa_xray (FAILURES 0), male_body_toggle, v4_contact_limit;
0 SCRIPT ERROR. Sem prova no S25; 0.1 segue aberto.
