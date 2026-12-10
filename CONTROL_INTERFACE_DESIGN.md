# Desenho de controle e interface — ROSE 1.4.10 (BUBUROSTO)

**Data:** 2026-12-07 · **Status:** desenho (só documento — nenhuma mudança de código, nenhum commit, nenhum push)
**Branch:** `rose/buburosto-phase-2-2-refinement` · **HEAD verificado:** `c06fa03` (N5 item 2, empurrado)
**Base do documento:** código verificado em `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/DynamicInteraction/game` (Godot 4.7.2) e o spec `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`.

## Decisões do dono incorporadas (2026-12-07)

1. **O usuário escolhe as poses e controla tudo** — peça, mãos, e o que mais este documento definir como controle do usuário. O que não estiver decidido (câmera, ritmo) está marcado como pergunta aberta na §7.
2. **Reformulação do menu: REMOVER o botão "Adulto"** (que voltava para o modo não adulto). O produto passa a ser só adulto; otimizar todo o restante do menu.
3. **A divisão de controle:** o que o usuário NÃO controla é a "inteligência" da personagem — as ações dela sobre o próprio corpo e comportamento: sentar, agachar, rebolar, escolher tirar a própria roupa, etc. A personagem tem agência sobre o próprio corpo/comportamento; o usuário tem agência sobre a interação (poses, peça, mãos).
4. **Mecanismo de conversa (proposta do dono, "talvez"):** um mecanismo leve de diálogo/legendas que apresenta as escolhas autônomas dela — a sensação de que ela está escolhendo fazer por conta própria. Restrições de desenho na §5.

### Conflito com a regra da casa — registrar, não contornar

[FATO] As duas cópias de `AGENTS.md` (`~/workspace/rose-1.4.10/AGENTS.md` e `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/AGENTS.md`, seção Arquitetura) dizem: **"Não apagar o botão Adulto. Ele é o único interruptor da peça."**

A decisão 2 do dono (2026-12-07) derruba essa regra. **O documento registra que a regra precisa ser atualizada quando o trabalho do menu for implementado** — a atualização é: "o produto é só adulto; não há modo não adulto e não há botão de modo". **Este documento NÃO propõe restaurar o botão.** A remoção é decisão do dono, não afrouxamento de regra por conveniência de implementação.

### Convenção de marcação

- **[FATO]** — verificado no código (com arquivo:linha) ou no spec (com seção).
- **[PROPOSTA]** — desenho proposto neste documento, a ser confirmado na implementação.
- **[PERGUNTA ABERTA]** — não decidido; vai para a §7 e não é decidido por este documento.
- **[A VERIFICAR]** — afirmação que este documento não conseguiu verificar no código; precisa de leitura antes de implementar.

---

## 1. Estado atual verificado no código

### 1.1 O HUD da interação adulta (`gameplay/adult_interaction.gd`)

[FATO] O HUD é construído em código, não numa cena de UI:

- **Barra "Satisfação"** (`adult_interaction.gd:700–722`): `ProgressBar` 0–100, preenchimento rosa, rótulo "Satisfação". É o medidor do clímax: `satisfaction` acumula por taxa (`:1571`) e a 100 chama `_ejaculate()` (`:1572`, `:1581–1585`, sinal `satisfaction_full`).
- **Barra de profundidade** (`:723–733`): segunda `ProgressBar`, preenchimento laranja, **`visible=false`** — existe, mas está escondida. É feedback da profundidade da peça que hoje não se mostra.
- **Três botões** (`:742–744`, criados por `_hud_button` em `:747–753`, 70×42 px, no canto inferior direito):
  - **"Soltar"** → `toggle_attach()` (`:1190`): solta a peça da câmera (estado DETACHED — a peça pode ser agarrada e movida livremente, ver §1.3).
  - **"Apresentar"** → `cycle_present()` (`:1154`): cicla o modo de apresentação (`present_kind`, `present()` em `:1127`).
  - **"Adulto"** → `set_enabled(not enabled)` (`:758–800`): o interruptor de modo. O texto vira "Normal" quando desligado.
- **`blocks_input`** (`:754–756`): os três botões bloqueiam o toque quando visíveis (o arraste não atravessa o botão).

[FATO] O que o botão "Adulto" faz ao desligar (`set_enabled(false)`, `:760–800`): esconde o pivô da peça, zera **toda** a interação adulta — `satisfaction`, `contact`, `climax`, `climax_age`, `shudder`, `breath`, `oral_follow`, `spread`, `jiggle_phase`, `cum_life`, `auto_near`, `auto_idle`, `auto_nudge`, `auto_lick`, `auto_hold`, `manual_insert`, `auto_insert`, `auto_stroke`, `oral_feed`, `oral_stroke`, `oral_inside`, `oral_gape`, `eye_shut`, `chest_jiggle`, saliva desligada, escalas de peito/pelve restauradas, fluido escondido, peça recolocada na câmera e `Reseta()` (morphs de rosto a zero, `:802–810`). Ou seja: **o modo "Normal" não é um modo de jogo alternativo — é um reset completo da camada adulta.** Removê-lo é remover um caminho de reset, não uma feature jogável. O reset em si (para troca de pose, por exemplo) continua existindo via `Reseta()`/`clear_pose_residual()` — a remoção do botão não apaga o mecanismo de reset, só o interruptor.

### 1.2 O menu (`gameplay/gameplay_ui_controller.gd`)

[FATO] O menu é um `Control` em tela cheia (`hud`, `:76–152`) com:

- **Marca "R O S E"** e **linha de status** (`:87–99`): a linha mostra o estado postural + o número de ações ativas (`refresh_actions`, `:370–383`) + o feedback do tecido quando o modo é tecido (`interaction_mode.mode==1`).
- **Trilho de 4 abas** (`TABS`, `:4`): **"Personagem", "Ações", "Vestuário", "Ajustes"** — botões comutáveis (`toggle_mode`), com ícones.
- **Botão central** (`:106`): "Recentralizar câmera" (44×44 px, canto superior direito).
- **Botão restaurar** (`:108–110`): "Mostrar controles" — aparece só no modo mínimo.
- **Modo mínimo** (`set_minimal`, `:179–189`): esconde trilho, marca e status; mostra só o botão de restaurar. O painel fecha.
- **Stick virtual** (`place_stick`, `:258–271`): joystick de 112 px, só em layout compacto (mobile) e com o painel fechado; move o POV. O knob tem 46 px.
- **Botões laterais "E" / "D"** (`add_side_button`, `:272–279`; `refresh_lock`, `:356–369`): 46×46 px, chamam `game.toggle_contact_lock(index)` — **trava de contato por lado** (esquerda/direita). A cor diz o estado: rosa forte = ocupado (`busy`), rosa claro = armado (`armed`), apagado = livre. Tooltip "Prender/Soltar E/D".
- **Botões de altura "↑" / "↓"** (`add_height_button`, `:282–296`; `refresh_height`, `:317–327`): segurando, movem `game.player.lift` (altura do POV); desabilitam no topo/fundo.
- **Painel** (`:140–152`, `open_tab`, `:162–178`): com cabeçalho, botão de fechar, rolagem vertical; ao abrir, o enquadramento da câmera é deslocado para o painel não cobrir a personagem (`layout`, `:190–256` — `framing.horizontal_share`/`vertical_share`/`scale_factor`).
- **Bloqueio de entrada** (`blocks_input`, `:153–161`): painel, trilho, central, restaurar, botões laterais e de altura bloqueiam o toque.

[FATO] Conteúdo das abas (verificado nos arquivos de vista):

| Aba | Conteúdo (arquivo) |
|---|---|
| **Personagem** | Elenco de personagens (`gameplay/ui/player_options.gd:13` — `ui.sections["Personagem"]` recebe o roster com retrato e botão "Selecionar" + "✓ Em jogo"). Hoje há uma personagem jogável (BUBUROSTO); a Rosé é legada. |
| **Ações** | `gameplay/ui/actions_view.gd` — ver §1.2.1. |
| **Vestuário** | `gameplay/ui/wardrobe_view.gd` — figurinos, camadas, "Só roupa íntima", instruções de arraste do tecido ("Puxe pela borda. Solte para largar o tecido ou toque nele de novo para continuar."), "Ajustar tecido por toque", "Alisar ajustes", "Pano independente", "Restaurar figurino". |
| **Ajustes** | `gameplay/ui/player_options.gd` — seleção de personagem, slider "Sensibilidade da câmera" (0,5–2,0), "Recolher controles", "Restaurar padrões", qualidade de gráficos e de física/tecido. |

#### 1.2.1 A aba "Ações" — o centro do problema deste documento

[FATO] `gameplay/ui/actions_view.gd`:

- **"Posição"** (`:19–35`): botão que abre uma grade com **todas as posições** de `game.positions.list()` — as 10 de `sex_positions.gd` (`ORDER`: `free`, `oral`, `rear`, `chair`, `chair_lean`, `low_front`, `prone`, `stand_lean`, `chest_close`, `surface`). A depreciada ("Sobre superfície (depreciada)") aparece **desabilitada** com tooltip "Posição depreciada — indisponível." (`select_position`, `:72–77`, chama `game.select_position(key)`).
- **"Soltar olhar" / "Voltar ao quadro"** (`:21–24`): `game.toggle_observation()` — solta a câmera da estação (o olhar sai; "A ação continua. Isto só solta ou devolve a câmera.").
- **"Base do corpo"** (`:36–51`): grade com as 9 bases de `action_library.gd` (`BASES`: "Em pé", "Sentada", "Agachada", "Inclinação", "Caminhada", "Personalizada", "Ajoelhada", "Deitada", "De bruços").
- **Editor de postura personalizada** (`:52–71`): "Capturar postura atual" + menu de junta (papéis: `head`, etc.) + 3 sliders — "Inclinar", "Girar", "Dobrar de lado" (±180°, limitados aos limites da junta). Só visível quando a base é "Personalizada" (base 5).
- **"Movimentos"** (`:73–124`): um cartão por ação de `action_library.gd` (`ACTIONS`), cada um com botão de ligar/desligar e, expandido, 3 sliders — **"Ritmo"** (`speed`, 0,1–3×), **"Intensidade"** (`intensity`, 0–100%), **"Amplitude"** (`amplitude`, 0–100%) — mais os interruptores **"Pausar"** e **"Repetir"**. As ações existentes (`action_library.gd:6–11`):
  - "Agachar" (cíclico, pelve, prioridade 80)
  - "Flexão cíclica" (cíclico, pelve/lombar, 50)
  - "Balanço lateral" (cíclico, pelve/peito, 40)
  - "Elevar braços" (complementar, ombros, 30)
  - "Olhar ao redor" (complementar, cabeça, 20)

