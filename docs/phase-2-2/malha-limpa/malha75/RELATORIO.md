# malha75 — titjob janela maior, franja mais baixa, blush abraçando

Base: `8a9c5cd3` (malha74). Cadeia da noite, local custo zero. Prints guardados pro pacote final (folha em `~/workspace/scratch/malha75-2026-12-18/folha_ref_base_final.jpg`, base em cima × final embaixo: titjob/blow funda/amazon/ride, retrato 720×1280).

## Pesquisa

Staging de dois personagens = zonas de tela/silhuetas distintas, limite de oclusão e negative space entre os corpos; forma secundária não cobre zona primária (rosto/seios), e a ação precisa ler na silhueta antes do detalhe (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; bouncingballacademy.net/resources/staging.html). Franja anime em clumps desiguais com gaps acima de cada olho mantém a expressão visível (cv.cm/en/reference/m-bangs). Encenação/forma assada, sem remendo novo; contato segue runtime, titjob sem aperto inicial.

## Leitura da base (quadro inteiro)

Titjob: tronco/braço diagonal dele fechando o centro, rosto dela parcial atrás do ombro/cabelo dele, peça entre os seios sem ler. Blow: franja domo em clumps, olho semicerrado visível, blush largo. Amazon: mãos dela apontando, massa dele embaixo. Ride: oval tênue de blush na borda da bochecha no perfil, ele sem rosto/braço legível.

## Variantes renderizadas/lidas no Godot real

- A bake: franja mais baixa/chata (`FRINGE_H` 0,088→0,082, `LAYER_HM` 1,90→2,00, `NOTCH` 0,016→0,013, `FRINGE_DROP` −0,018→−0,014), olho um passo atrás (`EYE_Y` 1,32→1,26), blush abraçando mais (`BLUSH_EDGE` 0,076→0,070, `BLUSH_CURVE` 0,075→0,085). Topo da franja mais baixo sem buraco de escalpo, olho semicerrado visível — ganho modesto e limpo.
- B A + runtime titjob: braço dele fino 0,86/0,58, tronco/ombro 0,50→0,44, coxa 0,70→0,66, reclina 0,72→0,80×3 + lean −0,46→−0,52×3 (pelve/peça intactos); amazon curl 1,60/1,75/1,45. Tronco dele mais estreito/reclinado, choker/seio dela mais visíveis, dedos menos apontando — ganho modesto e limpo.
- C B + câmera titjob (−1,60/1,78/1,62, mira 1,10): mesa domina a direita e o rosto dela segue parcial — câmera rejeitada e revertida, cuidado com o feio.
- D final = B, câmera da malha73. Nenhuma variante feia/engraçada entrou.

## Aplicado

- `bake_rosto_glb.py` defaults = malha75; GLB sem envs reproduz o final por md5 `a1b8ccb5...`.
- `pose_stage_core.gd`: titjob braço/tronco/coxa finos, reclina/lean; amazon curl.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 37.784 px, blow funda 7.966 / rasa 8.299, amazon 8.643, ride 1.386, base 2.158, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`; 0 `SCRIPT ERROR`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/braço dele no centro), rosto dela parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão central da titjob ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
