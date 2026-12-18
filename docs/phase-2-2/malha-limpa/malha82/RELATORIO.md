# malha82 — titjob perna dele em L, tronco menos emaciado, franja fecha escalpo

Base `efd0eafd` (malha81), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas); folha interna em `~/workspace/scratch/malha82-2026-12-18/folha_ref_base_final.jpg` (base × final, titjob/blow/amazon/ride, retrato 720×1280, mesma câmera).

## Pesquisa
Staging de dois personagens = zonas de tela/silhuetas distintas, limite de oclusão e negative space entre os corpos; forma secundária não cobre zona primária (rosto/seios) — magicboat.net/mobile/en/blog/ai-short-drama-character-blocking, bouncingballacademy.net/resources/staging.html, seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette/. Afinar/afastar ele saturou (malha77–81); a rota nova é a forma da perna dele: diagonal vira L (coxa horizontal, canela vertical, pé no banco), abrindo o centro sem emagrecer ninguém. Encenação/forma assada, sem remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes renderizadas/lidas no Godot real
- A coxa dele pitch +0,35: canela mais vertical, pé no banco, centro abre um pouco — insuficiente.
- B coxa pitch +0,55 + canela −0,70: perna em L legível, centro abaixo do seio abre, ponta rosa da peça visível — ganho claro.
- C B + bake: franja fecha o crescente pálido de escalpo (`FRINGE_H` 0,056→0,058, `LAYER_HM` 2,70→2,85), olho `EYE_Y` 1,13→1,16, blush `EDGE` 0,052/`CURVE` 0,125. Olho semicerrado visível, crescente menor — ganho modesto e limpo.
- **D final** = C + runtime: tronco/ombro dele 0,52→0,58 (menos emaciado, a perna em L compensa a janela); amazon curl dela 2,65/2,80/2,50 (dedos menos apontando, indicador ainda aponta). Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha82; GLB sem envs reproduz o final por md5 `8f2515a9...`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 81.522 px, blow funda 8.436 / rasa 10.251, amazon 11.209, ride 315, base 235, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto
Titjob ponta da peça entre os seios lê, mas tronco dele ainda fecha o centro alto; amazon indicador ainda apontando (curl saturou) e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto com crescente pálido pequeno no topo, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão alta da titjob (tronco dele × peça) por rota nova ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
