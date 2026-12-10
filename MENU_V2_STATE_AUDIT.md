# Auditoria de estado do Menu V2 — 2026-12-09

**HEAD auditado:** `f483e6f` ("Fix swapped rise/depth axes in boner hips motion"), branch `rose/menu-v2`, worktree `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/`.
**Data da auditoria:** 2026-12-09, ~22:00–22:30 (America/Sao_Paulo).
**Método:** leitura do `~/MEMORY.md`, do `REFERENCE_INDEX_FOR_AI.md`, do `VIDEO_REPRODUCTION_SPEC.md` e dos relatórios em `phase-2-2/` (AUDIT_HYBRID, AUDIT_CLOTH, GLB_BUTTOCKS_FIX_REPORT, DIAG_POSE_RENDER, PELVIS_PLANE001_FINDINGS, PELVIS_BAKE_REPORT, DELTA_POSE_METHOD); verificação de cada afirmação contra o HEAD via `git show`/`git grep`/`git log`; e **verificação visual headless das 7 poses a partir de uma cópia limpa do HEAD** (ver §2). Nada nesta auditoria é afirmação sem fonte: cada número cita commit, relatório ou medição desta auditoria; o resto está marcado como **não verificado**.

**Regra de ouro desta auditoria (decisão do dono, 2026-12-09 15:40):** teste numérico sozinho não aprova — é preciso ver a imagem e comparar com a referência (render Blender). A postura base já passou em checagem numérica 3 vezes com a personagem torcida no aparelho. Por isso a §4 é visual, e o que só o PC/S25 pode julgar está listado na §18 como pendente.

---

## 1. Resumo executivo

| Área | Estado no HEAD `f483e6f` | Veredito |
|---|---|---|
| 7 poses (postura base) | Todas em delta sobre o rest, 177 ossos cada (base: 0, o rest É a pose) | **Entregue e verificado headless** (numérico + visual, §3–§4) |
| Movimento por pose | ride/ass/blow re-derivados no frame delta; boner com fix de eixo (`f483e6f`); cum congelado (fiel à fonte) | **Entregue e verificado headless**; boner ainda tem pêndulo rígido de cabeça (follow-up: re-derivar canais no frame delta) |
| Palco (stage) | Visualizador passivo de poses; aplica pose/movimento direto no esqueleto, **não** via Active Body | **Limitado por arquitetura** — toque, ragdoll e peça controlada dependem do híbrido (§6) |
| Peça | Recalibrada (`ab1015a`); **não aparece como objeto controlado no palco** no HEAD | **Ausente no palco**; bugs A e B encontrados no trabalho não commitado (§7) |
| Masculino | Viewer standalone (`a3091d1`); **nas poses só na árvore sem commit** | **Parcial** — viewer entregue, par nas poses não commitado (§8) |
| Lineart | Tempo real por profundidade (`4dc7f31`); GLB assado + loader retidos, desligados | **Entregue com teto honesto** (sem vincos interiores; §9) |
| Pelve (desenho) | Patches por pose (`875c585`); bake na pele **bloqueado** headless (investigação olhou no arquivo errado) | **Parcial** — patches no lugar, bake é agente da noite (§10) |
| Fluido | Só rótulo/estado no palco (`cum` parece parado — correto quanto ao corpo, errado quanto ao fluido) | **Ausente como visual**; agente da noite (§11) |
| Roupa / tecido | Toggle ON/OFF de visibilidade (`36b5f96`); porte do tecido **NÃO VIÁVEL como especificado** | **Bloqueado** — remoção vai pelo prompt de undress no sandbox (§12) |
| Híbrido (motor) | Na árvore sem commit; base 3,06° (PASS), mas **empurrão 1,36 cm vs 3 cm mínimo — falha pré-existente, nunca passou** | **Não commitado; motor quase lá, empurrão é investigação própria** (§6) |
| Affordance / diálogo / settings V2 | **Não implementados** (só desenho/documentação) | **Ausentes** — affordance é agente da noite (§13) |
| Qualidade (braços + barriga) | Defeito relatado pelo Lucas (braços deformados na `amazon`, barriga fina na `base`) | **Em investigação** — agente de qualidade rodando; não reproduzido nos renders neutros desta auditoria (§4.3) |
| Método bind (malha de bind + pose absoluta) | `hibana_bind_v3.glb` (8.598.476 bytes) surgiu na árvore às 22:18, sem commit, **não verificado** | **Pendente de verificação** (§15) |

**Avaliação de semelhança do Lucas (2026-12-09 22:07): 20–40%** (menos que o chute de 55% do Muse). Meta da noite (2026-12-09 21:59): acordar com o projeto a **70%** de semelhança com os renders/referências. O loop de validação (trabalho → validação visual → melhoria → validação) é o mecanismo; o critério de defeito é estrito — **qualquer mínima discrepância trigga melhoria** (2026-12-09 21:59). Regra de decisão final (2026-12-09 22:03): em dúvida, escolher o que mais nos aproximar do resultado perfeito, sem perguntar.

---

## 2. Método desta auditoria

### 2.1 Cópia limpa do HEAD

Para auditar o que está **commitado** (e não a árvore suja), foi construída uma cópia limpa em `~/workspace/verify_menu_v2/`:

- `git archive HEAD` do worktree `proj-hibana` (133 MB com o `.godot` importado);
- copiadas as 4 texturas `hibana_emit_*.png` + arquivos `.import` correspondentes do worktree (são arquivos não rastreados, então o `git archive` não os inclui);
- import headless com o Godot 4.7.2 (`Godot_v4.7.2-stable_linux.x86_64 --headless --import`), **exit 0 em ~340 s**;
- renders com `delta-tools/render_pose_check.gd` sob `xvfb-run`, um processo Godot por pose (regra da casa: um processo por vez no mesmo projeto).

**Nota:** a primeira tentativa em `/tmp/verify_menu_v2` foi apagada quando o serviço reiniciou no meio do import; a cópia foi refeita em `~/workspace/` (persistente). A cópia de verificação foi removida ao fim da auditoria; os renders estão em `phase-2-2/pose_render_check/`.

### 2.2 Renders produzidos (21 PNGs)

`phase-2-2/pose_render_check/audit_head_<pose>_{side,front,motion}.png`, 7 poses × 3 enquadramentos:

