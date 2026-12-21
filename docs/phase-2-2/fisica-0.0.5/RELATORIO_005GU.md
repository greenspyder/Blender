# 0.0.5gu — oval do fill, sobrancelha, franja/bochecha/boca/placa/orelha

Base: 0.0.5gt `945ac204` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Classificacao: oval palido ao redor do olho = borda do disco de
fill da fonte lendo contra a pele (superficie/bake); sobrancelha em
cunha/arco alto = primitiva da fonte; franja em blocos e massa
lateral placa = locks sobrepostos do cabelo assado; bochecha plana
longa = vertices/sombra da pele; boca frontal fenda = rim/linha da
fonte; orelha clara = pele/cobertura. Contato/selo segue fisica
runtime, nao forma congelada.

Variantes lidas no Godot real (frontal/funda/retirada + zoom):
- A dose fill/sobrancelha menor e mais escura: quase igual, oval e
  cunha persistiram — dose saturou.
- B franja/bochecha/boca e C locks/orelha: ganho sutil, placa segue.
- D fonte nova: fill em aneis com degrade escurecendo a borda +
  sobrancelha afunilada (taper/queda externa): oval ficou MAIS
  definido, rejeitado.
- E degrade invertido (centro sombreado, borda fundindo na pele
  palida, fill 0.93/0.77/0.71) + taper: oval menos rosado e
  sobrancelha mais fina no zoom. Final moderado A+B+C+E.

Final nos defaults do bake (rebake A=0.22 reproduz o GLB por md5
`ac20f7a4`): fill `FEATHER=1 RX=0.028 RY=0.031 DY=0.011` cor
0.93/0.77/0.71; sobrancelha `TAPER=0.65 DROP=0.005 DY=0.008
DZ=0.007 SY=0.16 SX=0.65`; franja `SEG=0.060 SHRINK=0.32
TIP=0.030 FAN=0.16`; bochecha `APPLE=0.018 HOLLOW=0.011
SHADE=0.33`; boca `SX=0.99 REST=0.23 LINE/RIM=0.39`; locks
`0.99/stagger0.160/out0.035 SIDE_WAVE=0.50 TONE=0.67`; orelha
`HELIX=0.54 INNER=0.64 RIM=0.58 TINT=0.84`. Blender 4.0.2
headless importa sem erro, export de conferencia OK.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — oval do fill
ainda le ao redor dos olhos, sobrancelha em arco escuro alto,
franja reta pesada em blocos, bochecha plana longa, boca frontal
fenda pequena, massa lateral/traseira placa, orelha ainda clara,
lingua rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao.