[FATO] **Isto é o ponto central da reformulação:** hoje o usuário liga/desliga e parametriza movimentos do corpo dela — "Agachar", "Balanço lateral", "Flexão cíclica" — com ritmo, intensidade e amplitude. Pela decisão 3 do dono, esses movimentos são **dela**, não do usuário. Os cartões de "Movimentos" são o que o menu precisa deixar de oferecer como controle do usuário (ver §3).

### 1.3 O arraste — o controle da peça e das mãos (`adult_interaction.gd`)

[FATO] A entrada é traduzida por `gameplay/input_contract.gd`: toque (índice, pixel, fase begin/move/end) e mouse (esquerdo id −1, direito id −4 = câmera, roda = zoom). **"Não lê pressão física do touchscreen"** — o toque não tem força; só posição e duração. O código de arraste usa **um único `touch_id`** por vez.

[FATO] O toque na peça (`:1312–1420`):

1. **`_penis_hit(pixel)`** (`:1312–1316`): o toque acerta a peça se estiver a menos de **34 px** do segmento haste (base→tip) projetado na tela.
2. **`begin_penis_touch(id, pixel)`** (`:1317–1325`): se acertar a peça → `begin_grab`; senão, se ATTACHED → `begin_touch` (agarrar uma parte do corpo).
3. **`begin_touch`** (`:1327–1338`): `part_at(pixel)` identifica a parte tocada (ex.: `breast_l`, `glute_r`); guarda `touch_start`, `touch_axis = _depth_axis()` e `touch_pull = 0`.
4. **`begin_grab`** (`:1339–1358`): agarra a peça; se DETACHED, `grip_active = true` e `grip_pull` nasce da distância à zona.
5. **`drag_penis`** (`:1362–1420`) — o coração do controle:
   - **Peça agarrada, ATTACHED:** o componente do arraste ao longo do eixo (`forward_px = delta.dot(depth_axis)`) vira **profundidade** (`manual_insert_target`, ganho = `_max_insert() / view_h`, onde `view_h` = 22% da altura da viewport, mínimo 90 px). O componente lateral vira **mira** (`aim_target`, ganho `AIM_GAIN`, limitado por `AIM_LIMIT`).
   - **O eixo do arraste:** nas posições com `pose`, é o `touch_axis` **congelado no agarrar**; sem `pose` (oral/rear), é `_depth_axis()` recomputado, com a âncora da R6 parte 5 (recomputada no máximo a cada 60 quadros; se o eixo virar, usa a âncora — o conserto da inversão de entrada, quando a haste girava ~150° na tela e a projeção da ponta cruzava a da base).
   - **Parte do corpo agarrada:** `touch_pull = clamp((pixel − touch_start).length() / 85., 0., 1.)` (`:1397`) — **85 px de arraste = puxão total**.
   - **Peça solta (DETACHED):** `grip_pull` ao longo do eixo + `grip_local` lateral (deslize).
6. **`_drag_part(dt)`** (`:2081–2100`) — o que o arraste numa parte do corpo faz:
   - `opens = clamp(pow(max(touch_pull, .001), .85), 0., 1.)` — a abertura da região.
   - **Seio:** o alvo da mão vai para `anchor − câmera.z × 0,060 × opens + câmera.x × 0,020 × lado × opens`, com `apply_grip("chest", …)` e escala do morph de peito (1 + opens×0,09 em X, 1 + opens×0,14 em Z).
   - **Nádega:** o alvo vai para `anchor + câmera.x × lado × 0,105 × opens − câmera.z × 0,030 × opens`, com `apply_grip(thigh, …)`, força central na pelve de **18 N × opens** e escala do morph de pelve.

[FATO] **Um único gesto faz duas coisas hoje:** o mesmo `touch_pull` que mede o arraste numa parte do corpo alimenta o `opens` (a abertura por lado). E o arraste na peça (profundidade + mira) usa o mesmo dedo e o mesmo eixo de tela. Não há gesto separado para "qual mão, qual lado, quanta força" — a pegada por lado (requisito do dono, 2026-12-06) hoje é: o usuário arrasta a parte do corpo e o `opens` abre aquele lado. As mãos flutuantes do parceiro (N5 item 3, em andamento) e a mão dela como seguidora (N5 item 2, entregue) são seguidoras de alvo — **quem define o alvo é o arraste do usuário** (via `_drag_part`) **ou a pose** (via `procedural_hands`). Não há, hoje, um controle de "escolher a mão".

### 1.4 A câmera (`camera_overlay.gd`, `sex_positions.gd`)

[FATO]

- **Fora da estação:** órbita livre (yaw 26°, pitch 12°, zoom 2,62, distância 4,6).
- **Na estação:** a câmera é calculada a partir do tip — a peça fica cravada no ponto da zona (`sex_positions.gd:5–11`) — e **o jogador só inclina poucos graus** (`STATION_YAW` 14°, `STATION_PITCH_DOWN` 58°, `STATION_PITCH_UP` 12°).
- **"Soltar olhar"** (`observation`): solta a câmera da estação; a ação continua; voltar devolve a câmera.
- **Corte N2** (`sex_positions.gd:37–45`, `:192–221`; `camera_overlay.gd:29–38`): em `rear`, ciclo de **20 s**, corte entre **9 s e 13 s** (4 s), lente a **0,45 m** na frente do rosto, **FOV 55°** (o FOV da estação, 33°, não cabia o rosto). É **corte duro** (a lente salta e volta, sem travelling) e **só de câmera** — o corpo não sente o corte. É o dispositivo do produto para o olhar para trás (~180°, impossível por torção — medido R0: yaw máximo +51,05°).

### 1.5 A escolha de pose (`gameplay/gameplay.gd:176`, `sex_positions.gd`)

[FATO] `select_position(next)` (`gameplay.gd:176–215`): cancela gestos, religa a observação, recoloca a peça se solta (`reattach`), limpa o resíduo da pose (`clear_pose_residual`), `positions.select(next)` (a câmera faz **blend de 2,4 s** até a estação — `BLEND:=2.4`), define a zona (`set_zone(primary)`), seleciona a base (`select_base`) e coloca o suporte da pose (`place_pose_support`). A pose depreciada (`surface`) é recusada aqui e na grade.

[FATO] **Transição entre poses:** a decisão registrada (dono, 2026-12-06) é **fade + recarregar na nova pose** — as mudanças de pose acontecem dentro de fades, como em V1 (todas as mudanças de pose acontecem dentro de fades pretos, T5/T6) e V6 (as 4 fronteiras de segmento são fades para preto). **[A VERIFICAR]** — esta leitura não confirmou onde o fade vive no código (o caminho `select_position` faz blend de câmera, não um fade de tela explícito). Antes de implementar o menu, verificar se o fade existe e onde, ou se a decisão ainda está por implementar.

### 1.6 O que já é automático hoje (a "inteligência" existente)

[FATO] Já existe um sistema de autonomia — não é um plano, é código:

- **`_autonomy(dt)`** (`adult_interaction.gd:2110–2160`): "Iniciativa under-desk. Com a posição oral ativa e o jogador parado, ela procura o tip, lambe de vez em quando e as mãos passam a segurar a haste. O gesto com intensidade corta tudo em poucos décimos."
  - Com o jogador parado e perto (`auto_idle` acumulando, `AUTO_DELAY`/`AUTO_HOLD_TIME`): pequenos avanços de cabeça em direção ao tip (`auto_nudge`, onda curta), lambida ocasional (`auto_lick`, com `AUTO_LICK_GAP`), e as mãos segurando a haste (`auto_hold`).
  - Um gesto com intensidade corta tudo (`push` da velocidade; `grip_active` ou toque impõem `push ≥ 0,85`).
  - `_auto_head` (`:2162–2175`): puxão leve da coroa em direção à boca (0,011×`auto_nudge` + 0,012×`auto_lick`, em comprimentos de perna).
- **`_reactions(dt)`** (`:2240–…`): "Expressões exageradas do contato. A boca acompanha a profundidade real e pulsa no ritmo da sucção; a língua e o olhar crescem com velocidade e barra." Boca por profundidade real + ritmo de sucção; língua por profundidade + velocidade + satisfação; `eye_shut`, sobrancelha, rubor.
- **`_chest_jiggle`** (`:2177–2189`): balanço dos seios seguindo o vaivém e a lambida, composto com repouso, volume do toque e respiração.
- **`_saliva_step`** (`:2191–2208`): saliva entre boca e tip enquanto houver contato oral e movimento.
- **`behavioral_intent.gd`**: "Intenção complementar. Não aplica força e não escreve em ossos. A recusa é um limite de interação, independente da força do jogador." — recusa quando o papel é `head` e (recuperando ou caindo ou sem apoio): `cabeca_sem_apoio`. [FATO] **Já existe um mecanismo de recusa dela** — a personagem já pode dizer não a uma interação (cabeça sem apoio).
- **O corte N2** (§1.4) é automático: o relógio só anda em `rear` e zera ao sair.

[FATO] **O que NÃO existe no código** (conferido por busca — zero ocorrências de `ladder`, `escada`, `reaction_stage`, `expression_stage`):

