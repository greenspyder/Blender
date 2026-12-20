# 0.0.5fm — rosto: cabelo placa, bochecha, boca, amazon

Base `1925023c` autorizada por Lucas. Foco total no rosto, melhorar
independente da referência. Skills `rose_visual_validation` e
`rose_external_agent_rounds` relidas (externo não usado, cadeia local
custo zero).

Defeitos nomeados na base: massa lateral do Mint em placa profunda
no perfil, bochecha plana longa, boca frontal pequena, língua rosa
na retirada, amazon rosto distorcido e ele blob.

Variantes lidas no Godot real (folha funda/retirada/frontal, mesma
câmera; zoom e outras poses conferidos):

- A Mint raso forte (`SZ0.64 BACK_FLAT0.62 CLUMP0.06`) — franja
  recuou, testa/escalpo expostos: **rejeitada, cuidado com o feio**.
- B bochecha forte (`VOL0.038 XM0.25 Y1.588 JAW_TAPER0.13`) —
  apertou o olho até fenda: **rejeitada**.
- C boca maior com canto baixo (`SX0.76 REST_SY0.42 CORNER_DN0.0035`)
  — frontal virou carranca: **rejeitada**.
- D Mint raso moderado sem compensação (`SZ0.68`) + boca — testa
  exposta de novo: **rejeitada**.
- E Mint raso compensado pra frente (`SZ0.68 Z0.046 BACK_FLAT0.56
  CLUMP0.05`) + boca `SX0.75 REST_SY0.40` + língua `TONGUE_S0.62` —
  franja restaura, placa lateral menos profunda no perfil.
- F E + bochecha/blush seguros (`CHEEK_VOL0.034 XM0.35 BLUSH_A0.17`)
  — bochecha mais cheia/viva, olho livre. **Mantida.**

Final nos defaults do bake: `MINT_SZ0.68 MINT_Z0.046
MINT_BACK_FLAT0.56 MINT_CLUMP0.05 MOUTH_SX0.75 MOUTH_REST_SY0.40
TONGUE_S0.62 CHEEK_VOL0.034 CHEEK_XM0.35 BLUSH_A0.17`.
Rebake A0.22 reproduz o GLB por md5 `68ec4564`.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6–92,7/9,0–9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact` (FAILURES 0 onde o
teste imprime). Outras poses (base/ride/titjob/amazon) sem quebra
nova.

Residual honesto: rosto ainda falta muito — massa lateral/traseira
ainda placa (menos profunda), mechas fitas curtas, bochecha plana
longa, boca frontal ainda pequena, língua rosa menor na retirada,
amazon rosto distorcido e ele blob. Diferença ref×jogo ainda
reconhecível — cadeia segue, agente atrás de agente.
