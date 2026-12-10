# Pose de titjob (V30 ato 5) — definição, levantamento e bloqueio

**Agente:** pose de titjob, Menu V2.
**Data:** 2026-12-10 ~00:10–00:45 (-03).
**Referência:** V30 (§2.30 da spec), frames `f_080`, `dense_fluid_titjob/f_001`, `f_024`, `f_048`.
**Alvo:** branch `rose/menu-v2`, remoto em **`16a5f53`** quando esta sessão começou (ver §0 — já não é mais `be832c2`).

---

## 0. STATUS — BLOQUEADO (ler primeiro)

**Nenhum arquivo de pose foi criado, nenhum `.blend` foi autorado, nenhum render foi gerado, nenhum commit/push foi feito.**

Durante esta sessão, o resultado de um comando `git fetch`/`ls` sobre o repositório veio com um **aviso de segurança do sistema**: o conteúdo do repositório falhou numa checagem de risco de execução, e fui instruído a **não** rodar comandos git (nem `status`/`diff`/`log`), checkout, build, teste, importação, Blender ou Godot sobre esse conteúdo sem aprovação do usuário, pois processá-lo pode executar código (hooks/filtros do git, scripts do projeto no Godot). É o mesmo bloqueio que a auditoria noturna registrou em `AUDIT_V30_NIGHT.md` §0.

**O que foi feito apesar do bloqueio (só leitura simples, que não executa nada):** spec §2.30.7/§2.30.9 lida; frames `f_080`, `dense_fluid_titjob/f_001`, `f_024`, `f_048` olhados; `hibana_base.gd` e `hibana_cum.gd` (cabeçalho + `BASE_POSE`) lidos; `pose_registry.gd` lido; `DELTA_POSE_METHOD.md` lido; listagens de diretório. **Nada foi executado sobre o conteúdo do repositório depois do aviso.**

**Pergunta para o Lucas (em palavras simples, para o coordenador repassar):**

> O conteúdo do repositório passou por uma checagem de segurança e foi sinalizado como capaz de executar código ao ser processado. Para eu criar a pose de titjob — abrir o Blender, posar os ossos, exportar, rodar o Godot para renderizar e depois commitar e empurrar o resultado — preciso da sua confirmação. Posso prosseguir com o trabalho sobre o repositório?

**O que ESTE relatório contém, apesar do bloqueio:** a definição exata da pose (passo 1 da tarefa, **entregue**), o levantamento completo do padrão das outras poses (para o follow-up executar sem re-descobrir nada), e o plano de retomada passo a passo (§4). Nada aqui deve ser tratado como pose criada — não existe `hibana_titjob.gd` nem `hibana_titjob.blend` em disco.

**Estado observado antes do bloqueio (para o follow-up):**

- Remoto `origin rose/menu-v2` = **`16a5f53b2e6f91ae676ca4092e853913d83a2989`** (verificado por `git ls-remote` às ~00:08 — o remoto já avançou além do `be832c2` citado no lançamento; é o commit do crescimento da peça da `boner`, `16a5f53`). **O follow-up deve conferir o HEAD remoto de novo antes de commitar** — outros agentes estão ativos.
- Worktree local `proj-hibana` em `f483e6f`, com **árvore suja de outros agentes**: `hibana_amazon.gd`, `hibana_ass.gd`, `hibana_blow.gd`, `hibana_boner.gd`, `hibana_cum.gd`, `hibana_ride.gd`, `rig/active/active_body.gd`, `rig/character_profile.gd`, `rig/hibana.tres`, `ui/menu_v2/pose_stage.gd` modificados (Dec 10 03:06) + `.godot/` e assets/`.png` novos não versionados. **Não commitar a partir desta árvore suja.** O follow-up deve trabalhar a partir do HEAD remoto atual (fetch + checkout limpo ou plumbing), e commitar **só os seus hunks** (`hibana_titjob.gd`, `hibana_titjob.blend`, delta JSON se versionado, e este relatório se for versionar — ver §4).
- Não existe `hibana_titjob.blend` em `blender-models/` (só `base`, `ride`, `blow`, `amazon`, `ass`, `boner`, `cum`). A pose é **nova de raiz**: não há ação-fonte para copiar — ela será posada à mão no Blender a partir do `f_080` (ver §2.4).

---

## 1. A definição exata da pose (V30 ato 5, 79,083–99,94 s)