- Nenhuma **variável de magnitude do estímulo** (comprimento + grossura, dois eixos) — o driver da escada, medido no spec (§2.5.2/§2.5.3). A reação hoje é dirigida por **profundidade + velocidade + satisfação** (`_reactions`), não por magnitude.
- Nenhuma **escada de marcadores** (rubor → língua → corações → suor → sopro) como estágios cumulativos.
- Nenhum **marcador gráfico** (corações, suor, nuvens de sopro) como sistema.
- Nenhum **mecanismo de diálogo/legendas** (nenhuma linha de texto da personagem no código).
- Nenhum **controle de pegada por lado para o usuário** além do arraste na parte + os botões E/D (trava de contato).

---

## 2. Modelo de controle — quem controla o quê

### 2.1 O princípio (decisão do dono, 2026-12-07)

> **O usuário tem agência sobre a interação. A personagem tem agência sobre o próprio corpo e comportamento.**

A fronteira não é "o usuário manda em tudo" nem "a personagem faz o que quer". É:

- **O usuário age SOBRE a interação** — ele escolhe a pose, move a peça, toca e agarra o corpo dela, solta e devolve a câmera, move o POV.
- **A personagem age COM o próprio corpo** — ela senta, agacha, rebola, escolhe tirar a própria roupa, procura o tip, lambe, segura a haste, reage na escada.
- **O toque do usuário no corpo dela é interação, não comando.** Quando o usuário arrasta uma nádega (`touch_pull` → `opens`), ele está tocando e abrindo aquele lado — o corpo responde fisicamente (dent, morph, força). Quando ela agacha ou rebola, é ela que decide mover o próprio corpo. A diferença é: **o usuário não ordena o corpo dela; ele interage com ele.** O precedente no código é `behavioral_intent.gd`: a recusa (`cabeca_sem_apoio`) já é a personagem dizendo não a uma interação — o limite existe; este desenho o estende da cabeça para o corpo inteiro.

### 2.2 O que o usuário controla [FATO hoje / PROPOSTA para o novo]

| Controle | Hoje [FATO] | No novo desenho [PROPOSTA] |
|---|---|---|
| **Pose** | Grade na aba "Ações" (9 jogáveis + 1 depreciada desabilitada) | **Fica.** É o controle principal do usuário. A grade continua — sem a linha depreciada (ver §3). |
| **Peça — profundidade** | Arraste ao longo do eixo da peça na tela (`manual_insert_target`, ganho por 22% da altura da viewport) | **Fica.** O gesto é o mesmo. [PERGUNTA ABERTA Q2] sobre o ritmo. |
| **Peça — mira** | Arraste lateral (`aim_target`, limitado por `AIM_LIMIT`) | **Fica.** |
| **Peça — soltar/agarrar** | Botão "Soltar" (DETACHED) + `grip_pull`/`grip_local` | **Fica.** |
| **Mãos — por lado** | Arraste na parte do corpo (`touch_pull` → `opens` por lado) + botões E/D (trava de contato por lado) | **Fica e ganha nome.** Os botões E/D passam a ser o controle explícito das mãos por lado (ver §2.3). O arraste na parte continua sendo o gesto de abrir/fechar aquele lado. |
| **Câmera** | Órbita livre fora da estação; poucos graus na estação; "Soltar olhar"; "Recentralizar câmera"; sensibilidade em Ajustes | **Fica, com pergunta aberta Q1** (órbita livre na estação ou só os poucos graus?). |
| **POV (movimento/altura)** | Stick virtual (mobile) + botões ↑/↓ (`player.lift`) | **Fica.** É o corpo do POV — o corpo do usuário na cena. |
| **Apresentação** | Botão "Apresentar" (cicla `present_kind`) | **Fica.** |
| **Satisfação (clímax)** | Barra de feedback (não é controle) | **Fica como feedback.** Não vira controle. |
| **Movimentos do corpo dela** | Cartões "Movimentos" (Agachar, Flexão, Balanço, Braços, Olhar) com Ritmo/Intensidade/Amplitude | **Sai do menu do usuário** (ver §3). Viram ações autônomas dela (§2.4). |
| **Base do corpo** | Grade de 9 bases na aba "Ações" | **Sai do topo do menu** — a base vem com a pose; fica só no editor de postura personalizada (§3). |
| **Roupa (vestir/tirar)** | Aba "Vestuário" (figurinos, camadas, "Só roupa íntima", tecido por toque) | **Fica, mas muda de sentido** — ver §2.4: o usuário veste/escolhe o figurino; **tirar a própria roupa é dela** (a ação autônoma de se despir, anunciada pelo mecanismo de conversa, §5). O tecido por toque (puxar a borda) continua sendo interação do usuário com o tecido. |

### 2.3 As mãos — o controle por lado

[FATO] O requisito do dono (2026-12-06): **pegar em cada nádega/seio separadamente (esquerda e direita) e abrir/fechar mais.** O estado do trabalho (N5, re-escopo):

- **Item 1 (entregue, `102397e`):** driver analítico de pressão por lado + morphs por lado — a entrada de pressão/shear por lado existe.
- **Item 2 (entregue, `c06fa03`):** a mão dela como seguidora de alvo — ids fixos por lado, grip oral de uma mão (L do jogo, curl 0,82 — a "mão direita dela" do V7 é a mão L do jogo, porque a nomeação `_l`/`_r` do jogo é espelhada vs o esqueleto; o lado em V7 inverte entre enquadramentos, não é requisito estável).
- **Item 3 (em andamento):** as mãos flutuantes do parceiro via `procedural_hands` + o driver — primeiro uso: o titjob do V11 (uma mão por seio, pegada fixa).

[PROPOSTA] O controle das mãos no novo desenho:

- **As mãos do parceiro (flutuantes, POV):** o usuário as posiciona **arrastando a parte do corpo** — o gesto de hoje (`touch_pull` → `opens`) passa a mover explicitamente a mão flutuante daquele lado para aquele ponto, com a pegada fixa (modo fixação do V11: a mão não abre/fecha com o ciclo). Os botões **E/D** passam a ser o controle explícito por lado: tocar E/D **prende/solta a mão daquele lado** (a trava de contato que já existe, com a cor dizendo o estado). Um lado pode estar preso enquanto o outro está solto — é a pegada por lado, como controle.
- **A mão dela:** ela é seguidora de alvo (item 2) — o alvo é da pose ou da autonomia dela (ela segura a haste em oral por iniciativa própria, `_autonomy`/`auto_hold`). O usuário **não** posiciona a mão dela. A mão dela é dela.
- **Abrir/fechar mais:** o arraste na parte (85 px = puxão total hoje) é o gesto de abrir/fechar aquele lado; a força do `opens` (hoje `pow(touch_pull, .85)`) é o quanto aquele lado abre. [PERGUNTA ABERTA Q8] — o gesto de tapa (impulso) é outra coisa (ver §2.5).

### 2.4 O que a personagem controla (a "inteligência")

[FATO] A decisão do dono lista: **sentar, agachar, rebolar, escolher tirar a própria roupa, etc.** — "as ações dela sobre o próprio corpo e comportamento". No desenho:

- **Movimentos cíclicos do corpo:** agachar, balanço lateral (rebolar), flexão — hoje cartões do usuário; passam a ser **ações autônomas**, dirigidas pelo mesmo sistema que dirige a escada (magnitude do estímulo + intensidade acumulada). Ela agacha/rebola mais quando a intensidade sobe; não quando o usuário aperta um botão.
- **Sentar:** a transição para sentada (e entre bases, no geral) é dela — o usuário escolhe a **pose** (o destino), ela executa a **transição corporal** (o como). A pose é o pedido; o sentar é a execução dela.
- **Tirar a própria roupa:** ela escolhe despir-se — a ação autônoma é anunciada pelo mecanismo de conversa (§5: ela diz que vai tirar, e tira). O usuário não a despe por botão. O que o usuário faz em "Vestuário" é **escolher o figurino** (o que ela veste) e interagir com o tecido (puxar a borda — interação com o tecido, não comando de despir).
- **A iniciativa oral:** já existe (`_autonomy`, §1.6) — ela procura o tip, lambe, segura a haste quando o jogador está parado. Este desenho a mantém e a estende: a iniciativa dela é o modelo geral da autonomia, não um caso especial da oral.
- **A reação (escada):** os estágios (rubor → língua → corações → suor → sopro) são dela — dirigidos por magnitude + intensidade acumulada, não pelo tempo e não pelo fluido (o canal de expressão NÃO é chaveado pelo evento de fluido — spec §2.5.2/§2.5.3, §1.4.1: "não há reação ao fluido em nenhum vídeo").
- **A recusa:** já existe (`behavioral_intent.gd`, `cabeca_sem_apoio`). O desenho estende o princípio: ela pode recusar uma interação que o corpo não sustenta — e o mecanismo de conversa (§5) é o que torna a recusa (e a escolha) legível, em vez de silenciosa.

### 2.4.1 Ações autônomas dela, por pose (`SIMILARITY.md` §10)

As ações autônomas dela são especificadas **pela pose em que aparecem no vídeo** — cada uma com seu gatilho. Uma ação só conta como implementada quando funciona bem naquela pose específica, medida contra o vídeo:

- **Olhar para trás em `rear`:** ação autônoma dela, recorrente (janelas, não gatilhada por evento). Dirigida pela intensidade acumulada; o tronco torce junto com a cabeça (forma ~135° cabeça+tronco).
- **Pegada oral em `low_front`:** ação autônoma dela; a mão entra quando a peça se alinha e não solta mais; o deslizamento é próprio (~1,5–1,8 s), independente do ciclo. **Destaque — ela tem de conseguir segurar a peça naturalmente, sem bug.** Hoje isso não ocorre nem de perto: a mão dela para na bochecha/cabelo, não alcança a peça, ou atravessa sem segurar. Quando a mão dela vai para a peça, ela tem de chegar, fechar ao redor dela e segurar de forma natural, sem bug — sem isso, nenhuma ação com a mão dela funciona.
- **Mão do parceiro na cabeça:** ação do parceiro (jogador), não dela — chega e fica, viaja com a cabeça; é a forma F3 (`docs/AFFORDANCES.md`).
- **`Titjob` em `chest_close`:** ação do parceiro (mãos flutuantes) + ciclo da peça; as mãos dela ficam como pose.
- **Auto-despir:** ação autônoma dela, anunciada pela conversa (§4.3) antes de executar; o mecanismo de roupa executa.
- **Pausa pré-clímax:** ação dela (a cabeça para), dirigida pelo ciclo de satisfação — é o marcador do clímax, não o fluido.

