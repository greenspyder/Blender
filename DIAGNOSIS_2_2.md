# ROSE 1.4.10 — Fase 2.2: Diagnóstico (BUBUROSTO Postural & Interaction Refinement)

Status: **diagnóstico apenas — nada foi implementado, alterado, commitado
ou empacotado.** Nenhuma branch foi criada. A Fase 3 não começou.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Baseline obrigatória | `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` |
| Branch sugerida (não criada) | `rose/buburosto-phase-2-2-refinement` |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Personagem prioritária | BUBUROSTO |
| Relatório anterior | [VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md](../VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md) |

## Adendo de status — 2026-12-04 (não reescreve o diagnóstico acima, que é registro datado)

- **Branch criada e empurrada:** `rose/buburosto-phase-2-2-refinement` a partir de `5802b16a`; HEAD `3f6f607` (16 commits: 8 da R1, 4 da R2, 4 de documentação), no remoto desde 2026-12-04.
- **D1–D5 todas decididas por Lucas em 2026-12-04:** D1 joelhos; D2 correção na peça; D3 (c)+(d); D4 oral; D5 botão desabilitado. Ver `DECISIONS_D1_D5.md`.
- **Status dos 12 commits do §12:** C1 concluído (R1, 8 commits, HEAD `e5d7cdd` — Surface depreciada, botão desabilitado); C2 concluído (R0 — sondas de prone, transição, rear, contato; yaw cervical +51,05°, ganho de arraste rear 1,755 mm/px, oral 0,921 mm/px); C3 concluído (R2, `67e7ad2` — causa raiz: giro `Rx(−90°)` da Rosé deitava a BUBUROSTO de costas; espelhado por rig; prone direto pelve 0,45–0,47 m); C4 concluído (R2, `5494378` — memória de perna semeada; IK de pé no chão tentada em 3 variantes e **revertida**, não serve para bruços); C5 concluído (R2, `e832a02` — suíte própria da BUBUROSTO, 0/0 nas 2 corridas, 8 falhas com o código antigo revertido); C6–C7 pendentes (R4); C8 pendente (R3, em andamento); C9 pendente (R4); C10 pendente (R5, por último — D2/D3 decididas); C11 pendente (R3, em andamento); C12 pendente (R7).
- **Limite da R3 orientado por Lucas:** não implementar na ROSE o que o Claude Code fará no sandbox — mecanismo de ajoelhar/levantar, contato com CCD e modelo de carga ficam fora da R3.
- **Sandbox S2 entregue** (merge `ca6021d`): modelo de carga, estratégia de quadril, faixas por perfil; ajoelhar 3/8 ordem-dependente — não portar ainda; o porte entra como refinamento quando o código chegar.
- **Regressão R2 verificada de forma independente:** 13 suítes × 2 corridas, 39 falhas/corrida, logs byte-idênticos; entrada da peça 24→21. Limitação honesta: joelhos pairam ~0,10 m sem carregar peso.

## 0. Resumo executivo

### 0.1 O que este diagnóstico conclui

1. **Prone (P0) é o problema mais grave, e pior do que o brief inicial
   descrevia.** A captura do Galaxy S25 (`~/workspace/user/files/
   1000140689_0_y7yn.jpg`) mostra a BUBUROSTO em prone enrolada/dobrada:
   tronco arqueado e quase em pé, cabeça à esquerda embaixo, joelhos
   recolhidos, pernas e pés no ar. Nem deitada ela chega a ficar. A sonda
   headless própria da BUBUROSTO (esta fase, §1) confirma a mecânica por
   trás da foto: nas transições `chest_close→prone` e `low_front→prone`
   a pelve estaciona em 0,446–0,459 m com o peito virado para baixo
   (`peito_up` −0,33/−0,35) — o corpo dobra em vez de deitar. A causa mais
   plausível é o assistente de joelho de chão (0,22, sem gate de tronco,
   `active_body.gd:304-308`) segurando a pelve perto de 0,35 m, combinado
   com a ausência de qualquer apoio físico sob pelve/peito e com pernas
   em FK puro, sem alvo de pé no chão.
2. **Stand lean (P1) direta está correta no headless da BUBUROSTO; o
   defeito é de transição.** Direta: tronco 0,977, `pelve_up` 0,985,
   pés no chão. `prone→stand_lean` também se recupera após assentar
   (tronco 0,942). O mecanismo mais plausível é o travamento de
   `floor_pose` durante a transição de saída do chão (`gameplay.gd:683`),
   com recuperação (estado 4) sequestrando a virada e altura virtual da
   raiz / `foot_goals` obsoletos.
3. **Rear (P2) tem dois problemas separados, e a instabilidade foi
   reproduzida em headless.** Após assentar, a pelve deriva ~5 cm em x e
   ~5 cm em z ao longo de 600 quadros (10 s) sem decair. Candidatos, em
   ordem: passo de apoio repetido do `support_response`, memória postural
   defasada (nunca resetada em `select_position`), laço
   referência↔mola, Recovery redisparando. O clipping é invisível por
   construção: nenhum teste mede interpenetração malha↔malha; o sensor
   da peça só vê corpos rígidos e `_zone` só vê ponto-âncora.
4. **Low front (P3) tem dois mecanismos concretos de "peça errada".**
   `_presenting()` é verdadeiro em toda posição com chave `pose` mesmo
   sem apresentação, zerando `oral_feed` e desligando grip, `_lean` e
   autonomia em low_front; e `present_kind` é pegajoso entre posições
   (`select_position` nunca o reseta), de modo que um peito apresentado
   antes persiste ao entrar em low_front.
5. **Oral (P4) tem a causa mais precisa do diagnóstico.** O arraste
   registra `manual_insert_target`/`manual_override`, mas depois do
   primeiro arraste `manual_override=true` mata a alimentação automática
   (`oral_feed`) e só volta se o jogador arrastar de volta até quase
   zero — o tip recua, a profundidade cai, a condição some com o gesto
   registrado. As 3 falhas orais novas do 5802 são cascata de uma única
   falha de toque na haste, plausivelmente causada pela geometria
   alterada pelo novo torque de joelho em `floor_pose` (o código adulto
   é idêntico entre 523 e 5802).
6. **Contato peça–corpo: existem três sistemas de "contato" que não se
   falam, e a peça não participa de nenhum como corpo físico.** XPBD
   (tecido vs. envelope de pele, com contato varrido), física de corpos
   rígidos (segmentos vs. chão), e peça analítica (um ponto `tip` medido
   contra âncoras). A autoridade está invertida: quando a peça "encosta",
   o código puxa o corpo até a peça (`apply_grip`), em vez de impedir
   a peça de entrar no corpo. Não há volume de seio, nádega, boca ou
   vagina em nenhum sistema. Há três implementações órfãs de superfície
   corporal (`mechanics/moving_contact.gd`, `dynamic/contact.gd`,
   `mechanics/soft_tissue.gd`) sem uso no caminho peça–corpo.
7. **Quase toda a evidência quantitativa existente é da Rosé, não da
   BUBUROSTO.** Os 11 testes de peça/posição rodam no personagem padrão
   (`rig/rose_131.tres`); só `hip_contact_gameplay_test` e
   `stability_hotfix_test` rodam na BUBUROSTO. As profundidades iniciais
   (rear 0,086 etc.), as 21→24 falhas e a postura 15→7 foram medidas na
   Rosé. A sonda desta fase é a primeira medição direta das 6 poses na
   BUBUROSTO no 5802 (§1).
8. **Surface: o mapa está completo e a depreciação é viável sem quebrar
   o jogo.** O único registro é o dicionário `POSITIONS` em
   `sex_positions.gd`; o único caminho jogável é o menu "Posição"; não
   há ciclo, atalho, transição automática ou default para surface. O
   ponto sensível é a base 7 ("Deitada"), independente da posição e que
   deve sobreviver; e a restauração de save é a porta dos fundos que
   precisa de guarda. O mecanismo proposto é flag `deprecated` + lista
   jogável filtrada + guardas em `select_position` e no save (§7).

### 0.2 Prioridade decidida pelo usuário

Primeiro corrigir a postura fundamental de Prone e estabelecer uma base
confiável de contato físico. Não considerar a substituição do clipping
concluída apenas com melhorias visuais ou ajustes de offsets. Sequência
decidida: validar 5802b16a no S25 → consolidar a Fase 2 (incluindo a
suíte postural própria da BUBUROSTO) → só então iniciar a Fase 3.

### 0.3 Método e limites deste diagnóstico

- Cinco frentes de investigação somente leitura (documentos, mapa da
  Surface, física postural, peça/rear/low_front/oral, arquitetura de
  contato), com citações arquivo:linha. Nenhum arquivo do repositório
  foi alterado.
- Uma sonda headless própria da BUBUROSTO, fora do repositório
  (`phase-2-2/probe_buburosto.gd`, log `probe-5802-buburosto.log`),
  rodada uma vez no 5802b16a. Uma única corrida: variação entre
  execuções não foi medida.
- A sonda existente `posture_capture.gd` travou em headless (morta por
  SIGTERM após ~28 min, `apoios.txt` vazio). Causa provável: `snap()`
  aguarda `RenderingServer.frame_post_draw`, que não dispara sem
  renderização. Registrado como achado de ferramenta (§10.4); a sonda
  desta fase contorna isso medindo só números, sem capturas.
- `S25_RESULTADO_2_1_2.md` está em branco. Os problemas P0–P4 do brief
  são relatos do usuário a confirmar, não fatos verificados em disco —
  exceto a foto do prone (§2), que é evidência direta do aparelho.
- Nenhum limite numérico novo foi inventado. Onde um critério futuro é
  necessário (faixas da BUBUROSTO, alvo do prone elevado, portais de
  cavidade), o diagnóstico diz que precisa ser medido, não o valor.

## 1. Reproduzido em headless nesta fase — BUBUROSTO direta no 5802b16a

Sonda `phase-2-2/probe_buburosto.gd`, Godot 4.7.2 headless,
`--fixed-fps 60`, checkout verificado `proj-5802`, exit 0, perna
`0,846 m`, personagem confirmada `buburosto`. Assentamento de 780
quadros por pose direta, 600 quadros antes de cada transição.

| Pose | base | tronco | pelve_y | pelve_up | peito_up | pés_y | apoios |
|---|---|---|---|---|---|---|---|
| chair direta | 1 | 0,995 | 0,684 | 0,978 | 0,977 | 0,083 / 0,133 | palmas+coxas: assento, pé esq: chão |
| surface direta | 7 | 0,044 | 0,105 | −0,234 | −0,107 | 0,187 / 0,188 | só palma esq: chão |
| prone direta | 8 | −0,004 | 0,177 | 0,227 | 0,226 | 0,123 / 0,087 | pelve: chão, pés: chão |
| chest_close direta | 3 | 0,977 | 0,897 | 0,747 | 0,856 | 0,114 / 0,023 | pés: chão |
| low_front direta | 2 | 0,970 | 0,616 | 0,917 | 0,988 | 0,023 / 0,051 | pés: chão |
| stand_lean direta | 0 | 0,977 | 0,853 | 0,985 | 0,982 | 0,023 / 0,023 | pés: chão |
| chest_close→prone | 8 | −0,159 | 0,459 | 0,311 | −0,327 | 0,114 / 0,114 | canela esq, pés: chão |
| low_front→prone | 8 | −0,102 | 0,446 | 0,152 | −0,353 | 0,125 / 0,114 | canelas, pés: chão |
| prone→stand_lean | 0 | 0,942 | 0,826 | 0,916 | 0,885 | 0,121 / 0,045 | pés: chão |
| rear (deriva, 600 q) | 3 | — | — | — | — | — | x amp 0,050; z amp 0,051 |

Leitura dos números:

- **Prone direta "passa" nos critérios da Rosé e mesmo assim não é
  prone.** Pelve y 0,177 está dentro da faixa do teste (0,04–0,22) e
  tronco −0,004 dentro de (−0,06–0,45). Mas `pelve_up` 0,227 e
  `peito_up` 0,226 mostram que os eixos locais de pelve e peito estão
  quase horizontais — o corpo não está deitado de bruços estendido, e
  sim dobrado/rolado. O escalar (peito−pelve)·UP não distingue tronco
  horizontal estendido de tronco dobrado. É por isso que o teste da
  Rosé não detecta o que a foto mostra.
- **Nas transições para prone, o corpo dobra.** Pelve em 0,446–0,459 m
  (2,5× a direta), tronco negativo (−0,10/−0,16, peito abaixo da
  pelve) e `peito_up` negativo (−0,33/−0,35, peito virado para baixo).
  É a assinatura do "enrolado" da foto: quadril alto, peito caído.
- **Surface direta na BUBUROSTO: tronco 0,044** (na Rosé, +0,09 no
  5802; faixa exige < −0,02), pés no ar a 0,187/0,188 m, único apoio
  uma palma. Pernas não acompanham; o corpo não está deitado de
  costas, está quase plano com as pernas suspensas.
- **Stand lean direta está correta** (tronco 0,977, pés no chão).
  `prone→stand_lean` também se recupera após assentar (tronco 0,942).
- **Rear deriva continuamente:** 5,0 cm em x e 5,1 cm em z em 600
  quadros após 600 quadros de assentamento, sem decaimento visível.
  Reprodução headless de P2-estabilidade (§4.1).