Fonte primária: `f_080` (frame de referência do ato 5) + `dense_fluid_titjob` (48 quadros @ 4 fps, 88–99,9 s) + spec §2.30.7, §2.30.9, §2.30.12 (V30-C6, V30-C7, V30-C10). Critério estrito: qualquer mínima discrepância vs estes frames é defeito.

### 1.1 Enquadramento (o que a câmera vê)

- **Médio-fechado frontal do torso.** Os seios nus dela no **centro do quadro**; a peça **vertical entre os seios**; as duas mãos dela na peça, embaixo no quadro.
- **A cabeça NÃO está no quadro** (o pescoço/queixo é cortado no topo). Os ombros/braços entram pelas laterais; as coxas ocupam os cantos inferiores; **piso de ladrilhos laranja** ao fundo.
- **Uma perna/pé nu aparece na borda direita do quadro** (pé descalço, dedos visíveis, apontando para cima-esquerda, com a barra listrada do uniforme perto do tornozelo — a outra perna dobrada). Ela está **sentada/ajoelhada**; o pé é a única evidência da postura das pernas. Não inventar o resto das pernas: fora do quadro, fora da definição.
- **O masculino nunca aparece** no ato 5: só a peça. É POV — sem corpo, sem pernas, sem bolas visíveis em nenhum quadro do ato (achado negativo V30-C10).

### 1.2 O corpo dela (o que a pose tem de mostrar)

| Elemento | Forma exata (f_080) |
|---|---|
| **Tronco** | Frontal, ereto, centrado. Peito aberto: **blusa aberta no peito, seios nus, mangas continuam nos braços** (§2.30.1 — a parte de cima abre na frente, não some). |
| **Seios** | Grandes, nus, redondos, no centro do quadro; **auréolas/mamilos rosa grandes e proeminentes**; manchas redondas de brilho claro na pele. Os seios encontram-se na linha média, sem vão (alvo do reshape §2.5.10). |
| **Braços** | Mangas escuras do uniforme com **duas listras ciano + branca** no punho/braço, visíveis nos dois braços. Braço esquerdo (direita do quadro) desce do alto à direita; braço direito (esquerda do quadro) desce do alto à esquerda; os dois convergem para as mãos na peça. |
| **Mãos** | **As duas mãos dela na peça, juntas, dedos enrolados na haste** (V30-C7). Uma mão envolve a haste por cima/lado (dedos visíveis enrolados na haste, palma atrás); a outra mão está logo abaixo, também enrolada na haste inferior. As mãos ficam **na haste baixa, abaixo da glande** — a glande fica livre, para cima, entre os seios. Pegada **firme** (não frouxa como o V21 — aqui são duas mãos, firmes, entre os seios). |
| **Pernas/pé** | Sentada/ajoelhada; só o pé nu da borda direita é visível. **Sem salto alto** (D-N8: o único pé do V30 está descalço). |
| **Rosto/expressão** | Fora do quadro — **não definir** expressão para esta pose (não inventar o que o V30 não mostra). |
| **Cabelo** | Fora do quadro na maior parte; não é elemento desta pose. |

### 1.3 A peça (posição e movimento)

- **Vertical, entre os seios, glande rosa para cima**, aninhada entre os seios logo abaixo do centro do decote. A haste desce entre os seios até as mãos; a base fica abaixo do quadro, entre as coxas dela.
- **A peça fica praticamente fixa; o que se move são as mãos.** Comparando `f_001` (t≈88 s) e `f_024` (t≈94 s): mãos e glande estão no **mesmo lugar** — o bombeio é de **curso curto**, as mãos deslizam um pouco ao longo da haste baixa sem sair da zona. Sem deslocamento grande da peça, sem balanço lateral.
- **Bombeio: devagar e de forma constante** (spec §2.30.7). **Frequência NÃO medida na spec — não inventar número.** Medição aberta para o follow-up: medir o período do bombeio pela posição vertical das mãos nos `dense_fluid_titjob` (autocorrelação, como os `measure_v30_rhythm*.py` fizeram nos outros atos) e só então fixar o período do ciclo no `.gd`. Se a medição não der um período limpo, autorar um bombeio lento e constante e registrar a frequência adotada no relatório — sem afirmar que é a do vídeo.
- **Sem pulso da haste; sem contração das bolas** (V30-C10 — as bolas nem são visíveis no ato). **Não inventar pulso nem contração.**
- **Conexão anatômica:** a base da peça tem de estar conectada à pelve dele (como no fix da `amazon`, `be832c2`: base→pelve dele ~78 mm, não 284 mm flutuando). Como o corpo dele está fora do quadro, o `MALE_BASE_POSE` deve colocá-lo ajoelhado/de pé **à frente dela, abaixo/fora do enquadramento**, com a pelve dele alinhada à base da peça — a verificar numericamente no Blender (base→pelve dele, ponta→esterno/seios dela) e no render lateral. **Não inventar as distâncias aqui: são medidas do `.blend`, a registrar no cabeçalho do `.gd`.**

