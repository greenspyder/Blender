# malha79 — titjob perna/posição/câmera, franja mais baixa

Base `9e8dfcf3` (malha78). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da folha malha78 (quadro inteiro)
Titjob: rosto/seio dela legíveis à esquerda, mas tronco/perna dele
ainda fecham o centro e a peça entre os seios lê pouco; mesa em
primeiro plano à direita. Blow: franja domo em clumps ainda alta,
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
- A perna dele abre mais sozinha (yaw ±0,46, canela −0,40): leitura
  quase igual — insuficiente sozinha.
- B tronco dela inclina 0,10→0,13×3 + corpo dele afasta
  +0,07/+0,05→+0,10/+0,07 (peça fixa na mira, cadeira acompanha):
  rosto/seio dela mais separados da massa dele, ponta rosa da peça
  mais visível — ganho claro.
- C B + perna dele moderada (yaw ±0,44, canela −0,38): centro abre
  um pouco mais, pé segue no apoio — ganho modesto e limpo.
- D C + bake (franja `FRINGE_H` 0,064→0,058, `LAYER_HM` 2,30→2,40,
  `NOTCH` 0,009→0,008, `FRINGE_DROP` −0,008→−0,007; olho `EYE_Y`
  1,14→1,12; blush `EDGE` 0,056→0,052/`CURVE` 0,115→0,125) +
  amazon curl 2,20/2,35/2,05: topo mais baixo sem buraco de
  escalpo, olho semicerrado visível, dedos menos apontando.
- **E final** = D + câmera titjob (−1,82/1,68/1,36, mira 1,09):
  rosto/seio/ponta dela mais frontais e legíveis, par inteiro.
  Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha79; GLB sem envs reproduz o
final por md5 `104b913d...`. Renders/variantes/folha em
`~/workspace/scratch/malha79-2026-12-18/`. Quota de disco estourou no
primeiro bake — limpei GLBs base/candidatos regeneráveis de scratch
antigo, folhas/relatórios preservados.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10:
titjob 273.686 px (posição/câmera movem o quadro), blow funda 6.599 /
rasa 7.482, amazon 8.798, ride 520, base 759, opening 0. PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto
Titjob peça entre os seios ainda lê pouco (tronco/perna dele no
centro), rosto dela legível mas parcial; amazon indicador ainda
apontando e massa dele embaixo; ride ele sem rosto/braço legível,
peça não lê no contato e resta oval tênue de blush; franja domo
alto, olho desenho planar na malha, blush localizado, mancha da
coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da
noite segue sem parar, próximo agente na oclusão central da titjob
ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
