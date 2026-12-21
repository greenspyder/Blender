# 0.0.5gt — triangulos sobre olhos, sobrancelha, bochecha/boca/locks/orelha

Base: 0.0.5gs `26d067af` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: triangulo escuro sobre o olho = buraco da pele do
olho mostrando interior escuro (fonte/bake), nao franja, sombra,
sobrancelha, palpebra, cilio, socket nem pintura de escalpo;
sobrancelha em cunha = primitiva da fonte; bochecha plana longa =
vertices/sombra da pele; boca frontal fenda = rim/linha da fonte;
massa lateral placa = locks sobrepostos; orelha clara =
pele/cobertura. Contato/selo segue fisica runtime, nao forma
congelada.

Diagnostico provado por sondas no Godot real e no Blender:
esconder cabelo, desligar sobrancelha/palpebra/cilio/socket/
escalpo/sombra nao removia os domos; esconder `head_002` removia;
projecao da pele mostrou buraco de olho em domo e projecao
socket+olho nao tinha domo. O socket nao fechava a parte alta do
buraco. Fill pequeno antigo tambem nao fechava. Fill fonte maior e
mais alto fecha sem voltar ao disco gigante palido.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A-H franja/brow/bochecha/boca/locks/orelha e gates de franja:
  triangulos persistiram; `MINT_FRONT_TOP_OUT=0.030` criou
  pontas laterais tipo chifre e foi rejeitado nessa dose.
- K fill `RX=0.032 RY=0.034`: domos fecharam em grande parte,
  pontas dos triangulos ainda liam no topo.
- L fill `RX=0.030 RY=0.034 DY=0.014`: triangulos sumiram,
  oval palido ao redor do olho ainda le.

Final moderado nos defaults do bake (rebake A=0.22 reproduz o GLB
por md5 `ae9b9959`): fill `CEYE_FILL=1 RX=0.029 RY=0.032
DY=0.012` cor 0.88/0.70/0.64; sobrancelha `SY=0.18 SX=0.68
DY=0.011 DZ=0.010` cor 0.36/0.27/0.31; bochecha `APPLE=0.016
HOLLOW=0.010 SHADE=0.31`; boca `LINE_DARK=0.35 RIM_DARK=0.35`;
locks `TONE=0.64 TWIST=0.62`; orelha `HELIX=0.50 INNER=0.60
RIM=0.55 TINT=0.80`; franja `BW_Y=1.72 FLOOR=0.30
FRONT_TOP_OUT=0.008`. Sonda runtime de sombra do cabelo foi
revertida: nao era a causa e nao entra sem ganho proprio.
Blender 4.0.2 headless importa sem erro (14 objetos, head.002
26.028 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova;
triangulos escuros somem tambem em ride/titjob.

Residual honesto: ganho claro no defeito nomeado, rosto ainda
feio — oval palido do fill ao redor dos olhos, sobrancelha em
arco escuro alto e cunha no perfil, franja reta pesada em blocos,
bochecha plana longa, boca frontal fenda pequena, massa
lateral/traseira placa, orelha ainda clara, lingua rosa menor,
amazon rosto distorcido e ele blob. Diferenca ref x jogo ainda
reconhecivel — cadeia segue agente atras de agente, sem pedir
autorizacao.
