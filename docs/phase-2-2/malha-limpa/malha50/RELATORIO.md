# malha50 — topo da franja liso (TOP_SMOOTH), olho chato, blush/mecha largos, tronco/espinho (2026-12-18)

Base `84b4a505` (malha49). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha50-2026-12-18/`
(`base_84b4a505`, `candA_franja`, `candB_olho`, `candC_blush`,
`candD_mecha`, `candE_combo`, `candF_final`, cmpABCD/cmpE/cmpF, folha).

## Pesquisa/rota
Cabelo estilizado fecha por massas/clumps sólidos com silhueta legível:
formas maiores primeiro, detalhe depois, e cada polígono servindo à
silhueta externa (https://www.tripo3d.ai/blog/explore/smart-mesh-topology-for-stylized-hair-clumps).
Cards em camadas pedem raiz/ponta com taper e silhueta conferida nas
vistas esperadas (https://3dlabtools.com/blog/create-hair-cards-3d-characters).
Leitura da folha malha49: o topo espinhoso não era falta de clump — era a
variação tip/notch da borda inferior propagando até a borda superior da
folha assada (`y = bottom + H*t` carrega a onda inteira). Correção na
forma da fonte: `TOP_SMOOTH` amortece a variação com t², pontas intactas
embaixo e topo liso como a ref `d9988248`. Sem remendo novo; contato
segue runtime.

## Variantes renderizadas/lidas no Godot real (funda+rasa, mesma câmera)
- A franja suave (`NOTCH=0,010`, `TIP=0,024`, `NOTCH_POW=2,2`,
  `LAYER_DROP=0,013`, `FRINGE_FLAT=0,032`): pontas menos pente, topo
  ainda espinhoso — insuficiente sozinha, apontou a causa.
- B olho chato (`EYE_X=1,38/Y=1,02/IRIS=1,04`, `EYE_CURVE=0,014`): olho
  menos triangular, semicerrado visível — ganho.
- C blush largo (`BLUSH_X=1,95/Y=1,35/A=0,28/POW=0,65`): rosa mais largo
  e macio, menos mancha — ganho modesto.
- D mecha larga (`LOCK_HALFW=0,050`, `LOCK_TAPER=0,85`, `LOCK_LEN=0,172`):
  mecha menos lâmina/ponta fina — ganho modesto.
- E combo A+B+C+D + `TOP_SMOOTH=0,85` + aréola/bico maiores na fonte
  (`AREOLA_R=0,054`, `NIP_GR=0,040`): topo liso como a ref, pontas em
  clumps mantidas, olho/blush/mecha melhores — ganho claro.
- F final E + `LOCK_CX=0,125` (mecha cobrindo melhor a orelha) + runtime
  (`TORSO_YAW=0,36`, ORG 0,32, comissura −0,058/centro 0,84): tronco mais
  de frente na paisagem, espinho menor. Nenhuma variante feia/engraçada
  entrou.

## Bake reprodutível/refatoração
Defaults de `bake_rosto_glb.py` = malha50 (`TOP_SMOOTH` default 0,85;
CAP segue experimental off). Base malha49 reproduzida por md5
(`11b09bcb...`) antes de mexer; GLB final sem envs md5 `56740205...`,
igual ao `candF_final`.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 72.741 px funda / 75.077 px rasa / 56.836 px
paisagem. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Topo da franja liso, mas franja ainda alta vs ref e pontas ainda em
pente fino no centro; mecha split larga, ainda com ponta fina e cunha
pálida da orelha; olho desenho planar na malha (menos triangular); blush
largo ainda localizado; bico/aréola na fonte pequenos na paisagem;
tronco diagonal leve; espinho rosa menor no contato (runtime).
Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar.
