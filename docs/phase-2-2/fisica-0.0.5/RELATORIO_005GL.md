# 0.0.5gl — arco da franja, maca da bochecha, lock sobre a orelha

Base: 0.0.5gk `49816d33` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos escuros sobre os olhos = borda
dos locks do cabelo assado (fonte); bochecha plana longa =
vertices da pele; boca frontal em careta = bolsa da fonte;
massa lateral placa = locks sobrepostos + fio pintado; orelha
palida pelos vaos entre locks = silhueta/cobertura do cabelo.
Contato/selo segue fisica runtime, nao forma congelada.

Features novas no bake (nao so dose):
- `MINT_FRINGE_ARCH`: borda inferior da franja sobe em arco
  sobre cada olho (gaussiana em |x|=0,047), centro/laterais
  descem — franja desenhada, nao cortina pesada.
- `CHEEK_APPLE`: maca da bochecha em vertice (volume
  alto/frontal sob o olho), alem da sombra pintada do gk.
- `MINT_EAR_COVER`: lock lateral alarga na altura da orelha,
  fechando o vao sobre ela sem voltar a placa inteira.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `ARCH=0.020 Y=1.812 SY=0.60`: arco sutil, testa le
  mais, blocos sobre os olhos seguem.
- B bochecha/boca `APPLE=0.008 SHADE=0.22`, boca
  `SX=0.95 REST=0.22`: boca frontal menos careta, mais
  legivel; maca sutil, olho livre.
- C orelha/placa `EAR_COVER=0.55 EAR_FLAT=0.55 VC_AMP=0.78
  LOCKS=0.98`: fio lateral le mais, placa segue placa,
  orelha segue clara no perfil.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `8ca952dd`): `MINT_FRINGE_ARCH=0.016`;
`CHEEK_APPLE=0.006 SHADE=0.20`; boca `SX=0.94 REST=0.23`;
`MINT_EAR_COVER=0.45 EAR_FLAT=0.50 VC_AMP=0.74`.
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
