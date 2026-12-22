> Estado: histórico (era 1.4.10, auditoria Phase 2.2, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../../AGENTS.md) e [`docs/INDEX.md`](../../docs/INDEX.md).

# ROSE 1.4.10 — Auditoria de repositório (Phase 2.2, somente leitura)

Status: **auditoria apenas — nada foi implementado, alterado, commitado,
empacotado ou testado com execução de Godot.** Nenhum arquivo do
repositório foi modificado. Nenhuma branch foi criada. Nenhum ZIP gerado.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Baseline auditada | `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` |
| Checkout verificado | `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/` |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Personagem prioritária | BUBUROSTO |
| Data da auditoria | 2026-12-04 |
| Documentos de entrada | `phase-2-2/DIAGNOSIS_2_2.md`, `phase-2-2/DECISIONS_D1_D5.md`, `phase-2-2/PRONE_REFERENCE.md`, `phase-2-1-2/BUBUROSTO_POSTURAL_SUITE_DESIGN.md`, `VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md`, `phase-2-1-2/S25_ROTEIRO_2_1_2.md`, `phase-2-1-2/S25_RESULTADO_2_1_2.md` |

## 0. Verificação do checkout

Confirmado por leitura nesta auditoria (não herdado de relatório anterior):

- `git rev-parse HEAD` → `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3`
- `git branch --show-current` → `rose/piece-initial-entry-1.4.10`
- `git log --oneline -3` → `5802b16a` ("Align ROSE 1.4.10 Phase 2.1.1 with the
  measured posture"), `523cac0`, `877e0ce`
- `git status --short` → **9 arquivos não rastreados, todos gerados pelo
  import do Godot**: `DynamicInteraction/game/.godot/` e 8 arquivos
  `*.uid` soltos (`observation.gd.uid`, `piece_initial_entry_test.gd.uid`,
  `postural_fidelity_test.gd.uid`, `posture_capture.gd.uid`,
  `stability_capture.gd.uid`, `stability_hotfix_test.gd.uid`,
  `stability_observation_test.gd.uid`, `observation_test.gd.uid`). Nenhum
  arquivo rastreado modificado. A árvore de código está limpa.
- Correção de caminho aplicada: `~/workspace/rose-1.4.10/phase-2-2/proj-5802/`
  **não existe**; o checkout verificado é
  `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`. Nenhum clone novo foi
  feito; `phase-2-1-2/clone-src/` existe e não foi tocado.
- `AGENTS.md` do checkout (`proj-5802/AGENTS.md`) é **idêntico** ao
  `~/workspace/rose-1.4.10/AGENTS.md` (diff vazio). As restrições citadas
  nesta auditoria valem para os dois.
- Godot **não foi executado** nesta auditoria: todas as afirmações de
  comportamento vêm de leitura de código e de medições já registradas
  (relatório 2.1.2 e sonda `phase-2-2/probe_buburosto.gd` do diagnóstico).
  Nada aqui é resultado de uma corrida nova.

## Como ler as tabelas de estado

- **Existe**: o código/mecanismo está presente no checkout, com arquivo:linha.
- **Comprovado**: há medição registrada (relatório 2.1.2, sonda da fase 2.2,
  ou teste verde em headless) que demonstra o comportamento — sempre com a
  personagem e o commit da medição.
- **Não validado no Android**: nenhuma execução no Galaxy S25 comprova o
  comportamento; `S25_RESULTADO_2_1_2.md` é apenas um modelo com os
  checkboxes vazios (ver conflito C12). Teste verde headless **não** conta
  como comprovação no aparelho (AGENTS.md, VALIDATION.md).

Regra aplicada em toda a auditoria: código existente ou teste verde não foi
tomado como prova de comportamento. Onde a única evidência é o teste, isso
está dito explicitamente.

---

## 1. Documentos de roadmap revisados

Lidos integralmente no checkout: `CHECKPOINT.md`, `TECHNICAL_DEBT.md`,
`NEXT_STEPS.md`, `next_steps_2.md`, `NEXT_STEPS_3.md`, `ROADMAP.md`,
`ARCHITECTURE.md`, `VALIDATION.md`, `GUIDELINE.md`. Os relatórios de fase
`VALIDATION_1_4_10_PHASE_0.md` a `..._PHASE_2_1_1.md` foram consultados
apenas via CHECKPOINT (que os resume) e via o relatório 2.1.2.

### 1.1 O que cada documento afirma — e o estado real

| Documento | Afirmação principal | Estado real verificado |
|---|---|---|
| `CHECKPOINT.md` | Estado oficial publicado; termina na Fase 2.1.1 (`877e0ce`) | **Sem seção 2.1.2** (grep por `5802`/`2.1.2`: zero ocorrências). Um leitor só do CHECKPOINT não sabe que a 2.1.2 foi medida nem que o ZIP candidato existe. Ver conflito C2. |
| `CHECKPOINT.md` | Publicado 1.4.10 = `dc66ecb`, ZIP `ROSE_1_4_10_Final_Cloth_Contact.zip`, 41.100.221 bytes, SHA-256 `2cfc7e99…` | Confirmado no texto; não verificado contra o GitHub nesta auditoria (fora do escopo de leitura local). |
| `TECHNICAL_DEBT.md` | Dívidas na ponta `dc66ecb`, com seção da branch `rose/piece-initial-entry-1.4.10` | Parcialmente congelado no pré-Fase 0 (ver C3, C4). As seções de postura/câmera/grips continuam válidas como descrição de sintomas. |
| `NEXT_STEPS.md` | Retomada pós-`29853c4`; baseline de falhas no §1 | Baseline do §1 (piece 4, present 5, gameplay 1, position 1) **não corresponde a nenhuma medição registrada** (C5). O resto do documento (§5.1–5.4) é diagnóstico de código, não plano executado. |
| `next_steps_2.md` | Aprofundamento + requisitos de realismo (wetness, olhar, háptica) | §6.3 desatualizado (C6). As seções 1–5 são propostas, não implementações — nenhum dos mecanismos descritos existe no código (ver §11). |
| `NEXT_STEPS_3.md` | Estratégia mestre F0→F8, ordem rígida, estado por fase | §3 item 1 desatualizado (C7); item 3 registra a própria contradição (pergunta da câmera traseira fechada na Fase 1, texto da pergunta permanece). O mapa de dependências F0→F8 continua sendo a referência de ordem — mas as fases F0–F2.1.2 medidas divergem do plano em pontos registrados no próprio arquivo (ex.: condição de "0 falhas em postura e hotfix" para avançar da Fase 2 **não foi atingida**; a Fase 2.1.2 avançou mesmo assim para candidatura no S25). |
| `ROADMAP.md` | Direção 1.3–2.0; "nenhuma versão aprovada no S25" | Consistente com o estado real. Nota: "o tecido mole de seio e nádega descrito no guideline não existe no código" — confirmado nesta auditoria (§6). |
| `ARCHITECTURE.md` | Descreve o jogo na ponta `b0f218c` + atualizações em `29853c4` | Descreve o estado 5802 (0,22 / 0,85 / banco / yaw) como corrente — correto na ponta 5802, não no 523 nem na 1.4.10 publicada. O documento é a melhor descrição de arquitetura disponível, mas seu cabeçalho ("em 1.4.9.3") está defasado em relação ao conteúdo. |
| `VALIDATION.md` | Método: baseline, reproduzir antes de corrigir, medir o que aparece, nunca declarar aprovação Android sem aparelho | Consistente e ainda vigente. Nenhum ponto violado por esta auditoria. |
| `GUIDELINE.md` | Desejado vs sugestão vs aprovado; cenas de referência | **Conflito de alvo com o teste** (C9): pede "De bruços com quadril alto" como cena de referência, mas o teste codifica prone baixo. O guideline é explícito que não é o estado do código — e de fato não é. |

### 1.2 O que os documentos de roadmap NÃO contêm (lacunas documentais)

- Nenhum `.md` do workspace contém "deprecia" (grep: zero ocorrências):
  a decisão de depreciar a Surface, já tomada pelo usuário, **não está
  registrada em nenhum documento do projeto**.
- Nenhum documento registra D1–D4; só `phase-2-2/DECISIONS_D1_D5.md`
  (fora do checkout, no workspace da fase) as resume.
- O roteiro S25 (`S25_ROTEIRO_2_1_2.md`, item 1: "Surface direta") e o
  rascunho da suíte BUBUROSTO (que mantém o critério de tronco negativo
  da surface e o check surface≠prone) pressupõem a surface existindo —
  precisam ser atualizados em conjunto com a depreciação (C1 do
  diagnóstico, §7.4).
- `S25_RESULTADO_2_1_2.md` é um modelo vazio: nenhuma sessão no S25 foi
  registrada até aqui, apesar do ZIP candidato existir desde 2026-12-04.

---

## 2. Registro e seleção de posições

### 2.1 O registro

| Item | Estado | Evidência |
|---|---|---|
| Registro canônico único | **Existe** | `gameplay/sex_positions.gd:12-30`, `const POSITIONS` — dicionário por string. Não há enum. 9 entradas: `free`, `oral`, `rear`, `chair`, `low_front`, `prone`, `stand_lean`, `chest_close`, `surface`. |
| Ordem do menu | **Existe** | `sex_positions.gd:30`, `ORDER` — surface é a última (índice 8). |
| `list()` sem filtro | **Existe** | `sex_positions.gd:47` retorna `ORDER` sem filtro. Não existe `list_playable()` nem flag `deprecated` em lugar nenhum. |
| Guarda de existência | **Existe** | `sex_positions.gd:57-58` (`select` só verifica `POSITIONS.has`); `gameplay.gd:164` idem. Nenhum guarda de "jogável/depreciada". |
| Parâmetros por posição | **Existe, não validado por personagem** | `push`/`reach`/`height`/`floor`/`zoom`/`shift`/`gap`/`lens` são **únicos por posição, iguais para Rosé e BUBUROSTO** (`sex_positions.gd:12-29`). Não há medição que comprove que os mesmos valores servem às duas. |

Tabela de posições (verificada em `sex_positions.gd:12-29`):

| id | nome | primary | base | pose | face |
|---|---|---|---|---|---|
| `free` | Livre | — | −1 | — | — |
| `oral` | Oral / Frontal | oral | 6 (Ajoelhada) | — | — |
| `rear` | Traseira / Nádegas | vaginal | 3 (Inclinação) | — | — |
| `chair` | Cadeira inclinada | vaginal | 1 (Sentada) | `chair` | back |
| `low_front` | Frontal baixa | oral | 2 (Agachada) | `low` | front |
| `prone` | **De bruços elevada** | vaginal | 8 (De bruços) | `prone` | back |
| `stand_lean` | Em pé inclinada | vaginal | 0 (Em pé) | `stand` | back |
| `chest_close` | Frontal aproximada | chest | 3 (Inclinação) | `chest` | front |
| `surface` | Sobre superfície | chest | 7 (Deitada) | `surface` | front |

Conflito de nome: `prone` chama-se "De bruços elevada", mas o código a
planta no chão (`gameplay.gd:549-577`, `fit_floor_reference`) e o teste
aceita pelve 0,04–0,22 m (bruços baixo). O nome promete o que o código
não entrega (C9).

### 2.2 Seleção e menu

| Item | Estado | Evidência |
|---|---|---|
| Menu "Posição" | **Existe, comprovado em headless** | `gameplay/ui/actions_view.gd:28-36` (um `Button` toggle por chave de `list()`), `:64-68` (`select_position(key)` → `game.select_position(key)`), `:131-137` (`refresh()` alinha botões e `list()` por índice). O teste `presentation_position_test.gd:36` comprova `list().size()==9` no 5802 (PASS). |
| Porta de entrada única | **Existe** | `gameplay.gd:163-195` (`select_position`): guarda de existência `:164`, `positions.select` `:169`, ramo posição (`set_zone`, `select_base`, `place_pose_support`) `:179-190`, `save_preferences()` + `refresh_actions()` `:194-195`. Chamadores em produção: só `gameplay.gd:142` (save), `:283` (`recenter()` → `"free"`) e `actions_view.gd:65`. |
| Menu "Base do corpo" (independente) | **Existe** | `actions_view.gd:40-46` → `select_base(i)` direto, sem passar por `select_position`. É a rota independente da base 7 (ver §12). |
| Ciclo próxima/anterior, atalho de posição | **Não existe** | Grep confirma: nenhum ciclo, nenhum atalho de teclado/toque para posições. Só `KEY_P` → `adult.toggle_attach()` (`gameplay.gd:1014-1018`). |
| Restauração de save | **Existe, é a porta dos fundos** | `gameplay.gd:141-142`: se `user://gameplay_ui.cfg` tem `camera.position="surface"`, reativa surface sozinha. `save_preferences()` (`:830-848`, `:847`) grava `positions.id` a cada `select_position` e no `_exit_tree`. `restore_preferences()` (`:815-829`) volta para `"free"`, nunca para surface. Outros saves não guardam posição (`customization_manager.gd:4`, `lab.gd:10`). |
| Transição automática para surface | **Não existe em produção** | Nenhum código chama `select_position("surface")` fora de testes/ferramentas. `observe_recovery()` e `select_state(4)` nunca chamam `select_position`. |

### 2.3 Câmera de estação (`want()`)

| Item | Estado | Evidência |
|---|---|---|
| Cálculo olho/alvo a partir da âncora | **Existe, comprovado em headless (parcial)** | `sex_positions.gd:85-148` (`want()`): ponto = `adult.anchor(kind)`; `back` por `pose`/`face` (`_model_basis().z` para front, `rear_horizontal()` para back, `-model_basis.z` para prone); `want_eye` por `cam_tip()`/`push` ou por `hip`+`gap`/`lens` (só `oral` tem `hip:true`). `presentation_position_test.gd` (PASS no 5802) comprova enquadramento por posição **na Rosé**: câmera atrás em rear/chair/prone/stand_lean, na frente em low_front/chest_close/surface, gap < 0,16. |
| Referencial traseiro | **Existe, comprovado** | `adult.rear_horizontal()` (`adult_interaction.gd:1083-1089`): horizontal de (meio dos glúteos − vagina). Fase 1 mediu: na BUBUROSTO em pé, `sk.z` e esse vetor são opostos (produto −1). `adult_position_test.gd` ("a câmera fica atrás das nádegas") passa desde a Fase 1. |
| `station_push` / `station_gap` ("peça cravada na lente") | **Existe, não validado no aparelho** | `sex_positions.gd:140-152`, `camera_overlay.gd:22-48`. NEXT_STEPS.md §5.1 e next_steps_2.md §1 propõem remover esse comportamento (peça ancorada ao quadril). Não há medição no S25 que diga se o comportamento atual é aceitável ou não — é proposta, não defeito medido. |

---

## 3. Postura e Active Body

### 3.1 O motor

| Item | Estado | Evidência |
|---|---|---|
| Active Body como única autoridade motora | **Existe, e é regra vigente** | `rig/active/active_body.gd:195-343` (`drive()`): mola PD por segmento (`stiffness`/`damping` de `muscle_profile.gd`), torque limitado por `max_torque`, `support_scale` (piso 0,82 no chão, `:338`), `support_capacity` (`:263` em NEXT_STEPS_3; no código atual, o fator é calculado em `active_body.gd:330-343`). AGENTS.md proíbe passar esse papel ao tecido, a soft-body novo ou a grip de apresentação — e o código respeita isso, exceto pela tensão registrada em §6.4 (o contato da peça puxa o corpo via `apply_grip`). |
| `floor_pose` | **Existe, comprovado em headless (efeitos medidos)** | `gameplay.gd:683` (`tick_reference`): `(recovering and tronco<.78) or low_custom or (base>=6) or (floor_pose and transição ativa)`. Efeitos em `drive()`: sem assistência de balanço do pé (`active_body.gd:237`), componente normal da mola removida nos apoiados (`:242-244`), sem clamp de orientação da pelve (`:248-250`), sem reforço genérico de perna 0,16 e sem `fold_knees` 0,50 (`:286-301`), único reforço = joelho 0,22 no eixo livre quando `|flex_error|>0,20` (`:304-308`, sem gate de tronco no 5802). O travamento de `floor_pose` durante a transição de saída do chão (`gameplay.gd:683`, último termo) é a hipótese H-P1-1 do diagnóstico — **não confirmada por medição por quadro**; é hipótese, não fato. |
| `floor_extend` | **Não existe no 5802** | Removido no commit 5802 (`gameplay.gd:686` no 523; `active_body.gd:41` no 523). O assistente 0,22 do 5802 **não** é exclusivo da surface: vive no ramo `floor_pose` e sustenta também o prone. "Remover a surface" não remove o assistente. |
| Referência de deitado | **Existe, comprovado que o corpo físico NÃO a segue** | `gameplay.gd:535-544`: `lying = Rx(-90°)` aplicado **só ao osso da pelve, depois do solver**; surface `Rx(+20°)` extra não existe — correção: surface usa meio-giro (`Basis(Vector3.BACK,PI)*lying`) + pitch −8°; prone usa `Rx(+20°)` sem meio-giro. `fit_floor_reference()` (`:549-577`) fixa a altura pelo volume mais baixo de `head`/`pelvis`/`lumbar`/`chest` (só esses 4), com `clearance` senoidal na transição (amplitude surface 0,28·leg, prone 0,42·leg) e segundo alívio 0,18·leg só para surface (`:569-573`). Medido: surface direta tronco +0,09 no 5802 (Rosé) contra −0,22 previsto pelo comentário da linha 537 — **o comentário está errado** (C1). |
| `place_pose_support()` | **Existe, só para chair** | `gameplay.gd:203-210`: só cria/mostra assento para `chair`; demais poses apagam o assento. Banco em `chão + 0,50·leg`, centro no meio dos glúteos (`_seat_anchor`, `:215-224`), posterior por `rear_horizontal()` (`_seat_back`, `:226-233`). **Não existe nenhum apoio sob pelve/peito para prone/surface** — o único outro corpo estático é o piso (`$Ground`). Sem corpo de apoio, o alvo "prone elevado" é inalcançável só por referência (H-P0-2). |
| `tick()` de piso (base ≥ 6) | **Existe** | `gameplay.gd:487-548`: constrói o `request` do zero com **plant zero** (nenhum peso de apoio nos pés, nenhuma IK de pé), pernas por FK (`solver.apply`, `full_body_pose.gd:29-30`, `pose_response = 8`), `balance.contacts.clear()` a cada tick (`gameplay.gd:547`) sem chamar `balance.integrate()`. |

### 3.2 Estado medido das poses (BUBUROSTO, sonda headless 5802, diagnóstico §1)

| Pose | Estado | Medição |
|---|---|---|
| `chair` direta | **Comprovado (headless)** | tronco 0,995; pelve 0,684 m; pés 0,083/0,133; apoios: palmas+coxas no assento, pé esq no chão. |
| `surface` direta | **Falha comprovada** | tronco 0,044 (faixa exige < −0,02); pés no ar 0,187/0,188; único apoio: palma esq no chão. Não é deitada de costas. |
| `prone` direta | **Passa no teste, falha no comportamento** | Pelve 0,177 m e tronco −0,004 passam nas faixas da Rosé, mas `pelve_up`/`peito_up` 0,227/0,226 mostram corpo dobrado/rolado, não estendido. O teste não mede orientação real do tronco (ver §10.1). |
| `chest_close` direta | **Comprovado (headless)** | tronco 0,977; pelve 0,897; pés no chão. |
| `low_front` direta | **Comprovado (headless)** | tronco 0,970; pelve 0,616; pés no chão. |
| `stand_lean` direta | **Comprovado (headless)** | tronco 0,977; `pelve_up` 0,985; pés 0,023/0,023. |
| `chest_close→prone` | **Falha comprovada** | pelve 0,459 m; tronco −0,159; `peito_up` −0,327 (peito virado para baixo). Corpo enrolado — coincide com a foto do S25. |
| `low_front→prone` | **Falha comprovada** | pelve 0,446 m; tronco −0,102; `peito_up` −0,353. |
| `prone→stand_lean` | **Comprovado (headless)** | tronco 0,942 após assentar; pés no chão. Recupera. |
| `rear` (estabilidade) | **Falha comprovada** | Deriva 5,0 cm (x) e 5,1 cm (z) em 600 quadros após assentar, sem decaimento. |

**Nenhuma das 6 poses está aprovada no Galaxy S25.** A foto do S25
(`1000140689_0_y7yn.jpg`) é a única evidência de aparelho, e só do prone
(corpo enrolado). Todo o resto é headless.

### 3.3 Ragdoll e autoridade muscular

| Item | Estado | Evidência |
|---|---|---|
| 16 corpos rígidos + juntas | **Existe** | `active_body.gd:58-108` (`make_segment`): cápsula por padrão; esfera se pontual; caixa se `profile.collider_boxes` tem o papel; caixa de pé a partir da sola. `make_joint` (`:110-141`): `HingeJoint3D` na canela, `Generic6DOFJoint3D` nos demais; yaw de 90° na dobradiça (Z do nó → +X lateral); janela negada (−116°…+4° na Rosé). |
| `continuous_cd` | **Existe, só para 5 papéis** | `active_body.gd:101`: só pé, cabeça, mão, antebraço e canela. **A peça não tem equivalente.** |
| Limites articulares BUBUROSTO | **Não sobrescritos — herdados do padrão** | `character_profile.gd:64-70`: pelve 28/32/20, lombar 26/24/18, peito 29/32/22, quadril 86/32/42, joelho 4/116, tornozelo 35/20/18. `joint_axes_degrees` vazio nos dois recursos (`muscle_profile.gd`, `buburosto_muscles.tres`). NEXT_STEPS_3 Fase 2 propõe auditar/calibrar — **não feito**. |
| Torque BUBUROSTO menor que o padrão | **Existe, medido como parâmetro, não como causa** | `buburosto_muscles.tres`: `max_torque` (113, 79, 18, 34, 22, 9, 105, 81, 57) vs padrão (150, 100, 24, 45, 28, 12, 140, 105, 75). `max_force` (550, 500, 135, 129, 96, 68, 480, 410, 790) vs padrão (650, 600, 160, 160, 110, 85, 580, 480, 950). A hipótese H-P0-5 (orçamento de torque como causa do prone) **não foi testada** — exige série torque aplicado/teto por grupo, BUBUROSTO vs Rosé. |
| Momento de chão peito/lombar | **Existe, par interno** | `active_body.gd:315-333`: momento com reação igual e oposta no pai — dobra as juntas, não gira o tronco em relação ao solo. Amortecimento 0,85 (não 2,4). |
| `postural_hold` (tom de tronco/cabeça) | **Existe** | `rig/active/postural_hold.gd` (20 linhas): `effort()` com `stiffness` 5,2 (cabeça) / 2,6 (tronco), teto 0,48/0,30 do orçamento; `air_share()` 0,46–0,74. Usado em `drive()` para cabeça/peito/lombar. |
| `apply_grip` (força externa sobre o corpo) | **Existe, é a tensão arquitetural central** | `active_body.gd:349-381`: PD sobre ponto local + torque de reação limitado para tronco. Chamadores: `adult_interaction.gd` (`_attached_contact`, `_grip_host`, `_lean`, `_oral_track`, `_drag_part`, `_position_pose`, `_position_look`, `_auto_head`, `_oral_jaw`, `_breathing`, `_nudge`, `_shudder`), `lab.gd`/`gameplay.gd` (`pull_segment`, arraste de segmento), `observation.gd` (`rest`). O contato da peça **puxa o corpo até o tip** — inversão de autoridade vs AGENTS.md (D2 em aberto). |
| Grips proibidos | **Existem como código morto, sem chamador** | `_lift_pelvis` (`adult_interaction.gd:2042`), `_open_thighs` (`:2048`), `_lean_along` (`:2057`), `_lean_chest` (`:2062`). Grep confirma: só as definições. AGENTS.md proíbe chamá-los. Risco de regressão futura registrado em TECHNICAL_DEBT.md. |

---

## 4. Física e colisões

### 4.1 Os três sistemas de "contato" (não se falam)

| Sistema | O que cobre | Estado |
|---|---|---|
| **XPBD** (`cloth/xpbd.gd`, 603 linhas) | Tecido vs envelope de pele. Contato varrido, projeção, atrito. Iterações padrão 4 (`:44`); qualidade redefine acessório `[3,4,6]` e vestido `[2,3,4]` (`cloth/controller.gd:235`). Correção por passada limitada a `sample_margin · 0,052` (`xpbd.gd:386`). `solve_hold` com `grab_force` limitado (`:565`). | **Existe, comprovado com resíduo medido**: calça pico 52,62 mm no arraste rápido, maior passo 69,99 mm; blusa penetrada nos 32 quadros da queda (CHECKPOINT.md). Sustentação/soltura da calça 0/7 e 0/11. **A peça nunca entra na lista de colisores.** |
| **Física de corpos rígidos Godot** (`active_body.gd` + `segment.gd`) | Segmentos do corpo vs chão/entre si. `segment.gd` (41 linhas): integra força, avisa "Velocidade excepcional" e corta o pico. | **Existe, comprovado (com ruído)**: aviso presente nos logs das duas medições da 2.1.2; causa não investigada. **A peça não é um `RigidBody3D`.** |
| **Peça analítica** (`adult_interaction.gd`) | Um ponto (`tip`) medido contra âncoras. Sem superfície, volume, varredura ou resolução de penetração. | **Existe, comprovado que NÃO detecta clipping**: `_zone` (`:1321`) mede só o tip; a haste nunca é testada; sensor é só detecção (ver §4.3). |

Ordem de execução por quadro (física a 120 Hz, `muscle_profile.gd:18`;
`lab.gd:374-392`): `tick_reference` → `core.drive` → `pull_segment` →
`core.present()`; depois, no mesmo `_physics_process` de `gameplay.gd`
(`:869-886`): `positions.step`, `stimulus.step`, `hip_contact.step`,
`cloth.step`, `adult.step`. **A peça roda por último**, posicionada contra
um corpo já apresentado, e não é integrada por ninguém. No tick seguinte
o corpo se move por três vias sem consultar a peça (drive, `apply_grip`,
autonomia).

### 4.2 Proxies corporais

| Família | Conteúdo | Estado |
|---|---|---|
| **A — envelope de pele (tecido)** | `cloth/body_envelope.gd` (287 linhas): `build` (`:14`) — um volume por papel ósseo, cápsula elíptica (`radii`/`shaft`/`axis`) derivada dos extremos da pele em espaço local do osso, 3 faixas longitudinais. `update` (`:94`): transform a cada chamada, mas caixa/raios só reajustados a cada 1/18 s (defasagem até ~55 ms). Contato varrido (`:140`, via `capsule_entry` `:172`); `ray_entry` (`:196`); contato por planos convexos (`:240`, 9 ou 13 direções). | **Existe, comprovado (tecido)**. Reutilizável como consulta (opção (a) do §13), com as limitações registradas lá. |
| **B — colisores dos segmentos (física do corpo)** | `active_body.gd:58` (`make_segment`): cápsula/esfera/caixa. Só a pelve da BUBUROSTO tem caixa (`rig/buburosto.tres:31`, `(0,28; 0,16; 0,205)·leg`). `gameplay.gd:94` chama `core.fit_skin_contact(cloth.envelope.volumes)`, que (`active_body.gd:415`) **substitui** a forma do colisor por um `ConvexPolygonShape3D` dos pontos rígidos do envelope (pés excluídos, mínimo 8 pontos) — **uma só vez, na inicialização**. O colisor físico real não é a cápsula nominal, é o casco convexo medido da pele. | **Existe, comprovado como mecanismo**. Consequência não documentada em nenhum doc de roadmap: qualquer mudança de pose/morph depois do `_ready` **não** realimenta o colisor físico. |
| **Elipsoides órfãos** | `hip_contact.gd:18-22` (elipsoide medido na malha da Rosé, reutilizado para a BUBUROSTO sem re-medição, com comentário admitindo "Não é um número novo"); `sex_positions.gd` (parâmetros iguais nas duas personagens). | **Existe, não validado na BUBUROSTO**. A Fase 1 mediu que o volume cai sobre `Butt_L`/`Butt_R` em `Corpo`/`Quadril`, mas não re-mediu o elipsoide. |
| **Volumes que NÃO existem** | Seio, nádega, boca/cavidade oral, cavidade vaginal — em **nenhum** dos dois sistemas. O que existe são pontos-âncora, elipsoides de morph e elipsoides de força — nenhum consultado por um resolvedor de penetração. | **Falta**. É o pré-requisito de qualquer opção de contato (§13). |

### 4.3 A peça como objeto físico

| Item | Estado | Evidência |
|---|---|---|
| Peça é `Node3D` cinemático, sem colisão | **Existe, comprovado por leitura** | `pivot` (`adult_interaction.gd:422`), `tip` é `Marker3D` (`:440`), haste/glans são malhas visuais (glande r = 0,037; ereção é só escala visual, `:449`). Geometria `assets/dih.glb`, `TIP_LENGTH = 0,146`. |
| Sensor de detecção | **Existe, só escolhe string de tipo** | `Area3D` (`:569`, duas esferas r = 0,042, `layer=2`, `monitoring=true`, `monitorable=false`); único uso é `_overlap_kind` (`:1302`). É o único `get_overlapping_bodies()` do jogo. Não há resolução, empurrão, normal nem varredura. |
| Teletransporte por lerp, sem limite de deslocamento por tick | **Existe** | `_place_attached` (`:764`) **escreve `pivot.global_transform` diretamente** a cada `step`, inclusive "cravando" o tip (`:785,810-815`). `_follow_present` (`:1065`, `PRESENT_EASE = 7`); `_grip_goal` (`:1657`, `GRAB_EASE = 14`). O arraste só move alvos escalares (`drag_penis`, `:1175-1204`); `_max_insert` (`:865`) = standoff + 0,068; em prone o curso total é 0,153 m. Um gesto rápido pode somar muitos pixels entre dois ticks e o alvo saltar o curso inteiro de uma vez; `_zone` só amostra a posição final. Agravante: o `pivot` é reparenteado à **câmera** em `attach_to` (`:906-917`); qualquer movimento de câmera arrasta a peça junto. |
| Sistemas órfãos de superfície corporal | **Existem, sem uso no caminho peça–corpo** | `mechanics/moving_contact.gd` (elipsoides fixos em espaço local, `sweep(a, b, radius)` analítico segmento-vs-elipsoide, `:35` — a primitiva que falta à peça; usado só por `mechanics/body_lab.gd`, laboratório); `dynamic/contact.gd` (zonas fixas + `sample`, `:16`; usado só por `dynamic/lab.gd`, laboratório); `mechanics/soft_tissue.gd` (envelopes `chest_press`/`hip_press`, centros fixos no bind; usado só por `direct/direct_lab.gd` e `tests/tissue_test.gd`, laboratórios). Busca por usos em `gameplay/`, `rig/active/` e `cloth/` não retornou chamadas no caminho peça–corpo. **Três implementações paralelas, sem dono e sem integração.** |
| Tecido mole (GUIDELINE) | **Não existe** | ROADMAP.md e ARCHITECTURE.md confirmam: "Não há solver de tecido mole para seio, nádega ou lábio. O jiggle desses volumes, descrito em GUIDELINE.md, é resultado desejado, não um sistema presente." O que existe é `_chest_jiggle` (escala visual do osso `chest`, só quando `zone_mode=="oral" and contact=="oral"`, `adult_interaction.gd:1771-1780`) e morphs `chest_press`/`hip_press` (blend shapes). |

---

## 5. Objetos interativos e peça

### 5.1 Âncoras

| Item | Estado | Evidência |
|---|---|---|
| `BUBUROSTO_ANCHORS` vs `ANCHORS` | **Existe, comprovado (Fase 1, medição na malha)** | `adult_interaction.gd:112-130`. BUBUROSTO: vaginal `(0, 0,111, 0)` (origem do osso `vag` no repouso de `root_x` / leg 0,846; valor anterior 0,315 caía fora de `Quadril`); seios `(±0,060, −0,006, 0,130)`; glúteos `(±0,112, 0,145, 0,173)`. Rosé: vaginal `(0, 0,012, −0,075)`; seios com `z` de sinal trocado. Erro residual de ~3 cm nos glúteos/seios, dentro do volume. **Exceção: `oral` é idêntico nas duas** (`(0,−0,045,−0,085)`, copiado sem re-medição) — atenuado porque `oral_local` é sobrescrito pela medição do morph da boca em `_bind_mouth` (`:347-365`). |
| `_zone()` por eixo anatômico real | **Existe** | `adult_interaction.gd:1321-1344`: oral `inward = −head.z`; vaginal BUBUROSTO `−pelvis.y`; seios BUBUROSTO `−chest.z`; Rosé `+bone.z`. Devolve `depth`/`lateral`/`up`/`side` contra o ponto-âncora. **Zonas são esferas/cilindros de aceitação** (`ZONE_RADIUS = 0,075`, `ZONE_DEPTH = 0,18`, `:47-48`), não superfícies corporais. |
| `_model_basis()` / `_bone_frame()` / `anchor()` | **Existe** | `adult_interaction.gd:1024-1093`. `_model_basis` na BUBUROSTO: `forward = −pelvis.z` horizontalizado; na Rosé: `sk.global_basis`. `_bone_frame` lê `core.skin` (`_phys_sk`, `:1024`) com fallback para `sk`. `anchor` multiplica o local por `core.leg`. |

### 5.2 Estados da peça e transições de estado

| Item | Estado | Evidência |
|---|---|---|
| Estados `ATTACHED` / `DETACHED` / `PRESENTED` | **Existe, comprovado em headless** | `adult_interaction.gd:26` (enum), `attach_to` (`:906`), `detach` (`:919`, solta para `DROPPED_HEIGHT = 0,78`), `reattach` (`:1004`), `toggle_attach` (`:1019`, `KEY_P`). `adult_gameplay_test.gd` (1 falha no 5802, "toque alcança o seio esquerdo") comprova detach/reattach/visibilidade por pitch. |
| `present(kind)` — só `oral` e `chest` | **Existe, incompleto por desenho** | `adult_interaction.gd:957-981`: qualquer `kind` fora de `["oral","chest"]` vira `"oral"`; **não existe apresentação vaginal**. `cycle_present()` (`:983-986`) alterna só `oral` ↔ `chest`. NEXT_STEPS.md §5.2 / next_steps_2.md §2 propõem 3 modos (`oral` → `vaginal` → `chest`) — **proposta, não implementada**. `present("oral")` reposiciona a câmera livre em frente à boca (`:968-977`) quando não há posição ativa. |
| `_present_point("chest")` fora do canal mamário | **Existe, defeito conhecido** | `adult_interaction.gd:1054-1057`: `UP*0,17 + forward*0,10` (acima e à frente do meio dos seios). NEXT_STEPS.md §5.2 registra que o ponto fica fora do canal; o teste `adult_present_test.gd:71-72` ("peça entregue entre os seios" / "há contato de seios") passou no 5802 — ou seja, o teste aceita esse ponto como suficiente. **Teste e diagnóstico divergem sobre o que é "entre os seios".** |
| `_zone_matches` exclui peito | **Existe, verificado** | `adult_interaction.gd:1286-1287`: só `oral↔oral` e `vaginal↔vaginal` retornam true. `"breast"`/`"chest"` nunca casam; `_favored` (`:1298-1300`) só alarga o raio para `zone_mode=="chest"`. Consequência: `_real_contact("breast")` (`:1519-1525`, ramo `else`) usa `inward = −chest.z` perpendicular ao tórax — perfurando o peito em vez de deslizar entre os seios (NEXT_STEPS.md §5.2). |
| `_contact_kinds()` mistura `"breast"` com `"breast_l/r"` | **Existe** | `adult_interaction.gd:1585-1594`: com `present_kind=="chest"` devolve só `["breast_l","breast_r"]`; com `zone_mode=="chest"`, `["breast","breast_l","breast_r","oral","vaginal"]`. |
| `present_kind` pegajoso entre posições | **Falha comprovada por leitura** | `select_position` (`gameplay.gd:163-201`) e `clear_pose_residual` (`adult_interaction.gd:1992-2010`) **nunca tocam `present_kind` nem `state`**. Peito apresentado antes persiste ao trocar para low_front: `_follow_present` (`:1065-1068`) continua perseguindo `_present_point("chest")`, `_contact_kinds` passa a devolver só seios, `_grip_kind` (`:1672-1680`) devolve `present_kind` sem olhar a zona. H-P3-2 do diagnóstico. |
| `clear_pose_residual()` | **Existe, incompleto** | `adult_interaction.gd:1992-2010`: zera `spread`, `lean`, `manual_insert`, `manual_insert_target`, `manual_override`, `auto_insert`, `auto_stroke`, `oral_feed`, `oral_stroke`, `auto_idle`, `auto_near`, nudge. **Não zera** `present_kind`, `state`, `contact`, `satisfaction`, `aim`, `grip_active`, `oral_inside`. Chamado duas vezes por `select_position` (`gameplay.gd:168` e `:193`). |

### 5.3 Entrada, contato e satisfação

| Item | Estado | Evidência |
|---|---|---|
| Nascimento fora do volume alvo | **Existe, comprovado que falha em 3 posições** | `_place_attached` (`:764-823`) + `_pose_standoff` (`:859-863`): `gap` 0,055 m na oral; `push` 0,075–0,090 m nas demais. Medido no 5802 (Rosé): profundidades iniciais rear 0,086, chair 0,082, stand_lean 0,083 — **o teste espera < 0,005** (`piece_initial_entry_test.gd`). Causa: `_auto_insertion` empurra o tip sozinho (`want_auto = standoff+0,055 = 0,145` em rear) quando `pose_ready`, sem `manual_override`, sem grip e com `auto_idle ≥ 0,45 s` (`:1498-1515`). H-P2A-1. |
| `approach` 55% horizontal câmera→alvo | **Existe** | `_place_attached` (`:795-823`): `approach = (−pelvis.basis.y)·0,45 + horiz_toward·0,55` na BUBUROSTO. Com o tronco inclinado de rear, o `−Y` pélvico gira junto e o eixo pode cruzar o volume glúteo em vez do vão. O `spread` de rear só abre as nádegas via morph e escala de osso — não move colisor nenhum. H-P2A-2. |
| Arraste manual (`drag_penis`) | **Existe, sinal invertido em estações vaginais (comprovado)** | `adult_interaction.gd:1175-1206`: `forward_px` alimenta `manual_insert_target += forward_px·gain`, `gain = _max_insert()/view_h`; `manual_override=true` (`:1189`); resto lateral vai para `aim_target` (±30°). Medido: MANUAL IN depth −0,065; MANUAL OUT depth +0,091 (`real=true`) — igual em 523 e 5802. H-P2A-3. |
| `_depth_axis()` | **Existe** | `adult_interaction.gd:1207-1226`: eixo = haste projetada na tela (tip−base) quando visível; senão âncora−toque. "Arrastar para longe do corpo aprofunda; para junto do corpo afasta." |
| Toque na haste (`_penis_hit`, 34 px) | **Existe, falha nova no 5802 (comprovado)** | `adult_interaction.gd:1121-1128`: exige `pivot.visible`, tip e base não ambos atrás da câmera, distância do pixel ao segmento tip–base < 34 px. `begin_penis_touch` (`:1129-1134`) é chamado antes de qualquer outro gesto (`gameplay.gd:1037-1060`). No 5802, 3 falhas orais novas são cascata desta única falha de toque. Como o pixel é o meio do segmento por construção, a porta de 34 px não pode falhar por geometria — a hipótese H-P4-1 aponta `pivot.visible`/atrás-da-câmera/`touch_id`, plausivelmente por geometria alterada pelo novo torque de joelho em `floor_pose` (único diff que toca oral, já que `adult_interaction.gd` é idêntico entre 523 e 5802). **Não confirmada por medição comparativa 523 vs 5802 no ponto da falha.** |
| `manual_override` permanente mata `oral_feed` | **Falha comprovada por leitura (mecanismo exato)** | `_oral_feeding` (`:1470-1495`): `auto_ready = pose_ready e not manual_override e (acting ou auto_idle ≥ 0,45 s)` (`:1484`); reset de `manual_override` só se `acting e manual_insert_target ≤ 0,005` (`:1480-1481`). Depois do primeiro arraste, `oral_feed → 0`, tip recua, `depth` cai abaixo de 0,010, `contact` some, satisfação decai — com o gesto "reconhecido" e `manual_insert_target` ainda alto. H-P4-2. É o retrato do P4 no S25. |
| Caixas diferentes para contato e satisfação | **Existe** | Contato usa `_oral_box_ok(zone, 1,15/1,35)`; `_real_contact` usa 1,0 (`:1517-1532`). Tip "dentro" para o contato mas "fora" para a satisfação. H-P4-3. |
| `oral_inside` só escrito com `zone_mode=="oral"` | **Existe, falha de harness no teste** | `_oral_feeding` (`:1477-1478`) e `_reactions` (`:1834-1835`): boca por `oral_inside` — `se oral_inside > 0,010: mouth ≥ 0,62 + 0,26·(oral_inside/0,055)`. `adult_oral_climax_test.gd:31` usa `present("oral")` sem posição, logo `zone_mode==""`, `oral_inside` nunca é escrito — falha persistente em 523 e 5802 ("a boca abre com a profundidade"). H-P4-4. |
| `_presenting()` verdadeiro em toda posição com `pose` | **Falha comprovada por leitura** | `_presenting() = _present_pose() != ""` (`:837-838`); `_present_pose()` (`:1988-1991`) devolve o `pose` da posição corrente. Verdadeiro em chair, low_front, prone, stand_lean, chest_close, surface — mesmo com a peça presa à câmera (`state==ATTACHED`, `present_kind==""`). Efeitos em low_front sem apresentação: `_oral_feeding` zera `oral_feed` (`:1471-1474` — **inserção oral automática impossível em low_front por construção**); grip de atração desligado (`:1552`); `_grip_host` retorna (`:1599`); `_lean` zera (`:1613`); `_autonomy` corta `auto_hold` (`:1735-1738`); `_reactions` esconde o contato (`:1821`); `_position_pose` zera `spread` (`:1926`); `_position_look` retorna (`:1963`). H-P3-1. |
| Caixa oral estreita para low_front | **Existe, falha comprovada em headless** | `_real_contact("oral")` exige `depth ≥ 0,010` **e** `_oral_box_ok(zone, 1,0)` (`:1517-1525,1455-1460`): `up ±0,0288 m`, `|side| ≤ 0,0321 m` (leg 0,846). O `lateral` inicial em low_front já é 0,022. Arraste manual em low_front falhava em 523 (depth −0,015, `real=false`) e continua em 5802 (depth 0,045, `real=false`, sat 0,00). H-P3-3. |
| `low_front.primary == "oral"` | **Existe; se o esperado era vaginal, é erro de tabela, não de código** | `sex_positions.gd:24`. `presentation_position_test.gd:10` espera `oral`. D4 em aberto. H-P3-4. |
| Satisfação / clímax | **Existe, ritmo não validado como experiência** | `RATE_BASE = 5,0`, `RATE_DEPTH = 26,0`, `DECAY = 7,0` (`:49-51`); `stimulate` (`:1346-1355`) até ~75,7 %/s (clímax em 1,3–3 s). NEXT_STEPS.md §5.4 / next_steps_2.md §4 propõem 25–45 s — **proposta, não implementada, e nenhum teste de ritmo existe**. `_ejaculate` (`:1356-1368`) com `CLIMAX_TIME = 2,4`. |
| Força lateral senoidal permanente em vaginal | **Existe** | `_position_pose` (`:1925-1960`): `pelvis.apply_central_force(right·sin(jiggle_phase)·massa·g·0,010·spread)` — força lateral contínua enquanto `zone_mode=="vaginal"`, somada ao PD do `drive`. Candidata H-P2E-5 para a deriva de rear. O grip de rear tem peso ×0,12 (`:1555-1557`, comentário: peso cheio soltava um pé em ~10 s). |
| `hip_contact` (toque de quadril) | **Existe, comprovado na BUBUROSTO** | `gameplay/hip_contact.gd` (51 linhas): elipsoide da Rosé (ver §4.2), mola amortecida `230·(target−weight) − 18·vel`, canais `contact_left`/`contact_right`. `hip_contact_gameplay_test.gd` roda na BUBUROSTO (`g.profile=load("res://rig/buburosto.tres")`, `:59`) e mede deslocamento unilateral/bilateral por vértice. **É um dos únicos dois testes que rodam na BUBUROSTO.** |

### 5.4 Mãos, olhar e Vitality

| Item | Estado | Evidência |
|---|---|---|
| Mãos visuais (`procedural_hands.gd`, `hand_points()`) | **Existe, comprovado em headless (parcial)** | `_presentation_hands` (`adult_interaction.gd:2098-2124`): duas mãos na boca em `"low"`, nos seios em `"chest"`/`"surface"` (`drop=.08`, `ahead=.12`), nos glúteos em `"prone"`, no quadril em `"chair"`/`"stand"`. `hand_points()` (`:2176-2210`): mãos na haste quando solta/apresentada, nos seios em contato `breast`, perto da base em contato oral (com `auto_hold`). `presentation_position_test.gd:70` comprova 2 mãos por posição (Rosé). `adult_underdesk_test.gd` comprova as duas mãos na haste na autonomia oral. **As mãos são puramente visuais** (`hands.sync` em `_process`, `gameplay.gd:930`): não aplicam força nem colidem. |
| Olhar ativo durante contato | **Não existe** | `buburosto_vitality.gd:12-24` (`resting()`): desliga totalmente o olhar com qualquer posição, contato ou apresentação. `next_steps_2.md` §6.2 propõe olhar ativo com `eye_rest` — **proposta**. AGENTS.md: nunca substituir o pose importado de `EyeBone_*_A01` por identidade. |
| Vitality | **Existe, só fora de posição/contato** | `buburosto_vitality.gd` (92 linhas): só corre com `character_id == buburosto`, fora de posição, contato, agarre, clímax, ejaculação, peça apresentada e zona. Escreve `Mouth_Smile01`, `Eye_Tired`, `Brow_Up_L/R`, compõe `EyeBone_*_A01` sobre o repouso importado. `observation.rest()` (`observation.gd:85-106`) lê `core.skin` (migrado na Fase 1) e aplica grip leve de respiração/olhar. |
| Wetness / suor / brilho úmido | **Não existe** | next_steps_2.md §5 propõe `wetness`/`wet_depth` em `DihSkin` — **proposta**. Hoje só existem emissor de fios de saliva (`_build_saliva`, `_saliva_step`, ligado só com `zone_mode=="oral"` e `speed > 0,035`) e gotas estáticas de sêmen (`_cum_burst`). |
| Háptica | **Existe, mínima** | `gameplay.gd:1235-1237` (`pulse_haptic`, `Input.vibrate_handheld(12)`): só no início de toques no corpo. next_steps_2.md §6.4 propõe estender — **proposta**. |

---

## 6. Transições e recuperação

### 6.1 Transição de pose

| Item | Estado | Evidência |
|---|---|---|
| `start_pose_transition()` / `blend_from()` | **Existe** | `lab.gd:537-540` (foto via `pose_reference.snapshot()`), `pose_reference.gd:106` (`blend_from`: slerp + lerp a partir da foto), `lab.gd:623-641` (`tick_reference`: `transition_elapsed`, `smoothstep`, limpa ao fim). Durações: `select_base` 0,60 s; piso ≥ 1,15 s; surface 3,4 s; prone 2,6 s (`gameplay.gd:478-485`). |
| `transition_from` lido em vários lugares | **Existe** | `gameplay.gd:683` (trava `floor_pose`), `:564` (clearance senoidal), `:569` (segundo alívio), `adult_interaction.gd:1484,1510,1732` (`pose_ready`), `:1420` (`settling` trava satisfação durante a transição). |
| `postural_region` / memória postural | **Existe** | `lab.gd:220-260`: se `floor_pose` → `floor_leg_reference`; senão `postural_memory.observe` + `apply_roles` nos braços/pernas a cada 2 quadros quando `confidence > 0,5`. `postural_memory.gd` (246 linhas): `observe` (`:72-124`, captura após 0,40 s estável, `confidence` até 1,0), `blend` (`:156-165`, mistura `travel`/`lumbar`/`chest` com `s = 0,85·confidence`, `foot_goals` lerp 0,25), `floor_leg_reference` (`:173-246`, decai peso a 0 a 3/s quando a perna está elevada sem apoio distal, `accommodating_legs = 0,22`). |
| **Memória nunca resetada em `select_position`** | **Falha comprovada por leitura** | `postural_memory.reset()` existe (`:44-57`) mas **nenhum chamador em `select_position`/`select_base`** — memória de uma pose anterior continua puxando o corpo na seguinte. H-P2E-2 (candidata à deriva de rear). `foot_anchors` também persistem. |
| `pose_library` (poses customizadas) | **Existe, fora do caminho das posições** | `rig/active/pose_library.gd` (56 linhas). Não é memória de personalidade (ROADMAP.md 1.5: "A memória postural atual só devolve uma pose que assentou"). |

### 6.2 Recovery (estado 4)

| Item | Estado | Evidência |
|---|---|---|
| `observe_recovery()` | **Existe, com isenções por estação** | `gameplay.gd:384-460`: dispara com `down_time > 0,18 s` (`low = up<.52 ou (height<.56 e base in [0,3,4])`); reinicia transição (1,25 s) com força × `smoothstep(recovery_phase)`; `adjust_reference()` soma flexão de recuperação por cima da inclinação. Isenções para estação ativa (`:416-440`): `pose_gap < 0,28` (ou `< 0,40` com pé e sem queda), caso `chair` com pelve acima do banco. **Um corpo vindo do chão não passa em `pose_gap < 0,28`** — H-P1-2 (Recovery sequestrando a saída do chão). Não confirmada por série temporal. |
| `select_base(0)` com pelve baixa força estado 4 | **Existe** | `gameplay.gd:471-472`: pedir base 0 com pelve < 0,58·leg entra em Recovery. É o caminho de `prone→stand_lean` — que mesmo assim se recupera após assentar (tronco 0,942, sonda §1). |
| `_raise_before_chair()` | **Existe** | `gameplay.gd:219-255`: alterna base 0 ↔ 1 para levantar antes de sentar; esconde o banco enquanto a pelve está acima de `seat_top + 0,36` (toque de coxa com pelve alta travava o joelho a ~177°). |
| `reconcile_ground_reference()` | **Existe, com banda estreita** | `gameplay.gd:361-380`: só corrige se a profundidade exceder `contact_band·leg` (0,045·leg, `character_profile.gd:87`). No chão, `gameplay.gd:547` limpa `balance.contacts` a cada tick e não chama `balance.integrate()`; ao voltar para base < 6, `balance.height` é o valor de antes da entrada no chão. H-P1-3. |
| `ground_balance` / `balance_lab` | **Existem, mas `balance_lab` não é o caminho do jogo** | `rig/ground_balance.gd` (129 linhas): `integrate` (`:70-124`) com `balance_gain = 0,65`, casco de apoio, `height`/`velocity`. `rig/balance_lab.gd` é cena de laboratório (`balance_lab.tscn`), não a cena principal — `gameplay.gd` estende `rig/active/lab.gd`. |

---

## 7. Estados de interação

| Estado / flag | Onde vive | Estado |
|---|---|---|
| `oral_feed` / `oral_stroke` / `oral_inside` / `oral_gape` | `adult_interaction.gd:209-214` | **Existe, quebrado após arraste** (ver §5.3, H-P4-2). `oral_feed → 0,095` só se `zone_mode=="oral" e contact=="oral" e ATTACHED e not grip_active e auto_ready` (`:1484-1491`). |
| `manual_override` / `manual_insert` / `manual_insert_target` | `:199-202` | **Existe, reset assimétrico**: zerado por `clear_pose_residual` e por `set_zone` quando o modo muda — mas o reset em `_oral_feeding`/`_auto_insertion` exige `acting e manual_insert_target ≤ 0,005`. |
| `_presenting` / `present_kind` | `:837-838`, `:166` | **Existe, semântica errada** (ver §5.2, H-P3-1/H-P3-2). Lido em 8 lugares (`_oral_feeding`, `_attached_contact`, `_grip_host`, `_lean`, `_autonomy`, `_reactions`, `_position_pose`, `_position_look`). |
| `_lean` / `oral_follow` | `:177-180`, `:1612-1636`, `:1641-1654` | **Existe**: `_lean` puxa a coroa para o eixo via `apply_grip` na cabeça (ganho 0,30+0,16·follow); `_oral_track` puxa a cabeça para o tip (ganho `TRACK_GAIN = 0,18`). Sem grip durante o arraste (`touch_id != -99` desliga a atração, `:1552`), a cabeça não acompanha o tip — H-P4-5. |
| `auto_idle` / `auto_near` / `auto_hold` / `auto_lick` / `auto_nudge` | `:216-224`, `_autonomy` `:1709-1768` | **Existe, comprovado em headless (oral)**: `adult_underdesk_test.gd` (PASS no 5802) comprova iniciativa oral passiva (proximidade, nudge, lambida, mãos na haste, corte por gesto). Autonomia vaginal: `_auto_insertion` (`:1498`) — é o mecanismo que nasce inserido em rear/chair/stand_lean (H-P2A-1). |
| `spread` / `jiggle_phase` | `:198-199`, `_position_pose` `:1925-1960` | **Existe**: `spread` 0,26 em vaginal, até ~0,86 em contato; morphs `HIP_MORPHS` + escala da pelve `(1+spread·0,045, 1, 1+spread·0,055)` + força lateral senoidal (ver §5.3). Em rear, o grip lateral de coxa é desligado (`:1952-1955`, comentário: 7,5 cm a ganho 0,16 tirava os dois pés em ~40 quadros; 2,8 cm ainda soltava um pé em 8 s). |
| `zone_mode` | `:194`, `set_zone` `:1256-1286` | **Existe**: `"oral"`/`"vaginal"`/`"chest"` ou `""`; persiste até a próxima `select_position`/`set_zone`; o alvo físico é recalculado todo quadro a partir do osso. Assimetria: `set_zone` zera inserts ao mudar de modo, mas `present_kind`/`state` continuam. |
| `contact` / `depth` / `satisfaction` | `:167-169` | **Existe**: `contact` é string (`"oral"`, `"vaginal"`, `"breast_l/r"`, `"breast"`, `""`); `depth` é `|zone.depth|` clampado a `ZONE_DEPTH`. Satisfação só sobe com `_real_contact` e (não `_presenting()` ou `stroking`) (`step`, `:1427`). |

---

## 8. Rig e proporções da BUBUROSTO

| Item | Valor verificado | Fonte |
|---|---|---|
| Perna (`leg`) | **0,846 m** | Sonda da fase 2.2; `BUBUROSTO_ANCHORS` comentário (`adult_interaction.gd:122-125`). |
| Massa | 46,0 kg (padrão 56 kg) | `rig/buburosto.tres`: `mass_kg = 46.0`. |
| Proporções de massa | peito 0,18 (0,20), cabeça 0,102 (0,08), coxa 0,12 (0,112) | `rig/buburosto.tres:25-26` (`mass_proportions`). |
| Ossos | `pelvis: root_x`, `lumbar: spine_02_x`, `chest: spine_03_x`, `head: head_x`, coxas `thigh_twist_l/r`, canelas `leg_stretch_l/r`, pés `foot_l/r`; opcionais `thigh_stretch_l/r`, `arm_stretch_l/r`, `forearm_twist_l/r` | `rig/buburosto.tres` (`bones`, `optional_bones`). Eixo lateral é o osso Z na BUBUROSTO, X na Rosé, com yaw de 90° na dobradiça do joelho. |
| `collider_boxes` | **Só a pelve**: `(0,28; 0,16; 0,205)` | `rig/buburosto.tres:31`. Demais segmentos usam cápsula/esfera (e depois o casco convexo de `fit_skin_contact`). |
| Solas | `sole_offsets` `(±0,000282; 0,04514; −0,034884)`; `sole_half_width` 0,055 (vs 0,075 padrão); `sole_half_length` 0,136; `camera_height` 0,82 (vs 1,04) | `rig/buburosto.tres`. |
| `radius_factor` próprio | pelvis 0,51; chest 0,36; thigh 0,185; shin 0,109 | `rig/active/buburosto_muscles.tres:5` (vs padrão 0,55/0,31/0,21/0,14). |
| Limites articulares | **Não sobrescritos** (ver §3.3) | `character_profile.gd:64-70` (padrão para as duas personagens). |
| `joint_axes_degrees` | **Vazio `{}`** nos dois recursos | `muscle_profile.gd`, `buburosto_muscles.tres`. |
| Malha / face | `assets/buburosto.glb`; `Corpo`/`Rosto`/`Quadril`; `hair11` (`assets/hair11.glb`, não substituído); import repete `queda_labio_mm -15.8` e `verts_boca 435` | `ARCHITECTURE.md`, `rig/buburosto.tres` (`mesh_roles`, `collision_skin_parts = ["Quadril","Pescoco"]`). |
| Personagem padrão da cena | **Rosé** (`rig/rose_131.tres`) | `rig/full_body_lab.tscn:4`. A BUBUROSTO só entra por `select_character` ou por save (`gameplay.gd:82-88`, `character_manager.gd`). |

---

## 9. Testes existentes

84 arquivos `*.gd` em `tests/` (incluindo ferramentas como `posture_capture.gd`,
`stability_capture.gd`, `hand_capture.gd`, `oral_frame_diag.gd`). As 11 suítes
da validação 2.1.2 + os 2 testes da BUBUROSTO, com resultado no 5802:

### 9.1 As 11 suítes (validação 2.1.2: 5802 = 6 PASS / 5 FAIL, 34 falhas)

| Suíte | 5802 | Personagem | O que cobre | Limite conhecido |
|---|---|---|---|---|
| `piece_initial_entry_test.gd` | FAIL 24 | **Rosé** (padrão, sem `select_character`) | Estado inicial da peça (fora, alinhada, sem satisfação) em oral/low_front/rear/chair/stand_lean/prone; inserção manual ATTACHED (in/out); DETACHED sem salto; inserção automática por ação (`flex`) e autonomia oral; bloqueio olhos/nariz | Afirma sobre `_zone` — o próprio modelo cuja correção está em questão. Não mede a haste, volumes não-alvo, nem deslocamento por tick. Não cobre surface. |
| `adult_present_test.gd` | PASS 0 | **Rosé** | `present("oral")`/`present("chest")`, HUD, agarrar haste, encaixe oral solto, `lean`, boca, ereção, `leave_present` | Não cobre apresentação vaginal (não existe). |
| `adult_gameplay_test.gd` | FAIL 1 | **Rosé** | detach/reattach, visibilidade por pitch, visão normal, toque no seio esquerdo, satisfação→ejaculação→reset, integridade do corpo | A 1 falha ("toque alcança o seio esquerdo") é `breast_r` no lugar de `breast_l` desde a Fase 1 — o corpo livre não é mais puxado para `sk`. |
| `adult_position_test.gd` | FAIL 1 | **Rosé** | oral (tip na boca, contato, boca, estabilidade 54+ quadros), rear (câmera atrás por `rear_horizontal()`, tip na vagina, `spread`, morphs), detach/reattach, livre | A 1 falha restante é "a base fica baixa no quadro, presa no quadril" (não a câmera traseira — essa passa desde a Fase 1). Ainda lê `g.sk` em asserções (TECHNICAL_DEBT.md). |
| `adult_underdesk_test.gd` | PASS 0 | **Rosé** | Autonomia oral passiva: proximidade, `auto_idle`, nudge, lambida, língua, mãos na haste, corte por gesto, olho/sobrancelha, jiggle, saliva | Só oral. Não cobre autonomia vaginal. |
| `adult_oral_climax_test.gd` | FAIL 1 | **Rosé** | `present("oral")` sem posição, `oral_follow`, boca×profundidade, sucção, respiração, clímax, ejaculação, limpeza, escala do peito | **Falha de harness**: roda sem `zone_mode`, então `oral_inside` nunca é escrito e "a boca abre com a profundidade" falha em 523 e 5802 (H-P4-4). |
| `presentation_position_test.gd` | PASS 0 | **Rosé** | 6 specs (chair/prone/chest_close/low_front/stand_lean/surface): zona, base, estação, gap < 0,16, lado da câmera, zona alargada, 2 mãos; `list().size()==9`; detach/reattach na cadeira; livre | **Quebra com a depreciação da surface** se não for ajustado junto: `size()==9` (`:36`) e spec surface (`:12`). |
| `stability_hotfix_test.gd` | PASS 0 | **BUBUROSTO** | 20 ciclos livres (olhar fecha, altura em pé, deriva da pelve < 0,08); boca fechada e base correta nas 6 posições; apresentação não segue o jogador | É um dos únicos dois testes da BUBUROSTO. Pelve livre 0,02 m no 5802. **Referencia surface** (`:83,89`) — quebra com a depreciação se não ajustado. |
| `stability_observation_test.gd` | PASS 0 | **Rosé** | 20 ciclos soltar/voltar olhar (corpo não segue o passeio < 0,12, lente volta < 0,08); cadeira com olhar solto (lente anda, corpo não, peça na zona) | No 5802 passa com 0 — diferente da Fase 2.1.1 (FAIL 2 no 877). |
| `vitality_test.gd` | PASS 0 | **Stub, não a cena** | Usa `tests/vitality_stub.gd` (jogo e corpo falsos), não `main.tscn`. Olhar volta no oral, pelve sem grip em posição, contato oral conserva expressão, Rosé não recebe vitalidade | **Não prova o comportamento da Vitality no jogo real.** 2 ERRORs `!is_inside_tree` em `buburosto_vitality.gd` nos logs da 2.1.2, exit 0 mesmo assim. |
| `postural_fidelity_test.gd` | FAIL 7 | **Rosé** (padrão, sem `select_character`) | 6 poses diretas + 30 transições; assinatura (y, tronco, assento, chão, pés, mãos, base); `settle` até 840/900 quadros, calma 36 quadros < 0,002; repetição `dy < 0,12`, `dtrunk < 0,28`; surface≠prone > 0,2 | **Não mede orientação real do tronco** (só altura da pelve e escalar peito−pelve·UP); aceita prone com y 0,04–0,22 e tronco −0,06–0,45 — a sonda mostra que esses números passam num corpo dobrado. **Referencia surface** (`:7,39,61-90`) — quebra com a depreciação se não ajustado. |

### 9.2 Os dois testes da BUBUROSTO

| Suíte | 5802 | O que cobre |
|---|---|---|
| `hip_contact_gameplay_test.gd` | (não está entre as 11; roda na BUBUROSTO) | `g.profile=load("res://rig/buburosto.tres")` (`:59`); localiza o elipsoide de contato nas nádegas por vértice de malha, mede deslocamento unilateral (≥ 0,006) vs bilateral (≤ 0,001). **Usa o elipsoide da Rosé como alvo de localização** (`expected = (±0,084; 0,925; −0,133)`, `:24`). |
| `stability_hotfix_test.gd` | PASS 0 | Ver §9.1. Padrão de troca de personagem a reaproveitar (`select_character("buburosto")`, `:66-71`). |

### 9.3 Outros testes relevantes (não rodados na 2.1.2)

| Suíte | Personagem | O que cobre |
|---|---|---|
| `posture_capture.gd` / `stability_capture.gd` | BUBUROSTO (troca explícita, como o hotfix) | Capturas + `apoios.txt`. **`posture_capture.gd` trava em headless** (morta por SIGTERM após ~28 min, `apoios.txt` vazio): `snap()` aguarda `RenderingServer.frame_post_draw`, que não dispara sem renderização. Ferramenta quebrada, não teste. |
| `adaptive_pose_control_test.gd` | (base 7, sem posição) | Testa a **base 7** ("Deitada"), não a posição surface. **Continua válido após a depreciação.** |
| `cloth_contact_test.gd` (28 linhas) | — | Projeção em 3 partículas contra plano/esfera/cápsula/caixa, sem envelope e sem peça. |
| `cloth_skin_sweep_test.gd` | — | Telemetria de penetração do tecido (`max_mm`, `max_step_mm`) — o padrão de telemetria a reaproveitar para a sonda de penetração da peça (§13, §8.5 do diagnóstico). |
| `observation_test.gd` | — | `observation.rest()` / olhar solto. |
| `contact_persist_test.gd`, `interaction_test.gd`, `support_response_test.gd`, `balance_test.gd`, `balance_frame_test.gd`, `torso_suspension_test.gd`, `fall_cycle_test.gd`, `active_ragdoll_test.gd`, `segment_fault_test.gd`, `postural_integration_test.gd`, `postural_memory_test.gd` | maioria Rosé/padrão | Cobertura de subsistemas (memória postural, resposta de apoio, equilíbrio, queda, ragdoll). **Não foram rodados na 2.1.2**; o relatório cobre só as 11. |
| `gameplay_cost_test.gd`, `active_cost_test.gd`, `cloth_cost_test.gd` | — | Custo por tick. Nenhuma medição de custo no S25 existe. |

### 9.4 A lacuna de evidência (o ponto central)

**9 das 11 suítes rodam na Rosé por omissão.** Nenhuma chama
`select_character`. Só `hip_contact_gameplay_test` e
`stability_hotfix_test` rodam na BUBUROSTO. Consequência: profundidades
iniciais, 21→24 falhas, 3 orais novas, postura 15→7 — **tudo medido na
Rosé**. A sonda da fase 2.2 (`phase-2-2/probe_buburosto.gd`) é a primeira
medição direta das 6 poses na BUBUROSTO no 5802 — e ela mostra que a
Rosé não representa a BUBUROSTO (prone "passa" na Rosé e é corpo
enrolado na BUBUROSTO). O rascunho `BUBUROSTO_POSTURAL_SUITE_DESIGN.md`
descreve a suíte que falta (`buburosto_postural_fidelity_test.gd`,
sugerido): 6 poses (5 após C1), direta + 30 transições, assentamento,
assinatura, repetição, troca de personagem padrão do hotfix, falha
explícita se não for BUBUROSTO, **faixas medidas na BUBUROSTO, não
copiadas da Rosé**.

---

## 10. Consolidação — experiências-alvo

### 10.1 O que já existe e pode ser aproveitado

| Experiência-alvo | O que existe | Evidência de aproveitamento |
|---|---|---|
| Prone horizontal deitada (alvo D1 parcial) | Base 8, `tick()` de piso, `fit_floor_reference`, transição 2,6 s, `pose:"prone"`, câmera traseira, mãos nos glúteos, zona vaginal | O caminho existe de ponta a ponta; o defeito é de **mecanismo**, não de ausência. Aproveitar: `select_position("prone")` → `select_base(8)` → `tick()` + `fit_floor_reference` + `drive()` com `floor_pose`. |
| Curvada em quatro apoios (rear / "inclinada de pé") | Base 3, `adjust_reference` (lombar +6°, peito +8° em rear), `rear_horizontal()`, câmera traseira, zona vaginal, `hold_stance` | Rear assenta com os dois pés por 720 quadros, estado 1 (Fase 2). Aproveitar: base 3 + `hold_stance` + `rear_horizontal()`. |
| Inclinada em pé (stand_lean) | Base 0, `adjust_reference` (lombar +16°, peito +18°, cabeça −6°), `pose:"stand"`, zona vaginal | **Direta comprovada no headless da BUBUROSTO** (tronco 0,977, pés no chão). Aproveitar como está; o defeito é só de transição (H-P1-1 a H-P1-5). |
| Rear | Base 3, zona vaginal, `approach` pélvico, `spread`, morphs de nádega | Estrutura completa; defeitos são estabilidade (deriva 5 cm) e alinhamento da peça (nascimento inserido, sinal do arraste). |
| Supina de pernas para cima (surface / base 7) | Base 7, `tick()` de piso, pitch −8°, `fit_floor_reference` com segundo alívio | **A posição surface será depreciada**; a **base 7 sobrevive** via menu "Base do corpo" e `adaptive_pose_control_test.gd`. O mecanismo de deitada continua necessário para a base 7. |
| Oral em POV | `oral` (base 6, `hip:true`, `gap` 0,055), `_mouth_point` medido na malha, `_place_attached` alinhado ao vão bucal, `_oral_box_ok`, autonomia oral, `_oral_track`, `_auto_head`, saliva, `oral_follow` | **O modo oral é o mais completo do jogo**; `adult_underdesk_test` PASS. Os defeitos são pontuais (toque na haste no 5802, `manual_override`, caixas diferentes). |
| Apresentação dos seios | `present("chest")`, `_present_point`, `_show_chest(.28)`, `_presentation_hands` (mãos nos seios), morphs `CHEST_MORPHS`, `cycle_present` | Existe e passa no teste (`adult_present_test` PASS no 5802). O ponto `_present_point("chest")` está fora do canal mamário (ver §5.2) — o teste aceita, o diagnóstico não. |
| Interação com a mão | Toque em seios/glúteos (`part_at`, `begin_touch`, `_drag_part`), toque de quadril (`hip_contact`), arraste de segmento (`drag_id`, `pull_segment`, `apply_grip`), mãos visuais (`procedural_hands`, `hand_points`) | Existe e funciona no headless (parcial: toque no seio esquerdo falha — `breast_r` no lugar de `breast_l`). As mãos são visuais; o arraste de segmento aplica força real via `apply_grip`. |
| Transições naturais | `start_pose_transition`/`blend_from`, durações por posição, `postural_memory`, `observe_recovery`, `floor_leg_reference` | Existe; as transições para prone e a saída do chão para `stand_lean` são os pontos quebrados (sonda §1). |
| Contato contínuo sem clipping | **Só para o tecido** (XPBD varrido) e **só detecção** para a peça | Ver §4 e §13: não existe contato peça–corpo. É o maior trabalho da fase. |

### 10.2 O que está incompleto (existe parcialmente, precisa de correção)

1. **Prone**: referência de deitado só na pelve; sem apoio sob pelve/peito;
   joelho de chão 0,22 sem gate segura a pelve alta nas transições; pernas
   em FK puro sem alvo de pé; memória de perna solta (`floor_leg_reference`
   decai a 0 a 3/s); teste não mede orientação do tronco. **Bloqueado por D1**
   (apoio físico + altura/orientação-alvo).
2. **Rear — estabilidade**: deriva de 5 cm sem decaimento; 6 hipóteses
   (H-P2E-1 a H-P2E-6), nenhuma confirmada; a mais barata de testar é o
   passo repetido do `support_response` e a memória defasada.
3. **Rear — alinhamento**: nascimento inserido (0,086), `approach` 55%
   horizontal, sinal do arraste invertido, clipping invisível por
   construção.
4. **Low front**: `_presenting()` errado (H-P3-1), `present_kind` pegajoso
   (H-P3-2), caixa oral estreita (H-P3-3); D4 decide se a zona é oral ou
   vaginal.
5. **Oral**: toque na haste falha no 5802 (H-P4-1, não confirmada),
   `manual_override` permanente (H-P4-2, mecanismo exato), caixas
   diferentes (H-P4-3), harness do teste de clímax sem `zone_mode` (H-P4-4).
6. **Stand lean — transição**: direta correta; saída do chão com
   `floor_pose` travado / Recovery / raiz virtual / `foot_goals` obsoletos
   (H-P1-1 a H-P1-5, nenhuma confirmada).
7. **Surface**: tronco direto fora da faixa nos dois commits; indistinguível
   do prone (diferença de tronco 0,01, precisa > 0,2). **Será depreciada** —
   a dívida de "mesa" sai de escopo com a depreciação, mas o código de piso
   continua (e o assistente 0,22 não é exclusivo dela).
8. **Suíte postural da BUBUROSTO**: rascunho pronto, **não implementada**;
   nenhuma faixa da BUBUROSTO foi medida como critério de PASS/FAIL.
9. **Contato peça–corpo**: não existe (ver §13).

### 10.3 O que precisa de reformulação (não basta ajustar parâmetro)

1. **Autoridade do contato (D2)**: hoje o contato puxa o corpo até a peça
   (`apply_grip` em `_attached_contact`, `_grip_host`, `_lean`,
   `_oral_track`, `_drag_part`, `_position_pose`, `_position_look`,
   `_auto_head`, `_oral_jaw`). Qualquer arquitetura de contato pressupõe
   decidir se a correção age na peça, no corpo, ou em ambos, e em que
   ordem. Sem D2, qualquer implementação de contato herda a inversão.
2. **Semântica de `_presenting()`**: distinguir "posição com `pose`" de
   "peça apresentada". Toca 8 leitores; mudar a semântica afeta
   apresentação, grip, `_lean`, autonomia e reações em todas as posições
   com `pose`. É reformulação de invariante, não de constante.
3. **Prone elevado (D1)**: se o alvo for elevado, exige **corpo de apoio
   físico novo na cena** (corpo estático, cunha, travesseiro ou outro) —
   decisão de arquitetura, não de parâmetro. Sem apoio, o alvo é
   inalcançável por referência (o chão não empurra um quadril que não o
   toca).
4. **Modelo de contato da peça (§13)**: a peça é um ponto contra âncoras;
   não há volume, varredura, normal nem resolução. Qualquer opção (a)–(d)
   exige autoria de dados (volumes de cavidade/região para a BUBUROSTO)
   antes de qualquer ganho.
5. **Memória postural sem reset**: `postural_memory` não tem `reset()` em
   `select_position`; `foot_anchors` persistem. Se a deriva de rear for
   memória defasada, o conserto é de lifecycle, não de ganho.

### 10.4 O que é proposta, não existência (não confundir)

NEXT_STEPS.md §5 e next_steps_2.md §§1–6 propõem — **nada disso existe no
código**: peça ancorada ao quadril (sem ficar presa na lente); 3 modos
canônicos (`oral`/`vaginal`/`chest`) com `cycle_present()` ciclando os 3;
geometria de titjob com canal ao longo do esterno; ritmo de clímax 25–45 s;
`wetness`/`wet_depth` em `DihSkin`; olhar ativo com `eye_rest`; jiggle
estendido para `chest` e vaginal; háptica de encaixe/batida/ejaculação;
suor/micro-brilho. Registrar como proposta evita que a auditoria seja lida
como se esses sistemas já existissem.

---

## 11. Mapa da Surface

### 11.1 Onde é registrada e selecionada

- **Único registro canônico — não há enum**: `gameplay/sex_positions.gd:12-30`
  (`const POSITIONS`): `"surface":{"name":"Sobre superfície","primary":"chest","base":7,"zoom":.95,"reach":.46,"height":.20,"floor":.08,"push":.075,"face":"front","pose":"surface"}` (`:28`). `ORDER` (`:30`): surface é a última, índice 8. Estado inicial `id:="free"` (`:36`). `list()` (`:47`) retorna `ORDER` sem filtro. `select(next)` (`:57-58`): único guarda de existência; **não há guarda de "jogável/depreciada" em lugar nenhum** (grep por "deprecat": 0 ocorrências em todo o projeto).
- **Único caminho jogável: o menu "Posição" da aba Ações**:
  `gameplay/ui/actions_view.gd:28-36` (um `Button` toggle por chave de
  `list()`); `:64-68` (`select_position(key)` → `game.select_position(key)`);
  `:131-137` (`refresh()`: alinhamento por índice entre botões e `list()`).
  Não existe ciclo próxima/anterior, atalho de teclado/toque para posições
  (só `KEY_P` → `adult.toggle_attach()`), nem default que leve a surface.
  `player_controller.gd` só faz locomoção.
- **Porta de entrada única no jogo**: `gameplay.gd:163-195`
  (`select_position`): `:164` guarda de existência; `:169`
  `positions.select(next)`; `:179-190` ramo posição (`set_zone`,
  `select_base`, `place_pose_support`); `:194-195` `save_preferences()` +
  `refresh_actions()`. Chamadores em produção: só `gameplay.gd:142` (save),
  `:283` (`recenter()` → `"free"`) e `actions_view.gd:65`.
- **Restauração de save (porta dos fundos)**: `gameplay.gd:141-142` reativa
  surface sozinha se `user://gameplay_ui.cfg` tiver
  `camera.position="surface"`. `save_preferences()` (`:830-848`, `:847`)
  grava `positions.id` a cada `select_position` e no `_exit_tree`.
  `restore_preferences()` (`:815-829`) volta para `"free"`, nunca para
  surface. Outros saves não guardam posição (`customization_manager.gd:4`,
  `lab.gd:10`). Nenhum `.tscn`/`.tres` registra a posição surface.
- **Transições automáticas para surface: nenhuma em produção.** Nenhum
  código chama `select_position("surface")` fora de testes/ferramentas.
  `observe_recovery()` (`gameplay.gd:386-460`) e `select_state(4)` nunca
  chamam `select_position`. `postural_memory` é genérica, sem id de posição
  e sem fallback para surface.
- **Base 7 ("Deitada") é alcançável sem a posição surface — rota
  independente, e deve ser preservada.** Menu "Base do corpo"
  (`actions_view.gd:40-46`) → `select_base(7)` (`gameplay.gd:462-485`).
  Nesse caso os ramos específicos de surface (`gameplay.gd:482,521,564,569`)
  **não** disparam, porque testam `positions.id`, não `composer.base`.
  Surface é a única posição com `base==7`. Se a remoção apagar também
  `BASES[7]` (`action_library.gd:3`) ou o tratamento de `base in [7,8]`,
  quebra o menu de base, `adaptive_pose_control_test.gd:12` e
  `tools/adaptive_control_capture.gd:86`.

### 11.2 O que depende de surface existir

Ramos de produção guardados por `positions.id=="surface"` (viram código
morto, não erro, se o id nunca ficar ativo): `gameplay.gd:482-483`
(transição de 3,4 s); `:521-530` (referência deitada no `tick()`);
`:564-565` (amplitude `.28` em `fit_floor_reference()`); `:569-573`
(segundo alívio `0,18·leg`); `sex_positions.gd:91-97` (`want()`,
compartilhado com `chest_close`); `adult_interaction.gd:2023`
(`_presentation()`: `_show_chest(.16)`); `:2117-2125`
(`_presentation_hands()`: `drop=.08`, `ahead=.12`).

Testes que a referenciam diretamente (quebram ou perdem cobertura sem
ajuste conjunto): `postural_fidelity_test.gd:7,39,61-90` (POSES, `pose_ok`,
todos os pares src→dst, e `:80` `prone.trunk - surface.trunk > 0.2`);
`presentation_position_test.gd:6-12,36,47-51` (spec surface, `size()==9`);
`stability_hotfix_test.gd:83,89` (lista com surface, indexação direta
`POSITIONS[id]`); `posture_capture.gd:61` (lista com surface).
Não a referenciam: `piece_initial_entry_test.gd:49,72` (não cobre
surface), `adaptive_pose_control_test.gd` (testa a **base 7**, continua
válido). `pose_library`/`pose_reference`/`postural_memory`/
`postural_hold` nunca citam surface.

### 11.3 O que quebraria sem cuidado

- Apagar de `POSITIONS` sem tocar em `ORDER`: o botão continua existindo
  com nome fallback "Livre" e o clique retorna silencioso — menu mentiroso,
  sem erro. Pior tipo de quebra.
- Apagar de `ORDER` sem apagar de `POSITIONS`: some do menu, mas continua
  selecionável pelo save e por chamada direta — depreciação furada.
- Apagar dos dois: saves antigos com `"surface"` são tratados com segurança
  (`gameplay.gd:141-142` ignora e fica em `"free"`), desde que o guarda
  `POSITIONS.has` continue lá; o valor órfão fica no arquivo até a próxima
  `save_preferences()` sobrescrevê-lo.
- Não há enumeração por índice para quebrar (chaves são strings); o risco
  de índice é só o alinhamento botão↔lista (`actions_view.gd:131-137`) e o
  `size()==9` do teste.
- Aviso de homônimos: a maioria dos acertos de `surface` no projeto **não**
  é a posição — é malha (`surface_get_arrays`, `add_surface_from_arrays`),
  `direct/surface_picker.gd` e `cloth/dynamic_surface.gd`.

### 11.4 Mecanismo mínimo proposto (apontar, não implementar)

Princípio: **flag no registro + filtro na seleção; registro, base 7, saves
e código específico intactos** (DIAGNOSIS_2_2.md §7.4, verificado contra o
código nesta auditoria):

| # | Ponto exato | Proposta |
|---|---|---|
| 1 | `sex_positions.gd:28` | Acrescentar `"deprecated":true` à entrada `"surface"` (demais campos, `ORDER` e `POSITIONS` intactos). |
| 2 | `sex_positions.gd:47` | **Não mudar `list()`** (continua o registro completo). Acrescentar `list_playable()->Array`, `ORDER` filtrado por `not deprecated`. Alternativa mais invasiva (mudar `list()`, criar `list_all()`) obrigaria a tocar o teste de contagem. |
| 3 | `actions_view.gd:30` e `:132` | Trocar `list()` por `list_playable()` nos dois lugares (construção e `refresh()`), mantendo o alinhamento índice↔botão. Único ponto que tira surface do alcance do jogador. |
| 4 | `gameplay.gd:163-164` (`select_position`) e `sex_positions.gd:57-58` (`select()`) | Rejeitar se depreciada. Defesa em profundidade para chamadas diretas. |
| 5 | `gameplay.gd:141-142` (restauração de save) | Mesmo guarda — sem ele, um save antigo **ressuscita** a posição. Com o guarda, cai em `"free"`. |
| 6 | `gameplay.gd:847` (`save_preferences`) | Se `positions.id` estiver depreciado, gravar `"free"`. Opcional, fecha o ciclo. |
| 7 | Não tocar | `ORDER`, `BASES[7]`, ramos `gameplay.gd:482,521,564,569` e `adult_interaction.gd:2023,2117` (mortos, inofensivos, úteis se a depreciação for revertida), `pose_library`/`pose_reference`/`postural_memory`, `icons.gd:25`, `player_controller`, `character_manager`. |
| 8 | Testes (acompanhamento obrigatório) | Remover `"surface"` de `postural_fidelity_test.gd:7`, `presentation_position_test.gd:12`, `stability_hotfix_test.gd:83` e `posture_capture.gd:61`. Sem isso, esses 4 arquivos falham mesmo com o jogo correto. `adaptive_pose_control_test.gd` **não** muda. |

Decisão em aberto (D5): manter `list()` como registro completo (testes de
contagem intactos) ou torná-lo a lista jogável (custo: `size()==9` → 8 e
renomear o conceito nos testes). Em qualquer variante, os pontos 4–5 são
indispensáveis — filtrar só a UI deixa o save como porta dos fundos.
Exibir como "indisponível/depreciada" onde houver necessidade de manter sua
identificação: o botão pode ser omitido (proposta acima) ou renderizado
desabilitado — decidir na implementação; omitir é o mínimo e o mais seguro.

Consequência documental da depreciação (não coberta em nenhum arquivo): o
roteiro S25 (`S25_ROTEIRO_2_1_2.md` item 1: "Surface direta") e o rascunho
da suíte BUBUROSTO (que mantém o critério de tronco negativo da surface e
o check surface≠prone) pressupõem a surface existindo — precisam ser
atualizados em conjunto, e o assistente 0,22 do 5802 **não** é exclusivo da
surface (vive no ramo `floor_pose` e também sustenta o prone), de modo que
"remover a surface" não remove o assistente nem resolve o tronco dela.

---

## 12. Opções de arquitetura de contato (DIAGNOSIS_2_2.md §8.3 — resumo, sem escolha)

**Sem escolha final.** A decisão prévia necessária (D2) vem antes de
qualquer opção: hoje o contato puxa o corpo até a peça
(`adult_interaction.gd:1532-1565`, `apply_grip`); cada opção pressupõe uma
resposta diferente para "a correção age na peça, no corpo, ou em ambos, e
em que ordem", e a inversão atual contamina qualquer medição de contato.

| | (a) Estender proxies existentes | (b) Peça como partícula/corpo no XPBD | (c) Sistema compartilhado, parâmetros por personagem | (d) CCD / subpassos |
|---|---|---|---|---|
| **Ideia** | Peça consulta os mesmos volumes que o tecido já usa (`collision_shapes`, `controller.gd:254`) e/ou formas rígidas, com teste de segmento varrido (haste) e projeção para fora ao longo da normal, com deslizamento tangencial. | Tip/haste como partículas XPBD (ou um `hold` — `xpbd.gd:565`, `solve_hold`, com `grab_force` limitado) dentro dos subpassos do tecido, herdando contato varrido, atrito e `limit_surface_travel`. | Uma única consulta — "dado um segmento (ou ponto + raio), devolva penetração, normal, ponto de superfície e região" — alimentada por dados por personagem. Código compartilhado; dados (volumes, âncoras, portais, margens, prioridades) por personagem. | Limitar o deslocamento da peça por subpasso a uma fração do menor raio relevante (sensor 0,042 m; glande 0,037 m) e testar o segmento entre a posição anterior e a nova — reutilizando `capsule_entry`/`ray_entry` (`body_envelope.gd:172,196`) ou `moving_contact.sweep` (`:35`) — rodando a atualização da peça no ritmo da física (120 Hz). |
| **Custo** | Médio. O teste varrido já existe (`body_envelope.gd:140,196`); o trabalho duro é modelar as regiões que faltam (seio, nádega, boca, vagina). | Médio-alto. Reutiliza o solver, mas a peça é rígida e cinemática e lutaria com o solver a cada tick; o XPBD não acopla rotação de corpo rígido. | Alto no início (passo de autoria de dados por personagem antes de qualquer ganho); menor depois (elimina a triplicação). | Baixo. Menor mudança. |
| **Precisão** | Limitada pela cápsula por segmento: não representa seio, nádega, boca ou vagina; cápsula "gorda" demais empurra a peça para fora do contato pretendido (falso positivo nas cavidades, que precisam de **portais de entrada**, não só volumes de exclusão). Caixa/raios do envelope com até ~55 ms de defasagem (refit a 1/18 s). É preciso decidir o que fazer quando a peça já nasce penetrando. | Limitada pela correção por passada (`xpbd.gd:386`), insuficiente para arraste rápido — a dívida do tecido prova o limite (calça pico 52,62 mm, passo 69,99 mm). Não sabe "deslizar uma haste ao longo de uma superfície" sem um modelo de contato segmento-vs-volume. | Tão precisa quanto os dados por personagem. Precisa versionar junto com o perfil (`.tres`). Risco de generalizar cedo demais (provar primeiro na BUBUROSTO, depois extrair o compartilhado). | Não corrige proxies errados (varredura contra o volume errado continua errada); não resolve o estado "já penetrando" (é preciso uma regra de despenetração para o repouso/estação). A 120 Hz um arraste rápido ainda pode mover mais que o raio por tick. |
| **Compatibilidade (AGENTS.md / arquitetura)** | **Compatível.** Reutiliza geometria já medida; respeita a autoridade do Active Body (a correção é no transform cinemático da peça, não em forças no corpo); precedente de `fit_skin_contact` (`active_body.gd:415`). | **Tensão.** `AGENTS.md` proíbe alterar `cloth/xpbd.gd` sem pedido com defeito medido — a integração teria de usar a API pública existente (`step`/`colliders`/`hold`) ou obter essa aprovação. | **Compatível**, se implementada como consulta analítica pura (opção (a) generalizada) ou como serviço usado também pelo XPBD (opção (b) generalizada). A decisão entre essas duas formas não pode ser tomada sem as medições do §8.5 do diagnóstico. | **Compatível.** Não toca `xpbd.gd` nem `make_segment`. |
| **Desempenho Android** | Baixo custo marginal (consulta analítica por tick contra volumes já existentes). | Custo de mais partículas e broadphase no laço do tecido no Android — **desconhecido, precisa de orçamento**. | Custo de uma consulta por tick; broadphase compartilhada reduz duplicação. **Desconhecido no S25.** | Custo por subpasso no Android precisa de orçamento. O tecido já faz subpassos (`controller.gd:279`, `ceili(dt·120)`) e mesmo assim tem resíduo medido — CCD sozinho não é prova de contato resolvido. |
| **Manutenção** | Baixa: reaproveita o envelope; o custo é a autoria dos volumes de região. | Alta: acopla a peça (rígida, presa à câmera) ao solver do tecido (deformável); qualquer mudança no XPBD afeta a peça. | Média: um só lugar para a matemática; dados por personagem versionados com o perfil. Elimina a triplicação (§4.3, sistemas órfãos). | Baixa: pouca superfície de código; mas não resolve o problema de fundo, então o débito retorna. |

### O que NÃO fazer (DIAGNOSIS_2_2.md §8.3)

- **Segundo solver redundante sem justificativa:** já existem Godot Physics
  (corpo) + XPBD (tecido) + analítico (peça). Um terceiro resolvedor
  duplicaria broadphase/proxies e criaria uma segunda fonte de verdade para
  "superfície". Só se justifica com medição mostrando que nenhum dos três
  pode hospedar a consulta.
- **Forças arbitrárias:** o padrão atual já puxa o corpo até o tip via
  `apply_grip`. Estender isso mantém a inversão de autoridade e troca
  penetração por oscilação. Força só com modelo (massa, direção, limite) e
  medição.
- **Deslocamentos fixos para mascarar penetração:** já existem presets
  posicionais (`REST_OFFSET`, `DEPTH_REST = 0,59`, `gap`/`push` por
  posição). Adicionar mais offsets esconde o defeito e quebra a
  continuidade do contato — exatamente o que a decisão do usuário vetou.
- **Teletransporte como correção:** `detach()` já solta a peça para
  `DROPPED_HEIGHT = 0,78` (`:44`, `:919-942`). Usar reposicionamento brusco
  para "sair" de penetração troca clipping por salto visual; qualquer
  recolocação precisa ser limitada, contínua e medida.

### O que medir antes de escolher (sonda nova, padrão dos testes existentes)

Os testes atuais já imprimem telemetria em JSON
(`cloth_skin_sweep_test.gd`: `max_mm`, `max_step_mm`;
`piece_initial_entry_test.gd`: `depth`, `lat`, `real`, `sat`). Limite:
`piece_initial_entry_test` afirma sobre `_zone` — o próprio modelo cuja
correção está em questão — e nenhum teste mede a haste, volumes não-alvo,
nem deslocamento por tick. `cloth_contact_test.gd` (28 linhas) testa
projeção em 3 partículas contra plano/esfera/cápsula/caixa, sem envelope e
sem peça. Itens de medição (DIAGNOSIS_2_2.md §8.5): (1) tunelamento por
arraste rápido (deslocamento do tip por tick vs 0,042 m / 0,037 m);
(2) penetração ao longo da haste (N pontos tip→base contra os volumes do
envelope, como **sonda**, não correção); (3) corpo movendo-se após a peça
(deslocamento de pelve/cabeça/peito atribuível a `apply_grip`);
(4) estabilidade com usuário parado (jitter do tip, deriva de
`manual_insert`/`auto_insert`/`oral_feed`, satisfação sem entrada);
(5) defasagem do envelope (idade da caixa vs deslocamento do osso);
(6) custo (`adult.step` e `cloth.step` µs/tick); (7) cobertura de proxies
(distância âncora→superfície do envelope/colisor por região).

---

## 13. Dependências entre sistemas

```
D1 (prone: alvo + apoio) ──→ C3/C4 prone ──→ C5 suíte BUBUROSTO ──→ C12
D4 (low_front: oral/vaginal) ──→ C6 low front
D5 (Surface: omitir/desabilitado) ──→ C1 depreciação ──→ C5, roteiro S25, rascunho da suíte
D2 (autoridade do contato) ──→ D3 (arquitetura) ──→ C10 contato (por último)
C2 instrumentação ──→ C3/C4, C7, C8, C11 (sondas apontam o motor antes de mexer)
C3/C4 (prone) ──→ C9 (rear: âncoras giram com o tronco) e H-P4-1 (oral depende da geometria do corpo)
C6 (low_front: _presenting) ──→ apresentação/grip/_lean/autonomia/reações em TODAS as posições com `pose`
C8 (rear: estabilidade) ──→ support_response + postural_memory (compartilhados por todas as poses em pé)
C10 (contato) ──→ C2–C9 estáveis primeiro (não misturar causas)
```

Dependências transversais verificadas no código:

1. **O motor de chão é compartilhado por surface/oral/prone.** O joelho de
   chão 0,22 (`active_body.gd:304-308`) vive no ramo `floor_pose` e sustenta
   as três. Mudar o joelho de chão (C3) move a regressão oral (H-P4-1) e a
   postura. Medir as 11 suítes a cada commit, não só no fim.
2. **`_presenting()` é lido em 8 lugares.** C6 precisa de teste de regressão
   de apresentação em todas as posições com `pose`.
3. **A suíte nova (C5) pode mostrar que a BUBUROSTO nunca passou nos
   critérios da Rosé** — tratar como achado, não como motivo para afrouxar
   faixas (VALIDATION.md: não afrouxar asserção para ficar verde).
4. **O contato (C10) sem D2/D3 vira retrabalho**: a inversão de autoridade
   precisa de decisão antes do código.
5. **Uma única corrida por commit em todas as fases até aqui** — repetir as
   suítes-chave duas vezes na 2.2 para estimar variação entre execuções
   (pendência registrada no relatório 2.1.2, §10).
6. **`fit_skin_contact` é one-shot no `_ready`** (`gameplay.gd:94`): qualquer
   mudança de morph/escala depois da inicialização não realimenta o colisor
   físico — dependência oculta entre apresentação (morphs) e física.
7. **A peça roda por último no tick** (`gameplay.gd:873-886`): qualquer
   correção de contato que leia o corpo precisa considerar que o corpo se
   move no tick seguinte sem consultar a peça (drive, `apply_grip`,
   autonomia).

---

## 14. Registro de conflitos (documentação × testes × implementação)

Registrados, não resolvidos silenciosamente. "Fonte" é onde cada lado está.

| # | Conflito | Lado A | Lado B | Implicação |
|---|---|---|---|---|
| C1 | Pitch supino −8° | Comentário `gameplay.gd:537`: "−8° deixa o tronco de costas perto de −0,22" | Medido: surface direta tronco +0,09 no 5802 (Rosé, relatório 2.1.2) e +0,044 na BUBUROSTO (sonda 2.2). O corpo físico não segue a referência. | O comentário mente; quem ler o código espera tronco negativo. Corrigir o comentário no mesmo tipo de commit que mexer no pitch (AGENTS.md: "se o código divergir do documento, o código manda"). |
| C2 | CHECKPOINT sem 2.1.2 | `CHECKPOINT.md` termina na Fase 2.1.1 (`877e0ce`); grep por `5802`/`2.1.2`: zero | Relatório 2.1.2 existe; ZIP candidato 5802 existe (43.871.966 bytes, SHA-256 `fa1c8e41…`). | O arquivo de estado oficial não sabe que a 2.1.2 foi medida. Atualizar em C12. |
| C3 | TECHNICAL_DEBT: "testes ainda não foram executados após estas alterações" | `TECHNICAL_DEBT.md`, seção "Desalinhamento de esqueleto e âncoras" | As 11 suítes rodaram nas Fases 0–2.1.2 (relatórios em disco). | Seção congelada no pré-Fase 0. |
| C4 | TECHNICAL_DEBT: folga da surface | `TECHNICAL_DEBT.md`, "Sobre superfície é o chão": folga 0,58 comprimentos de perna e segunda folga 0,32 / 6,4 s | Código (`gameplay.gd:564,569-573`): 0,28 e 0,18 / 2,2 s; relatório 2.1.2: tronco > 0,20. | Números do documento não correspondem ao código atual. |
| C5 | NEXT_STEPS.md §1: baseline de falhas | `NEXT_STEPS.md` §1: piece 4, present 5, gameplay 1, position 1 | Nenhuma medição registrada tem esses números (Fase 0: piece 18, present 8, gameplay 0, position 4; 523: 21/1/1/2; 5802: 24/0/1/1). | Baseline inventada ou de corrida não registrada. Não usar como referência. |
| C6 | next_steps_2.md §6.3: `observation.rest()` lê `game.sk` | `next_steps_2.md` §6.3 | `observation.gd:85-106` lê `core.skin` desde a Fase 1 (migrado; `game.sk` só como fallback se `core.skin` não existe). | Item já feito; o documento pede o que já existe. |
| C7 | NEXT_STEPS_3.md §3 item 1 | "Os 11 testes não foram executados após `29853c4`" | Fases 0–2.1.2 executaram as 11 suítes em `9c4a1db`, `cc4c690`, `9549e4a`, `e2b3f90`, `877e0ce`, `523cac0`, `5802b16a`. | Desatualizado. Item 3 do mesmo §3 registra a própria contradição (Fase 1 fechou a pergunta da câmera traseira, "o texto da pergunta permanece"). |
| C8 | CHECKPOINT: "falha conhecida de `adult_position_test` na câmera traseira" | `CHECKPOINT.md`, "O que não foi aprovado" | A asserção da câmera traseira passa desde a Fase 1 (`rear_horizontal()`); a falha restante no 5802 é "a base fica baixa no quadro, presa no quadril" (`adult_position_test.gd`, relatório 2.1.2 §5). | O que resta é quadro visual ruim + base presa no quadril, não a câmera traseira. |
| C9 | Prone: alvo vs teste vs nome | GUIDELINE.md: "De bruços com quadril alto" como cena de referência; `POSITIONS["prone"].name = "De bruços elevada"` | `postural_fidelity_test.gd:61`: prone aceita y 0,04–0,22 e tronco −0,06–0,45 (bruços baixo); `fit_floor_reference` planta a pelve no chão; sonda: pelve 0,177 m direta, 0,446–0,459 m nas transições, corpo enrolado. | Teste, guideline e nome da posição apontam para alvos diferentes, sem decisão registrada. D1 (parcial: alvo visual decidido pela referência; apoio físico e valores-alvo em aberto). |
| C10 | Mensagem do commit 5802: "12 falhas" / "6 falhas" | Mensagem do commit `5802b16a` | Medido: 523 = 15 falhas de postura; 5802 = 7 (relatório 2.1.2 §8). O "3" de entrada da peça no relatório 2.1.1 original veio de "uma corrida intermediária, com outro ganho no chão" cujos parâmetros não estão registrados. | Números sem origem rastreável. Não citar a mensagem do commit como medição. |
| C11 | Relatório 2.1.1 vs baseline fresca do 523 | Relatório 2.1.1: surface direta y 0,262 / tronco −0,23; `piece` 24; `present` 4 | Medido no 523: surface y 0,116 / tronco +0,02; `piece` 21; `present` 1 (relatório 2.1.2 §8). | Explicação: a 2.1.1 tem como base o `877e0ce`, não o `523cac0`. A comparação correta é 5802 vs baseline fresca do 523. |
| C12 | DIAGNOSIS_2_2.md: "`S25_RESULTADO_2_1_2.md` está em branco" | Diagnóstico §0.3 e §10.4 | O arquivo tem 2.438 bytes: é um **modelo** com os checkboxes vazios e as seções de sessão/decisão em branco. Nenhuma sessão registrada — mas o arquivo não está vazio, está não-preenchido. | Correção de registro: o que falta é a sessão, não o arquivo. |
| C13 | Surface = chão vs cena de referência | TECHNICAL_DEBT.md: "Sobre superfície é o chão"; NEXT_STEPS_3 Fase 2: "sem mesa" | GUIDELINE.md: cenas de referência pedem corpo apoiado em superfície; `prone` "elevada" pede quadril alto. | Decisão de produto ("não criar geometria nova") conflita com o alvo visual. A depreciação da surface tira a "mesa" de escopo, mas o prone elevado (D1) reabre a mesma pergunta com outro nome. |
| C14 | ARCHITECTURE.md: cabeçalho vs conteúdo | Cabeçalho: "arquitetura em 1.4.9.3", ponta `b0f218c` | Conteúdo descreve o estado 5802 (0,22 / 0,85 / banco / yaw) e atualizações em `29853c4`. | O documento é a melhor descrição disponível, mas o cabeçalho induz a ler o conteúdo como 1.4.9.3. |
| C15 | `_present_point("chest")` vs teste | Diagnóstico/NEXT_STEPS §5.2: o ponto (`UP*0,17 + forward*0,10`) fica fora do canal mamário | `adult_present_test.gd:71-72` PASS no 5802: "a peça é entregue entre os seios" / "há contato de seios na apresentação". | Teste e diagnóstico divergem sobre o que é "entre os seios". O teste aceita o ponto atual como suficiente. |
| C16 | `adult_position_test` ainda lê `g.sk` | TECHNICAL_DEBT.md: "`adult_position_test.gd` e `presentation_position_test.gd` ainda consultam `g.sk` em suas asserções" | Fase 1 migrou `observation.rest()` para `core.skin`, mas as asserções dos testes continuam em `sk` (o esqueleto numérico, que não acompanha o corpo físico). | As asserções medem a referência, não o corpo visível. Revisar sem afrouxar (VALIDATION.md). |
| C17 | `vitality_test` verde vs comportamento real | `vitality_test.gd`: PASS 0 no 5802 | O teste usa `tests/vitality_stub.gd` (jogo e corpo falsos), não `main.tscn`; 2 ERRORs `!is_inside_tree` em `buburosto_vitality.gd` nos logs. | O verde não prova a Vitality no jogo real. |
| C18 | `posture_capture.gd` travada | Ferramenta existe e é citada como caminho de captura | Trava em headless (SIGTERM após ~28 min, `apoios.txt` vazio); `snap()` aguarda `frame_post_draw` sem renderização. | Capturas posturais headless não funcionam por essa ferramenta; a sonda da fase 2.2 contorna medindo só números. |

---

## 15. Arquivos e módulos envolvidos (com justificativa)

### 15.1 Núcleo do jogo

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `gameplay/gameplay.gd` (1.333 linhas) | Cena de jogo: `select_position`, `select_base`, `tick()` de piso, `fit_floor_reference`, `adjust_reference`, `observe_recovery`, `place_pose_support`, `tick_reference`, `_physics_process`, entrada/toque, saves | É o ponto de entrada de todas as posições e o dono do `tick()` de chão, da Recovery e do save que ressuscita a surface. |
| `gameplay/sex_positions.gd` (180 linhas) | Registro `POSITIONS`/`ORDER`, `select`, `want()` (câmera de estação), `step` | Único registro canônico das posições; único lugar onde a flag `deprecated` entraria. |
| `gameplay/adult_interaction.gd` (2.246 linhas) | Peça, âncoras, zonas, contato analítico, apresentação, autonomia, reações, morphs, mãos | Maior arquivo do jogo; concentra todos os defeitos P2–P4 e a inversão de autoridade do contato. |
| `gameplay/ui/actions_view.gd` (158 linhas) | Menu "Posição", menu "Base do corpo", cartões de ação | Único caminho jogável para as posições; ponto 3 da depreciação. |
| `gameplay/hip_contact.gd` (51 linhas) | Toque de quadril (elipsoide + mola amortecida + morphs `contact_left/right`) | Interação com a mão no quadril; elipsoide da Rosé reutilizado na BUBUROSTO. |
| `gameplay/observation.gd` (106 linhas) | Olhar solto (`release`/`restore`), `rest()` (respiração/olhar sobre `core.skin`) | `rest()` lê `core.skin` desde a Fase 1; olhar solto congela a estação e prende a peça (`pin_station_piece`). |
| `gameplay/buburosto_vitality.gd` (92 linhas) | Repouso da BUBUROSTO (sorriso, sobrancelha, olhar sobre `eye_rest`) | Só fora de posição/contato; desliga o olhar durante a interação. |
| `gameplay/camera_overlay.gd` (94 linhas) | `framing`: estação, `station_push`/`station_gap`/`station_shift`, `aim_view` | A peça "cravada na lente" vive aqui (`station_push`/`station_gap`). |
| `gameplay/character_manager.gd` (62 linhas) | Troca de personagem (`select_character`) | A BUBUROSTO só entra por aqui ou por save; padrão da cena é Rosé. |
| `gameplay/procedural_hands.gd` (192 linhas) | Mãos visuais (`sync`, `orient`, `pose`) | Mãos são visuais; não aplicam força. |
| `gameplay/action_composer.gd` (123 linhas) / `action_library.gd` (12 linhas) | Bases (`BASES[0..8]`) e ações cíclicas (`flex`/`squat`/`sway`/`arms`/`head`) | `BASES[7]` ("Deitada") sobrevive à depreciação; `flex` alimenta `_auto_insertion` e `_character_acting()`. |

### 15.2 Rig e Active Body

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `rig/active/active_body.gd` (445 linhas) | Corpos, juntas, `drive()`, `apply_grip`, `make_segment`, `make_joint`, `fit_skin_contact`, `present()` | Única autoridade motora; dono do joelho de chão 0,22, do `support_scale` 0,82, do momento de tronco 0,85 e do `apply_grip`. |
| `rig/active/lab.gd` (661 linhas) | Laboratório/cena de jogo: `_physics_process`, `tick_reference`, `postural_region`, `start_pose_transition`, `create_seat`, `pull_segment` | Ordem do quadro; `postural_region` liga a memória postural; `create_seat`/`set_seat_visible` são o banco. |
| `rig/active/pose_reference.gd` (116 linhas) | Referência dinâmica: `capture`, `apply`, `apply_roles`, `snapshot`, `blend_from` | Foto da transição e blend; `apply_roles` é o canal da memória postural. |
| `rig/active/postural_memory.gd` (246 linhas) | Memória postural + `floor_leg_reference` | Nunca resetada em `select_position` (H-P2E-2); pernas no chão decaem a 0 a 3/s (H-P0-4). |
| `rig/active/support_response.gd` (69 linhas) | Intenção a partir dos contatos: `offset`, `brace`, `traction`, passo (`steps`, `step_side`, cooldown 0,32 s) | Passo repetido é H-P2E-1 (deriva de rear); `offset`/`brace` alimentam `adjust_reference`. |
| `rig/active/muscle_profile.gd` (56 linhas) | Ganhos, `STATES`, `max_force`/`max_torque` padrão, `bounds()` | Padrão contra o qual os valores da BUBUROSTO são menores. |
| `rig/active/buburosto_muscles.tres` | `radius_factor`, `max_force`, `max_torque` da BUBUROSTO | Orçamento de torque menor (H-P0-5, não testada). |
| `rig/active/segment.gd` (41 linhas) | Segmento rígido; aviso "Velocidade excepcional" e corte do pico | Ruído presente nos logs das duas medições da 2.1.2; causa não investigada. |
| `rig/active/postural_hold.gd` (20 linhas) | Tom de cabeça/tronco sem desligar | Sustenta tronco/cabeça quando o chão some. |
| `rig/active/pose_library.gd` (56 linhas) | Poses customizadas | Fora do caminho das posições; não é memória de personalidade. |
| `rig/full_body_pose.gd` (175 linhas) | `apply` (FK + `solve_leg` com `support_weights`), `solve_leg` (IK de perna com alcance limitado) | Plant zero no chão (`gameplay.gd:487`); `solve_leg` só mistura com `support_weights > 0` (`:101`); alcance limitado (H-P1-4). |
| `rig/ground_balance.gd` (129 linhas) | `integrate`, casco de apoio, `height`/`velocity` | Altura virtual da raiz; não chamado no `tick()` de piso (H-P1-3). |
| `rig/balance_lab.gd` (195 linhas) | Cena de laboratório de equilíbrio | **Não é o caminho do jogo** — `gameplay.gd` estende `lab.gd`. |
| `rig/character_profile.gd` (156 linhas) | Limites, `contact_band = 0,045`, `balance_gain = 0,65`, `pose_response = 8`, `resolve`, `validate` | Limites herdados pelas duas personagens; `contact_band` é a banda de `reconcile_ground_reference`. |
| `rig/buburosto.tres` / `rig/rose_131.tres` | Perfil da personagem (ossos, massa, solas, colisores, câmera) | Proporções da BUBUROSTO (leg 0,846, massa 46 kg, só pelve com caixa). |

### 15.3 Tecido e contato

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `cloth/xpbd.gd` (603 linhas) | Solver XPBD do tecido; `solve_surface_contacts`, `solve_hold`, `project`, `limit_surface_travel` | **Não alterar sem pedido com defeito medido (AGENTS.md).** Contato varrido do tecido; opção (b) de contato o reutilizaria via API pública. |
| `cloth/body_envelope.gd` (287 linhas) | Envelope de pele; `contact`, `capsule_entry`, `ray_entry`, `garment_contact`, refit a 1/18 s | Primitivas de varredura reutilizáveis (opções (a)/(d)); defasagem até ~55 ms. |
| `cloth/controller.gd` (424 linhas) | Figurino, `collision_shapes()`, `step`, qualidade | `collision_shapes()` já agrega plano + envelope + formas dos corpos — a lista que a opção (a) consultaria. |
| `mechanics/moving_contact.gd` | Elipsoides fixos, `sweep(a, b, radius)` segmento-vs-elipsoide | **Órfão**: a primitiva que falta à peça; usado só por `mechanics/body_lab.gd`. |
| `dynamic/contact.gd` | Zonas fixas + `sample` | **Órfão**: usado só por `dynamic/lab.gd`. |
| `mechanics/soft_tissue.gd` | Envelopes `chest_press`/`hip_press`, centros fixos no bind | **Órfão**: só visual (blend shapes); usado só por `direct/direct_lab.gd` e `tissue_test.gd`. Não realimenta nenhum proxy. |

### 15.4 Testes e ferramentas

| Arquivo | Papel |
|---|---|
| `tests/postural_fidelity_test.gd` (91 linhas) | Suíte postural da Rosé; 6 poses + 30 transições. Quebra com a depreciação se não ajustada. |
| `tests/piece_initial_entry_test.gd` | Entrada da peça; 24 falhas no 5802. Afirma sobre `_zone`. |
| `tests/adult_present_test.gd`, `tests/adult_gameplay_test.gd`, `tests/adult_position_test.gd`, `tests/adult_underdesk_test.gd`, `tests/adult_oral_climax_test.gd`, `tests/presentation_position_test.gd` | Apresentação, gameplay, posições, autonomia oral, clímax oral, specs por posição. |
| `tests/stability_hotfix_test.gd` | **BUBUROSTO**: 20 ciclos livres + 6 posições; padrão de troca de personagem. |
| `tests/hip_contact_gameplay_test.gd` | **BUBUROSTO**: contato de quadril por vértice de malha. |
| `tests/stability_observation_test.gd`, `tests/vitality_test.gd` | Olhar solto; Vitality (stub, não a cena). |
| `tests/posture_capture.gd`, `tests/stability_capture.gd` | Capturas; `posture_capture` **trava em headless**. |
| `tests/adaptive_pose_control_test.gd` | Base 7; **continua válido após a depreciação**. |
| `tests/cloth_skin_sweep_test.gd`, `tests/cloth_contact_test.gd` | Telemetria de penetração do tecido; padrão a reaproveitar para a sonda da peça. |
| `phase-2-2/probe_buburosto.gd` + `probe-5802-buburosto.log` | Sonda própria da BUBUROSTO (fora do repositório); primeira medição direta das 6 poses na BUBUROSTO no 5802. |

---

## 16. Limites desta auditoria

1. **Nenhuma execução de Godot.** Todas as afirmações de comportamento vêm
   de leitura de código e de medições já registradas (relatório 2.1.2 e
   sonda da fase 2.2). Nenhum número novo foi medido. As hipóteses
   H-P0-1–H-P0-5, H-P1-1–H-P1-5, H-P2E-1–H-P2E-6, H-P2A-1–H-P2A-4,
   H-P3-1–H-P3-4 e H-P4-1–H-P4-5 do diagnóstico **continuam hipóteses** —
   nenhuma foi confirmada ou refutada por esta auditoria, exceto onde esta
   auditoria verificou o mecanismo exato por leitura (ex.: H-P3-1, H-P3-2,
   H-P4-2, H-P4-4, H-P2E-2 — mecanismo confirmado no código; o efeito
   comportamental continua sem série temporal).
2. **Uma única corrida por commit em todas as fases até aqui.** A variação
   entre execuções não foi medida para nenhuma suíte. Diferenças de 1–3
   falhas entre commits podem ser ruído.
3. **Nenhuma verificação contra o GitHub.** O estado remoto da branch, a
   release v1.4.10 e os hashes publicados não foram conferidos nesta
   auditoria (leitura local apenas).
4. **Relatórios de fase 0–2.1.1 consultados via CHECKPOINT e via 2.1.2**,
   não relidos integralmente. Os arquivos `GUIA_*`, `CHECKPOINT_1_3_*` e
   `DynamicInteraction/TUTORIAL_ANDROID.md` são histórico (AGENTS.md) e não
   foram revisados.
5. **Nenhuma medição no Galaxy S25.** Todo "comprovado" nesta auditoria
   significa "comprovado em headless Linux (Godot 4.7.2, `--fixed-fps 60`)",
   salvo a foto do prone. O aparelho pode divergir do headless em física
   a 120 Hz sob carga térmica, taxa de eventos de arraste, latência
   dedo→peça e desempenho com tecido + peça + autonomia.
6. **O diff 523→5802 não foi refeito aqui** — foi herdado do relatório
   2.1.2 (5 arquivos, 2 de código) e confirmado pontualmente nas linhas
   citadas (`gameplay.gd:541`, `active_body.gd:304-308`).

---

## 17. Resumo do estado real (para o relatório do pai)

- **Checkout**: `rose/piece-initial-entry-1.4.10` em `5802b16a`, árvore de
  código limpa (só `.godot/` + 8 `.uid` gerados pelo import). AGENTS.md do
  checkout idêntico ao do workspace.
- **O jogo existe de ponta a ponta**: 9 posições registradas, menu,
  câmera de estação, Active Body, peça com 3 estados, apresentação,
  autonomia oral, contato de quadril, tecido XPBD. Nada disso está
  "faltando" como sistema — os defeitos são de **mecanismo e de medida**.
- **As maiores lacunas**: (1) prone não deita — corpo enrolado nas
  transições (pelve 0,446–0,459 m, peito virado para baixo), sem apoio
  físico sob pelve/peito, pernas em FK sem alvo de pé, e o teste aceita
  o corpo dobrado; (2) contato peça–corpo **não existe** — a peça é um
  ponto contra âncoras, sem volume, varredura ou resolução, e o contato
  atual puxa o corpo até a peça (autoridade invertida, D2 em aberto);
  (3) **9 das 11 suítes rodam na Rosé**, não na BUBUROSTO — quase toda a
  evidência quantitativa é da personagem errada; (4) **nada foi validado
  no Galaxy S25** — `S25_RESULTADO_2_1_2.md` é um modelo vazio e a única
  evidência de aparelho é a foto do prone enrolado; (5) surface com
  tronco fora da faixa e indistinguível do prone, aguardando depreciação
  (mecanismo mapeado, D5 em aberto).
- **Conflitos encontrados**: 18 registrados (§14). Os mais graves: o
  comentário do pitch −8° mente sobre o tronco (C1); o CHECKPOINT não tem
  seção 2.1.2 (C2); TECHNICAL_DEBT e NEXT_STEPS contêm afirmações falsas
  por desatualização (C3–C7); guideline, nome da posição e teste apontam
  para alvos diferentes de prone (C9); números da mensagem do commit 5802
  sem origem rastreável (C10).
- **Decisões pendentes**: D1 (parcial — alvo visual decidido; apoio físico
  e valores-alvo em aberto), D2, D3, D4, D5. Sem elas, C3–C4, C6, C8–C10
  não podem começar.
- **Nada foi modificado no repositório.** Auditoria somente leitura;
  Godot não executado.
