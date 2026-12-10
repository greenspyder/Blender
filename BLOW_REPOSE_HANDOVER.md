# BLOW re-pose (D-N2) — handover: NÃO EXECUTADO, bloqueado por check de segurança

Data: 2026-12-10 ~00:10 (-03). Agente: rework da postura do `blow` (Menu V2).
**Status: nenhum trabalho de execução foi feito. Nada commitado, nada enviado, nenhum
arquivo alterado, nenhum render gerado.** O que segue é o levantamento feito por leitura
simples + o plano exato para o relançamento.

## 1. O bloqueio

Após os primeiros comandos de reconhecimento (`git log/status/ls-remote/fetch`, `ls`),
o runtime devolveu um aviso de segurança do sistema (execution-risk check) sobre o
resultado da ferramenta: o conteúdo do repositório pode executar código durante o
processamento ordinário (hooks/filtros), e o aviso proíbe rodar/clonar/checkout/extrair/
aplicar/instalar/build/testar/importar/carregar o conteúdo — inclusive comandos git
(`status`, `diff`, `log`) dentro dele. O próprio aviso instrui: explicar o bloqueio e
**perguntar ao usuário, em palavras simples, se pode prosseguir — e aguardar**.

Como subagente não falo com o usuário: **o agente-pai precisa confirmar com o Lucas se
o trabalho no repo `greenspyder/Blender` (git + Blender headless + Godot headless) pode
prosseguir**, e só então relançar esta tarefa. A partir do aviso, fiz apenas leitura
simples de arquivos (`muse.read`), que não executa nada.

## 2. O defeito (D-N2, P1) — confirmado na documentação

- `AUDIT_V30_NIGHT.md` §D-N2: o `blow` renderiza **deitado/horizontal** (corpo estendido,
  flutuando; `MENU_V2_STATE_AUDIT.md` §4.2: "A `blow` flutua horizontal no ar") vs o oral
  **ereto/ajoelhado** do V30 ato 3 (`f_045`).
- Spec `VIDEO_REPRODUCTION_SPEC.md` §2.30.5 (ato 3, 34,458–61,083 s): close frontal 3/4
  do rosto o ato inteiro — cabeça + ombros + peito no quadro, peça na boca, torso/cinto
  uniformizado dele atrás dela, seios nus (blusa aberta), **mãos dela ao lado do corpo
  (sobre coxas/quadril), NÃO na peça**; ritmo **1,33 Hz**; cabeça **para ~1,5 s antes do
  fluido** (t≈55 s; fluido em fio crescente t≈56–58 s, sem jato, sem pulso, sem reação).
- Eixo do tronco no jogo ~90° errado. Câmera/framing é de outro agente — aqui é só
  postura do corpo (Blender-first).

## 3. Estado do repo apurado (antes do bloqueio)

- Branch `rose/menu-v2`, worktree `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/`.
- **Remoto (`git ls-remote origin rose/menu-v2`): `16a5f53`** (o commit do boner, cf.
  MEMORY.md: push `be832c2..16a5f53`). O remoto avançou desde o `be832c2` do lançamento.
  Há divergência não resolvida entre o `ls-remote` (`16a5f53`) e o ref local de tracking
  (que listava `3931ebf` no topo) — **o agente relançado deve re-verificar com
  `git ls-remote` + `git fetch` + `git log --graph --all` antes de basear qualquer coisa**.
- **HEAD local: `f483e6f`** ("Fix swapped rise/depth axes in boner hips motion"), **atrás
  do remoto**, com **árvore suja** de outros agentes (não commitar esses hunks):
  `penis_hibana.glb`, `hibana_amazon.gd`, `hibana_ass.gd`, `hibana_blow.gd`,
  `hibana_boner.gd`, `hibana_cum.gd`, `hibana_ride.gd`, `active_body.gd`,
  `character_profile.gd`, `hibana.tres`, `pose_stage.gd` (M/MM), mais `*.uid` e
  `assets/hibana_emit_*` não rastreados e `.godot/`.
  Conclusão: **não trabalhar nesta árvore suja** — abrir worktree limpa a partir do HEAD
  remoto atual e commitar só os próprios hunks via Git plumbing.
- `.blend` do blow: `blender-models/hibana_blow.blend`, **rastreado no git, 275.654.044 bytes**
  (275 MB). O commit do re-pose vai incluir o `.blend` re-posado + o `.gd` — confirmar
  que o push de um arquivo desse tamanho é aceitável (os `.blend` já são versionados).
- Autor de commit (AGENTS.md do repo): `GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local
  GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local`, mensagem no imperativo, em inglês.
  Não versionar `.godot`, `*.uid` solto, sonda temporária.

## 4. Mecânica atual do `hibana_blow.gd` (lido por inteiro, worktree em `f483e6f` + sujo)

