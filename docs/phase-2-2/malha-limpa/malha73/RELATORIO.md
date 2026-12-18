# malha73 — titjob janela maior, franja mais baixa, blush abraçando

Base: `cc73ffc4` (malha72). Cadeia da noite, local custo zero. Prints guardados pro pacote final (folha em `~/workspace/scratch/malha73-2026-12-18/folha_ref_base_final.jpg`, base em cima × final embaixo: titjob/blow funda/amazon/ride, retrato 720×1280).

## Pesquisa

Staging de dois personagens = zonas de tela e silhuetas distintas com limite de oclusão; forma secundária não cobre zona primária (rosto/seios), negative space entre os corpos antes do detalhe (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; sarahclaritystudios.com/chapter-4-pose-readability-and-tangents; animlog.com/learn/staging). Encenação/forma assada, sem remendo novo; contato segue runtime, titjob sem aperto inicial.

## Leitura da base (quadro inteiro)

Titjob: tronco diagonal dele fechando o centro, rosto dela parcial atrás do ombro/cabelo dele, peça entre os seios sem ler. Blow: franja domo em clumps, olho semicerrado visível, blush largo. Amazon: mãos dela apontando, massa dele embaixo. Ride: oval tênue de blush na borda da bochecha no perfil, ele sem rosto/braço legível.

## Variantes renderizadas/lidas no Godot real

- A bake: franja mais baixa/chata (`FRINGE_H` 0,100→0,094, `LAYER_HM` 1,70→1,80, `NOTCH` 0,024→0,020, `FRINGE_DROP` −0,026→−0,022), olho um passo atrás (`EYE_Y` 1,44→1,38), blush abraçando mais (`BLUSH_EDGE` 0,088→0,082, `BLUSH_CURVE` 0,055→0,065). Topo da franja mais baixo sem buraco de escalpo, olho semicerrado visível, oval de blush no perfil da ride menor — ganho modesto e limpo.
- B final = A + runtime: titjob tronco/ombro dele finos 0,62→0,56, reclina 0,56→0,64×3 + lean −0,34→−0,40×3, câmera (−1,90/1,66/1,30)→(−1,75/1,72/1,45); amazon curl dela 1,15/1,30/1,00→1,30/1,45/1,15. Par maior no quadro, tronco/seio dela mais visíveis, tronco dele mais estreito/reclinado, dedos menos apontando — ganho modesto e limpo.
- C câmera titjob frontal/alta (−1,55/1,80/1,65): encosto da cadeira domina a direita, rosto dela some — rejeitada, cuidado com o feio; revertida pra B.

## Aplicado

- `bake_rosto_glb.py` defaults = malha73; GLB sem envs reproduz o final por md5 `4fb15c03...`.
- `pose_stage_core.gd`: titjob reclina/lean/fino; amazon curl.
- `hibana_titjob.gd`: CAMERA_EYE (−1,75/1,72/1,45).

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 244.208 px (câmera move o quadro), blow funda 8.292 / rasa 8.231, amazon 6.629, ride 1.377, base 2.132, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`; 0 `SCRIPT ERROR`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/braço dele no centro), rosto dela parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão central da titjob ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.

Nota: quota de disco estourou no render da base — limpei caches `.godot` regeneráveis de worktrees velhas e GLBs candidatos de scratch, folhas/relatórios preservados.
