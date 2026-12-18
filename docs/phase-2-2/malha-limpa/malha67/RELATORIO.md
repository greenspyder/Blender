# malha67 — titjob janela central (braço dele fino) + olho menos fragmentado

Base `05fd1271` (malha66), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas).

## Pesquisa
Staging de dois personagens: zonas de tela/silhuetas distintas, limite de oclusão, forma secundária não cobre zona primária (rosto/seios); tangentes/overlap achatam profundidade — carve negative space entre braço e tronco (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; sarahclaritystudios.com/chapter-4-pose-readability-and-tangents). Encenação dele, não malha nem remendo; contato segue runtime, sem aperto inicial na titjob.

## Variantes (Godot real, retrato 720x1280, mesma câmera)
- A mãos dele largas/baixas/recuadas (±0,37/0,98/0,36): quase não moveu sozinha.
- B lean lateral -0,18→-0,22x3: quase não moveu sozinha (-0,28 já rejeitado na malha66).
- C bake olho/franja/blush (EYE_Y 1,94→1,78, IRIS_S 1,36→1,24, EYE_CURVE 0,022→0,014, NOTCH 0,050→0,044, BLUSH_A 0,38→0,34): olho semicerrado menos alto/fragmentado em cacos, franja menos pente.
- D braço dele fino só na titjob (upper_arm thick 1,26→1,02, mão 0,79→0,70): janela entre antebraço e tronco abre, seio/choker dela mais visíveis. Ganho modesto e limpo.
- E final = A+B+C+D. Nenhuma variante feia/engraçada entrou.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 33.462 px, blow funda 8.069, rasa 7.803, amazon 2.042, ride 834. PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle, pose_registry_contract. Defaults do bake = malha67, GLB sem envs reproduz por md5 `bf3af54a...`.

## Residual
Titjob peça entre os seios ainda não lê (tronco/coxa dele no centro), rosto dela parcial atrás do cabelo dele, perna longa; amazon indicador apontando e massa dele embaixo; ride ele sem rosto/braço legível e peça não lê no contato; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia segue. Sem prova no S25, 0.1 aberto.
