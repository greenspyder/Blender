# Cauda da `amazon` — fix dirigido ("Corpo Redondo", reposição)

- **Data:** 2026-12-10 ~12:25–13:30 (America/Sao_Paulo). **Tema:** Fidelidade V30.
- **Base:** branch `rose/menu-v2`, HEAD remoto reconfirmado `12a75ce`
  (`git ls-remote` no início e antes do push). Worktree limpa
  `phase-2-2/scratch/corpo-redondo-amazontail/`, detached `12a75ce`.
- **Veredito geral: COMMIT — Fix B (blendshape corretivo local, só na
  `amazon`) provado pose a pose, no palco real, com renders antes/depois.**
  Fix A (ângulo) e a restauração de escala (CAND) foram **refutados pelo
  render**: o CAND quebra o tronco (a cadeia da coluna é auto-consistente
  em TRS e o local B1c do `DEF-spine.002` tem shear 0,42 que TRS não
  expressa). Nada do `ride` foi tocado (delta `2288025` intacto; o fix é
  gated por `_pose_id == "amazon"` e a `base` foi re-renderizada sem o fix).

## 0. Estado herdado do agente anterior (mesma pasta)

O agente anterior deixou o diagnóstico pronto e os frames (`diag_amazontail.py`,
`amazontail_diag.json`, `frames_amazon.npz`, `frames_G.npz`,
`probe_stage_amazon.gd`, `check_cycle.py`, `check_euler.py`) mas **não rodou
Fix A/B nem o probe** (o runtime reiniciou sem relatório final). Eu rodei
`diag_amazontail.py --fixA --fixB`, `check_cycle.py`, `check_euler.py` e o
probe pela primeira vez, e conduzi o resto a partir daí.

## 1. Diagnóstico da cauda (reproduzido)

Baseline por vértice vs referência full-matrix B1c (f686), pelve (1076 verts):

| pose | med / p90 / máx (mm) | n>20 mm |
|---|---|---|
| amazon | 4,6 / **28,6** / 46,05 | **180** |
| boner | 0,14 / 0,83 / 1,46 | 0 |
| cum | 1,38 / 2,9 / 4,05 | 0 |
| blow | 0,15 / 0,43 / 0,72 | 0 |

- **Onde:** 2 clusters simétricos nas nádegas (repouso: centros x +107 e
  −106 mm, y 1129, z 43; 87 + 85 verts). Resíduo médio por cluster
  (+10,7; +3,6; +28,4) e (+5,7; +2,0; −28,2) mm (mundo); no quadro da
  coluna o desvio-padrão dominante é X lateral, 28,4 mm — **as bochechas
  estão ~28 mm mais juntas/afastadas lateralmente que o Blender, por lado
  simétrico**. Coerência 0,96–0,97 (artefato regional, não ruído).
- **Quem move:** osso dominante `DEF-spine.001` (68 verts), `DEF-pelvis.L/R`
  (56/55); peso médio na cauda: spine.001 0,376, pelvis.L/R 0,233/0,227,
  spine 0,094, spine.002 0,059, thigh ~0,005.
- **Só na amazon:** os mesmos 180 verts têm erro med 0,92 / 2,25 / 0,28 mm
  em boner/cum/blow. Correlação do resíduo entre poses ~0 (não é campo
  estático — consistente com o agente 2).
- Redondeza f686 (quadro da coluna): stage round_xy 0,670 / plateau 0,10 /
  cleft 103,1 mm vs B1c 0,693 / 0,15 / 84,9 mm.

## 2. Fix A — ajuste de ângulo (amazon apenas): FRACO, não commitar

Otimização de deltas de rotação local (6 ossos: pelvis.L/R, spine.001,
thigh.L/R, spine; least_squares, regularização 0,05°). Deltas grandes:
spine −8,57°, spine.001 −8,01°, pelvis.L/R ±5–6°.

| | pelve f686 med/p90/máx | n>20 | round_xy | cleft |
|---|---|---|---|---|
| base | 4,6 / 28,6 / 46,05 | 180 | 0,670 | 103,1 |
| Fix A | 6,73 / 21,89 / 39,4 | 126 | 0,684 | 121,4 (B1c 84,9) |