| Pose | `_base_pose` ossos | `DEF-spine` pose scale (antes do motion) | Escala após 60 frames de motion |
|---|---|---|---|
| base | 0 (o rest É a pose) | (1,0; 1,0; 1,0) | (1,0; 1,0; 1,0) |
| ride | 177 | (1,086875; 1,073832; 1,073832) | idêntica |
| ass | 177 | (1,717155; 1,630781; 1,614355) | idêntica |
| blow | 177 | (1,184198; 1,16997; 1,16997) | idêntica |
| boner | 177 | (1,086874; 1,073831; 1,073831) | idêntica |
| cum | 177 | (1,280577; 1,248937; 1,245233) | idêntica |
| amazon | 177 | (1,258273; 1,258273; 1,258273) | idêntica |

Fonte: log do `render_pose_check.gd` desta auditoria. **A escala da `DEF-spine` sobrevive a 60 frames de motion sem mudar em nenhuma pose** — o motion não degrada a postura base. A escala da `ass` (1,72/1,63/1,61) é a maior do conjunto e está ligada ao problema conhecido da escala da cadeia da coluna (§3.4).

**Limitações dos renders desta auditoria:**
- A câmera lateral do script corta a cabeça na `base` (enquadramento da ferramenta de auditoria, **não** defeito do produto).
- Os renders `side`/`front` são do quadro neutro (t=0); o `motion` é do mesmo enquadramento após ~1 s de motion.
- Um erro `ERROR: Condition "status < 0" is true. Returning: ERR_CANT_OPEN` aparece no log de cada invocação headless antes do primeiro render; os PNGs saem com `err=0`. **Causa não investigada nesta auditoria** — registrado aqui para não se perder.

### 2.3 O que esta auditoria NÃO verifica

- **Nada no aparelho (Galaxy S25).** Headless não é aprovação no aparelho. Todas as conclusões visuais aqui são headless e precisam do julgamento do Lucas no PC/S25 (§18).
- **A árvore suja.** O que está na árvore sem commit (híbrido, masculino nas poses, tecido, bind) é auditado a partir dos relatórios e do `git status`/`git diff --stat`, não por render desta auditoria — exceto o `hibana_bind_v3.glb`, que nem sequer foi carregado aqui.
- **A suíte de testes.** Não rodada, por regra da tarefa.

---

## 3. As 7 poses — estado por pose

Método oficial de postura base: **delta** (`DELTA_POSE_METHOD.md`, commit local `d6c0ddb`): aplica-se só o delta (pose do render − rest) sobre o rest de trabalho da `base`, com escala por osso (177 ossos). Causa raiz das poses antes torcidas: o GLB tinha a malha do frame 2 avaliado, enquanto as poses absolutas do Blender eram medidas contra o rest do Blender — dupla aplicação. Dumps de delta vêm de `dump_pose_frame.py`, nunca de `dump_frames.py` (este sobrescreve o osso `root` e deslocou a `amazon`).

### 3.1 Tabela por pose

| Pose | Fonte (.blend) | Frame base / ciclo | Commits (delta → fix) | Verificação numérica | Verificação visual (esta auditoria) |
|---|---|---|---|---|---|
| **base** | — (rest de trabalho; malha é o frame 2 assado) | estática | `35a67bc` | — (referência) | Em pé, ereta, não torcida; cintura esguia (ver §4.3) |
| **ride** | `hibana_ride.blend` | base no frame neutro 231 (não no extremo 241); ciclo 40 frames, 0,6 Hz | `7fee423` → `0c1d31c` → `b4edd4b` → `a46bf39` → `123fa88` (delta) → `42a90e6` (canais re-derivados, Euler YXZ, 26 canais, 1 harmônico) | nádega−coluna +4,2 → **+28,8 mm** (alvo Blender +28,6); verificado em cópia limpa sem híbrido | Agachada, coerente, não torcida; segura o motion; vestido rígido e esvoaçante (ver §4.1) |
| **ass** | `hibana_ass.blend` | ciclo 40 frames, 0,6 Hz, dois pulsos | `c68d3ef` → `1a48aee` → `6a7042d` (delta) → `04dfc23` (3 harmônicos, 23 canais) | coluna Y −14,5 mm (invertido) → **+21,3 mm** (direção correta); resíduo Z da coluna 36,5 → 11,8 mm | Curvada para frente, coerente, não torcida; nádegas lisas de lado neste enquadramento (o defeito "quadrado" é de malha, ver §3.3) |
| **blow** | `hibana_blow.blend` | foco 630–775; fim da ação personagem 693, peça 678; congelada a partir de 694; fluido 722–775 | `b0e7b5e` → `b77ac07` (delta) → `d3c0d82` (BODY_TABLE 13 ossos × 33 frames + fix da dupla contagem da mandíbula) | pixel-diff 0,01 → **4,00 lateral / 0,97 frontal**; mandíbula ~10° por osso | Deitada horizontal, coerente, não torcida; rótulo "fluido 100%" aparece no motion sem nenhum visual de fluido (ver §11) |
| **boner** | `hibana_boner.blend` | foco 200–400; ciclo 40 frames, 0,6 Hz; pico no frame 220 | `f5b5df1` → `bce2ffa` (delta) → **`f483e6f`** (troca dos eixos rise/depth em `_set_hips`, 1 linha em `pose_stage.gd`) | `DEF-spine` neutro→pico (0; +6,3; −30,6) → **(0; +30,6; −6,3) mm** (Blender (0; +44; −5,1)); queda vertical da cabeça −117 → −68,4 mm; exato a 0,1 mm | Agachada, coerente, quase idêntica à `ride` no quadro neutro (a diferença está no motion); não torcida |
| **cum** | `hibana_cum.blend` | foco 740–840; fim da ação personagem 775, peça 831; fluido 779–839 em **três ondas** (779–796, 800–820, 820–839) | `f613ad4` → `9021bb4` → `3612650` (delta) | corpo congelado = fiel à fonte | Agachada, coerente, não torcida; **nenhum fluido visível** — a pose parece parada (ver §11) |
| **amazon** | `hibana_amazon.blend` | base no frame 686; ciclo 20 frames, **1,2 Hz** | `b88da6c` → `e1cf16e` → `e244d60` (delta) → `901c2a4` (fix do estiramento da cabeça, decomposição polar) → `ed81d63` (fix da centralização, dump com root zerado) | — (verificação visual anterior: cabeça/centralização corrigidas) | Ajoelhada/por cima, coerente, não torcida; braços finos no quadro neutro (o defeito relatado pelo Lucas não se reproduz aqui — ver §4.3) |

