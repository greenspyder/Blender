# malha72 — blush sem disco no perfil, titjob janela maior, amazon curl

Base: `8bdb6cbf` (malha71). Cadeia da noite, local custo zero. Prints guardados pro pacote final (folha em `~/workspace/scratch/malha72-2026-12-18/folha_ref_base_final.jpg`, base em cima × final embaixo: titjob/blow funda/amazon/ride, retrato 720×1280).

## Pesquisa

Staging de dois personagens = zonas de tela e silhuetas distintas com limite de oclusão; forma secundária não cobre zona primária (rosto/seios), negative space entre os corpos antes do detalhe (magicboat.net/mobile/en/blog/ai-short-drama-character-blocking; sarahclaritystudios.com/chapter-4-pose-readability-and-tangents). Encenação/forma assada, sem remendo novo; contato segue runtime, titjob sem aperto inicial.

## Leitura da base (quadro inteiro)

Ride: disco de blush escuro flutuando à esquerda do rosto no perfil. Titjob: tronco diagonal dele fechando o centro, rosto dela atrás do ombro dele, peça entre os seios sem ler. Amazon: mãos dela apontando. Blow: franja domo em clumps, olho semicerrado visível, blush largo.

## Variantes renderizadas/lidas no Godot real

- A blush abraçando (EDGE 0,100/CURVE 0,040/X 1,55/A 0,30): disco menor no perfil, ainda flutuando — insuficiente.
- B blush mais abraçado (EDGE 0,088/CURVE 0,055/X 1,40/A 0,32) + olho/franja um passo atrás (EYE_Y 1,44/NOTCH 0,024/DROP −0,026): disco quase some no perfil da ride, blow segue rosa largo — ganho claro.
- C B + runtime: tronco/ombro dele finos 0,62 (coxa 0,74), reclina 0,56×3 + lean −0,34×3 só na titjob; amazon curl dela 1,15/1,30/1,00. Janela central maior, tronco/seio dela mais visíveis, dedos menos apontando — ganho modesto e limpo.
- D final = C + câmera titjob (−1,90/1,66/1,30): choker/borda do rosto dela mais visíveis, par inteiro. Nenhuma variante feia/engraçada entrou.

## Aplicado

- `bake_rosto_glb.py` defaults = malha72; GLB sem envs reproduz o final por md5 `d618f01a...`.
- `pose_stage_core.gd`: titjob reclina/lean/fino; amazon curl.
- `hibana_titjob.gd`: CAMERA_EYE (−1,90/1,66/1,30).

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 278.775 px (câmera move o quadro), blow funda 11.447 / rasa 11.888, amazon 7.259, ride 3.719, opening 0, base 5.025. Testes mínimos da área mexida rodados antes do push (ver log da rodada).

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco dele no centro), rosto dela parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível e peça não lê no contato, disco de blush quase some mas resta oval tênue na borda da bochecha; franja domo alto, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão central da titjob ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
