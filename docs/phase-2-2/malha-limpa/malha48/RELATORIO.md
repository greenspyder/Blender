# malha48 — aréola/bico gradiente na fonte, topo da franja chato (2026-12-18)

Base `8638093e` (malha47). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha48-2026-12-18/`
(`base_8638093e`, `candA_areola`, `candB_areola_bico`, `candC_forte`,
`candD_grad`, `candE_topo`, `candF_final`, cmpABC/cmpD/cmpE, folha).

## Pesquisa/rota
Vertex color multiplica o albedo no Godot (`vertex_color_use_as_albedo`;
quickpoly.com, forum.godotengine.org) — a pele `skin.001` já usa isso no
runtime. Aréola = tint radial no `COLOR_0` da pele ao redor do centro do
bico medido na prim `skin.nipple.005` (±0,075/1,349; prim 50×33 mm) +
gradiente novo no `COLOR_0` da própria prim do bico (centro rosa, borda
pálida fundindo na pele). Forma H16 intacta, só cor na fonte. Achado:
`COLOR_0` da pele é VEC4 no accessor mas VEC3 empacotado no buffer.

## Variantes renderizadas/lidas no Godot real (funda+rasa, paisagem peito)
- A aréola na pele (A 0,85/R 42 mm): quase não lê — a prim do bico cobre
  o centro e o resto fica na curva inferior do peito. Insuficiente sozinha.
- B A + bico pálido (0,88/0,52/0,55): bico lavado demais, lilás.
- C forte (R 52 mm, tint mais fundo): mancha, sem ganho — rejeitada.
- D B + gradiente na prim do bico: centro rosa com borda pálida, lê
  aréola+bico em vez de oval adesivo saturado — ganho claro.
- E D + topo franja (`FRINGE_FLAT` 0,027 + `LAYER_HM` 1,20): topo mais
  chato sem buraco de escalpo nas duas fases.
- F final E + runtime: `OutlineAreola` desenhado removido (remendo
  esgotado, fonte agora), `vertex_color_use_as_albedo` no material do bico.

## Bake reprodutível
Defaults de `bake_rosto_glb.py` = malha48; GLB final md5 `d39f9d45...`
sem envs; base malha47 reproduzida por md5 (`5b775295...`) antes de mexer.
Quota de disco estourou no meio — limpei GLBs candidatos regeneráveis e a
worktree velha da malha40 (462M, não era a ponta); folhas preservadas.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 7.781 px funda / 8.686 px rasa / 3.174 px paisagem.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Franja em clumps ainda alta vs ref; mecha massa única afunilando; olho
desenho planar na malha; blush largo ainda localizado; bico/aréola agora
na fonte mas pequenos na leitura da paisagem; tronco diagonal leve;
espinho rosa menor no contato (runtime). Diferença ref×jogo ainda
reconhecível — cadeia da noite segue sem parar.
