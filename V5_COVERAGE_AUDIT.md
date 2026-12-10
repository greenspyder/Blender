# Auditoria de cobertura V5 — as poses e os sistemas da ROSE replicam o V5?

**Data:** 2026-12-06. **Escopo:** só o vídeo V5 (`rear` + olhar para trás + reações). **Método:** só
auditoria e documentação — nenhuma mudança de código, nenhum commit, nenhum processo Godot (a R6
parte 2 estava usando o Godot). Duas frentes de pesquisa (documentos de fase; código do checkout,
só leitura) + verificação independente das afirmações-chave no disco antes de escrever.

**Checkout auditado:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, branch
`rose/buburosto-phase-2-2-refinement`, HEAD **`cded795`** — atenção: não é `c49bc13` como constava
no briefing; há **7 commits da R6 parte 2 acima de `c49bc13`** (`cded795`, `80bd72d`, `7d896b4`,
`63435ae`, `47967fa`, `f4d1fb0`, `dc05c21` — o `dc05c21` é o re-aim rear/chair/stand_lean).
`git status` só mostra arquivos não rastreados (`.godot/` e 12 `*.uid` gerados pela execução do
Godot da R6 parte 2); nenhum arquivo rastreado foi modificado por esta auditoria.

**Vídeo de referência:** V5, `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`
— 100,3 s, 2200×2200 @ 30 fps, PeachyPop34, laboratório. Personagem: cabelo castanho volumoso,
óculos, brincos de cereja, camisa branca. Pose `rear` (curvada sobre quatro apoios, joelhos
apoiados, tronco ~45° da vertical, quadril elevado e projetado para trás em direção ao POV;
cabeça virada ~180° por cima do ombro, olhando para a câmera durante quase todo o vídeo).
Spec: `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` §2.5.

**Legenda de status:** **IMPLEMENTADO** = existe e há teste/medição que prove · **EM ANDAMENTO** =
trabalho em curso com fase/tarefa · **TRAVADO** = bloqueado por motivo medido · **FALTANDO** = sem
fase atribuída (ou sem código). "Parcial" qualifica um IMPLEMENTADO que existe como outro sistema
ou sem o teste da progressão.

---

## 1. Tabela de cobertura

### 1a. Geometria do `rear` (pelve, tronco ~45°, joelhos) — FALTANDO

| | |
|---|---|
| **V5 pede** | Curvada sobre quatro apoios, joelhos apoiados, tronco ~45° da vertical [ESTIMATIVA], quadril elevado e projetado para trás (spec §2.5.1). Critérios V5-C1 (tronco ~45°, quadril como ponto mais alto, pitch na sonda) e V5-C4 (joelhos em contato contínuo). |
| **ROSE hoje** | `rear` **não tem chave `pose`** em `DynamicInteraction/game/gameplay/sex_positions.gd:18` — só câmera/estação: `{"name":"Traseira / Nádegas","primary":"vaginal","base":3,"zoom":1.50,"reach":.60,"height":.10,"floor":.10,"push":.090}`. O corpo em `rear` é a base 3 genérica "Inclinação" (`gameplay/action_library.gd:3`, `BASES[3]`) + um delta pequeno em `adjust_reference` (`gameplay/gameplay.gd:810-815`: lombar +6°, peito +8°, cabeça −6°, `travel (0,-.012,.015)*leg`). **Não há alvo de altura de pelve, pitch de tronco (~45°) nem flexão de joelho específicos do `rear`** — o comentário ali diz que "a base 3 já inclina". |
| **Em andamento** | R6 parte 2, commit `dc05c21`, re-mirou as **estações** rear/chair/stand_lean ao longo do eixo da cavidade — isso é mira/estação, não geometria corporal. A geometria do corpo em `rear` continua sem alvos. |
| **Falta** | Alvos de pelve/tronco/joelhos para `rear` medidos na BUBUROSTO + asserções posturais (ver 1b). |

### 1b. Asserções posturais do `rear` — FALTANDO (divergência doc/código)

| | |
|---|---|
| **V5 pede** | V5-C1/C3/C4 como critérios verificáveis (tronco, oscilação sem deriva, joelhos em contato). |
| **ROSE hoje** | A suíte postural da BUBUROSTO (`tests/buburosto_postural_fidelity_test.gd:15`) tem `POSES=["chair","prone","chest_close","low_front","stand_lean"]` — **sem `rear`**. Contagem de "rear" no arquivo: **0** (verificado por grep). A suíte da Rosé tem a mesma lista de 5 poses. O que **é** testado para `rear`: `tests/adult_position_test.gd:135-158` — `id=="rear"`, `zone_mode=="vaginal"`, `base==3`, câmera na estação atrás das nádegas, tip a <.12 m da vagina, `spread>.2`, morfos de nádega >.15, contato vaginal após 70 ticks. Só enquadramento/contato — **nenhuma geometria corporal**. |
| **Divergência** | O DIAGNOSIS C5 (`DIAGNOSIS_2_2.md:1117-1125`) descreve a suíte como incluindo "estabilidade em rear" como teste de transição — **nunca implementado**. O documento de desenho promete o que o código não entrega. |
| **Falta** | Incluir `rear` na suíte da BUBUROSTO com faixas medidas nela (não copiadas da Rosé) — ver decisão pendente 5. |

### 1c. Driver da oscilação lenta do `rear` — TRAVADO