Cada ação, ao ser disparada, pode emitir sua fala de anúncio (§4.3) **antes** de executar. Nenhuma fala promete o que a física não entrega.

**Depois dos 70% — o diálogo decide as ações espontaneamente.** O diálogo (§4–§5) é o mecanismo pelo qual ela anuncia e escolhe — mas a escolha espontânea de quais ações executar, por ela mesma, é trabalho para depois de passarmos dos 70% de semelhança. Antes disso, as ações são implementadas por pose (`SIMILARITY.md` §10) e dirigidas pela intensidade/magnitude; a decisão espontânea dela sobre o que fazer vem depois, quando o corpo, as poses e o toque já estiverem certos.

### 2.5 O que é automático (nem usuário, nem personagem)

[FATO] Nem tudo precisa de um dono. O que é automático hoje e continua:

- **A física:** assentamento da pose, contato, dent, morphs, tecido — o motor (`Active Body`) é a única autoridade motora do corpo (regra da casa).
- **O ciclo do loop:** avanço/recuo do quadril, o ritmo do loop — [PERGUNTA ABERTA Q2] sobre quem define o ritmo.
- **O corte N2:** o relógio do corte (20 s, 9–13 s) é automático; o usuário não o dispara.
- **O fluido como estado do loop:** aparecimento, persistência e limpeza como transições explícitas (spec §2.5.4, [HIPÓTESE]) — o fluido é estado de superfície, não ação de ninguém.
- **A transição de pose:** fade + recarregar (decisão registrada) — o dispositivo de transição é automático; o usuário escolhe o destino.
- **A satisfação:** acumula por taxa e dispara o clímax a 100 — é medição, não decisão.

### 2.6 O tapa — gesto pendente de referência

[FATO] Pergunta de Lucas (2026-12-07, registrada em `MEMORY.md`): a ação de **tapa do jogador na bunda da personagem** — **NÃO está nos 12 vídeos documentados** (conferido no spec: só "mãos espalmadas no lençol", V4, que não é tapa). Aguardando ele dizer qual vídeo/tipo; se enviar, o vídeo recebe o mesmo tratamento (análise, medição, spec).

[PROPOSTA] Se a referência chegar, o tapa é um **gesto do usuário** (não uma ação dela): um canal de **impulso** — diferente do dent de pressão sustentada — gesto de golpe + impulso de contato + resposta do tecido + reação. Ou seja: o tapa entra no modelo como um gesto de impulso do usuário sobre o corpo dela, com a reação dela (escada) como consequência, não como comando. **[PERGUNTA ABERTA Q8]** — depende da referência que o dono enviar.

---

## 3. Reformulação do menu

### 3.1 O que sai

| Item | Onde está hoje | Por que sai | Para onde vai |
|---|---|---|---|
| **Botão "Adulto"** | HUD, `adult_interaction.gd:744` | Decisão 2 do dono: o produto passa a ser só adulto. O modo "Normal" é um reset completo da camada adulta, não um modo jogável (§1.1). | Sai. O `enabled` passa a ser sempre verdadeiro; o caminho de reset (`set_enabled(false)`) é removido junto com o botão. A regra da casa é atualizada (ver §3.4). |
| **Cartões "Movimentos" — Agachar, Flexão cíclica, Balanço lateral** | Aba "Ações", `actions_view.gd:73–124` | Decisão 3: agachar/rebolar são dela. O usuário não ordena o corpo dela. | Viram ações autônomas dela (§2.4), dirigidas por magnitude + intensidade. Os sliders de Ritmo/Intensidade/Amplitude desses cartões saem junto. |
| **Cartões "Movimentos" — Elevar braços, Olhar ao redor** | Aba "Ações" | [PROPOSTA] Consistência: braços e cabeça são corpo dela. O olhar é coberto pelo corte N2. | Viram ações autônomas/complementares dela. **[PERGUNTA ABERTA Q7]** — o dono pode vetar e mantê-los como controles do usuário. |
| **Grade "Base do corpo" (topo do menu)** | Aba "Ações", `actions_view.gd:36–51` | A base vem com a pose que o usuário escolhe. Escolher a base separada é um nível abaixo da pose — é autoria de pose, não escolha de pose. | Fica **só** no editor de postura personalizada (base "Personalizada"), onde pertence. |
| **Aba "Personagem" (como aba própria)** | Trilho, `gameplay_ui_controller.gd:4` | [PROPOSTA] Há uma personagem jogável. Uma aba só para o elenco é um nível de menu para uma escolha que não existe. | O elenco (retrato + "✓ Em jogo") move-se para "Ajustes". O trilho fica com 3 abas. **[PERGUNTA ABERTA Q5]**. |
| **Linha "Sobre superfície (depreciada)"** | Grade de posições, `actions_view.gd:29–33` | Já está desabilitada (D5). Na reconstrução do menu, a linha some — a posição continua depreciada nos dados (`sex_positions.gd`, `deprecated:true`), só não renderiza. | Sai da grade. O registro histórico permanece no código. |

### 3.2 O que fica

- **Botões do HUD:** "Soltar" (soltar/agarrar a peça) e "Apresentar" (ciclar apresentação). **Ficam** — são controles de interação, não de modo.
- **Barra "Satisfação":** **fica** como feedback (o medidor do clímax). A barra de profundidade continua escondida — [PERGUNTA ABERTA Q6].
- **Botões laterais E/D:** **ficam** — e ganham nome: são o controle explícito das mãos por lado (prender/soltar aquele lado, §2.3).
- **Botões de altura ↑/↓ e stick virtual:** **ficam** — são o corpo do POV (o corpo do usuário na cena).
- **Botão "Recentralizar câmera" e "Soltar olhar":** **ficam** — câmera é do usuário.
- **Grade de posições:** **fica** — é o controle principal do usuário. Sem a linha depreciada.
- **Editor de postura personalizada:** **fica** — "Capturar postura atual" + menu de junta + 3 sliders. É autoria de pose (o usuário autorando uma pose personalizada), não comando do corpo dela em tempo real.
- **Aba "Vestuário":** **fica** — figurinos, camadas, tecido por toque. Com o sentido ajustado (§2.2): vestir/escolher é do usuário; despir-se é dela.
- **Aba "Ajustes":** **fica** — sensibilidade da câmera, qualidade, padrões — e **ganha o interruptor do diálogo** (§5.5).

### 3.3 O que é otimizado (a nova estrutura)

[PROPOSTA] O trilho passa de 4 abas para **3 abas** (se Q5 confirmar): **"Ações", "Vestuário", "Ajustes"**.

A aba **"Ações"** é reorganizada na ordem em que o usuário usa:

1. **Poses** — a grade de posições (o controle principal, em primeiro lugar). O botão "Posição desejada · <nome>" continua mostrando a pose atual.
2. **Mãos** — [PROPOSTA] uma seção nova, curta: os botões E/D (prender/soltar por lado) com o estado de cada lado (a cor que já existe em `refresh_lock`) e o gesto de arraste explicado numa linha ("Arraste sobre o seio/nádega para abrir/fechar aquele lado"). Não é um painel novo de controles — é o controle por lado tornado explícito, porque hoje ele está escondido (o arraste na parte + dois botões sem rótulo de seção).
3. **Câmera** — "Soltar olhar" / "Voltar ao quadro" + "Recentralizar câmera" (hoje o recentralizar está fora do painel, no canto; [PROPOSTA] duplicá-lo aqui dentro do painel, para o usuário não precisar fechar o painel para recentralizar).
4. **Postura personalizada** — "Base do corpo" + editor de juntas (hoje espalhados; [PROPOSTA] agrupados numa seção só, dobrada por padrão).

O que é otimizado no comportamento do menu (não só na estrutura):

- **O painel não cobre a personagem à toa:** o deslocamento de enquadramento (`layout`, `framing.*_share`) já existe — [PROPOSTA] manter, e fechar o painel automaticamente ao escolher uma pose (hoje `select_position` já esconde a grade, mas o painel fica aberto; fechar o painel inteiro ao escolher a pose devolve a tela à cena).
- **A linha de status ganha o estágio da escada:** [PROPOSTA] a linha de status (`refresh_actions`) passa a mostrar também o estágio atual da escada de reação (ex.: "rubor · língua") — como **feedback**, não como controle. O usuário vê em que estágio ela está; não o escolhe.
- **Modo mínimo continua:** esconder tudo e mostrar só "Mostrar controles" — é o modo de assistir, e continua existindo.

### 3.4 A regra da casa a atualizar

[FATO] Quando o trabalho do menu for implementado, **atualizar as duas cópias de `AGENTS.md`** (workspace e checkout), seção Arquitetura, de:

> "Não apagar o botão Adulto. Ele é o único interruptor da peça."

para (proposta de texto):

> "O produto é só adulto; não há modo não adulto e não há botão de modo. A camada adulta não tem interruptor de interface."

E remover, no mesmo trabalho, o caminho `set_enabled(false)` e o rótulo "Normal" — não deixar código morto de um modo que não existe mais. **Não restaurar o botão em nenhum outro lugar do menu.**

---

## 4. O mecanismo de conversa — desenho

### 4.1 O que é (e o que não é)

[PROPOSTA] Um mecanismo **leve** de diálogo/legendas que apresenta as escolhas autônomas dela — a sensação de que ela está escolhendo fazer por conta própria. Duas superfícies, tiradas dos precedentes dos vídeos:

