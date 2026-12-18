# malha77 — titjob tronco dele menos emaciado, câmera mais lateral, franja mais baixa

Base `9bc2d9ef` (malha76). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da folha malha76 (quadro inteiro)
Titjob: tronco dele fino 0,40 lia massa diagonal emaciada fechando o centro —
rosto dela parcial atrás do ombro/cabelo dele, peça entre os seios sem ler.
Blow: franja domo em clumps ainda alta, olho semicerrado visível, blush largo.
Amazon: indicador apontando/garra. Ride: ele sem rosto/braço legível, oval
tênue de blush na borda da bochecha.

## Pesquisa/causa
Staging de dois personagens = zonas de tela/silhuetas distintas, limite de
oclusão e negative space; forma secundária não cobre zona primária
(rosto/seios) — magicboat.net, bouncingballacademy.net (citados nas rodadas
anteriores). Afinar o tronco dele até 0,40 saturou: residual repetido e
leitura emaciada = sinal de parada da rota (critério malha×remendo); a janela
central passa a vir de reclina/lean + câmera, devolvendo espessura a ele.
Encenação/forma assada, sem remendo novo; contato segue runtime, sem aperto
inicial na titjob.

## Variantes (Godot real, retrato 720×1280, funda+rasa)
- A bake: franja mais baixa/chata (`FRINGE_H` 0,076→0,070, `LAYER_HM`
  2,10→2,20, `NOTCH` 0,011→0,010, `FRINGE_DROP` −0,011→−0,009), olho um
  passo atrás (`EYE_Y` 1,21→1,17), blush abraçando mais (`BLUSH_EDGE`
  0,065→0,060, `BLUSH_CURVE` 0,095→0,105). Topo mais baixo sem buraco de
  escalpo, olho semicerrado visível, oval de blush no perfil da ride menor —
  ganho modesto e limpo.
- B A + runtime: titjob tronco/ombro dele 0,40→0,52, coxa 0,62→0,68, braço
  0,80/0,53→0,86/0,58, reclina 0,88→0,96×3 + lean −0,58→−0,64×3
  (pelve/peça intactos); amazon curl 1,90/2,05/1,75. Tronco dele menos
  emaciado sem fechar mais a janela; choker/seio dela seguem visíveis.
- C B + câmera titjob (−1,75/1,72/1,45 → −1,90/1,64/1,28): par maior no
  quadro, mesa menos dominante, choker/borda do rosto dela mais visíveis —
  ganho modesto e limpo.
- **D final = C.** Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha77; GLB sem envs reproduz o final por
md5 `7421190c...`. Renders/variantes/folha em
`~/workspace/scratch/malha77-2026-12-18/`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride
92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 264.537 px
(câmera move o quadro), blow funda 7.047 / rasa 8.322, amazon 9.477, ride
933, base 1.364, opening 0. PASS: `blow_grossa_xray` (FAILURES 0),
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`.

## Residual honesto
Titjob peça entre os seios ainda não lê (tronco dele no centro), rosto dela
parcial atrás do ombro/cabelo dele; amazon indicador ainda apontando e massa
dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e
resta oval tênue de blush; franja domo alto, olho desenho planar na malha,
blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda
reconhecível — cadeia da noite segue sem parar, próximo agente na oclusão
central da titjob (rota nova: posição dela/encosto, não afinar ele) ou
olho/franja na fonte. Sem prova no S25, 0.1 aberto.
