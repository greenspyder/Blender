# 0.0.5fn — rosto: locks sólidos na fonte + orto (2026-12-20)

Sobre `46287346` (0.0.5fm autorizada por Lucas). Foco total no rosto,
melhorar independente da referência. Integrado, sem prova no S25,
0.1/0.0.5 abertos.

## Diagnóstico

- O Mint CC0 já é centenas de componentes (locks) sobrepostos
  (11992 vértices, 474 componentes) lendo placa única: dose de
  onda/fio/clump/escala saturou fk–fm porque nenhum parâmetro cria
  separação entre locks sobrepostos.
- Orto do rosto no GLB: cabeça (skin.face) 253 mm (y 1.519–1.772),
  olho centro y 1.648 = 0.49 da altura (tabela anime: metade, ok),
  ponta do nariz y 1.636, boca y 1.583, queixo y 1.519. Boca a
  ~1/3 nariz→queixo pediria y ~1.596: boca 13 mm baixa, terço
  inferior longo — a bochecha plana longa é proporção do sólido.

## O que entrou (fonte/bake)

- Separação real dos locks por componente no bake: cada componente
  (≥40 vértices, fora franja/topo) encolhe para o próprio eixo
  abaixo do crânio (`MINT_LOCKS=0.50`), afasta radialmente
  (`MINT_LOCK_OUT=0.010`) e ganha ponta com comprimento
  desencontrado determinístico (`MINT_LOCK_STAGGER=0.05`).
  Vão real entre locks, não fio pintado. Franja segmentada e
  compensação Z da fm intactas.
- Defaults do bake atualizados; rebake A0.22 reproduz o GLB por
  md5 `f5aa2c0f`.

## Variantes lidas no Godot real

- A locks 0.35/stagger 0.03: quase igual (sobreposição esconde).
- B locks 0.60/stagger 0.06/out 0.012: massa lateral mais estreita,
  pontas desencontradas, mas desfiadas demais — moderado no final.
- C B + boca sobe (`LIP_CY=1.590`): boca descola da pele/dentes e
  vira sorriso pálido no frontal — rejeitada, cuidado com o feio.
  Reposicionar a boca exige mover pele/dentes/língua juntos.
- D B + `CHIN_SHORT=0.32`: quase igual (só abaixo de y 1.56).
- Final moderado: massa lateral menos placa com separação nas
  pontas, mechas frontais apontadas/desencontradas, sem orelha ou
  escalpo expostos. Outras poses (base/ride/titjob/amazon) sem
  quebra nova.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`.

## Residual honesto

Rosto ainda falta muito: massa lateral/traseira ainda placa (agora
separada nas pontas), mechas fitas curtas, bochecha plana longa
(boca 13 mm baixa no orto; rota é mover o conjunto boca na fonte),
boca frontal ainda pequena, língua rosa menor na retirada, amazon
rosto distorcido e ele blob. Diferença ref×jogo ainda reconhecível.
