# Olhos e franja rodada 9 (2026-12-17)

Base `32e8c019`, refs blow_novas d9988248/5edcd3fc. Lucas julgou
o rosto ainda bem ruim: faixa escura sob a franja fonte, cunha de
pele lateral, caco no canto externo e olho planar.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)

- A olho aberto (amendoa 43x14 mm) + fade forte da folha da franja:
  olho visivel, mas o fade expos triangulo preto na testa. Rejeitada
  na franja.
- B cobertura da franja restaurada + olho aberto: olho visivel nas
  duas fases, cunha/caco continuam.
- Sondas sem base de sobrancelha/orbital: cunha persiste (vao
  tempora/orelha entre franja e mecha, nao base desenhada). Sonda
  sem hair_front_004 confirma os triangulos da testa sob a folha.
- C folha mais larga + amendoa curva em z + sombra de palpebra +
  iris clara interna: olho menos planar, cunha continua.
- D laterais da folha p/ frente: cunha igual. E folha ate a
  tempora: cunha igual. F mecha lateral desenhada: blob preto no
  canto do olho. Rejeitadas D/E/F; ficou B+C.

## Aplicado

- Amendoa 46x13 mm, iris 20 mm com camada clara interna, cilio
  grosso na palpebra superior (estava embaixo), linha inferior fina,
  sombra de palpebra e curvatura em z da amendoa.
- Bases orbital/sobrancelha menores e em tom de blush.
- Folha da franja com alpha por vertice (fade borda/laterais),
  ondulacao de mechas mais funda e tom um pouco mais claro: a faixa
  inferior le menos camada separada sob a franja fonte.

## Medidas (mesma camera)

- Iris castanha (caixa olho direito): funda 759 -> 880 px,
  rasa 638 -> 835 px.
- Preto na caixa da franja: funda 49.893 -> 48.892 px,
  rasa 52.512 -> 51.333 px.
- Cunha palida na caixa lateral: inalterada (959/338 px).
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus: inalteradas.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`; 0 SCRIPT ERROR nos renders.

Residual honesto: cunha palida da tempora e caco no canto externo
continuam (vao da malha fonte; folha/mecha desenhada nao fecharam
sem blob), faixa da franja ainda le camada, olho segue desenho
com curvatura leve. Sem prova no Galaxy S25; 0.1 aberto.
