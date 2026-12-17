# Loop 9a839ee — diagonal fonte, fio, mãos, ânus (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`9a839ee`. Folha lida inteira antes do push.

## Diagnóstico por isolamento
- Diagonal: persiste escondendo body_010/dress/clothes e com
  AO da dobra zerado — é a dobra da própria pele, reta pela
  topologia/morph. Variantes na fonte (GLB) renderizadas e
  descartadas: bojo 16 mm na face inferior (quase não muda),
  bojo+normal radial (plano persiste), bojo+normal+curvar a
  linha da dobra (perfil vira prateleira, pior). GLB revertido.
- Ânus só por cor (anel saturado/centro escuro, sem crescer):
  ganho invisível na folha — descartado, GLB revertido.
- Mão branca/garra: polegar pendurado lateral + giro z da mão
  apontando dedos p/ dentro. Dedos estendidos (curl baixo)
  leu pior no perfil; alvo atrás demais flutua atrás da banda.

## Mudanças (só o que ganhou na folha)
1. `hibana_opening.gd`: giro da mão z 0,34→0,08 e x 0,38→0,52,
   curl 0,72/0,92/0,66→0,55/0,70/0,50, polegar
   0,65/0,82/0,62→0,30/0,40/0,30 — dedos agrupados na lateral
   da coroa, polegar não pendura mais. Pontas abertas
   x136–141→154–159 mm, y 955–965→960–969 mm.
2. `pose_stage.gd` alvo do seat: x 0,140→0,152, y 0,962→0,978,
   z −0,100→−0,082 — mão pousa na superfície no perfil.
3. `buttock_sulco.gd` (opening): dobra AO sigma 0,034→0,052,
   k 0,35→0,22 — diagonal mais suave/larga, sem quina.
4. Coxas um pouco mais juntas (thigh z 0,006→−0,004): fio
   entre coxas não piora, vão fecha mais alto.

## Verificação
- Folha ref × antes/depois lida: mão aberta agrupada na coroa
  sem polegar pendurado, perfil com mão na superfície e dedos
  descendo, diagonal mais suave, fechada sem regressão.
  Base/ride/amazon/ass/boner sem roupa: sem regressão nova
  (pair quebrado pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass
  42/9,6; boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray, male_body_toggle, v4_contact_limit.
  0 SCRIPT ERROR nos renders.

## Residual honesto
Diagonal ainda lê no zoom (dobra da casca/morph, precisa
fonte Blender, não campo); fio preto segue abaixo do patch;
mãos ainda pálidas contra b1/81 e garra leve no palco;
ânus ainda pequeno/teardrop no palco. Não é fechamento de
bunda/vagina/ânus, sem prova no S25, 0.1 aberto.