| | |
|---|---|
| **V5 pede** | G16: **não há correspondente periódico lento nos vídeos**. A série temporal da pelve em `rear` é um trem de impulsos irregulares por trecho (espaçamento 0,5–1,4 s), com regimes de pausa (T2: quadril parado) e deriva lenta (~10 s por excursão, T5/T6). |
| **ROSE hoje** | Deriva de 5,0 cm (x) e 5,1 cm (z) em 600 quadros, amplitude **constante, sem decaimento** — limit-cycle ou deriva sustentada, não assentamento (`DIAGNOSIS_2_2.md:286-292`). Seis hipóteses H-P2E-1–H-P2E-6, **nenhuma confirmada** (roadmap:715). A hipótese H-P2E-5 é o único motor oscilatório documentado no código: força lateral senoidal permanente da pose vaginal + grip de rear com peso reduzido a 12% (`DIAGNOSIS_2_2.md:302`). Excluídos como motores: respiração, vitalidade e `reconcile_ground_reference()` (`:305-308`). Na R6 parte 1, a bissecção do `_lean` **refutou** a hipótese da R5: sem `_lean`, a deriva da pelve em rear vai 40 → 107 mm e a da cabeça 65 → 126 mm em 120q — o `_lean` **estabiliza**, não perturba (`r6-logs/R6_IMPLEMENTATION.md:62-75`). Limitação registrada: "A oscilação lenta de rear e os ciclos 7–8 da observation seguem abertos" (`:289-292`). |
| **Falta** | O driver. A medição do V5 (1d) prova que ele **não** é o rolamento das nádegas nem um ciclo lento do vídeo. |

### 1d. Medição da alternância das nádegas — medição IMPLEMENTADO; replicação FALTANDO

| | |
|---|---|
| **V5 pede** | Observação do dono (2026-12-06): as nádegas movimentam para cima e para baixo alternando uma e a outra (esquerda e direita), e como a personagem reage de cada forma. |
| **Medição (concluída 2026-12-06, 840 quadros a 30 fps, 4 janelas; spec §2.5.4/§2.5.5/§2.5.7/§2.5.9, critérios novos V5-C11 rolamento e V5-C12 squash/stretch)** | **A alternância, no sentido literal, NÃO se confirma** — o topo da nádega esquerda e da direita movem-se juntos (correlação +0,98–1,00, atraso 0 quadros). Não há oscilação vertical em anti-fase. O que alterna é a **inclinação (rolamento) da massa** (~3–5°, direita mais baixa, traço estático; em T3 modula com o ciclo e inverte de sinal nos extremos, diferencial p5–p95 −48..+6 px, extremos −106 px em t=44,67 s e +48 px em t=44,97 s; máxima na retirada, mínima na aproximação; correlação −0,47 com a velocidade vertical do quadril — travado ao ciclo, em quadratura com a posição). **Balanço lateral ±~16 px (~1,5% da largura)** na frequência do ciclo (T1 1,00 Hz, T3 0,80 Hz). Frequência/amplitude ao longo de T1→T6 resolvida (o [NÃO OBSERVÁVEL] de §2.5.4): T1 período ~1,00 s, amplitude 13,4%; T3 período ~1,25 s, amplitude 22,0%; T2 parado; T6 deriva lenta sem ciclo. O balanço é fenômeno de alta intensidade (some no seco e na deriva). **O rolamento NÃO é o driver da oscilação lenta do `rear`** (travado ao ciclo, não lento). **A face não acompanha o ciclo nem o balanço** (mesmo estágio de expressão nos extremos de inclinação e de proximidade) — sem reação por lado ou por fase; o driver da reação segue sendo a intensidade acumulada e a magnitude do estímulo. Squash/stretch: razão de aspecto ~1,6 (afastado) → ~1,1 (próximo), ~30%, largura quase constante (±10%), altura visível +80% (alongamento vertical na aproximação). Alvo para o `rear`: avanço/recuo (G16) + rolamento da pelve ~3–5° + balanço lateral ~1,5% + alongamento vertical ~30% — como canal de rotação da pelve, não duas alturas independentes. |
| **Falta (replicação)** | Implementar o rolamento/balanço/squash como canal de rotação da pelve no `rear` — sem fase atribuída. |

### 2a. Olhar para trás por torção cervical (~180°) — TRAVADO (limite duro)

| | |
|---|---|
| **V5 pede** | Cabeça virada ~180° por cima do ombro, olhando para a câmera durante quase todo o loop traseiro (spec §2.5.1, §2.5.5); cabeça fora de fase por desenho (fixa na câmera enquanto o corpo oscila). Critério V5-C2: yaw ~180° mantido durante a oscilação do quadril — **bloqueado por medição R0**. |
| **ROSE hoje** | `head_limit:=Vector3(28.,40.,15.)` — **yaw máximo 40°** (`rig/character_profile.gd:67`); a BUBUROSTO não sobrescreve (`buburosto.tres` não contém `limit`). Torque do pescoço: 18 N·m na BUBUROSTO vs 24 padrão. Maior yaw **comandado** no código: `gameplay/gameplay.gd:608` — `request.head=Vector3(-8.,20. if prone else 0.,0.)`: **0° em `rear`**, 20° só em `prone`. Ação "Olhar ao redor": limite 24° (`gameplay/action_library.gd:14`). `_position_look` (`gameplay/adult_interaction.gd:2354-2390`): em `rear`/contato vaginal, só um grip que puxa a coroa para trás+lado — "olha por cima do ombro" como intenção, sem alvo de yaw. `rig/active/postural_memory.gd:6,154`: cabeça/pescoço/olhar ficam **de fora** da memória postural. R0 medido (fora do checkout, `phase-2-2/R0_PROBE_RESULTS.md:63-78`): yaw cervical máximo cabeça-vs-peito +51,05° (limite 40° no perfil), cadeia total ~128° contra ~180° necessários. |
| **Falta** | Nada a fazer por torção — o teto estrutural é 40° de limite articular e 20° de comando. O olhar para trás por torção é fisicamente impossível nesta arquitetura. |

