# malha54 — topo franja chato, câmera retrato peitos inteiros, olho/blush/mecha/bico

Base `cb89444f` (malha53), ponta conferida por `ls-remote`. Base reproduzida
por md5 (`fd6fb789...`) antes de mexer. Prints guardados pro pacote final
(ordem de Lucas); folha interna em scratch `malha54-2026-12-18/`.

## Leitura do quadro inteiro (base)
Ref `d9988248`: cabeça perto do topo, peitos grandes inteiros no quadro,
franja reta baixa, olho semicerrado visível, blush rosa largo, choker grosso.
Jogo retrato: ~25% de topo vazio preto, peitos cortados no rodapé, franja
domo alto, olho em fenda sob a franja, blush em mancha circular saturada,
choker arco fino flutuando, clavícula arranhão, bico oval rosa adesivo.
Paisagem: corpo/perna dele domina a esquerda, ela pequena à direita.

## Pesquisa
Godot Camera3D: fov/keep_aspect — KEEP_WIDTH preserva FOV horizontal e
ganha vertical no retrato; enquadrar é distância+mira, não só fov
(docs.godotengine.org/en/4.4/classes/class_camera3d.html).

## Variantes (Godot real, funda+rasa, mesma câmera salvo E)
- A topo franja FRINGE_H 0,122→0,112, FRINGE_FLAT 0,034→0,042,
  LAYER_HM 1,42→1,55, TIP 0,018→0,014: topo mais chato/baixo, sem buraco
  de escalpo (layer compensa), olho segue em fenda.
- B olho/blush EYE_Y 1,30→1,42, IRIS_S 1,20→1,26, BLUSH_A 0,32→0,24,
  POW 0,60→0,85, X 2,35→2,6, Y 1,55→1,35: blush macio largo, mancha
  circular some; olho um pouco maior.
- C mecha/bico LOCK_HALFW 0,050→0,044, LOCK_LEN 0,170→0,158,
  TAPER 0,45→0,38, AREOLA_R 0,064→0,072, NIP_GR 0,050→0,056: mecha fina
  como a ref, bico menos adesivo.
- D combo A+B+C: ganho limpo modesto.
- E câmera forte (retrato pull 1,16/mira -0,13; paisagem pull 1,02):
  patch vermelho exposto no rodapé do retrato e peitos cortados na
  paisagem — rejeitada, cuidado com o feio. E2/E3 intermediárias ainda
  expunham a ponta do patch. E4 final câmera: retrato mira -0,06→-0,09,
  pull 1,06 mantido; paisagem revertida ao malha40. Peitos inteiros no
  retrato, menos topo vazio, patch fora nas duas fases.
- F final D+E4 + runtime: TORSO_YAW 0,42→0,44, ORG-spine.003 0,38→0,40,
  comissura -0,076→-0,082, centro anel 0,78→0,76 (espinho menor).
  Contato segue runtime (critério malha×remendo), sem remendo novo.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas.
Diff final×base >10: 340.442 px retrato funda / 330.062 px rasa /
60.027 px paisagem (câmera move o quadro inteiro). PASS: blow_grossa_xray
(FAILURES 0), internal_anatomy, male_body_toggle, pose_registry_contract.
Defaults do bake = malha54; GLB sem envs md5 `971e9f4b...`, reproduzido.

## Residual honesto
Franja ainda domo alto vs ref (topo achatou, altura segue), olho desenho
planar em fenda sob a franja, blush macio ainda localizado, mecha fina
ponta única, bico oval rosa sem aréola legível, choker arco fino
flutuando, tronco diagonal leve, espinho rosa menor no contato (runtime),
paisagem com corpo dele dominando a esquerda. Diferença ref×jogo ainda
reconhecível — cadeia segue. Sem prova no S25, 0.1 aberto.
