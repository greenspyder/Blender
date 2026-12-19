# 0.0.5ew — foco total rosto, melhorar independente da referência

Base `e57a0591` autorizada por Lucas ("falta muito... foco total em melhorar, ta feio, independente da ref").

Defeitos nomeados na folha base: franja domo capacete, halo pálido em volta do olho,
blush mancha rosa vertical na bochecha, boca/língua em bolinhas rosa na retirada,
bochecha plana longa.

Variantes lidas no Godot real (blow funda/retirada/base, mesma câmera):
- A fill olho RX0.046/RY0.050 (era 0.054/0.060) + blush A0.07 POW1.6 (era A0.12):
  mancha do blush some, halo menor, preto sob o olho não volta. **Mantida.**
- B estreita A0.26 sobre A: quase igual. Rejeitada (sem ganho claro).
- C franja FRINGE_H0.036/LAYER_HM4.2: banda inferior da franja mais pesada. Rejeitada.
- D boca runtime sobre A: pads palidos (0.92/0.68/0.62), mais chatos/largos
  (pad_h 0.0042+0.0016, side 1.18/1.20 ring_r, axial menor), língua menor/chata
  e mais alta sob a haste — bolinhas rosa e bola da língua menores na retirada. **Mantida.**

Defaults do bake atualizados; rebake A0.22 reproduz o GLB por md5 `ec5a04d6`.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada 45,9 mm;
ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,6/62,3.
Testes mínimos PASS FAILURES 0: contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.

Residual honesto: rosto ainda falta muito — franja domo capacete, halo pálido residual,
bochecha plana longa, boca ainda procedural (fenda/bolsa na pele limpa é a rota
definitiva), língua rosa. Sem prova no S25, 0.1/0.0.5 abertos.