### 2b. N2 — corte para close frontal (o rosto é mostrado, não o olhar) — IMPLEMENTADO

| | |
|---|---|
| **Decisão** | Lucas, 2026-12-05: **corte para close frontal** — cabeça virada descartada por medição; face-cam descartada pelo custo de uma segunda câmera no S25; o corte é o mais barato e já existe como linguagem nos vídeos (V1/V7). |
| **ROSE hoje** | Implementado na R6 parte 1, commit `08a48d7` (só câmera). Constantes em `gameplay/sex_positions.gd:42-45`: `CUT_PERIOD:=20.`, `CUT_START:=9.`, `CUT_LENGTH:=4.`, `CUT_DISTANCE:=.45` (o comentário cita os cortes da V1 em 9,2/31,2/45,6/54,3 s). Lógica em `sex_positions.gd:192-232` (`step`): o relógio `cut_time` só anda em `rear` e zera ao sair; na fase 9–13 s de cada ciclo de 20 s, mira no centro do rosto (`(mouth+head)*.5`), olho a 0,45 m à frente do rosto + 0,02 m para cima, `cut_active=true`. Execução em `gameplay/camera_overlay.gd:36-46,54-70` (`apply`): **corte duro** (sem travelling), `CUT_FOV:=55.` (o FOV da estação, 33°, não cabia o rosto a 0,45 m); `station_eye`/`view_free` não são tocados — "o corpo não sente o corte". Verificação da sonda R6 (`phase-2-2/r6-logs/R6_PROBE_RESULTS.md:379`): liga aos ~9,3 s após entrar em rear, dura 4 s, repete a cada 20 s (o código diz primeiro corte aos 9,0 s; os 0,3 s a mais são compatíveis com blend/assentamento). Sem salto na pose na borda do corte (pelve_d 37,4 → 41,1 → 40,0 mm). "Nenhum sistema do corpo lê `cut_active`". Suítes ×2: piece_contact 0/0, buburosto 0/0, postural Rosé 4/4, entry 0/0, oral_climax 0/0, observation 0/0. **Sem validação no S25.** |
| **Limite honesto** | O que o V5 mostra (o rosto olhando para trás **enquanto** o corpo oscila, cabeça desacoplada do tronco, o vídeo inteiro) **não** é o que o corte faz (o rosto num close frontal separado, 4 s a cada 20 s). O desacoplamento cabeça↔tronco não é replicado — o corte é um substituto, não uma replicação. |

### 3a. Rubor / boca / língua (primeiros degraus da escada) — IMPLEMENTADO (parcial)

| | |
|---|---|
| **V5 pede** | Boca "o" pequeno → aberta → aberta com língua para fora (a partir de ~31 s, frequente em T3–T6); rubor leve → moderado → forte; progressão de **comprimento** da língua (T3: 0,06–0,086) e de duty de boca aberta, não de pulso — correção G16: a língua **NÃO** pulsa a ~1,0 Hz em T1 (continuamente para fora, sem pico de FFT a 1,05 Hz). |
| **ROSE hoje** | O canal existe: `_reactions()` em `gameplay/adult_interaction.gd:2140-2231`, via `_mood()` (2032-2033) → `ease_morphs` → blend shapes. `FACE_GROUPS` (linhas 155-164): `mouth`, `smile`, `tongue`, `eye_up`, `brow`, `brow_tension`, `blush`. **Entradas (driver): profundidade de contato `t=depth/ZONE_DEPTH`, velocidade do tip `speed`, `satisfaction` (0–100), `breath_value`, `climax`, grip/toque** — não "tempo em estado" nem "magnitude do estímulo" como variável única; a magnitude é composta por profundidade+velocidade+satisfação. Rubor: `blush=.55+.40*t` em contato oral, `.30+.25*t` nos demais; `satisfaction>60` eleva o piso; clímax leva ao teto. Língua: `.22+.50*t+.26*speed+.10*satisfaction/100`. Testes: `tests/adult_underdesk_test.gd:100-130` (olho/sobrancelha por profundidade, balanço do peito); `tests/adult_oral_climax_test.gd:79-91` (respiração oscilando). |
| **Correção importante** | O canal hipotetizado no spec (estágios cumulativos, entrada = magnitude do estímulo) **não é** o `_reactions()` existente (contínuo, profundidade+velocidade+satisfação). E H-P4-4 (diagnóstico): as reações atuais leem `oral_inside`/`depth`, que falham quando a zona está errada — "a expressão só será confiável quando o estado lógico corresponder ao físico" (`DIAGNOSIS_2_2.md:398-407`: boca por `oral_inside` — `se oral_inside > 0,010: mouth ≥ 0,62 + 0,26·(oral_inside/0,055)`). |
| **Falta** | A progressão por degraus cumulativos como especificada (ver 3c) e a entrada de magnitude do estímulo (ver 3d). |

### 3b. Corações / suor / sopro (marcadores gráficos) — FALTANDO (decidido, sem fase)