Números herdados da Fase 2.1.2 (Rosé, salvo indicação), para referência:
11 suítes, 5802 = 6 PASS / 5 FAIL, 34 falhas; postura 15→7; entrada
da peça 21→24; present 1→0; position 2→1; gameplay/oral 1=1;
stability_hotfix (BUBUROSTO) 0=0, pelve livre 0,02 m.

## 2. P0 — Prone: causa raiz e cadeia completa

### 2.1 Evidência do aparelho

Captura S25 `~/workspace/user/files/1000140689_0_y7yn.jpg`, prone da
BUBUROSTO no candidato 5802b16a (vista da interface de reprodução do
aparelho, botões Soltar / Apresentar / Adulto visíveis). O que se vê:
corpo enrolado/dobrado, tronco arqueado e quase em pé na parte
superior, cabeça à esquerda embaixo, joelhos recolhidos, pernas e pés
no ar. Nem deitada ela chega a ficar. A foto é a evidência mais forte
desta fase: o problema não é "prone baixo em vez de elevado" — é
"prone não acontece".

### 2.2 A cadeia completa hoje

`select_position("prone")` (`gameplay/gameplay.gd:163`) → `select_base(8)`
(`:462`, transição alongada para 2,6 s, `:478-485`) → `tick()` de piso
(`gameplay.gd:487`, `base >= 6`, não passa pelo `tick()` de
`balance_lab.gd`) constrói o `request` do zero com plant zero (nenhum
peso de apoio nos pés, nenhuma IK de pé) → `solver.apply()` suaviza o
pedido (`rig/full_body_pose.gd:29-30`, `pose_response = 8`) e move as
pernas por FK → a orientação de deitado é aplicada **só ao osso da
pelve, depois do solver** (`gameplay.gd:535-544`: `lying = Rx(-90°)`,
prone `Rx(+20°)` sem meio-giro) → `fit_floor_reference()` fixa a altura
pelo volume mais baixo do tronco (`gameplay.gd:549-577`, só `head`,
`pelvis`, `lumbar`, `chest`) com `clearance` senoidal durante a
transição (amplitude prone `0,42·leg`) que volta a zero ao fim.

No motor (`rig/active/active_body.gd:195-248`, `drive()`): a mola
persegue os `targets` da referência; em `floor_pose` a assistência de
balanço do pé some (`:237`), a componente da mola que empurra o corpo
para dentro do chão é removida dos segmentos apoiados (`:242-244`), o
clamp da orientação-alvo da pelve some (`:248-250`), o reforço genérico
de perna (0,16) e o ramo `fold_knees` (0,50) somem (`:286-301`); o único
reforço de perna no chão é o ganho **0,22** no eixo da dobradiça quando
`|flex_error| > 0,20` (`:304-308`, sem gate de tronco no 5802; no 523
era 0,36 com gate de tronco deitado). O momento de chão de peito/lombar
é par interno da cadeia do tronco (`:315-333`, reação igual e oposta no
pai) — dobra as juntas, não gira o tronco em relação ao solo. A escala
da mola nunca cai abaixo de 0,82 no chão (`:338`), mesmo sem apoio.

### 2.3 Por que não deita — hipóteses ordenadas

| # | Hipótese | Evidência / arquivo:função | Como confirmar |
|---|---|---|---|
| H-P0-1 | O joelho de chão (0,22, sem gate) segura a pelve alta nas transições para prone. O comentário do próprio código diz que o reforço "segura a pelve perto de 0,35 m"; medido 0,446–0,459 m nas transições, 0,177 m na direta. | `active_body.gd:304-308`; sonda §1 | Série por quadro em `chest_close→prone` vs `low_front→prone`: `flex_error` do joelho, torque aplicado de `shin_l/r` vs teto, ângulo do joelho, pelve y. Saturação com sinal de preservação do ângulo enquanto a pelve estaciona ≈0,35–0,48 m confirma. |
| H-P0-2 | Não existe nenhum apoio sob pelve/peito. `place_pose_support()` só cria/mostra assento para `chair` (`gameplay.gd:203-210`); o único outro corpo estático é o piso. Sem reação do solo sob a pelve, não há como sustentar tronco horizontal elevado nem girar o tronco contra o chão. | `gameplay.gd:203-210`; `TECHNICAL_DEBT.md` ("De bruços não eleva o quadril") | Decisão de produto + desenho de apoio, não medição: registrar que sem corpo de apoio o alvo "elevado" é inalcançável por referência. |
| H-P0-3 | O tronco físico não segue a referência de deitado porque o contato decide. O pitch/orientação existe só na pelve da referência; a pelve física é uma caixa (`rig/buburosto.tres:31`, `(0,28; 0,16; 0,205)·leg`) deitada no piso; rodá-la exige levantar uma aresta contra gravidade + contato com torque limitado (pelve 113 N·m na BUBUROSTO vs 150 padrão). Enquanto apoiada, a mola tem a componente normal removida (`active_body.gd:242-244`). | `gameplay.gd:535-544`; `active_body.gd:242-244,315-333`; `rig/active/buburosto_muscles.tres:7` | Tronco da referência vs tronco físico por quadro na prone direta + torque aplicado vs teto + segmentos `grounded` e normais de apoio. |
| H-P0-4 | Pernas em FK puro, sem alvo de pé, e memória de perna que solta. Plant zero no chão (`gameplay.gd:487-548`); `solve_leg` só mistura com `support_weights > 0` (`rig/full_body_pose.gd:101`). `postural_memory.floor_leg_reference()` decai o peso a 0 a 3/s quando a perna está elevada sem apoio distal e aplica `accommodating_legs = 0,22` (`postural_memory.gd:173-246`). Peito/lombar/coxa/canela contam como "contato, não apoio efetivo" (`:61-68`). | `rig/full_body_pose.gd:101`; `postural_memory.gd:61-68,173-246` | Em prone assentado: `floor_legs[].weight`, `accommodating_legs`, `grounded` de pés/canelas, ângulos físicos vs referência de quadril/joelho/tornozelo. |
| H-P0-5 | Orçamento de torque da BUBUROSTO menor que o da Rosé (peito 79, pelve 113 vs 100/150 padrão). | `rig/active/buburosto_muscles.tres:7` vs `muscle_profile.gd:9-10` | Razão torque aplicado/teto por grupo nas poses de chão, BUBUROSTO vs Rosé. Só testável após a suíte própria. |

### 2.4 O que o teste atual não prova

`postural_fidelity_test.gd` aceita prone com y 0,04–0,22 e tronco
−0,06–0,45, medindo só altura da pelve e o escalar (peito−pelve)·UP.
A sonda desta fase mostra que esses dois números passam (y 0,177,
tronco −0,004) num corpo dobrado. O teste não mede: orientação real do
tronco (direção peito→pelve vs chão), `pelve_up`/`peito_up`, posição de
joelhos e pés, apoios ativos, nem estabilidade após soltar os
controles. **Não aceitar postura apenas parcialmente inclinada como
Prone concluída.** Os testes futuros precisam comprovar orientação
horizontal real do tronco e configuração corporal final — sem inventar
os limites aqui; as faixas da BUBUROSTO precisam ser medidas nela
(§9). O GUIDELINE.md pede "De bruços com quadril alto" como cena de
referência, mas o teste codifica bruços baixo: teste e guideline
apontam para alvos diferentes, sem decisão registrada. A decisão de
produto (prone baixo vs elevado, e qual apoio físico sustenta o
elevado) continua em aberto e é pré-requisito do P0 — não dá para
implementar o P0 sem ela.

## 3. P1 — Stand Lean: defeito de transição, não de pose

- **Direta correta (medido nesta fase, BUBUROSTO):** tronco 0,977,
  `pelve_up` 0,985, pés y 0,023/0,023 no chão, base 0. A pose final em
  si não está quebrada no headless.
- **`prone→stand_lean` se recupera após assentar** (tronco 0,942,
  pelve y 0,826, pés no chão). Não reproduzido a partir desta origem.