### 1.4 O fluido (evento 3 — especificação para o agente de fluido, não para esta pose)

- **Um único evento crescente** (V30-C6, §2.30.8): primeiro filete fino em **t≈89,75 s** (da ponta da peça, descendo sobre o peito) → **dois filetes** sobre peito/seios em **t≈91 s** → filetes grossos e gotejamento cobrindo peito, seios e barriga, escorrendo para baixo **por gravidade** até o fade-out (t≈98–99,9 s; `f_048` é o fade para o preto).
- `f_024` (t≈94 s) mostra o estado intermediário: **dois filetes brancos grossos** descendo do topo do quadro sobre os seios até a glande/mãos, mais um filete sobre o seio esquerdo — branco, opaco, em forma de fio/poça, **sem jato aéreo, sem pulso**.
- **NÃO são três ondas** (D-N9): as três ondas do `cum` vêm do `.blend`/V28, não do V30. O fluido desta pose é o evento 3 da gramática V30 (§2.30.8) e pertence ao **agente de fluido** — esta pose entrega só o corpo + peça + mãos; o fluido é estado que o agente de fluido aplica por cima. **Não acoplar fluido a esta pose.**
- O fluido **não muda a expressão** dela (sem reação ao fluido, §1.4.1) — e o rosto está fora do quadro de qualquer forma.

### 1.5 Checklist de verificação (o que o render tem de mostrar)

| # | Critério | Método |
|---|---|---|
| T-1 | Médio-fechado frontal do torso; seios nus no centro; cabeça fora do quadro | Render frontal (olhar a imagem) |
| T-2 | Peça **vertical entre os seios**, glande rosa para cima entre os seios | Render frontal + lateral |
| T-3 | **As duas mãos dela na peça**, juntas, dedos enrolados na haste baixa; nenhuma mão solta, nenhuma mão flutuante, nenhuma mão dele | Render frontal + close das mãos |
| T-4 | Mangas do uniforme nos braços (listras ciano + branca visíveis) | Render frontal, roupa ON |
| T-5 | Peça **sem flutuar**: base conectada à pelve dele (medir base→pelve dele no Blender e no palco; alvo da mesma ordem do fix da `amazon`, ~78 mm, nunca ~284 mm) | Medida Blender + render lateral |
| T-6 | Bombeio lento e constante, curso curto, mãos na mesma zona (sem sair da haste, sem deslocar a peça) | Render motion (vários frames) |
| T-7 | Pé nu na borda direita; sem salto alto | Render frontal |
| T-8 | Sem regressão nas outras 7 poses (`base`, `ride`, `blow`, `amazon`, `ass`, `boner`, `cum`) | Renders das 7 poses após a adição (o registro é por descoberta — ver §2.2 — mas a adição não pode tocar nos arquivos delas) |
| T-9 | Sem pulso da haste, sem contração das bolas, sem jato | Código + motion |
| T-10 | Fluido: **fora do escopo desta pose** (agente de fluido); a pose não deve conter fluido nem "três ondas" | Revisão do `.gd` |

## 1.6 A interação de aperto dos seios (affordance sobre esta pose — Lucas, 2026-12-10 16:43–16:49, DECIDIDO)

Falta a interação de "espremer" os seios um contra o outro com a peça no meio, de propósito — os seios pressionados juntos ao redor da peça, aumentando a força normal e o atrito (atrito = satisfação, `ANATOMY_PLAN.md` §4). Especificação completa: `phase-2-2/scratch/titjob-squeeze/TITJOB_SQUEEZE_SPEC.md`.

