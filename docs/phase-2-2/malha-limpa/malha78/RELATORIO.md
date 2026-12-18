# malha78 — titjob posição dela/encosto, franja mais baixa

Base `366be124` (malha77). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da folha malha77 (quadro inteiro)
Titjob: massa diagonal dele fechando o centro — rosto dela parcial atrás
do ombro/cabelo dele, peça entre os seios sem ler, mesa/assento em
primeiro plano à direita. Blow: franja domo em clumps ainda alta, olho
semicerrado visível, blush largo. Amazon: indicador apontando/garra.
Ride: ele sem rosto/braço legível, oval tênue de blush no perfil.

## Pesquisa/causa
Staging de dois personagens = zonas de tela/silhuetas distintas, limite
de oclusão e negative space; forma secundária não cobre zona primária
(rosto/seios) — magicboat.net/mobile/en/blog/ai-short-drama-character-blocking,
sarahclaritystudios.com/chapter-4-pose-readability-and-tangents,
seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette.
Afinar ele saturou na malha77 (sinal de parada, critério malha×remendo);
a rota nova é posição: ela inclina o tronco para fora da massa dele,
o corpo dele afasta com a peça fixa na mira e a cadeira acompanha.
Encenação/forma assada, sem remendo novo; contato segue runtime, sem
aperto inicial na titjob.

## Variantes (Godot real, retrato 720×1280, funda+rasa)
- A afastamento dele (`BODY_SEP` titjob +0,07/0/+0,05, peça frac 0):
  olho/choker/seio dela aparecem — ganho modesto.
- B A + tronco dela inclina 0,07×3 (spine.001–003, gravado no
  `_base_pose` para o drive não apagar; joelhos/quadril parados, peça
  mira nos seios e acompanha): rosto de perfil, olho, choker e seio
  legíveis à esquerda da massa dele — ganho claro.
- C B + cadeira dele acompanha o afastamento e encosto mais baixo
  (topo 1,59→1,47): assento segue sob a pelve, mesa sai do primeiro
  plano — ganho modesto e limpo.
- D C + bake (franja `FRINGE_H` 0,070→0,064, `LAYER_HM` 2,20→2,30,
  `NOTCH` 0,010→0,009, `FRINGE_DROP` −0,009→−0,008; olho `EYE_Y`
  1,17→1,14; blush `EDGE` 0,060→0,056/`CURVE` 0,105→0,115) + amazon
  curl 2,05/2,20/1,90: topo mais baixo sem buraco de escalpo, olho
  semicerrado visível, dedos menos apontando.
- **E final** = D + lean dela 0,07→0,10×3: rosto/olho dela mais
  legíveis e a ponta rosa da peça aparece junto à mão/seio, sem
  quebrar a pose. Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha78; GLB sem envs reproduz o
final por md5 `cbd9f517...`. Renders/variantes/folha em
`~/workspace/scratch/malha78-2026-12-18/`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10:
titjob 322.510 px (posição move o quadro), blow funda 6.102 / rasa
7.071, amazon 8.742, ride 474, base 892, opening 0. PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto
Titjob peça entre os seios ainda lê pouco (tronco/perna dele no
centro), rosto dela legível mas parcial; amazon indicador ainda
apontando e massa dele embaixo; ride ele sem rosto/braço legível,
peça não lê no contato e resta oval tênue de blush; franja domo alto,
olho desenho planar na malha, blush localizado, mancha da coxa na
opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue
sem parar, próximo agente na oclusão central da titjob (perna dele ×
peça) ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
