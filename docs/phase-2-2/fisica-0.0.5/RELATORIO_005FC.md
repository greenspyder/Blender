# 0.0.5fc — foco rosto: domo/faixa/halo/bochecha/mecha (sobre 24dbb79e autorizada)

Folha/zoom/variantes: ~/workspace/scratch/fisica005fc-2026-12-19/ (folha_005fc.jpg base×final, zoom_005fc.jpg).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Foco total melhorar o rosto independente da ref.

## Defeitos nomeados na base
Faixa horizontal escura no domo, degrau no topo, mecha lateral em placa cobrindo orelha,
halo pálido no canto externo do olho, bochecha plana longa, boca/língua rosa procedural.

## Variantes lidas no Godot real
- A fill olho DX-0.006/RX0.038 — halo um pouco menor; moderado no final.
- B CHEEK_VOL0.020 + BLUSH_A0.13 — bochecha mais redonda/viva sem mancha. Mantida.
- C RING1/2 fracos + BAND0.08 + STRAND0.85 + NOTCH0.002 — faixa do domo não moveu: rejeitada (faixa não é ring/band).
- Sonda LAYER=0 — sem a folha layer atrás aparece o crânio pintado cinza e a franja vira banda: faixa horizontal é a fronteira folha-franja × layer.
- D LOCK_LEN0.150/TAPER0.65/CX0.110 — mecha curta, menos placa, orelha aparece. Mantida.
- E LAYER_COL0.62 + LAYER_Z0.002 — layer escurece/aproxima, domo unifica, faixa suaviza. Mantida.
- Final F = B+D+E+A moderado (DX-0.004/RX0.040) nos defaults do bake; rebake A0.22 reproduz GLB md5 ddc03caa.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°; retirada 45,9 mm.
Ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,6/62,3.
PASS: contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract, blow_opening_contact. 0 SCRIPT ERROR.

## Residual honesto
Rosto ainda falta muito — franja ainda domo com faixa suavizada e degrau no topo, halo pálido residual,
bochecha plana longa, boca ainda procedural (fenda/bolsa na pele limpa é a rota definitiva), língua rosa na retirada.
Diferença ref×jogo ainda reconhecível. Cadeia segue foco rosto, agente atrás de agente.
