# Rosto rodada 12 (2026-12-17)

Base `f00381ef` (olhos11), refs blow_novas d9988248/5edcd3fc.
Lucas: prosseguir melhorando, ainda bem ruim. Local, sem GLM/Kimi.
Residuais atacados: orelha exposta, triangulo preto no escalpo,
olho desenho, nariz.

## Sondas
- Sem `hair_front_004`: triangulos pretos da sobrancelha e escalpo
  em escada aparecem; orelha segue exposta (mecha nao a cobria).
- Sem `hair_back_001`: triangulo do escalpo persiste na folha da
  frente; era a borda em escada do cabelo de tras vazando pela
  folha semitransparente.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)
- A mecha frontal mais larga/fora: lamina preta sobre a mandibula,
  orelha atras. Rejeitada.
- B fita lateral (plano z-y): orelha ainda fora, caco preto sob ela.
- C fita fora/larga: orelha coberta mas cortina preta ate o pescoco.
- D meio-termo: orelha coberta com ponta espiando (ref). Ficou base.
- E folha do escalpo mais alta/larga + olho semicerrado (abertura
  14,2->11,6 mm, iris 22,4->19,2 mm, cilio 3,3->4,6 mm) + nariz
  curto/fino (38->27 mm): olho/nariz melhores, triangulo persiste.
- F folha opaca + mecha mais larga p/ tras: escalpo limpo,
  triangulo quase some, orelha espiando em crescente.
- G final: mecha mais curta com ponta desvanecendo no pescoco.

## Aplicado (so blow_grossa)
- Mechas laterais em fita lateral abraçando a orelha (cx 112 mm,
  cz 42 mm, meia-largura 50 mm afunilando, comp. 168 mm).
- Folha da franja opaca, mais larga/alta (130 mm, +160 mm).
- Olho semicerrado visivel, cilio grosso, sobrancelha fina.
- Nariz desenhado curto/fino/claro.

## Medidas (mesma camera)
- Pele na caixa da orelha: funda 5.357 -> 1.650 px, rasa
  3.889 -> 1.215 px.
- Preto na caixa do escalpo: funda 20.700 -> 15.379 px, rasa
  21.843 -> 18.719 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: triangulo preto pequeno ainda no escalpo a
direita, olho segue desenho (curvado, nao malha), nariz e lineart
sem depth, mecha lateral le massa preta unica. Sem prova no
Galaxy S25; 0.1 aberto.
