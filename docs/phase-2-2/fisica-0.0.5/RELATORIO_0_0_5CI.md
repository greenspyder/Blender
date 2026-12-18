# 0.0.5ci — blow: olho castanho assentado, lábios por contato, língua com massa; opening: sulco estreito progressivo, mãos nas bandas, perfil redondo

Branch `rose/menu-v2` (base `c561df42`). Godot 4.7.2
(`4.7.2.stable.official.ed1daf0bf`) instalado em `~/godot/godot`. Sem S25.

## Fontes lidas (antes de editar)

- `docs/phase-2-2/reference_frames/blow_novas/` — folhas
  `folha_d9988248.jpg`/`folha_5edcd3fc.jpg` e 12 frames individuais,
  lidos um a um: íris castanha, olho semicerrado, franja preta baixa,
  boca pálida selando, língua por baixo, saliva na haste.
- `reference_frames/folhas_poses/folha_blow.png` e `RELATORIO.md`;
  `folha_opening.png` e frames 81209057 (fenda estreita, mãos nas
  bandas, anus acima, perfil redondo).
- `docs/phase-2-2/fisica-0.0.5/RELATORIO.md` (0.0.5..0.0.5ch) e
  `PLANO_ROSTO_FONTE_LIMPA.md`.
- Técnica do Claude: `malha-limpa/blow-rosto/SANDBOX_BOCA_CLAUDE_2026-12-16.md`
  (fenda + bolsa, lábio parte da pele, olho recuado/semicerrado) e
  `malha34/eye_claude/README.md`.
- `malha-limpa/malha34/bake_rosto_glb.py` (CLAUDE_EYE) — o GLB desta
  ponta veio de um build pré-bake: a textura do olho é a ciano e as
  superfícies `rosto.*` não existem em `head_002` (13 superfícies).
  Por isso o olho castanho foi refeito em runtime, não por bake.
- Critério malha/remendo: `docs/phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`.
  Aplicado: olho/íris e massa labial são desenho da referência e
  comportamento por contato (remendo legítimo), ancorados na malha;
  nada de ovo solto.
- Diversão registrada: o resumo do pedido dizia "malha-remendo"; o
  repo chama `CRITERIO_MALHA_VS_REMENDO.md` e manda ir à fonte quando
  o residual repete 2–3 rodadas. A fonte do GLB aqui não tem o bake do
  Claude, então o remendo ancorado foi a rota possível e está nomeado.

## Tarefa 1 — blow_grossa

- Olho: `eyes.002` sobrescrito (esclera quente, sem ciano), `glare.014`
  escondido, esclera empurrada 5 mm para dentro e achatada 0,72 em Y;
  íris castanha desenhada (disco 8,5 mm, elipse 0,55, pupila e brilho)
  ancorada em `DEF-eye.*` e seguindo o osso. Medido centro do olho à
  pele: 1,5–4,2 mm atrás (assentado, sem flutuar/atravessar) contra a
  íris ciano à frente antes.
- Pálpebra: fechamento físico 0,16 → 0,26 por unidade de canal;
  semicerrado no mergulho e na parada (olho não apaga).
- Lábios: `lip_pull` agora é aplicado (±10 mm ao longo do contato,
  inversão +0,055 rad no superior, retorno pela mola 150/20 já
  existente) e massa labial construída sobre os vértices reais de
  `skin.lips` (fita superior/inferior, 2,4 mm, mesmo skinning, plano
  dos lábios ±11 mm, raio 28 mm) — acompanha arrasto e volume.
- Língua: canal `tongue_jiggle` (90/4,5, teto 1,4) dirigido por
  velocidade da cabeça + peça; aplica deslocamento e rotação defasada
  em `DEF-tongue.001/.002`. Medido: pico 3,16 mm e retorno a 1,76 mm em
  16 quadros, sem jitter (antes 0,17–0,24 mm = parada).
- Cabelo preto: albedo de `hair.sam.007/009` 1,0 → 0,075/0,070/0,085
  só no blow_grossa (a fonte desta ponta é quase branca).
- Mantidos: garganta alargando por contato (`throat_widen` 74–80 mm no
  trecho 0–120 mm), entortando a peça inserida (`throat_bend`),
  profundidade máx. 126 mm, 0 vértice de peça fora do raio da boca
  (limiar 45 mm) nos quadros medidos, saliva/brilho.

