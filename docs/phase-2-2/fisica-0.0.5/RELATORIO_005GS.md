# 0.0.5gs — sobrancelha fonte, franja pontas, bochecha/boca/locks/orelha

Base: 0.0.5gr `2120678d` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: triangulo escuro sobre o olho = locks da franja
pendurados + sobrancelha ausente (fonte); franja blocos = locks
mesmo plano/tom; bochecha plana longa = vertices/sombra da pele;
boca frontal fenda = rim/linha da fonte; massa lateral placa =
locks sobrepostos; orelha clara = pele/cobertura. Contato/selo
segue fisica runtime, nao forma congelada.

Diagnostico provado: a primitiva `brow` nunca entrava no branch
`CEYE_SOCKET` do bake — variante so com env de sobrancelha deu
md5 identico ao da base (`751c5f0d`). Corrigido na fonte com
`CEYE_BROW_ON` + offsets `CEYE_BROW_DY/DZ`; sem DZ a sobrancelha
ficava atras dos locks da franja, com DZ le arco fino no perfil.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A sobrancelha `BROW_ON=1 DY=0.010 DZ=0.010 SY=0.20 SX=0.66`
  cor 0.30/0.21/0.26: arco fino le no perfil, frontal segue
  dominado pelos triangulos da franja.
- B franja `TIP=0.032 SEG=0.060 SHRINK=0.32 FAN=0.16`: pontas
  um pouco mais separadas, blocos persistem.
- C bochecha/boca/locks/orelha `APPLE=0.016 HOLLOW=0.010
  SHADE=0.30`, boca `LINE/RIM_DARK=0.34`, locks
  `TONE=0.72 TWIST=0.62`, orelha `HELIX=0.5 INNER=0.6 RIM=0.55`:
  sutil, placa segue placa.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `edc81521`): sobrancelha `BROW_ON=1
DY=0.008 DZ=0.008 SY=0.22 SX=0.64` cor 0.32/0.23/0.28; franja
`TIP=0.028 SEG=0.056 SHRINK=0.35 FAN=0.14`; bochecha
`APPLE=0.014 HOLLOW=0.009 SHADE=0.28`; boca
`LINE_DARK=0.31 RIM_DARK=0.31`; locks `TONE=0.67 TWIST=0.57`;
orelha `HELIX=0.45 INNER=0.55 RIM=0.50`.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
25.970 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,7/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — franja reta
pesada em blocos/triangulos sobre os olhos com faixa de sombra,
sobrancelha fina atras dos locks, bochecha plana longa, boca
frontal fenda pequena, massa lateral/traseira placa, orelha
ainda clara, lingua rosa menor, amazon rosto distorcido e ele
blob. Diferenca ref x jogo ainda reconhecivel — cadeia segue
agente atras de agente, sem pedir autorizacao.