| | |
|---|---|
| **V5 pede** | Corações rosa ausentes até ~31 s, presentes de ~33 s em diante junto à cabeça; suor entrando 55–63 s, gotas visíveis ~63 s até o fim; nuvens brancas de "sopro" só em T5–T6 (~70 s em diante); grade rosa do fundo a partir de ~78 s. Critério V5-C6: cada marcador entra e não sai (exceto o fluido). |
| **ROSE hoje** | **Corações: AUSENTE** — grep por `heart` em toda a árvore do jogo: zero ocorrências. **Suor: AUSENTE** — grep por `sweat`/`suor`: zero ocorrências. **Sopro: existe como respiração, não como vapor visível** — `_breathing()` (linhas 2287-2305): taxa `1.30 + satisfaction*.003 + 2.10*busy + 1.60*(climax/2.4)`, peito incha/sobe; respiração de repouso em `gameplay/observation.gd:88-99`. Nenhuma partícula de sopro/vapor no código. **Marcadores gráficos (P-5): AUSENTE** — grep por `marker`/`marcador` só acha o `Marker3D` do tip e "Comprimento do marcador" (comprimento da peça); nada em `gameplay/ui/` nem em `gameplay/visualization_manager.gd` (só colisores de debug). |
| **Decisão** | P-5, Lucas 2026-12-05: **(a) sim, entram** — "são camadas de apresentação separáveis do rig; V3 e V5 os usam como marcadores de estado". **Sem entrega registrada e sem fase atribuída.** |
| **Falta** | Implementar os marcadores como camadas de apresentação (corações, suor desenhado, nuvens de sopro como partícula/efeito, grade de cor) — ver decisão pendente 4. |

### 3c. Progressão por degraus cumulativos — FALTANDO

| | |
|---|---|
| **V5 pede** | "É um sistema de estados por acúmulo, não por ciclo" (spec §2.5.3). Regra transversal §1.3: "um canal de expressão por estados discretos com transições rápidas reproduz melhor estas referências do que uma interpolação contínua acoplada à intensidade". |
| **ROSE hoje** | `_reactions()` é contínuo (`ease_morphs`); não há máquina de estágios nem transições rápidas por degrau. |
| **Falta** | A máquina de estágios cumulativos (rubor → boca/língua → corações → suor → sopro) com transições rápidas — sem fase atribuída. |

### 3d. Entrada de magnitude do estímulo — FALTANDO

| | |
|---|---|
| **V5 pede** | Refinamento 2026-12-06: a escada "não é só função do tempo: o driver é a **magnitude do estímulo** (tamanho/engajamento da peça), não o tempo decorrido" — evidência: peça cresce R0 ~40% → R1 ~65% → R2 ~100% do comprimento visível da régua, e a reação escala junto em cada insert. "O canal expressão↔intensidade deve receber a magnitude do estímulo como entrada, não só o tempo em estado: a mesma pose, com engajamento maior, produz estágios mais altos da escada." |
| **ROSE hoje** | Não há variável única "magnitude do estímulo"; o que existe é a composição profundidade+velocidade+satisfação (ver 3a). A fonte medida de magnitude no V5 — o crescimento da peça entre os inserts — não tem veículo (ver item 6). |
| **Falta** | Uma entrada de magnitude do estímulo (tamanho/engajamento) no canal de expressão — depende da decisão pendente 2. |

### 4a. Fluido como evento de clímax (jatos + manchas) — IMPLEMENTADO

| | |
|---|---|
| **ROSE hoje** | `_ejaculate()` em `gameplay/adult_interaction.gd:1506-1518`: `satisfaction>=100` → `ejaculation=1.30 s`, `climax=2.4 s` (`CLIMAX_TIME`, linha 104), `spray.restart()` + `emitting=true`, `_cum_burst()`, sinais emitidos. Jatos: loop em 1711-1720 — `spurt_clock` re-dispara o spray a cada `SPURT_GAP:=.26 s` (linha 106); ao fim, `satisfaction=0`, `contact=""`, spray desligado. `_make_spray()` (506-541): `GPUParticles3D`, 46 partículas, vida 1,15 s, `one_shot`, velocidade 1,0–2,4 m/s, gravidade −6,4, gotas de 10 mm. Manchas: `_build_cum()` (547-577) — 26 gotas (16 rosto, 10 peito); `_cum_burst()` (579-596) escolhe rosto vs peito pelo contato corrente; `_cum_step()` (597-618) cresce/desvanece/esconde com `CUM_LIFE:=4.4 s` (linha 105). **Estados: aparecer (burst+jatos) → persistir (4,4 s, desvanecendo) → limpar (oculto ao fim da vida) → reaparecer só no próximo clímax.** Testes: `tests/adult_oral_climax_test.gd:75,80,94-117` e `tests/adult_gameplay_test.gd:75,80`. |
| **Nota** | P-4 (a) mostrar o jato, referência aos arcos da V3, está decidida — o sistema de jato existe. Se ele casa com os arcos da V3 (4 pulsos, 74,80–81,30 s) não foi verificado nesta auditoria (fora do escopo V5). |

### 4b. Fluido como estado do loop (V5) — FALTANDO