| Superfície | Precedente [FATO] | Uso no produto [PROPOSTA] |
|---|---|---|
| **Legenda** (linha de texto na parte inferior da tela, sobre a cena) | V6 segmento B: legendas em inglês na parte inferior, diálogo contínuo (só "That thing might bring your grades up…" foi lido, ~158–162 s; o restante é [NÃO OBSERVÁVEL] — spec §2.6.2) | Falas dentro do loop — as escolhas autônomas dela no meio da ação. |
| **Cartão sobre preto** (texto em tela cheia, sobre fundo preto) | V10: cartões de diálogo sobre preto — abertura ("HEY, HURRY UP." / "TAKE IT OUT ALREADY."), meio ("NOT YET..." / "WE'RE JUST GETTING STARTED ♥", marcando a mudança de tamanho), encerramento ("TESTING COMPLETE." / "RESULTS ARE... INCONCLUSIVE."), continuação ("...FURTHER TESTING REQUIRED ♥" / "I'LL SEE YOU TOMORROW") — spec §2.10.2. Os cartões são a máquina de estados do vídeo. | Falas nas transições de estado — abertura, mudança de magnitude, pós-clímax (permanência P-1 (b)). Os cartões do V10 são o precedente do dispositivo de transição do produto (o fade). |

**O que não é:** não é um chatbot livre. Não há entrada de texto do usuário, não há negociação, não há promessa do que a física não entrega, não há resposta a perguntas. As falas são **autoria** (uma tabela pequena, por estágio e por ação), não geração.

### 4.2 Quando ela fala

[PROPOSTA] Ela fala em quatro momentos — todos dirigidos pelo mesmo sistema que dirige a escada (magnitude do estímulo + intensidade acumulada), nunca por um relógio solto:

1. **Na entrada de um estágio da escada.** Cada marcador novo (língua → corações → suor → sopro) pode trazer uma fala — no máximo **uma por estágio**, na entrada do estágio. A fala marca o estágio, como os corações marcam T3 no V5 (a partir de ~33 s).
2. **Antes de uma ação autônoma.** Ela **anuncia e depois faz** — a fala precede a ação por um batimento curto, para o usuário ver a escolha e depois a ação. É o coração do mecanismo: a sensação de que ela escolheu. Ações: sentar, agachar, rebolar, tirar a própria roupa.
3. **Na mudança de magnitude.** Como os cartões do meio do V10 marcam a mudança de tamanho ("NOT YET..." / "WE'RE JUST GETTING STARTED ♥"), uma fala marca o degrau de tamanho (a peça cresceu; a escada subiu). [FATO] No V5, a reação escala com o tamanho medido pela régua (R0 ~40% → R1 ~65% → R2 ~100%) — a fala marca o degrau, não o tempo.
4. **No estado pós-clímax.** P-1 (b) é permanência no estado pós-clímax — uma fala marca a permanência ("fica", em vez de levantar/limpar). É o equivalente do cartão de encerramento do V10, sem fechar o arco (o V10 termina em "I'LL SEE YOU TOMORROW" — continuação marcada, não arco fechado).
5. **Quando o usuário a move com o agarramento.** [IDEIA DO DONO, 2026-12-07] Quando o usuário agarra e move ela (o agarramento por lado) de um jeito que parece estar tentando deixá-la numa determinada posição, ela **pergunta** se quer que ela fique naquela posição. Se o usuário aceitar, ocorre a transição normal com o fade — o mesmo mecanismo de transição por fade + recarregar (§1.5). Ver §4.6.

### 4.3 Sobre o quê ela fala — a tabela

[PROPOSTA] A tabela de falas é **autoria por estágio e por ação**, não texto livre. Estrutura proposta (os textos são [PROPOSTA] — exemplos, não texto final; o texto final é um passo de autoria separado, pergunta Q10):

| Gatilho (driver) | Superfície | Exemplo de fala [PROPOSTA] | O que acontece depois |
|---|---|---|---|
| Entrada no estágio "língua" (escada) | Legenda | "Tá ficando bom…" | A escada continua; nada muda no comportamento. |
| Entrada no estágio "corações" (escada) | Legenda | "Não para…" | Idem. |
| Entrada no estágio "suor" (escada) | Legenda | "Tô suando…" | Idem. |
| Antes de sentar | Legenda | "Vou sentar." | Ela senta (a transição corporal é dela). |
| Antes de agachar | Legenda | "Vou agachar." | Ela agacha. |
| Antes de rebolar | Legenda | "Olha…" | Ela rebola (balanço lateral). |
| Antes de tirar a própria roupa | Legenda | "Vou tirar isso." | Ela tira a peça (a ação de despir é dela; o mecanismo de roupa executa). |
| Degrau de magnitude (a peça cresceu) | Cartão sobre preto (na transição) | "Maior…" | A escada sobe um degrau; o loop continua. |
| Pós-clímax (permanência P-1 (b)) | Cartão sobre preto | "Fica assim…" | Ela permanece no estado pós-clímax; não levanta, não limpa. |
| Oferta de pose (agarramento sugere uma posição) | Legenda + escolha | "Quer que eu fique assim?" | Se aceitar: transição normal com o fade (§4.6). Se recusar/não responder: nada muda, ela volta ao que estava fazendo. |

Regras da tabela:

- **A fala e a ação partilham o mesmo gatilho.** A fala é emitida pelo gatilho da ação, não o contrário: se a ação não acontecer (a autonomia foi cortada por um gesto com intensidade, como já acontece em `_autonomy`), **a fala não dispara**. Nenhuma fala promete o que a física não entrega.
- **Uma fala por gatilho, no máximo.** Sem repetição no mesmo estágio, sem fila de falas. Se dois gatilhos caírem juntos, o mais recente vence e o outro é descartado (não enfileirado).
- **Curtas.** Uma linha, no máximo duas. Legenda: uma linha. Cartão: no máximo duas linhas.
- **Negociação com afeto.** A negociação existe — mas só quando a personagem já tem bastante afeto na barra (§6.3). Com afeto alto, ela pergunta e oferece (a oferta de pose, §4.6); o usuário aceita ou recusa. Com afeto baixo, ela não negocia: anuncia e faz, ou recusa em silêncio. Nenhuma fala promete o que a física não entrega ("vou fazer X" só se X for a ação que o gatilho dispara a seguir). [DECISÃO DO DONO, 2026-12-07 — revisa a regra anterior "Sem negociação": a negociação existe, e é o afeto que a destrava.]

### 4.4 Como se liga à escada e às ações autônomas

[PROPOSTA] O mecanismo de conversa **não tem driver próprio**. Ele lê o mesmo sistema que a fase de features vai construir (variável de magnitude do estímulo + escada de reações + marcadores P-5):

- O **driver da escada** (magnitude, dois eixos: comprimento + grossura — spec §2.5.2/§2.5.11) é a entrada. Quando a magnitude cruza um degrau, a escada avança um estágio — e o estágio novo pode emitir a sua fala.
- As **ações autônomas** (sentar, agachar, rebolar, despir) são dirigidas por magnitude + intensidade acumulada — e cada ação, ao ser disparada, emite a sua fala de anúncio **antes** de executar (um batimento curto de antecedência, para o anúncio preceder visivelmente a ação).
- A **recusa** (`behavioral_intent.gd`) também pode falar — [PROPOSTA] uma fala curta de recusa quando a interação é recusada (cabeça sem apoio, hoje silenciosa). É o mesmo princípio: a escolha dela tornada legível. **[PERGUNTA ABERTA Q10]** — se a recusa fala ou continua silenciosa.

[FATO] O que o mecanismo **não** faz: ele não é chaveado pelo evento de fluido (spec §1.4.1: "não há reação ao fluido em nenhum vídeo" — a expressão não muda no onset do fluido). Nenhuma fala marca o fluido. O fluido é estado de superfície, não evento de diálogo.

### 4.5 Como se desliga

[PROPOSTA]

- **Interruptor em "Ajustes":** "Diálogo da personagem" (liga/desliga). Desligado: nenhuma legenda e nenhum cartão de diálogo aparece; a escada, os marcadores e as ações autônomas continuam exatamente iguais — o diálogo é só a camada de texto sobre o sistema, nunca o sistema.
- **Nunca bloqueia entrada e nunca pausa o loop.** As legendas são sobre a cena; os cartões sobre preto só aparecem nas transições de estado (abertura, degrau de magnitude, pós-clímax) — nunca no meio do loop.
- **Padrão:** ligado. **[PERGUNTA ABERTA Q4]**.
- **Idioma:** [PROPOSTA] pt-BR — a língua da interface (as abas são "Personagem", "Ações", "Vestuário", "Ajustes"; os botões são "Soltar", "Apresentar"). Os precedentes dos vídeos são em inglês (cartões do V10, legendas do V6), mas a interface do produto é pt-BR. **[PERGUNTA ABERTA Q3]**.

### 4.6 A oferta de pose — o menu fica menos necessário

[IDEIA DO DONO, 2026-12-07] No futuro, com os diálogos, o menu nem será tão necessário para escolher pose. O mecanismo:

- **Gatilho:** o usuário agarra e move ela (o agarramento por lado — nádega, seio, quadril) de um jeito que parece estar tentando deixá-la numa determinada posição. O sistema lê a direção/forma do movimento e infere a posição-alvo pretendida (trabalho novo: detecção de intenção de pose a partir do agarramento — o que conta como "parece que está tentando deixar ela dessa forma" é critério a definir na implementação).
- **A oferta:** ela pergunta, por legenda, se quer que ela fique naquela posição (exemplo: "Quer que eu fique assim?"). **A oferta só acontece quando a personagem já tem bastante afeto na barra** (§6.3) — a negociação é destravada pelo afeto [DECISÃO DO DONO, 2026-12-07]. Com afeto baixo, ela não negocia: o agarramento continua valendo como interação, sem oferta de pose. O limiar de afeto que destrava a oferta é um número a fixar (parte da escada de intimidade, §6.3).
- **Se aceitar:** ocorre a transição normal com o fade — o mesmo mecanismo de transição por fade + recarregar (§1.5, baseado no V1). Nada de novo no mecanismo de transição; o novo é só o gatilho (o diálogo) que dispara a escolha.
- **Se recusar ou não responder:** nada muda; ela volta ao que estava fazendo (o agarramento continua valendo como interação, sem trocar de pose).
- **Consequência:** a escolha de pose passa a acontecer pelo diálogo (ela oferece, o usuário aceita), não pelo menu. O menu continua existindo para o resto (Ajustes, Personagem, Vestuário, as ações que não são pose), mas a troca de pose deixa de depender dele. Isso resolve parte da insatisfação com o menu (§3): em vez de melhorar o menu para escolher pose, a escolha sai do menu.