### 3.2 Limites conhecidos por pose (não resolvidos no HEAD)

- **boner:** o pêndulo rígido de cabeça permanece (lateral X −64 vs −168 alvo). Follow-up: re-derivar os canais da `boner` no frame delta (o fix `f483e6f` corrigiu o eixo, não a rigidez da cabeça).
- **blow:** a medida global da mandíbula continua contaminada pela rotação da cabeça (o fix `d3c0d82` corrigiu a dupla contagem, não a medida).
- **ass / todas:** a escala da cadeia da coluna **não** é dirigida pelo palco (`DEF-spine.002` desvia até 0,287) — o balanço dos seios é parcial. É o agente da noite "escala da cadeia da coluna".
- **ride:** sem assento/apoio — o D1 não engaja (ver §6; o agente da noite "ride com apoio D1" trata disso).

### 3.3 O defeito das nádegas quadradas (malha, não exportação)

Diagnóstico consolidado em `GLB_BUTTOCKS_FIX_REPORT.md` (sem commit):
- Nádegas do Blender são redondas; no Godot a pelve sai alargada/menos redonda: **+30 mm X, +39 mm Y, +56 mm Z**; redondeza 0,69 vs 0,76 no Blender.
- A hipótese de fix no GLB/exportação foi **refutada definitivamente** (2026-12-09 18:49): os pesos do GLB são iguais aos do `.blend`; o efeito dos pesos tem mediana 0,00 mm; matrizes globais exatas melhoram o erro geral mas deixam a pelve igual.
- Causa real: a aproximação delta — o Godot deforma a malha do frame 2 posada em vez da malha de bind/rest (o frame 2 estreita a cintura: ~272 mm no bind → 179 mm).
- Decisão do Lucas (2026-12-09 18:56, opção 1): **malha de bind + pose absoluta + correção de forma do frame 2**. É o trabalho do agente do método bind (§15). **O defeito persiste no HEAD `f483e6f`** — nos renders desta auditoria ele não é óbvio nos enquadramentos largos (a `ass` de lado mostra as nádegas lisas), mas a medição de malha é o que vale, não a impressão do enquadramento largo.

### 3.4 Perfil da Hibana (base de tudo)

`DynamicInteraction/game/rig/hibana.tres`; modelo `res://assets/hibana.glb` (**8.673.672 bytes no HEAD**); esqueleto `ArmatureHibana/Skeleton3D`; pele `body_011`, rosto `head_002`, roupa superior `body_010`, roupa inferior `dress_001`, sapatos `body_009`. Altura 1,595 m, perna 0,9362 m, 927 ossos, 173 ossos DEF no GLB do jogo. **Só a âncora oral foi remedida após o bake de forma**; as demais âncoras podem estar deslocadas. Geometria interna de canal ausente; raio-X é trabalho futuro. Nunca copiar parâmetros anatômicos ou bandas de teste da Rosé/BUBUROSTO/Burnice para a Hibana — medir as bandas dela.

---

## 4. Verificação visual headless (esta auditoria)

Renders `audit_head_*` (cópia limpa do HEAD `f483e6f`, §2). Julgamento feito por leitura direta dos 21 PNGs.

### 4.1 O que se vê — e está coerente

- **Nenhuma pose está torcida.** As 7 poses, em lado e frente, leem como a postura pretendida (em pé / agachada / curvada / deitada / ajoelhada). Não há torção de tronco, membro invertido ou cabeça deslocada em nenhum quadro neutro.
- **As poses seguram o motion.** Os renders `motion` (após 60 frames) mostram a mesma postura, sem deriva nem quebra — consistente com a escala da `DEF-spine` inalterada (§2.2).
- **Lineart visível.** O contorno escuro do realtime outline aparece ao redor das silhuetas em todos os renders (mais nítido na cabeça/capuz e na borda do vestido). É o outline de profundidade do `4dc7f31` — ver §9 para o teto.
- **`ride` e `boner` quase idênticas no quadro neutro.** Esperado: ambas partem de base agachada semelhante (frames 231 e 230) e o render neutro é t=0; a diferença está no motion.
- **`blow` mostra o estado do fluido como texto.** No render `motion`, o rótulo passa a "Pose: Oral / Blow · fluido 100%" — sem nenhum visual de fluido no quadro (§11).

### 4.2 O que NÃO se vê nos renders (ausências confirmadas visualmente)

- **Peça:** não aparece em nenhuma pose. No HEAD, o palco não carrega a peça como objeto controlado (§7).
- **Masculino:** não aparece em nenhuma pose. No HEAD, o palco só carrega a Hibana nas poses; o masculino existe só como viewer standalone (§8).
- **Fluido:** nenhum visual em `blow` (100% no rótulo) nem em `cum` (§11).
- **Patch da pelve:** não distinguível nos renders — os patches são rígidos e ficam quase todos escondidos no quadro neutro (fenda fechada), conforme o relatório do fix. Não dá para confirmar nem negar o patch por estes renders (§10).
- **Ambiente:** não há chão, cama, cadeira ou parede — o palco é um vazio escuro. A `blow` flutua horizontal no ar. É limitação do palco, não da pose (§5).

### 4.3 Braços e barriga — o defeito relatado pelo Lucas

**Braços deformados na `amazon` (Lucas, 2026-12-09 21:45, com o print `~/workspace/user/media_library/image/image-2f2b8fdf.png`):** ombros e cotovelos em ângulos estranhos, braços finos e tortos; não é só essa pose. **Nos renders neutros desta auditoria o defeito NÃO se reproduz:** na `amazon` (lado e frente) e nas demais poses, os braços leem como **finos**, mas sem cotovelo/ombro quebrado visível no quadro neutro. Isso não desmente o print do Lucas — o defeito pode aparecer noutra fase do motion, no aparelho, ou com outra câmera. O agente de qualidade (braços + barriga) está rodando e é quem diagnostica; esta auditoria registra apenas que o quadro neutro headless não reproduz o defeito.

