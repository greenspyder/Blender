# 0.0.5gr — onda franja, macas bochecha, tom locks

Base: 0.0.5gq `7b3f2bc4` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado no mesmo
plano/tom (fonte); bochecha plana longa = vertices/sombra da pele;
boca frontal fenda palida = rim/linha da fonte; massa lateral
placa = locks sobrepostos; orelha clara = pele/cobertura.
Contato/selo segue fisica runtime, nao forma congelada.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `WAVE=0.022 ZSTAG=0.030 ARCH=0.034 SKEW=0.020`:
  quase igual a base, blocos persistem.
- B bochecha/boca `APPLE=0.016 HOLLOW=0.010 SHADE=0.34` +
  boca escura forte: mancha cinza na bochecha frontal — forte
  rejeitado, moderado entra.
- C locks/orelha `TONE=0.72 TWIST=0.62 CURL=0.034` +
  `EAR_HELIX/INNER/RIM` fortes: sutil, placa segue placa.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `751c5f0d`): franja `WAVE=0.016
ZSTAG=0.022 ARCH=0.028 SKEW=0.016`; bochecha `APPLE=0.012
HOLLOW=0.0075 SHADE=0.25 DIAG=0.006`; boca `CORNER_DARK=0.20
LINE_DARK=0.28 RIM_DARK=0.28`; locks `TONE=0.62 TWIST=0.52
CURL=0.027 CURVE=0.032`; orelha `HELIX=0.40 INNER=0.50
RIM=0.46`. Defaults repetidos unificados.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
25.810 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — franja reta
pesada em blocos sobre os olhos com faixa de sombra, sobrancelha
triangulo escuro, bochecha plana longa, boca frontal fenda
pequena, massa lateral/traseira placa, orelha ainda clara,
lingua rosa menor, amazon rosto distorcido e ele blob.
Diferenca ref x jogo ainda reconhecivel — cadeia segue agente
atras de agente, sem pedir autorizacao.
