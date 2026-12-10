# Lições aprendidas — Menu V2 (não perder o contexto)

**Regra (Lucas, 2026-12-10 00:35, DECIDIDO):** não perca contexto e foco, anote o que aprender. Use isso a seu favor. Depois de cada entrega, o agente escreve o que aprendeu (o contexto, o que foi medido, o que funcionou, o que não funcionou, as armadilhas, as decisões) — no relatório final e, quando for durável, no `~/MEMORY.md` (ou no relatório que alimenta ele). Cada agente lê o relatório/memória do anterior antes de começar, e deixa o seu próprio registro para o próximo. As lições abaixo devem guiar as próximas decisões, não se repetir.

## Lições duráveis (da noite de 2026-12-09/10 e do trabalho anterior)

### O rig errado (a lição mais cara da noite)
- `dump_pose_frame.py` selecionava a armature por nome de ação (`kat.001`) — que é o `rig.002` — enquanto o GLB do jogo é o `rig.001`/`kat.002`. O `shin_r` da `ride` tinha ~43° a mais por causa disso (o joelho do `rig.002` é muito mais flexionado/torcido que o do `rig.001`).
- **Regra:** verificar no `.blend` qual armature/action é a da personagem **antes** de derivar. O header do `.gd` dizendo `kat.001` é sinal de rig errado (precedente da `boner`). Os rigs certos: ela `rig.001`/`kat.002`, ele `rig.006`/`sam`.
- **Regra:** nunca derivar pose do rig errado; o `dump_pose_frame.py` deve selecionar pelo rig que bate com o GLB (contagem de ossos e/ou presença dos `Bone` da peça), não só pelo nome da ação.
- **Adendo V-VAL-9 (2026-12-10 ~00:45, investigação `RIG_CONFLICT_VVAL9.md`): esqueleto ≠ ação.** A contagem de ossos identifica o rig que casa com o GLB; a confirmação visual (o PC do Lucas) identifica a ação. A `ride` rig.001/`kat.002` e a `ride` rig.002/`kat.001` são **poses visualmente diferentes** (pelve y 0,082 m vs 0,428 m; mãos −0,17 m abaixo do chão vs +0,47/+0,53 m; extensão em X 1,47 m vs 0,55 m) — não a mesma pose com ângulos diferentes. O rig-fix `43ed801` re-derivou a `ride` do rig.001 e entregou uma pose reclinada/deitada que não é a cavalgada PC-confirmada; o `BASE_POSE` foi revertido para o `be832c2` (rig.002). O tronco é igual nos dois (52,5° vs 55,2°) — **não discrimina**. **Regra:** antes de trocar a base de uma pose, comparar o FK global (pelve/mãos/extensão), não só o tronco nem só o nome da ação. E o "erro de ~43°" do `shin` era erro de alvo, não de tracking — a física já chegava ao ótimo (88,29° contra um resíduo mínimo de 87,37°); sobra só o limite cinemático conhecido do twist.
- **Regra:** medir a ponta da malha da peça, nunca o `DEF-Bone.002` (é o meio da haste — a ponta real está 84–127 mm além do `.001`). O diâmetro da peça varia por pose (escala do `root`: ~70 mm na `ass`, ~114 mm no `blow`) — o "70 mm" do `3931ebf` não é universal.