- **Não testado nesta fase:** `surface→stand_lean`,
  `chest_close→stand_lean`, `low_front→stand_lean`, e o comportamento
  *durante* a transição (antes de assentar). O relato do S25 ("postura
  completamente incorreta após uma transição") não identifica a origem;
  fica pendente de aparelho e de sonda por origem.

Caminho da transição: `select_position()` → `select_base()` →
`lab.gd:537 start_pose_transition()` (foto via `pose_reference.gd
snapshot()`) → por subpasso `lab.gd:623 tick_reference()` →
`gameplay.gd:680 tick_reference()` → `tick()` ou `balance_lab.gd:78
tick()` → `blend_from()` (`pose_reference.gd:106`, slerp + lerp a
partir da foto) → `lab.gd:374-390` (`postural_region`, `core.drive`,
`core.present`).

Hipóteses ordenadas:

| # | Hipótese | Arquivo:função | Como confirmar |
|---|---|---|---|
| H-P1-1 | `floor_pose` travado durante a transição de saída do chão. `gameplay.gd:683`: `(core.floor_pose and not transition_from.is_empty())` mantém o modo chão por toda a transição (1,15 s) enquanto a referência já é de pé inclinada; o `drive()` roda sem clamp de pelve, sem assistência de pé, com joelho 0,22 e `support_scale ≥ 0,82`, e os pés físicos ainda estão estendidos atrás do corpo. | `gameplay.gd:683,478-485`; `active_body.gd:197-343` | Por quadro em `prone/surface/oral→stand_lean`: `core.floor_pose`, `transition_elapsed/duration`, `core.state`, pelve y, tronco, `active_support`, `support_scale`. |
| H-P1-2 | Recovery (estado 4) sequestra a saída do chão. `gameplay.gd:471-472` força estado 4 ao pedir base 0 com pelve < 0,58·leg; `observe_recovery()` (`:384-460`) dispara com `down_time > 0,18 s` e reinicia a transição (1,25 s) com força multiplicada por `smoothstep(recovery_phase)`, enquanto `adjust_reference()` soma flexão de recuperação por cima da inclinação. A isenção para `stand_lean` (`:416-440`) só vale com `pose_gap < 0,28` — um corpo vindo do chão não passa nisso. | `gameplay.gd:384-460,471-472`; `active_body.gd:195-225` | `core.state`, `recovery_phase`, `down_time`, `recovering`, contagem de `start_pose_transition()` por quadro na transição chão→`stand_lean`. |
| H-P1-3 | Altura virtual da raiz e `foot_goals` obsoletos. No chão, `gameplay.gd:547` limpa `balance.contacts` a cada tick e não chama `balance.integrate()`; ao voltar para base < 6, `balance.height` é o valor de antes da entrada no chão. `reconcile_ground_reference()` (`:361-380`) só corrige se a profundidade exceder `contact_band·leg` (0,045·leg). | `gameplay.gd:547,361-380`; `rig/ground_balance.gd:70-124` | Nos primeiros 60 quadros após sair do chão: `balance.height`, `balance.contacts`, `foot_goals` vs solas físicas, `reference_floor_corrections`. |
| H-P1-4 | Pés sem alvo durante a virada e casco de apoio encolhido. `solve_leg` tem alcance limitado (`full_body_pose.gd:101-148`); com um só pé plantado, o casco do `support_response` encolhe e o COM previsto sai da base, gerando `offset`/`brace` que inclinam ainda mais a referência (`gameplay.gd:582-592`). | `rig/full_body_pose.gd:101-148`; `rig/active/support_response.gd:15-47` | `contacts[].limited`, casco de apoio, COM previsto vs base, `offset`/`brace` durante a transição. |
| H-P1-5 | Grip da peça puxa a pelve durante a estação inclinada (`adult_interaction.gd:1562,1598-1604`, `apply_grip`/`_grip_host`). Força externa real sobre a pelve enquanto o contato estiver fora da faixa. | `gameplay/adult_interaction.gd:1552-1565,1598-1604` | Comparar a transição com e sem peça acoplada / sem contato. |

Referência da inclinação em si: `adjust_reference()` soma lombar
+16°, peito +18°, cabeça −6° só para `stand_lean` sem recuperação
(`gameplay.gd:618-621`). TECHNICAL_DEBT.md registra "stand_lean ≈
chest_close" (tronco medido 0,96–0,98 nas duas) com causa não
comprovada (torque vs apoio plantar, nunca instrumentado).

## 4. P2 — Rear: estabilidade e alinhamento são dois problemas

### 4.1 Estabilidade — reproduzida em headless

Rear usa `base=3` e segue o caminho de pé (`gameplay.gd:487-497`),
não o de piso. Após assentar, a pelve deriva 5,0 cm (x) e 5,1 cm (z)
em 600 quadros (sonda §1). Critério de distinção: amplitude que decai
após a transição = assentamento legítimo; amplitude constante =
limit-cycle; amplitude que cresce ou Recovery redisparando =
instabilidade. Medido: constante, sem decaimento — limit-cycle ou
deriva sustentada, não assentamento.

| # | Hipótese | Arquivo:função | Como confirmar |
|---|---|---|---|
| H-P2E-1 | Passo de apoio repetido. `support_response.advance()` (`support_response.gd:15-69`) dispara passo quando o erro do COM previsto excede `leg·0,085` com um pé plantado e sem cooldown; em rear `hold_stance=true` e `allow_fall=false` (`gameplay.gd:684`, `active_body.gd:197`) — o alarme de queda está suprimido, mas o passo continua armado. | `support_response.gd:53-69`; `active_body.gd:197` | `steps`, `step_side`, erro previsto, `active_support`, COM por quadro; zera ao desligar o passo? |
| H-P2E-2 | Memória postural defasada. `postural_memory.blend()` mistura `travel/lumbar/chest` para a memória com `s = 0,85·confidence` (`postural_memory.gd:156-165`; `lab.gd:187-208`), e `foot_goals` são puxados para âncoras memorizadas (lerp 0,25). **Não há nenhum `reset()` da memória em `select_position`/`select_base`** — memória de uma pose anterior continua puxando o corpo em rear. | `postural_memory.gd:44-57,156-165`; `lab.gd:187-208,220-260` | `confidence`, `last_status`, `memory_travel` vs `preview.travel` após entrar em rear; zera com `confidence=0`? |
| H-P2E-3 | Laço referência↔mola. `adjust_reference()` soma `support_response.offset` a `preview` todo quadro (`gameplay.gd:580-596`) e soma o extra de rear (lombar +6°, peito +8°, `travel += (0,−.012,.015)·leg`, `:606-611`); a referência depende do corpo medido e a mola persegue a referência (`active_body.gd:195-248`). | `gameplay.gd:580-611`; `active_body.gd:195-248` | Correlação/amplitude de `offset` vs `rms` vs pelve; decaimento após fim da transição. |
| H-P2E-4 | Recovery redisparando por `pose_gap` oscilando em torno de 0,28 (`gameplay.gd:384-460`). | `gameplay.gd:384-460` | `recovering`, `down_time`, `pose_gap`, `ref_up` por quadro; contar entradas em estado 4. |
| H-P2E-5 | Força lateral senoidal permanente da pose vaginal (`_position_pose`, `pelvis.apply_central_force(right·sin(jiggle_phase)·massa·g·0,010·spread)`) + grip de rear com peso reduzido a 12% (`adult_interaction.gd:1552-1563`, comentário: peso cheio soltava um pé em ~10 s). | `adult_interaction.gd:1926-1962,1552-1563` | Amplitude da pelve em x com `contact=="vaginal"` vs sem contato; zera sem o grip? |
| H-P2E-6 | Ação do compositor habilitada (`flex/squat/sway`) — só se ligada; por omissão estão desligadas. | `action_composer.gd:49-104` | `composer.actions[].enabled/weight` durante o relato. |

Excluídos como motores em rear: respiração (`observation.gd:85-86`,
`rest` retorna com posição ativa), vitalidade
(`buburosto_vitality.gd:12-24`, `resting()` falso com posição ativa),
`reconcile_ground_reference()` (só reancora com divergência de apoio).

### 4.2 Alinhamento da peça e clipping em rear

Cadeia de ancoragem: `select_position("rear")` → `adult.set_zone("vaginal")`
(`gameplay.gd:181`) → `select_base(3)` → `want()` (`sex_positions.gd:85-148`):
alvo `anchor("vaginal")`, atrás = `rear_horizontal()` (média dos
glúteos − vaginal, y=0). A âncora é um **ponto rígido no osso da pelve**,
não um ponto na malha nem no volume do quadril
(`adult_interaction.gd:1075-1081`, `_anchor_local("vaginal")·core.leg`).
`_place_attached()` (`:795-823`): `approach = (−pelvis.basis.y)·0,45 +
horiz_toward·0,55` na BUBUROSTO — **55% da direção de entrada vem da
horizontal câmera→alvo, não da anatomia**; `standoff = push = 0,090`
(`:860-863`); `advance` até `_max_insert() = 0,090+0,068 = 0,158`
(`:865-870`); o eixo da peça é o mesmo `approach`.

| # | Hipótese | Arquivo:função | Como confirmar |
|---|---|---|---|
| H-P2A-1 | `advance` já > 0 no nascimento: `_auto_insertion` empurra o tip para dentro sozinho (`want_auto = standoff+0,055 = 0,145` em rear) quando `pose_ready`, sem `manual_override`, sem grip e com `auto_idle ≥ 0,45 s` (`:1497-1515`; `auto_idle` cresce em `_autonomy`, `:1706-1745`). Profundidades iniciais medidas (Rosé): rear 0,086, chair 0,082, stand_lean 0,083 — o teste espera < 0,005. | `adult_interaction.gd:1497-1515` | `auto_insert/auto_idle/pose_ready/manual_override` nos primeiros 24 quadros de rear/chair/stand_lean. |
| H-P2A-2 | `approach` desalinhado de `inward`. Com o tronco inclinado de rear, o `−Y` pélvico gira junto e o eixo resultante pode cruzar o volume glúteo em vez do vão. O `spread` de rear só abre as nádegas via morph e escala de osso — não move colisor nenhum. | `adult_interaction.gd:795-823,1322-1343` | Ângulo `approach×inward`, `lateral`, distância tip→`anchor("glute_l/r")` por quadro; comparar rear vs oral. |
| H-P2A-3 | Sinal do arraste invertido em estações vaginais: arrastar "para dentro" tira o tip (MANUAL IN depth −0,065; MANUAL OUT depth +0,091, `real=true` — igual em 523 e 5802). | `adult_interaction.gd:1207-1226,1179-1196` | `_depth_axis`, `forward_px`, `manual_insert_target`, `depth` por passo de arraste, rear vs oral. |
| H-P2A-4 | Clipping é invisível por construção (ver §8). Sensor só vê corpos rígidos; `_zone` só vê âncora; haste nunca é testada. | `adult_interaction.gd:575-590,1300-1316` | Não há métrica headless; só proxy geométrico (H-P2A-2) + confirmação visual no S25. |

Offsets que **não** devem ser copiados da Rosé: `hip_contact.gd:18-22`
(elipsoide medido na malha da Rosé, reutilizado para a BUBUROSTO sem
re-medição, com comentário admitindo "Não é um número novo");
`sex_positions.gd:12-29` (`push/reach/height/floor/zoom` únicos por
posição, iguais para as duas personagens); `BUBUROSTO_ANCHORS` vs
`ANCHORS` (`adult_interaction.gd:112-130`: vaginal Rosé `(0, 0,012,
−0,075)` → BUBUROSTO `(0, 0,111, 0)`; seios com `z` trocando de sinal;
glúteos `(±0,112, 0,145, 0,173)`); `oral` idêntico nas duas
(`(0,−0,045,−0,085)`, copiado sem re-medição — atenuado porque
`oral_local` é sobrescrito pela medição do morph da boca em
`_bind_mouth`, `:347-365`); `sk.global_basis.z` como "atrás" está
errado para a BUBUROSTO (na Rosé coincide com o posterior; na
BUBUROSTO aponta para o peito — `gameplay.gd:226-233`,
`adult_interaction.gd:1035-1046`).

## 5. P3 — Low Front: peça errada selecionada/apresentada

Associação: `low_front = {primary:"oral", base:2, ... pose:"low"}`
(`sex_positions.gd:24`). Alvo anatômico = boca (`anchor("oral")`);
câmera na frente. Só existem dois tipos apresentáveis, `oral` e
`chest` (`present(kind)`, `adult_interaction.gd:957-981`; qualquer
`kind` fora vira `"oral"`; não existe apresentação vaginal).
`_present_pose()` (`:1988-1991`) devolve o `pose` da posição corrente
(`"low"` em low_front); `_presentation_hands` (`:2098-2114`) põe as
duas mãos na boca em `"low"`.

| # | Hipótese | Arquivo:função | Como confirmar |
|---|---|---|---|
| H-P3-1 | `_presenting()` confunde "posição de apresentação" com "peça apresentada". `_presenting() = _present_pose() != ""` (`:837-838`) — verdadeiro em **toda** posição com chave `pose` (chair, low_front, prone, stand_lean, chest_close, surface), mesmo com a peça presa à câmera (`state==ATTACHED`, `present_kind==""`). Efeitos em low_front sem ninguém ter apresentado nada: `_oral_feeding` zera `oral_feed` e retorna (`:1471-1474`) — **a inserção oral automática é impossível em low_front por construção**; grip de atração desligado (`:1552`); `_grip_host` retorna (`:1599`); `_lean` zera (`:1613`); `_autonomy` corta `auto_hold` (`:1735-1738`); `_reactions` esconde o contato (`:1821`); `_position_pose` zera `spread` (`:1926`); `_position_look` retorna (`:1963`). | `adult_interaction.gd:837-838` e efeitos listados | `present_kind/state` vs `_presenting()` em low_front ATTACHED; `oral_feed` e `contact` com a peça presa à câmera. |
| H-P3-2 | `present_kind` pegajoso entre posições. `select_position` (`gameplay.gd:163-201`) e `clear_pose_residual` (`adult_interaction.gd:2000-2010`) **nunca tocam `present_kind` nem `state`**. Peito apresentado antes persiste ao trocar para low_front: `_follow_present` (`:1065-1068`) continua perseguindo `_present_point("chest")`, `_contact_kinds` (`:1585-1594`) passa a devolver só `["breast_l","breast_r"]` — o contato oral fica impossível — e `_grip_kind` (`:1673-1680`) devolve `present_kind` sem olhar a zona. | `adult_interaction.gd:1585-1594,1673-1680`; `gameplay.gd:163-201` | `present_kind/state` em `chest_close → low_front` e `low_front → prone`; `_contact_kinds()[0]` em low_front. |
| H-P3-3 | Caixa oral estreita demais para low_front. `_real_contact("oral")` exige `depth ≥ 0,010` **e** `_oral_box_ok(zone, 1,0)` (`:1517-1525,1455-1460`): `up ±0,0288 m`, `|side| ≤ 0,0321 m` (leg 0,846). O `lateral` inicial em low_front já é 0,022 — perto do teto; qualquer crescimento lateral durante o arraste reprova a caixa mesmo com profundidade suficiente. Headless: arraste manual em low_front já falhava em 523 (depth −0,015, `real=false`, sat 0,00) e continua em 5802 (depth 0,045, `real=false`, sat 0,00). | `adult_interaction.gd:1455-1460,1517-1525` | `up/side/depth` por quadro durante o arraste em low_front vs oral. |
| H-P3-4 | Alvo errado por definição de produto: `low_front.primary=="oral"` — se o esperado no S25 era vaginal, a associação está errada na tabela, não no código. | `sex_positions.gd:12-29` | Confirmar com o usuário qual zona low_front deve favorecer; `presentation_position_test.gd:10` espera `oral`. |

Persistência do alvo: a zona persiste via `zone_mode` até a próxima
`select_position`/`set_zone`; o alvo físico (`anchor(kind)`) é
recalculado todo quadro a partir do osso e segue o corpo — mas
`manual_insert/auto_insert/oral_feed` são zerados por
`clear_pose_residual` e por `set_zone` quando o modo muda. Assimetria:
após `low_front → prone`, `zone_mode` vira `"vaginal"` e os inserts
zeram, enquanto `present_kind`/`state` continuam os anteriores.

## 6. P4 — Oral: fluxo do estado lógico e ponto exato da quebra

Ordem de execução por quadro: `lab.gd:374-392` (`_physics_process`:
`tick_reference` → `postural_region` → `core.drive` →
`pull_segment` → `core.present()`), depois `gameplay.gd:869-884`
(`positions.step`, `adult.step`, `hip_contact.step`, `cloth.step`).

Fluxo: toque — `gameplay.gd:1037-1060` (`start_gesture`) →
`adult.begin_penis_touch(id, pixel)` antes de qualquer outro gesto;
`_penis_hit` (`:1123-1128`) exige `pivot.visible`, tip e base não ambos
atrás da câmera, e distância do pixel ao segmento tip–base **< 34 px**.
A boca **não** é um `part` tocável (`begin_touch`, `:1139-1147`, só
seios e glúteos); o toque na boca só entra via `_penis_hit`. Arraste —
`drag_penis` (`:1179-1205`): `forward_px` alimenta
`manual_insert_target += forward_px·gain`, `gain =
_max_insert()/view_h`; **`manual_override=true` (`:1189`)**; o resto
lateral vai para `aim_target` (±30°). Condição — `_attached_contact`
(`:1535-1564`): overlap do sensor → `_zone_ok` → fallback em
`_contact_kinds()` → trava olhos/nariz → `depth`; `_real_contact`
(`:1517-1532`): oral exige `depth ≥ 0,010` e `_oral_box_ok(zone, 1,0)`
— **caixa mais estreita que a do contato (1,0 vs 1,15/1,35)**. `step`
(`:1420-1430`): só `stimulate` se `contact != ""` e `_real_contact` e
(`not _presenting()` ou `stroking`); senão decai (`DECAY=7`).
Alimentação — `_oral_feeding` (`:1470-1495`): `oral_feed → 0,095` só
se `zone_mode=="oral" e contact=="oral" e ATTACHED e not grip_active e
auto_ready`, onde `auto_ready = pose_ready e not manual_override e
(acting ou auto_idle ≥ 0,45 s)` (`:1484`). Indicadores — `_reactions`
(`:1812-1889`): boca por `oral_inside` — `se oral_inside > 0,010: mouth
≥ 0,62 + 0,26·(oral_inside/0,055)` (`:1834-1835`).

| # | Hipótese | Arquivo:função | Como confirmar |
|---|---|---|---|
| H-P4-1 | Toque em oral falha no 5802 por `pivot.visible`/atrás-da-câmera/`touch_id` — geometria alterada pelo novo torque de joelho em `floor_pose` (único diff que toca oral, já que `adult_interaction.gd` é idêntico entre 523 e 5802). Como o pixel é o meio do segmento tip–base por construção, a porta de 34 px não pode falhar por geometria. As 3 falhas orais de 5802 são cascata desta única falha de toque (`drag_attached` retorna sem arrastar). | `adult_interaction.gd:1123-1128,1393`; `active_body.gd:304-308` | No ponto da falha, em 523 e 5802: `pivot.visible`, `(-lens.basis.z).y`, `is_position_behind(tip/pivot)`, `touch_id`, olho/look, px de tip/base. |
| H-P4-2 | **`manual_override` permanente após o arraste mata `oral_feed`.** Depois do primeiro arraste, `manual_override=true`; `_oral_feeding:1484` exige `not manual_override` para `auto_ready`, e o reset (`:1480-1481`) só acontece se `acting e manual_insert_target ≤ 0,005` — o jogador precisa **arrastar de volta até quase zero** para a autonomia voltar. Enquanto isso `oral_feed → 0`, o tip recua, `depth` cai abaixo de 0,010, `contact` some e a satisfação decai — com o gesto "reconhecido" e o `manual_insert_target` ainda alto. É o retrato do P4 no S25. A atualização que falta é reavaliar `manual_override`/`oral_feed` a partir da profundidade medida (`zone.depth`), em vez de só por `manual_insert_target ≤ 0,005`. | `adult_interaction.gd:1189,1470-1495` | `manual_override`, `oral_feed`, `oral_advance()`, `zone.depth`, `contact`, `satisfaction` por quadro após soltar o arraste em oral. |
| H-P4-3 | Contato e satisfação usam caixas diferentes (contato 1,15/1,35; `_real_contact` 1,0) — tip "dentro" para o contato mas "fora" para a satisfação. | `adult_interaction.gd:1462-1466,1517-1532,1420-1430` | `contact`, `_real_contact(contact)`, `up/side/depth` por quadro durante contato oral sustentado. |
| H-P4-4 | Boca lê `oral_inside`, escrito só com `zone_mode=="oral"`. Se a zona estiver errada, `oral_inside` fica 0 e a boca não abre mesmo com `depth > 0,010`. Explica o FAIL persistente de `adult_oral_climax_test` ("a boca abre com a profundidade", falha em **523 e 5802**): o teste usa `present("oral")` sem posição, logo `zone_mode==""`, `oral_inside` nunca é escrito — falha de harness, não necessariamente do aparelho. | `adult_interaction.gd:1477-1478,1812-1835` | `zone_mode`, `oral_inside`, `oral_gape`, morph `Mouth_Open01` durante contato oral. |
| H-P4-5 | Sem grip durante o arraste (`touch_id!=-99` desliga a atração) a cabeça não acompanha o tip; o tip escapa da caixa. | `adult_interaction.gd:1552-1563,1611-1660` | Posição da cabeça vs tip durante o arraste (com e sem toque ativo). |

Entre 523 e 5802, **todo o código adulto é idêntico** (comparação de
leitura de `adult_interaction.gd`, `sex_positions.gd`,
`hip_contact.gd`, `input_contract.gd`, `contact_persist.gd`,
`interaction_mode_manager.gd`, `observation.gd`,
`character_manager.gd`, `buburosto_vitality.gd`, `lab.gd`,
`pose_reference.gd`, `postural_memory.gd`, `postural_hold.gd`,
`muscle_profile.gd`, `support_response.gd`, `character_profile.gd`,
`buburosto.tres`) — exceto `gameplay.gd` (pitch −12°→−8°, remoção de
`floor_extend`) e `active_body.gd` (joelho de chão 0,36 com gate →
0,22 sem gate). Logo, a regressão oral 523→5802 **não pode** vir do
código adulto; só pode vir da geometria do corpo/câmera (via esses
dois diffs) ou de estado de execução.

## 7. Surface — mapa completo e depreciação

### 7.1 Onde é registrada e selecionada

- **Único registro canônico — não há enum.** `gameplay/sex_positions.gd:12-30`
  (`const POSITIONS`, dicionário por string):
  `"surface":{"name":"Sobre superfície","primary":"chest","base":7,"zoom":.95,"reach":.46,"height":.20,"floor":.08,"push":.075,"face":"front","pose":"surface"}`
  (`:28`). `ORDER` (`:30`): `["free","oral","rear","chair","low_front","prone","stand_lean","chest_close","surface"]`
  — surface é a última, índice 8. Estado inicial `id:="free"` (`:36`).
  `list()` (`:47`) retorna `ORDER` sem filtro. `select(next)` (`:57-58`):
  único guarda de existência; **não há guarda de "jogável/depreciada"
  em lugar nenhum** (grep por "deprecat": 0 ocorrências).
- **Único caminho jogável: o menu "Posição" da aba Ações.**
  `gameplay/ui/actions_view.gd:28-36` (`build()`: um `Button` toggle
  por chave de `list()`); `:64-68` (`select_position(key)` →
  `game.select_position(key)`); `:131-137` (`refresh()`: alinhamento
  por índice entre botões e `list()`). Não existe ciclo
  próxima/anterior, atalho de teclado/toque para posições (só `KEY_P`
  → `adult.toggle_attach()`, `gameplay.gd:1014-1018`), nem default que
  leve a surface. `player_controller.gd` só faz locomoção.
- **Porta de entrada única no jogo:** `gameplay.gd:163-195`
  (`select_position`): `:164` guarda de existência; `:169`
  `positions.select(next)`; `:179-190` ramo posição (`set_zone`,
  `select_base`, `place_pose_support`); `:194-195`
  `save_preferences()` + `refresh_actions()`. Chamadores em produção:
  só `gameplay.gd:142` (save), `:283` (`recenter()` → `"free"`) e
  `actions_view.gd:65`.
- **Restauração de save (porta dos fundos):** `gameplay.gd:141-142`
  reativa surface sozinha se `user://gameplay_ui.cfg` tiver
  `camera.position="surface"`. `save_preferences()` (`:830-848`, `:847`)
  grava `positions.id` a cada `select_position` e no `_exit_tree`.
  `restore_preferences()` (`:815-829`) volta para `"free"`, nunca para
  surface. Outros saves não guardam posição (`customization_manager.gd:4`,
  `lab.gd:10`). Nenhum `.tscn`/`.tres` registra a posição surface.
- **Transições automáticas para surface: nenhuma em produção.**
  Nenhum código chama `select_position("surface")` fora de
  testes/ferramentas. `observe_recovery()` (`gameplay.gd:386-460`) e
  `select_state(4)` nunca chamam `select_position`. `postural_memory`
  é genérica, sem id de posição e sem fallback para surface.
- **Base 7 ("Deitada") é alcançável sem a posição surface — rota
  independente, e deve ser preservada.** Menu "Base do corpo"
  (`actions_view.gd:40-46`) → `select_base(7)` (`gameplay.gd:462-485`).
  Nesse caso os ramos específicos de surface (`gameplay.gd:482,521,564,569`)
  **não** disparam, porque testam `positions.id`, não `composer.base`.
  Surface é a única posição com `base==7`. Se a remoção apagar também
  `BASES[7]` (`action_library.gd:3`) ou o tratamento de `base in [7,8]`,
  quebra o menu de base, `adaptive_pose_control_test.gd:12` e
  `tools/adaptive_control_capture.gd:86`.

### 7.2 O que depende de surface existir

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

### 7.3 O que quebraria sem cuidado

- Apagar de `POSITIONS` sem tocar em `ORDER`: o botão continua
  existindo com nome fallback "Livre" e o clique retorna silencioso —
  menu mentiroso, sem erro. Pior tipo de quebra.
- Apagar de `ORDER` sem apagar de `POSITIONS`: some do menu, mas
  continua selecionável pelo save e por chamada direta — depreciação
  furada.
- Apagar dos dois: saves antigos com `"surface"` são tratados com
  segurança (`gameplay.gd:141-142` ignora e fica em `"free"`), desde que
  o guarda `POSITIONS.has` continue lá; o valor órfão fica no arquivo
  até a próxima `save_preferences()` sobrescrevê-lo.
- Não há enumeração por índice para quebrar (chaves são strings); o
  risco de índice é só o alinhamento botão↔lista
  (`actions_view.gd:131-137`) e o `size()==9` do teste.
- Aviso de homônimos: a maioria dos acertos de `surface` no projeto
  **não** é a posição — é malha (`surface_get_arrays`,
  `add_surface_from_arrays`), `direct/surface_picker.gd` e
  `cloth/dynamic_surface.gd`.

### 7.4 Mecanismo mínimo proposto (apontar, não implementar)

Princípio: **flag no registro + filtro na seleção; registro, base 7,
saves e código específico intactos.**

| # | Ponto exato | Proposta |
|---|---|---|
| 1 | `sex_positions.gd:28` | Acrescentar `"deprecated":true` à entrada `"surface"` (demais campos, `ORDER` e `POSITIONS` intactos). |
| 2 | `sex_positions.gd:47` | **Não mudar `list()`** (continua o registro completo). Acrescentar `list_playable()->Array`, `ORDER` filtrado por `not deprecated`. Alternativa mais invasiva (mudar `list()`, criar `list_all()`) obrigaria a tocar o teste de contagem. |
| 3 | `actions_view.gd:30` e `:132` | Trocar `list()` por `list_playable()` nos dois lugares (construção e `refresh()`), mantendo o alinhamento índice↔botão. Único ponto que tira surface do alcance do jogador. |
| 4 | `gameplay.gd:163-164` (`select_position`) e `sex_positions.gd:57-58` (`select()`) | Rejeitar se depreciada. Defesa em profundidade para chamadas diretas. |
| 5 | `gameplay.gd:141-142` (restauração de save) | Mesmo guarda — sem ele, um save antigo **ressuscita** a posição. Com o guarda, cai em `"free"`. |
| 6 | `gameplay.gd:847` (`save_preferences`) | Se `positions.id` estiver depreciado, gravar `"free"`. Opcional, fecha o ciclo. |
| 7 | Não tocar | `ORDER`, `BASES[7]`, ramos `gameplay.gd:482,521,564,569` e `adult_interaction.gd:2023,2117` (mortos, inofensivos, úteis se a depreciação for revertida), `pose_library`/`pose_reference`/`postural_memory`, `icons.gd:25`, `player_controller`, `character_manager`. |
| 8 | Testes (acompanhamento obrigatório) | Remover `"surface"` de `postural_fidelity_test.gd:7` (5 poses), do spec de `presentation_position_test.gd:12`, de `stability_hotfix_test.gd:83` e de `posture_capture.gd:61`. Sem isso, esses 4 arquivos falham mesmo com o jogo correto. `adaptive_pose_control_test.gd` **não** muda. |

Decisão em aberto: manter `list()` como registro completo (testes de
contagem intactos) ou torná-lo a lista jogável (custo: `size()==9` → 8
e renomear o conceito nos testes). Em qualquer variante, os pontos
4–5 são indispensáveis — filtrar só a UI deixa o save como porta dos
fundos. Exibir como "indisponível/depreciada" onde houver necessidade
de manter sua identificação: o botão pode ser omitido (proposta acima)
ou renderizado desabilitado — decidir na implementação; omitir é o
mínimo e o mais seguro.

Consequência documental da depreciação (não coberta em nenhum arquivo):
o roteiro S25 (`S25_ROTEIRO_2_1_2.md` item 1: "Surface direta") e o
rascunho da suíte BUBUROSTO (que mantém o critério de tronco negativo
da surface e o check surface≠prone) pressupõem a surface existindo —
precisam ser atualizados em conjunto, e o assistente 0,22 do 5802
**não** é exclusivo da surface (vive no ramo `floor_pose` e também
sustenta o prone), de modo que "remover a surface" não remove o
assistente nem resolve o tronco dela.

## 8. Contato físico peça–corpo

### 8.1 O que existe hoje

**Três sistemas de "contato" que não se falam:**

1. **XPBD** (`cloth/xpbd.gd`) — tecido vs. envelope de pele. Tem contato
   varrido, projeção e atrito. A peça nunca entra na lista de colisores.
   `step(h, colliders)` (`:158`); iterações padrão 4 (`:44`); qualidade
   redefine para acessório `[3,4,6]` e vestido `[2,3,4]`
   (`cloth/controller.gd:235`).
2. **Física de corpos rígidos Godot** (`rig/active/active_body.gd` +
   `segment.gd`) — segmentos do corpo vs. chão/entre si. A peça não é
   um `RigidBody3D`.
3. **Peça analítica** (`gameplay/adult_interaction.gd`) — um ponto
   (`tip`) medido contra âncoras. Não há superfície, volume, varredura
   nem resolução de penetração.

**Proxies corporais — duas famílias, mais elipsoides órfãos:**

- **Família A — envelope de pele (tecido).** `cloth/body_envelope.gd:14`
  (`build`): um volume por papel ósseo, cápsula elíptica (`radii`/`shaft`/
  `axis`) derivada dos extremos da pele em espaço local do osso, em 3
  faixas longitudinais. `update` (`:94`): transform a cada chamada, mas
  caixa/raios só reajustados a cada 1/18 s. Contato varrido (`:140`,
  via `capsule_entry` `:172`); contato por planos convexos (`:240`, 9 ou
  13 direções); `ray_entry` (`:196`) para o arraste do tecido.
- **Família B — colisores dos segmentos (física do corpo).**
  `active_body.gd:58` (`make_segment`): cápsula, esfera se pontual,
  caixa se `profile.collider_boxes` tem o papel, caixa de pé a partir da
  sola. Só a pelve da BUBUROSTO tem caixa (`rig/buburosto.tres:31`).
  `continuous_cd` só para pé, cabeça, mão, antebraço e canela
  (`:101`) — **a peça não tem equivalente**. E `gameplay.gd:94` chama
  `core.fit_skin_contact(cloth.envelope.volumes)`, que (`active_body.gd:415`)
  **substitui** a forma do colisor por um `ConvexPolygonShape3D` dos
  pontos rígidos do envelope (pés excluídos, mínimo 8 pontos) — o
  colisor físico real não é a cápsula nominal, é o casco convexo medido
  da pele, ajustado **uma só vez** na inicialização.

**O que NÃO existe como proxy:** volume de seio, de nádega, de
boca/cavidade oral ou de cavidade vaginal em nenhum dos dois sistemas.
O que existe para essas regiões são pontos-âncora, elipsoides de morph
e elipsoides de força — nenhum consultado por um resolvedor de
penetração. `mechanics/soft_tissue.gd` (envelopes `chest_press`/
`hip_press`, centros fixos no bind) é só visual (blend shapes) e não
realimenta nenhum proxy.

**Ordem de execução por quadro** (física a 120 Hz,
`muscle_profile.gd:18`; `lab.gd:101-102`): `gameplay.gd:869`
(`_physics_process`): `super(dt)` primeiro (`lab.gd:374`:
`tick_reference` → `core.drive` → `pull_segment` → `core.present`);
depois, no mesmo `_physics_process`, `positions.step`,
`stimulus.step`, `hip_contact.step`, `cloth.step`, `adult.step`
(`gameplay.gd:873-886`). O tecido roda depois do corpo apresentado e
vê o corpo do quadro corrente; **a peça roda por último**, posicionada
contra um corpo já apresentado, e não é integrada por ninguém.

### 8.2 Onde o clipping acontece e por quê

- **A peça não tem colisão — nem discreta, nem contínua.** É um
  `Node3D` cinemático: `pivot` (`adult_interaction.gd:422`), `tip` é
  um `Marker3D` (`:440`), haste/glans são malhas visuais (glande
  r = 0,037; ereção é só escala visual, `:449`). O único sensor é um
  `Area3D` de **detecção** (`:569`, duas esferas r = 0,042, `layer=2`,
  `monitoring=true`, `monitorable=false`); seu único uso é
  `_overlap_kind` (`:1302`) para **escolher uma string de tipo**. Não
  há resolução, empurrão, normal nem varredura. É o único
  `get_overlapping_bodies()` do jogo.
- **A peça é teletransportada por lerp, sem limite de deslocamento por
  tick.** Em estação, `_place_attached` (`:764`) **escreve
  `pivot.global_transform` diretamente** a cada `step`, inclusive
  "cravando" o tip (`:785,810-815`). Em apresentação, `_follow_present`
  (`:1065`, `PRESENT_EASE = 7`); solta, `_grip_goal` (`:1657`,
  `GRAB_EASE = 14`). O arraste só move alvos escalares (`drag_penis`,
  `:1175-1204`); `_max_insert` (`:865`) = standoff + 0,068; em prone o
  curso total é 0,153 m. Um gesto rápido pode somar muitos pixels entre
  dois ticks e o alvo saltar o curso inteiro de uma vez; `_zone`
  (`:1321`) só amostra a posição final — a penetração intermediária é
  invisível. Agravante: o `pivot` é reparenteado à **câmera** em
  `attach_to` (`:906-917`); qualquer movimento de câmera arrasta a peça
  junto.
- **O "contato" da peça é um ponto contra uma âncora — a haste nunca é
  testada.** `_zone` (`:1321`) mede apenas `tip.global_position` contra
  um ponto-âncora e devolve `depth`/`lateral`/`up`/`side`. As zonas são
  esferas/cilindros de aceitação (`ZONE_RADIUS = 0,075`, `ZONE_DEPTH =
  0,18`, `:47-48`), não superfícies corporais. A peça pode atravessar
  um seio ou uma nádega com o tip fora de qualquer zona e o sistema não
  vê nada.
- **O corpo se move depois que a peça foi posicionada — e na direção
  errada.** A peça é colocada por último no tick, mas no tick seguinte
  o corpo se move por três vias, nenhuma consultando a peça: `drive`
  persegue a referência; **o contato puxa o corpo até a peça**
  (`_attached_contact`, `:1532-1565`, `core.apply_grip(zone.role, …,
  tip.global_position, …)` — cabeça/pelve puxadas para o tip; em rear,
  peso ×0,12, `:1555-1557`); `_grip_host` (`:1598`), `_lean` (`:1612`),
  `_oral_track` (`:1641`), `_drag_part` (`:1683`, puxa `chest`/`thigh`
  e escala morphs) fazem o mesmo. Se o tip está penetrando, a "correção"
  move o corpo **para dentro** da peça. A autonomia continua com o
  usuário parado (`_oral_feeding` `:1470`, `_auto_insertion` `:1498`).
  Somado ao PD do `drive`, o acoplamento peça→corpo→referência é uma
  fonte estrutural de oscilação.
- **Contato correto pressupõe prone correto.** Em prone, a referência
  é só uma rotação da base da pelve; se o tronco físico está enrolado
  (§2), `_bone_frame("pelvis")` e `anchor("vaginal")` giram junto, o
  eixo "para dentro" (−pelvis.y) aponta errado e a aproximação em
  `_place_attached` (`inward·0,45 + horizontal·0,55`) mira uma
  cavidade que não está onde o modelo supõe.
- **Contexto medido (tecido):** o XPBD tem contato, mas com limites
  conhecidos — correção por passada limitada a `sample_margin · 0,052`
  (`xpbd.gd:386`); calça ainda penetra no arraste rápido (pico
  52,62 mm; maior passo 69,99 mm), blusa penetrada nos 32 quadros da
  queda (`TECHNICAL_DEBT.md:80`). As duas tentativas descartadas estão
  em `TECHNICAL_DEBT.md:85`: correção só de borda (piorou o P99 da
  blusa em 1,85×) e difusão por vizinhos (calça seguiu penetrada).
  "Projetar para fora" com limites por passada **não basta para
  movimentos rápidos** — lição direta para a peça.
- **Sistemas órfãos:** `mechanics/moving_contact.gd` (elipsoides fixos
  em espaço local, com `sweep(a, b, radius)` analítico segmento-vs-
  elipsoide, `:35` — exatamente a primitiva que falta à peça),
  `dynamic/contact.gd` (zonas fixas + `sample`, `:16`),
  `mechanics/soft_tissue.gd`. Busca por usos em `gameplay/`,
  `rig/active/` e `cloth/` não retornou chamadas no caminho peça–corpo.
  Três implementações de "superfície corporal" paralelas, sem dono e
  sem integração.

### 8.3 Opções de arquitetura (sem escolha final)

#### (a) Estender proxies/colisores existentes e resolver a peça contra eles

A peça passa a consultar o mesmo conjunto que o tecido já usa —
volumes do envelope (`collision_shapes`, `controller.gd:254`) e/ou
formas rígidas — com teste de segmento varrido (haste) e projeção para
fora ao longo da normal, com deslizamento tangencial.

- **Prós:** reutiliza geometria já medida da pele e por osso; o teste
  varrido já existe (`body_envelope.gd:140,196`); não cria solver novo;
  respeita a autoridade do Active Body (a correção é no transform
  cinemático da peça, não em forças no corpo); precedente de
  `fit_skin_contact` (`active_body.gd:415`).
- **Contras/riscos:** o envelope é uma cápsula por segmento — não
  representa seio, nádega, boca ou vagina; seria preciso modelar essas
  regiões (o trabalho duro, não o teste em si); caixa/raios do envelope
  com até ~55 ms de defasagem (refit a 1/18 s); cápsula "gorda" demais
  empurra a peça para fora do contato pretendido (falso positivo nas
  cavidades, que precisam de **portais de entrada**, não só volumes de
  exclusão); é preciso decidir o que fazer quando a peça já nasce
  penetrando (estação com tip cravado).
- **Pré-requisito:** volumes de cavidade/região para BUBUROSTO, com
  origem medida (mesmo padrão do comentário de `BUBUROSTO_ANCHORS`,
  `adult_interaction.gd:122-125`).

#### (b) Integrar a peça como partícula/corpo no solver XPBD

Tip/haste como partículas XPBD (ou um `hold` — `xpbd.gd:565`,
`solve_hold`, com `grab_force` limitado) dentro dos subpassos do
tecido, herdando contato varrido, atrito e `limit_surface_travel`.

- **Prós:** um só caminho de contato para tecido e peça; atrito e
  deslizamento já implementados; correção distribuída por iterações.
- **Contras/riscos:** a peça é rígida e cinemática (presa à câmera);
  como partícula, lutaria com o solver a cada tick — o `hold` é limitado
  por `grab_force·h²` e a correção por passada é limitada
  (`xpbd.gd:386`), insuficiente para arraste rápido (a dívida do tecido
  prova o limite); o XPBD não acopla rotação de corpo rígido (a haste é
  um segmento orientado, não uma nuvem de partículas); custo de mais
  partículas e broadphase no laço do tecido no Android; `AGENTS.md`
  proíbe alterar `cloth/xpbd.gd` sem pedido com defeito medido — a
  integração teria de usar a API pública existente
  (`step`/`colliders`/`hold`) ou obter essa aprovação.
- **Risco conceitual:** confundir haste rígida com malha deformável; o
  XPBD projeta pontos para fora de volumes, mas não sabe "deslizar uma
  haste ao longo de uma superfície" sem um modelo de contato
  segmento-vs-volume.

#### (c) Sistema compartilhado de contato, com parâmetros por personagem

Uma única consulta — "dado um segmento (ou ponto + raio), devolva
penetração, normal, ponto de superfície e região" — alimentada por dados
por personagem. O código (matemática de cápsula/plano, varredura,
broadphase, resposta de deslizamento, telemetria) é compartilhado; os
dados (volumes, âncoras, portais, margens, prioridades) são por
personagem.

- **O que pode ser compartilhado:** a matemática já existente e
  duplicada (`body_envelope.gd:140,196,240`; `xpbd.gd:577`, `project`;
  `moving_contact.gd:35`, `sweep`); o enquadramento por osso (volumes em
  espaço local do osso); a resposta (projetar + deslizar + atrito); a
  telemetria (contadores existentes: `xpbd.gd` `contacts`/`collision_us`,
  `controller.gd` `physics_us`).
- **O que precisa ser por personagem:** volumes (esqueletos diferentes:
  `root_x`/`spine_03_x` na BUBUROSTO, `rig/buburosto.tres: bones`;
  proporções — leg 0,846); raios/margens (precedente: `radius_factor`
  próprio em `buburosto_muscles.tres:5`); âncoras (precedente:
  `BUBUROSTO_ANCHORS` vs `ANCHORS`); definição de cavidades e portais.
- **Prós:** elimina a triplicação (§8.2, sistemas órfãos); Rosé legada
  não é tocada ao calibrar BUBUROSTO; testável por personagem.
- **Contras/riscos:** exige um passo de autoria de dados por personagem
  antes de qualquer ganho; risco de generalizar cedo demais (provar
  primeiro na BUBUROSTO, depois extrair o compartilhado); precisa
  versionar junto com o perfil (`.tres`).
- **Decisão em aberto:** se o sistema compartilhado vive como consulta
  analítica pura (opção a, generalizada) ou como serviço usado também
  pelo XPBD (opção b, generalizada). Não dá para decidir sem as
  medições do §8.5.

#### (d) Colisão contínua / subpassos para movimentos rápidos

Limitar o deslocamento da peça por subpasso a uma fração do menor raio
relevante (esfera do sensor: 0,042 m; glande: 0,037 m) e testar o
segmento entre a posição anterior e a nova — reutilizando
`capsule_entry`/`ray_entry` (`body_envelope.gd:172,196`) ou
`moving_contact.sweep` (`:35`) — rodando a atualização da peça no ritmo
da física (120 Hz), não no ritmo dos eventos de entrada.

- **Prós:** menor mudança; ataca diretamente o tunelamento; mensurável
  imediatamente.
- **Contras/riscos:** não corrige proxies errados (varredura contra o
  volume errado continua errada); não resolve o estado "já penetrando"
  (é preciso uma regra de despenetração para o repouso/estação); a 120 Hz
  um arraste rápido ainda pode mover mais que o raio por tick — é preciso
  medir o ganho px→m real primeiro; custo por subpasso no Android
  precisa de orçamento.
- **Observação:** o tecido já faz subpassos (`controller.gd:279`,
  `ceili(dt·120)`) e mesmo assim tem resíduo medido — CCD sozinho não é
  prova de contato resolvido.

#### O que NÃO fazer

- **Segundo solver redundante sem justificativa:** já existem Godot
  Physics (corpo) + XPBD (tecido) + analítico (peça). Um terceiro
  resolvedor duplicaria broadphase/proxies e criaria uma segunda fonte
  de verdade para "superfície". Só se justifica com medição mostrando
  que nenhum dos três pode hospedar a consulta.
- **Forças arbitrárias:** o padrão atual já puxa o corpo até o tip via
  `apply_grip`. Estender isso mantém a inversão de autoridade e troca
  penetração por oscilação. Força só com modelo (massa, direção, limite)
  e medição.
- **Deslocamentos fixos para mascarar penetração:** já existem presets
  posicionais (`REST_OFFSET`, `DEPTH_REST = 0,59`, `gap`/`push` por
  posição). Adicionar mais offsets esconde o defeito e quebra a
  continuidade do contato — exatamente o que a decisão do usuário vetou.
- **Teletransporte como correção:** `detach()` já solta a peça para
  `DROPPED_HEIGHT = 0,78` (`:44`, `:919-942`). Usar reposicionamento
  brusco para "sair" de penetração troca clipping por salto visual;
  qualquer recolocação precisa ser limitada, contínua e medida.

#### Decisão prévia necessária (anterior a qualquer opção)

A inversão de autoridade (§8.2): hoje o contato puxa o corpo até a
peça. Antes de escolher entre (a)–(d), decidir com o usuário se a
correção age na peça, no corpo, ou em ambos, e em que ordem — porque
cada opção pressupõe uma resposta diferente, e a inversão atual
contamina qualquer medição de contato.

### 8.4 Requisitos do usuário × o que existe

| Requisito | Status | Evidência |
|---|---|---|
| Detectar contato com a superfície corporal relevante | Falta (peça); tem (tecido) | Peça: só tip-vs-âncora (`_zone`, `:1321`) + overlap booleano (`:1302`). Tecido: `solve_surface_contacts` (`xpbd.gd:383`) |
| Impedir penetração física perceptível | Falta (peça); parcial (tecido, com resíduo medido) | Nenhuma projeção/resolução para a peça; tecido: pico 52,62 mm |
| Respeitar geometria/proporções da BUBUROSTO | Parcial | Tem: `BUBUROSTO_ANCHORS`, `radius_factor` próprio, envelope medido da malha. Falta: sem volumes de seio/nádega/boca/vagina; `hip_contact` usa elipsoide da Rosé; `soft_tissue` com centros fixos no bind |
| Acompanhar deformação e movimento do corpo | Parcial | Tem: envelope segue ossos por tick; `_zone` lê `_bone_frame` ao vivo. Falta: morphs não realimentam proxies; `fit_skin_contact` é one-shot no `_ready`; refit do envelope só a 1/18 s |
| Responder continuamente à movimentação do usuário | Tem (sem limite) | `drag_penis` → alvo → lerp por tick; mas sem clamp de velocidade/varredura |
| Evitar teletransporte, vibração, oscilação e separação artificial | Falta garantia | `_place_attached` escreve transform direto; `apply_grip` + PD do `drive` podem oscilar; sem medição de jitter do tip |
| Preservar estabilidade da peça quando o usuário para | Parcial | Peça para (lerp converge); mas autonomia e `apply_grip` continuam agindo |
| Permitir contato e deslizamento coerentes | Falta (peça); tem (tecido) | Peça: sem normal de superfície nem atrito — `_zone` devolve `inward`/`lateral`/`up`/`side`, mas ninguém projeta a peça sobre eles. Tecido: atrito 0,5 (`material_profile.gd`) |
| Desempenho no Galaxy S25 | Desconhecido | Nenhuma medição no aparelho; tick P99 Linux 27,17→29,46 ms é do tecido no runner, não orçamento de S25 |
| Autoridade motora do Active Body | Tensão arquitetural | `AGENTS.md` (Active Body é a única autoridade motora), mas o contato da peça puxa o corpo até o tip — decidir com o usuário |

### 8.5 O que medir em headless para o contato (sonda nova, padrão dos testes existentes)

Os testes atuais já imprimem telemetria em JSON
(`cloth_skin_sweep_test.gd`: `max_mm`, `max_step_mm`;
`piece_initial_entry_test.gd`: `depth`, `lat`, `real`, `sat`). Limite:
`piece_initial_entry_test` afirma sobre `_zone` — o próprio modelo
cuja correção está em questão — e nenhum teste mede a haste, volumes
não-alvo, nem deslocamento por tick. `cloth_contact_test.gd` (28 linhas)
testa projeção em 3 partículas contra plano/esfera/cápsula/caixa, sem
envelope e sem peça.

1. **Tunelamento por arraste rápido:** `tip.global_position` antes e
   depois de cada `adult.step` sob arraste scriptado (rápido, troca de
   direção, pressão); deslocamento máximo por tick (mm), nº de ticks
   com deslocamento > 0,042 m (raio do sensor) e > 0,037 m (raio da
   glande); comparar com o ganho px→m real (`_max_insert()/view_h`).
2. **Penetração da peça (não só do tip):** amostrar N pontos ao longo da
   haste (do `tip` à base do `pivot`) e testar cada um contra os volumes
   do envelope via `BodyEnvelope.contact`/`ray_entry` como **sonda**
   (não como correção); profundidade máxima (mm), nº de quadros com
   qualquer ponto dentro de volume não-alvo, tempo contínuo em
   penetração, por região e por posição.
3. **Corpo movendo-se após a peça:** deslocamento de
   `pelvis`/`head`/`chest` atribuível a `apply_grip` durante contato
   (força/torque por tick, `active_body.gd:349`), e variação de
   `zone.depth`/`lateral` causada só pelo corpo (peça parada, autonomia
   ligada vs. desligada).
4. **Estabilidade com usuário parado:** com entrada zerada, jitter do
   tip (desvio-padrão por segundo), deriva de
   `manual_insert`/`auto_insert`/`oral_feed`, e satisfação acumulada sem
   entrada.
5. **Defasagem do envelope:** idade da caixa do envelope vs.
   deslocamento do osso desde o último refit (1/18 s); correlação com
   penetração residual do tecido.
6. **Custo:** `adult.step` e `cloth.step` µs/tick (contadores existentes:
   `controller.gd` `physics_us`/`envelope_us`, `xpbd.gd`
   `collision_us`), nº de partículas e colisores por tick.
7. **Cobertura de proxies:** para cada âncora BUBUROSTO, distância do
   ponto-âncora à superfície do envelope mais próximo e ao colisor
   físico mais próximo — quantifica o quanto "zona" e "corpo físico"
   divergem por região.

## 9. BUBUROSTO vs Rosé — a lacuna de evidência

- **Os testes de peça/posição rodam na Rosé por omissão.** Perfil padrão
  da cena: `rig/rose_131.tres` (`rig/full_body_lab.tscn:4`). Nenhum dos
  testes de peça/posição chama `select_character`:
  `piece_initial_entry_test.gd`, `adult_position_test.gd`,
  `adult_present_test.gd`, `adult_gameplay_test.gd`,
  `adult_oral_climax_test.gd`. Só `hip_contact_gameplay_test.gd:59`
  (`g.profile=load("res://rig/buburosto.tres")`) e
  `stability_hotfix_test.gd:66-71` (troca explícita para `"buburosto"`)
  rodam na BUBUROSTO. Consequência: profundidades iniciais, 21→24
  falhas, 3 orais novas, postura 15→7 — tudo medido **na Rosé**.
- **A suíte postural nunca chama `select_character`** e o rascunho
  `BUBUROSTO_POSTURAL_SUITE_DESIGN.md` já descreve a lacuna: reaproveitar
  6 poses, visita direta + 30 transições, assentamento (`settle`, até
  840/900 quadros, calma de 36 quadros com variação < 0,002), assinatura
  (y, tronco, apoio, pés, mãos, base), repetição `dy < 0,12` e
  `dtrunk < 0,28`; **não copiar as faixas** (surface exige tronco
  −0,5…−0,02 e prone y 0,04–0,22 com tronco −0,06…0,45 — faixas da
  Rosé). Padrão de troca já existe em `stability_hotfix_test.gd`. Nome
  sugerido: `buburosto_postural_fidelity_test.gd`, SceneTree, sem
  `--quit-after`. Critérios de aceite da suíte: roda na BUBUROSTO e
  falha explicitamente se não for ela; concorda com o aparelho, não só
  com o headless; repetição (duas corridas no mesmo commit); não toca
  `cloth/xpbd.gd`, `make_segment`, nem chama os grips proibidos.
- **Particularidades da BUBUROSTO que afetam tudo:** perna 0,846 m;
  massa 46,0 kg (padrão 56 kg); peito 0,18 (0,20), cabeça 0,102 (0,08),
  coxa 0,12 (0,112) (`rig/buburosto.tres:25-26`); `max_torque`
  (113, 79, 18, 34, 22, 9, 105, 81, 57) menores que os padrões
  (`buburosto_muscles.tres:7` vs `muscle_profile.gd:9-10`); só a pelve
  tem caixa de colisor; solas próprias (`sole_offsets`,
  `sole_half_width` 0,055 vs 0,075, `camera_height` 0,82 vs 1,04);
  limites articulares **não** sobrescritos (pelve 28/32/20, lombar
  26/24/18, peito 29/32/22, quadril 86/32/42, joelho 4/116, tornozelo
  35/20/18 — `character_profile.gd:64-70`); `joint_axes_degrees` vazio
  nos dois recursos; ossos de torção/estiramento
  (`thigh_twist_l`, `leg_stretch_l`, `root_x`, `spine_02_x`,
  `spine_03_x`) vs nomes simples da Rosé; eixo lateral é o osso X na
  Rosé e o osso Z na BUBUROSTO, com yaw de 90° na dobradiça do joelho.
- **Parâmetros da Rosé usados na BUBUROSTO sem re-medição:**
  `hip_contact.gd:18-22` (elipsoide da Rosé), `sex_positions.gd`
  (`push/reach/height/floor/zoom` iguais para as duas personagens),
  `character_profile.gd:64-69,87,92` (limites, `contact_band=0,045`,
  `balance_gain=0,65`), `oral` idêntico em `ANCHORS` vs
  `BUBUROSTO_ANCHORS`.

## 10. Divergências documentais e débitos

### 10.1 Diff 523cac0 → 5802b16a (confirmado)

Um único commit, 5 arquivos, 19 inserções, 23 deleções. Código (2):
`gameplay.gd` — pitch de costas −12°→−8° (`:541`; comentário prevê
tronco "perto de −0,22", medido +0,09) e remoção de
`core.floor_extend = positions.active() and positions.id == "surface"`
(`:686` no 523). `active_body.gd` — remoção de `var floor_extend`
(`:41` no 523) e ramo do eixo livre de `floor_extend`+gate+0,36 para
`floor_pose` sem gate + 0,22 (`:304-308` no 5802). Documentação (3):
`CHECKPOINT.md`, `NEXT_STEPS_3.md`,
`VALIDATION_1_4_10_PHASE_2_1_1.md` — só correções do relatório 2.1.1
(`piece` 20→3 corrigido para 20→24, entre outras). **Não mudou:**
amortecimento de tronco 0,85 (já estava no 523, introduzido por ele),
`fold_knees` 0,50, parcela 0,16, `support_scale` 6,5/4,5, piso 0,82,
yaw 90°, janela negada, grips proibidos, `cloth/xpbd.gd`,
`make_segment`. O commit intermediário `523cac0` ("Refine ROSE 1.4.10
Phase 2.1.1 postural transitions") é a causa mecânica da divergência
2.1.1 vs 2.1.2: introduziu `floor_extend`+gate 0,36 só para surface,
tronco 0,34→0,85, nova condição de esconder o banco, e o ramo do eixo
livre deixou de exigir `not floor_pose`. A mensagem do commit 5802 diz
12 falhas de postura para o assistente 0,36 (medido 15 no 523) e 6 para
a corrida 0,22/−8°/0,85 (medido 7 no 5802) — perto, composição
diferente.

### 10.2 Documentos vs código (estado atual, ponta 5802)

- Comentário `gameplay.gd:537` ("−8° deixa o tronco de costas perto de
  −0,22") contradiz a medição (+0,09).
- `CHECKPOINT.md` **não tem seção 2.1.2** (grep por `5802`/`2.1.2`:
  zero ocorrências) — o arquivo de estado oficial termina na 2.1.1,
  embora o ZIP candidato do 5802 já exista. Um leitor do CHECKPOINT
  sozinho não sabe que a 2.1.2 foi medida.
- `TECHNICAL_DEBT.md`, seção "Desalinhamento de esqueleto e âncoras":
  afirma que os testes "ainda não foram executados após estas
  alterações" — falso: as 11 suítes rodaram nas Fases 0–2.1.2. Seção
  "Sobre superfície é o chão" descreve folga de 0,58 comprimentos de
  perna e segunda folga de 0,32 / 6,4 s — a Fase 2 registra 0,28 e
  0,18 / 2,2 s com tronco > 0,20. Seções congeladas no estado pré-Fase 0.
- `NEXT_STEPS.md §1`: baseline citado (`piece` 4, `present` 5,
  `gameplay` 1, `position` 1) não corresponde a nenhuma medição registrada.
- `next_steps_2.md §6.3` diz que `observation.rest()` "ainda lê
  `game.sk`" — a Fase 1 migrou `rest()` para `core.skin`.
- `NEXT_STEPS_3.md §3` item 1 ("os 11 testes não foram executados após
  `29853c4`") — desatualizado pelas Fases 0–2.1.2. Item 3 registra a
  própria contradição (Fase 1 fechou a pergunta da câmera traseira, "o
  texto da pergunta permanece").
- `ARCHITECTURE.md` descreve o estado 5802 (0,22 / 0,85 / banco / yaw)
  como se fosse o estado corrente — correto na ponta 5802, não no 523.
- `CHECKPOINT.md` "O que não foi aprovado" ainda lista "falha conhecida
  de `adult_position_test` na câmera traseira" — a Fase 1 alinhou teste
  e câmera a `rear_horizontal()` e a asserção passa desde então; o que
  resta é o quadro visual ruim e a falha "base presa no quadril".
- `GUIDELINE.md` vs teste: pede "De bruços com quadril alto" como cena
  de referência, mas o teste codifica prone baixo — sem decisão registrada.
- **Zero ocorrências** de "deprecia" em todos os `.md` do workspace: a
  decisão de depreciar a Surface não está registrada em nenhum documento.
- Números sem origem rastreável: o "12 falhas" da mensagem do commit
  5802 não corresponde a nenhuma medição (523 = 15; 877 = 6); o "3" de
  entrada da peça no relatório 2.1.1 original veio de "uma corrida
  intermediária, com outro ganho no chão" cujos parâmetros não estão
  registrados.

### 10.3 Débitos técnicos que a Fase 2.2 precisa enfrentar

1. Prone sem quadril elevado — decisão de produto em aberto; teste aceita
   bruços baixo (agora agravado pela foto do S25: nem deitado fica).
2. Surface = chão, sem mesa — tronco direto fora da faixa nos dois
   commits; indistinguível do prone (diferença de tronco 0,01, precisa
   > 0,2). Será depreciada (§7); a dívida de "mesa" sai de escopo com a
   depreciação, mas o código de piso continua.
3. Stand_lean ≈ chest_close — causa nunca instrumentada (torque vs apoio
   plantar); tronco 0,96–0,98 nas duas.
4. Câmera traseira — referencial decidido (`rear_horizontal()`), quadro
   de `rear` continua ruim, `adult_position_test` com 1 falha ("base
   presa no quadril").
5. Grips mortos (`_lift_pelvis`, `_open_thighs`, `_lean_along`,
   `_lean_chest`) sem chamador — risco de regressão futura.
6. Aviso "Velocidade excepcional" (`segment.gd:21`) em transições —
   presente nos logs das duas medições da 2.1.2; causa não investigada.
7. Contato residual do vestuário — calça pico 52,62 mm, passo até
   69,99 mm; blusa 32/32 na queda. NEXT_STEPS_3.md §2 o coloca fora do
   caminho crítico ("pós-aceite ou escopo separado").
8. Rótulos velhos — `project.godot` versão 1.4.0 / janela 1.2.6;
   `TUTORIAL_ANDROID.md` obsoleto.
9. `vitality_test` com `!is_inside_tree` (`buburosto_vitality.gd`) — 2
   ERRORs nos logs da 2.1.2, exit 0 mesmo assim.
10. Postura/câmera sem prova no aparelho — nenhuma das 6 poses aprovada
    no S25; `S25_RESULTADO_2_1_2.md` em branco.
11. Entrada da peça — 24 falhas no 5802, com 3 orais novas; rear/chair/
    stand_lean nascem fora (0,086/0,082/0,083); "boca abre com a
    profundidade" persiste em todas as fases; seio esquerdo classificado
    como `breast_r` desde a Fase 1.

### 10.4 Achados de ferramenta desta fase

- `posture_capture.gd` trava em headless (SIGTERM após ~28 min,
  `apoios.txt` vazio). Causa provável: `snap()` aguarda
  `RenderingServer.frame_post_draw`, que não dispara sem renderização
  (`shot()` tem guarda headless; `snap()` não). A sonda desta fase
  (`probe_buburosto.gd`) contorna medindo só números.
- `S25_RESULTADO_2_1_2.md` em branco: nenhuma sessão no S25 foi
  registrada até aqui, apesar do ZIP candidato existir.

### 10.5 O que os NEXT_STEPS / AGENTS.md mandam NÃO fazer

Não chamar `_lift_pelvis`, `_lean_along`, `_lean_chest`, `_open_thighs`;
não alterar `cloth/xpbd.gd`, colisores de `make_segment`, nem estrutura
de corpos/juntas, sem pedido com defeito medido; não substituir o pose
importado de `EyeBone_*_A01` por identidade; não apagar o botão Adulto;
não regravar tag nem ZIP de `v1.4.9`–`v1.4.10`; não anexar ZIP novo a
release antiga; não repetir correção só de borda nem difusão por
vizinhos do contato têxtil sem medição nova; não afrouxar asserção para
ficar verde (em especial a câmera traseira); não trocar a câmera para
esconder flutuação ou roupa atravessada; não reescrever o solver do
Active Body; não devolver `observation.rest()` a `sk`; não inverter a
âncora do seio para "corrigir" o `breast_r`; não declarar aprovação no
Android sem execução no Galaxy S25; uma branch nova por edição, uma
responsabilidade por branch; ordem rígida F0→F1→F2→F3→F4→F8; **não
iniciar a Fase 3**; não implementar efeitos visuais (wetness, suor, olho
ativo) nem calibrar ritmo de clímax antes de fechar validação do
baseline, estabilidade do ragdoll e ancoragem/contato; pacote só via
`package_integration.py`, de commit limpo; um processo Godot por vez;
sem `--quit-after 1` em testes SceneTree.

## 11. O que ficou pendente de aparelho (Galaxy S25)

- Prone: a foto já mostra o corpo enrolado — mas falta confirmar se o
  comportamento é o mesmo após as correções, e medir quadril/tronco no
  aparelho contra a sonda headless (a foto é qualitativa; não há
  medição de altura/ângulo no aparelho).
- Surface: tronco no aparelho é de costas ou continua quase plano?
  (Será depreciada — a pergunta perde urgência, mas o tronco deitada
  continua relevante para a base 7, que sobrevive.)
- Stand lean: qual origem de transição produz a postura incorreta no
  aparelho? Direta está correta no headless; `prone→stand_lean` também.
- Rear: a deriva de 5 cm medida no headless aparece no aparelho? O
  clipping nas nádegas é visível em quais quadros/ângulos?
- Low front: a "peça errada" é erro lógico (H-P3-1/H-P3-2) ou visual
  (HUD/ícone/roupa)?
- Oral: as 3 falhas orais novas do 5802 aparecem no aparelho? O toque
  na haste falha com o dedo real? A boca abre com a profundidade?
- Contato: clipping visual malha-vs-malha (nenhum proxy mede), ajuste
  visual boca/glande, latência dedo→peça, taxa de eventos de arraste no
  Android, desempenho/thermal com tecido + peça + autonomia.
- Comportamento dependente de taxa/tempo real: física a 120 Hz sob
  carga térmica, `fixed-fps` vs quadros reais.

## 12. Plano de implementação (fase seguinte, em commits pequenos)

Ordem sugerida — primeiro prone e base de contato, conforme a
prioridade decidida. Cada commit: uma responsabilidade, mensagem no
imperativo em inglês, autor via prefixo `GIT_AUTHOR_NAME=ROSE` (AGENTS.md),
sem squash/reescrita dos anteriores. Branch isolada
`rose/buburosto-phase-2-2-refinement` a partir de `5802b16a` (não
criada neste diagnóstico).

### Pré-requisitos de decisão (antes de qualquer commit de código)

| # | Decisão | Dono | Bloqueia |
|---|---|---|---|
| D1 | Prone: alvo baixo ou elevado? Se elevado, qual apoio físico sob pelve/peito (corpo estático novo, cunha, travesseiro) e qual altura/tronco-alvo? | Usuário | P0 (C2–C4) |
| D2 | Contato: a correção age na peça, no corpo, ou em ambos, e em que ordem? (inversão de autoridade, §8.3) | Usuário | C8–C10 |
| D3 | Contato: opção (a), (b), (c) ou (d) — ou combinação? | Usuário, após este diagnóstico | C8–C10 |
| D4 | Low front deve favorecer zona oral ou vaginal? | Usuário | C6 (H-P3-4) |
| D5 | Surface: omitir o botão ou renderizá-lo desabilitado como "depreciada"? | Usuário | C1 |

### Commits

**C1 — Depreciar Surface (flag + filtro + guardas).**
Arquivos: `sex_positions.gd` (`"deprecated":true`, `list_playable()`),
`actions_view.gd:30,132`, `gameplay.gd:163-164,141-142,847`,
`sex_positions.gd:57-58`. Testes: remover surface de
`postural_fidelity_test.gd:7`, `presentation_position_test.gd:12`,
`stability_hotfix_test.gd:83`, `posture_capture.gd:61`. Docs: registrar
a decisão (hoje em zero arquivos) e atualizar o roteiro S25 (item 1) e
o rascunho da suíte. Risco: baixo — mecanismo mapeado (§7.4); o maior
risco é esquecer o guarda do save (porta dos fundos) ou apagar a base 7
por engano. Verificação: teste novo de depreciação — surface fora do
menu, rejeitada por `select_position`, rejeitada na restauração de save,
base 7 intacta, demais poses intactas.

**C2 — Instrumentação de diagnóstico (sondas de leitura, sem mudar comportamento).**
Arquivos: novos scripts de teste em `tests/` (padrão SceneTree),
sonda de prone (tronco da referência vs físico, torques vs teto,
`grounded`/normais, `flex_error` do joelho), sonda de transição
chão→`stand_lean` (`floor_pose`, `state`, `recovery_phase`), série
temporal de rear (COM, `steps`, `confidence`, `pose_gap`), sonda de
contato da peça (§8.5, itens 1–2 como leitura). Risco: baixo; nada de
jogo muda. Verificação: sondas rodam e reproduzem os números deste
diagnóstico (prone 0,446–0,459 m nas transições; deriva de rear ~5 cm).

**C3 — Prone: referência e cadeia de deitado (após D1).**
Arquivos prováveis: `gameplay.gd:487-577` (`tick()`, `fit_floor_reference()`),
`active_body.gd:304-308` (joelho de chão), `postural_memory.gd:173-246`
(pernas no chão). Conteúdo depende de D1: se elevado, inclui o corpo de
apoio físico (novo corpo estático na cena — decisão de arquitetura, não
só parâmetro). **Não** resolver só elevando a referência espacial; não
chamar os grips proibidos. Risco: alto — é o mecanismo central do P0 e
toca o motor de chão compartilhado com surface/oral; regressão
postural é o modo de falha esperado. Verificação: suíte da BUBUROSTO
(C5) com orientação real do tronco + foto/captura no S25.

**C4 — Prone: pernas e pés acompanhando.**
Arquivos prováveis: `gameplay.gd:505-515` (pedido de perna no chão),
`rig/full_body_pose.gd:101` (IK de perna), `postural_memory.gd`
(memória de perna). Risco: médio — IK de pé no chão muda o assentamento
de todas as poses de piso. Verificação: pés no chão (altura e apoio) em
prone direta e após transições, sem flutuação.

**C5 — Suíte postural própria da BUBUROSTO.**
Arquivo novo: `tests/buburosto_postural_fidelity_test.gd` (nome sugerido
no rascunho), seguindo `BUBUROSTO_POSTURAL_SUITE_DESIGN.md`: 6 poses
(5 após C1, sem surface), visita direta + transições, assentamento,
assinatura, repetição `dy < 0,12` / `dtrunk < 0,28`, troca de personagem
padrão de `stability_hotfix_test.gd`, falha explícita se não for
BUBUROSTO. **Faixas medidas na BUBUROSTO, não copiadas da Rosé** —
inclui medir o alvo de prone (D1) e a orientação do tronco (não só
altura da pelve). Testes de transição: `chest_close→prone`,
`low_front→prone`, chão→`stand_lean`, estabilidade em rear. Risco:
médio — a suíte nova pode expor que as faixas da Rosé nunca valeram
para a BUBUROSTO; isso é o objetivo, não um fracasso. Verificação:
roda na BUBUROSTO, concorda com o aparelho, repetição (duas corridas no
mesmo commit).

**Adendo 2026-12-06 (R6 parte 3 item (d)) — a "estabilidade em rear"
agora existe como teste.** O `rear` entrou na suíte
(`POSES` com 6 poses): visita direta + `rear` depois de cada outra
pose + cada outra pose depois de `rear`, com `pose_ok` + repetição
`dy < 0,12` / `dtrunk < 0,28`. Faixas medidas na BUBUROSTO (sonda
`r6p3-4-rear`, 2 corridas): pelve assentada 0,80–0,89 m, tronco
quase vertical (dot 0,97–1,00), joelhos 54–75°/61–81°, apoio nos
2 pés, base 3 — bandas que descrevem o `rear` medido, não o da V5
(tronco ~45°, joelhos em contato com o chão: sem alvo de
pelve/tronco/joelho e sem chave `pose` em `sex_positions.gd`;
geometria do `rear` é item separado, ver
`r6-logs/R6P3_4_REAR_POSTURAL.md`). O `rear` passa em todas as
visitas da suíte. Mas a inclusão dele expôs que o assentamento do
`prone` depende do histórico: `prone` depois de `chair` (tronco
−0,035, mãos 0, joelho_r −2,6°) e `prone` depois de `low_front`
(pés 0) falham quando o `rear` está no histórico — 2 falhas
medidas na suíte, sem afrouxamento de banda; isolado por sonda
(`r6p3-4-hist`): sem o `rear` no histórico o `chair→prone` passa
(tronco −0,334, mãos 2, joelhos 106,5/100,8°), com o `rear` falha
com a mesma assinatura, embora o `settle` da `chair` convirja nos
dois casos — o que o `rear` deixa para trás que o `settle` não
apaga é causa aberta, não investigada neste item.

**Adendo 2026-12-06 (R6 parte 4 item (d)) — a geometria do `rear`
foi entregue.** O `rear` agora é ajoelhado e curvado (base 6, chave
`pose` em `sex_positions.gd`, pelve 30° + coluna 12°/14° em rampa
de 1–3 s, quadril −42°; ramo em `gameplay.gd`, `tick()`): pelve
assentada 0,44–0,56 m, tronco 28–35° no assentado (oscilação lenta
até ~53°, média ~40°; o ~45° da V5 é atingido no pico/média, não
no assentado), joelhos 106–113°, joelho_y 0,07–0,12 m (V5-C4
atendido; asserção < 0,15 m na suíte), pés 2, base 6 — medido em
12 visitas × 2 corridas (sonda `r6p4-4-rear2`). A suíte passa em
5/6 visitas ao `rear`; `chest_close→rear` falha por 1 pé em apoio
no instante do assentado (a oscilação levanta um pé por fase —
banda pés==2 mantida, sem afrouxamento). O acoplamento
`rear→prone` NÃO foi resolvido pela geometria: `chair→prone`
falha com a mesma assinatura da parte 3 (joelho direito −2,9°,
tronco −0,09; réplica exata em `r6p4-4-chairprone.gd`),
`low_front→prone` passa e `chest_close→prone` falha — o fracasso
é um assentamento marginal/caótico (corrida pé-desliza vs
joelho-redobra), enviesado pela geometria de entrada, não um
estado persistente; o conserto é trabalho de transição/planejador,
item separado. Braços: pendurados sem apoio de peso (N6 parcial);
a dobra à frente não foi alcançada — flexão de cotovelo sozinha
(90°/120°) sobe as mãos 5–15 cm sem atravessá-las à frente do
tronco (o alvo da mão fica na linha do braço; `fore_*` é ignorado
por `apply_arm`), e subir a pelve para 38° alarga a oscilação sem
centrar o assentado (variantes V2–V4 descartadas, ver
`r6-logs/R6P4_4_REAR_GEOMETRY.md`).

**C6 — Low front: peça correta.**
Arquivos: `adult_interaction.gd:837-838` (`_presenting()` — distinguir
"posição com pose" de "peça apresentada"), `:2000-2010`
(`clear_pose_residual` — resetar `present_kind`/`state` na troca de
posição), `:1585-1594` (`_contact_kinds`), `:1673-1680` (`_grip_kind`).
Depende de D4 se H-P3-4 se confirmar. Risco: médio — `_presenting()`
é lido em 8 lugares; mudar sua semântica afeta apresentação, grip,
`_lean`, autonomia e reações em todas as posições com `pose`. Verificação:
teste de transição `chest_close → low_front` (peça/alvo corretos) +
`low_front` ATTACHED sem apresentação (oral_feed e contato funcionam).

**C7 — Oral: reconciliar intenção e estado físico.**
Arquivos: `adult_interaction.gd:1189,1470-1495,1517-1532,1420-1430`
(reavaliar `manual_override`/`oral_feed` a partir de `zone.depth`
medida, não só de `manual_insert_target ≤ 0,005`; alinhar as caixas de
contato e de `_real_contact`; corrigir o harness de
`adult_oral_climax_test.gd:43`, que roda sem `zone_mode`). A falha de
toque em oral (H-P4-1) depende da medição em C2 (geometria
`pivot.visible`/câmera em 523 vs 5802) — pode ser consequência de C3,
não um commit próprio. Risco: médio — o fluxo oral é o mais ramificado
do jogo; mudar `manual_override` afeta autonomia e satisfação.
Verificação: arraste oral registra condição e satisfação após soltar;
`adult_oral_climax_test` passa sem afrouxar a asserção.

**C8 — Rear: estabilidade.**
Arquivos prováveis (conforme C2 apontar o motor): `support_response.gd:53-69`
(passo repetido), `postural_memory.gd` (reset em `select_position`),
`gameplay.gd:580-611` (laço de referência), `gameplay.gd:384-460`
(Recovery), `adult_interaction.gd:1926-1962,1552-1563` (força senoidal
+ grip). Risco: médio-alto — `support_response` e memória postural são
compartilhados por todas as poses em pé. Verificação: série temporal de
rear com amplitude decaindo após a transição; `stability_observation_test`
sem regressão.

**C9 — Rear: alinhamento da peça (após C3, se o prone mudar as âncoras).**
Arquivos: `adult_interaction.gd:795-823,1497-1515,1207-1226`
(`approach`/`advance`/`_auto_insertion`/`_depth_axis`),
`hip_contact.gd:18-22` (elipsoide — **re-medir na BUBUROSTO**, não
copiar). **Não** corrigir com offsets arbitrários; a correção é de
modelo (eixo de entrada, autonomia de inserção, sinal do arraste).
Risco: médio. Verificação: profundidades iniciais dentro do esperado +
arraste manual com sinal correto + confirmação visual no S25.

**C10 — Contato físico peça–corpo (após D2/D3).**
Arquivos conforme a opção escolhida (§8.3): (a) envelope + varredura;
(b) XPBD via API pública; (c) consulta compartilhada + dados por
personagem; (d) CCD/subpassos. Inclui: volumes de cavidade/região para
BUBUROSTO (autoria medida), regra de despenetração para o estado "já
penetrando", telemetria de penetração (sonda §8.5). Risco: alto — é o
maior trabalho da fase, toca três sistemas e o desempenho no S25 é
desconhecido; fazer por último, com C2–C9 estáveis, para não misturar
causas. Verificação: sonda de penetração (§8.5) + arraste rápido sem
tunelamento + S25 (sem clipping perceptível, sem vibração, sem
teletransporte).

**C11 — Stand lean: transição de saída do chão (após C2).**
Arquivos prováveis: `gameplay.gd:683` (`floor_pose` travado),
`:471-472,384-460` (Recovery), `:547,361-380` (raiz virtual /
`foot_goals`), `full_body_pose.gd:101-148` (alcance de `solve_leg`).
Risco: médio — mexe na transição compartilhada por todas as saídas do
chão. Verificação: transições chão→`stand_lean` por origem, com a
postura correta após assentar + S25.

**C12 — Regressão geral + docs + ZIP.**
Rodar as 11 suítes nos dois commits (baseline 5802 vs ponta da branch),
a nova suíte da BUBUROSTO (C5), o teste de depreciação (C1) e os testes
novos de P0–P4; revisar logs/warnings/erros; atualizar `CHECKPOINT.md`
(incluir a seção 2.1.2 que falta e a 2.2), `TECHNICAL_DEBT.md`,
`NEXT_STEPS_3.md` (ou próximo sequencial), relatório de validação da
Phase 2.2 e documentação dos testes da BUBUROSTO; gerar ZIP de
validação Android só com `package_integration.py`, com SHA-256, sem
anexar a release antiga. Risco: baixo. Verificação: ZIP íntegro,
importa e sobe a cena principal; nada declarado resolvido sem prova.

### Ordem e dependências

```
D1, D4, D5 (decisões, sem código)
  → C1 depreciação Surface
  → C2 instrumentação
  → C3+C4 prone (após D1) ─┐
  → C5 suíte BUBUROSTO     ├→ C12 regressão/docs/ZIP
  → C6 low front (após D4) │
  → C7 oral                │
  → C8+C9 rear             │
  → C11 stand lean         │
  → C10 contato (após D2/D3, por último)
```

Riscos transversais: (1) o motor de chão é compartilhado por
surface/oral/prone — mudar o joelho de chão (C3) move a regressão oral
(H-P4-1) e a postura; medir as 11 suítes a cada commit, não só no fim.
(2) `_presenting()` é lido em 8 lugares — C6 precisa de teste de
regressão de apresentação em todas as posições com `pose`. (3) A suíte
nova (C5) pode mostrar que a BUBUROSTO nunca passou nos critérios da
Rosé — tratar como achado, não como motivo para afrouxar faixas.
(4) O contato (C10) sem D2/D3 vira retrabalho: a inversão de autoridade
precisa de decisão antes do código. (5) Uma única corrida por commit em
todas as fases até aqui — repetir as suítes-chave duas vezes na 2.2
para estimar variação entre execuções.

## 13. Critérios de validação adicionais (Adendo 4)

### Prone

- A personagem efetivamente alcança a posição horizontal de bruços; o
  tronco não permanece inclinado ou quase em pé (medir orientação real
  do tronco — direção peito→pelve vs chão, `pelve_up`/`peito_up` — não
  só altura do quadril).
- Peito e regiões de apoio sustentados; quadril na altura pretendida
  (D1); pernas acompanhando naturalmente (pés no chão, sem suspensão).
- A postura permanece estável depois de soltar os controles.
- Testes: prone direta, `chest_close→prone`, `low_front→prone`, na
  BUBUROSTO (suíte C5), + validação no Galaxy S25.

### Contato

- Testar a peça em diferentes posições corporais; durante arraste,
  pressão, mudança de direção e liberação.
- Verificar ausência de clipping perceptível, de vibração e de
  teletransporte; verificar que a peça acompanha o corpo sem
  atravessá-lo.
- Verificar estabilidade da peça quando o usuário para de interagir.
- Aprovação deve incluir testes específicos da BUBUROSTO e validação
  no Galaxy S25. Aprovação headless não equivale à homologação Android.

## Apêndice — fontes e arquivos

- Investigação documental e diff: `CHECKPOINT.md`, `TECHNICAL_DEBT.md`,
  `NEXT_STEPS.md`, `next_steps_2.md`, `NEXT_STEPS_3.md`,
  `VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md`, relatórios das Fases 0
  a 2.1.1, `ARCHITECTURE.md`, `VALIDATION.md`, `GUIDELINE.md`,
  `BUBUROSTO_POSTURAL_SUITE_DESIGN.md`, `S25_ROTEIRO_2_1_2.md`.
- Sonda desta fase: `phase-2-2/probe_buburosto.gd`,
  `phase-2-2/probe-5802-buburosto.log`;
  `phase-2-2/captures-5802-buburosto/apoios.txt` (vazio — sonda
  existente travou, §10.4).
- Foto do aparelho: `~/workspace/user/files/1000140689_0_y7yn.jpg`.
- Logs herdados: `phase-2-1-2/logs-523/`, `phase-2-1-2/logs-5802/`.
- Arquivos de jogo mais citados: `gameplay/gameplay.gd`,
  `gameplay/sex_positions.gd`, `gameplay/adult_interaction.gd`,
  `gameplay/hip_contact.gd`, `rig/active/active_body.gd`,
  `rig/active/lab.gd`, `rig/active/pose_reference.gd`,
  `rig/active/postural_memory.gd`, `rig/active/postural_hold.gd`,
  `rig/active/support_response.gd`, `rig/active/muscle_profile.gd`,
  `rig/active/segment.gd`, `rig/full_body_pose.gd`,
  `rig/balance_lab.gd`, `rig/ground_balance.gd`, `cloth/xpbd.gd`,
  `cloth/body_envelope.gd`, `cloth/controller.gd`,
  `mechanics/moving_contact.gd`, `dynamic/contact.gd`,
  `mechanics/soft_tissue.gd`, `gameplay/ui/actions_view.gd`,
  `gameplay/character_manager.gd`, `gameplay/observation.gd`.
- Testes mais citados: `postural_fidelity_test.gd`,
  `piece_initial_entry_test.gd`, `adult_present_test.gd`,
  `adult_position_test.gd`, `adult_gameplay_test.gd`,
  `adult_oral_climax_test.gd`, `presentation_position_test.gd`,
  `stability_hotfix_test.gd`, `stability_observation_test.gd`,
  `posture_capture.gd`, `stability_capture.gd`,
  `hip_contact_gameplay_test.gd`, `cloth_contact_test.gd`,
  `cloth_skin_sweep_test.gd`, `adaptive_pose_control_test.gd`,
  `support_response_test.gd`, `balance_test.gd`,
  `balance_frame_test.gd`, `torso_suspension_test.gd`,
  `contact_persist_test.gd`, `interaction_test.gd`.