Mediana **piora** 4,6→6,73; cleft piora 103→121 (alvo 84,9). Transferência
f690/f692: p90 melhora ~5 mm mas a mediana piora. Deslocamento fora da
pelve: p90 4,10 / máx 17,61 mm. **Refutado como fix** (troca mediana por
cauda, com rotações de ~8° na coluna).

## 3. Descoberta: a escala uniformizada — e por que restaurá-la quebra o tronco

Comparação local TRS stage vs B1c (`check_scale.py`): em **só na amazon**,
4 ossos têm escala UNIFORME no stage e ANISOTRÓPICA no B1c; nas outras
poses as escalas batem exatamente (razão 0,000):

| osso | stage (uniforme) | B1c | shear B1c |
|---|---|---|---|
| DEF-spine | 1,258 | (1,288; 1,244; 1,244) | 0,0000 |
| DEF-spine.001 | 1,000 | **(1,456; 0,472; 1,456)** | 0,0012 |
| DEF-spine.002 | 0,844 | (0,868; 0,506; 1,753) | **0,4211** |
| DEF-thigh.L | 0,795 | (0,845; 0,696; 0,853) | 0,0111 |

**A escala do stage é exatamente `det^(1/3)` do local B1c nos 4 ossos**
(1,258 / 1,000 / 0,844 / 0,795) — o autor da `BASE_POSE` uniformizou
preservando volume, só na amazon. Rotações e translações locais batem a
0,00°/0,0 mm.

**CAND** (restaurar as 3 escalas TRS-exatas: spine, spine.001, thigh.L;
spine.002 fora porque o shear 0,42 não cabe em TRS) — números Python f686:

| | pelve med/p90/máx | n>20 | cauda med/p90 | round_xy | corpo todo med/p90 |
|---|---|---|---|---|---|
| base | 4,6 / 28,6 / 46,05 | 180 | 30,41 / 38,25 | 0,670 | 132,63 / 229,92 |
| CAND | 0,56 / 8,15 / 15,2 | **0** | 9,06 / 12,68 | 0,698 | 132,70 / 208,89 |

Parecia o fix perfeito — **mas o render o refuta** (`amazontail_after_*`):
cabeça some (cabelo esticado numa faixa vertical roxa), tronco comprimido.
Por região vs B1c: pelve 7,0/51,3→0,5/19,1 (melhora), mas **tronco alto
p90 153,2→195,8 (+42 mm), máx 168,3→221,8; braços med 129,1→149,8**.
Causa: a cadeia é auto-consistente como um todo — os locais-filhos
(`spine.002` etc.) foram autorados contra a escala uniforme do pai; com o
pai correto (0,472 em Y) e o filho errado (0,844 uniforme, sem o shear
0,42 nem o Z 1,753 do B1c), o produto pai×filho fica **mais longe** do B1c
que antes. O T1-completo (4 ossos, incl. spine.002 TRS) é pior ainda no
corpo todo (p90 341,1). **Rota TRS/osso-a-osso refutada para a cadeia da
coluna.** (A uniformização do autor foi, provavelmente, o workaround
deliberado para manter a coerência — o preço foi a cauda.)

Varredura completa (`check_scale_all.py`, 177 ossos): amazon tem 21 ossos
divergentes, mas só a cadeia da coluna é sistemática (spine→spine.006
uniformizados); os demais (pé, canela, antebraço, mão, polegar) são
desvios pequenos e aparecem também em boner/cum/blow (região das mãos —
trabalho separado, fora do escopo). `DEF-thigh.R` não entrou no CAND:
(0,790; 0,789; 0,806) vs (0,795 uniforme) — efeito nulo medido
(CAND+THIGHR: pelve idêntica, corpo todo med 133,24 vs 132,70).

## 4. Fix B — blendshape corretivo local (amazon apenas): COMMIT