| | |
|---|---|
| **V5 pede** | Sem clímax delimitável: o fluido é um estado do loop, não um evento (spec §2.5.6). Ciclo medido: seco (≤18,6 s) → aparece **~18,7 s** (G22, 10 fps) → fino e crescente (18–28 s) → pesado e estável (55–64 s) → **limpo (70–87,6 s, fase limpa ~17 s ou mais, contato continuando normalmente)** → retorno abrupto pela peça (87,6–88,0 s, de zero a correntes espessas em ≤0,4 s) → pesado até o fim. **Nunca há jato em V5.** Suor e sopro persistem durante a limpeza — a limpeza atinge **só o fluido**, não os outros marcadores. Hipótese: overlay de estado com três níveis (ausente/fino/pesado) e transições discretas. Critério V5-C7: "fluido aparece/persiste/limpa/reaparece sem evento único". |
| **ROSE hoje** | **Não há fluido durante o loop traseiro fora do clímax, nem escorrimento contínuo.** O sistema existente (4a) só existe no clímax. Nenhum documento lido descreve um sistema de fluido implementado com transições aparecer/persistir/limpar/reaparecer — só a especificação do comportamento desejado (spec §1.4; V5-C7). |
| **Falta** | O fluido como estado de superfície do loop, com transições explícitas e três níveis — sem fase atribuída (ver decisão pendente 3). |

### 4c. R5 — consulta compartilhada + dent — IMPLEMENTADO (contexto)

| | |
|---|---|
| **ROSE hoje** | `gameplay/contact_query.gd` existe (249 linhas, verificado): consulta analítica compartilhada, pura geometria ("never moves a body"); regiões da BUBUROSTO medidas na malha (`BUBUROSTO_REGIONS`, linha 43; **regiões por lado `breast_l`/`breast_r`/`glute_l`/`glute_r`, linhas 44-47**; portais oral 0,018 m / vaginal 0,016 m); varredura em subpassos `SWEEP_STEP:=0.010` (linha 28), orçamento por tick `STEP_BUDGET:=0.025` (linha 30). Dent por morphs de região: `_dent()`/`_dent_write()` em `gameplay/adult_interaction.gd:2234-2274` — alvos por região viram `VaginaOpen` / boca / `Breast fix` / `Butt fix`, cap `DENT_CAP:=0.021` (21 mm, linha 151), entrada 25 mm/s / saída 7 mm/s (linhas 152-153); `tests/piece_contact_test.gd:164-175` prova o dent. G7 (b) passa como especificado (R6 parte 1). |
| **O que NÃO cobrem** | O dent é deformação da pele (morph), não fluido — o fluido é o sistema separado de spray/manchas do clímax, anterior à R5. A consulta impede penetração da haste (gate G3, 0,0 mm), mas não modela fluido, escorrimento ou persistência no loop. |
| **Nota** | A frente documental não conseguiu confirmar a consulta compartilhada (os `r5-logs/` não estavam no conjunto lido); a frente de código + esta verificação confirmam que ela existe no checkout. |

### 5. Oscilação do quadril (padrão por trecho do V5) — FALTANDO (padrão diferente existe, sem teste)

| | |
|---|---|
| **V5 pede** | G16, corrigido: **não há ~1,0 Hz constante do quadril.** Por trecho: T1 repetição ~1,03 s, impulsos ~0,60 s, amp. mediana 31 px (7,0%); T2 quadril parado; T3 repetição ~1,37 s, impulsos ~0,63 s, amp. 80 px (18,2%); T4-close período 0,50 s; T5/T6 deriva lenta sem ciclo (~105 px em ~10 s). Trem de impulsos irregulares, não senoide única. O ~1,0 Hz é da língua/ponta da peça, não do quadril. Acoplamento quadril↔peça **total e em fase** (quadril para trás = profundo = ponta oculta; quadril para frente = retirada = ponta visível), sem atraso visível a 5 fps (<0,2 s); cabeça fora de fase por desenho. Alvos medidos (1d): rolamento ~3–5° + balanço lateral ~1,5% + alongamento vertical ~30%. |
| **ROSE hoje** | Força lateral senoidal na pelve em `_position_pose` (`gameplay/adult_interaction.gd:2346-2348`): `jiggle_phase+=dt*(3.4+clampf(speed,0.,1.5)*2.4)` e `pelvis.apply_central_force(right*sin(jiggle_phase)*pelvis.mass*core.gravity*.010*spread)`. É lateral (eixo direito) e alternada (seno), amplitude escala com `spread` (0,26 ocioso em vaginal, até ~0,86 em contato) a 1% do peso; roda todo tick e **não** é bloqueada em `rear`. **Ressalva verificada:** `jiggle_phase` é variável **compartilhada**, também avançada por `_chest_jiggle()` (linha 2107: `5.2+clampf(speed,0.,1.5)*6.`), chamada de `step(dt)` (linha 1767, dentro de `step` em 1687) — ou seja, o avanço efetivo de fase por tick é a **soma** dos dois incrementos (~8,6 + 8,4·velocidade travada rad/s ≈ 1,37–2,71 Hz), **não** os 0,54–0,92 Hz que o sítio da pelve sozinho sugere. **Nenhum teste mede frequência ou amplitude da oscilação do quadril em `rear`.** Ação `sway` ("Balanço lateral") existe na biblioteca (`gameplay/action_library.gd:9`, estratégia `weight_shift`, limite 0,035 comprimentos de perna) mas é **manual, via UI** (`gameplay/gameplay.gd:977`) — não é ligada automaticamente em `rear`; a variável `sway` (`adult_interaction.gd:186`) é declarada e **nunca atribuída** (morta). |
| **Falta** | Reproduzir o trem de impulsos por trecho + rolamento/balanço/squash medidos (1d) como canal de rotação da pelve — sem fase atribuída. A força lateral existente é outro padrão (senoide contínua, guiada pela velocidade, fase compartilhada) e não é medida em `rear`. |

