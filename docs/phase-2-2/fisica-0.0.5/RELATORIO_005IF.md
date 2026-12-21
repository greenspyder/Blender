# 0.0.5if — rosto na penetracao / abertura seguindo peca

Base `72c9d07d`. Lucas: rosto bem bugado na penetracao.

## Sondas (Godot real)
- Boca preta solta na funda persiste sem OralCavity e sem
  LipPad, some sem boca.fonte: dono e o morph da bolsa fonte.
- Bico nariz/labio persiste em todas: fonte (nose tip/face z).
- Abertura: pads 63,7 mm funda contra alvo 47,8 (diametro-3).

## Variantes
- A ring_r 1,38->1,18 x raio medido: pads 53,4 funda /
  46,6 retirada (alvo 48,2/43,6), selo segue a peca.
- B ring 1,08: quase igual, rejeitada.
- C bake forte NOSE_TIP-0.028 FACE_Z-0.014 MOUTH_OPEN0.72
  DN0.65: bico recua, frontal piora leve.
- D moderado NOSE_TIP-0.022 FACE_Z-0.011 MOUTH_OPEN0.78
  DN0.72 CHEEK_LOBE0.018 LOCK_SEP0.41: final nos defaults
  duraveis (fix + bake). Rebake por defaults md5 6744e4a4
  estavel.

## Medidas/testes
Funda 150,9 mm no_limite, retirada 45,9 mm, fora 29,8 mm.
PASS FAILURES 0: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact.

## Residual
Ganho sutil: bico ainda le no perfil funda, boca preta da
bolsa ainda solta, fundo pequeno, placa lateral, bochecha
plana longa, 29,8 mm fora. Diferenca ref x jogo segue
reconhecivel. Sem S25; 0.1/0.0.5 abertos.
