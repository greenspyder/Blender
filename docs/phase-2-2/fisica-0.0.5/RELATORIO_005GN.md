# 0.0.5gn — profundidade franja, sulco mandibula, x locks, aro orelha

Base: 0.0.5gm `4fd5d8b3` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado no mesmo
plano/tom (fonte); bochecha plana longa = vertices da pele; boca
frontal fenda palida = bolsa/rim da fonte; massa lateral placa =
locks sobrepostos silhueta reta; orelha clara placa = pele +
cobertura. Contato/selo segue fisica runtime.

Features novas no bake (nao so dose):
- `MINT_FRINGE_ZSTAG`: profundidade desencontrada por lock da
  franja (camadas, nao bloco unico sobre os olhos).
- `JAW_GROOVE`: sulco da mandibula em vertice separando bochecha
  do pescoco.
- `MOUTH_RIM_DARK`: rim interno da bolsa mais escuro, linha da
  boca le no frontal sem abrir a fenda.
- `MINT_LOCK_XSTAG`: x desencontrado por lock lateral, silhueta
  em camadas em vez de parede reta.
- `EAR_RIM`: aro externo da concha sombreado no COLOR_0.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `FRINGE_ZSTAG=0.020 TONE=0.60 ARCH=0.024`: camadas da
  franja leem um pouco mais, blocos sobre os olhos seguem.
- B bochecha/boca `JAW_GROOVE=0.005 HOLLOW=0.006 APPLE=0.009`,
  boca `RIM_DARK=0.30 SX=0.99`: boca frontal sutilmente mais
  legivel, bochecha com contraste sutil, olho livre.
- C placa/orelha `XSTAG=0.016 ZSTAG=0.032 EAR_RIM=0.45
  EAR_INNER=0.45`: pontas/camadas leem um pouco mais, placa segue
  placa, orelha segue clara no perfil.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `f7cc707c`): `MINT_FRINGE_ZSTAG=0.015
MINT_LOCK_TONE=0.52 MINT_FRINGE_ARCH=0.022`; `JAW_GROOVE=0.004
CHEEK_HOLLOW=0.005 CHEEK_APPLE=0.008`; boca `MOUTH_RIM_DARK=0.24
MOUTH_SX=0.97`; `MINT_LOCK_XSTAG=0.012 MINT_LOCK_ZSTAG=0.027
EAR_RIM=0.38 EAR_INNER=0.40`.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
25.810 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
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
