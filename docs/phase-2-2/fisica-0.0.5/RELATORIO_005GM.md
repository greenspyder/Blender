# 0.0.5gm — tom por lock, oco da bochecha, profundidade dos locks

Base: 0.0.5gl `0e49cca7` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: franja em blocos = locks do cabelo assado com tom
chapado (fonte/superficie); bochecha plana longa = vertices da
pele; boca frontal fenda = bolsa da fonte; massa lateral placa =
locks sobrepostos no mesmo plano; orelha clara chapada = pele +
cobertura. Contato/selo segue fisica runtime.

Features novas no bake (nao so dose):
- `MINT_LOCK_TONE`: luminancia por componente (hash) no COLOR_0
  do cabelo — quebra o bloco chapado da franja e da massa lateral.
- `CHEEK_HOLLOW`: oco em vertice sob a maca da bochecha,
  contraste de forma alem da sombra pintada.
- `MINT_LOCK_ZSTAG`: profundidade desencontrada por lock lateral,
  camadas em vez de placa unica.
- `EAR_INNER`: sombra pintada da concha da orelha.

Variantes lidas no Godot real (funda/retirada/frontal + zoom):
- A franja `LOCK_TONE=0.55 ARCH=0.022`: variacao de tom entre
  mechas le no frontal, blocos sobre os olhos seguem.
- B bochecha/boca `HOLLOW=0.005 APPLE=0.008`, boca
  `SX=0.97 REST=0.21`: boca frontal sutilmente mais larga,
  bochecha com contraste sutil, olho livre.
- C placa/orelha `ZSTAG=0.03 TONE=0.45 EAR_INNER=0.45
  EAR_COVER=0.60`: camadas laterais leem um pouco mais, placa
  segue placa, orelha segue clara no perfil.

Final moderado A+B+C nos defaults do bake (rebake A=0.22
reproduz o GLB por md5 `b684cbb7`): `MINT_LOCK_TONE=0.45
ARCH=0.019`; `CHEEK_HOLLOW=0.004 APPLE=0.007`; boca
`SX=0.955 REST=0.22`; `MINT_LOCK_ZSTAG=0.022 EAR_INNER=0.35
EAR_COVER=0.55`.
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