### 6. Inserts da régua (3×, peça crescendo) — FALTANDO (fora de escopo por classificação)

| | |
|---|---|
| **V5 pede** | Três inserts frontais (R0 0–~3 s, R1 ~29–~31 s, R2 ~64–~67 s): ela segura a régua vertical junto à peça ereta fora de contato, outra mão junto à ponta; peça cresce R0 ~40% → R1 ~65% → R2 ~100% do comprimento visível da régua; reação escala junto. A perda/retomada de contato é edição, não física. "O insert da régua é um gag de medição, não uma mudança de pose" (spec §2.5.8). |
| **ROSE hoje** | Grep por `ruler`/`regua`/`régua` em **toda** a árvore do jogo: **zero ocorrências**. Não há beat de cena, UI, dado ou apresentação de medir a peça. Roadmap:359-360: **"Não existe: insert frontal (régua) — é linguagem de câmera, não pose"**. Não é atribuído a nenhuma fase (R0–R7). |
| **Consequência** | O beat de medir a peça **e** o crescimento R0→R1→R2 — que é o driver documentado da escalada de reação (§3d) — não têm veículo de implementação em nenhuma fase. Este é o gap mais afiado para a meta de semelhança 100% com o V5: o driver central da escada de reação não pode ser expresso por nenhum sistema do produto. Ver decisão pendente 2. |

### 7a. Braços no loop traseiro — FALTANDO (convenção de conteúdo)

| | |
|---|---|
| **V5 pede** | **[NÃO OBSERVÁVEL]** — posição dos braços/mãos no loop traseiro (dobrados à frente do tronco, fora de quadro — não é possível determinar se apoiam o peso). Se as mãos não têm apoio, o tronco é sustentado só por joelhos + quadril, o que muda o equilíbrio; registrar como incerteza de projeto (N6), não como fato (spec §2.5.1). Critério V5-C4: mãos — [NÃO OBSERVÁVEL] (convenção N6). |
| **ROSE hoje** | `rear` não tem chave `pose`, então `_present_pose()` retorna `""` (`gameplay/adult_interaction.gd:2394-2398`) — sem morph nem mãos de apresentação. Braços = referência padrão de `tick()`: `gameplay/gameplay.gd:592-594` — `request["arm_l/r"]=Vector3(24.,20.,0.)`, `swing` 0 (fora de `prone`); o delta de `rear` (810-815) não toca os braços. Ou seja: braços em posição neutra de referência, pendurados, **sem nenhum grip de apoio e sem suporte de peso** — nenhum teste conta mãos como apoio em `rear`. `gameplay/procedural_hands.gd` é a mão do jogador para itens segurados, não os braços dela. Coerente com o [NÃO OBSERVÁVEL] do vídeo: nada a replicar, nada implementado além do padrão. |
| **Decisão** | N6, Lucas 2026-12-05: **(a) decisão registrada por pose** — "os próprios vídeos respondem os apoios por pose". **Tensão:** para V5 os vídeos *não* respondem os braços (é [NÃO OBSERVÁVEL]); a spec §5 mantém N6 como **[DECISÃO PENDENTE]** no corpo da spec, e o gap G4 lista "Braços de V5" como "decisão de produto/convenção por pose (N6), não medição". **Nenhuma convenção concreta para os braços em `rear`/V5 está registrada** — N6 decidiu o *método* (registrar por pose), não o *conteúdo* para V5. |
| **Falta** | A convenção de conteúdo: os braços em `rear` apoiam peso ou não? (Ver decisão pendente 1.) O tronco em `rear` na ROSE é hoje sustentado por joelhos + quadril + servos de pose do Active Body, com braços neutros — uma convenção assumida, não medida. |

### 7b. Pegar em cada nádega / cada seio, separadamente, abrindo ou fechando mais — EM ANDAMENTO (requisito novo do dono)

| | |
|---|---|
| **Requisito** | Lucas, 2026-12-06: **pegar em cada nádega diferente ou cada seio (esquerda e direita, separadamente) e abrir ou fechar mais** — pegar na esquerda e na direita e abrir/fechar mais. |
| **O que já existe (geometria + saída)** | `contact_query.gd` tem `breast_l`/`breast_r` e `glute_l`/`glute_r` como **regiões separadas medidas na malha** (linhas 44-47). `mechanics/soft_tissue.gd` (verificado por leitura) fornece canais de pressão **por lado**: `NAMES=["Peito D","Peito E","Glúteo D","Glúteo E"]`, blend shapes por lado (`*_r_x/y`, `*_l_x/y`) com shear `SHEAR=.012` (RIGHT/UP) e profundidade; `region_for_hit` resolve o lado pelo sinal de `p.x`; `advance()` dirige alvos por lado (Vector3: tangente.x/.10, tangente.y/.10, pressão). Ou seja: abrir (afastar) e fechar (apertar) mapeiam para esses eixos. |
| **O que falta** | A **mão ativa (N5)** como driver — a ROSE ainda usa `procedural_hands` (só visual); o mecanismo está no sandbox (acoplamento verificado na S2f) e o porte está pendente. E o **driver de dent pela mão**: o dent da R5 (`_dent_write`, "Breast fix"/"Butt fix") é dirigido pela peça e escreve em morphs **compartilhados por região, não por lado** — apertar/afastar pela mão seria um segundo driver para os mesmos morphs. **Caminho: N5 → dent dirigido pela mão, por região e por lado.** |
| **Lacuna de verificação desta auditoria** | Quem alimenta a entrada `touches` de `soft_tissue.advance()` no loop traseiro **não foi rastreado** aqui — registrado como gap, não afirmado. |

