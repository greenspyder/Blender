# 0.0.5gh — franja sombra, bochecha/boca, massa placa/orelha

Base `10c32561` (0.0.5gg), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Externo nao
usado; prompt Gemini Helium preparado e mostrado antes,
nao enviado sem ordem.

Classificacao: faixa de sombra = pintura de escalpo no bake
(superficie/fonte); bochecha/boca = vertices da fonte; massa
lateral placa = locks do cabelo assado; orelha palida = tint
de superficie. Contato/selo segue fisica runtime, nao forma.

## Diagnostico provado (medido no GLB)

- Faixa de sombra: pintura de escalpo so por altura
  escurecia a testa frontal (z~0,15; cor media 0,71, minimo
  = cor do escalpo) abaixo da franja. Dose de altura (gg A)
  nao movia porque o vazamento e frontal, nao de altura.
- Orelha: tint com gate z<0,055 pegava metade; orelha vai
  ate z=0,111, cor media 0,935 (palida).

## Variantes lidas no Godot real (folha base/final + zoom)

- A gate frontal cheio (`SCALP_FRONT=1`) + orelha
  (`EAR_Z=0.12`): faixa some mas expoe escalpo palido nas
  falhas da franja — feio, rejeitada como final. Orelha
  escurece.
- B gate 0,55 + bochecha/boca (`CHEEK_VOL=0.060`,
  `FACE_STRUCT=1.55`, boca `SX=0.90 REST=0.24`): escalpo
  palido ainda aparece nas falhas; boca sutilmente legivel.
- C gate so abaixo da linha da franja
  (`SCALP_FRONT=0.8 Z0=0.08 Z1=0.13 FRONT_Y=1.678`) +
  locks (`0.94/stagger0.14/out0.030 SIDE_WAVE=0.44
  VC_AMP=0.72`): faixa clareia sem expor escalpo, orelha
  escurece, pontas separam, placa segue placa.

## Final moderado A+B+C nos defaults do bake

`SCALP_FRONT=0.7 Z0=0.085 Z1=0.135 FRONT_Y=1.676`,
`EAR_Z=0.12 ZW=0.05 X0=0.085`, `CHEEK_VOL=0.058 Y=1.552`,
`FACE_STRUCT=1.50`, boca `SX=0.89 REST=0.235 LIP_SY=2.02`,
`JAW_TAPER=0.145`, locks `0.93/stagger0.138/out0.0295
SIDE_WAVE=0.43`, `MINT_VC_AMP=0.69`. Rebake A0.22 reproduz
o GLB por md5 `73cee428`. Blender 4.0.2 headless importa
sem erro (14 objetos, `head.002` 25.810 verts), export de
conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4;
retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/
amazon) lidas sem quebra nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada (faixa
mais clara, mas pesada), bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha menos
palida na retirada mas ainda clara, lingua rosa menor,
amazon rosto distorcido e ele blob. Diferenca ref x jogo
ainda reconhecivel — cadeia segue agente atras de agente,
sem pedir autorizacao (permissao permanente).
