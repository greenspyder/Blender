# Blow loop sobre f2a96c3 — lingua sob a haste, paisagem fechada

Base: `f2a96c3`, refs `blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop6-f2a96c3-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma fase; paisagem com camera nova).

## Diagnostico
- Lingua invisivel: a ponta geometrica ficava a ~20 mm do centro da
  haste (raio ~60 mm), dentro da peca; e o material nao tinha
  `cull_mode` desligado para a base (side,up,axis) de determinante
  negativo (a saliva ja tinha). Variantes A/B renderizadas com
  0 pixels de diferenca provaram a oclusao.
- Massa marrom sob o queixo na funda: sondas escondendo corpo dele,
  `body_008`, `body_010` e deslocando/escalando `balls.bone` nao
  mudaram nada; escondendo `penis_001` a massa some — e a haste
  clipando sob a mandibula na fase funda (126 mm).
- Paisagem: ela pequena a direita, perna dele dominando a esquerda,
  tronco diagonal, patch visivel.

## Variantes renderizadas no Godot real e lidas inteiras
- A lingua mais baixa/grossa sem cull: 0 pixels — rejeitada.
- B A + cull desligado: 0 pixels (ainda dentro da haste) — rejeitada.
- C ponta a 1,02x raio do anel na rasa: ponta rosa sutil sob a haste.
- D (ficou) ponta mais espessa/adiante na retirada (1,08x raio,
  +34 mm p/ fora, cor rosa): lingua rosa legivel sob a haste na rasa
  e na paisagem, encostando na haste, sem blob solto.
- E paisagem fechada (eye -0,05/1,04/-0,88, look 0,40/0,84/-0,45):
  ela grande no centro, ele cortado a esquerda como a ref, tronco
  menos diagonal; topo da cabeca levemente cortado.
- F/G/H garganta de pele sob a mandibula (3 posicoes): ovo/prato
  palido sob o queixo, massa marrom continua — rejeitadas/revertidas.
- I franja larga no GLB (x1,18 borda inferior): quase identica,
  zigue-zague e topologia/lineart — rejeitada, GLB restaurado.
- Final: D + camera paisagem intermediaria (eye -0,06/1,04/-0,90,
  look 0,40/0,83/-0,45).

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 12°.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit;
0 SCRIPT ERROR nos renders e testes.

## Residual honesto
Massa marrom sob o queixo na funda continua (haste clipando sob a
mandibula; bulge de pele piorou). Borda da franja em zigue-zague e
entalhe de testa continuam. Tronco ainda diagonal no retrato.
Sem prova no S25; 0.1 aberto.
