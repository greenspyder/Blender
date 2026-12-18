# malha74 — titjob janela maior, franja mais baixa, blush abraçando

Base: `98e74e02` (malha73). Cadeia da noite, local custo zero. Prints guardados pro pacote final (folha em `~/workspace/scratch/malha74-2026-12-18/folha_ref_base_final.jpg`, base em cima × final embaixo: titjob/blow funda/amazon/ride, retrato 720×1280).

## Pesquisa

Staging de dois personagens = zonas de tela/silhuetas distintas, limite de oclusão e negative space entre os corpos; forma secundária não cobre zona primária (rosto/seios), e a ação precisa ler na silhueta antes do detalhe (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette). Encenação/forma assada, sem remendo novo; contato segue runtime, titjob sem aperto inicial.

## Leitura da base (quadro inteiro)

Titjob: tronco/braço diagonal dele fechando o centro, rosto dela parcial atrás do ombro/cabelo dele, peça entre os seios sem ler. Blow: franja domo em clumps, olho semicerrado visível, blush largo. Amazon: mãos dela apontando, massa dele embaixo. Ride: oval tênue de blush na borda da bochecha no perfil, ele sem rosto/braço legível.

## Variantes renderizadas/lidas no Godot real

- A bake: franja mais baixa/chata (`FRINGE_H` 0,094→0,088, `LAYER_HM` 1,80→1,90, `NOTCH` 0,020→0,016, `FRINGE_DROP` −0,022→−0,018), olho um passo atrás (`EYE_Y` 1,38→1,32), blush abraçando mais (`BLUSH_EDGE` 0,082→0,076, `BLUSH_CURVE` 0,065→0,075). Topo da franja mais baixo sem buraco de escalpo, olho semicerrado visível — ganho modesto e limpo.
- B A + runtime titjob: braço dele fino 0,92/0,64, tronco/ombro 0,56→0,50, coxa 0,74→0,70, reclina 0,64→0,72×3 + lean −0,40→−0,46×3 (pelve/peça intactos). Tronco dele mais estreito/reclinado, choker/seio dela mais visíveis, sem deslocamento novo — ganho modesto e limpo.
- C B + câmera titjob (−1,65/1,68/1,55) + amazon curl 1,45/1,60/1,30: câmera sem ganho claro sobre B (rosto dela segue parcial, massa dele no centro) — câmera rejeitada e revertida; curl da amazon mantido, dedos menos apontando.
- D final = B + curl da amazon de C, câmera da malha73. Nenhuma variante feia/engraçada entrou.

## Aplicado

- `bake_rosto_glb.py` defaults = malha74; GLB sem envs reproduz o final por md5 `f99b83d9...`.
- `pose_stage_core.gd`: titjob braço/tronco/coxa finos, reclina/lean; amazon curl.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 39.768 px, blow funda 8.313 / rasa 8.449, amazon 7.656, ride 1.407, base 2.194, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`; 0 `SCRIPT ERROR`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/braço dele no centro), rosto dela parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão central da titjob ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
