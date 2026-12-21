# 0.0.5go — franja inclinada, diagonal bochecha, twist locks

Base: 0.0.5gn `fff26189` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado no mesmo
plano/tom (fonte); bochecha plana longa = vertices da pele; boca
frontal fenda palida = bolsa/rim da fonte; massa lateral placa =
locks sobrepostos silhueta reta; orelha clara placa = pele +
cobertura. Contato/selo segue fisica runtime.

Features novas no bake (nao so dose):
- `MINT_FRINGE_SKEW`: base de cada lock da franja inclinada de
  lado por hash (mecha diagonal, nao bloco retangular).
- `CHEEK_DIAG`: diagonal zigomatico-canto da boca em vertice.
- `CHIN_CREASE`: vinco sob o labio inferior em vertice.
- `MOUTH_CORNER_DARK`: canto da boca sombreado na malha.
- `MINT_LOCK_TWIST`: twist de cada lock lateral em torno do
  proprio eixo abaixo do cranio (facetas, nao parede unica).
- `EAR_LOBE`: lobulo da orelha sombreado no COLOR_0.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `FRINGE_SKEW=0.020`: mechas da franja inclinam um
  pouco, blocos sobre os olhos seguem.
- B bochecha/boca `CHEEK_DIAG=0.007 CHIN_CREASE=0.005
  MOUTH_CORNER_DARK=0.40`: mancha cinza no frontal (canto forte
  demais) — rejeitada forte, moderada no final.
- C placa/orelha `MINT_LOCK_TWIST=0.60 EAR_LOBE=0.45`: facetas
  laterais leem um pouco mais, placa segue placa, orelha segue
  clara no perfil.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `2638b4d7`): `MINT_FRINGE_SKEW=0.012`;
`CHEEK_DIAG=0.004 CHIN_CREASE=0.002 MOUTH_CORNER_DARK=0.12`;
`MINT_LOCK_TWIST=0.42 EAR_LOBE=0.35`.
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
