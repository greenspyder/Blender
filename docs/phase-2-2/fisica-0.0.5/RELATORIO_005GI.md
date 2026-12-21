# 0.0.5gi — franja, bochecha/boca, massa placa/orelha

Base `6be6e3dd` (0.0.5gh), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Externo
Gemini Helium: prompt completo preparado e mostrado a
Lucas, envio pelo Cline aguardando a rota do pai/Lucas;
chave nova so em secret, chave exposta nao usada.

Classificacao: franja/massa placa = locks do cabelo
assado na fonte; bochecha/boca = vertices da fonte;
orelha palida = tint de superficie. Contato/selo segue
fisica runtime, nao forma congelada.

## Variantes lidas no Godot real (folha base/final + zoom)

- A franja (`MINT_Y=1.81 SY=0.60 SEG=0.052 SHRINK=0.36
  TIP=0.026`): franja sobe/encurta, testa le mais, sem
  escalpo branco.
- B bochecha/boca (`CHEEK_VOL=0.064 Y=1.546 XM=0.20`,
  `FACE_STRUCT=1.65`, boca `SX=0.93 REST=0.25 UP=1.27`,
  `LIP_SY=2.10`, `JAW_TAPER=0.155`): boca frontal
  sutilmente mais larga/legivel, bochecha cheia sutil,
  olho livre.
- C locks/orelha (`0.97/stagger0.150/out0.033
  SIDE_WAVE=0.47 VC_AMP=0.66`, `EAR_TINT=0.75`): pontas
  separam mais, massa lateral segue placa, orelha menos
  palida mas ainda clara.

## Final moderado A+B+C nos defaults do bake

`MINT_Y=1.808 SY=0.615 FRINGE_SEG=0.048 SHRINK=0.39
TIP=0.023`; `CHEEK_VOL=0.061 Y=1.549 XM=0.22`;
`FACE_STRUCT=1.58`; boca `SX=0.91 REST=0.242 UP=1.25
LIP_SY=2.06`; `JAW_TAPER=0.150`; locks
`0.95/stagger0.144/out0.031 SIDE_WAVE=0.45 VC_AMP=0.67`;
`EAR_TINT=0.68`. Rebake A0.22 reproduz o GLB por md5
`fb176eb1`. Blender 4.0.2 headless importa sem erro
(14 objetos, `head.002` 25.810 verts), export de
conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0
no limite; amazon 68,2/99,4, t25 67,6/62,3. PASS
FAILURES 0: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`.
Outras poses (base/ride/titjob/amazon) lidas sem quebra
nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada,
bochecha plana longa, boca frontal fenda pequena, massa
lateral/traseira placa, orelha ainda clara na
retirada/ride, lingua rosa menor, amazon rosto
distorcido e ele blob. Diferenca ref x jogo ainda
reconhecivel — cadeia segue agente atras de agente, sem
pedir autorizacao (permissao permanente).
