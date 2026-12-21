# 0.0.5gc — franja pesada / bochecha / massa placa / orelha / língua (2026-12-21)

Sobre `b0378733` autorizada. Cadeia local custo zero, externo não usado.
Permissão permanente de Lucas registrada: autorizar/inspecionar sem parar
pra pedir, cadeia agente atrás de agente.

## Variantes lidas no Godot real (funda/retirada/frontal, mesma câmera)
- A franja `MINT_Y1.805 SY0.63 SEG0.044 SHRINK0.42`: franja sobe/encurta,
  testa lê mais, sem escalpo branco; orelha pálida segue na retirada.
- B bochecha `VOL0.048 Y1.556 XM0.26 AX0.062`: bochecha cheia sutil,
  olho livre, sem apertar.
- C locks `0.86/stagger0.115/out0.024 SIDE_WAVE0.37` + língua
  `TONGUE_S0.44 R0.58`: pontas separam mais, placa segue placa,
  língua pontinho menor na retirada.

## Final (defaults do bake, moderado A+B+C)
`MINT_Y1.803 SY0.64 FRINGE_SEG0.041 FRINGE_SHRINK0.45`;
`CHEEK_VOL0.047 Y1.558 XM0.28 AX0.060`;
locks `0.83`/stagger `0.108`/out `0.023` `SIDE_WAVE0.35`;
`TONGUE_S0.47` cor R0.61. Rebake A0.22 reproduz o GLB por md5
`9239f905`. Blender 4.0.2 headless importa sem erro (14 objetos,
`head.002` 25.810 verts), export de conferência OK.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,1/99,4,
t25 67,6/62,3. PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon) lidas
sem quebra nova.

## Residual honesto
Ganho sutil, rosto ainda feio — franja reta pesada (segmentada, mas
pesada), bochecha plana longa, boca frontal fenda pequena, massa
lateral/traseira placa, orelha pálida na retirada/ride, língua rosa
menor, amazon rosto distorcido e ele blob. Integrado, sem prova no
S25, 0.1/0.0.5 abertos. Diferença ref×jogo ainda reconhecível.
