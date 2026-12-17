# Rodada 17 — Probe multi-pose reutilizável + leitura fresca de 7 poses

| | |
|---|---|
| Agente | GLM (Cline), rodada noturna 17 |
| Data | 2026-12-17 |
| Base | HEAD `0adfcea` ("Rodada 16 noite"), branch `rose/menu-v2` |
| Escopo | Probe no scratch + renders frescos + leitura de defeitos + testes. **Nenhum arquivo rastreado do repo alterado** (`git status --short`: só os não rastreados pré-existentes). Sem commit, sem push. Nada enviado ao Claude. |
| Skill Muse | **Ausente do repo e do Codespace** — declarado, não inventado (mesma conclusão da AUDITORIA_01_CONTEXT_O.md, cabeçalho). |

---

## 1. Probe reutilizável (pedido 1)

- Arquivo: `/home/codespace/blow-scratch/r17/probe_r17.gd` (extends SceneTree, padrão r13/r15: `pose_stage.tscn` + metas `pose_id`/`pose_script_path`/`male_body_on`, `_motion_on=false`, UI e affordances escondidas, `_on_clothes_pressed`, 4× `_drive_motion`, `_update_canal`, 720×1280 retrato).
- Parametrizado por `--pose=`, `--phase=`, `--body=on/off`, `--tag=`, `--outdir=`. O período do ciclo é lido da constante `CYCLE_PERIOD` do próprio arquivo da pose (ride 0,7519 s, amazon 0,8333 s, ass/boner 1,6667 s, titjob 0,3333 s, cum/base 1,0 s) — não mais o PERIOD_S fixo da blow.
- Uso (um processo Godot por vez):

```bash
cd /workspaces/Blender/DynamicInteraction/game
xvfb-run -a -s '-screen 0 1280x1024x24' ~/godot/godot \
  --rendering-method gl_compatibility --rendering-driver opengl3 \
  --script /home/codespace/blow-scratch/r17/probe_r17.gd -- \
  --pose=ride --phase=0.5 --body=on --tag=base --outdir=/home/codespace/blow-scratch/r17
```

## 2. Frames frescos (pedido 2)

1 frame por pose, retrato, corpo dele ON onde existir, fase t50, roupa OFF, tag `base`. Todos em `/home/codespace/blow-scratch/r17/`:

| Pose | Frame | Corpo dele |
|---|---|---|
| ride | `base_ride_retrato_on_t50.png` | carregado (log: "masculino carregado: 179 ossos") |
| amazon | `base_amazon_retrato_on_t50.png` | carregado |
| ass | `base_ass_retrato_on_t50.png` | carregado |
| boner | `base_boner_retrato_on_t50.png` | carregado |
| titjob | `base_titjob_retrato_on_t50.png` | carregado |
| cum | `base_cum_retrato_on_t50.png` | carregado |
| base | `base_base_retrato_on_t50.png` | sem masculino no palco da base (nenhum "masculino carregado" no log; meta ON passada) |

Frames diagnósticos extras (fora do pedido, só scratch): `diag_ride_retrato_on_t00.png` e `diag_ride_retrato_on_t25.png` (ride em t0/t25), zooms `zoom_ride_male.png` e `zoom_base_pubis.png`. Logs `render_*.log` na mesma pasta.

## 3. Maior defeito visível por pose (pedido 3 — folhas lidas)

Referências usadas (existentes, nenhuma inventada): `docs/phase-2-2/reference_frames/blender_hibana/{base_frontal,cum_frontal,cum_tresquartos,ride_tresquartos}.png` e `docs/phase-2-2/reference_frames/folhas_poses/folha_{base,cum,ride}.png`.