- **É uma affordance, executada pelas mãos dele** (o masculino): as mãos articuladas dele chegam por baixo do quadro à face externa dos seios e pressionam para dentro; as mãos dela continuam na haste baixa, bombeando. Não é morph automático nem mão flutuante/procedural.
- **Padrão:** `chest_close` sem mãos; o aperto é a opção, ativada pela affordance. Estados: repouso (S0) → aproximação (S1) → pressionado (S2) → sustentado + bombeio (S3) → solto (S4).
- **Grip:** as mãos fecham como fechava a mão do Menu V1 (referência do grip — mão fechando ao redor do que agarra, não mão aberta encostando). Fallback autorizado: mãos do V1 no lugar das dele, integradas ao braço dele de maneira convincente. **Pendência:** localizar a implementação exata da mão do V1 no histórico do repo (nenhuma branch `hand-grip` nos refs desta worktree) antes de desenhar o grip.
- **Fricção:** o aperto dobra a pressão normal (`N(s) = N_0·(1+s)`, valor de desenho a calibrar) e aumenta o contato `Σc`; com fluido (μ 0,60 → 0,35) o aperto compensa a lubrificação — a taxa não pode colapsar com fluido + aperto segurado.
- **Não confundir com a V-VAL-26:** a V-VAL-26 é o defeito (seios espremidos sem querer, sem mãos, sem affordance); o aperto é a interação deliberada, só na pose de titjob e só com a affordance ativa. A medição da V-VAL-26 não se afrouxa e não usa este trabalho como justificativa.
- **Prova:** renders do palco no Godot (o Blender é referência/comparação) — checklist SQ-1–SQ-7 na spec. A pose de titjob precisa existir antes do aperto (o aperto é um estado sobre a pose).

---

## 2. Levantamento do padrão (o que o follow-up precisa para executar)

### 2.1 Arquivos a criar (só estes)

| Arquivo | Papel |
|---|---|
| `blender-models/hibana_titjob.blend` | Fonte Blender-first: rigs posados + ação do ciclo de bombeio. **Não existe ainda — criar de raiz** (não há ação-fonte de titjob nos 7 `.blend` existentes). |
| `DynamicInteraction/game/poses/hibana_titjob.gd` | Pose no jogo: `BASE_POSE` (delta) + canais de movimento + `MALE_BASE_POSE` + `PENIS_BASE_POSE` + constantes medidas + enquadramento. |
| `phase-2-2/delta-tools/delta_titjob.json` (+ `delta_male_titjob.json` se o pipeline separar, como nos outros) | Delta derivado do `.blend` (ver §2.3). |
| Este relatório (atualizar com o feito/medido) | `phase-2-2/TITJOB_POSE_REPORT.md`. |

### 2.2 Registro: **descoberta automática — nenhum registro explícito**

`ui/menu_v2/pose_registry.gd` (`PoseRegistry.get_poses()`) lista **todo arquivo `hibana_<id>.gd` em `res://poses/`** e ordena por id. Basta existir `hibana_titjob.gd` — **não tocar em `pose_registry.gd` nem em `menu_v2.gd`**. Constantes opcionais lidas quando presentes: `POSE_NAME`, `POSE_DESCRIPTION` (se ausentes, o nome é derivado do id: "Titjob"). Recomendado: definir ambas.

### 2.3 Padrão do `.gd` (lido em `hibana_cum.gd`, 764 linhas; `hibana_blow.gd`, 755)

