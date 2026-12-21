# 0.0.5he — triangulos, oval fill, bochecha/boca/placa/orelha

Base: 0.0.5hd `bab152c5` (permissao permanente de Lucas, sem pedir
autorizacao; cadeia local custo zero, externo nao usado).
Integrado, sem prova no S25, 0.1/0.0.5 abertos.

Sondas dos triangulos escuros sobre os olhos (Godot real, zoom):
persistem sem brow, sem lash/palpebra, sem socket, sem fill, sem
pintura de escalpo, com cabelo escondido no render e sem sombra do
cabelo; somem escondendo head_002. Nao sao lock da franja nem
sombra projetada — vivem no head_002. Escalpo alto (Y0=1.715)
expoe manchas palidas no perfil e franja curta/alta (Y1.86 SY0.52)
vira blob: rejeitados, cuidado com o feio. Cabelo nao projeta
sombra no palco (`_disable_hair_shadow`, hair.* cast_shadow OFF).

Final moderado nos defaults do bake (rebake A=0.22 reproduz o GLB
por md5 `06cf71a7`): fill `RX=0.012 RY=0.014`; bochecha
`APPLE=0.063`; boca `SX=1.40`; locks `stagger=0.30 SIDE_WAVE=0.85`;
`MINT_FOREHEAD_CLEAR=0.5` (passada global por vertice na testa) e
`MINT_LOCK_MIN`/`MINT_FRONT_CLEAR` como env de sonda. Blender
4.0.2 headless importa sem erro (14 objetos, head.002 26140
verts, export OK).

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra
10,4 graus; retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no
limite; amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses (base/ride/titjob/amazon) sem quebra nova.

Residual honesto: ganho sutil, rosto ainda feio — triangulos do
head_002 sobre os olhos persistem (causa exata nao isolada),
oval do fill ainda le, franja reta pesada em blocos, bochecha
plana longa, boca frontal fenda pequena, massa lateral/traseira
placa, orelha ainda clara, lingua rosa menor, amazon rosto
distorcido e ele blob. Diferenca ref x jogo ainda reconhecivel —
cadeia segue agente atras de agente, sem pedir autorizacao.
