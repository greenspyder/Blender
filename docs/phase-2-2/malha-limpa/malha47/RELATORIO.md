# malha47 — topo da franja chato, blush largo macio, olho largo (2026-12-18)

Base `86a133b1` (malha46). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha47-2026-12-18/`
(`base_86a133b1`, `candA_topo`, `candB_blush`, `candC_olho`, `candD_combo`,
`candE_final`, cmpABC/cmpD, folha).

## Leitura do quadro inteiro (base, retrato funda)
Topo da franja alto/nervurado (domo), blush mancha localizada na bochecha,
olho triangular afiado, bico oval rosa adesivo sem aréola legível, clavícula
lendo arranhão, tronco diagonal leve, espinho rosa na comissura. Boca não
lê solta; bochecha acompanha.

## Variantes renderizadas/lidas no Godot real (funda+rasa, mesma câmera)
- A topo forte (`FRINGE_FLAT` 0,030 + `CLUMP_Z` 0,0025 + `STRAND_AMP` 1,1):
  abriu buraco pálido de escalpo no topo — **rejeitada, cuidado com o feio**.
- B blush largo macio (`BLUSH_X` 1,55/Y 1,40/POW 1,05/A 0,36): mancha dura
  sumiu, rosa largo na bochecha como a ref `d9988248` — ganho claro.
- C olho largo/chato (`EYE_X` 1,40/Y 1,04/íris 1,02): diferença pequena.
- D combo: `FRINGE_FLAT` 0,022 + nova env `LAYER_HM` 1,14 (folha traseira
  mais alta cobre o escalpo enquanto o topo achata — rota nova: achatar só
  a folha da frente, fundo sobe) + `CLUMP_Z` 0,003 + `STRAND_AMP` 1,25 +
  blush B + olho moderado (X 1,36/Y 1,08/íris 1,05): topo mais chato sem
  buraco, blush largo — ganho claro.
- E final D + runtime: aréola desenhada maior/macia (0,021×0,018, tubo
  0,0016, tom 0,80/0,52/0,54), clavícula mais fina/pálida (0,0008),
  comissura do anel mais recolhida (−0,045), `TORSO_YAW` 0,28→0,31.
  Aréola desenhada segue sem ler sobre a superfície — rota de remendo
  esgotada; bico/aréola de verdade é forma/textura da fonte (próxima rota).

## Bake reprodutível
Defaults de `bake_rosto_glb.py` = malha47; GLB final md5 `5b775295...`
sem envs. Nota: na limpeza de quota apaguei o `hibana.base.glb` fonte do
bake em scratch; restaurado do histórico git (`92ee802e:hibana.glb`) e o
bake voltou a reproduzir a base malha46 por md5 (`f4ea89c9...`) antes de
mexer. Quota estourou 2×; limpei GLBs candidatos regeneráveis e caches
`.godot` de worktrees velhas, folhas/relatórios preservados.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 93.624 px funda / 97.735 px rasa. PASS:
`blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Franja em clumps com topo mais chato mas ainda alta vs ref; mecha massa
única afunilando; olho desenho planar na malha; blush largo mas ainda
localizado; bico oval rosa sem aréola legível (fonte, não remendo);
tronco diagonal leve; espinho rosa menor ainda no contato (runtime).
Diferença ref×jogo ainda reconhecível — cadeia segue.
