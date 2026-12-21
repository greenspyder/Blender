# 0.0.5ig — rosto na penetracao / bolsa solta

Base `83bf7240`. Lucas: rosto quebrando na penetracao.

## Variantes (Godot real)
- A bolsa contida OPEN0.68 DN0.58 + bico NOSE_TIP-0.026
  FACE_Z-0.013: quase igual.
- B A + bochecha/placa: quase igual.
- C forte OPEN0.60 DN0.35 SHAPE0.45: bolsa preta some,
  boca vira fenda rosa/fundo menor, rejeitada.
- D moderado OPEN0.64 DN0.45 SHAPE0.50 NOSE_TIP-0.028
  FACE_Z-0.014 CHEEK_LOBE0.022 LOCK_SEP0.46 TAPER0.64
  CHEEK_APPLE0.29: final nos defaults duraveis.
  Rebake por defaults md5 b329eefa estavel (2 bakes).

## Ganho/residual
Bolsa preta solta menor na funda, bico recua leve,
bochecha/placa levemente melhores. Ganho sutil: bolsa
ainda le solta, bico no perfil, fundo pequeno, placa
lateral, bochecha plana longa, 29,8 mm fora.

## Medidas/testes
Funda 150,9 mm no_limite, lateral 0,0, dobra 10,4;
retirada 45,9 mm. PASS FAILURES 0: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact.
Sem S25; 0.1/0.0.5 abertos.
