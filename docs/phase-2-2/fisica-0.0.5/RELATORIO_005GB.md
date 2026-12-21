# 0.0.5gb — franja pesada / bochecha / boca frontal / massa placa / orelha / língua

Base: `c3190d52` (0.0.5ga) autorizada por Lucas. Cadeia local custo zero, externo não usado.
Skills `rose_visual_validation` e `rose_external_agent_rounds` relidas.

## Variantes lidas no Godot real (funda | retirada | frontal, mesma câmera)
- A franja `MINT_Y1.803 SY0.64 FRINGE_SEG0.040 FRINGE_SHRINK0.45`: franja sobe/encurta, testa lê mais, sem escalpo branco; orelha pálida segue.
- B bochecha/boca `CHEEK_VOL0.046 Y1.560 XM0.28`, boca `SX0.82 REST0.20 UP1.22 LIP_SY1.95`: boca frontal um pouco mais larga/legível, bochecha cheia sutil, olho livre.
- C locks/língua `MINT_LOCKS0.82 stagger0.105 out0.022 SIDE_WAVE0.34`, `TONGUE_S0.48` cor 0.62/0.46/0.46: pontas separam mais, placa segue placa, língua pontinho menor na retirada.

## Final (defaults do bake, rebake A0.22 reproduz GLB md5 `c6450472`)
Combinado moderado A+B+C: `MINT_Y1.801 SY0.65 FRINGE_SEG0.038 FRINGE_SHRINK0.48`;
`CHEEK_VOL0.045 Y1.562 XM0.30`; boca `SX0.80 REST0.19 UP1.20 LIP_SY1.90`;
locks `0.80`/stagger `0.10`/out `0.021` `SIDE_WAVE0.33`; `TONGUE_S0.50` cor 0.64/0.45/0.45.
Blender 4.0.2 headless importa sem erro (14 objetos, `head.002` 25.810 verts), export de conferência OK.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada 45,9 mm;
ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25 67,6/62,3.
PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`, `blow_opening_contact`.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

## Residual honesto
Ganho sutil, rosto ainda feio: franja reta pesada (mais segmentada, mas pesada),
bochecha plana longa, boca frontal fenda pequena, massa lateral/traseira placa,
orelha pálida na retirada/ride, língua rosa menor, amazon rosto distorcido e ele blob.
Diferença ref×jogo ainda reconhecível — cadeia segue. Integrado, sem prova no S25, 0.1/0.0.5 abertos.
