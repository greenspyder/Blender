# 0.0.5gf — faixa do escalpo, bochecha/boca, placa/orelha

Base `36d8164a` (0.0.5ge), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Externo nao usado.

## Variantes lidas no Godot real (folha base/final + zoom)

- A escalpo pintado sobe (`SCALP_Y0=1.662 YW=0.035`) + Mint mais
  claro (`0.175/0.135/0.215`): faixa escura sobre os olhos recua,
  testa le mais nas falhas da franja, sem escalpo branco.
- B estrutura/bochecha/boca (`FACE_STRUCT=1.45 CHEEK_VOL=0.055
  Y=1.560`, boca `SX=0.88 REST=0.23 LIP_SY=2.0`, labio
  `0.88/0.46`): boca frontal sutilmente mais larga/legivel,
  bochecha cheia sutil, olho livre.
- C orelha/placa (`EAR_TINT=0.60`, locks
  `0.92/stagger0.135/out0.029 SIDE_WAVE=0.42`, fio
  `VC_AMP=0.72 VC_K=190`): pontas separam mais, orelha sombria
  sutil, massa lateral segue placa.

## Final nos defaults do bake

`SCALP_Y0=1.656 YW=0.040`, Mint `0.165/0.125/0.20`,
`FACE_STRUCT=1.3`, bochecha `VOL=0.053 Y=1.558`, boca
`SX=0.86 REST=0.22 LIP_SY=1.95`, labio `0.87/0.47`,
`EAR_TINT=0.50`, locks `0.90/stagger0.128/out0.027
SIDE_WAVE=0.40`, fio `VC_AMP=0.66 VC_K=175`. Rebake A0.22
reproduz o GLB por md5 `491ac0cd`. Blender 4.0.2 headless
importa sem erro (14 objetos, `head.002` 25.810 verts),
export de conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon)
lidas sem quebra nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada com faixa de
sombra, bochecha plana longa, boca frontal fenda pequena,
massa lateral/traseira placa, orelha palida na retirada/ride,
lingua rosa menor, amazon rosto distorcido e ele blob.
Diferenca ref x jogo ainda reconhecivel.
