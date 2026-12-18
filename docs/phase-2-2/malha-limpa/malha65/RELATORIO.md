# malha65 — titjob frontal-obliqua, maos dele baixas, olho/franja/blush

Base: `4c53cd2a` (malha64), ponta conferida por `ls-remote`.
Prints guardados pro pacote final (ordem de Lucas); folha em
`~/workspace/scratch/malha65-2026-12-18/folha_ref_base_final.jpg`.

## Pesquisa
Staging de dois personagens: zonas de tela/silhuetas distintas, forma
secundaria nao cobre zona primaria (rosto/seios)
(https://www.magicboat.net/mobile/en/blog/ai-short-drama-character-blocking,
https://www.animationmentor.com/blog/tutorial-use-character-staging-to-guide-viewer-focus/).
Cabelo anime: clumps desiguais 3-5, gaps acima dos olhos, silhueta
primeiro (https://baldanders.severian.dev/gpt-6-3-astra-lowmarch/session/4/,
https://arxiv.org/html/2509.21114v1). Forma assada na fonte, sem
remendo novo; contato segue runtime.

## Leitura da base
Titjob lateral: tronco dele diagonal sobre ela, antebraco cruzando
os seios, rosto dela atras do cabelo/tronco dele, peca entre os
seios nao le de perfil (glande medida y 1,400/z 0,210, eixo
vertical — aim ok, oclusao e encenacao). Amazon maos apontando,
ride ele massa reclinada, franja domo alto, olho planar.

## Variantes (Godot real, retrato 720x1280, mesma camera por vista)
- A camera frontal-obliqua (-1,85/1,70/1,50 -> 0/1,12/0): tronco/
  seios dela frontais legiveis, rosto parcial — ganho claro.
- B perfil baixo (-2,60/1,50/0,30): rosto some, perna diagonal —
  rejeitada.
- C outro lado (2,40/1,65/0,70): espelha a fusao, tronco dele em
  primeiro plano — rejeitada.
- D frontal alta perto (-1,55/1,85/1,75): igual a A, mais fechada
  sem ganho — nao entrou.
- E A + reclina coluna dele 0,26->0,30x3: tronco sai de cima dela.
- F E + maos dele baixas/largas (+-0,33/1,04/0,30): antebraco nao
  cruza os seios, mao no quadril sem aperto inicial — ganho claro.
  Offset do aperto ajustado (+390 mm sobe, +-105 mm/y 1,445 no
  cheio = mesmo contato de antes).
- G camera alta frontal (-1,20/2,20/1,60): costas dele dominam —
  rejeitada, cuidado com o feio.
- H final = F + bake olho/franja/blush (EYE_Y 1,94, NOTCH 0,050,
  FRINGE_DROP -0,042, BLUSH_A 0,38). Defaults do bake = malha65,
  GLB sem envs reproduz por md5 `4e9e0947...`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6;
ride 92,4 mm / lateral 9,4 mm inalteradas. Diff final x base >10:
titjob 372.610 px (camera/encenacao), blow funda 7.190 / rasa
7.191, amazon 1.887, ride 402, opening 0. PASS: blow_grossa_xray
(FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract.

## Residual honesto
Titjob: rosto dela ainda atras do cabelo/tronco dele e peca entre
os seios ainda nao le (oclusao do tronco dele no centro); tronco
dele massa diagonal, perna longa. Ride ele sem rosto/braco
legivel, peca nao le no contato. Amazon maos apontando e massa
dele embaixo. Franja domo alto, olho desenho planar na malha,
blush localizado, mancha da coxa na opening. Diferenca ref x jogo
ainda reconhecivel — cadeia segue. Sem prova no S25, 0.1 aberto.
