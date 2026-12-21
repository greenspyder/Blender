# 0.0.5gz — oval fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gy `ce26fcd5` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido = borda do fill/socket da fonte contra a
pele (superficie/bake); sobrancelha arco escuro alto = primitiva da
fonte; franja blocos e massa lateral placa = locks sobrepostos;
bochecha plana = vertices/sombra; boca fenda = rim da fonte;
orelha clara = pele/cobertura. Contato segue fisica runtime.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A fill OFF + sobrancelha fina/clara/baixa: sem buraco/preto, mas
  a cunha inteira da sobrancelha aparece em bloco escuro — dose de
  sobrancelha e fill OFF rejeitados; o fill cobre a cunha.
- B franja onda/arco/particao/leque/ponta: blocos levemente menos
  retos, sem escalpo branco.
- C bochecha/boca: boca frontal sutilmente mais larga/legivel,
  olho livre.
- D locks/orelha: pontas separam mais, placa segue placa; combinado
  com a franja pesou sobre a sobrancelha, revertido no final.
Final moderado B+C + fill menor/escuro nos defaults do bake
(rebake A=0.22 reproduz o GLB por md5 `ecfceabf`): fill
`RX=0.020 RY=0.022 cor 0.88/0.70/0.63`; socket
`cor 0.80/0.58/0.52`; franja `WAVE=0.04 ARCH=0.05 SEG=0.064
SHRINK=0.17 PART=0.045 FAN=0.25 TIP=0.042`; bochecha
`APPLE=0.036 HOLLOW=0.023 SHADE=0.51`; boca `SX=1.15 REST=0.29
LINE/RIM=0.31`. Blender 4.0.2 headless importa sem erro
(14 objetos, head.002 26140 verts), export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0-9,1, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — oval do fill
ainda le ao redor dos olhos, sobrancelha em arco escuro alto,
franja reta pesada em blocos, bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha ainda clara,
lingua rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao.
