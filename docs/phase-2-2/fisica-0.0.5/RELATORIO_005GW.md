# 0.0.5gw — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gv `a3f1a2ff` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill da fonte contra a pele
(superficie/bake); sobrancelha arco escuro alto = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A sobrancelha fina/clara/baixa + fill menor/pele: cunha e oval
  sutilmente menores no zoom.
- B franja onda/arco/particao/leque: blocos levemente menos retos.
- C bochecha/boca: boca frontal sutilmente mais larga/legivel.
- D locks/orelha: pontas separam, placa segue placa.
Final moderado A+B+C+D nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `45400a7b`): sobrancelha `SY=0.09 SX=0.54
cor 0.48/0.39/0.42 DY=0.0035 DROP=0.0035`; fill `RX=0.026
RY=0.029 cor 0.915/0.75/0.69`; franja `WAVE=0.028 ARCH=0.038
SEG=0.053 SHRINK=0.25 PART=0.032 FAN=0.18 TIP=0.033`; bochecha
`APPLE=0.025 HOLLOW=0.016 SHADE=0.40`; boca `SX=1.05 REST=0.26
LINE/RIM=0.32`; locks `stagger0.185 out0.041 SIDE_WAVE=0.555
TONE=0.59`; orelha `TINT=0.84 EAR_COVER=0.64`. Blender 4.0.2
headless importa sem erro (14 objetos, head.002 26140 verts),
export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no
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
