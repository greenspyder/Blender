# 0.0.5gy — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gx `983633d7` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill da fonte contra a pele
(superficie/bake); sobrancelha arco escuro alto = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/pele + sobrancelha fina/clara/baixa: oval e cunha
  sutilmente menores no zoom, sem buraco/preto.
- B franja onda/arco/particao/leque/ponta: blocos levemente menos
  retos, sem escalpo branco.
- C bochecha/boca: boca frontal sutilmente mais larga/legivel,
  olho livre.
- D locks/orelha: pontas separam mais, placa segue placa.
Final moderado A+B+C+D nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `8f8cdbd5`): fill `RX=0.023 RY=0.026
cor 0.913/0.747/0.687`; sobrancelha `SY=0.075 SX=0.495
cor 0.532/0.442/0.465 DY=0.0023 DROP=0.0038`; franja `WAVE=0.032
ARCH=0.043 SEG=0.056 SHRINK=0.215 PART=0.037 FAN=0.21
TIP=0.036`; bochecha `APPLE=0.030 HOLLOW=0.019 SHADE=0.45`;
boca `SX=1.10 REST=0.275 LINE/RIM=0.285`; locks `stagger0.20
out0.045 SIDE_WAVE=0.60 TONE=0.555`; orelha `TINT=0.88
COVER=0.69`. Blender 4.0.2 headless importa sem erro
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
