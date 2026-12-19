# 0.0.5fa — foco rosto: domo, faixa do layer, halo, boca

Base `c10e389c` autorizada por Lucas. Foco total em melhorar o rosto.

## Variantes lidas no Godot real (folha base×variante, mesma câmera)
- A `LAYER_HM=2.62 FRINGE_FLAT=0.105`: domo mais baixo, mas a faixa do
  layer marcou mais — rejeitada.
- B fill do olho menor/escuro (`RX0.038/RY0.042`, cor 0.90/0.70/0.60):
  cunha bege sob o olho mais visível — rejeitada (halo não é dose de fill).
- C A+B+`SCALP_Y0=1.680`: faixa marcada + cunha — rejeitada.
- D `BAND=0.22 STRAND_AMP=1.15`: faixa (angel ring) suaviza. Mantida.
- E D + `LAYER_HM=2.70 FRINGE_FLAT=0.095`: domo mais baixo/chato sem
  crescente pálido (crânio pintado da 0.0.5ez segura). Mantida.
- Final E + boca runtime: pads mais chatos (`pad_h 0.0036+0.0012`),
  mais largos (side 1.28/1.30 ring_r), gap menor (0.24/0.32), cor mais
  pálida (0.94/0.72/0.66) — bolinhas rosa menores na retirada.

Defaults do bake atualizados; rebake A0.22 reproduz GLB md5 `d244098f`.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact.

## Residual honesto
Rosto ainda falta muito: franja ainda domo (mais baixo), faixa do layer
suavizada mas presente, halo pálido residual, boca ainda procedural
(fenda/bolsa na pele limpa é a rota definitiva), língua rosa na
retirada, mecha lateral em placa. Sem prova no S25; 0.1/0.0.5 abertos.
