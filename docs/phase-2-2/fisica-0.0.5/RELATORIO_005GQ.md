# 0.0.5gq — leque franja, filtro/cupido, splay locks, trago

Base: 0.0.5gp `b00f9a19` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado no mesmo
plano/tom (fonte); bochecha plana longa = vertices da pele; boca
frontal fenda palida = bolsa/rim da fonte; massa lateral placa =
locks sobrepostos silhueta reta; orelha clara placa = pele +
cobertura. Contato/selo segue fisica runtime.

Features novas no bake (nao so dose):
- `MINT_FRINGE_FAN`: base de cada lock da franja abre p/ a
  lateral proporcional a distancia do centro (leque de mechas),
  com gate de borda p/ nao soltar fio no perfil.
- `PHILTRUM`: sulco do filtro em vertice (nariz ao arco do
  labio), boca nasce da estrutura.
- `MOUTH_BOW_DARK`: arco do cupido sombreado na malha.
- `MINT_LOCK_SPLAY`: pontas dos locks laterais abrem em
  profundidade por hash (camada frente/tras).
- `EAR_TRAGUS`: trago sombreado na frente da concha.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `MINT_FRINGE_FAN=0.45`: leque forte solta fio fino
  no perfil/frontal — feio, rejeitado forte; moderado com gate.
- B boca `PHILTRUM=0.004 MOUTH_BOW_DARK=0.35`: boca frontal
  um pouco mais desenhada, sem mancha nem dente.
- C placa/orelha `MINT_LOCK_SPLAY=0.030 EAR_TRAGUS=0.40`:
  pontas abrem um pouco, placa segue placa, orelha segue clara.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `3b377ed1`): `MINT_FRINGE_FAN=0.12`
gate |x|<0.075; `PHILTRUM=0.0025 MOUTH_BOW_DARK=0.22`;
`MINT_LOCK_SPLAY=0.018 EAR_TRAGUS=0.25`.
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
