# Loop a14f316 — diagonal, fio, mãos, ânus palco (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`a14f316`. Folha lida inteira antes do push.

## Diagnóstico por isolamento
- Diagonal no zoom aberto é dobra geométrica da casca/morph
  (persiste pintando skin de verde, com dose 0, com normais
  recalculadas, com delta do morph suavizado e com bojo
  posterior de 20 mm — variantes renderizadas e descartadas:
  suavizar delta trouxe riscos brancos de lineart; bojo e
  normais não mudaram a leitura). O que amacia é o gradiente:
  envelope da face inferior com fade em z/bordas (corte duro
  lia quina), radial 1,30→0,55, dobra AO k 0,90→0,35 sigma
  0,024→0,034.
- Ânus maior no GLB (x1,18–1,28) leu coração rosa no zoom:
  descartado, GLB revertido ao da base. Sombra interior
  estendida até o ânus também leu coração: revertida.
- Cache de import: editar GLB sem apagar
  `.godot/imported/hibana.glb-*.scn` renderiza o antigo
  (md5 idêntico) — apagar e `--import` antes de julgar.

## Mudanças (só o que ganhou na folha)
1. `buttock_sulco.gd` (opening): envelope inferior com fade,
   radial mais suave, dobra AO mais larga/fraca — diagonal
   vira sombra de dobra, sem quina reta. Sombra de contato
   sob os dedos na coroa (AO 0,26) — mão pressionando, não
   flutuando pálida.
2. `hibana_opening.gd` + alvo em `pose_stage.gd`: mãos mais
   mediais/baixas/frente, giro 0,58→0,38, curl
   0,62/0,80/0,58→0,72/0,92/0,66, adução maior — dedos
   descem agrupados pela lateral da coroa agarrando, menos
   chevron pálido. Pontas abertas x141–145→136–141 mm,
   y 964–969→955–965 mm. Coxas menos afastadas
   (thigh z 0,020→0,006): fio entre coxas encurta.

## Verificação
- Folha ref × antes/depois lida: mãos agarrando a lateral,
  diagonal mais suave, perfil com sombra de contato, fechada
  sem regressão. Base/ride/amazon/ass/boner sem roupa
  renderizadas: sem regressão nova (pair quebrado
  pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass
  42/9,6; boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray (FAILURES 0), male_body_toggle,
  v4_contact_limit. 0 SCRIPT ERROR nos renders.

## Residual honesto
Diagonal ainda lê no zoom (dobra da casca, precisa fonte);
fio preto encurtou, não sumiu; mãos ainda pálidas contra
b1/81; ânus ainda pequeno no palco. Não é fechamento de
bunda/vagina/ânus, sem prova no S25, 0.1 aberto.
