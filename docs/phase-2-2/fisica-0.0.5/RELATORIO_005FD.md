# 0.0.5fd — foco rosto: mecha única/franja/bochecha (sobre 1bb3f682 autorizada)

Folha/zoom/variantes: ~/workspace/scratch/fisica005fd-2026-12-19/ (folha_005fd.jpg base×final, zoom_005fd.jpg).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Foco total melhorar o rosto independente da ref.
Skills rose_visual_validation e rose_external_agent_rounds relidas (externo não usado, cadeia local custo zero).

## Defeitos nomeados na base
Franja cortina nervurada, degrau no topo, mechas laterais em duas placas verticais,
halo pálido no canto externo do olho, bochecha plana longa, boca/língua rosa procedural.

## Variantes lidas no Godot real
- A STRAND_AMP0.55/BASE0.30/CLUMP_Z0.0005/NOTCH0.0025 — franja quase igual, moderado no final.
- B LOCK_SPLIT0 HALFW0.030 TAPER0.72 LEN0.145 CX0.108 — mecha única, menos placa, ganho claro. Mantida.
- C CHEEK_VOL0.027/Y1.590/SY0.046/CHIN0.23 — bochecha cheia mas aperta o olho: rejeitada, moderado.
- D olho SX1.72/SY1.02 fill RX0.037 — halo não moveu: rejeitada.
- Final E = B + A moderado (AMP0.70/BASE0.24/CLUMP_Z0.0008/NOTCH0.003) + CHEEK_VOL0.023 BLUSH_A0.14
  nos defaults do bake; rebake A0.22 reproduz GLB md5 028a49b9.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°; retirada 45,9 mm.
Ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,6/62,3.
PASS FAILURES 0: contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. 0 SCRIPT ERROR.

## Residual honesto
Rosto ainda falta muito — franja ainda domo/cortina com degrau no topo, halo pálido residual,
bochecha plana longa, boca ainda procedural (fenda/bolsa na pele limpa é a rota definitiva),
língua rosa na retirada, mecha ainda placa única. Diferença ref×jogo ainda reconhecível.
Cadeia segue foco rosto, agente atrás de agente.
