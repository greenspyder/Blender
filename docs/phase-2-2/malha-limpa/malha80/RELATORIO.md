# malha80 — titjob posição/perna/câmera, franja mais baixa

Base `493742d4` (malha79). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da folha malha79 (quadro inteiro)
Titjob: rosto/seio dela legíveis à esquerda e ponta rosa da peça
aparece, mas tronco/perna dele ainda fecham o centro e a peça entre
os seios lê pouco; mesa em primeiro plano à direita. Blow: franja
domo em clumps ainda alta com falhas pálidas de escalpo no topo,
olho semicerrado visível, blush largo. Amazon: indicador apontando.
Ride: ele sem rosto/braço legível, oval tênue de blush no perfil.

## Pesquisa/causa
Staging de dois personagens = zonas de tela/silhuetas distintas,
limite de oclusão e negative space entre os corpos; forma secundária
não cobre zona primária (rosto/seios) —
magicboat.net/mobile/en/blog/ai-short-drama-character-blocking,
bouncingballacademy.net/resources/staging.html,
seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette.
Franja anime em clumps desiguais com gaps sobre os olhos mantém a
expressão — cv.cm/en/reference/m-bangs. Encenação/forma assada, sem
remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes (Godot real, retrato 720×1280, funda+rasa)
- A tronco dela inclina 0,13→0,16×3 + corpo dele afasta
  +0,10/+0,07→+0,12/+0,09 (peça fixa na mira, cadeira acompanha):
  rosto/choker/seio dela mais separados da massa dele — ganho modesto.
- B A + perna dele abre mais (yaw ±0,44→±0,48, canela −0,38→−0,41):
  centro abre um pouco mais, pé segue no apoio — ganho modesto e limpo.
- C B + bake (franja `FRINGE_H` 0,058→0,052, `LAYER_HM` 2,40→2,50,
  `NOTCH` 0,008→0,007, `FRINGE_DROP` −0,007→−0,006; olho `EYE_Y`
  1,12→1,10; blush `EDGE` 0,052→0,048/`CURVE` 0,125→0,135) +
  amazon curl 2,35/2,50/2,20: topo mais baixo sem buraco novo de
  escalpo, olho semicerrado visível, dedos menos apontando.
- **D final** = C + câmera titjob (−1,76/1,72/1,42, mira 1,10):
  par maior no quadro, rosto/seio/ponta dela mais frontais e
  legíveis, mesa menos dominante. Nenhuma variante feia/engraçada
  entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha80; GLB sem envs reproduz o
final por md5 `5afe8cd6...`. Renders/variantes/folha em
`~/workspace/scratch/malha80-2026-12-18/`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10:
titjob 211.869 px (posição/câmera movem o quadro), blow funda 6.359 /
rasa 6.696, amazon 9.340, ride 379, base 967, opening 0. PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto
Titjob peça entre os seios ainda lê pouco (tronco/perna dele no
centro), rosto dela legível mas parcial; amazon indicador ainda
apontando e massa dele embaixo; ride ele sem rosto/braço legível,
peça não lê no contato e resta oval tênue de blush; franja domo
alto com falhas de escalpo no topo, olho desenho planar na malha,
blush localizado, mancha da coxa na opening. Diferença ref×jogo
ainda reconhecível — cadeia da noite segue sem parar, próximo agente
na oclusão central da titjob ou olho/franja na fonte. Sem prova no
S25, 0.1 aberto.
