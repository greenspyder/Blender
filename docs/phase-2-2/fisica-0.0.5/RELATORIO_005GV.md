# 0.0.5gv — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gu `c6e14752` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill da fonte contra a pele
(superficie/bake); sobrancelha cunha escura alta = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A sonda fill OFF: sobrancelha virou bloco escuro maior (o fill
  cobria a base dela) — rejeitada, fill fica.
- B sobrancelha fina/clara/baixa: cunha menor no zoom.
- C franja onda/particao/arco: blocos levemente menos retos.
- D bochecha/boca: boca frontal sutilmente mais larga.
- E locks/orelha: pontas separam, placa segue.
Final moderado B+C+D+E nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `d2c9e81d`): sobrancelha `SY=0.11 SX=0.58
cor 0.44/0.35/0.39 DY=0.005 TAPER=0.75`; franja `WAVE=0.024
PART=0.028 ARCH=0.034 SEG=0.050 SHRINK=0.28`; bochecha
`APPLE=0.022 HOLLOW=0.014 SHADE=0.37`; boca `SX=1.02 REST=0.25
LINE/RIM=0.34`; locks `stagger0.17 out0.038 SIDE_WAVE=0.53
TONE=0.62`; orelha `TINT=0.80 EAR_COVER=0.60`. Blender 4.0.2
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