**Barriga fina na `base` (Lucas, 2026-12-09 21:43):** no render frontal da `base`, a cintura (na altura do cinto) lê como esguia em relação a quadril e ombros, e a barriga abaixo do cinto está coberta pelo vestido. **Visualmente consistente com a observação do Lucas.** A medida quantitativa (largura da barriga/cintura na `base` parada vs Blender) está com o agente de qualidade; o fix estrutural é o método bind (§15), que corrige a forma (a cintura do frame 2 é ~179 mm vs ~272 mm no bind).

### 4.4 Defeitos visuais menores observados nos renders

- **Vestido rígido.** O vestido/ casaco não acompanha o corpo: na `amazon` em motion ele vira um cone branco e rígido; na `ride` de lado, esvoaça como massa dura. Consistente com "a roupa ainda meio bugada" (Lucas, PC, 2026-12-09 16:56) e com o veredito do tecido (§12).
- **Franja branca junto ao cabelo** no render frontal da `ass` — consistente com o limite conhecido do lineart em cabelo fino de lado (§9).
- **Cabeça cortada** no render lateral da `base` — enquadramento da ferramenta de auditoria (§2.2), não defeito do produto.

---

## 5. Palco (stage) — o que é e o que falta

O palco (`ui/menu_v2/pose_stage.gd`, `menu_v2.tscn`) é, no HEAD, **um visualizador passivo de poses**: aplica a postura base e o motion diretamente no esqueleto, em vez de dirigir o Active Body como autoridade motora. Consequências medidas e observadas:

- **Toque, ragdoll e controle da peça não existem no palco.** O `apply_grip` existe no código V1 (`gameplay/adult_interaction.gd`, `rig/active/active_body.gd`), mas **não** está ligado ao palco V2 (verificado por `git grep` no HEAD: nenhum `apply_grip`/`touch`/`grip` em `ui/menu_v2/`).
- **Sem ambiente.** Não há chão, cama, cadeira ou parede; as poses flutuam no vazio (§4.2). O quarto (TinyLivingPack) é trabalho futuro, pós-correção/S25.
- **Sem tela de settings V2.** O Menu V1 continua acessível por um botão "Menu V1" no menu principal V2 (`1d3c7ed`); a tela de settings V2 não existe (adiada para o dia — UI, não semelhança).
- **Registro só descobre `hibana_*`.** Verificado no HEAD: o registry lista apenas `res://poses/hibana_<id>.gd` — Burnice/BUBUROSTO/Rosé estão fora da seleção do Menu V2, por decisão do dono (Hibana é a única personagem selecionável; Burnice depreciada mas preservada, não apagada).
- **Câmera por pose é fixa e enquadrada só para ela.** O enquadramento do par (ela + ele) é agente da noite (§16); a verificação do masculino nas poses já apontou que a câmera atual corta o par.
- **Entrada no N2 (durante esta auditoria):** o remoto avançou `f483e6f..ef998c2` com o olhar para trás (ver §16.1). O worktree local desta auditoria ainda está em `f483e6f` e **não** foi atualizado (a auditoria é só documentação e não toca na árvore do jogo).

---

## 6. Híbrido (motor) — na árvore, sem commit

O híbrido (`ui/menu_v2/hybrid_controller.gd` + fiação no palco) é o caminho para o palco deixar de ser passivo: dirigir a física com o render como alvo, em vez de colocar os ossos diretamente. Estado (relatórios e `git status`; **não** commitado, **não** verificado por render nesta auditoria):

| Medida (sonda `probe_hybrid.gd`, `base`) | Antes | Depois do fix de pé/caixa/juntas/postura | Depois do retrabalho do tronco |
|---|---|---|---|
| max_deg (16 papéis) | 53,74° | 19,39° | **3,06°** (peito; todos ≤ 4°) |
| pelvis_dy | −0,130 m (afundava) | −0,011 m | −0,011 m |
| support | — | 2,000 | 2,000 |
| pés | — | 2,5° / 2,3° | — |
| recuperação | 2,317 s | — | **0,213 s** (limite 1,5 s) |
| **empurrão** | 0,0175 m | 0,0188 m | **0,0136 m (1,36 cm) vs mínimo 3 cm — FALHA** |

**O que foi corrigido no caminho:** perna medida por `get_bone_global_rest` (0,1978 → 0,9362 m — o bug real); caixa do pé (0,0146; 0,0468; 0,0400) → **(0,0693; 0,1187; 0,1891) m**, base no chão, centro sob o tornozelo; limites de junta da Hibana medidos no frame da junta (quadril (45, 90, 145), joelho (4, 160), tornozelo (55, 65, 50)); postura vazia (`stance={}`) tratava todo pé como balançando (~37 N para cima). Retrabalho do tronco: feedforward de gravidade para tronco ereto reativado atrás do flag `gravity_comp_erect` (padrão falso → V1/BUBUROSTO inalterados por construção; só `hibana.tres` o liga) + `TRUNK_SPRING_FACTORS` (lombar 6, peito 192, cabeça 6, superior 10, só mola angular).

**Correções ao registro (importantes):**
1. O híbrido **NÃO carrega `hibana_muscles.tres`** (`core.settings resource_path=''` vs `profile.muscle_settings` — instância nova com defaults; rigidez Coluna 100, max_torque 100). O teste de rigidez 100→240 do agente anterior foi **vácuo** (testou um arquivo que o híbrido nunca carrega).
2. O "push=true" do agente do pé **não se reproduz** com a sonda oficial (1,88 cm sem o flag).

**O empurrão é o bloqueador estrutural:** 1,36 cm vs 3 cm mínimo, **falha pré-existente, nunca passou na ROSE** (original 1,75 cm; estado pé-fixado 1,88 cm; insensível ao fator do peito: 1,36–1,42 cm de ×24 a ×192 — o empurrão é limitado pelo acoplamento linear / pernas apoiadas no chão, não pela mola angular). Precisa de investigação própria — é o agente da noite "empurrão".

**Regressão `ride`:** max_deg 87,73° (antes 87,57° — sem regressão), support 0 → 1,000 — continua falhando pelo bloqueador próprio (sem assento/apoio, D1 não engaja).

