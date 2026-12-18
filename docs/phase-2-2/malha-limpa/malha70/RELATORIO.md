# malha70 — titjob yaw do tronco dele, olho/franja/blush

Base `bed41a64` (malha69), ponta conferida por `ls-remote`. Prints
guardados pro pacote final (ordem de Lucas).

## Pesquisa

Staging de dois personagens: silhueta legível, negative space e
separação dos corpos antes do detalhe; sobrepor os dois vira uma
massa só e a ação some (bouncingballacademy.net/resources/staging.html;
seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette/).
Aplicado como encenação dele (yaw/ombro/câmera), sem remendo novo;
contato segue runtime, titjob sem aperto inicial.

## Leitura da base

Titjob: tronco dele em massa diagonal fechando o centro — rosto dela
atrás do cabelo/tronco dele, peça entre os seios sem ler. Amazon
apontando, ride massa dele à direita, franja domo alto, olho planar.

## Variantes (Godot real, retrato 720x1280)

- A ombro/tronco alto dele finos (`DEF-spine.004/.005` e
  `DEF-shoulder.L/R` entram no thin 0,78): massa do ombro um pouco
  menor, leitura quase igual sozinha.
- B yaw da coluna dele +0,16x3: tronco gira pra cima dela, rosto
  some mais — rejeitada.
- C yaw -0,16x3: tronco em perfil mais estreito, bochecha/choker e
  contorno do seio dela mais visíveis — ganho modesto.
- D câmera baixa/frontal (-2,00/1,50/1,20, mira 1,10): par menor,
  topo vazio, peça segue escondida — rejeitada e revertida.
- E bake olho/franja/blush (EYE_Y 1,56, NOTCH 0,032, BLUSH_A 0,28,
  FRINGE_DROP -0,034) + curl amazon 0,90/1,05/0,80: olho menos alto,
  franja menos pente, blush mais macio; indicador amazon segue
  apontando — ganho modesto e limpo.
- F yaw -0,22x3: janela abre mais, mas ombro/pescoço dele apontam —
  rejeitada, cuidado com o feio.
- G final = A+C+E com yaw -0,19x3 + câmera um passo mais frontal
  (-2,10/1,60/1,05, mira 1,07): olho/choker/seio/braço dela mais
  legíveis, tronco dele mais estreito, par inteiro e mesa menos
  dominante. Nenhuma variante feia/engraçada entrou.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,4 mm / lateral 9,4 mm. Diff final x base >10: titjob
218.383 px (câmera move o quadro), blow funda 6.726 / rasa 6.578,
amazon 4.457, ride 315, opening 0, base 618.

Defaults do `bake_rosto_glb.py` = malha70; GLB sem envs reproduz o
final por md5 `6ba01f9a...` (conferido na rodada). PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto

Titjob peça entre os seios ainda não lê (tronco/braço dele no
centro), rosto dela parcial atrás do cabelo/tronco dele; amazon
apontando e massa dele embaixo; ride ele sem rosto/braço legível e
peça não lê no contato; franja domo alto, olho desenho planar na
malha, blush localizado, mancha da coxa na opening. Diferença
ref x jogo ainda reconhecível — cadeia da noite segue sem parar,
próximo agente na oclusão central da titjob ou olho/franja na fonte.
Sem prova no S25, 0.1 aberto.
