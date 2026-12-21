# 0.0.5ha — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gz `b346ce92` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill/socket da fonte contra a
pele (superficie/bake); sobrancelha arco escuro alto = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/escuro + sobrancelha fina/clara/baixa: oval
  sutilmente menor, sem buraco/preto, olho livre.
- B franja onda/arco/particao/leque/ponta: blocos levemente menos
  retos, sem escalpo branco.
- C bochecha/boca: boca frontal sutilmente mais larga/legivel,
  olho livre.
- D locks/orelha: pontas separam mais, placa segue placa.
Final moderado A+B+C+D nos defaults do bake
(rebake A=0.22 reproduz o GLB por md5 `3df1e468`): fill
`RX=0.019 RY=0.021 cor 0.87/0.69/0.62`; sobrancelha
`SY=0.072 SX=0.48 cor 0.54/0.45/0.47 DY=0.002 DROP=0.0036`;
franja `WAVE=0.043 ARCH=0.053 SEG=0.067 SHRINK=0.16 PART=0.048
FAN=0.265 TIP=0.044`; bochecha `APPLE=0.038 HOLLOW=0.0245
SHADE=0.53`; boca `SX=1.17 REST=0.297 LINE/RIM=0.30`; locks
`stagger=0.205 out=0.0465 SIDE_WAVE=0.62 TONE=0.545`;
orelha `TINT=0.89`. Blender 4.0.2 headless importa sem erro
(14 objetos, head.002 26140 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — oval do fill
ainda le ao redor dos olhos, sobrancelha em arco escuro alto,
franja reta pesada em blocos, bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha ainda clara,
lingua rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao.
