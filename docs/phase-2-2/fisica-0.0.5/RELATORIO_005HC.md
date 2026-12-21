# 0.0.5hc — oval fill, sobrancelha/triangulo, franja blocos, bochecha/boca/placa/orelha

Base: 0.0.5hb `8f617be7` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill/socket (superficie/bake);
triangulos escuros sobre os olhos = pontas de locks da franja Mint
(sondas OFF provaram: nao sao sobrancelha, lash, palpebra nem pintura
de escalpo — persistem com CEYE_BROW_ON=0, lash encolhido,
CEYE_LID=0 e SCALP_PAINT=0; escalpo OFF expoe testa palida, rejeitado;
MINT_Y alto encurta cabelo sem mover triangulos, rejeitado;
FRONT_TOP_OUT forte abre leque lateral feio, rejeitado forte);
franja blocos/massa placa = locks sobrepostos; bochecha plana =
vertices/sombra; boca fenda = rim da fonte; orelha clara =
pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill menor/pele + sobrancelha fina: quase igual.
- B franja onda/arco/particao/leque/ponta: quase igual.
- C bochecha/boca: quase igual.
- D locks/orelha: quase igual, placa segue placa.
- E combinada forte: franja le mais segmentada e boca frontal mais
  larga no zoom, sem escalpo branco nem buraco/preto.
- F-K sondas de dono dos triangulos (acima).
Final moderado A+B+C+D+E+FRONT_TOP_OUT nos defaults do bake
(rebake A=0.22 reproduz o GLB por md5 `fc87ae09`): fill
`RX=0.015 RY=0.017 cor 0.86/0.69/0.62`; sobrancelha
`SY=0.045 SX=0.36`; franja `WAVE=0.066 ARCH=0.076 SEG=0.095
SHRINK=0.08 PART=0.074 FAN=0.38 TIP=0.063 Y=1.813 SY=0.59`;
bochecha `APPLE=0.053 HOLLOW=0.034 SHADE=0.49`; boca `SX=1.30
REST=0.335`; locks `stagger=0.263 out=0.06 SIDE_WAVE=0.76
FRONT_TOP_OUT=0.02`; orelha `TINT=0.98 COVER=0.81`. Blender 4.0.2
headless importa sem erro (14 objetos, head.002 26140 verts).

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,5/62,3. PASS FAILURES 0:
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