- Cabeçalho em comentário com **tudo medido no `.blend`** (não copiar de outra pose): cena/frames, armature + ação, medidas de postura (quadril/cabeça em metros), ponta da peça, câmera do Blender, fluido (se houver — aqui: remeter ao agente de fluido), saco (`BALLS_CONTRACT := false`), enquadramento/estação.
- Constantes: `ID := "titjob"`, `DISPLAY_NAME`, `SOURCE_BLEND := "blender-models/hibana_titjob.blend"`, `PROFILE_PATH := "res://rig/hibana.tres"`, `MODEL_PATH := "res://assets/hibana.glb"`, `SKELETON_PATH := "ArmatureHibana/Skeleton3D"`, `PIECE_PATH := "res://assets/penis_hibana.glb"` (peça global `penis.001`), `LINEART_PATH`, `FPS := 24.0`, medidas de postura, câmera.
- `BASE_POSE`: dicionário por osso `{rot: Quaternion, pos: Vector3, scale: Vector3}` — **é o DELTA, não a pose absoluta** (método delta, `DELTA_POSE_METHOD.md`, oficial desde 2026-12-09, provado na `ride`, commit `123fa88`, confirmado no PC do Lucas). Motivo: o bake de viewport (`e800a7d`) congelou a forma do frame 2 na malha do GLB; aplicar a pose absoluta duplica a deformação (divergência até 139 mm). `delta = local_da_pose_no_frame_base − local_do_repouso`, aplicado por cima do repouso do GLB no palco (`pose_stage.gd`, `_apply_base_pose`, com `scale` por osso). Ferramentas em `phase-2-2/delta-tools/` (`gen_delta_pose.py`, `compute_delta_pose.py`, `compute_delta_male.py`, `delta_male_*.json` existentes como exemplo).
- `MALE_BASE_POSE` + `PENIS_BASE_POSE`: mesma estrutura para ele e para a peça. A peça é o `penis.001` global (684 v na base; o `hibana_base.gd` cita 860 v / 866 f — conferir qual contagem vale no GLB atual antes de escrever o cabeçalho; não copiar sem conferir).
- Canais de movimento: seguir o padrão das poses com ciclo (ex.: `ride` 0,6 Hz / 40 frames; `amazon` 1,2 Hz / 20 frames) — tabela amostrada ou harmônicos — para o **bombeio das mãos** (e só ele: o corpo fica parado, a peça fica vertical e fixa). `BASE_PHASE` ajustado se o frame base não for a fase 0,5 do ciclo.
- **Não tocar** nas outras poses, `project.godot`, pelve, híbrido, tecido, câmera, lineart.

### 2.4 Rigs — instrução da tarefa e tensão a resolver no Blender

- **Instrução da tarefa:** usar os rigs certos — **`rig.001`/`kat.002` para ela, `rig.006`/`sam` para ele — NÃO o rig errado `rig.002`/`kat.001`**.
- **Tensão registrada (não resolvida — o follow-up resolve no `.blend`, com o agente do rig se preciso):** os `.gd` existentes declaram `rig.002`/`kat.001` no cabeçalho (ex.: `hibana_cum.gd`: "Armature da personagem `rig.002` (924 ossos), ação `kat.001`"). E o `MEMORY.md` registra que a `boner` pode estar no rig errado e que um agente do rig está checando **todas** as poses — se a `boner` for do rig errado, a re-derivação do rig certo é o fix. Como o `hibana_titjob.blend` será criado de raiz, o follow-up deve **confirmar no arquivo-fonte qual armature/ação corresponde a `rig.001`/`kat.002` e a `rig.006`/`sam` antes de posar** — e, se os rigs certos não existirem no arquivo-fonte, parar e reportar (não posar no rig errado e "corrigir depois").
- **O `.blend` tem de abrir headless sem OOM** (exigência da tarefa) — verificar com abertura headless antes de derivar o delta.

### 2.5 Render de verificação (regra do dono, 2026-12-09 15:40 — só-numérica NÃO basta)

- Script existente (lido pela auditoria, não executado): `delta-tools/render_pose_check.gd` — caminho real do palco (`PoseRegistry` → `pose_stage.tscn`), 960×720, câmera lateral `(2.6, 0.8, 0)` → `_side.png`, frontal `(0, 0.8, 2.6)` → `_front.png`, motion ON por 60 frames → `_motion.png`. Uso: `xvfb-run -a <godot> --script delta-tools/render_pose_check.gd -- <pose_id> <out_prefix>` (um processo Godot por vez no mesmo projeto).
- **Adaptações necessárias (já apontadas na auditoria §5):** o script não alterna roupa — renderizar a `titjob` com **roupa ON e OFF** (OFF é indispensável para auditar seios/peça/mãos sem o vestido; ON para confirmar as mangas listradas). Gravar com prefixo distinto (ex.: `v30c_titjob_...` ou `titjob_...`) em `pose_render_check/`, sem sobrescrever os `audit_head_*`.
- **Olhar as imagens** e comparar com `f_080`/`f_024` antes de commitar/push. Checklist §1.5.

### 2.6 O que NÃO fazer (escopo da tarefa)

- Não tocar nas outras 7 poses, `project.godot`, pelve, híbrido, tecido, câmera, lineart. (`pose_registry.gd` só se for preciso — não é: §2.2.)
- Não rodar a suíte de testes. Não afrouxar nenhum limite.
- Não versionar `.godot`, `__pycache__`, `*.uid` solto, sonda temporária.
- Commits pequenos, mensagem no imperativo, em inglês, autor com o prefixo `GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local` (AGENTS.md).
- **Não commitar a partir da árvore suja atual** — ver §0. Commits só dos hunks próprios, via Git plumbing a partir do HEAD remoto atual.

