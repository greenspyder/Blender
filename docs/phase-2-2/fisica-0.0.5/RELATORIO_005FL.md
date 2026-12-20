# 0.0.5fl — rosto: placa lateral, fio, bochecha, boca, amazon

Base `06522042` autorizada por Lucas. Foco total no rosto, melhorar
independente da referência. Skills `rose_visual_validation` e
`rose_external_agent_rounds` relidas (externo não usado, cadeia local
custo zero).

Defeitos nomeados na base: massa lateral do Mint em placa reta até o
peito, cor chapada sem fio, bochecha plana longa, boca frontal pequena,
língua rosa na retirada, amazon rosto distorcido e ele blob.

Variantes lidas no Godot real (folha funda/retirada/frontal, mesma
câmera; zoom e outras poses conferidos):

- A borda lateral ondulada `MINT_SIDE_WAVE0.16` + mecha curva
  `LOCK_CURVE0.02/LOCK_IN0.10` — silhueta lateral recortada, sutil.
- B `COLOR_0` bandas de fio `MINT_VC=1` — cor chapada vira fio
  vertical legível na franja e na placa lateral, pontas mais claras.
- C A forte (`SIDE_WAVE0.22`, `VC_AMP0.6`) + boca aberta mais larga
  `MOUTH_OPEN_SX0.30` — fio e recorte claros no zoom.
- D C + boca frontal `SX0.74 REST_SY0.40` + queixo `CHIN_SHORT0.24`
  — boca maior sem carranca/sorriso.

Final moderado nos defaults do bake: `MINT_SIDE_WAVE0.20
LOCK_CURVE0.025 LOCK_IN0.12 MINT_VC=1 VC_AMP0.55
MOUTH_OPEN_SX0.28 MOUTH_SX0.73 MOUTH_REST_SY0.39 CHIN_SHORT0.22`.
Rebake A0.22 reproduz o GLB por md5 `4e9dbf03`.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
68,2/99,4, t25 67,6/62,3. PASS FAILURES 0: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`. Outras poses
(base/ride/titjob/amazon) sem quebra nova; fio lê também nelas.

Residual honesto: rosto ainda falta muito — massa lateral/traseira
ainda placa (agora com fio e borda recortada), mechas ainda fitas
curtas, bochecha plana longa, boca frontal ainda pequena, língua
rosa na retirada, amazon rosto distorcido e ele blob. Diferença
ref×jogo ainda reconhecível — cadeia segue, agente atrás de agente.
