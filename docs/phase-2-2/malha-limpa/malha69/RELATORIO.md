# malha69 — titjob tronco/coxa dele, olho/franja/blush

Base `9bb001ba` (malha68), ponta conferida por `ls-remote`. Prints
guardados pro pacote final (ordem de Lucas).

## Pesquisa

Staging de dois personagens: silhueta legível e negative space entre
os corpos; sobrepor os dois vira uma massa só e a ação some
(bouncingballacademy.net/resources/staging.html;
sarahclaritystudios.com/chapter-4-pose-readability-and-tangents/).
Aplicado como encenação dele (tronco/coxa), sem remendo novo; contato
segue runtime, titjob sem aperto inicial.

## Leitura da base

Titjob: tronco/coxa dele em massa diagonal fechando o centro — rosto
dela atrás do tronco dele, peça entre os seios sem ler. Amazon
apontando, ride massa dele à direita, franja domo alto, olho planar.

## Variantes (Godot real, retrato 720x1280, mesma câmera)

- A câmera titjob intermediária (-1,95/1,68/1,25): leitura quase
  igual — rejeitada, sem ganho claro.
- B joelhos dele abertos +-0,55 + canela -0,50: pé flutuando fora do
  apoio — rejeitada, cuidado com o feio.
- C tronco dele reclina 0,38->0,44x3 + lean lateral -0,22->-0,26x3:
  bochecha/choker dela mais visíveis — ganho modesto.
- D câmera titjob alta (y 2,05): cabeça cortada, mesa domina —
  rejeitada.
- E pulso dela flexionado na amazon: diff 4 px (drive sobrescreve) —
  removida, sem ganho.
- F bake olho/franja/blush (EYE_Y 1,62, NOTCH 0,036, BLUSH_A 0,30,
  FRINGE_DROP -0,038): olho menos alto, franja menos pente, blush
  mais macio — ganho modesto e limpo.
- G final = C+F + tronco/coxa dele finos 0,84/0,86->0,78 só na
  titjob: massa diagonal menor, quadril/coxa dela mais visíveis, pé
  segue no apoio, pelve/peça intactos.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final x base >10:
titjob 49.779 px, blow funda 7.169 / rasa 7.003, amazon 1.928,
ride 373, opening 0.

Defaults do `bake_rosto_glb.py` = malha69; GLB sem envs reproduz o
final por md5 (conferido na rodada).

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/coxa dele no centro),
rosto dela parcial atrás do tronco dele; amazon apontando e massa
dele embaixo; ride ele sem rosto/braço legível e peça não lê no
contato; franja domo alto, olho desenho planar na malha, blush
localizado, mancha da coxa na opening. Diferença ref x jogo ainda
reconhecível — cadeia da noite segue sem parar, próximo agente na
oclusão central da titjob ou olho/franja na fonte. Sem prova no
S25, 0.1 aberto.
