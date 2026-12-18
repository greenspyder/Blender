# malha66 — titjob oclusao central (inclinacao lateral + joelhos abertos), amazon curl

Base: `8dd47495` (malha65), ponta conferida por `ls-remote`.
Prints guardados pro pacote final (ordem de Lucas); folha em
`~/workspace/scratch/malha66-2026-12-18/folha_ref_base_final.jpg`.

## Pesquisa
Staging de dois personagens: zonas de tela/silhuetas distintas,
limite de oclusao desenhado antes da performance, forma secundaria
nao cobre zona primaria (rosto/seios)
(https://www.magicboat.net/mobile/en/blog/ai-short-drama-character-blocking,
https://www.animationmentor.com/blog/tutorial-use-character-staging-to-guide-viewer-focus/).
Encenacao, nao malha nem remendo; contato segue runtime, sem
aperto inicial na titjob, pelve/peca intactos.

## Leitura da base
Titjob: tronco/coxa dele no centro cobrindo rosto/seios/peca dela;
so cabelo e tronco lateral dela liam. Amazon maos dela apontando.
Ride ele massa reclinada. Blow olho desenho fragmentado sob a
franja, blush localizado.

## Variantes (Godot real, retrato 720x1280, mesma camera por vista)
- A inclinacao lateral dele +0,12x3 (BACK): quase nao moveu.
- B inclinacao -0,18x3: ombros dele saem do centro, bochecha e
  choker dela aparecem — ganho.
- C inclinacao -0,28x3: ombro dele lia deslocado — rejeitada,
  cuidado com o feio.
- D B + joelhos dele abertos (yaw coxa +-0,25): coxa nao fecha o
  centro, pe segue no apoio — ganho modesto e limpo.
- E camera mais frontal (-1,15/1,60/2,05): encosto da cadeira
  domina o quadro — rejeitada e revertida.
- F D + curl mais forte so nas maos dela na amazon
  (0,55/0,70/0,50): dedos menos apontando (indicador da pose
  base segue residual).
- G bake rosto moderado (EYE_Y 1,86/NOTCH 0,046/DROP -0,038/
  BLUSH_A 0,34): quase igual na folha — sem ganho claro, nao
  entrou; GLB da malha65 intacto nesta rodada.
- H camera lateral/alta (-2,05/1,78/1,35): par menor, sem ganho
  claro sobre F — nao entrou.
- I final = F.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6;
ride 92,4 mm / lateral 9,4 mm inalteradas. Diff final x base >10:
titjob 88.448 px (encenacao), amazon 3.766, ride 0, blow funda 6,
rasa 0, opening 0. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.

## Residual honesto
Titjob: peca entre os seios ainda nao le (braco/coxa dele no
centro), rosto dela parcial atras do cabelo dele, tronco dele
massa diagonal, perna longa. Amazon indicador apontando e massa
dele embaixo. Ride ele sem rosto/braco legivel, peca nao le no
contato. Franja domo alto, olho desenho planar/fragmentado na
malha, blush localizado, mancha da coxa na opening. Diferenca
ref x jogo ainda reconhecivel — cadeia segue. Sem prova no S25,
0.1 aberto.