---

## 2. Contagem

18 linhas na tabela:

| Status | Linhas | |
|---|---|---|
| **IMPLEMENTADO** | **5** | 1d (medição da alternância — o dado, não a replicação), 2b (corte N2), 3a (rubor/boca/língua, parcial), 4a (fluido de clímax), 4c (consulta compartilhada + dent R5) |
| **EM ANDAMENTO** | **1** | 7b (pegar por lado — mecanismo N5 no sandbox, porte pendente) |
| **TRAVADO** | **2** | 1c (driver da oscilação lenta), 2a (olhar ~180° por torção) |
| **FALTANDO** | **10** | 1a (geometria do `rear`), 1b (asserções posturais do `rear`), 1e (replicação do rolamento/balanço/squash), 3b (corações/suor/sopro), 3c (progressão por degraus), 3d (entrada de magnitude do estímulo), 4b (fluido como estado do loop), 5 (padrão de oscilação por trecho), 6 (inserts da régua), 7a (convenção dos braços) |

Honestidade sobre os 5 "IMPLEMENTADO": só **2 são limpos** — 2b (corte N2, com verificação de sonda) e 4c
(consulta + dent R5, com teste). Os outros 3 são parciais ou outra coisa: 1d é a **medição**, não a
replicação; 3a são os **primeiros degraus num sistema contínuo diferente** do especificado; 4a é o
fluido de **clímax**, não o fluido de **loop** que o V5 pede.

## 3. Correções registradas por esta auditoria

1. **"~1,0 Hz constante" do quadril em V5 é premissa refutada (G16, 2026-12-05).** O quadril em V5 é
   trem de impulsos por trecho (T1 ~1,03 s, T3 ~1,37 s, T4-close 0,50 s, T2 parado, T5/T6 deriva
   lenta). Qualquer trabalho que assuma 1,0 Hz constante constrói sobre premissa refutada.
2. **O canal hipotetizado no spec não é o `_reactions()` existente.** O spec pede estágios
   cumulativos com entrada de magnitude do estímulo; o código tem um sistema contínuo com
   entradas profundidade+velocidade+satisfação. Não são o mesmo sistema — tratar como se fossem
   esconde o gap (3c/3d).
3. **`rear` não tem pose nem asserções.** O DIAGNOSIS C5 promete "estabilidade em rear" como teste
   de transição da suíte da BUBUROSTO; o arquivo entregue tem **zero** ocorrências de "rear"
   (POSES de 5 poses). Divergência doc/código.
4. **A frequência da força lateral do quadril não é 0,54–0,92 Hz.** O sítio da pelve usa
   `3.4+clampf(speed,0.,1.5)*2.4` rad/s, mas `jiggle_phase` é variável compartilhada, também
   avançada por `_chest_jiggle()` (`5.2+clampf(speed,0.,1.5)*6.`, chamada de `step(dt)` todo tick)
   — o avanço efetivo é a soma (~1,37–2,71 Hz). Nenhum teste mede isso em `rear`.
5. **A alternância literal das nádegas não existe** (correlação +0,98–1,00, atraso 0). O que alterna
   é o rolamento (~3–5°) + balanço lateral (~1,5%) + squash/stretch (~30%) — e o rolamento **não**
   é o driver da oscilação lenta. A face não acompanha o ciclo nem o balanço.
6. **O driver da escada de reação (crescimento da peça, R0→R1→R2) não tem veículo.** Os inserts da
   régua são "linguagem de câmera, não pose" (roadmap:359-360) e não há variável de tamanho da
   peça em nenhum sistema — a entrada que o refinamento de 2026-12-06 exige não existe.

## 4. Limites duros (o que não é falta de trabalho — é teto)

1. **Olhar ~180° por torção: impossível nesta arquitetura.** Teto: limite articular 40°
   (`character_profile.gd:67`), comando máximo 20° (só em `prone`), 0° em `rear`; medido R0
   +51,05° cabeça-vs-peito, cadeia ~128° vs ~180°. Só o corte N2 mostra o rosto — 4 s a cada 20 s,
   contra o vídeo inteiro no V5.
2. **Áudio (G1): sem caminho de desenvolvimento.** Lucas, 2026-12-05: "Áudio nao me importo agora
   porque nao tem como a gente desenvolver". A respiração audível/vocalização do V5 é desconhecida
   de qualquer forma (trilha AAC não ouvida).
3. **Corpo do parceiro: sem referência em vídeo.** No V5 o POV é só câmera + peça; nenhuma mão do
   POV é visível em nenhum quadro. O parceiro masculino visível é decisão de produto (depois do
   toon), não reprodução de vídeo.
4. **Estilo toon: alvo de estilo (depois da R7), não de medição.** Plano documentado
   (`phase-2-2/visual/VISUAL_SIMILARITY_PLAN.md`); nada no jogo hoje é toon. A renderização do V5
   não é replicada por nenhuma medição.
5. **Nada aqui é validado no S25.** Todos os IMPLEMENTADO desta auditoria são nível
   headless/código. O aparelho de referência (Galaxy S25) é o único aceite — e o candidato
   5802b16a, a R6 parte 1 e o N2 seguem sem validação nele.

