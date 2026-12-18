# malha86 — titjob centro direito por rota nova (mira nela + prop claro)

Base `d8ac2476` (malha85). Pesquisa: staging de dois personagens =
zonas de tela/silhuetas distintas, limite de oclusão e negative
space; forma secundária não cobre zona primária (rosto/seios) —
bouncingballacademy.net/resources/staging.html,
sarahclaritystudios.com/chapter-3-group-shots-and-lineup-spacing/.
Afinar/afastar ele e encolher a mesa saturaram (malha77–85); a rota
nova é enquadramento: mirar nela corta mesa/massa dele à direita, e
o prop em tom neutro claro funde no chão sem competir com o par
(hierarquia visual). Encenação/forma assada, sem remendo novo;
contato segue runtime, sem aperto inicial na titjob.

## Variantes (Godot real, retrato 720×1280, mesma câmera)

- A mira nela (`CAMERA_LOOK` z 0→-0,18): ela centra, mesa/massa dele
  cortam à direita — ganho modesto.
- B câmera mais frontal (-1,02/1,60/2,08, mira z -0,12): quase igual
  a A, mesa segue — não entrou.
- C A + prop claro neutro (0,42/0,36/0,31): mesa funde no chão,
  apoio segue legível sob joelhos/pés — ganho claro.
- D C + bake franja fecha crescente de escalpo (`FRINGE_H` 0,066,
  `LAYER_HM` 3,45), olho `EYE_Y` 1,28, blush `EDGE` 0,060/
  `CURVE` 0,105 — ganho modesto e limpo.
- **E final** = D + tronco/ombro dele 0,70→0,74 (menos emaciado,
  mira/prop compensam a janela); amazon curl dela 3,25/3,40/3,10.
  Nenhuma variante feia/engraçada entrou.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base
>10: titjob 532.452 px (mira/prop movem o quadro), blow funda
6.485 / rasa 6.796, amazon 10.097, ride 1.171, base 184,
opening 0. Defaults do `bake_rosto_glb.py` = malha86; GLB sem envs
reproduz o final por md5 (conferido na rodada).

## Residual honesto

Titjob rosto frontal e haste entre os seios legíveis, mesa fora da
competição, mas tronco/coxa dele ainda fecham o centro à direita;
amazon indicador ainda apontando (curl saturou) e massa dele
embaixo; ride ele sem rosto/braço legível, peça não lê no contato
e resta oval tênue de blush; franja domo alto com crescente pálido
pequeno no topo, olho desenho planar na malha, blush localizado,
mancha da coxa na opening. Diferença ref×jogo ainda reconhecível —
cadeia da noite segue sem parar, próximo agente no centro direito
da titjob por rota nova ou olho/franja na fonte.