**Consequência:** toque via `apply_grip` e peça em linha reta continuam bloqueados até o motor passar. Os hunks do tronco são isoláveis via plumbing a partir do HEAD `f483e6f` (o fix da `boner` entrou no meio da sessão e só tocou `pose_stage.gd`). **Não commitado.**

---

## 7. Peça — recalibrada, ausente do palco

**No HEAD (`ab1015a`):** `penis_hibana.glb` reorientado (haste ao longo de +Y, origem no meio da haste → base na origem, haste para −Z). Base-à-ponta 124,4 mm; `TIP_LENGTH` .141 → **.124**; esferas do sensor [−.065, −.135] → **[−.057, −.119]**, raio .042 → .035; `TIP_RADIUS` .037 → **.022**; `SHAFT_RADIUS` .031 → **.024**. Erro da ponta 0,4 mm. **A peça não aparece como objeto controlado no palco no HEAD** — confirmada a ausência nos renders desta auditoria (§4.2).

**Trabalho na árvore sem commit (masculino nas poses):** dois bugs reais encontrados e corrigidos:
- **Bug A — rotação da pose:** a conjugação `C @ M @ Cinv` estava errada; o correto é `C @ M` (Godot +Y agora casa com Blender +Y: ~0° na raiz a ~12° na ponta; raiz/ponta 0,00 mm nas 6 poses).
- **Bug B — inverse binds do GLB:** a malha estava ligada no rest de Edit do Blender, não no rest do frame 2; os ibm antigos alavancavam vértices por metros — era isso a haste torta. Patch aplicado (ibm = `C @ inv(matrix_local_edit) @ Cinv`, 15 binds).
- **Pendente na peça:** a malha sai superestirada, ponta ~0,13 m fora do osso da ponta; a haste renderiza escura/preta no solo. Causa provável: escalas da pose (1,65–2,5, de STRETCH_TO/CHILD_OF) superestiram a malha ligada no rest de Edit. Próximo passo: re-exportar a peça do Blender com o armature aplicado (armature identidade, como a exportação do masculino) — ou corrigir a escala da pose para a razão de comprimento do osso.
- **Não reiniciar:** a investigação de versões do pênis foi parada pelo Lucas em 2026-12-09 19:35 ("nao precisa ver as versoes do penis pode parar esse agente. depois eu vou ver e avaliar") — agente `ca91d2aa` cancelado antes de terminar; tratar como incompleto, não como "nada encontrado". O Lucas avalia as versões ele mesmo depois.

**Controle da peça (decisão do dono):** "O controle da peça deveria somente distanciar em reta do alvo e aproximar e introduzir, nao ir para os lados nunca!" — é o agente da noite "controle da peça em linha reta". **Não implementado no HEAD.**

---

## 8. Masculino — viewer entregue, par nas poses não commitado

**Viewer standalone (`a3091d1`, no HEAD):** `assets/male.glb` (1,80 m, perna 0,865 m, 80 kg, 924 ossos), perfil medido, viewer "Male (Sam)". O viewer sozinho foi explicitamente insuficiente para o Lucas.

**Nas poses (árvore, sem commit):** `MALE_BASE_POSE` (177 ossos, delta v2) + `male_base_pose()` nas 6 poses; o palco carrega o masculino junto; verificação v2: **0,00 mm** de resíduo em todas as poses. Render da `ride`: masculino reclinado na diagonal, cabeça levantada à esquerda, pelve no chão — coerente com o frame 231 do Blender. Ressalvas: a cabeça dele ~36 mm abaixo do alvo corrigido; o enquadramento da câmera corta o par (enquadrada só para ela). **Bloqueador resolvido durante a sessão:** o `hibana.glb` tinha sido reparenteado pelo agente do bind (membros DEF sob ORG-*), quebrando o carregamento do palco ("Hierarquia inválida"); voltou ao HEAD (8.673.672 bytes) e o palco carrega a Hibana de novo.

---

## 9. Lineart — tempo real, com teto honesto

**No HEAD (`4dc7f31`):** lineart em tempo real por detecção de borda em espaço de tela, só por profundidade, computada a cada quadro; cobre Hibana, masculino, peça e patch da pelve. O GLB assado + loader foram retidos, desligados. **Teto honesto:** vincos interiores onde a profundidade é contínua mas as normais viram **não** podem ser detectados em Compatibility. O rabisco preto de lineart ao redor da cabeça/corpo nos renders laterais é pré-existente (lineart assado deslocado de lado).

**Observado nesta auditoria:** o contorno está visível ao redor das silhuetas em todos os renders (§4.1); há uma franja branca junto ao cabelo fino no render frontal da `ass` (§4.4) — consistente com o limite conhecido de franja em cabelo fino de lado. **Qualidade do lineart é agente da noite** (§16); o julgamento no PC do Lucas está pendente (§18).

---

## 10. Pelve — patches no lugar, bake é agente da noite

**Patches por pose (`875c585`, no HEAD):** só `ride`, `amazon` e `cum` mostram patches (`ride` usa `Plane.001`; `amazon`/`cum` têm o próprio `pussy`); `ass`/`base`/`blow`/`boner` não têm nenhum. O patch é rígido, não deforma; fica quase todo escondido no quadro neutro (fenda fechada). Julgamento do Lucas no PC pendente.

**Bake do desenho na pele — BLOQUEADO headless** (`PELVIS_BAKE_REPORT.md`, commit local `69eb9a0`): a investigação olhou no arquivo errado — o desenho é um objeto separado, `Plane.001`, em `hibana_ride.blend` (`PELVIS_PLANE001_FINDINGS.md`). O caminho correto (decidido pelo Lucas): assar o desenho da pelve na pele e deixar o rig abri-lo, como nos renders. **É o agente da noite "bake do desenho da pelve".** O critério para o trabalho de toque continua sendo o V29 (abertura lateral das nádegas, nunca uma cratera).

---

## 11. Fluido — só rótulo; o visual renderizado falta

**No HEAD:** o palco mostra o fluido só como rótulo (quantidade/estado). Consequência visível: a `cum` parece parada — o que é **correto quanto ao corpo** (no source o corpo está congelado; o fluido tem três ondas nos frames 779–796, 800–820, 820–839) e **errado quanto ao fluido** (nenhum visual). O `blow` chega a "fluido 100%" no rótulo sem nada no quadro (§4.1).