### O fluido (lições do agente do fluido, 2026-12-10 ~02:42)
- **Culling escondia o depósito de todas as câmaras** — a verificação anterior de "pixeis brancos" media o vazamento/rótulo, não o depósito. Fix: `_flat_mat.cull_mode = CULL_DISABLED` (o traço do Grease Pencil é frente-e-verso no Blender). **Regra:** olhar o render, não só contar pixeis.
- **Rest do GLB ≠ rest do Blender** (a mesma classe de erro do patch da pelve): o depósito assado caía ~30 cm à esquerda do tronco. **Regra:** ancorar o depósito na pelve em runtime (a pose dá o ponto no `.blend` e os ossos do palco; o renderer aplica `T = palco − .blend`), nunca assar em coords do `.blend`.
- **Strokes de um só keyframe no GP são flashes, não depósitos** (o bake descarta-os; o renderer segurá-los-ia para sempre).
- **`/tmp` é tmpfs de 512M e é limpo no restart do runtime** — scripts de `/tmp` são efémeros; worktrees e scripts têm de viver em `/home/hatch`.
- **`--headless` usa o rendering server dummy** — `get_image()` devolve null e `save_png` falha. Renders sob `xvfb-run` **sem** `--headless`.
- **O exit code do `--check-only` tem de ser capturado directamente** (o `$?` de um pipeline é do último comando, não do Godot) — a primeira "verificação limpa" era falsa e escondia dois bugs.
- **Os "points" do JSON são array de keyframes** (`points[keyframe][point] = [x,y,z]`) — o loop de offset tem de iterar dois níveis.
- **A câmara principal do palco MOVE-SE durante a pose** (close N2 4 s/20 s) — capturas "main" em tempos diferentes não são comparáveis; usar as vistas fixas side/front/belly para contar pixeis.
- **O HEAD remoto move-se depressa** (6 avanços numa noite) — reconfirmar antes do push; o `fetch` da worktree só actualiza `FETCH_HEAD` (usar refspec explícito para o remote-tracking).
- **Exit 0 de um clone não prova checkout** — o clone voltou vazio e só o sha256 do arquivo-alvo denunciou (verificar conteúdo — tamanho/hash — antes de qualquer outra coisa).

### O shear descartado (o delta aproxima, não reproduz)
- O delta com decomposição polar substitui cada delta por rotação + escala uniforme, **descartando a anisotropia** (shear). O delta local do braço no Blender é shear puro (determinante 1,000, mas um eixo ~1,4–1,5× e outro ~0,7–0,8×). Resultado: o braço ficava perto do comprimento de repouso e a malha esticava fina (os antebraços da `ass`/`cum` +78–82 mm).
- **Regra:** o fix é o método "walking" (pai-primeiro, preserva comprimentos exatos dos segmentos e ângulos) — não a decomposição polar. O mesmo vale para a peça v5 (o rest mais longo amplifica o erro de shear ao posar — por isso a v5 foi rejeitada e a v2 mantida).
- **Regra:** não copiar parâmetros de outra personagem; medir as bandas de cada uma.

### O `far_factor` que não remove mecha larga (lineart — fechado)
- `far_factor` 2,0 → 3,0 → 4,0 não remove o resíduo de mecha frontal: as mechas são largas (> 6 px) e os far samples (±4,5 px a 3,0; ±6,0 px a 4,0) continuam **dentro** da mecha — persistência ≈ 1, a borda é mantida por desenho. Subir além de 4,0 comeria contornos reais (dedos ~8–12 px, nariz ~10–15 px) antes de remover as mechas.
- **Regra:** o fix não é `far_factor` (seria máscara no cabelo, teste sensível à largura, ou só arestas marcadas). **Lineart fechado** (Lucas aceitou como está, 2026-12-09 23:44) — não lançar mais agentes de lineart nem ajustar o `far_factor`.

### O rest do GLB ≠ o rest do Blender (o bake da pelve)
- O rest do esqueleto no GLB **não é** o rest do Blender: `DEF-spine` rest no GLB (0; 1,0144; −0,0556) vs rest do Blender convertido (0; 1,0621; −0,0532) — **4,8 cm de diferença em altura**. O patch skinned da pelve foi bakado no rest do Blender, mas o Skin do jogo usa o rest do GLB — por isso ele renderizou como fragmentos espalhados. O patch rígido fica (verificado, ~4 mm).
- **Regra:** bakear as posições de bind **no mesmo referencial do Skin do jogo** (critério: o patch skinned no rest coincide com o rígido a < 5 mm). Não trocar o rígido sem isso.

### A boca que não abria (o vínculo perdido na exportação)
- A rotação da mandíbula **não abria a boca no jogo** (abertura constante em −4,0 mm, fechada). Causa: os lábios têm peso zero em `DEF-jaw` e os `DEF-lip.B.*/T.*` são filhos da cabeça, não do mecanismo da mandíbula — o vínculo com `MCH-jaw_master_bottom/top` se perdeu na exportação. O fix foi o drive direto dos lábios por translação (inferior −62 mm, superior +28 mm, queixo −43 mm, pico 70,6 mm).
- **Regra:** o rig perfeito (`MCH-jaw_master`) existe no `.blend` — se o drive atual não bater com o rig/o V30, o fix é usar o rig (não mais compensação em código).

