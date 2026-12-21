# 0.0.5hb — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5ha `49beac3a` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill/socket da fonte contra a
pele (superficie/bake); sobrancelha triangulo escuro alto =
primitiva da fonte; franja blocos e massa lateral placa = locks
sobrepostos; bochecha plana = vertices/sombra; boca fenda = rim da
fonte; orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/escuro + sobrancelha fina/clara/baixa: quase igual.
- B franja onda/arco/particao/leque/ponta: quase igual.
- C bochecha/boca: quase igual.
- D locks/orelha: quase igual, placa segue placa.
- E combinada forte: franja le mais ondulada/segmentada e boca
  frontal mais larga no zoom, sem escalpo branco nem buraco/preto.
Final moderado A+B+C+D+E nos defaults do bake
(rebake A=0.22 reproduz o GLB por md5 `97f0e682`): fill
`RX=0.017 RY=0.019 cor 0.84/0.66/0.59`; sobrancelha
`SY=0.052 SX=0.39 cor 0.66/0.55/0.57 DY=-0.002 DROP=0.0025
TAPER=0.88`; franja `WAVE=0.056 ARCH=0.066 SEG=0.084 SHRINK=0.10
PART=0.063 FAN=0.335 TIP=0.056 SKEW=0.020 ZSTAG=0.027`; bochecha
`APPLE=0.047 HOLLOW=0.030 SHADE=0.46`; boca `SX=1.26 REST=0.32
LINE/RIM=0.24`; locks `stagger=0.245 out=0.055 SIDE_WAVE=0.71
TONE=0.48`; orelha `TINT=0.96 COVER=0.77`. Blender 4.0.2 headless
importa sem erro (14 objetos, head.002 26140 verts), export de
conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,5/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — oval do fill
ainda le ao redor dos olhos, sobrancelha em triangulo escuro alto,
franja reta pesada em blocos, bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha ainda clara,
lingua rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao.