**Requisitos (spec):** o fluido tem que ficar idêntico ao fluido desenhado do amplected (Grease Pencil `cum` / `CUM.002`), mesmo que o jato do Claude seja descartado; gozar dentro completo na vagina e na boca, permanecendo no loop e vazando/escorrendo/gotejando por gravidade depois (V6-D2: escorrimento sobre as coxas internas com a peça fora; V4: filete entre as nádegas até o lençol; V8/V15: gotejamento por gravidade, poça/estrias). Gramática: a zona de contato separa as gramáticas (oral: aéreo em 3 de 8; traseira: nunca jato aéreo, sempre depositado). Não há "reação ao fluido" em nenhum vídeo. **Fluido renderizado é agente da noite** (§16).

---

## 12. Roupa / tecido — toggle no palco, porte não viável

**No HEAD (`36b5f96`):** toggle provisório de visibilidade, botão "Roupa: ON/OFF" no canto superior direito. Interação com roupa significa **mover e remover** peças, não ligar/desligar visibilidade.

**Porte do tecido (árvore, sem commit) — veredito: NÃO VIÁVEL como especificado** (2026-12-09 20:24; `AUDIT_CLOTH.md`, commit local `c0828d4`, 21/21 checagens reproduzidas duas vezes):
- Drapê **passa**: 481 partículas, 889 tris, 2618 restrições; skinning por CPU PASS, erro máximo 0,0667 mm; drapê 5 s: lowest_y 0,5222 m, penetração 2,31 mm (limite 5 mm), estiramento 9,00% (limite 10%), sem NaN.
- **Falhas:** custo por passo **média 82,3 ms, p95 113,8 ms** (limite < 33 ms a 30 Hz); puxar: segue 0,2035 m e volta 0,0 mm, mas penetração 21,07 mm e estiramento 77,47%; **remover: nunca sai do corpo (inf s)**, penetração 43,64 mm, estiramento 3593%.
- **Prova estrutural:** o vestido é efetivamente um tubo fechado (980 arestas são costuras soldadas, não aberturas); a cintura (0,13) tem que passar pelo quadril (0,23) = 77% de estiramento; o topo (0,11) tem que passar pelos ombros (0,40).
- Opções para o Lucas (indecisas na época): (1) aceitar só o drapê e manter a remoção como fade/visibilidade; (2) relaxar o limite de estiramento só durante puxar/remover; (3) reescrever o solver para tempo real.

**Caminho adotado:** prompt de undress para o Claude (`~/workspace/sandbox-ragdoll/SANDBOX_CLOTH_UNDRESS_TASK.md`, 6.824 bytes, grep zero ROSE/BUBUROSTO/greenspyder/Blender/Hibana/Burnice) — pede: peça redesenhada para ser removível dentro do limite de estiramento (abertura real, fenda, ou top + saia separados); auto-remoção com as próprias mãos dela (ligadas aos braços, nunca mão flutuante); remoção pelo usuário (mão externa simulando toque); solver em tempo real (< 33 ms/quadro a 30 Hz em GDScript); testes PASS/FAIL. **Aguardando o Lucas enviar ao Claude.** Meta futura (Lucas, 2026-12-09 20:27): ela tira a própria roupa, ou o usuário tira a roupa dela se quiser, como nas referências (V12 auto-remoção, @smug blue fawn; V20 — ela puxa o jeans para baixo com as duas mãos, a roupa desce mas não some).

---

## 13. Affordance / diálogo / settings V2 — ausentes

**Affordance — não implementado no HEAD.** O desenho está registrado (`CONTROL_INTERFACE_DESIGN.md` §4.2 item 5, §4.3 tabela, §4.6; `AFFORDANCES_AUDIT.md`): uma bolinha azul de luz acima dos locais interagíveis; some ao interagir ou por um interruptor no canto como o do olho; uma linha branca mais bonita pode mostrar a direção da interação; sem X na linha; clicar fora dispensa. **É agente da noite** (§16) — o Lucas reforçou em 2026-12-09 21:47 que o affordance (permitir interação com as poses) é bem importante.

**Diálogo — não implementado; fora do foco da noite.** A ideia registrada (Lucas, 2026-12-07 20:46, FUTURO): quando o usuário agarra e move ela de um jeito que parece tentativa de deixá-la numa posição, ela PERGUNTA (legenda) se quer que ela fique naquela posição; se aceitar, ocorre a transição normal com o **fade**; se recusar/não responder, nada muda. A escolha de pose passa a acontecer pelo diálogo. A direção da noite (2026-12-09 21:43) é explícita: **não focar agora em diálogo nem quarto**.

**Settings V2 — não existe.** Adiado para o dia (UI, não semelhança — adiado, não cancelado). O Menu V1 segue acessível pelo botão no menu V2 (`1d3c7ed`).

**Outros itens de interação não implementados no HEAD:** controle da peça por intenção, locais configurados, troca de modo, affordances de blue-ball/white-line; as definições de modo precisam de decisão do Lucas quando forem desenhadas.

---

## 14. Defeitos conhecidos — lista consolidada

