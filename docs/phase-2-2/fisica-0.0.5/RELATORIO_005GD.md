# 0.0.5gd — franja ponta em V, orelha, bochecha/boca, massa placa

Base `0d58ea3f` (0.0.5gc), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

## Variantes lidas no Godot real (folha base/final + zoom)

- A `MINT_FRINGE_TIP=0.020` (novo na fonte: borda inferior da
  franja sobe p/ as laterais de cada lock, centro aponta em V):
  pontas da franja apontam no frontal, menos dente retangular.
- B A + `EAR_TINT=0.30` (novo: sombra COLOR_0 na pele da orelha)
  + bochecha `VOL0.049 Y1.556 XM0.26` + boca `SX0.82 REST0.20
  UP1.22`: orelha quase igual (tint fraco na leitura), boca
  frontal sutilmente mais legivel, bochecha cheia sutil.
- C A + `EAR_TINT=0.30` + locks `0.86/stagger0.115/out0.024
  SIDE_WAVE0.37`: pontas separam mais, massa lateral segue placa.

## Final nos defaults do bake

`MINT_FRINGE_TIP0.016`, `EAR_TINT0.24`, bochecha `VOL0.048
Y1.557 XM0.27`, boca `SX0.81 REST0.195 UP1.21`, locks
`0.845/stagger0.112/out0.0235 SIDE_WAVE0.36`. Rebake A0.22
reproduz o GLB por md5 `72e2f4a8`. Blender 4.0.2 headless
importa sem erro (14 objetos, `head.002` 25.810 verts), export
de conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4;
retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,5/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon)
lidas sem quebra nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada (pontas em V,
mas pesada), bochecha plana longa, boca frontal fenda pequena,
massa lateral/traseira placa, orelha palida na retirada/ride
(tint nao resolveu a leitura), lingua rosa menor, amazon rosto
distorcido e ele blob. Diferenca ref x jogo ainda reconhecivel.
