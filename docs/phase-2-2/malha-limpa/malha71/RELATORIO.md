# malha71 — titjob mãos dele recuadas, tronco fino/reclinado, olho/franja/blush

Base `5faa5b71` (malha70), ponta conferida por `ls-remote`. Prints
guardados pro pacote final (ordem de Lucas).

## Pesquisa

Staging de dois personagens: zonas de tela/silhuetas distintas e
limite de oclusão antes do detalhe; sobrepor os dois vira uma massa
só e a ação some (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking;
bouncingballacademy.net/resources/staging.html). Aplicado como
encenação dele (mãos/tronco), sem remendo novo; contato segue
runtime, titjob sem aperto inicial.

## Leitura da base

Titjob: tronco/cabeça dele em massa diagonal fechando o centro —
rosto dela atrás do cabelo/tronco dele, peça entre os seios sem
ler. Amazon apontando, ride massa dele à direita com disco de
blush flutuando no perfil, franja domo alto, olho planar.

## Variantes (Godot real, retrato 720x1280)

- A mãos dele largas/baixas/recuadas (+-0,43/0,90/0,44): antebraço
  sai do centro, leitura quase igual sozinha.
- B tronco/ombro dele finos 0,70 (coxa segue 0,78): massa menor,
  quase igual sozinha.
- C reclina coluna 0,50x3 + lean -0,30x3: tronco sai de cima dela,
  quase igual sozinha.
- D bake olho/franja/blush (EYE_Y 1,50, NOTCH 0,028, BLUSH_A 0,26,
  FRINGE_DROP -0,030, FRINGE_H 0,100, LAYER_HM 1,70): topo da
  franja mais baixo/chato sem buraco de escalpo, olho semicerrado
  visível — ganho modesto e limpo.
- E final = A+B+C+D + offset do aperto compensado (sobe +470 mm e
  avanca, contato cheio no mesmo +-105 mm/y 1,445): olho/choker/
  seio dela mais legíveis, tronco dele mais estreito/reclinado,
  mão dele fora do centro. Nenhuma variante feia/engraçada entrou.
- F câmera lateral/baixa (-2,25/1,52/0,88): par menor, mão dele
  pendurada no centro — rejeitada e revertida, cuidado com o feio.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4-92,5 mm / lateral 9,4 mm. Diff final x base >10: titjob
25.803 px, blow funda 9.147 / rasa 9.179, amazon 2.525, ride 459,
opening 0, base 804.

Defaults do `bake_rosto_glb.py` = malha71; GLB sem envs reproduz o
final por md5 `6af67e9c...` (conferido na rodada). PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco dele no centro),
rosto dela parcial atrás do cabelo/tronco dele; amazon apontando e
massa dele embaixo; ride ele sem rosto/braço legível, peça não lê
no contato e disco de blush flutua no perfil; franja domo alto,
olho desenho planar na malha, blush localizado, mancha da coxa na
opening. Diferença ref x jogo ainda reconhecível — cadeia da noite
segue sem parar, próximo agente na oclusão central da titjob ou
olho/franja na fonte. Sem prova no S25, 0.1 aberto.
