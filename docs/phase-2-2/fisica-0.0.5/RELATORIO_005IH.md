# 0.0.5ih — rosto na penetracao / bolsa recua atras do selo

Base `7f5282a2`. Lucas: rosto quebrando na penetracao.

## Variantes (Godot real)
- A bolsa contida OPEN0.58 DN0.38 UP0.88: quase igual.
- B A + bico NOSE_TIP-0.032 FACE_Z-0.016, bochecha
  LOBE0.026 APPLE0.32, placa LOCK_SEP0.50 TAPER0.70.
- C fundo largo OPEN0.70 DN0.55 SX0.86: bolsa preta
  maior na funda, rejeitada.
- D B + MOUTH_CY1.590: aba rosa solta pior, rejeitada.
- E B + topologia morph: loops da bolsa (li>=3) recuam
  `MOUTH_BAG_RETREAT=0.012` atras do selo ao abrir.
  Final nos defaults duraveis; rebake md5 a6b50aef
  estavel (2 bakes).

## Ganho/residual
Bolsa preta solta menor na funda, bico recua leve,
bochecha mais cheia, placa levemente separada. Ganho
sutil: bico no perfil, fundo pequeno, placa lateral,
bochecha plana longa, 29,8 mm fora.

## Medidas/testes
Funda 150,9 mm no_limite, lateral 0,0, dobra 10,4;
retirada 45,9 mm. PASS FAILURES 0: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact.
Sem S25; 0.1/0.0.5 abertos.
