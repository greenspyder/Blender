# 0.0.5gx — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gw `d3fcc963` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill da fonte contra a pele
(superficie/bake); sobrancelha arco escuro alto = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/pele + sobrancelha fina/clara/baixa: cunha e oval
  sutilmente menores no zoom, sem buraco/preto.
- B franja onda/arco/particao/leque/ponta: blocos levemente menos
  retos, sem escalpo branco.
- C bochecha/boca: boca frontal sutilmente mais larga/legivel,
  olho livre.
- D locks/orelha: pontas separam mais, placa segue placa.
Final moderado A+B+C+D nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `abdbc131`): fill `RX=0.024 RY=0.027
cor 0.907/0.74/0.68`; sobrancelha `SY=0.08 SX=0.51
cor 0.515/0.425/0.45 DY=0.0028 DROP=0.0042`; franja `WAVE=0.031
ARCH=0.041 SEG=0.055 SHRINK=0.225 PART=0.035 FAN=0.20
TIP=0.035`; bochecha `APPLE=0.028 HOLLOW=0.018 SHADE=0.43`;
boca `SX=1.08 REST=0.27 LINE/RIM=0.30`; locks `stagger0.195
out0.043 SIDE_WAVE=0.58 TONE=0.565`; orelha `TINT=0.86
COVER=0.67`. Blender 4.0.2 headless importa sem erro
(14 objetos, head.002 26140 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,5/62,3. PASS FAILURES 0:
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