Dependências: o agarramento por lado (já existe, rodada 4 — raio 26 px, pressão por lado), a detecção de intenção de pose (nova), o mecanismo de conversa (§4) e a transição por fade (já existe).

---

## 5. Sequenciamento proposto

[PROPOSTA] O trabalho do menu + conversa é um item próprio, na **fase de features pós-R7** — junto com a variável de magnitude + escada de reações + marcadores P-5 (§2.5.2/§2.5.3) e o fluido como estado do loop. Motivo: o mecanismo de conversa **lê** o sistema da escada; não faz sentido construir a camada de texto antes do sistema que a alimenta. E a reformulação do menu mexe no HUD (`adult_interaction.gd`) e no controlador de UI — o mesmo código que a fase de features vai tocar para a escada.

Ordem dentro do item (proposta):

1. Remover o botão "Adulto" + o modo não adulto + atualizar as duas cópias de `AGENTS.md` (§3.4).
2. Reorganizar a aba "Ações" (sair os cartões de movimento e a grade de base; entrar a seção "Mãos"; fechar o painel ao escolher a pose).
3. Construir a escada (magnitude + estágios + marcadores) — item da fase de features, pré-requisito do §4.
4. Construir o mecanismo de conversa sobre a escada (tabela de falas + legendas + cartões + interruptor em Ajustes).
5. Validar no S25 (o menu e o diálogo são interface — a validação é no aparelho, não no headless).

**[PERGUNTA ABERTA Q9]** — o dono confirma o sequenciamento (pós-R7, com a fase de features) ou quer o menu antes?

---

## 6. Jogabilidade — conversa com recompensa sexual

[Proposta do dono, 2026-12-07, aprovada por ele para ser escrita. A jogabilidade é o desenho do *loop* do produto — o que o jogador faz, sessão a sessão — e não um modo novo: ela usa os sistemas que este documento já desenha (o mecanismo de conversa §4, a escada §2.5.2/§2.5.3, o controle por lado §2.3, o menu §3).]

### 6.1 O loop — a conversa é o núcleo

[PROPOSTA] O loop é:

1. **Conversar** — o jogador conversa com a personagem (o mecanismo da §4: legendas no loop, cartões nas transições). As falas dela apresentam as escolhas autônomas dela.
2. **Ela escolhe** — com as escolhas certas do jogador, ela faz o V12: abre o onesie sozinha (a ação é dela, agência dela — §2.4). O V12 é o primeiro degrau da progressão porque é a escolha dela mais legível nos vídeos (ver §6.2.2).
3. **O jogador age** — ela fica olhando para ele; ele agarra os seios dela e começa a mexer (o gesto de arraste por lado, §1.3/§2.3) — e isso pode virar um titjob (V11).
4. **Afeição** — no final, o jogador ganha pontos de afeição (ver §6.3).
5. **Desbloqueio** — a afeição desbloqueia outras posições em outros dias (ver §6.2).

[PROPOSTA] A conversa é o núcleo, não um enfeite: sem a conversa, não há V12 (a escolha dela é anunciada e executada pela conversa, §4.2); sem a ação do jogador, não há titjob; sem a afeição, não há o dia seguinte. Cada degrau do loop depende do anterior — é isso que faz o jogo ser jogo, e não uma sequência de poses livres.

### 6.2 A sequência de dias proposta

[PROPOSTA] Em ordem de intimidade crescente (a mesma escalada dos vídeos — a escada do V5, os degraus de tamanho do V10). Os três dias abaixo são os três primeiros degraus; a progressão **continua depois do dia 3** (novas posições, novos dias) — [DECIDIDO 2026-12-07, Q11].

| Dia | O que acontece | Base no vídeo [FATO] | O que é invenção de jogo |
|---|---|---|---|
| **Dia 1** | Conversa → ela faz o V12 (abre o onesie sozinha) → o jogador agarra os seios e mexe → titjob (V11) | V12: ela abre o onesie sozinha, com a mão esquerda no zíper; rosto em 3 estágios, snap dos olhos em 1,67 s olhando para a câmera (spec §2.12). V11: titjob ~1,15 Hz, mãos flutuantes uma por seio, pegada fixa (spec §2.11). | A ligação V12 → titjob (no V12 não há peça nem parceiro; o titjob é o V11, outro vídeo). A janela de ação (ver §6.2.1). |
| **Dia 2** | Conversas → blowjob (oral) | V10: as conversas (cartões) marcam a mudança de tamanho e o arco do teste; a oral é a pose do vídeo (spec §2.10). A oral já existe como pose (`sex_positions.gd:17`, `oral`, base 6). | A progressão por dia e por afeição (o V10 não tem dias nem afeição). |
| **Dia 3** | Com afeição acumulada suficiente, uma conversa → prone (ou outra coisa do tipo) | V4: prone, as mãos do parceiro segurando quadril/nádegas (spec §2.4). A prone já existe como pose (`sex_positions.gd:29`, `prone`, base 8). | A condição de afeição e o dia 3 como degrau (o V4 não tem pré-requisito). |

#### 6.2.1 A janela — "se não fizer nada, ela fecha de volta"

[FATO] No V12, **ela não fecha de volta**: o arquivo termina aberto, sem fade, e o reinício volta ao estado fechado por corte seco (spec §2.12, linha do tempo: "fim (3,90 s) | O arquivo termina aberto, sem fade; o reinício volta ao estado fechado (f1) por corte seco"). O onesie nunca fecha dentro do arquivo.

[INVENÇÃO DE JOGO] O "fecha de volta" é invenção do jogo: depois que ela abre (escolha dela), o jogador tem uma **janela** para agir (agarrar os seios e mexer). Se ele não fizer nada, ela fecha de volta — e o fechamento é **também uma escolha dela** (agência dela, §2.4): o mecanismo de conversa anuncia ("vou fechar", ver §4.2 — anuncia e depois faz) e ela fecha. É o batimento de "use ou perca" que faz a inação ter consequência. [DECIDIDO 2026-12-07, Q14] Depois da janela falhada, o jogador pode tentar de novo **quanto quiser** — no mesmo dia, quantas vezes quiser. A janela é um batimento da sessão, não uma porta que se fecha por um dia.

#### 6.2.2 Por que o V12 primeiro

[FATO] O V12 é o degrau certo para o dia 1 por três motivos medidos:

- É **a escolha dela mais legível**: ela abre o onesie sozinha, com a própria mão esquerda (a direita fica parada ao lado do corpo o clipe inteiro), e o rosto tem 3 estágios (semicerrado → fechado → olhos bem abertos na câmera em 1,67 s) — a decisão dela é visível quadro a quadro (spec §2.12.2, §2.12.5).
- É **de baixa intensidade**: não há peça, não há fluido, não há parceiro (spec §2.12.6) — é o degrau de entrada da escalada, antes do titjob (V11, com peça) e da oral (V10).
- É **curto e completo**: 3,9 s, um gesto, uma revelação — o loop cabe numa sessão curta, e o "pop" (1,50–1,57 s) + "squash" (1,60–1,63 s) + snap do rosto (1,67 s) são os três batimentos do degrau.

### 6.3 O sistema de afeição

[PROPOSTA] A afeição é um recurso visível e justo:

- **Visível:** o jogador vê o que ganha afeição e quais são os limiares. O que ganha afeição: as escolhas certas na conversa (a fala certa no momento certo) e as ações certas depois (agarrar + mexer no titjob). O que o jogador vê: **uma barra** — [DECIDIDO 2026-12-07, Q15]. A proposta deste documento é a linha de status (§3.3), que já vai mostrar o estágio da escada — a afeição vive ali, como feedback, não como controle.
- **Única e com decaimento:** a afeição é **um número único** (a afeição dela, não uma por pose) — [DECIDIDO 2026-12-07, Q12] — e **pode decair** — [DECIDIDO 2026-12-07, Q13]. O decaimento é o preço da ausência: se o jogador não joga, a afeição cai. O ritmo do decaimento é detalhe de implementação, não decidido aqui.
- **Escada de intimidade:** os desbloqueios são ordenados por intimidade e gated por afeição — [DECIDIDO 2026-12-07, Q16]. Exemplos do dono: o handjob precisa de **menos** afeição que o blowjob; o sexo protegido precisa de **menos** afeição que o sexo desprotegido. Os limiares numéricos de cada degrau ainda não foram fixados.
- **Justo:** as "escolhas certas" têm de ser **aprendíveis**. A conversa não pode ser um jogo de adivinhação: a expressão dela e o estágio da escada **telegrafam** o caminho certo (o rosto em 3 estágios do V12 é o precedente: o jogador lê no rosto dela que a revelação está a acontecer). Uma escolha errada não é um beco sem saída — é um degrau perdido (ela fecha de volta, §6.2.1), não um game over.
- **Persistente:** a afeição persiste entre sessões. O que isso exige: um save com **afeição + posições desbloqueadas + contador de dias**.

[FATO] O que existe hoje de persistência no código (conferido em `gameplay/`):