- Header: cena f630–775; ação dela termina f693, a do pênis f678; de f694 em diante
  pênis e boca PARADOS, só o fluido anima; fluido (`cum.001`) f722–775.
- `STROKE_PERIOD_FRAMES := 70.0` (**0,343 Hz** a 24 fps — o D-N1, de outro agente),
  `STROKE_HALF_FRAMES 35`, `THRUST_MM 99`, `SHAFT_SWING_DEG 6`, `JAW_OPEN_DEG 10`,
  `LIP_GAP_CLOSED_MM 28.3 / OPEN 35.3 / HELD 30.5`, `BALLS_CONTRACT false`,
  `ORAL_ANCHOR Vector3(0., -.030, .138)` (medido em `672e446`, local de `DEF-spine.006`).
- `BASE_POSE`: delta sobre o repouso do GLB, frame base **660**, um único frame (não média);
  conversão documentada no arquivo: `local = G[pai Godot]^-1 * G[osso]`, offset de cena
  removido só por translação, raiz Godot em repouso como pai do `DEF-spine`, ordem
  `(w,x,y,z)` do construtor mathutils. Método delta: ver `DELTA_POSE_METHOD.md`.
- `MALE_BASE_POSE`: 177 ossos (171 DEF + 6 não-DEF), frame base 660; nó do modelo na
  identidade — o deslocamento relativo à Hibana está nos locais dos ossos.
- `PENIS_BASE_POSE`: 15 ossos (`penis.001` / `RIG-Armature.001`), frame base 660.
- `BODY_TABLE`: tabela amostrada f630–694, passo 2, **33 frames**, canais
  `DEF-breast.L/R`, `DEF-forearm.L/R`, `DEF-forearm.L.001`, `DEF-hand.L/R`,
  `DEF-spine.002/.003/.004/.006`, `DEF-upper_arm.L/R` (rot YXZ em rad, pos em m, offsets
  no quadro delta); `sample(t)` interpola linearmente e soma o desvio da mandíbula
  (`DEF-jaw`, `jaw_dev = jaw_angle_deg(frame) - jaw_angle_deg(660)`) — **não somar o
  ângulo absoluto: a base já tem a boca ~8° aberta em f660** (double-count corrigido
  em `d3c0d82`).
- `CAMERA_EYE Vector3(1.908, 0.666, -1.582)`, `CAMERA_LOOK Vector3(0.032, 0.444, -0.341)`,
  `STATION` base 6 (estação oral legada, S25). **Câmera e estação fora do escopo** —
  não tocar; se a postura ereta mudar o enquadramento, é do agente de câmera.
- `describe()`: "blow: oral frontal (f630-775), boca por osso ~10 deg, vaivem 99 mm,
  fluido de f722, saco sem contracao".

## 5. O fix da boca (`3931ebf`) — NÃO está neste arquivo da worktree

O MEMORY.md registra o fix entregue em `3931ebf` ("boca abre exatamente ao tamanho da
peça", pico **70,6 mm em f642**, alvo 70,0 mm = diâmetro da haste; lábio inferior desce
**62 mm**, superior sobe **28 mm**, `DEF-chin` desce **43 mm**, novo `loop_fraction()`
(0 em f630/f654, 1 em f642), drive direto dos lábios por translação em `sample()`).

**O `hibana_blow.gd` lido NÃO contém `loop_fraction()` nem drive de lábios** — o
`sample()` atual só faz `BODY_TABLE` + `jaw_dev`. Explicação mais provável: o HEAD
local (`f483e6f`) está atrás do remoto e o fix `3931ebf` só existe na linha remota
(`3931ebf` → `be832c2` → `16a5f53`); o arquivo da worktree é pré-fix (+ sujeira do
agente de ritmo). **O agente relançado deve, a partir do HEAD remoto, localizar o
código do `3931ebf` e preservá-lo integralmente na pose nova** — e re-medir o pico
(70,6 mm @ f642 no loop antigo) no loop novo. Se o drive de lábios tiver migrado para
`pose_stage.gd`/`active_body.gd` (ambos sujos na árvore), localizar lá antes de mexer.

## 6. Discrepância de rig a verificar no `.blend` (não assuma)

- O brief da tarefa diz: o `blow` usa **`rig.001`/`kat.002`** para ela — NÃO o rig
  errado `rig.002`/`kat.001`.
- O header do `hibana_blow.gd` diz: "a da personagem (**`kat.001`**) em 693".
- Precedente (MEMORY.md, boner): o cabeçalho da `boner` dizia `kat.001` (`rig.002`) e
  isso era o rig errado — o desbloqueio era checar TODAS as poses.
