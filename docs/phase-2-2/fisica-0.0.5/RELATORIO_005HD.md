# 0.0.5hd — pontas locks franja, triangulos, oval fill, bochecha/boca/placa/orelha

Base: 0.0.5hc `c58f4ae7` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: triangulos sobre os olhos = pontas de locks da franja
Mint (provado na hc por sondas OFF); oval palido = borda fill/socket
(superficie/bake); franja blocos/massa placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte; orelha
clara = pele/cobertura. Contato segue fisica runtime, nao forma.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/pele + sobrancelha fina: quase igual.
- B franja TIP/SEG/PART/FAN/WAVE/ARCH fortes: quase igual,
  triangulos persistem.
- C bochecha/boca fortes: quase igual.
- D locks/orelha fortes: quase igual, placa segue placa.
- E combinada moderada: franja le mais segmentada e boca frontal
  mais larga no zoom, sem escalpo branco nem buraco/preto.
Final moderado A+B+C+D+E nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `901c7a4a`): fill `RX=0.013 RY=0.015
cor 0.85/0.675/0.605`; sobrancelha `SY=0.041 SX=0.345`; franja
`TIP=0.069 SEG=0.102 PART=0.082 FAN=0.42 WAVE=0.073 ARCH=0.083
SHRINK=0.06`; bochecha `APPLE=0.059 HOLLOW=0.038 SHADE=0.52`;
boca `SX=1.36 REST_SY=0.355`; locks `stagger=0.282 out=0.065
SIDE_WAVE=0.81`; orelha `TINT=0.99 COVER=0.86`. Blender 4.0.2
headless importa sem erro (14 objetos, head.002 26140 verts,
export OK).

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 115,0/7,1 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — oval do fill
ainda le ao redor dos olhos, triangulos de lock da franja sobre os
olhos, franja reta pesada em blocos, bochecha plana longa, boca
frontal fenda pequena, massa lateral/traseira placa, orelha ainda
clara, lingua rosa menor, amazon rosto distorcido e ele blob.
Diferenca ref x jogo ainda reconhecivel — cadeia segue agente atras
de agente, sem pedir autorizacao.
