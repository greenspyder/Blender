# 0.0.5fy — branco atrás dos olhos / franja / bochecha / boca / placa

Base: `a82fb6c7` (0.0.5fx) autorizada por Lucas. Integrado, sem prova no S25, 0.1/0.0.5 abertos.

## Diagnóstico (branco atrás dos olhos)

O disco de fill atrás do olho (`rosto.olho.claude.fill`) era um círculo
RX=RY=31,5 mm em tom pálido (0,94/0,76/0,67), maior que a amêndoa do
olho em todas as direções — lia como oval branco/pálido atrás de cada
olho no frontal. Esclera 0,90/0,71/0,66 e parede de socket com material
branco (1,1,1) somavam o halo.

## Variantes lidas no Godot real (funda/retirada/frontal, mesma câmera)

- A fill 0,024/0,016 cor 0,82/0,62/0,56 + esclera 0,84/0,64/0,60 +
  socket tint 0,88/0,70/0,64 — halo encolhe e escurece, sombra de
  socket lê no frontal. Ganho claro no zoom.
- B A + franja `MINT_Y1.796 SY0.67 SEG0.026` + bochecha
  `VOL0.043 Y1.566 XM0.32` + boca `REST0.19 SX0.78 UP1.18` — franja
  sobe sem escalpo branco, boca fenda com menos dentes.
- C fill forte 0,022/0,014 cor 0,78/0,58/0,52 + locks
  0,76/0,09/0,019 `SIDE_WAVE0.30` — similar a A, moderado no final.

## Final nos defaults do bake

`CEYE_FILL_RX0.024 RY0.016`, fill cor 0,82/0,62/0,56, esclera
0,84/0,64/0,60, socket tint 0,88/0,70/0,64, `MINT_Y1.794 SY0.68
FRINGE_SEG0.024`, bochecha `VOL0.042 Y1.568 XM0.34`, boca
`REST0.20 SX0.79 UP1.20`, locks 0,74/stagger 0,085/out 0,018
`SIDE_WAVE0.28`. Rebake A=0,22 reproduz o GLB por md5 `774478ee`.
Blender 4.0.2 headless importa sem erro (14 objetos, `head.002`
25.568 verts), export de conferência OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon) lidas
sem quebra nova. Render final 0 `SCRIPT ERROR`.

## Residual honesto

Rosto ainda feio — olhos ainda estranhos sob franja reta pesada,
bochecha plana longa, boca frontal fenda pequena com dentes, massa
lateral/traseira placa, língua rosa menor na retirada, amazon rosto
distorcido e ele blob. Diferença ref×jogo ainda reconhecível.