Delta em espaço de repouso `delta = Rbar^-1 · (V_B1c − V_stage)`, só na
cauda + difusão gaussiana (sigma 25 mm, raio 40 mm) + 3 passes de
suavização por vizinhos. Variante **suave** (escolhida; a exata é pior em
n>10 e igual em n>20):

| | pelve f686 med/p90/máx | n>20 | n>10 | round_xy | vinco |
|---|---|---|---|---|---|
| base | 4,6 / 28,6 / 46,05 | 180 | 307 | 0,670 | — |
| Fix B exato | 2,90 / 15,46 / 20,63 | 6 | 194 | 0,695 | 0,0/0,0 |
| **Fix B suave** | **3,23 / 12,46 / 20,96** | **6** | **142** | **0,694 (B1c 0,693)** | **0,0/0,0** |

Não toca nenhum osso → não pode quebrar a cadeia. Transferência f690/f692
(cadeia de canais validada exata contra o palco real, §5): cauda p90
79,6→50,9 / 77,7→56,0 mm; pelve p90 56,7→48,2 / 58,9→52,9 mm — melhora
mesmo com o baseline quebrado pelo desvio de eixo do ciclo (§6).

### Entrega (runtime morph, sem re-export do GLB)

- **Dado:** `ui/menu_v2/amazon_buttock_corrective.json` (38 KB, 918 verts,
  delta máx 34,6 mm, em metros, índices na ordem da superfície 0 do
  `body_011` no Godot — o importador reordena os verts do GLB; o mapeamento
  foi feito por NN exato (dist máx 0,000000 mm) e os verts gêmeos
  (posições duplicadas, 1069 grupos) têm delta **idêntico** (0,000 mm),
  então a ambiguidade é inócua).
- **Código:** `_apply_amazon_buttock_fix()` em `ui/menu_v2/pose_stage.gd`
  (chamada em `_setup` logo após `_apply_base_pose()`; **só quando
  `_pose_id == "amazon"`**). Duplica a malha (`ArrayMesh` novo, superfícies
  e materiais preservados) e soma o delta aos verts da superfície 0 — o
  recurso importado, compartilhado entre poses, **nunca é mutado**.
  Log: `[PoseStage] amazon buttock fix aplicado: 918 verts`.