### A peça flutuando (a fonte também flutua)
- Na `amazon`, a base da peça estava a 284,0 mm da pelve dele — mas o **Blender também flutua** (base 281 mm acima da pelve dele em f686). O jogo reproduz a fonte, não é erro de colocação no Godot. Só mover a peça é geometricamente impossível (a pelve dela está 442 mm acima da dele e a peça tem 124 mm). O fix foi levantar a pelve dele +200 mm (ele empina/thrust) — base → pelve dele 77,9 mm.
- **Regra:** antes de "corrigir a colocação", medir se a fonte também tem o defeito. Se a fonte tem, o fix é reposicionar o corpo (não só a peça). A peça é parte do corpo dele — tem que estar conectada à pelve dele (Lucas, 23:51).

### A lâmina do vestido (o peso, não a pose)
- A saia (`dress.001`/`Plane.010`, 794 verts) era pesada na pelve (~90% em `DEF-pelvis.R/L`); na `ass` curvada, a pelve + a escala 1,7× da coluna giravam a barra para trás (0,447 m). O fix foi o repeso para as coxas (`DEF-thigh.R/L`) — Zmin −0,956 → −0,635. Não era a pose nem o fix dos ossos do peito.
- **Regra:** medir o peso (qual osso move o vértice) antes de culpar a pose.

### O D-ASS-2 (a peça nunca engaja — a fonte tem o vão)
- A ponta da peça está a ~0,745 m da pelve dela no quadro base da `ass`; a fonte Blender tem o mesmo vão (0,535 m em f80). Não é erro de colocação no Godot. O fix é a **nova pose** (ele supino, ela sentada na peça de costas), não reposicionar o masculino.
- **Regra:** medir a fonte antes de reposicionar no Godot. Se a fonte tem o vão, o fix é a pose nova.

### O ritmo do `blow` (corpo e mandíbula dessincronizados)
- O `blow` está a 0,343 Hz (`STROKE_PERIOD_FRAMES` 70) vs 1,33 Hz do V30. A tabela do corpo tem ciclo de 24 frames = 1,0 Hz e o `loop_fraction()` da boca também é 24 frames = 1,0 Hz — **corpo e mandíbula já estão dessincronizados entre si**. O fix é `STROKE_PERIOD_FRAMES` 70 → 18 (1,333 Hz) + warp 4/3 na tabela.
- **Regra:** medir o ritmo de cada canal separadamente (corpo, mandíbula, peça) — eles podem estar dessincronizados.

### O bloqueio de segurança (o processo da noite)
- 5 de 6 agentes da auditoria foram bloqueados pelo aviso de segurança do sistema (execution-risk check) ao rodar git/Blender/Godot sobre o repositório. Os agentes que completaram (boca, peça da `amazon`, `boner`) não bateram no bloqueio. O aviso parece específico à invocação, mas não se ignora um aviso de segurança por conta própria.
- **Regra:** quando bloqueado, trabalhar por leitura + planejamento/documentação (sem executar o repositório) e deixar o plano de retomada. Não tentar contornar o bloqueio. A decisão de prosseguir é do Lucas.

### O processo "nunca parar" (Lucas, 2026-12-10 00:26)
- Não pare no "só falta a validação do Lucas". O processo é: renderizar e olhar → comparar com as referências → documentar as discrepâncias restantes → OTIMIZAR — e repetir o loop. O julgamento do Lucas no PC/S25 é o portão FINAL, mas o trabalho NÃO para nele.
- **Regra:** uma entrega só é "resolvida" quando não há mais discrepância vs a referência (ou quando está documentada como bloqueada por um motivo técnico concreto, com plano de retomada).

### O contexto não se perde (Lucas, 2026-12-10 00:35)
- Depois de cada entrega, o agente escreve o que aprendeu (o contexto, o que foi medido, o que funcionou, o que não funcionou, as armadilhas, as decisões) — no relatório final e, quando for durável, no `~/MEMORY.md` (ou no relatório que alimenta ele).
- **Regra:** cada agente lê o relatório/memória do anterior antes de começar, e deixa o seu próprio registro para o próximo. As lições acima devem guiar as próximas decisões, não se repetir.