## 5. O que mais pesa para a semelhança com o V5 (ordem)

1. **O driver da escada de reação não tem veículo (6 + 3d).** O achado central do V5 — a reação
   escala com o tamanho — não pode ser expresso por nenhum sistema do produto. Sem isso, a escada
   fica presa ao tempo em estado, que o refinamento de 2026-12-06 refutou como driver.
2. **O olhar para trás só existe como corte (2a/2b).** O V5 tem o rosto virado o loop inteiro, com
   a cabeça desacoplada do tronco; a ROSE tem 4 s de close frontal a cada 20 s. É o maior gap
   visual contínuo do `rear`.
3. **O fluido de loop não existe (4b).** O V5 é fluido como estado (aparece, some ~17 s, volta
   abrupto pela peça); a ROSE só tem fluido no clímax. O vídeo inteiro é atravessado por um
   estado que o produto não tem.
4. **A pose `rear` em si não tem geometria nem asserções (1a/1b).** A pose sobre a qual o V5 é
   construído é a menos especificada e medida do produto — e a R6 parte 2 está re-mirando a
   estação, não a geometria.
5. **O padrão de oscilação não casa (5 + 1c/1d).** A força lateral existente é outro padrão
   (senoide contínua, fase compartilhada, sem teste) e o driver lento segue aberto; os alvos
   medidos (rolamento ~3–5°, balanço ~1,5%, squash ~30%) não têm implementação.

## 6. O que precisa de decisão do dono

1. **Convenção dos braços em `rear` (N6, conteúdo).** O método está decidido (registrar por pose);
   o conteúdo não: os braços em `rear` apoiam peso ou não? O tronco é sustentado só por joelhos +
   quadril? Isso afeta equilíbrio e servos de pose.
2. **Inserts da régua / variável de tamanho.** Fora de escopo por classificação — mas o crescimento
   da peça é o driver documentado da escalada de reação. O dono quer o beat de medir (e uma
   variável de tamanho) como funcionalidade, ou aceita a escada dirigida por
   profundidade/velocidade/satisfação como hoje?
3. **Fluido como estado do loop.** O V5 pede aparecer/persistir/limpar/reaparecer sem evento único.
   É uma fase (R7? Fase 3?) ou aceito como fora de escopo? (Relacionado: "peça no clímax: ignorar
   por enquanto".)
4. **Marcadores gráficos (P-5).** Decidido que entram, sem fase atribuída. Qual fase os implementa
   — R7? fase do toon? (São camadas de apresentação, separáveis do rig.)
5. **`rear` na suíte postural da BUBUROSTO.** O desenho (DIAGNOSIS C5) prometeu estabilidade em
   `rear`; o arquivo entregue não tem `rear`. O dono quer `rear` incluído com faixas medidas na
   BUBUROSTO — especialmente agora que a R6 parte 2 está re-mirando o `rear`?
6. **Pegar por lado (requisito 2026-12-06) — confirmar o caminho.** Geometria + canais de pressão
   por lado já existem; falta a mão (N5) e o driver de dent pela mão. O caminho N5 → dent dirigido
   pela mão, por região e por lado, está confirmado ou o dono quer outra prioridade?

## 7. O caminho para perto de 100% (o que esta auditoria sustenta)

Semelhança 100% com o V5 **não é alcançável** com a arquitetura atual, por teto: o olhar para trás
nunca será torção (só corte); o áudio não tem caminho; o toon é fase posterior; nada está validado
no S25. O caminho honesto para "próximo disso" é, em ordem:

1. Geometria do `rear` + asserções posturais com faixas medidas na BUBUROSTO (R6 parte 2 / R7) —
   fecha 1a/1b e dá ao `rear` o mesmo tratamento que `prone` já tem.
2. Canal de rotação da pelve (rolamento ~3–5° + balanço ~1,5% + squash ~30%) + trem de impulsos
   por trecho (R7?) — fecha 1d/5 com os alvos medidos.
3. Fluido como estado do loop com transições explícitas e três níveis (fase a decidir) — fecha 4b.
4. Marcadores gráficos (fase a decidir) + máquina de estágios cumulativos (3b/3c).
5. Entrada de magnitude do estímulo (depende da decisão 2) — fecha 3d e dá veículo ao driver do V5.
6. Toon (depois da R7) + validação no S25 — sem isso, nenhum número headless vira semelhança.

---

## Fontes

- Spec: `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` §2.5 (V5), §1.3, §1.4, §1.5,
  §1.6, §5; critérios V5-C1–V5-C12.
- Fase: `DIAGNOSIS_2_2.md`, `DECISIONS_D1_D5.md`, `DECISIONS_N1_N7_P1_P7.md`,
  `r6-logs/R6_IMPLEMENTATION.md`, `r6-logs/REGRESSION_R6.md`,
  `docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md`.
- Checkout (só leitura, HEAD `cded795`): `DynamicInteraction/game/gameplay/sex_positions.gd`,
  `camera_overlay.gd`, `gameplay.gd`, `adult_interaction.gd`, `contact_query.gd`,
  `rig/character_profile.gd`, `mechanics/soft_tissue.gd`,
  `tests/buburosto_postural_fidelity_test.gd`, `tests/adult_position_test.gd`,
  `tests/adult_oral_climax_test.gd`, `tests/piece_contact_test.gd`.
- Medição da alternância (2026-12-06, 840 quadros a 30 fps): spec §2.5.4/§2.5.5/§2.5.7/§2.5.9,
  V5-C11/V5-C12.
