# 0.0.5ga — boca sem fundo, testa afundada, olhos sem pálpebras (2026-12-21)

Sobre `6a02bd96` (0.0.5fz) autorizada por Lucas. Lucas nomeou: boca sem
fundo, testa afundada, olhos voando no rosto sem pálpebras. Plano ga
executado na fonte (bake), sem dose de tamanho. Integrado, sem prova no
S25, 0.1/0.0.5 abertos.

## Variantes lidas no Godot real
- A sonda fill OFF (`CEYE_FILL=0`): sem buraco/preto, quase igual à
  base — socket fecha sozinho, disco de fill era remendo desnecessário.
  Removido de vez.
- B A + pálpebras na fonte (`CEYE_LID=1`, cascas superior/inferior tom
  de pele sobre a amêndoa) + socket maior (`SX1.02/SY0.90`): olho
  semicerrado, menos flutuante; faixa da pálpebra pálida/retangular no
  zoom.
- C B + testa (`FOREHEAD_VOL=1`: plano frontal + crista da
  sobrancelha nos vértices) + fundo da boca (`MOUTH_DEPTH=1`: bolsa
  ~28 mm mais funda) + dentes recuados (`TEETH_Z=-0.014`, repouso sem
  dentes) + locks da franja (`SHRINK0.55 SEG0.034`): testa/boca/franja
  ganho sutil, pálpebra ainda faixa.
- D C com pálpebra cor sombra + fade na borda + mais amendoada:
  sombra de pálpebra lê, olho assentado no frontal/retirada. Final.

## Final nos defaults do bake
`CEYE_FILL0`, `CEYE_LID1 UP0.0075`, socket `1.02/0.90`,
`FOREHEAD_VOL1`, `MOUTH_DEPTH1`, `TEETH_Z-0.014`,
`MINT_FRINGE_SHRINK0.55 SEG0.034`. Rebake A0.22 reproduz o GLB por
md5 `2672b3ca`. Blender 4.0.2 headless importa sem erro (14 objetos,
`head.002` 25.810 verts).

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS FAILURES 0: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`. Outras poses
(base/ride/titjob/amazon) sem quebra nova.

## Residual honesto
Ganho sutil, rosto ainda feio — franja reta pesada, bochecha plana
longa, boca frontal fenda pequena (fundo existe, leitura frontal ainda
fraca), massa lateral/traseira placa, orelha pálida, língua rosa
menor, amazon distorcido/ele blob. Diferença ref×jogo reconhecível;
cadeia segue.
