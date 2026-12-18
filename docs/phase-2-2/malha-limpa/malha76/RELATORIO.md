# malha76 — titjob janela maior, franja mais baixa, blush abraçando

Base: `71f4cc29` (malha75). Cadeia da noite, local custo zero. Prints guardados pro pacote final (folha em `~/workspace/scratch/malha76-2026-12-18/folha_ref_base_final.jpg`, base em cima × final embaixo: titjob/blow funda/amazon/ride, retrato 720×1280).

## Pesquisa

Staging de dois personagens = zonas de tela/silhuetas distintas, limite de oclusão e negative space entre os corpos; forma secundária não cobre zona primária (rosto/seios), e a ação precisa ler na silhueta antes do detalhe (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; bouncingballacademy.net/resources/staging.html; indiegtm.com/tools/3d-animation-blocking). Encenação/forma assada, sem remendo novo; contato segue runtime, titjob sem aperto inicial.

## Leitura da base (quadro inteiro)

Titjob: tronco/braço diagonal dele fechando o centro, rosto dela parcial atrás do ombro/cabelo dele, peça entre os seios sem ler. Blow: franja domo em clumps, olho semicerrado visível, blush largo. Amazon: mãos dela apontando, massa dele embaixo. Ride: oval tênue de blush na borda da bochecha no perfil, ele sem rosto/braço legível.

## Variantes renderizadas/lidas no Godot real

- A bake: franja mais baixa/chata (`FRINGE_H` 0,082→0,076, `LAYER_HM` 2,00→2,10, `NOTCH` 0,013→0,011, `FRINGE_DROP` −0,014→−0,011), olho um passo atrás (`EYE_Y` 1,26→1,21), blush abraçando mais (`BLUSH_EDGE` 0,070→0,065, `BLUSH_CURVE` 0,085→0,095). Topo da franja mais baixo sem buraco de escalpo, olho semicerrado visível, oval de blush no perfil da ride menor — ganho modesto e limpo.
- B A + runtime titjob: braço dele fino 0,80/0,53, tronco/ombro 0,44→0,40, coxa 0,66→0,62, reclina 0,80→0,88×3 + lean −0,52→−0,58×3 (pelve/peça intactos); amazon curl 1,75/1,90/1,60. Tronco dele mais estreito/reclinado, choker/seio dela mais visíveis, dedos menos apontando — ganho modesto e limpo.
- C B + câmera titjob (−1,68/1,76/1,52, mira 1,09): par um pouco maior, mas o rosto dela segue parcial e a peça segue sem ler — câmera sem ganho claro, rejeitada e revertida, cuidado com o feio.
- D final = B, câmera da malha73. Nenhuma variante feia/engraçada entrou.

## Aplicado

- `bake_rosto_glb.py` defaults = malha76; GLB sem envs reproduz o final por md5 `532e32be...`.
- `pose_stage_core.gd`: titjob braço/tronco/coxa finos, reclina/lean; amazon curl.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 35.244 px, blow funda 7.136 / rasa 7.679, amazon 9.111, ride 935, base 1.770, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`; 0 `SCRIPT ERROR`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/braço dele no centro), rosto dela parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão central da titjob ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