---

## 3. O que falta (para o follow-up, após a aprovação do Lucas)

1. **Aprovação do Lucas** para processar o repositório (pergunta no §0).
2. Re-conferir o HEAD remoto (`git ls-remote origin rose/menu-v2`) e partir de uma base limpa nele.
3. Medir o período do bombeio nos `dense_fluid_titjob` (posição vertical das mãos; autocorrelação) — ou registrar a frequência adotada se não houver período limpo.
4. Criar `blender-models/hibana_titjob.blend` (rigs certos §2.4; pose dos ossos-chave: tronco frontal ereto, braços convergindo, **as duas mãos na haste baixa com dedos enrolados**, pernas sentada/ajoelhada com o pé nu na borda; peça vertical entre os seios com a base na pelve dele; ciclo de bombeio de curso curto); abrir headless sem OOM; medir base→pelve dele, ponta→peito dela, posições de quadril/cabeça.
5. Derivar o delta (`delta-tools/`), criar `hibana_titjob.gd` no padrão §2.3.
6. Renderizar frente/lado/motion, roupa ON e OFF, **olhar** e conferir o checklist §1.5 (T-1–T-10); medir regressão visual nas outras 7 poses (renders, sem tocar nos arquivos delas).
7. Commit só dos hunks próprios via plumbing a partir do HEAD remoto atual + push para `origin rose/menu-v2`; atualizar este relatório com commits, números e renders.
8. **Validação no S25 fica com o Lucas** (headless não é aprovação no aparelho; nada de percentagem de semelhança derivada de regressão).

---

## 4. Plano de retomada (comandos, para o follow-up — executar SÓ após a aprovação)

```bash
# 1. Base limpa no HEAD remoto atual (NÃO commitar a árvore suja de proj-hibana)
git ls-remote origin rose/menu-v2
git fetch origin rose/menu-v2
# trabalhar a partir do FETCH_HEAD / criar worktree limpa, se for o fluxo da casa

# 2. Medir o bombeio (frames de referência, fora do repo — seguro)
#    autocorrelação da posição Y das mãos em dense_fluid_titjob/ (48 quadros @ 4 fps)

# 3. Blender-first: criar blender-models/hibana_titjob.blend
#    - confirmar rig.001/kat.002 (ela) e rig.006/sam (ele) no arquivo-fonte
#    - posar ossos-chave; ciclo de bombeio de curso curto; abrir headless sem OOM
#    - medir: base da peça → pelve dele; ponta → peito dela; quadril/cabeça

# 4. Delta + .gd
#    phase-2-2/delta-tools/gen_delta_pose.py / compute_delta_pose.py (+ male)
#    DynamicInteraction/game/poses/hibana_titjob.gd (padrão hibana_cum.gd)

# 5. Render + olhar (um processo Godot por vez)
xvfb-run -a <godot> --script delta-tools/render_pose_check.gd -- titjob <out_prefix>
#    frente/lado/motion, roupa ON e OFF; conferir checklist §1.5; regressão das 7 poses

# 6. Commit só dos hunks próprios (plumbing, a partir do HEAD remoto atual) + push
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "Add titjob pose from V30 act 5 (two hands on the piece)"
git push origin rose/menu-v2
```

---

## 5. Fontes

- Spec `VIDEO_REPRODUCTION_SPEC.md` §2.30.7 (ato 5), §2.30.8 (fluido), §2.30.9 (mãos), §2.30.10 (mapeamento), §2.30.12 (V30-C6, V30-C7, V30-C10).
- Frames: `reference_frames/hibana_code_arct_main/f_080.png`; `dense_fluid_titjob/f_001.png` (t≈88 s), `f_024.png` (t≈94 s, filetes grossos), `f_048.png` (fade para o preto).
- `AUDIT_V30_NIGHT.md` (D-N6: falta a pose de titjob; D-N9: três ondas → um evento crescente; §5: procedimento de render).
- `DELTA_POSE_METHOD.md` (método delta, oficial 2026-12-09).
- `DynamicInteraction/game/poses/hibana_cum.gd` (padrão do `.gd`), `hibana_base.gd` (constantes da personagem), `ui/menu_v2/pose_registry.gd` (descoberta automática).
- `MEMORY.md` (rig errado `rig.002`/`kat.001` sob checagem; fix da peça da `amazon` `be832c2`; regra "renderize e olhe antes de commitar/push").