| # | Defeito | Fonte | Estado |
|---|---|---|---|
| 1 | Nádegas quadradas (pelve +30/+39/+56 mm; redondeza 0,69 vs 0,76) | `GLB_BUTTOCKS_FIX_REPORT.md` | **Aberto** — fix é o método bind (§15) |
| 2 | Barriga/cintura fina na `base` parada | Lucas, 2026-12-09 21:43 | **Em investigação** — agente de qualidade; medida quantitativa pendente |
| 3 | Braços deformados na `amazon` (e outras poses) | Lucas, 2026-12-09 21:45 + print | **Em investigação** — agente de qualidade; não reproduzido no quadro neutro headless (§4.3) |
| 4 | Empurrão 1,36 cm vs 3 cm mínimo (nunca passou na ROSE) | sonda `probe_hybrid.gd` | **Aberto** — investigação própria, agente da noite |
| 5 | `ride` sem assento/apoio (D1 não engaja; max_deg 87,73°) | sonda `probe_hybrid.gd` | **Aberto** — agente da noite "ride com apoio D1" |
| 6 | Pêndulo rígido de cabeça na `boner` (lateral X −64 vs −168) | agente da `boner` (`f483e6f`) | **Aberto** — follow-up: re-derivar canais no frame delta |
| 7 | Medida global da mandíbula da `blow` contaminada pela rotação da cabeça | agente da `blow` (`d3c0d82`) | **Aberto** |
| 8 | Escala da cadeia da coluna não dirigida pelo palco (`DEF-spine.002` até 0,287) | agente do movimento (`d3c0d82`) | **Aberto** — agente da noite |
| 9 | Boca não abre exatamente ao tamanho da peça | spec / decisão | **Aberto** — agente da noite |
| 10 | Fluido sem visual (só rótulo) | §11 | **Aberto** — agente da noite |
| 11 | Peça ausente do palco; peça superestirada no trabalho não commitado (ponta ~0,13 m fora) | §7 | **Aberto** — agente da noite (controle em linha reta) + re-exportação |
| 12 | Roupa rígida (vestido não acompanha o corpo) / remoção impossível | §12 | **Bloqueado** — prompt de undress aguardando o Lucas |
| 13 | Palco passivo (sem toque/ragdoll) | §5 | **Aberto** — depende do híbrido (§6) |
| 14 | Lineart sem vincos interiores; franja em cabelo fino de lado | §9 | **Limite conhecido** — agente da noite (qualidade) |
| 15 | Sem ambiente (chão/cama/quarto) | §5 | **Futuro** — pós-correção/S25 |
| 16 | Câmera corta o par (enquadrada só para ela) | §8 | **Aberto** — agente da noite "câmeras para o par" |
| 17 | `ERR_CANT_OPEN` em cada invocação headless | §2.2 | **Não investigado** |

---

## 15. Trabalho na árvore sem commit (no momento da auditoria)

`git status` no worktree `proj-hibana` (HEAD local `f483e6f`):

| Arquivo | Mudança | Trabalho |
|---|---|---|
| `assets/penis_hibana.glb` | modificado (78.852 → 351.776 bytes) | Peça — bugs A e B (§7) |
| `poses/hibana_{ride,ass,blow,boner,cum,amazon}.gd` | modificados (+216 linhas cada) | Masculino nas poses: `MALE_BASE_POSE` + `PENIS_BASE_POSE` (§8, §7) |
| `rig/active/active_body.gd` | modificado (+72/−) | Híbrido — tronco (§6) |
| `rig/character_profile.gd` | modificado (+13) | Híbrido — flag `gravity_comp_erect` (§6) |
| `rig/hibana.tres` | modificado (+10) | Híbrido — flag ligado só para a Hibana (§6) |
| `ui/menu_v2/pose_stage.gd` | modificado (MM, +250/−) | Híbrido + masculino nas poses |
| `ui/menu_v2/hybrid_controller.gd` | não rastreado | Híbrido (§6) |
| `ui/menu_v2/stage_cloth.gd`, `stage_cloth_driver.gd` | não rastreados | Tecido — porte NÃO VIÁVEL (§12) |
| `tools/dump_skeleton.gd` | não rastreado | Ferramenta de sonda |
| `assets/hibana_bind_v3.glb` | não rastreado (8.598.476 bytes, 2026-12-09 22:18) | **Método bind — ver abaixo** |
| `.godot/`, texturas `hibana_emit_*`, `*.uid` | não rastreados | **Não versionar** (regra da casa) |

### 15.1 Método bind — agente original terminou sem relatório; substituto produziu um GLB

- O agente original do método bind (`18bd03d8`, desde 18:56) **terminou às 22:00 sem relatório final, sem commit e sem GLB novo**. O trabalho intermediário dele existe só em `phase-2-2/delta-tools/` (scripts `build_bind_glb*.py`, `compute_absolute_pose*.py`, `verify_bind_abs.py`, `verify_bind_glb.py`, dados `bind_glb.npz`, `body011_bind.obj`, até 19:59).
- **Agente substituto lançado 2026-12-09 22:00** para retomar do intermediário e concluir o método bind (GLB da malha de bind + poses absolutas + correção de forma do frame 2), com relatório final obrigatório.
- O substituto produziu **`assets/hibana_bind_v3.glb` (8.598.476 bytes) às 22:18** — não rastreado, **não verificado, não commitado**. Antes de o bind superseder o estado delta, ele tem que provar dimensões/redondeza da pelve e todas as poses.
- Incidente no caminho: o `hibana.glb` foi reparenteado pelo agente do bind (membros DEF sob ORG-*), quebrando o carregamento do palco; voltou ao HEAD (8.673.672 bytes) e o palco carrega a Hibana de novo.

---

## 16. Agentes da noite — plano decidido e estado

**Plano (Lucas, 2026-12-09 21:51, DECIDIDO): 12 novos agentes além dos 4 que estavam rodando.** A lista decidida: fluido renderizado; controle da peça em linha reta; escala da cadeia da coluna; boca abre exatamente ao tamanho da peça; bake do desenho da pelve; documentação e auditoria completa (esta); empurrão; ride com apoio D1; affordance; câmeras para o par; lineart qualidade; olhar para trás (N2). Os 3 que faltavam (câmeras, lineart, N2) foram propostos pelo Muse e aceitos no plano. Qualidade (braços + barriga) já rodava por fora, no agente dos braços (com a medição da barriga adicionada 21:51). As configurações do V2 ficam para o dia (UI, não semelhança — adiado, não cancelado). Direção revisada (21:43): o gargalo é a **semelhança natural com os renders e as referências amplected** — os agentes da noite focam nisso; **não focar agora em diálogo nem quarto**.

**Loop de validação (Lucas, 2026-12-09 21:51, DECIDIDO):** quando cada agente da noite terminar, criar um novo agente de **validação** que observa como fica a pose/personagem (render no Godot vs render Blender/referências, visualmente) e, se encontrar defeitos, **ativar outro agente de melhoria**. Critério de defeito (21:59): **qualquer mínima discrepância** trigga melhoria — não há discrepância "pequena demais para corrigir". Meta (21:59): **70% de semelhança amanhã de manhã**. Avaliação do Lucas (22:07): **20–40%** hoje.

### 16.1 Entregue durante esta auditoria — olhar para trás (N2)

