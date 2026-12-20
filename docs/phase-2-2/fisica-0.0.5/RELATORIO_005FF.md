# 0.0.5ff — foco rosto: franja/mecha/bochecha/boca (sobre 77aad6f0 autorizada)

Folha/zoom/variantes: ~/workspace/scratch/fisica005ff-2026-12-20/
(folha_005ff.jpg base×final, zoom_005ff.jpg, cmp_varA–E.jpg).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Foco total melhorar o rosto
independente da ref; Lucas autorizou seguir pra sempre e nomeou 77aad6f0.
Skills rose_visual_validation e rose_external_agent_rounds relidas
(externo não usado, cadeia local custo zero).

## Defeitos nomeados na base
Franja domo/cortina nervurada com degrau no topo, mecha lateral em placa
separada, orelha pálida exposta, bochecha longa e plana, boca/língua rosa
procedural com fragmentos rosa no selo.

## Variantes lidas no Godot real
- A mecha mais larga/perto/atrás (CX0.100 CZ0.052 LEN0.150 HALFW0.034
  TAPER0.62) — placa maior, orelha segue exposta: rejeitada, cuidado feio.
- B franja suave (STRAND_AMP0.35 BASE0.48 FRINGE_Z0.0005 CLUMP_Z0.0003
  NOTCH0.0015 TIP0.0012 BAND0.08 RING1/2 0.08/0.06) — nervuras da cortina
  claramente menores na funda/retirada, olho livre, sem escalpo. Mantida
  nos defaults do bake; rebake A0.22 reproduz GLB md5 edd4d72f.
- C B + bochecha baixa/frente + queixo curto (VOL0.030 XM0.35 Y1.570
  SY0.050 CHIN0.24 BLUSH0.11) — quase igual, bochecha segue plana: rejeitada.
- D B + mecha split (HALFW0.040 LEN0.145 TAPER0.68 CX0.104 CZ0.060) —
  duas placas verticais, pior que a única: rejeitada.
- E B + boca runtime pálida/fina (anel/pads/língua) — quase igual, fragmento
  rosa do selo persiste: revertida; boca cheia segue fenda/bolsa na fonte.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°; retirada 45,9 mm.
Ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,5/62,3.
PASS FAILURES 0: contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
0 SCRIPT ERROR no render final.

## Residual honesto
Rosto ainda falta muito — franja ainda domo com degrau no topo (fronteira
franja×layer, casca de cabelo única contínua é a rota), mecha ainda placa
única separada, orelha pálida exposta, bochecha plana longa, boca ainda
procedural (fenda/bolsa na pele limpa é a rota definitiva), língua rosa na
retirada. Diferença ref×jogo ainda reconhecível. Cadeia segue foco rosto,
agente atrás de agente.
