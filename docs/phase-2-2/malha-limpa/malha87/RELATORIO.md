# malha87 — titjob pernas assimétricas, tronco menos emaciado

Base `6266a632` (malha86). Pesquisa: staging de dois personagens = zonas
de tela/silhuetas distintas, limite de oclusão e negative space; forma
secundária não cobre zona primária (rosto/seios) —
https://www.magicboat.net/mobile/en/blog/ai-short-drama-character-blocking ,
https://sarahclaritystudios.com/chapter-4-pose-readability-and-tangents/ .
Afinar/afastar ele, encolher a mesa e mirar nela saturaram (malha77–86);
a rota nova é quebrar a tangente da barra diagonal das pernas dele com
assimetria, devolvendo espessura ao tronco. Encenação/forma assada, sem
remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes (Godot real, retrato 720×1280, funda+rasa)
- A pernas assimétricas (pitch coxa L 0,02/R 0,38, canela L −0,20/R −0,50):
  barra diagonal quebra, pé segue no banco — ganho modesto.
- B A + yaw assimétrico (L 0,78/R −0,34): pé pendurado fora do banco —
  rejeitada, cuidado com o feio.
- C A + bake franja fecha crescente de escalpo (`FRINGE_H` 0,068,
  `LAYER_HM` 3,60), olho `EYE_Y` 1,31, blush `EDGE` 0,062/`CURVE` 0,100;
  tronco/ombro dele 0,74→0,78 (menos emaciado, a assimetria compensa a
  janela) — ganho modesto e limpo.
- D C + câmera titjob (−1,30/1,66/1,90, mira z −0,22): par menor, sem
  ganho claro — rejeitada e revertida.
- **Final = C**, câmera da malha86. Nenhuma variante feia/engraçada entrou.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10:
titjob 49.394 px, blow funda 6.744 / rasa 7.041, amazon 2.260,
ride 1.361, base 192, opening 0. PASS: `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`.
Defaults do `bake_rosto_glb.py` = malha87; GLB sem envs reproduz o final
por md5 (conferido no check).

## Residual honesto
Titjob rosto frontal e haste entre os seios legíveis, barra diagonal
quebrada, mas tronco/coxa dele ainda fecham o centro à direita; amazon
indicador ainda apontando (curl saturou) e massa dele embaixo; ride ele
sem rosto/braço legível, peça não lê no contato e resta oval tênue de
blush; franja domo alto com crescente pálido pequeno no topo, olho
desenho planar na malha, blush localizado, mancha da coxa na opening.
Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar,
próximo agente no centro direito da titjob por rota nova ou olho/franja
na fonte. Sem prova no S25, 0.1 aberto. Prints guardados pro pacote final.
