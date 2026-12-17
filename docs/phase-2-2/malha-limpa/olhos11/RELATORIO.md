# Rosto rodada 11 (2026-12-17)

Base `3ad7fed0` (olhos10), refs blow_novas d9988248/5edcd3fc.
Lucas: prosseguir melhorando, ainda bem ruim. Local, sem GLM/Kimi.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)

- A canto da folha arredondado subindo nas laterais: canto retangular
  some mas faixa de pele da tempora cresce. Rejeitada nesse ponto.
- B laterais da folha descem abraçando a tempora (recuo z, afunila x):
  faixa de pele menor, canto vira ponta de mecha sobre a sobrancelha,
  mergulho central fecha o triangulo de pele/entalhe do centro. Ficou.
- C mecha lateral mais longa/larga + olho curvado (amendoa/iris/cilios
  com centro a frente, tilt 2,5 -> 1,2 mm) + nariz desenhado: olho
  menos plano/inclinado; nariz nao aparecia (embutido atras da
  bochecha/blush, sonda sem nariz diff 0 px).
- D-H ancoras do nariz (centro sobrancelha, osso DEF-nose, sinais):
  invisivel; sonda de posicao mostrou ancora atras da peca/bochecha.
- I prioridade de render: igual (transparente do blush por cima).
- J no_depth_test: nariz aparece, ponta no topo (y invertido no frame).
- Final: ponta do nariz embaixo, traco suave, lineart sem depth
  (nao atravessa a peca nas duas fases, lido na folha).

## Aplicado (so blow_grossa)

- Folha da franja: laterais descem 24 mm abraçando a tempora com
  recuo z 34 mm e afunilamento x 16%, centro mergulha 7 mm.
- Mechas laterais mais altas/longas/largas (topo 1,755, comp. 270 mm,
  meia-largura 25 mm) cobrindo mais tempora/orelha.
- Olho curvado: centro da amendoa/iris/cilios 3-4 mm a frente dos
  cantos, tilt reduzido.
- Nariz desenhado: sombra curta + arco da ponta entre os olhos sobre
  o blush, ancorado em DEF-nose.

## Medidas (mesma camera)

- Caixa da tempora: pele exposta funda 15.486 -> 13.304 px,
  rasa 12.065 -> 10.464 px; preto funda 10.455 -> 11.244 px,
  rasa 14.354 -> 15.136 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: orelha ainda exposta maior que a ref, triangulo
preto no escalpo a direita, olho segue desenho (curvado, nao malha),
nariz e lineart sem depth. Sem prova no Galaxy S25; 0.1 aberto.
