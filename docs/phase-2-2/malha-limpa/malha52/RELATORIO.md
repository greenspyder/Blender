# malha52 — franja folha mais baixa, mecha cheia/orelha, olho/blush/bico, tronco/espinho (2026-12-18)

Base `1a215a17` (malha51). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha52-2026-12-18/`
(`base_1a215a17`, `candA_franja`, `candB_mecha`, `candC_olho_blush`,
`candD_bico`, `candE_combo`, `candF_final`, cmpABCD/cmpE/cmpF, folha).

## Pesquisa/rota
Cabelo anime: franja é a camada superior; mechas laterais em frente às
orelhas emolduram o rosto e ficam atrás da franja; clumps de larguras/
comprimentos desiguais leem melhor que pente uniforme
(https://www.skillshare.com/en/classes/how-to-draw-female-hairstyles-anime-and-manga-basics/471904377,
https://www.clipstudio.net/how-to-draw/archives/171638). Leitura da folha
malha51: franja em 5 clumps ainda alta, fenda pálida entre as mechas split
à direita (gaps alpha `LOCK_GAP/GAP2`), olho pequeno sob as pontas, blush
localizado. Rota na forma da fonte, sem remendo novo: folha da franja
6 mm mais baixa com a camada traseira mais alta compensando o escalpo
(baixar sem compensar já abriu buraco nas malha42/44); gaps alpha da mecha
fechados e mecha mais cheia/longa cobrindo a orelha. Contato segue runtime.

## Variantes renderizadas/lidas no Godot real (funda+rasa, mesma câmera)
- A franja (`FRINGE_H=0,128`, `LAYER_HM=1,36`, `TIP=0,027`,
  `FRINGE_FLAT=0,034`): topo mais baixo/chato, sem buraco de escalpo,
  olho visível — ganho.
- B mecha/orelha (`LOCK_HALFW=0,062`, `LOCK_TAPER=0,52`,
  `LOCK_GAP=0,18`, `LOCK_GAP2=0,12`, `LOCK_CX=0,118`, `LOCK_LEN=0,186`):
  mecha cheia, fenda pálida da orelha menor, ponta menos lâmina — ganho.
- C olho/blush (`EYE_X=1,50/Y=1,10/IRIS=1,12`,
  `BLUSH_X=2,35/Y=1,55/A=0,22/POW=0,45`): olho maior semicerrado,
  blush rosa mais largo e macio — ganho modesto.
- D bico (`AREOLA_R=0,064`, `NIP_GR=0,050`): bico/aréola na fonte um
  pouco mais legíveis na paisagem, sem mancha.
- E combo A+B+C+D: franja mais baixa sem buraco, mecha cheia cobrindo
  melhor a orelha, olho/blush melhores — ganho claro, nenhum buraco novo.
- F final E + runtime (`TORSO_YAW=0,40`, ORG 0,36, comissura
  −0,070/centro 0,80): tronco mais de frente, espinho rosa menor.
  Nenhuma variante feia/engraçada entrou.

## Bake reprodutível/refatoração
Defaults de `bake_rosto_glb.py` = malha52. Base malha51 reproduzida por
md5 (`ab4b550e...`) antes de mexer; GLB final sem envs md5
`0e509367...`, igual ao `candF_final`.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 80.912 px funda / 81.405 px rasa / 61.015 px
paisagem. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Franja em 5 clumps mais baixa, mas ainda alta vs ref; mecha cheia ainda
com ponta fina e fenda pálida da orelha menor; olho desenho planar na
malha; blush largo ainda localizado; bico/aréola na fonte pequenos na
paisagem; tronco diagonal leve; espinho rosa menor no contato
(runtime). Diferença ref×jogo ainda reconhecível — cadeia da noite
segue sem parar.