- `gameplay.gd:58,82` — `preferences` (`ConfigFile`, `PREF_PATH`): guarda a **personagem** escolhida (`player.character`), o **figurino** (`cloth.outfit`, `camadas`, `accessory`) e (via Ajustes) sensibilidade da câmera e qualidade.
- `gameplay/customization_manager.gd` — perfis de músculo (`user://gameplay_muscles.cfg`): guarda posturas/músculos personalizados.
- **O que falta (zero ocorrências de `affection`, `unlock`, `progression` em `gameplay/`):** não existe afeição, não existem posições desbloqueadas, não existe contador de dias, não existe sistema de progressão. O save de progressão é trabalho novo — e é o pré-requisito da jogabilidade (sem ele, a afeição morre com a sessão).

### 6.4 A tensão resolvida — as poses trancadas

[FATO] A progressão tranca as poses, e a decisão do dono (2026-12-07, §0.1) era "o usuário escolhe as poses". As duas são compatíveis assim:

[PROPOSTA] **O menu mostra as poses trancadas como trancadas.** A grade de posições (§3.2) continua sendo o controle principal do usuário — mas as posições ainda não desbloqueadas aparecem **desabilitadas, com o que falta para desbloquear** (ex.: "Dia 2 · afeição 30" — os números são exemplos; os limiares numéricos da escada de intimidade (§6.3) ainda não foram fixados). O usuário escolhe entre as poses que desbloqueou; as trancadas são visíveis como objetivo, não escondidas. É o mesmo padrão que a linha depreciada já usa (desabilitada com tooltip, §1.2.1) — só que com um requisito em vez de uma depreciação.

[PROPOSTA] **Decisão de desenho registrada:** a progressão não remove a escolha de pose — ela a **ordena**. O usuário continua a escolher as poses; a afeição decide *quais* poses estão na grade e *quando*. Se o dono quiser, no futuro, um modo livre (todas as poses abertas desde o início) é um interruptor separado — não é este desenho.

### 6.5 Dependências

- **O titjob precisa do ciclo F1** (follow-up do N5 item 3): o auto-stroke na zona `chest`, ~1,15 Hz no V11 (spec §2.11, FFT ~1,15 Hz, período ~0,87 s). [FATO] O ciclo **não existe** na ROSE (`auto_stroke=0` na zona `chest`; o tip só se move com o corpo) — o item 3 entregou as mãos (flutuantes, pegada fixa), não o ciclo. O ciclo é movimento da peça, não das mãos, e precisa de Fase 1 própria antes de ser o dia 1 da jogabilidade.
- **Oral e prone já existem como poses** — a progressão desbloqueia, não constrói: `oral` (`sex_positions.gd:17`, base 6, "Oral / Frontal", zona primária oral) e `prone` (`sex_positions.gd:29`, base 8, "De bruços elevada", zona primária vaginal). O dia 2 e o dia 3 são desbloqueio de poses existentes, não trabalho de pose.
- **O mecanismo de conversa (§4) é pré-requisito do dia 1**: a conversa anuncia a escolha dela (V12) e a janela (o "fecha de volta"). Sem a conversa, o V12 é só uma animação que acontece — não uma escolha que o jogador conquistou.
- **A escada (§2.5.2/§2.5.3) é o que telegrafa as escolhas certas**: a expressão dela e o estágio da escada são o feedback que torna a conversa aprendível (§6.3). Sem a escada, a conversa é adivinhação.
- **F4 (item 3) — qual titjob é o do dia 1:** o item 3 deixou em aberto como o usuário escolhe o titjob V3 (mãos dela) vs V11 (mãos do parceiro). [DECIDIDO 2026-12-07, Q16] Não há um titjob do dia 1 específico — o titjob foi só um exemplo. O que há é a **escada de intimidade** (§6.3): os desbloqueios são ordenados por intimidade e gated por afeição (handjob < blowjob; sexo protegido < sexo desprotegido). A escolha V3 vs V11 fica para o momento em que o titjob é desbloqueado (as mãos do jogador são as flutuantes, em POV — V11 — como padrão; o V3 é a variante com as mãos dela).

### 6.6 Sequenciamento da jogabilidade

[PROPOSTA] A jogabilidade é um item da **fase de features pós-R7**, junto com o menu + conversa (§5) — e depois da escada (§4.4: a conversa lê a escada; a jogabilidade lê a conversa). Ordem proposta dentro do item:

1. O save de progressão (afeição + desbloqueios + dias) — pré-requisito de tudo o resto.
2. O ciclo do titjob F1 (auto-stroke `chest`, ~1,15 Hz).
3. O loop do dia 1 (conversa → V12 → janela → titjob → afeição).
4. Os dias 2 e 3 (desbloqueio de oral e prone na grade, com as poses trancadas visíveis).
5. Validar no S25 (a jogabilidade é interface + progressão — a validação é no aparelho, não no headless).

### 6.7 A barra de tesão — a segunda barra, dela

[DECIDIDO 2026-12-07] Além da barra de afeição, há uma segunda barra, a de **tesão** — e ela é **da personagem**, não do jogador.

- **Como sobe:** o tesão sobe **em proporção à afeição** — quanto mais afeição, mais tesão. Mas o tesão **pode subir mais do que a afeição** quando a peça é bem grande: a magnitude do estímulo (comprimento + grossura, os dois eixos da escada, §2.5.2/§2.5.3) empurra o tesão para além do que a afeição sozinha daria.
- **O que é, em termos do spec:** a barra de tesão é o estado visível da escada de reações — a escada já é dirigida pela magnitude do estímulo (não pelo tempo), e o tesão é esse mesmo sistema tornado barra. A afeição é o estado da relação (entre dias); o tesão é o estado dela no momento (na sessão).
- O que cada barra decide — [DECIDIDO 2026-12-07, Q17]: **a afeição decide os desbloqueios** (quais poses estão na grade e quando, §6.4); **o tesão decide o que ela faz no momento** (a intensidade da reação, os estágios da escada, as falas) — é feedback e motor da cena. **Exceção: tesão muito alto desbloqueia cenas surpresa** — uma cena fora da progressão, que ela dispara por estar muito excitada (a iniciativa é dela, não do jogador). Quais cenas são as surpresa (ex.: ela inicia sozinha, uma pose fora da grade) é detalhe de autoria, não decidido aqui.

---

## 7. Perguntas abertas para o dono

As marcadas **[DECIDIDO]** foram decididas pelo dono em 2026-12-07; as restantes seguem **[PERGUNTA ABERTA]** — este documento não decide nenhuma delas.

- **Q1 — Câmera na estação:** o usuário ganha órbita livre dentro das estações, ou ficam só os poucos graus de hoje (`STATION_YAW` 14°, pitch −58°/+12°)? [PROPOSTA] Ficam só os poucos graus — a estação é enquadrada pela pose. **[DECIDIDO 2026-12-07] Ficam só os poucos graus.**
- **Q2 — Ritmo:** o usuário define o ritmo do loop (um slider de ritmo), ou o ritmo é dela (automático, dirigido pela intensidade) e o usuário só modula pelo arraste da peça? Hoje o arraste define o ritmo manualmente e os cartões de movimento têm slider de "Ritmo". [PROPOSTA] O ritmo é dela (automático); o usuário modula pelo arraste; o slider de ritmo sai do menu com os cartões de movimento. **[DECIDIDO 2026-12-07] Dinâmico: o ritmo é dela (automático, dirigido pela intensidade) como base, e o usuário modula pelo arraste — sem slider de ritmo.**
- **Q3 — Idioma das falas:** pt-BR (língua da interface) ou inglês (língua dos cartões do V10 e das legendas do V6)? [PROPOSTA] pt-BR. **[DECIDIDO 2026-12-07] pt-BR.**
- **Q4 — Diálogo ligado por padrão?** [PROPOSTA] Ligado. **[DECIDIDO 2026-12-07] Ligado.**
- **Q5 — Aba "Personagem":** remover como aba própria (o elenco move-se para "Ajustes") ou manter? [PROPOSTA] Remover — há uma personagem jogável.
- **Q6 — Barra de profundidade:** expor a barra laranja (hoje escondida, `depth_bar.visible=false`) como feedback? [PROPOSTA] Manter escondida — a Satisfação é o feedback; a profundidade vê-se na tela.
- **Q7 — "Elevar braços" e "Olhar ao redor":** saem do menu do usuário com os outros cartões de movimento (o corpo dela é dela), ou ficam como controles do usuário? [PROPOSTA] Saem — o olhar é coberto pelo corte N2.
- **Q8 — Tapa:** aguardando a referência de vídeo do dono (não está nos 12 vídeos). Se chegar, o tapa entra como gesto de impulso do usuário (golpe + impulso de contato + resposta do tecido + reação). O mecanismo é um canal de impulso, diferente do dent de pressão sustentada. **[RESPONDIDO 2026-12-07] A referência é o V8 (52,5 s): são DOIS tapas (contatos 18,25–18,29 s e 19,71–19,75 s), marca vermelha em forma de impressão da mão a partir de 19,04 s persistindo até o fade, reação no mesmo quadro do primeiro impacto (rosto (b)→(c) + dois corações rosas no espelho). Segunda passada concluída — spec §2.8.10 + critérios V8-C8–C10.**
- **Q9 — Sequenciamento:** o menu + conversa vão na fase de features pós-R7 (com a escada), ou antes? [PROPOSTA] Pós-R7, com a fase de features (§5). **[DECIDIDO 2026-12-07] Pós-R7 por padrão; antes, se for melhor.**
- **Q10 — Texto das falas e recusa falada:** os textos de exemplo da §4.3 são só exemplos — o texto final é um passo de autoria separado. E: a recusa (`cabeca_sem_apoio`, hoje silenciosa) ganha uma fala curta, ou continua silenciosa? [PROPOSTA] Ganha uma fala curta — a escolha dela tornada legível — mas o dono decide.
- **Q11 — Quantos dias no total?** A progressão tem 3 dias (V12 → oral → prone) ou continua depois do dia 3 (novas posições, novos dias)? **[DECIDIDO 2026-12-07] Continua depois do dia 3 — a progressão não tem fim nos 3 dias.**
- **Q12 — A afeição é um número único ou por pose?** Um número só (a afeição dela) ou uma afeição por posição/por dia? Os limiares de desbloqueio dependem disto (§6.3, §6.4). **[DECIDIDO 2026-12-07] Um número único (a afeição dela).**
- **Q13 — A afeição decai?** Se o jogador não jogar um dia, a afeição cai? Ou só sobe, sem decaimento? **[DECIDIDO 2026-12-07] Pode decair.**
- **Q14 — Janela falhada:** quando ela fecha de volta (o jogador não fez nada na janela, §6.2.1), ele pode tentar de novo no mesmo dia ou só no dia seguinte? **[DECIDIDO 2026-12-07] Pode tentar de novo quanto quiser — no mesmo dia, quantas vezes quiser.**
- **Q15 — O que o jogador vê da afeição?** Barra, número, corações? [PROPOSTA] A linha de status (§3.3), junto com o estágio da escada — como feedback, não como controle. **[DECIDIDO 2026-12-07] Barra (na linha de status, §3.3, como feedback).**
- **Q16 — Qual titjob é o do dia 1?** V11 (mãos flutuantes do parceiro — as mãos do jogador, em POV) ou V3 (mãos dela)? É a F4 do item 3. **[DECIDIDO 2026-12-07] Não há um titjob do dia 1 específico — foi só um exemplo. O que há é a escada de intimidade (§6.3): os desbloqueios são ordenados por intimidade e gated por afeição — handjob precisa de menos afeição que blowjob; sexo protegido precisa de menos afeição que sexo desprotegido. Os limiares numéricos ainda não foram fixados.**
- **Q17 — O que o tesão decide?** A afeição decide os desbloqueios (§6.4); o tesão é da personagem e sobe com a afeição e com a magnitude (§6.7). O tesão desbloqueia alguma coisa no momento (uma ação, uma fala, uma pose na sessão) ou é só feedback? **[DECIDIDO 2026-12-07] A proposta vale (afeição → desbloqueios; tesão → o que ela faz no momento), com a exceção: tesão muito alto desbloqueia cenas surpresa (iniciativa dela, fora da progressão). Quais cenas são as surpresa é detalhe de autoria.**

