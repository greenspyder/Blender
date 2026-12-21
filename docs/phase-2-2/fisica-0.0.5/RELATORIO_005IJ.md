# 0.0.5ij — rim estrutural boca / massa labial no eixo

Base `bca77457`. Lucas: rosto quebrando com a penetracao,
labios invisiveis.

## Causa provada
Massa labial eram dois elipsoides (LipPadTop/Bottom)
centrados acima/abaixo do contato com meia-altura ~16 mm
sobrepostos a haste (raio ~25 mm): so a ponta aparecia,
inferior lia ponta rosa solta sob o queixo na retirada.
Loops da boca fonte abriam ~30 mm contra haste Ø51 mm.

## Variantes (Godot real, folha + zoom)
- A abertura fonte OPEN0.85 DN0.60 UP0.92; B OPEN0.95
  DN0.70 SX0.90 SHAPE0.65: quase iguais (rim fonte atras
  da haste/bochecha).
- C/D rim toroidal no eixo sem offset camera: enterrado.
- E rim no eixo da haste, plano de contato, offset camera
  0.22, fora 10 mm, pads ocultos: ponta rosa solta some,
  selo limpo funda/retirada. F maior/fora: quase igual.
Final E + abertura fonte moderada OPEN0.78 DN0.55 UP0.92
nos defaults duraveis; rebake md5 c4179ca3 estavel.

## Ganho/residual
Ganho claro na retirada (sem ponta rosa solta), sutil no
perfil: bico ainda le, fundo pequeno, placa lateral,
bochecha plana longa, 29,8 mm fora. Rosto sem quebra nova,
frontal neutra.

## Medidas/testes
Funda 150,9 mm no_limite, lateral 0,0, dobra 25,0;
retirada 45,9 mm; diametro 51,4/49,0 mm. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract,
blow_opening_contact. Sem S25; 0.1/0.0.5 abertos.
