# malha51 — franja 5 clumps baixa sem pente, mecha cheia/orelha, olho/blush/bico, tronco/espinho (2026-12-18)

Base `e6289570` (malha50). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha51-2026-12-18/`
(`base_e6289570`, `candA_franja`, `candB_mecha`, `candC_olho_blush`,
`candD_bico`, `candE_combo`, `candF_final`, cmpABCD/cmpE/cmpF, folha).

## Pesquisa/rota
Cabelo estilizado é feito de cards/clumps colocados pelo artista cuja
geometria é o cabelo visível, com seção rombica/triangular e largura/
espessura variando ao longo do card (https://arxiv.org/html/2610.40599);
clump sólido afunilado de seção achatada com flare na raiz fecha a
silhueta melhor que card fino (https://preflightlab3d.itch.io/anime-hair-budget).
Leitura da folha malha50: franja ainda alta com pontas em pente fino no
centro (6 clumps), mecha split em lâmina de ponta fina com cunha pálida
da orelha, blush localizado. Rota na forma da fonte, sem remendo novo:
menos clumps mais largos (5) com pontas mais longas e notch menor pra
franja ler baixa sem baixar a folha inteira (que abre escalpo); altura
da folha cai 7 mm compensada pela camada traseira mais alta
(`LAYER_HM` 1,30) cobrindo o escalpo. Contato segue runtime.

## Variantes renderizadas/lidas no Godot real (funda+rasa, mesma câmera)
- A franja (`CLUMPS=5`, `TIP=0,030`, `NOTCH=0,007`, `FRINGE_H=0,134`,
  `LAYER_HM=1,30`, `LAYER_DROP=0,016`): pontas baixas e largas, pente
  central sumiu, topo mais baixo, sem buraco de escalpo, olho visível —
  ganho claro.
- B mecha/orelha (`LOCK_HALFW=0,056`, `LOCK_TAPER=0,62`,
  `LOCK_LEN=0,178`, `LOCK_CX=0,122`): mecha cheia, ponta menos lâmina,
  cunha pálida da orelha menor — ganho.
- C olho/blush (`EYE_X=1,44/Y=1,06/IRIS=1,08`,
  `BLUSH_X=2,15/Y=1,45/A=0,24/POW=0,55`): olho maior semicerrado,
  blush rosa mais largo e macio, menos mancha — ganho modesto.
- D bico (`AREOLA_R=0,060`, `NIP_GR=0,046`): bico/aréola na fonte um
  pouco mais legíveis na paisagem, sem mancha.
- E combo A+B+C+D: franja baixa em clumps largos, mecha cheia cobrindo
  melhor a orelha, olho/blush melhores — ganho claro, nenhum buraco novo.
- F final E + runtime (`TORSO_YAW=0,38`, ORG 0,34, comissura
  −0,064/centro 0,82): tronco mais de frente, espinho rosa menor.
  Nenhuma variante feia/engraçada entrou.

## Bake reprodutível/refatoração
Defaults de `bake_rosto_glb.py` = malha51. Base malha50 reproduzida por
md5 (`56740205...`) antes de mexer; GLB final sem envs md5
`ab4b550e...`, igual ao `candF_final`.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 81.032 px funda / 82.877 px rasa / 60.911 px
paisagem. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Franja em 5 clumps mais baixa, mas ainda alta vs ref; mecha cheia ainda
com ponta fina e fenda pálida da orelha; olho desenho planar na malha;
blush largo ainda localizado; bico/aréola na fonte pequenos na
paisagem; tronco diagonal leve; espinho rosa menor no contato
(runtime). Diferença ref×jogo ainda reconhecível — cadeia da noite
segue sem parar.
