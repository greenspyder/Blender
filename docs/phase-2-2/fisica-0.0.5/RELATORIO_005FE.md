# 0.0.5fe — foco rosto: halo do olho/franja/bochecha (sobre b9d3174a autorizada)

Folha/zoom/variantes/sondas: ~/workspace/scratch/fisica005fe-2026-12-20/
(folha_005fe.jpg base×final, zoom_005fe.jpg, sonda_halo.jpg).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Foco total melhorar o rosto
independente da ref (ordem Lucas 2026-12-19 15:00 BRT).
Skills rose_visual_validation e rose_external_agent_rounds relidas
(externo não usado, cadeia local custo zero).

## Defeitos nomeados na base
Franja cortina nervurada com degrau no topo, halo/mancha branca lateral ao
olho, bochecha longa e plana, boca/língua rosa procedural, mecha placa única.

## Sonda do halo (dono provado)
Halo persiste sem fill (CEYE_FILL=0) e sem blush (BLUSH_A=0): não é fill,
socket nem blush — é a esclera lateral da primitiva do olho (SX1.90 larga,
íris RX0.0105 pequena, esclera 0.96/0.82/0.80 clara). Correção no dono:
íris maior + esclera em tom de pele rosado.

## Variantes lidas no Godot real
- A íris RX0.0145/RY0.0125 — halo menor, olho castanho preenche. Mantida.
- B FRINGE_H0.072 (folha franja sobre layer) — barbatana de tubarão: rejeitada.
- C LAYER_HM1.7 (layer recolhido) — escalpo cinza serrilhado exposto: rejeitada.
  Fronteira franja×layer segue rota fonte (casca de cabelo única contínua).
- D bochecha baixa CHEEK_Y1.572/SY0.044/VOL0.027/XM0.7 + mecha curta — sutil.
- Final E = A + esclera 0.90/0.71/0.66 (CEYE_SCLERA_* parametrizado) +
  bochecha baixa/lateral moderada (Y1.578 SY0.042 VOL0.026 XM0.65, olho livre) +
  mecha LEN0.134 TAPER0.78 HALFW0.028 nos defaults do bake; rebake A0.22
  reproduz GLB md5 77bfa504. Halo branco lateral some no zoom, sem apagar olho.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°; retirada 45,9 mm.
Ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,5/62,3.
PASS: contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. 0 SCRIPT ERROR.

## Residual honesto
Rosto ainda falta muito — franja domo/cortina com degrau no topo (fronteira
franja×layer, casca única é a rota), bochecha plana longa, boca ainda
procedural (fenda/bolsa na pele limpa é a rota definitiva), língua rosa na
retirada, mecha ainda placa única, orelha pálida exposta.
Diferença ref×jogo ainda reconhecível. Cadeia segue foco rosto.
