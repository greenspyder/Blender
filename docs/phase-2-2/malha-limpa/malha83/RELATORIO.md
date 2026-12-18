# malha83 — titjob coxa dele desce, tronco menos emaciado, franja fecha crescente

Base `753df4fb` (malha82), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas); folha interna em `~/workspace/scratch/malha83-2026-12-18/folha_ref_base_final.jpg` (base × final, titjob/blow/amazon/ride, retrato 720×1280, mesma câmera).

## Pesquisa
Staging de dois personagens = silhueta legível, negative space e quebra de tangentes: contornos paralelos/encostados achatam a profundidade e fundem os corpos; abrir janela entre massas antes do detalhe — sarahclaritystudios.com/chapter-4-pose-readability-and-tangents/. Franja em clumps desiguais com gaps sobre os olhos mantém a expressão — cv.cm/en/reference/m-bangs/. Leitura da folha malha82: a perna em L virou barra horizontal da coxa dele sobre os seios dela (tangente paralela ao tronco dela), fechando o centro alto. Rota nova: descer a coxa (diagonal), não afinar/afastar ele. Encenação/forma assada, sem remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes renderizadas/lidas no Godot real
- A coxa pitch +0,55→+0,38, canela −0,70→−0,52: barra desce, centro abaixo do seio abre, pé no banco — ganho modesto.
- B coxa pitch +0,22, canela −0,38: coxa diagonal legível, seios e ponta da peça mais livres acima dela, canela vertical com pé no banco — ganho claro.
- C B + bake: franja fecha o crescente pálido de escalpo (`FRINGE_H` 0,058→0,060, `LAYER_HM` 2,85→3,00), olho `EYE_Y` 1,16→1,19, blush `EDGE` 0,054/`CURVE` 0,120. Olho semicerrado visível, crescente menor — ganho modesto e limpo.
- **D final** = C + runtime: tronco/ombro dele 0,58→0,62 (menos emaciado, a descida da coxa compensa a janela); amazon curl dela 2,80/2,95/2,65 (dedos menos apontando, indicador ainda aponta). Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha83; GLB sem envs reproduz o final por md5 `5b21836a...`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 49.041 px, blow funda 5.707 / rasa 6.797, amazon 9.360, ride 496, base 211, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto
Titjob ponta da peça entre os seios lê e a coxa não é mais barra sobre eles, mas tronco/braço dele ainda fecham o centro alto à direita; amazon indicador ainda apontando (curl saturou) e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto com crescente pálido pequeno no topo, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão alta da titjob (braço/tronco dele × peça) por rota nova ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
