# 0.0.5gp — repartido franja, nasolabial, curl locks

Base: 0.0.5go `34b1bab1` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado no mesmo
plano/tom (fonte); bochecha plana longa = vertices da pele; boca
frontal fenda palida = bolsa/rim da fonte; massa lateral placa =
locks sobrepostos silhueta reta; orelha clara placa = pele +
cobertura. Contato/selo segue fisica runtime.

Features novas no bake (nao so dose):
- `MINT_FRINGE_PART`: repartido central levanta a borda da franja
  no meio (duas mechas desenhadas, nao cortina unica).
- `NASOLABIAL`: sulco nasolabial em vertice (asa do nariz ao
  canto da boca).
- `MOUTH_LINE_DARK`: linha central da boca sombreada na malha
  (repouso le fechada).
- `MINT_LOCK_CURL`: ponta de cada lock lateral curva p/ fora
  (silhueta ondulada, nao parede reta ate o fim).
- `EAR_HELIX`: helice superior da orelha sombreada no COLOR_0.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `MINT_FRINGE_PART=0.030`: repartido central sutil,
  blocos sobre os olhos seguem.
- B bochecha/boca `NASOLABIAL=0.005 MOUTH_LINE_DARK=0.35`: linha
  da boca um pouco mais legivel no frontal, sem mancha.
- C placa/orelha `MINT_LOCK_CURL=0.030 EAR_HELIX=0.45`: pontas
  abrem um pouco, placa segue placa, orelha segue clara.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `c1359eb0`): `MINT_FRINGE_PART=0.020`;
`NASOLABIAL=0.003 MOUTH_LINE_DARK=0.22`;
`MINT_LOCK_CURL=0.020 EAR_HELIX=0.30`.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
25.810 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — franja reta
pesada em blocos sobre os olhos com faixa de sombra, bochecha
plana longa, boca frontal fenda pequena, massa lateral/
traseira placa, orelha ainda clara na retirada/ride, lingua
rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao.
