# 0.0.5ge — franja ponta V, bochecha/boca, massa placa, orelha

Base `d49083af` (0.0.5gd), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Externo nao usado.

## Variantes lidas no Godot real (folha base/final + zoom)

- A franja `MINT_FRINGE_TIP0.024 SEG0.048 SHRINK0.38 Y1.807
  SY0.62`: pontas em V mais apontadas no frontal, sem escalpo
  branco; franja segue reta/pesada.
- B bochecha `VOL0.052 Y1.552 XM0.22` + boca `SX0.84 REST0.21
  UP1.24` + `EAR_TINT0.45`: boca frontal sutilmente mais larga,
  bochecha cheia sutil, orelha segue palida na leitura.
- C locks `0.90/stagger0.125/out0.027 SIDE_WAVE0.40`: pontas
  separam mais, massa lateral segue placa.

## Final nos defaults do bake

`MINT_FRINGE_TIP0.020 SEG0.045 SHRINK0.42 Y1.805 SY0.63`,
bochecha `VOL0.050 Y1.555 XM0.25`, boca `SX0.83 REST0.20
UP1.23`, `EAR_TINT0.35`, locks `0.87/stagger0.118/out0.025
SIDE_WAVE0.38`. Rebake A0.22 reproduz o GLB por md5
`60582c98`. Blender 4.0.2 headless importa sem erro (14
objetos, `head.002` 25.810 verts), export de conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4;
retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon)
lidas sem quebra nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada (pontas em
V, mas pesada), bochecha plana longa, boca frontal fenda
pequena, massa lateral/traseira placa, orelha palida na
retirada/ride, lingua rosa menor, amazon rosto distorcido e
ele blob. Diferenca ref x jogo ainda reconhecivel.