| Pose | Maior defeito visível (frame t50 lido) |
|---|---|
| **ride** | Corpo dele derretido: uma massa marrom amorfa cobre toda a traseira dela, sem cabeça (palco esconde a cabeça, log) nem pernas legíveis, braços em "nadadeiras"; ela lê sentada num monte, não num parceiro. Repete em t0 e t25 (diagnóstico) — não é bug de fase do vaivém, é a postura autorada do masculino (`MALE_BASE_POSE`/tracks da `hibana_ride.gd`). Ref `ride_tresquartos.png` e o par anterior antigo da folha_ride mostram masculino humanoide fino. |
| **boner** | Mesma família da ride: ele é uma poça marrom derretida sob ela, com um buraco (boca?) visível na massa e sem membros legíveis; perna dela atravessa a massa. |
| **titjob** | Cabeça dele inteira enterrada no cabelo/cabeça dela (clipping cabeça-cabeça); tronco dele funde com as costas dela; perna escura atravessa a nádega/coxa dela. |
| **cum** | Manchas claras quebradas (restos de decal/patch) no ventre e no quadril dela; oval vermelho-escuro na junção quadril/coxa; seio duplo lê estranho no enquadramento deitado. |
| **base** | Patch anatômico (`patch.mesh.anatomica`/`skin.patch.interior`, materiais do GLB) lê vermelho-escuro saturado e protruso entre as coxas, com caco solto abaixo; ref `base_frontal.png` (Blender) mostra só um relevo sutil, sem protrusão vermelha. |
| **ass** | Cacos marrons (mão/patch dele) colados no quadril dela; masculino deitado legível, menos grave que ride/boner. |
| **amazon** | Manchas escuras (mãos dele?) no dorso/lateral dela; masculino parcialmente fora do quadro; menos grave. |

Ordem de gravidade: **ride ≈ boner > titjob > cum > base > ass > amazon**.

## 4. Correção de código: bloqueada (pedido 4 — entrega válida sem alteração)

Nenhum dos defeitos maiores é corrigível por **uma** correção de código seguro dentro das regras desta rodada:

- **ride/boner/titjob (masculino derretido/enterrado)** — a posição e a postura dele vêm de `MALE_BASE_POSE` e dos tracks autorados e medidos de cada arquivo de pose (`hibana_ride.gd` tem mira/engajamento medidos: "ride 79 graus da haste vertical"; limite vaginal com retração de 25 mm no log do render). Mexer nesses valores sem medição nova viola "não inventar" e arrisca estados medidos; não é correção mínima segura. A cabeça escondida é comportamento do próprio palco (`[PoseStage] cabeca do masculino escondida: 3 malhas`), não bug do frame.
- **base/cum (patch vermelho-saturado protruso)** — a geometria é malha autorada do `hibana.glb` (materiais `patch.mesh.anatomica`, `skin.patch.interior`, `canal.vaginal`); mexer em malha é proibido nesta rodada. O único tratamento por material no palco (`pose_stage.gd` ~5482) aplica os tons rosa **só na opening**, medidos contra a ref 81 na r4; reaproveitar esses números para base/cum sem referência nova seria inventar medidas. O zoom posterior aceito da folha_base mostra a vulva protrusa rosa no jogo — o estado aceito existe, mas o tom/protrusão em base merece medição própria antes de qualquer número.
- **cum/ass/amazon (manchas de decal, cacos de mão)** — domínio de textura/pose autorada; mesmo raciocínio dos itens acima.

**Nenhuma linha de código do jogo foi alterada** (`git diff` vazio; `git status` sem arquivo rastreado modificado). Por não haver correção, não há números antes/depois de código — o par antes/depois desta rodada é o diagnóstico de fase da ride: t00/t25/t50 com o masculino idênticamente derretido (frames no §2), o que isola a causa na postura autorada e não no ciclo.

## 5. Testes rápidos (pedido 5)

- `tests/internal_anatomy_test.gd`: **RESULT PASS** (ex.: "PASS blow glande dentro da garganta (60 mm, lateral 0 mm)") — log `~/blow-scratch/r17/teste_internal_anatomy.log`.
- `tests/v4_contact_limit_test.gd`: **RESULT PASS** — log `~/blow-scratch/r17/teste_v4_contact_limit.log`.

## 6. Residual / limite

- O probe fica no scratch (não versionado, por regra). Reuso direto para qualquer pose/fase do menu_v2.
- Defeitos registrados ficam como lista de entrada para rodadas com escopo próprio: (a) postura do masculino em ride/boner/titjob (dados medidos, precisa de sessão de medição nova); (b) tom/protrusão do patch anatômico fora da opening (precisa ref/medição nova); (c) manchas de decal em cum.
- Poses blow/opening aprovadas não foram tocadas (nenhuma alteração de código nesta rodada).
- Custo: sem medição de custo nesta janela (nada exibido).
- Sem validação em Android (sem aparelho nesta sessão).