## Tarefa 2 — opening

- Sulco/fenda: montes 25×68 → 17×66 mm, interior 19×54 → 12×46 mm,
  separação 42 → 12,5 mm por lado (progressiva pela física de canal,
  mola 120/18). Medido entre lábios internos: 0,0 mm fechado, 14,1 mm
  abrindo, 21,2 mm aberto, 9,3 mm fechando. Interior e fenda escurecidos
  (0,60/0,32/0,33 e 0,36/0,19/0,21) — sem o oval badge claro.
- Mãos: alvo relativo ao osso `DEF-ass` (coroa externa/baixa, 22→62 mm
  para fora, 45 mm abaixo, 35 mm atrás) e dedos mirando a coroa; medido
  pulso–pele 19,6 mm no aberto (antes 37,2 mm, −47%), sem trocar de lado.
- Perfil: `DEF-ass` X 0,76 → 0,76+0,05·amt (volta no pico), Y 0,90;
  largura no quadril 334,1 → 365,8 mm (+9,5%) e razão meio/quadril
  1,361 → 1,249 (mais redondo, sem prateleira). Assimetria de 7% no
  lado direito (abre depois), sem espelho perfeito.
- Abertura suavizada por lerp 0,42 sobre o canal físico (não abre no
  quadro) e ciclo validado fechado→abrindo→máximo→fechando.

## Variantes e medição

- Antes (base `c561df42`) e depois medidos com a mesma sonda, mesma
  câmera, 640×760, llvmpipe: `tests/blow_opening_probe.gd` imprime
  gap, garganta, bochecha, queixo, olho, língua, profundidade, peça
  fora, sulco, mão, larguras e razão. Folhas em
  `docs/phase-2-2/fisica-0.0.5/blow_opening_0_0_5ci/` (`base/`,
  `variant/`, `folha_*_ref_antes_depois.jpg`).
- Custo: blow 278,22 → 286,83 ms/quadro (+3,1%) e opening 73,69 ms
  no llvmpipe (software, sem S25).

## Testes

- Novo `tests/blow_opening_contact_test.gd`: 18 PASS, 0 FAIL — canal da
  língua com massa e assentamento, alvo de boca 96 mm, massa labial e
  íris presentes e persistentes, profundidade ≤160 mm, ciclo de
  abertura progressivo, sulco 0→21,2 mm, mão 19,6 mm, perfil 1,26,
  morph presente.
- PASS também: `contact_physics_test`, `blow_grossa_xray_test`
  (FAILURES 0), `internal_anatomy_test`, `male_body_toggle_test`,
  `pose_registry_contract_test`, `canal_wall_test`.

## MCP

- `cline config mcp`: nenhum servidor no início; instalados
  `blender-mcp` (pipx, addon em `~/.config/blender/4.2/scripts/addons`)
  e `@coding-solo/godot-mcp` (npm global), com
  `~/.cline/data/settings/cline_mcp_settings.json` (sem segredo,
  caminhos por env `GODOT_PATH`/`BLENDER_PATH`; cópia em
  `docs/phase-2-2/MCP_SETUP.md`). Ferramentas chamadas: Blender
  `get_addon_status` (4.2.15 LTS, protocolo 22) e
  `execute_blender_code` (leu 8 vértices do cubo e criou
  `rose_mcp_probe` com 86 vértices); Godot `get_godot_version`
  (4.7.2), `run_project`, `get_debug_output` (log real) e
  `stop_project`.

## Limitações

- Sem S25; números são do llvmpipe.
- Não foi possível abrir `.blend` no Blender MCP (os `.blend` da raiz
  não abrem no 4.2: "not a blend file"); a prova do Blender foi em
  cena factory, com inspeção/edição real.
- O GLB não tem o bake do Claude (olho/franja): o olho é remendo
  ancorado em runtime e a franja segue a geometria da fonte (cards
  recortados), agora preta.
- Massa labial ainda lê como fita nas fases de boca muito aberta; a
  borda superior projeta um pouco no quadro de parada.
- Mão fechada a 36,8 mm da pele (aberta 19,6 mm); ainda flutua no
  repouso.
- Lado esquerdo do sulco abre ~7% antes (assimetria fixa, não aleatória).
