# Boner — melhoria: crescimento da peça + nádegas

**Agente:** melhoria do `boner` (crescimento da peça + nádegas).
**Data:** 2026-12-09/10 (noite). **Branch:** `rose/menu-v2`.
**Commit entregue:** `16a5f53` — "boner: grow the piece from flaccid to erect over 8.29 s"
(push `be832c2..16a5f53`, remoto `16a5f53`).
**Arquivos:** `DynamicInteraction/game/poses/hibana_boner.gd` (+49),
`DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+7). Só inserções.

## 1. Crescimento da peça — ENTREGUE

### O defeito (Lucas, 2026-12-09 23:20)
Na `boner`, o pênis murcho não crescia como na animação Blender — no jogo
ele ficava estático, já ereto (ou murcho, conforme o quadro).

### Medição (Blender, `hibana_boner.blend`)
Ação da peça: `RIG-Armature.001Action`, frames 2–401. Medido por F-curve
(`pose.bones["root"].scale`, avaliação matemática, sem avaliar a cena —
o script de malha estourou a memória duas vezes; o de F-curve rodou).

**A peça cresce pela escala do osso `root` (não é cíclica):**
- Frames 1–200: `root` cresce de (1,142719; 1,060197; 1,060405) para
  (1,616018; 1,499318; 1,499611) — **+41% em todas as dimensões**.
- Frames 200–401: `root` CONSTANTE (1,616018; 1,499318; 1,499611).
  Ou seja, o crescimento é um evento único (f1–f200, 8,29 s a 24 fps),
  antes do foco do vaivém (f200–f400). No foco, a peça já está ereta.
- `Bone.001` e `Bone.002` têm escala constante; `Bone` oscila no foco
  (Y 0,79–1,13 — flexão da haste no vaivém, não crescimento).
- `Bone` em f230/240 = (1,259853; 0,829683; 1,191709) — bate o
  `PENIS_BASE_POSE`. Ou seja, o jogo carregava a peça já ereta (f230),
  e nunca mostrava o crescimento. Por isso o Lucas via "murcho que não
  cresce": o jogo pulava direto para o estado ereto.

Escala de repouso do `root` no GLB: 0,92734 (uniforme; = Blender f230 /
`PENIS_BASE_POSE`). Escala DELTA no jogo (Blender / 0,92734):
- murcha (f1): (1,23226; 1,14327; 1,14349)
- ereta (f200): (1,74264; 1,61679; 1,61711) — bate o `PENIS_BASE_POSE`
  (1,742632; 1,616788; 1,617105) a ~1e-5.

### Implementação
- `hibana_boner.gd`: `PIECE_GROWTH_KEYS` (10 chaves, t=0–8,292 s,
  escala DELTA do `root`, interpolação linear entre chaves) +
  `piece_root_scale(time_s)` (murcha em t=0, ereta em t≥8,292 s).
- `pose_stage.gd` (`_drive_motion`, bloco do `boner`): se a pose tem
  `piece_root_scale` e a peça está carregada, aplica a escala no osso
  `root` da peça todo frame. A escala final bate o `PENIS_BASE_POSE`,
  sem salto. O crescimento respeita o toggle de animação e a velocidade
  (é função de `_time`).

### Verificação (cópia limpa do remoto + meus arquivos)
- Escala do `root` no palco: t=0 (1,23226; 1,14327; 1,14349) ✓;
  t=4 s (1,472167; 1,365844; 1,366113) ✓ (interpolação correta);
  t=9 s (1,74264; 1,61679; 1,61711) ✓ — ereta.
- Comprimento da haste (corda `Bone`→`Bone.002`, no mundo):
  t=0 **0,0518 m**; t=4 s **0,0619 m**; t=9 s **0,0733 m** — **+41,5%**
  (73,3/51,8). A base move ~5 mm; a ponta se afasta ~19 mm em X —
  cresce a partir da base, como pedido.
- Renders (todos `err=0`): `pose_render_check/boner_growth_t0.png`,
  `boner_growth_t4.png`, `boner_growth_t9.png` (roupa OFF); `boner_base_*`
  (roupa ON, base); `boner_nude_side/front/rear.png` (roupa OFF).
  Nenhum erro de script; só o `ERR_CANT_OPEN` pré-existente de preload.
- **Limite da verificação visual:** a peça é pequena (124 mm) e fica
  entre os seios, atrás do corpo em vários ângulos — nos closes, o
  enquadramento varia com o vaivém e a peça sai do quadro. O crescimento
  está provado numericamente (escala + corda da haste); o julgamento
  visual final é do Lucas no PC/S25.

## 2. Nádegas desfiguradas — BLOQUEADO (sem commit de fix)

### O defeito (Lucas, 2026-12-09 23:21)
A bunda está toda desfigurada na `boner`.

### O que já se sabe (medição anterior, válida)
- Pelve no Godot vs Blender: **+30 mm X, +39 mm Y, +56 mm Z**;
  redondeza **0,69 vs 0,76** (nádegas quadradas).
- Causa: o termo cruzado do método delta (a malha de bind é a forma do
  frame 2, já posada; a cintura no bind tem 272 mm vs 179 mm no frame 2).
  Os globais dos ossos estão exatos — o problema é a malha base, não a
  pose. Por isso **a re-derivação "walking" (pai-primeiro) não resolve**:
  ela corrige os ossos, mas a malha continua sendo a forma errada.
- O método bind (malha de bind + pose absoluta) FALHOU na verificação
  (visual emaranhado; pelve 465,3/260,3/314,6, redondeza 0,66 vs Blender
  429,2/270,8/259,0, 0,76) e NÃO foi commitado. Não reenviei.
- Inconsistência de referencial (não resolvida): rest do `DEF-spine` no
  GLB (0; 1,0144; −0,0556) vs rest do Blender convertido
  (0; 1,0621; −0,0532) — **4,8 cm de diferença em altura**.

### O que eu fiz aqui
- Renderizei a `boner` com roupa OFF (lado/frente/traseira). Nas vistas,
  as nádegas leem como dois volumes arredondados; a deformação "quadrada"
  não salta aos olhos num único quadro parado — ela é mensurável
  (números acima), não gritante num still.
- **Não apliquei** a re-derivação walking na `boner`: a evidência diz que
  ela não corrige o termo cruzado, e eu não vou empurrar um fix que não
  resolve (risco de quebrar a `ride`, confirmada no PC).
- **Não toquei** na `ride`, no patch da pelve, no híbrido, no tecido,
  na câmera, em `project.godot` nem em `pose_registry.gd`.

### O que desbloqueia (para outro agente / decisão do Lucas)
1. **O agente do rig** (já lançado) está checando se TODAS as poses
   vieram do rig errado (`rig.002`/`kat.001` vs o GLB `rig.001`/`kat.002`).
   O cabeçalho da `boner` diz `kat.001` (`rig.002`) — se a `boner` for do
   rig errado, a re-derivação a partir do rig certo É o fix da pelve
   (e esse é o escopo dele, não dupliquei).
2. Se o rig estiver certo, o fix real é resolver o termo cruzado /
   o referencial (bakear as posições de bind no mesmo referencial do
   Skin do jogo, critério < 5 mm — o mesmo desbloqueio do patch skinned
   da pelve, que também está bloqueado por isso). Isso é trabalho maior,
   não um ajuste de pose.

## 3. Achado relacionado (não corrigido — fora do escopo)
A `boner` define `shaft_swing_deg`/`_002`/`_001` (51,71°/37,40°/25,98°),
mas o `_drive_motion()` nunca os aplica — o balanço da haste no vaivém
está medido, não aplicado. A peça cresce agora, mas não balança. É um
defeito separado (rotação, não escala); deixo documentado para um
próximo agente, não misturei no commit do crescimento.

## 4. Renders e artefatos
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_growth_t0.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_growth_t4.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_growth_t9.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_base_side.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_base_front.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_base_motion.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_nude_side.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_nude_front.png`
- `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/boner_nude_rear.png`
- Relatório: `~/workspace/rose-1.4.10/phase-2-2/BONER_IMPROVEMENT_REPORT.md` (este arquivo)
- Medição F-curve: `/tmp/boner/piece_fcurves.json` (perdido no /tmp cheio;
  os valores estão neste relatório e no código)
- Arquivos de trabalho (recuperados do `verify_boner` após o /tmp encher):
  `~/workspace/boner_work/pose_stage.gd`, `~/workspace/boner_work/hibana_boner.gd`

## 5. Notas operacionais
- O `/tmp` (tmpfs 512 MB) encheu durante o trabalho (outros agentes:
  `/tmp/verify_afford` 245 MB, `/tmp/rigfix` 136 MB) — a worktree limpa
  falhou por falta de espaço e o `/tmp/boner/` foi apagado pelo sistema.
  Recuperei meus arquivos da cópia de verificação `~/workspace/verify_boner/`
  (persistente) e fiz o commit a partir de `~/workspace/boner_commit/`.
  **Não apaguei arquivos de outros agentes.**
- O remoto moveu várias vezes durante o trabalho (`aecd239` → `776185a` →
  `0fd8a08` → `1598fdd` → `3931ebf` → `be832c2`). Commitei a partir do
  HEAD remoto corrente no momento do push (`be832c2`), só meus hunks.
- Não rodei a suíte de testes (regra da tarefa). Não afrouxei nenhum limite.
