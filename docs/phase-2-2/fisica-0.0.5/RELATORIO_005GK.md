# 0.0.5gk — franja ondulada, sombra de bochecha, orelha achatada na fonte

Base: 0.0.5gi `13d58d81` (permissao permanente de Lucas, sem pedir
autorizacao; Gemini Helium pelo Cline parou por quota do free tier
sem commit, cadeia local seguiu). Integrado, sem prova no S25,
0.1/0.0.5 abertos.

Classificacao: franja reta pesada = borda dos locks do cabelo
assado (fonte); bochecha plana longa = vertices + superficie da
pele; boca frontal em careta = bolsa/limite da fonte; massa
lateral placa = locks sobrepostos; orelha palida saliente =
silhueta da pele (tint saturou gd/gh/gi). Contato/selo segue
fisica runtime, nao forma congelada.

Features novas no bake (nao so dose):
- `MINT_FRINGE_WAVE`: borda inferior da franja ondula por lock
  (fase pelo centro do componente).
- `CHEEK_SHADE`: sombra pintada no oco sob o zigomatico + linha
  da mandibula (COLOR_0 na malha).
- `EAR_FLAT`: orelha achatada p/ dentro nos vertices da pele;
  extensao x do head.002 no Blender 0,108 -> 0,101.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `WAVE=0.012 SEG=0.055 Y=1.812 SY=0.60`: franja sobe,
  testa le mais, mas expoe orelha palida no frontal.
- B bochecha/boca `CHEEK_SHADE=0.22 VOL=0.066 STRUCT=1.70`,
  boca `SX=0.95 REST=0.26 CORNER_DN=-0.003`: boca frontal menos
  careta, mais legivel; sombra de bochecha sutil.
- C orelha/locks `EAR_FLAT=0.55 TINT=0.80 LOCKS=0.98
  stagger=0.16 out=0.035 SIDE_WAVE=0.50`: pontas separam mais,
  placa segue placa, orelha segue clara no perfil.

Final moderado A+B+C nos defaults do bake (rebake A=0.22 reproduz
o GLB por md5 `3f9f3b91`): `MINT_Y=1.810 SY=0.605 SEG=0.052
WAVE=0.010`; `CHEEK_SHADE=0.18 VOL=0.064 STRUCT=1.65`; boca
`SX=0.93 REST=0.25 CORNER_DN=-0.002`; `EAR_FLAT=0.45 TINT=0.75`;
locks `0.97`/stagger `0.155`/out `0.033` `SIDE_WAVE=0.48`.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
25.810 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — franja reta
pesada (ondulada, mas pesada), bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha ainda clara
na retirada/ride, lingua rosa menor, amazon rosto distorcido e
ele blob. Diferenca ref x jogo ainda reconhecivel — cadeia segue
agente atras de agente, sem pedir autorizacao.