- **Commit:** `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (+71) +
  `DynamicInteraction/game/ui/menu_v2/amazon_buttock_corrective.json` (novo).

### Verificação no palco REAL (probe `probe_stage_amazon.gd`, NN vs B1c)

Cadeia Python validada antes: probe f686 vs Python — ossos dt 0,00 mm /
rot 0,00°; pelve probe→Python med 0,01 / p90 0,02 / máx 0,03 mm. Após o
fix, pelve Python-editado→probe-after med 0,01 / p90 0,02 / máx 0,03 mm.

| probe f686, NN vs B1c | pelve med/p90/máx | cauda med/p90/máx |
|---|---|---|
| antes | 4,30 / 19,43 / 29,72 | 20,34 / 25,34 / 29,72 |
| **Fix B** | **3,04 / 8,34 / 16,63** | **1,66 / 4,79 / 6,24** |

| probe f690, NN vs B1c | pelve med/p90/máx | cauda med/p90/máx |
|---|---|---|
| antes | 13,56 / 27,60 / 43,33 | 20,93 / 31,77 / 43,33 |
| **Fix B** | **11,33 / 23,90 / 40,03** | **11,03 / 19,84 / 30,15** |

### Renders (palco real, 4 ângulos, roupa ON/OFF; `renders/`)

- `amazontail_before_*` (8) vs `amazontail_fixB_*` (8): pose intacta
  (cabeça, rosto, cabelo, tronco normais — ao contrário do CAND).
  Diferença de pixels antes→depois: 0,00–0,09% por vista, localizada no
  corpo (a mudança de ~30 mm nas bochechas a 2,6 m é sutil no quadro;
  o `off_sideR` é a vista com mais diferença, 588 px). Roupa ON muda
  menos (23–52 px — a roupa cobre parte da região), sem interseção nova
  visível.
- Regressão: `check_base_*` (8 renders da `base` com o fix no código):
  carrega normal, **sem** a mensagem do fix (gated), pose intacta.
  A `ride` não foi tocada (nenhum arquivo dela; o fix só existe no
  caminho da `amazon`).

## 5. Achado lateral: o teste de transferência estava quebrado — e eu provei por quê

Os frames retidos f690/f692 têm baseline péssimo (pelve med 28,7/32,1 mm)
**não** por culpa do fix: `check_cycle.py`/`check_euler.py` mostram que os
**canais do ciclo do jogo não reproduzem o ciclo do Blender** — o movimento
tem a mesma magnitude (espinha f686→f690: stage 132,5 mm/19,57° vs B1c
132,7 mm/19,52°), mas o **eixo de rotação difere ~12–18°** (spine 12,44°,
pelvis.L 15,42°, spine.002 18,38° em f690). Trocar a ordem de Euler não
resolve (yxz 28,7 é a melhor; zyx 33,7 é a pior). E o probe real confirma:
`stage_at_phase` Python == palco real a 0,00°/0,00 mm em f690 — a
reconstrução está certa; **o ciclo do jogo diverge do Blender**. É um
defeito separado (canais da `amazon`), fora desta tarefa; ele limita o
teste de transferência a medir só a cauda (p90/máx), não a mediana.

## 6. O que falta / limites

1. **Validação no Galaxy S25** (nunca é aprovação headless) — o dono julga.
2. O ciclo da `amazon` diverge do Blender em ~12–18° no eixo da coluna
   (§5) — os canais precisariam ser re-autorados a partir dos dumps
   f690/f692 (ou o `frame_for_time` revisto). Não é a cauda; não mexi.
3. A cadeia da coluna acima do `spine.001` continua com os locais TRS
   uniformizados + shear não-expressável (`spine.002` 0,42, `spine.003`
   0,19, `spine.006` 0,21) — limite estrutural do BASE_POSE TRS. Só
   aparece como erro residual (pelve p90 8–12 mm, resto da cauda 6 verts
   >20 mm no f686 por vértice; NN no palco: máx 16,6 mm).
4. A forma de repouso quadrada da `base` (round_xy 0,65 no Blender também)
   é reshape — escopo dos outros agentes, não duplicado aqui. O Fix B não
   a toca (só `amazon`).
5. O delta não move a âncora vaginal (o patch `hibana_pelvis_amazon.glb` é
   rígido, preso ao `DEF-spine`; o delta é nas bochechas externas, e as
   normais originais foram mantidas — o sombreamento local pode diferir
   marginalmente do B1c nas bochechas).
6. 16,6% dos verts do probe (fora da pelve) não batem o modelo Python
   (NN p90 25 mm, região x<0, y 254–706 mm — lado esquerdo/braço): alguma
   deformação do palco fora da pelve (enrolamento dos dedos? braço?) que
   o modelo não reproduz. A pelve é exata (0,01 mm); não investiguei —
   fica registrado.

## 7. Artefatos (worktree `scratch/corpo-redondo-amazontail/`)

- Scripts: `diag_amazontail.py` (diag + Fix A/B), `check_scale.py`,
  `check_scale_all.py`, `test_scale.py`, `test_scale2.py` (escala/CAND),
  `check_cycle.py`, `check_euler.py`, `check_probe.py`,
  `probe_stage_amazon.gd`, `probe_rest_verts.gd`, `render_amazontail.gd`,
  `fw_base.py` (cadeia validada, herdada).
- Dados: `amazontail_diag.json`, `fixA_results.json`,
  `fixB_delta_exato.npy`, `fixB_delta_suave.npy`,
  `amazontail_fixB_suave.json` (origem, ordem Python),
  `frames_amazon.npz`, `frames_G.npz`, `rest_verts.json`,
  `probe_stage_f686_before.json`, `probe_stage_f690_before.json`,
  `probe_stage_f686.json`, `probe_stage_f690.json` (estado Fix B),
  logs `diag_fixAB_run2.log`, `check_scale*.log`, `test_scale*.log`,
  `check_probe.log`.
- Renders: `renders/amazontail_before_*` (8), `renders/amazontail_after_*`
  (8, CAND — **quebrado, não usar**), `renders/amazontail_fixB_*` (8),
  `renders/check_base_*` (8).
- Commit: `pose_stage.gd` + `amazon_buttock_corrective.json` (ver §4).

## 9. Rebase sobre `2fd5d1d` + colisão de stash (2026-12-10 ~13:25–13:35)

Entre a validação e o commit, o remoto avançou `12a75ce → 2fd5d1d`
("Round Hibana buttocks in GLB", só `hibana.glb` — reshape de repouso do
outro agente). Rebase feito por checkout + re-aplicação:

- O GLB novo **não muda a cauda**: a baseline da pelve é idêntica
  (4,6/28,6/46,05, n>20 180; round_xy 0,670) — o reshape moveu verts de
  peso de coxa (`DEF-thigh.001`), não de pelve, como o próprio commit diz
  ("a métrica da pelve é cega a essa mudança"). O Fix B recomputado no
  GLB novo é **idêntico**: f686 suave med 3,23/p90 12,46; delta novo vs
  antigo med 0,000 / p90 0,000 / máx 2,647 mm (6 verts >1 mm).
- **A ordem de importação do Godot mudou com o GLB novo** (só 360/918
  índices em comum) — o JSON foi **regenerado** com o mapeamento novo
  (NN exato 0,000000 mm): agora **915 verts** (3 caíram abaixo de 0,1 mm).
- Verificação refeita no GLB novo (probe + renders `amazontail_fixB2_*`):
  f686 pelve NN 3,04/8,33/16,63, cauda NN 1,66/4,79/6,24; f690 pelve NN
  11,30/23,85/38,85, cauda 11,03/19,84/30,15 — **idênticos aos do GLB
  antigo**. Renders conferidos (pose intacta).
- **Colisão de stash (registrado para o coordenador):** o `git stash` é
  compartilhado entre worktrees/agentes. Meu `stash pop` consumiu o stash
  "morph-pose-stage" do agente de reshape (5 linhas, hook
  `ButtockRoundness` em `pose_stage.gd`) e o meu stash ("amazontail Fix B
  pose_stage", 71 linhas) sumiu da pilha — provavelmente outro agente deu
  `pop` no topo achando que era o dele. Recuperação: removi as 5 linhas
  estranhas da minha worktree, **restaurei o stash dele** (`git stash store`
  do commit `6d969660`, hoje `stash@{0}`) e **reapliquei minha edição** do
  zero (texto exato, diff final 71 inserções, parse OK). **Atenção ao
  coordenador / agente de reshape:** as minhas 71 linhas podem estar
  como mudança não-commitada na worktree dele (`corpo-redondo-val`) —
  conferir `git status`/`git diff` lá e descartá-las; o hook
  `ButtockRoundness` dele referencia `buttock_roundness.gd`, que não existe
  na minha worktree (não faz parte deste commit).

### 9.1 Segundo rebase: `4a489f0d` + bug de gêmeos no mapeamento

Antes do commit, o remoto avançou de novo (`2fd5d1d → 4a489f0d`,
"Deepen Hibana buttock crease in GLB", v6 — resposta ao relato do Lucas
de bunda rasgada no centro em `2fd5d1d`). Rebase por checkout (a edição
de `pose_stage.gd` foi carregada intacta, 71 linhas; **sem stash** desta
vez). O delta recomputado no GLB novo é **bit-idêntico** ao de `2fd5d1d`
(máx 0,0000 mm) e a baseline também (4,6/28,6/46,05).

- **Armadilha nova (o `probe_rest_verts.gd` mente depois do fix):** o
  script instancia o palco da `amazon`, que agora aplica o fix e **grava
  os verts já deslocados** no `rest_verts.json` (NN máx 18,24 mm em vez
  de exato). A regeneração com esse mapa estava errada. Solução: probe
  com a pose `base` (`probe_rest_verts_base.gd` — o fix só existe no
  caminho da `amazon`), mapa limpo NN exato 0,000000000 mm.
- **Bug de gêmeos no mapeamento Python→Godot:** 1069 grupos de verts
  gêmeos (mesma posição). O NN Python→Godot quebra o empate sempre para
  o mesmo índice Godot: o JSON ficou com **50 índices duplicados**
  (915 entradas, 865 únicos) — o vértice duplicado recebia **2× delta**
  e o gêmeo parceiro **0×**. Efeito medido: probe f686 cauda NN máx
  19,43 mm (era 6,24) nos 4 gêmeos (idx 294/295, 3802/3803; Python
  por-vértice deles: 21,81→1,56 e 21,14→1,39 mm — o delta estava certo, a
  aplicação estava duplicada). **Correção:** mapear no sentido
  **Godot→Python** (para cada vértice Godot, o delta do Python NN) —
  915 entradas, 915 únicos, 0 duplicados, NN exato. Regra durável:
  **mapeamento de delta por índice usa sempre o sentido Godot→Python**;
  duplicata no JSON = defeito, checar com `Counter` antes de validar.
- Validação final refeita no GLB `4a489f0d` (probe + renders
  `amazontail_fixB4_*`): f686 pelve NN 3,04/8,33/16,63, cauda NN
  1,66/4,79/6,24; f690 pelve NN 11,30/23,85/38,89, cauda 11,03/19,84/
  30,15 — **idênticos aos do GLB `2fd5d1d`**. Renders conferidos (pose
  intacta, sem rasgo visível na `amazon` neste ângulo/distância).
- Nota: o rasgo central que o Lucas viu no `2fd5d1d` (base, close) é do
  reshape, não do Fix B (o fix não toca o vinco: 0,0/0,0); a v6 aprofunda
  o vinco. O julgamento do rasgo no aparelho fica com o dono/coordenador.

## 8. O que aprendi (durável)

- **Um número bom não basta: o render decide.** O CAND tinha pelve
  p90 28,6→8,15 e ainda assim era um fix quebrado — o render mostrou a
  cabeça sumindo. A métrica por região (tronco alto p90 +42 mm) confirmou
  o que o olho viu; a métrica global (corpo todo p90 229→208) escondia.
- **Cadeia TRS é tudo-ou-nada:** restaurar o local verdadeiro de UM osso
  da coluna quebra os descendentes, porque os locais-filhos foram
  autorados contra o pai errado. A uniformização `det^(1/3)` do autor era
  coerência, não preguiça — o preço (a cauda) só se paga com correção
  independente de ossos (blendshape), não com mais TRS.
- **Shear do delta-local é real e irredutível em TRS:** o local B1c do
  `spine.002` tem shear 0,42 — nenhuma escala/rotacao por osso o expressa.
  Antes de propor "restaurar a escala", decompor o local (polar) e olhar
  o off-diagonal.
- **O import do Godot pode falhar silenciosamente numa worktree nova:**
  a primeira renderização saiu com o modelo vazio ("precisa ser uma cena
  3D") — `godot --headless --import` resolveu; sem ele, renders em branco.
- **O importador do Godot reordena os verts do GLB:** mesma contagem,
  mesmo conjunto (NN 0,000000 mm), ordem diferente — delta por índice
  precisa de mapeamento por posição; gêmeos de mesma posição têm delta
  idêntico quando o campo é suave. **Sentido do mapeamento importa:**
  Python→Godot duplica índices de gêmeos (2× delta num, 0× no parceiro
  — rasgo); Godot→Python cobre cada gêmeo exatamente uma vez. Checar
  duplicatas com `Counter` antes de validar.
- **`git stash` é compartilhado entre worktrees:** outro agente pode
  consumir o topo da pilha achando que é o dele. Não usar `stash` para
  atravessar um rebase quando o arquivo não muda entre os commits
  (o checkout carrega a edição); se usar, conferir o hash do stash
  antes do `pop`.
- **Validar a cadeia contra o palco real antes de confiar nos números:**
  probe f686/f690 bateu o Python a 0,00°/0,00 mm — sem isso, o baseline
  quebrado de f690/f692 teria parecido culpa do fix.