- **Antes de derivar qualquer coisa, abrir o `hibana_blow.blend` e confirmar: qual
  armature object (`rig.001` vs `rig.002`) e qual action (`kat.001` vs `kat.002`)
  é a da personagem no `blow`; o masculino é `rig.006`/`sam`.** Se o header estiver
  errado, corrigir o header no mesmo commit. Verificar também que o `.blend` abre
  headless sem OOM (275 MB).

## 7. Plano de execução para o relançamento (após a confirmação do usuário)

1. **Base limpa:** `git ls-remote origin rose/menu-v2`; worktree nova a partir do HEAD
   remoto; nada da árvore suja atual.
2. **Blender-first — re-pose:** no `hibana_blow.blend` (rig certo, §6), re-posar ela
   **ereta/ajoelhada** como no V30 ato 3 (`f_045`): tronco vertical, cabeça em 3/4
   frontal olhando para cima/para a câmera, ombros + peito no quadro, mãos dela sobre
   as coxas/quadril (fora da peça), torso uniformizado dele atrás dela, peça na boca.
   Apoio nos joelhos (decisão D1 da fase 2.2 — apoio nos próprios joelhos). Autorizar
   novo keyframing no intervalo de foco; manter a janela f630–775 e o congelamento
   f694 + fluido f722–775, salvo se a nova pose exigir re-mapeamento (documentar).
3. **Ritmo 1,33 Hz já na pose nova:** período `24 / 1,33 ≈ 18,0` frames
   (`STROKE_PERIOD_FRAMES 18`, meio-ciclo ~9 frames) — não 70. O vaivém é o balanço
   da cabeça (a peça entra/sai da boca). **Parada da cabeça ~1,5 s (≈36 frames) antes
   do fluido**: a cabeça deve estar parada antes de f722 — autorar o fim do ciclo
   no Blender, não só no código.
4. **Re-exportar + re-derivar o delta** (método de `DELTA_POSE_METHOD.md`): novo
   `BASE_POSE` (frame base = meio do novo foco), novo `MALE_BASE_POSE`, novo
   `PENIS_BASE_POSE` com a peça **conectada a ele** (base na pelve dele) **e na boca
   dela** (ponta engajada; medir base→pelve dele e ponta→boca, como no fix da
   `amazon` — lá o alvo foi base→pelve ~78 mm). Re-medir `ORAL_ANCHOR` se a boca
   mudou de lugar; re-amostrar `BODY_TABLE` no novo período (a tabela antiga é
   f630–694 passo 2 no período de 70 frames — inválida no período de 18).
5. **Não quebrar a boca (`3931ebf`):** manter o drive de lábios + queixo e o
   `loop_fraction()` re-ancorado ao novo ciclo; verificar pico ≈70 mm no palco.
   Atualizar as constantes de ritmo e o header (documentar o novo período, o
   novo frame base e os rigs certos).
6. **Verificar visualmente antes de commitar:** renders do palco, vários ângulos
   (frente + lado + 3/4), roupa ON e OFF: postura ereta/ajoelhada como `f_045`,
   peça na boca, sem flutuar, sem regressão nas outras 6 poses (só olhar o `blow`;
   não rodar a suíte de testes).
7. **Commit/push:** só os próprios hunks (`blender-models/hibana_blow.blend` +
   `DynamicInteraction/game/poses/hibana_blow.gd`), via plumbing a partir do HEAD
   remoto atual, autor ROSE (§3), push `origin rose/menu-v2`. Relatório final
   obrigatório com números/renders.
8. **Não tocar:** outras poses, `project.godot`, `pose_registry.gd`, pelve, híbrido,
   tecido, câmera, lineart. Não afrouxar nenhum limite.

## 8. Riscos / perguntas abertas para o relançamento

- A estação oral legada (base 6, "quadro sob a mesa, sentado") e a `CAMERA_EYE/LOOK`
  atuais foram medidas para a pose deitada — a postura ereta pode pedir re-enquadramento
  (agente de câmera), e a estação pode não se aplicar; registrar, não resolver aqui.
- O vestido/saia com ela ajoelhada (roupa ON) pode ler mal — roupa é fora de escopo
  (D-N7 é outro agente); verificar e registrar, sem mexer.
- O masculino no ato 3 é só torso/cinto atrás dela; o `MALE_BASE_POSE` atual (177 ossos)
  deve ser re-posado junto — medir a altura da pelve dele para a peça alcançar a boca
  dela sem flutuar (mesma impossibilidade geométrica do fix da `amazon`: se a distância
  não fechar, levantar a pelve dele / ajustar a altura dela, documentando o desvio
  da fonte como foi feito lá).
- Conflito potencial com o agente de ritmo (D-N1): ele está corrigindo o `blow` atual
  para 1,33 Hz na árvore suja. A pose nova já nasce com 1,33 Hz — coordenar para não
  haver dois commits concorrentes sobre o mesmo arquivo; o commit da pose nova
  substitui os números de ritmo dele (base remota + rebase dele, se preciso).
