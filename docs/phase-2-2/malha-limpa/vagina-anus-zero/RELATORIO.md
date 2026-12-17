# Vagina e anus do zero (Lucas, 2026-12-17)

Base: d8e12162 (via 8d660db2/dd0f01c). Refs b1/81. Lucas: anus tinha sumido
e o anterior nao tinha nada a ver com a ref; vagina podia tentar do zero
com o aprendido.

## Desenho novo (pose_stage_core.gd, _update_patch_lineart)
- Labios externos: montes parametricos em gota (afila nas pontas, topo
  mais estreito), tom de pele, relevo 7,5 mm — nada de disco oval/badge.
- Labios internos: fitas rosas ao longo da fenda.
- Interior: gota recuada 10 mm atras, escura; fenda lineart fina.
- Lineart: arcos quebrados na borda externa (nao oval fechado).
- Anus do zero: anel achatado pequeno separado acima da entrada
  (centro +47 mm local), interior escuro, lineart fina.
- Material unshaded: a luz do palco lavava os tons para branco.
- Abrir: labios separam 3,5 mm/lado, interior +45%, fenda +140%;
  o anus nao alarga mais com a escala global antiga.

## Variantes renderizadas/lidas (Godot real, folha antes/depois)
- A zero inicial: anus leu alvo (anel duplo), vagina palida/oval.
- B suave: montes estreitos, tons saturados, anus achatado — interior
  ainda coluna escura larga na aberta.
- C unshaded + separacao menor: tom casa com a pele, anus anel fino.
- D final: interior/fenda mais curtos, sem colar no anus. Ficou D.

## Medidas/testes
- Entrada local: largura ~29 mm, altura ~62 mm (escala 0,76 no palco);
  anus anel 13,6x7,8 mm local, centro 47 mm acima do centro da entrada.
- PASS: internal_anatomy, teste_controles_02, blow_grossa_xray
  (FAILURES 0), male_body_toggle, v4_contact_limit, pose_registry_contract.
- Render final 0 SCRIPT ERROR. Sem prova no S25; 0.1 aberto.

## Residual honesto
- Ainda procedural: no zoom maximo a entrada le desenho aplicado, nao
  malha; asas rosa do patch/morph nas laterais continuam; perfil com
  prateleira (morph/malha). Anus le anel pequeno, mais simples que a ref.