---

## 8. Opções de interação e câmera pelo joystick — decidido 2026-12-07

[DECIDIDO 2026-12-07] Duas features de interação, a incluir durante a refatoração do código. Ambas mudam a interface de interação; nenhuma muda as regras de negócio (poses, escada, afeição) nem o funcionamento das poses.

### 8.1 Opções de interação alternativas (affordances)

[PROPOSTA/DECIDIDO — o desenho abaixo é o que o dono descreveu; os textos e os ícones finais são autoria]

O jogo mostra **opções de interação alternativas** como ícones de **opacidade baixa** sobre a cena — affordances que dizem o que pode ser feito ali, sem poluir o quadro. O jogador descobre as interações pelos ícones, em vez de adivinhar onde agarrar.

- **Formato:** cada opção é um ícone dentro de um quadrado, posicionado sobre a parte do corpo que ela usa (ex.: o ícone de duas mãos segurando, acima do quadril).
- **Ativar/desativar a visualização:** um ícone no **canto superior direito** liga e desliga a visualização das opções — **olho aberto** (mostra) / **olho fechado** (esconde). É um interruptor só da camada de affordances; as interações continuam existindo com ele desligado (o jogador agarra direto, como hoje).
- **Selecionar uma opção:** ao selecionar, as opções somem e as mãos ficam **"presas" na forma definida** — a configuração de agarramento passa a valer (as mãos ficam naquela forma até o jogador soltar/trocar). A opção define a forma (quais mãos, onde, juntas ou separadas).
- **Exemplo — quadril com as duas mãos:** o ícone de duas mãos segurando, acima do quadril. Se selecionado, ativa **agarrar com ambas as mãos, uma em cada lado do quadril**, e o controle passa a ser o de **ambas as mãos ao mesmo tempo** (sincronizado — um só gesto move as duas).
- **Exemplo — frontal aproximada (`chest_close`):** pegar no seio esquerdo e no direito (as duas mãos, uma em cada seio). Depois, uma **linha branca vertical no centro** — se o jogador arrasta para cima, no sentido dela, as mãos **aproximam os seios do centro** (juntam os seios para a linha média). É o gesto de juntar/pressionar os seios ao redor da peça, dirigido por uma linha de arraste.
- **Linha branca de alcance (quando a visualização completa está ativada):** ao escolher uma das opções — ou a peça de forma fixa — fica uma **linha branca** que mostra **até onde é possível mover as mãos / a peça**, delimitando a interação **da forma em que está configurada no código** (os limites de movimento que o código já impõe: alcance, standoff, avanço). A linha torna visível o limite que hoje é invisível. Vale para as mãos e para a peça.
- **Substitui os botões "prender" E/D:** as opções de **"prender" mão direita ou esquerda** (os botões E/D de travamento de contato por lado) **saem** — esta funcionalidade as substitui. O travamento por lado passa a ser uma das formas oferecidas pelas opções (ex.: agarrar com as duas mãos, uma em cada lado), não um botão separado por lado. [DECIDIDO 2026-12-07]
- **Aperto dos seios (titjob):** affordance sobre a pose de titjob — as mãos dele apertam os seios dela juntos ao redor da peça (especificação: `phase-2-2/scratch/titjob-squeeze/TITJOB_SQUEEZE_SPEC.md`). Padrão sem mãos; o aperto é a opção.

Dependências: o agarramento por lado (existe), a mão seguidora (existe), o dent por lado (existe); o novo é a camada de affordances (ícones + olho), a forma de duas mãos sincronizadas, a linha branca de alcance, e a remoção dos botões E/D.

### 8.2 Joystick move a câmera (estação presa)

[DECIDIDO 2026-12-07] Com a câmera **"presa" em uma posição** (estação), o joystick **não serve para nada atualmente** (o jogador não se move na estação). Ele passa a servir para **mover a câmera ao redor da personagem** — orbitar a câmera — de forma que seja possível chegar a **visões semelhantes às dos vídeos de referência**.

- O joystick (o stick virtual) orbita a câmera ao redor da personagem enquanto a câmera estiver presa na estação.
- **Tensão com Q1:** Q1 decidiu "câmera na estação — só os poucos graus" (`STATION_YAW` 14°, pitch −58°/+12°). A órbita pelo joystick amplia o que o usuário pode ver dentro da estação — é uma revisão parcial de Q1: os poucos graus continuam sendo o enquadramento base da estação, mas o joystick permite orbitar para buscar o ângulo dos vídeos. O quanto a órbita pode ir (os limites de yaw/pitch do joystick) é critério a fixar na implementação — a estação continua enquadrada pela pose, não vira órbita livre total.

#### 8.2.1 O botão do canto superior direito — "voltar à visão padrão"

[DECIDIDO 2026-12-07] O botão do canto superior direito **não faz sentido hoje e sai como está**: ele chama `game.recenter()`, que solta a posição (`select_position("free")`) e reseta o enquadramento — leva para uma visão legada (sem pose, a visão "Livre"), fora do que o usuário está fazendo. [DECIDIDO 2026-12-07]

O botão (o mesmo lugar, canto superior direito) **passa a servir à feature de visão controlada por joystick**:

- **Quando a câmera está na visão padrão, o botão fica inativo** (apagado/escondido — não há para onde voltar).
- **Se o usuário move a câmera a partir da padrão (orbita pelo joystick), o botão ativa.**
- **Clicar nele volta para a visão em primeira pessoa, a visão padrão** — o enquadramento padrão da estação/pose atual, **sem soltar a posição** (a pose continua; só a câmera volta).
- Atenção ao implementar: `recenter()` também é chamado por `restore_preferences()` (restaurar preferências padrão), que é outro caminho — reset de fábrica, que volta para "Livre" de propósito. O botão muda de comportamento; o caminho de restaurar preferências não muda (ou ganha seu próprio reset interno, sem passar pelo botão).

---

## 9. Referências

- Código: `gameplay/adult_interaction.gd` (HUD §1.1, arraste §1.3, autonomia §1.6), `gameplay/gameplay_ui_controller.gd` (menu §1.2), `gameplay/ui/actions_view.gd` (aba "Ações"), `gameplay/ui/player_options.gd` (Ajustes + elenco), `gameplay/ui/wardrobe_view.gd` (Vestuário), `gameplay/action_library.gd` (bases e ações), `gameplay/sex_positions.gd` (posições, corte N2), `gameplay/camera_overlay.gd` (câmera, corte N2), `gameplay/input_contract.gd` (entrada), `gameplay/behavioral_intent.gd` (recusa), `gameplay/gameplay.gd:176` (`select_position`).
- Spec: §2.5.2 (linha do tempo de estados, escada por magnitude), §2.5.3 (escada de marcadores), §2.5.5 (reações), §2.5.4 (toque, fluido como estado), §2.10 (V10 — cartões de diálogo, escada por tamanho), §2.6 (V6 — legendas, segmento B), §1.4.1 (gramática da ejaculação; sem reação ao fluido), §2.5.10/§2.5.11 (proporções e magnitude bidimensional), §2.11 (V11 — titjob, mãos flutuantes, ~1,15 Hz), §2.12 (V12 — auto-despir, zíper, rosto em 3 estágios), §2.4 (V4 — prone).
- Decisões: `DECISIONS_N1_N7_P1_P7.md` (P-1 (b) permanência, P-4 (a) jato, P-5 (a) marcadores, N2 corte, N3 variante de `chair`); `DECISIONS_D1_D5.md` (D5 Surface depreciada); decisão de fade + recarregar (2026-12-06); decisões do dono 2026-12-07 (§0 deste documento).
- N5: `phase-2-2/n5-hand-port/N5_HAND_PORT_SCOPE.md` (controle das mãos, re-escopo em 3 itens); `phase-2-2/per-side-dent-driver/` (item 1); `phase-2-2/n5-hand-follower/` (item 2); item 3 em andamento (mãos flutuantes do parceiro).
