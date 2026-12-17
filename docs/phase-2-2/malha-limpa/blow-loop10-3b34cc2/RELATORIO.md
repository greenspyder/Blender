# Loop10 blow sobre 3b34cc2 (2026-12-17)

## Verificacao Grok (refatoracao)
- Commits 62e3e502 + 3b34cc2a sobre b77fb732: so ARCHITECTURE.md,
  pose_registry.gd (API morta fora) e pose_registry_contract_test.gd novo.
  Nenhuma anatomia/pose/malha/palco tocados (diff --stat confere).
- Reproduzido: pose_registry_contract PASS (10 ids), observation "Observacao 0",
  blow_grossa_xray FAILURES 0, internal_anatomy RESULT PASS, 0 SCRIPT ERROR.
- Contagem atual: 105 testes, 92 SceneTree (104/91 antes do teste novo).

## Visual (fisica, nao massa forcada)
- Compressao do selo 5,5 -> 8,3 mm na funda (fracao 0,085 -> 0,130; rasa 0,090):
  boca comprime a haste, bochecha enche o dobro (bulge 8 -> 16 mm) cobrindo
  a massa marrom no anel; anel mais fino (raio 75 -> 72 mm, tubo superior
  0,135 -> 0,100) sem ler mangueira.
- Retrato: fov 36 -> 38, mira -0,095: peitos inteiros no quadro como a ref
  d9988248, cabeca inteira, patch fora (variante fov40/-0,120 mostrava patch).
- Paisagem: olho (0,00/1,01/-0,86), mira (0,46/0,84), fov 40: ela maior no
  centro, perna dele cortada a esquerda (variante olho x+0,08 piorava a perna).
- Saboneteira: 3 variantes na fonte GLB rejeitadas sem push — cor de vertice
  invisivel (COLOR_0 descartado no import skin), cova geometrica 5 mm e
  10 mm invisiveis no shading toon/normais. GLB restaurado byte a byte.
  Rota futura: normais recalculadas + lineart de clavicula, nao cor.
- Medidas: funda 142,0 mm lateral 0,0; rasa 63,3/0,2; dobra 6 graus.
- Testes PASS: pose_registry_contract, blow_grossa_xray (FAILURES 0),
  internal_anatomy, teste_controles_02, male_body_toggle, v4_contact_limit.

## Residual
Massa marrom menor mas presente no centro do anel na funda; saboneteira nao
le; peitos cortados no rodape da paisagem; marcas amarelas de fluido no
pescoco/peito; tronco diagonal no retrato. Sem prova S25; 0.1 aberto.
