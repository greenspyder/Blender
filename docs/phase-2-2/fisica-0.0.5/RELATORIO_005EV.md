# 0.0.5ev foco total rosto (Lucas: falta muito, estranho/feio independente da referencia)

Base de0aff28 autorizada. Variantes lidas no Godot real (blow funda/retirada):
- A olho CEYE SX1.75 SY1.05 Y1.642, franja DROP-0.005: olho maior/baixo, franja perto do olho.
- B SX1.90 SY1.15 Y1.638 DROP+0.010 A0.24: franja expoe banda de escalpo — rejeitada.
- C FLAT0.10/H0.038: crescente de escalpo no topo — rejeitada.
- D final bake: SX1.90 SY1.10 Y1.640 DROP-0.005, estreita A0.22, blush A0.12 — olho grande visivel semicerrado, sem escalpo, mandibula mais estreita.
- E boca runtime: pads largos/chatos (side 1.05/1.08 ring_r, pad_h menor), gap 0.28/0.36 — menos bolinha rosa.

Defaults do bake atualizados; rebake A0.22 reproduz GLB por md5 b6542de2.
Medidas: blow funda 150,9mm no_limite lateral 0,0 dobra 10,4; retirada 45,0-45,9; ride 92,6/9,0 t25 114,9/7,0; amazon 68,2/99,4.
Testes minimos PASS: contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract, blow_opening_contact.
Residual: franja domo capacete, bochecha plana longa, boca ainda procedural (fenda/bolsa fonte limpa e a rota), lingua rosa, opening badge/mancha coxa, amazon ele blob/garra. Sem prova S25, 0.1 aberto.