**Commit `ef998c2`, push `f483e6f..ef998c2` (remoto `rose/menu-v2` em `ef998c2`), 2026-12-09 22:19.** Só 1 arquivo, só os hunks do N2 (73 inserções, 2 deleções): `pose_stage.gd`. Nas poses traseiras (`ass`, `ride`, `boner` — face `"back"`), a câmera corta para um **close frontal do rosto por 4 s a cada 20 s** (janelas [0,4), [20,24), [40,44)...), como as janelas do V15 (~0–5, ~20–23, ~40–47 s). O close mostra o **rosto em 3/4, os dois olhos visíveis, cabeça e ombros no alto do quadro**, câmera levemente abaixo do rosto (POV baixo do V15). É um **corte** (troca instantânea). Nas poses frontais não há corte. Detalhe que decidiu o acerto: a direção do rosto é o **eixo Z local da cabeça** (`DEF-spine.006`) — a primeira tentativa (frente do corpo +Z) mostrou a nuca/topo da cabeça, porque nas poses traseiras a cabeça já está virada. Verificação do agente: timing certo (`in_cut=true` em t=1,2,3 e 20–23; `false` em 4–19 e 24–25); visual: rosto em 3/4 nos 3 cortes, vista traseira inalterada fora do corte, `blow` sem corte. Limites: o corte é só câmera — nenhuma pose foi modificada; a variante do olhar em pose (~135°, cabeça+tronco) é outro trabalho; na `ride`, as mãos aparecem grandes na parte de baixo do close-up (posição das mãos da pose — a validar). **Agente de validação do N2 lançado 2026-12-09 22:19.**

**Nota de escopo desta auditoria:** os renders da §4 são do HEAD local `f483e6f` (o HEAD no início da auditoria). O N2 é só câmera — não muda nenhuma pose — então os renders de pose continuam válidos; o corte em si foi verificado pelo próprio agente do N2 (timing + visual, acima). O worktree local desta auditoria **não** foi atualizado para `ef998c2` (a auditoria é só documentação e não toca na árvore do jogo); o pull fica para o agente principal.

---

## 17. Correções ao registro

1. **`DIAG_POSE_RENDER.md` (seção da `boner`) está desatualizado num ponto:** diz que o fix "não está commitado — aguardando confirmação do dono". O fix foi **commitado como `f483e6f` em 2026-12-09 21:32** (e empurrado `d3c0d82..f483e6f`). O resto da seção (números da verificação) continua válido.
2. **Híbrido não carrega `hibana_muscles.tres`** (§6) — o teste de rigidez 100→240 citado em registros anteriores foi vácuo.
3. **O "push=true" do agente do pé não se reproduz** com a sonda oficial (§6).
4. **O bake da pelve olhou no arquivo errado** (§10) — o desenho é `Plane.001` em `hibana_ride.blend`, não parte do shader da pele.
5. **Contagem dos agentes da noite:** a mensagem de 21:47 contou 13 (12 + affordance) e a lista decidida de 21:51 nomeia 12 itens incluindo o affordance. Vale a lista, não a contagem.
6. **Atribuição do `hibana_bind_v3.glb`:** é do agente substituto do bind (lançado 22:00), não do agente original (que terminou 22:00 sem GLB) — ver §15.1.

---

## 18. O que falta julgar no PC/S25 (pendente — nada disto é aprovado por esta auditoria)

- Lineart em tempo real (`4dc7f31`) no PC.
- Patches da pelve por pose (`875c585`) no PC.
- Cabeça/centralização da `amazon` (`901c2a4`, `ed81d63`) no PC.
- Poses delta no PC/S25 (a `ride` foi confirmada no PC em 2026-12-09 16:56 — "bem melhor"; as demais aguardam julgamento).
- Toggle de roupa (`36b5f96`) — o Lucas já disse no PC que a roupa continua meio bugada.
- Viewer do masculino (`a3091d1`) e, quando commitar, o masculino nas poses.
- Fix da `boner` (`f483e6f`) no PC.
- Olhar para trás N2 (`ef998c2`, no remoto) no PC — e a validação do N2 (agente lançado 22:19).
- Braços deformados / barriga fina — julgamento do Lucas sobre o fix do agente de qualidade, quando ele entregar.
- **Nenhuma porcentagem de semelhança pode ser derivada desta auditoria headless.** A avaliação que vale é a do Lucas no aparelho (20–40% em 22:07); a meta é 70% amanhã de manhã.

---

## 19. Fontes

- Commits no branch `rose/menu-v2` (worktree `proj-hibana`): `35a67bc`, `7fee423`, `0c1d31c`, `b4edd4b`, `a46bf39`, `123fa88`, `42a90e6`, `c68d3ef`, `1a48aee`, `6a7042d`, `04dfc23`, `b0e7b5e`, `b77ac07`, `d3c0d82`, `f5b5df1`, `bce2ffa`, `f483e6f`, `f613ad4`, `9021bb4`, `3612650`, `b88da6c`, `e1cf16e`, `e244d60`, `901c2a4`, `ed81d63`, `36b5f96`, `a3091d1`, `1d3c7ed`, `4dc7f31`, `875c585`, `ab1015a`, `cfc8fa6`, `2965d97`, `561055a`; remoto `ef998c2` (N2, §16.1).
- Relatórios em `phase-2-2/`: `DELTA_POSE_METHOD.md` (`d6c0ddb`), `AUDIT_HYBRID.md` (`426295c`), `AUDIT_CLOTH.md` (`c0828d4`), `GLB_BUTTOCKS_FIX_REPORT.md`, `DIAG_POSE_RENDER.md`, `PELVIS_PLANE001_FINDINGS.md`, `PELVIS_BAKE_REPORT.md` (`69eb9a0`), `DIAG_POSE_RENDER.md`, `CONTROL_INTERFACE_DESIGN.md`, `AFFORDANCES_AUDIT.md`.
- Renders desta auditoria: `phase-2-2/pose_render_check/audit_head_<pose>_{side,front,motion}.png` (21 PNGs, cópia limpa do HEAD `f483e6f`, Godot 4.7.2 headless + Xvfb, `delta-tools/render_pose_check.gd`).
- Decisões do dono citadas: `~/MEMORY.md` (2026-12-06 a 2026-12-09 22:19) e `~/workspace/rose-1.4.10/AGENTS.md` (regras da casa).
- Spec e índice: `VIDEO_REPRODUCTION_SPEC.md` (§2.1–§2.29), `REFERENCE_INDEX_FOR_AI.md`.
