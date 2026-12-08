# Affordances — opções de interação sobre a cena

**Status:** especificação de implementação (só documento — nenhuma mudança de
código, nenhum commit, nenhum push)
**Branch:** `rose/buburosto-phase-2-2-refinement` · **HEAD verificado:** `2402738`
**Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`
**Base:** `~/workspace/rose-1.4.10/phase-2-2/CONTROL_INTERFACE_DESIGN.md`
§8.1 (affordances), §8.2 e §8.2.1 (joystick/câmera e botão do canto superior
direito — contexto), §1.1–§1.6 (estado atual), §2.1–§2.5 (modelo de controle).
Código verificado em `DynamicInteraction/game/gameplay/` (Godot 4.7.2).

## Convenções deste documento

- **[FATO]** — verificado no código, com arquivo:linha, no HEAD acima.
- **[FIXO]** — comportamento que a implementação tem de reproduzir exatamente
  como descrito. Não é decisão de gosto.
- **[AUTORIA]** — texto final, ícone final e números de apresentação que o
  dono decide. O documento dá o significado e um exemplo; o texto/ícone
  final é um passo de autoria separado.
- **[A VERIFICAR]** — divergência encontrada no HEAD que o implementador tem
  de confirmar antes de mexer no ponto (ver Apêndice A).

## Linguagem

Este documento usa linguagem neutra e técnica: "a peça", "a personagem",
"o ponto de interação", "as mãos dela", "as mãos do parceiro", "o corpo",
"o quadril", "o peito". Nomes de funções, variáveis, poses e arquivos são
citados em inglês, verbatim, entre crases — são identificadores de código,
não descrição. As referências de comportamento são citadas de forma genérica
como "as referências".

---

## 1. Visão geral: o que são as affordances e o que elas substituem

[FATO] Hoje o jogador descobre as interações por adivinhação: ele precisa
saber onde tocar e arrastar, sem nenhum sinal na tela de que ali há uma
interação possível. O arraste direto existe e funciona
(`adult_interaction.gd:1201`, `drag_penis`; `adult_interaction.gd:1171`,
`begin_touch`), e o travamento por lado existe como dois botões "E" / "D"
(`gameplay_ui_controller.gd:275`, `add_side_button`), mas nada na cena diz
ao jogador que essas interações existem, onde estão, nem até onde vão.

[FIXO] As affordances são **ícones de opacidade baixa dentro de quadrados,
posicionados sobre a parte do corpo que usam**, que mostram as interações
disponíveis na pose atual. O jogador descobre as interações pelos ícones,
em vez de adivinhar onde agarrar. Ao escolher uma opção, as outras somem e
as mãos ficam presas na forma definida até o jogador soltar ou trocar
(§3). Em todas as interações, a opção escolhida mostra uma **linha de
limite** e uma **instrução** (§4).

As affordances substituem duas coisas:

1. **Os botões "E" / "D" de travamento por lado** — os botões saem
   (§6) e o travamento por lado **não** é mais oferecido como forma:
   as formas oferecidas são as da §5. O mecanismo por baixo continua a
   existir, para o arraste direto por lado (§6.4).
2. **A descoberta por adivinhação** — onde agarrar, qual mão vai para onde,
   e até onde o gesto pode ir passam a ser visíveis na cena, antes do
   primeiro toque.

[FIXO] As affordances **não** substituem o arraste direto. Com a
visualização desligada, o jogador agarra direto exatamente como hoje
(§2.4). As affordances são uma camada de descoberta e de configuração de
forma por cima do arraste que já existe — nunca um substituto dele, nunca
um novo sistema de física.

---

## 2. A interface

### 2.1 Os ícones

[FIXO] Cada opção é um **ícone dentro de um quadrado**, posicionado sobre a
parte do corpo que ela usa (ex.: o ícone de duas mãos segurando, acima do
quadril).

- **Opacidade baixa.** Os ícones não poluem o quadro: opacidade de repouso
  **0,60** (glifo ~28 px dentro do quadrado de 44 px). A faixa 0,35–0,50 foi
  rejeitada no aparelho (S25, ZIP `a3c6f69`). O princípio "baixo o bastante
  para não poluir, alto o bastante para ser legível" continua [FIXO]; o valor
  0,60 é a autoria aprovada nessa rejeição.
- **Área de toque.** Cada ícone tem área de toque de 44×44 px — o mesmo
  tamanho do botão do canto superior direito hoje
  (`gameplay_ui_controller.gd:219`, `center.size=Vector2(44,44)`). O glifo
  dentro do quadrado pode ser menor; a área que recebe o toque é 44×44.
- **Posição.** A posição do ícone é calculada a cada quadro a partir da
  âncora 3D da parte do corpo, projetada na tela com
  `camera.unproject_position()` — o mesmo mecanismo que `part_at` já usa
  para identificar a parte tocada (`adult_interaction.gd:1127–1150`). O
  ícone acompanha o corpo quando ele se move; não é um adesivo fixo na
  tela.
- **Visibilidade por pose e por enquadramento.** Um ícone só aparece se a
  sua âncora estiver na tela e à frente da câmera — a mesma condição que
  `part_at` aplica (`adult_interaction.gd:1136`,
  `camera.is_position_behind(point)` → pula a parte). Se a parte está fora
  do quadro ou atrás da câmera, a opção não é oferecida. A lista de formas
  por pose está na §5; esta regra de visibilidade aplica-se a todas elas.
- **Bloqueio de entrada.** O toque sobre um ícone seleciona a opção, e não
  inicia um arraste. Os ícones entram em `blocks_input`, como já fazem o
  painel, o trilho, o botão central, o botão de restaurar, os botões
  laterais e os botões de altura
  (`gameplay_ui_controller.gd:153–161` — `restore` em :154,
  `side_buttons` em :156–158, `height_buttons` em :159–161). O olho (§2.2) também bloqueia o
  toque, como o botão central já faz.
- **Glifos.** Os glifos são pictogramas de linha no mesmo estilo dos que
  já existem em `gameplay/ui/icons.gd` (SVG 24×24, traço `#f5d6e7`,
  `stroke-width` 1.8). [A VERIFICAR] Não existe hoje nenhum ícone de olho
  em `icons.gd` (verificado por busca: zero ocorrências de `eye` no
  arquivo) — os ícones de olho aberto/fechado e os glifos das formas são
  trabalho novo, a acrescentar ao dicionário `PATHS` de `icons.gd`.
  O desenho final de cada glifo é [AUTORIA]; a lista de glifos necessários
  está na §5.4.

### 2.2 O olho no canto superior direito

[FIXO] Um ícone no **canto superior direito** liga e desliga a visualização
das opções:

- **Olho aberto** — a visualização está ligada: os ícones das opções
  aparecem sobre a cena.
- **Olho fechado** — a visualização está desligada: os ícones somem.
- É um interruptor **só da camada de affordances**. Ele não desliga
  nenhuma interação, não solta nenhuma forma ativa e não muda nenhuma
  pose.

[FIXO] O olho é um **botão novo**, no canto superior direito. Ele **não**
reaproveita o botão central existente (`center`,
`gameplay_ui_controller.gd:103`, que chama `game.recenter()`). Motivo: o
botão central tem um destino próprio já decidido — passar a ser o "voltar
à visão padrão" da câmera controlada por joystick
(`CONTROL_INTERFACE_DESIGN.md` §8.2.1) — e essa mudança é outro trabalho,
fora desta especificação. O olho fica ao lado dele: os dois botões sentam
lado a lado no canto superior direito, com o **olho mais à direita**
(na borda) e o botão central imediatamente à esquerda dele. O tamanho é o
mesmo dos dois lados: 44×44 px
(`gameplay_ui_controller.gd:219–220`). Quando o trabalho do §8.2.1 chegar,
ele encontra o seu lugar já reservado; este trabalho não muda o
comportamento de `recenter()` nem de `center`.

[FIXO] Posições exatas (em `layout()`,
`gameplay_ui_controller.gd:190–256`): o olho ocupa o lugar que `center`
ocupa hoje — `Vector2(right-44, top)`, 44×44 px — e `center` desloca-se
para a esquerda dele, para `Vector2(right-96, top)`, com um vão de 8 px
entre os dois botões. `right` e `top` vêm da área com a margem de 10 px
(compacto) ou 18 px (não compacto)
(`gameplay_ui_controller.gd:205–210`), por isso os dois botões
deslocam-se juntos com a margem e o vão de 8 px é o mesmo nos dois
layouts, em retrato e em paisagem. No modo minimal o olho herda o
comportamento de `center`: `set_minimal()`
(`gameplay_ui_controller.gd:179–188`) põe `center.visible=true`
incondicionalmente (:183) — o olho fica visível sempre, como `center` (o
trilho é que se esconde); `layout()` nunca toca em `center.visible`.

[FIXO] **Padrão: visualização ligada.** A descoberta é o motivo da
feature; começar desligada a anularia. O estado do olho deve persistir
entre sessões, guardado nas preferências junto com os outros estados de
interface: `save_preferences()` (`gameplay.gd:1262–1280`) ganha a chave
`preferences.set_value("ui","affordances_visible",...)`, ao lado da
chave `ui/minimal` (:1270), no mesmo `ConfigFile` de `PREF_PATH`; o
valor é lido na abertura em `_ready()` (`gameplay.gd:107`,
`preferences.load(PREF_PATH)`), no mesmo bloco onde se lê `ui/minimal`
(:175, `interface.set_minimal(true)`), depois de
`interface.bind_game()`, com omissão = ligado.
`restore_preferences()` (`gameplay.gd:1247–1260`) não é tocado (§7.3):
o estado do olho sobrevive ao reset de fábrica como valor guardado. Se a persistência for adiada, o padrão ao
abrir continua sendo ligado.

### 2.3 O que o olho esconde — e o que ele não esconde

[FIXO]

- Com o olho **fechado**: os ícones das opções somem; a linha de limite e
  a instrução de uma forma ativa também somem (são parte da camada de
  visualização).
- Com o olho **fechado**: uma forma ativa **continua ativa**. As mãos
  ficam na forma definida até o jogador soltar ou trocar (§3.4). O olho
  esconde a visualização, não cancela a configuração.
- Com o olho **fechado**: o arraste direto continua funcionando
  exatamente como hoje (§2.4).

### 2.4 Com a visualização desligada, o grab direto continua igual

[FIXO] Desligar a visualização não muda nenhum caminho de entrada:

- O toque na peça continua a ser detectado por `_penis_hit`
  (`adult_interaction.gd:1151–1164`, 34 px do segmento haste projetado) e
  a abrir `begin_grab` (`adult_interaction.gd:1183–1193`).
- O toque numa parte do corpo continua a ser identificado por `part_at`
  (`adult_interaction.gd:1127–1150`: `breast_l`, `breast_r`, `glute_l`,
  `glute_r`; raio 26 px na tela; distância de raio < 0,12 m) e a abrir
  `begin_touch` (`adult_interaction.gd:1171–1181`).
- O arraste continua a alimentar `touch_pull`
  (`adult_interaction.gd:1245`, 85 px = puxão total) e `opens`
  (`adult_interaction.gd:1879`, `pow(touch_pull, .85)`).
- Nenhum desses caminhos pode ler o estado do olho. O olho só decide se
  os ícones, a linha e a instrução são desenhados.

---

## 3. O comportamento: escolher, travar, soltar, trocar

### 3.1 Escolher uma opção mantém as outras visíveis e esbatidas

[FIXO] Decisão do dono (2026-12-08): a troca direta é um toque. Ao tocar num ícone:

1. As outras opções permanecem visíveis e esbatidas. Não somem.
2. A forma definida pela opção passa a valer (quais mãos, onde, juntas ou
   separadas — §5).
3. Aparecem a linha de limite e a instrução daquela interação (§4).
4. Tocar noutro ícone troca de forma. O controle × da linha solta. A troca
   de pose limpa tudo e recalcula as opções (§7.4).

### 3.2 A forma trava as mãos

[FIXO] Enquanto uma forma está ativa, as mãos ficam **presas na forma
definida**: a configuração de agarramento passa a valer e as mãos ficam
naquela forma até o jogador soltar ou trocar. Concretamente, "presas na
forma" significa:

- As mãos do parceiro (flutuantes, POV) vão para os alvos da forma e
  ficam neles — os alvos são os mesmos pontos que o arraste direto já
  usa (`anchor(kind)`, `adult_interaction.gd:1106`), dirigidos pelo
  mesmo caminho de seguidor (`hand_contacts()` em `gameplay.gd:1676–1692`
  → `hands.sync(...)` em `gameplay.gd:1366` →
  `procedural_hands.gd:27`, `sync`).
- O gesto do jogador passa a mover **a forma**, não uma mão avulsa: no
  caso sincronizado (formas F1 e F2, §5), um só gesto move as duas mãos
  ao mesmo tempo; no caso da cabeça (forma F3), o gesto move a cabeça
  para frente ou para trás; no caso da peça (forma F4), o gesto move a
  peça dentro dos limites da forma; no caso de abrir os lados (forma
  F5), o gesto afasta os dois lados juntos.
- A forma não escreve no esqueleto nem no Active Body. Ela só define
  **alvos** para as mãos seguidoras e **limites** para o gesto. O corpo
  continua a ser movido só pelo Active Body (§7.5).

### 3.3 O que a forma define

[FIXO] Cada forma define, sem exceção, estes quatro itens (a tabela da §5
lista os valores de cada forma):

1. **Quais mãos** — as mãos do parceiro (flutuantes, POV), uma ou duas.
   As mãos dela nunca são posicionadas por uma forma: a mão dela é dela
   (§7.4).
2. **Onde** — os alvos, como âncoras do corpo (`breast_l`, `breast_r`,
   `glute_l`, `glute_r`, ponto médio do quadril, ponto de interação da
   peça).
3. **Juntas ou separadas** — sincronizadas (um gesto move as duas,
   formas F1, F2 e F5) ou de uma só mão (forma F3).
4. **O limite do gesto** — o que a linha mostra (§4): até onde as mãos
   ou a peça podem se mover naquela forma.

### 3.4 Soltar e trocar

[FIXO] A forma ativa termina por qualquer um destes eventos — e só por
estes:

| Evento | Efeito |
|---|---|
| Tocar no pequeno controle de soltar junto à linha (§4.7) | Solta a forma; os ícones das opções voltam. |
| Tocar noutra opção (com o olho ligado) | Troca direto para a nova forma, sem passar por "nenhuma forma". |
| Iniciar um arraste direto noutro ponto (na peça ou numa parte do corpo) | Solta a forma primeiro e o arraste direto assume, como hoje. Um gesto novo nunca acumula com uma forma ativa. |
| Trocar de pose (`select_position`, `gameplay.gd:213`) | Solta a forma; a troca de pose já cancela gestos (`cancel_gestures`, `gameplay.gd:1376–1391`). |
| Soltar o olhar (`toggle_observation`, aba "Ações", `actions_view.gd:21–24`) | Não solta a forma — solta SÓ a câmera (`observation.release()`/`restore()`, `observation.gd:21` / `:81`, só guardam e repõem o enquadramento; `toggle_observation`, `gameplay.gd:1295–1299`, não chama `cancel_gestures`). A forma é configuração de mãos, não de câmera. |
| Sair da estação por `recenter()` (`gameplay.gd:448`) | SOLTA a forma — `recenter()` chama `select_position("free")` → `_apply_position` (`gameplay.gd:254–255`) → `cancel_gestures()` → `contacts.disarm()`: é troca de pose, cai na regra da linha 4. |

[FIXO] Soltar a forma **não** solta as mãos no ar nem devolve nada a uma
posição anterior: as mãos simplesmente deixam de ter alvos fixos e voltam
ao comportamento de repouso/seguidor que tinham antes da forma (os slots
somem por fade em `procedural_hands.gd:27`, `sync`, como já acontece
quando um contato termina). Soltar nunca move o corpo.

---

## 4. A linha de limite + a instrução — regra geral

### 4.1 A regra

[FIXO] **Em TODAS as interações, ao escolher uma opção — ou ao usar a
peça de forma fixa — aparece uma linha (ou indicador visual) mostrando até
onde as mãos ou a peça podem se mover, e a instrução daquela interação.**

Esta é uma regra geral, não um detalhe de um exemplo. A linha torna
visível o limite que hoje é invisível. Os limites que o código já impõe —
e que a linha tem de mostrar — são:

| Limite invisível hoje | Onde vive no código |
|---|---|
| Alcance de avanço/recuo da peça | `manual_insert_target` travado em `_max_insert()` (`adult_interaction.gd:1228`, `_max_insert()` em `:1018–1019` = `_pose_standoff() + INSERT_PAST`); profundidade útil da zona `ZONE_DEPTH` (`adult_interaction.gd:52`, 0,18 m) |
| Mira lateral da peça | `aim_target` travado em `AIM_LIMIT` (`adult_interaction.gd:1242`, `AIM_LIMIT` em `:49` = `Vector2(30, 30)` em graus — ±30° de mira, usado via `deg_to_rad` em `_tip_basis`, `:818–824`; ganho `AIM_GAIN` em `:57` = 0,30); na estação a mira é zerada (`adult_interaction.gd:1236–1241`, `aim_target = Vector2.ZERO`) |
| Abertura por lado (o quanto um lado abre/fecha) | `touch_pull` 0–1 em 85 px de arraste (`adult_interaction.gd:1245`); `opens = pow(touch_pull, .85)` (`adult_interaction.gd:1879`) |
| Deslocamento do alvo da mão no peito | `anchor − câmera.z × 0,060 × opens + câmera.x × 0,020 × lado × opens` (`adult_interaction.gd:1884–1886`) |
| Deslocamento do alvo da mão no quadril/nádega | `anchor + câmera.x × lado × 0,105 × opens − câmera.z × 0,030 × opens`, força central na pelve de 18 N × `opens` (`adult_interaction.gd:1890–1893`) |
| Afastamento da peça na pose (standoff) | `push` por pose na tabela `POSITIONS` (`sex_positions.gd:13–46`); `_pose_standoff()` (`adult_interaction.gd:1012–1016`) lê `push` (ou `gap` quando a pose tem `hip:true`) |
| Enquadramento da pose (não é standoff) | `pull` e `reach` por pose na tabela `POSITIONS` (`sex_positions.gd:13–46`): `pull` só afasta o olho — não mexe no `push` (comentário em `rear`, `sex_positions.gd:26–28`); `reach` é o alcance do quadro |

[FIXO] A linha mostra **o limite da forma ativa**, não um limite genérico
da cena. Cada forma tem a sua linha (os exemplos da §4.2–§4.6). A linha é
desenhada **em espaço de tela** (sobre a cena, num `Control` da camada de
HUD), com os seus extremos calculados a cada quadro a partir dos pontos 3D
projetados com `camera.unproject_position()`. A linha **não** é um objeto
3D na cena: um objeto 3D atravessaria o corpo e seria ocluído por ele; a
linha tem de ficar sempre visível por cima.

[FIXO] A instrução acompanha sempre a linha: **uma linha curta de texto,
em pt-BR, junto à linha**, dizendo o que o gesto faz naquela forma. O
texto final é [AUTORIA]; o significado de cada instrução é [FIXO] e está
dado em cada exemplo abaixo. A instrução nunca promete o que a física não
entrega: ela descreve o gesto e o seu limite, nada além.

### 4.2 Exemplo 1 — frontal aproximada: pegar os dois lados, juntar ao centro

- **Pose:** `chest_close` (`sex_positions.gd:45`, primária `chest`).
- **Ícone:** duas mãos, uma de cada lado do peito; posicionado sobre o
  ponto médio entre `breast_l` e `breast_r`.
- **Onde fica:** o ícone fica sobre o peito, centrado entre os dois lados.
- **O que a forma define:** as duas mãos do parceiro, uma em cada lado do
  peito (`breast_l` e `breast_r`), juntas e sincronizadas — um só gesto
  move as duas.
- **O que a linha mostra:** uma **linha branca vertical no centro**,
  entre os dois lados, do ponto médio do peito até o alto do decote
  (altura `CHEST_TIP_UP`, `adult_interaction.gd:48`). A linha é o eixo
  para onde as mãos levam os dois lados: ela marca a linha média, o
  ponto de chegada do gesto de juntar.
- **Qual é a instrução:** "Arraste para cima para juntar ao centro."
  [FIXO] O gesto é: arrastar para cima, no sentido dela, aproxima os
  dois lados do centro (junta os lados para a linha média). Arrastar para
  baixo afasta de volta. O gesto usa o mesmo `touch_pull` de hoje
  (`adult_interaction.gd:1245`): 85 px de arraste = puxão total, e a
  linha mostra o trajeto inteiro desse puxão, do repouso até o centro.

### 4.3 Exemplo 2 — quadril com as duas mãos sincronizadas, uma de cada lado

- **Poses:** `rear`, `chair`, `prone`, `stand_lean`
  (`sex_positions.gd:29,34,43,44`).
- **Ícone:** duas mãos segurando, acima do quadril; posicionado sobre o
  ponto médio do quadril (média de `glute_l` e `glute_r`).
- **Onde fica:** o ícone fica acima do quadril, centrado.
- **O que a forma define:** as duas mãos do parceiro, uma em cada lado do
  quadril (`glute_l` e `glute_r`), juntas e sincronizadas — **um só gesto
  move as duas ao mesmo tempo**. É a forma do §8.1 do documento de desenho
  ("agarrar com ambas as mãos, uma em cada lado do quadril, e o controle
  passa a ser o de ambas as mãos ao mesmo tempo").
- **O que a linha mostra:** uma **linha horizontal** ligando os dois
  lados do quadril, com os dois extremos marcando o deslocamento máximo
  de cada lado (`câmera.x × lado × 0,105 × opens`,
  `adult_interaction.gd:1892`). A linha mostra que os dois lados se movem
  juntos e até onde cada um pode ir — o gesto é espelhado, não
  independente.
- **Qual é a instrução:** "Arraste para os lados para abrir e fechar os
  dois lados juntos." [FIXO] O gesto move os dois lados ao mesmo tempo,
  na mesma medida; não há gesto separado por lado nesta forma. O gesto
  por lado continua a existir só no arraste direto (§2.4).

### 4.4 Exemplo 3 — segurar a cabeça: a mão do parceiro move a cabeça para frente ou para trás

- **Poses:** `oral` (principalmente) e `low_front` — as duas têm a boca
  como ponto de interação (`primary:"oral"`, `sex_positions.gd`); em
  `free`, onde a cabeça estiver na tela.
- **Ícone:** uma mão sobre a cabeça; posicionado sobre a cabeça.
- **Onde fica:** o ícone fica sobre a cabeça.
- **O que a forma define:** **a mão do parceiro segura a cabeça** — a mão
  vai para a cabeça e fica nela. A âncora é `anchor("oral")`, o ponto da
  boca (`adult_interaction.gd:1106`, papel `head`, ponto da boca por
  `_mouth_local()`); a cabeça move-se por `core.apply_grip("head", ...)`
  como em `_auto_head` (`adult_interaction.gd:1949`), que puxa a coroa
  (`_bone_point("head", Vector3(0., .135, 0.) * core.leg)`) em direção ao
  ponto da zona. O gesto move a cabeça para frente ou para trás.
- **O que a linha mostra:** uma **linha mostrando o alcance do movimento
  da cabeça**, para frente até para trás. [A VERIFICAR] O alcance máximo
  e a fórmula do deslocamento da cabeça pelo gesto não existem no código
  — nenhum caminho de arraste move a cabeça hoje; o implementador tem de
  os definir antes de implementar F3.
- **Qual é a instrução:** "Arraste para mover a cabeça para frente ou
  para trás." [FIXO] O gesto move a cabeça para frente ou para trás; não
  move a peça nem os lados do corpo.

### 4.5 Exemplo 4 — a peça: linha mostrando o alcance de avanço/recuo

- **Poses:** todas com estação (`oral`, `rear`, `chair`, `low_front`,
  `prone`, `stand_lean`, `chest_close`). Em `free` não há estação e F4
  não é oferecida; oferecem-se F3 onde a cabeça estiver ao alcance e F5
  onde o quadril estiver ao alcance (§5.1).
- **Ícone:** a peça, com uma seta ao longo do seu eixo; posicionado sobre
  a peça, junto ao ponto de interação.
- **Onde fica:** o ícone fica sobre a peça, no ponto onde o jogador a
  agarra hoje (o segmento haste que `_penis_hit` testa,
  `adult_interaction.gd:1151–1164`).
- **O que a forma define:** a peça em forma fixa — o gesto passa a mover
  a peça **só ao longo do seu eixo** (avanço/recuo), dentro do alcance da
  pose. Na estação, a mira lateral já é zero no código
  (`adult_interaction.gd:1236–1241`); a forma torna isso visível em vez
  de deixar o jogador descobrir tentando.
- **O que a linha mostra:** uma **linha ao longo do eixo da peça**, do
  ponto atual até o avanço máximo (`_max_insert()`,
  `adult_interaction.gd:1018–1019`) e de volta até o recuo total
  (`manual_insert_target = 0`). A linha é desenhada sobre o eixo de
  arraste (`touch_axis`, congelado no agarrar em `begin_grab`,
  `adult_interaction.gd:1189` — e em `begin_touch`, `:1178`; as linhas
  :1207–1211 são a seleção condicional de `depth_axis` dentro de
  `drag_penis`, não o congelamento) e mostra os dois extremos do trajeto:
  até onde a peça pode avançar e até onde pode recuar.
- **Qual é a instrução:** "Arraste ao longo da linha para avançar e
  recuar." [FIXO] O gesto é só ao longo da linha; arrastar para os lados
  não move a peça nesta forma (na estação, o lateral não vira mira — é o
  comportamento que o código já tem, tornado visível).

### 4.6 Exemplo 5 — abrir os lados do quadril: as duas mãos afastam os lados

- **Poses:** `rear`, `prone` (`sex_positions.gd:29,43`) — onde os lados
  do quadril estão ao alcance.
- **Ícone:** duas mãos, uma de cada lado do quadril; posicionado sobre o
  ponto médio do quadril (média de `glute_l` e `glute_r`).
- **Onde fica:** o ícone fica acima do quadril, centrado.
- **O que a forma define:** as duas mãos do parceiro, uma em cada lado do
  quadril (`glute_l` e `glute_r`) — **um só gesto afasta os dois lados
  juntos**.
- **O que a linha mostra:** uma **linha horizontal** ligando os dois
  lados do quadril, com os dois extremos marcando a abertura máxima de
  cada lado (`câmera.x × lado × 0,105 × opens`,
  `adult_interaction.gd:1892`). A linha mostra até onde os lados podem
  abrir.
- **Qual é a instrução:** "Arraste para os lados para abrir." [FIXO] O
  gesto afasta os dois lados ao mesmo tempo, na mesma medida. A fórmula
  do deslocamento é a mesma da F1 (§4.3) — `anchor + câmera.x × lado ×
  0,105 × opens − câmera.z × 0,030 × opens`
  (`adult_interaction.gd:1892`), com `opens` de `touch_pull`
  (`adult_interaction.gd:1245`, `:1879`); o que muda é o gesto: nesta
  forma o gesto só abre (afasta os lados), enquanto a F1 abre e fecha os
  dois lados juntos.

### 4.7 Regras comuns da linha e da instrução

[FIXO]

- A linha aparece **só** com uma forma ativa (ou com a peça em forma
  fixa). Sem forma ativa, não há linha — a cena fica limpa.
- A linha e a instrução somem junto com os ícones quando o olho é
  fechado (§2.3); a forma continua ativa.
- A linha tem um pequeno controle de soltar numa das pontas (um "×" ou
  equivalente, [AUTORIA] o desenho): tocar nele solta a forma (§3.4).
  A área de toque desse controle é 44×44 px.
- A linha nunca atravessa um botão do HUD nem o painel do menu. [NOVO]
  **Ao abrir o painel, a forma ativa é solta** — `open_tab()`
  (`gameplay_ui_controller.gd:162–178`) passa a soltar a forma quando o
  painel abre. Justificativa: o painel cobre a cena e a camada de
  affordances (ícones, linha, instrução) ficaria escondida atrás dele; o
  usuário está noutro modo (menu), não a interagir com a cena. Hoje
  nenhum caminho liga `open_tab` a `cancel_gestures()` — esta é uma
  regra nova, não um comportamento existente. Se o leitor preferir
  manter a forma com o painel aberto, precisa justificar a divergência.
  (A troca de pose continua a soltar a forma por `cancel_gestures`,
  `gameplay.gd:1376–1391`.)
- A cor da linha é branca por padrão (a decisão do desenho, §8.1). Se a
  linha branca não se ler sobre uma parte clara da cena, a implementação
  pode dar-lhe um contorno escuro fino — o contraste é [AUTORIA], a
  visibilidade constante é [FIXO].

---

## 5. As formas oferecidas

### 5.1 A lista

[FIXO] As formas são oferecidas por pose, conforme a tabela. "Oferecida"
significa: o ícone aparece quando a âncora está na tela (§2.1). As poses
`chair_lean` e `surface` são depreciadas (`sex_positions.gd:41,46`,
`deprecated:true`) e não recebem nenhuma forma — como já não são jogáveis
por nenhum caminho (`sex_positions.gd:100–113`, `select` recusa
depreciadas; `is_deprecated`, `:83`).

| Forma | Ícone | Poses | Mãos | Juntas / separadas | Limite que a linha mostra |
|---|---|---|---|---|---|
| **F1 — Quadril, duas mãos sincronizadas** | Duas mãos, acima do quadril | `rear`, `chair`, `prone`, `stand_lean` | Parceiro, uma por lado do quadril (`glute_l` + `glute_r`) | Juntas — um gesto move as duas | Linha horizontal entre os lados; deslocamento máximo por lado (§4.3) |
| **F2 — Peito, duas mãos, juntar ao centro** | Duas mãos, sobre o peito | `chest_close` | Parceiro, uma por lado do peito (`breast_l` + `breast_r`) | Juntas — um gesto move as duas | Linha branca vertical no centro; chegada na linha média (§4.2) |
| **F3 — Segurar cabeça** | Uma mão, sobre a cabeça | As que têm a cabeça ao alcance, principalmente `oral` (e `low_front`, cuja zona principal também é a boca; em `free`, onde a cabeça estiver na tela) | Parceiro, uma mão sobre a cabeça | — (uma mão) | Linha mostrando o alcance do movimento da cabeça, para frente até para trás (§4.4) |
| **F4 — Peça, avanço/recuo** | Peça com seta ao longo do eixo | Todas com estação (`oral`, `rear`, `chair`, `low_front`, `prone`, `stand_lean`, `chest_close`) | — (a peça, não uma mão) | — | Linha ao longo do eixo: recuo total até avanço máximo (§4.5) |
| **F5 — Abrir os lados do quadril** | Duas mãos, uma de cada lado do quadril | `rear`, `prone` | Parceiro, uma por lado do quadril (`glute_l` + `glute_r`) | Juntas — um gesto afasta os dois lados | Linha horizontal; abertura máxima (§4.6) |

[FIXO] Notas da tabela:

- **Nenhuma forma prende um lado só.** O travamento por lado não é mais
  oferecido como forma (§6). A independência total lado a lado com dois
  gestos separados continua a existir no arraste direto (dois toques,
  `second_grip`, `gameplay.gd:1503–1504`), fora das formas — e o
  mecanismo de travamento por lado continua a existir para esse arraste
  (§6.4). (As linhas :1497–1502 são o fim do ramo do primeiro agarre,
  `drag_id`.)
- **As mãos dela não são uma forma.** A mão dela é seguidora de alvo por
  iniciativa própria (`_autonomy`, `adult_interaction.gd:1904–1948`,
  `auto_hold`; o seguidor de braço `_follow_oral_grip`). (A linha :1898 é
  `_mood`; `_auto_head` começa em :1949.) O usuário não
  posiciona a mão dela e nenhuma opção a oferece. Se uma forma precisar
  de uma mão sobre a peça junto à boca, é a mão dela por autonomia — não
  uma opção que o jogador escolhe.
- **Em `free`, F1 e F2 não são oferecidas** — não há estação nem ponto de
  interação fixo; oferecem-se F3 onde a cabeça estiver ao alcance e F5
  onde o quadril estiver ao alcance. A regra de visibilidade da §2.1
  decide, em cada quadro, se a âncora está na tela e à frente da câmera.

### 5.2 O que é decisão de autoria e o que é comportamento fixo

| Item | Natureza |
|---|---|
| Textos das instruções (§4.2–§4.6) | [AUTORIA] — o significado é [FIXO], a redação final é do dono |
| Desenho dos glifos dos ícones e do olho | [AUTORIA] — a lista de glifos (§5.4) é [FIXO] |
| Opacidade exata dos ícones em repouso | [AUTORIA] — o princípio "opacidade baixa" é [FIXO] |
| Cor da linha (branca por padrão) e contorno | [AUTORIA] — a visibilidade constante é [FIXO] |
| Quais mãos, onde, juntas ou separadas, por forma | [FIXO] — tabela da §5.1 |
| A linha mostrar o limite real do código | [FIXO] — §4.1 |
| Escolher esconde as outras; a forma trava até soltar/trocar | [FIXO] — §3 |
| Olho liga/desliga só a visualização | [FIXO] — §2.2–§2.4 |
| Remoção dos botões E/D | [FIXO] — §6 |

### 5.3 O que NÃO é oferecido (e por quê)

- **Nenhuma forma move o corpo dela.** Sentar, agachar, rebolar e
  escolher tirar a própria roupa são dela (decisão do dono,
  `CONTROL_INTERFACE_DESIGN.md` §2.4). As formas movem mãos e peça, não
  o corpo.
- **Nenhuma forma escolhe pose.** A troca de pose continua a ser a grade
  de posições e o fade + recarregar (§7.4).
- **Nenhuma forma controla o ritmo do loop.** O ritmo é dela como base e
  o usuário modula pelo arraste — sem slider (decisão do dono,
  `CONTROL_INTERFACE_DESIGN.md` §7, Q2).
- **Nenhuma forma é oferecida na pose depreciada.** `chair_lean` e
  `surface` não são jogáveis e não recebem ícones.

### 5.4 Glifos necessários (lista fechada)

[FIXO] A implementação precisa destes glifos novos em
`gameplay/ui/icons.gd` (dicionário `PATHS`, mesmo estilo dos existentes):

1. `eye_open` — olho aberto (visualização ligada).
2. `eye_closed` — olho fechado (visualização desligada).
3. `hands_hip` — duas mãos, para F1.
4. `hands_chest` — duas mãos, para F2.
5. `hand_head` — uma mão, para F3 (sobre a cabeça).
6. `piece_advance` — peça com seta ao longo do eixo, para F4.
7. `hands_open_hip` — duas mãos, para F5.

O desenho de cada glifo é [AUTORIA].

---

## 6. A remoção dos botões E/D

### 6.1 Onde estão hoje

[FATO] Os botões E/D vivem no controlador de UI:

- `gameplay_ui_controller.gd:275–283` — `add_side_button(index)` cria o
  botão (`"E"` para `index == 0`, `"D"` para `index == 1`, 46×46 px,
  `custom_minimum_size = Vector2(46,46)`) e `_press_side(index)` chama
  `game.toggle_contact_lock(index)`.
- `gameplay_ui_controller.gd:337–357` — `place_sides(left, bottom)`
  posiciona os dois botões em baixo, à esquerda (acima do stick quando
  ele está visível), e chama `refresh_lock()`.
- `gameplay_ui_controller.gd:359–372` — `refresh_lock()` pinta o estado:
  rosa forte (`Color(1,.45,.62,1)`) = ocupado (`busy`); rosa claro
  (`Color(1,.82,.9,.95)`) = armado (`armed`); apagado
  (`Color(1,1,1,.5)`) = livre. O tooltip é "Prender/Soltar E/D".
- `gameplay_ui_controller.gd:153–161` — `blocks_input` inclui
  `side_buttons` (linhas 156–158).
- `gameplay.gd:1393–1398` — `toggle_contact_lock(side)`: se
  `contacts.toggle(side)` arma, só atualiza o visual; se desarma, chama
  `release_side(side)`. `release_side` (`gameplay.gd:1400–1419`) solta o
  contato daquele lado em `hip_contact.held`, em `second_grip` e no
  arraste (`drag_id`/`drag_side`).
- `gameplay.gd:1421–1426` — `side_busy(side)` diz se o lado está ocupado
  (arraste, segundo agarre, ou contato de quadril).
- O estado vive em `gameplay.gd:40`, `contacts := Persist.new()`, com
  `armed:=[false,false]` e `toggle(side)` em
  `gameplay/contact_persist.gd:6–8` (as linhas 3–4 são as variáveis
  `armed`/`owner`); `claim`/`retain`/`transfer`/
  `release_contact`/`disarm` em `contact_persist.gd:10–52`. O arquivo
  tem 52 linhas.

### 6.2 O que fazem hoje

[FATO] Os botões E/D são o **travamento de contato por lado**. Tocar em
"E" arma (ou desarma) o lado esquerdo; tocar em "D", o direito. [A
VERIFICAR] O mapeamento E=esquerdo / D=direito não está confirmado por
uma só fonte: `hip_contact.gd:21` (`side:=int(point.x>0.)`) com `:53`
(`contact_left if side==0`) sugere 0=esquerdo, mas `gameplay.gd:783`
diz "o lado esquerdo é +X" — e os dois usam referenciais diferentes
(espaço da malha vs. espaço do corpo), por isso o sinal pode inverter.
Confirmar o mapeamento antes de remover os botões (ver Apêndice A,
item A6). O mapeamento continua [A VERIFICAR], mas não é mais
pré-requisito de nenhuma forma (F3 não depende dele): ele importa para a
remoção dos botões e para o arraste direto por lado, que continua a
existir fora das formas. Armado, o
lado fica preso: o contato daquele lado é retido (`contacts.retain`,
`contact_persist.gd:10–11`) e pode ser transferido para um agarre fixo
(`contacts.transfer`, `contact_persist.gd:44–46`) quando o gesto termina.
A cor do botão diz o estado: ocupado, armado ou livre (§6.1). Um lado pode
estar preso enquanto o outro está solto — é a pegada por lado, como
controle, mas escondida em dois botões de letra no canto da tela.

### 6.3 O que os substitui

[FIXO] Os botões E/D são removidos e o travamento por lado **não** é
mais oferecido como forma. Não há forma que substitua os botões: o
jogador deixa de prender um lado só por uma opção sobre o corpo.
O mecanismo por baixo continua o mesmo — `contacts` (`Persist`), `armed`,
`claim`/`retain`/`transfer`/`release_contact` — e continua a ser usado
pelo arraste direto por lado (§6.4), não por uma forma. A cor que hoje
diz o estado (ocupado/armado/livre) passa a ser dita pelo contato direto,
não por uma linha de forma: um lado preso mostra-se pela mão presa
naquele lado no arraste direto, sem botão nem linha a dizer o estado.

### 6.4 O que remover, o que manter

[FIXO]

**Remover** (não deixar código morto de um controle que não existe mais):

- `add_side_button`, `_press_side`, `place_sides`, `refresh_lock` e a
  variável `side_buttons` em `gameplay_ui_controller.gd` (linhas 15,
  156–158, 275–283, 337–372).
- As três chamadas a `interface.refresh_lock()` em `gameplay.gd`:
  `:1391` (dentro de `cancel_gestures`, `:1376–1391`), `:1395` e `:1398`
  (dentro de `toggle_contact_lock`, `:1393–1398`).
- As duas chamadas a `add_side_button(0)` / `add_side_button(1)` na
  criação do HUD (`gameplay_ui_controller.gd:125–126`).

**Manter** (o mecanismo, não os botões):

- `contacts` (`Persist`, `gameplay.gd:40`) e todo o
  `gameplay/contact_persist.gd` — o arraste direto por lado usa
  `toggle`/`claim`/`retain`/`transfer`/`release_contact` por baixo;
  nenhuma forma os chama.
- `release_side` (`gameplay.gd:1400–1419`) e `side_busy`
  (`gameplay.gd:1421–1426`) — o arraste direto por lado precisa dos dois.
- `toggle_contact_lock` (`gameplay.gd:1393–1398`) — continua como API
  interna do arraste direto por lado, sem botão. Se o
  nome confundir sem botões, renomear para `set_side_lock(side, locked)`
  é aceitável; o comportamento é o mesmo.

### 6.5 O que acontece com os testes que os referenciam

[FATO] **Verificado no HEAD `2402738`: nenhum teste referencia os botões
E/D hoje.** A busca por `toggle_contact_lock`, `refresh_lock`,
`side_buttons` e `contact_lock` em `DynamicInteraction/game/tests/` não
retorna nenhuma ocorrência. O que existe é `adult_position_test.gd`, que
testa poses e câmera sem tocar nos botões laterais. Portanto não há teste
existente a corrigir — há uma ausência a cobrir: o trabalho tem de
**adicionar** asserções de remoção (ver §8.1, teste T2). Se algum teste
passar a referenciar os botões durante o trabalho, ele está errado e deve
ser atualizado para afirmar a remoção, não o botão.

---

## 7. A arquitetura

### 7.1 Onde o código das affordances vive — recomendação

**[FIXO] Novo módulo `gameplay/affordances.gd` (`extends RefCounted`),
possuído por `gameplay.gd`, com a renderização feita pelo controlador de
UI existente (`gameplay_ui_controller.gd`).** Não criar uma cena nova nem
um nó novo na árvore.

Justificativa, ponto a ponto:

- **Um módulo pequeno e separado, não mais código em
  `adult_interaction.gd`.** Esse arquivo já tem 2.649 linhas e é o centro
  da interação; a camada de affordances é estado de interface (qual forma
  está ativa, quais opções a pose oferece), não física nem arraste. O
  precedente no projeto é `sex_positions.gd` (`extends RefCounted`, tabela
  de poses + estado da câmera) e `contact_persist.gd` (`extends
  RefCounted`, estado do travamento): módulos pequenos de estado, sem nó
  na cena, possuídos por `gameplay.gd`.
- **Não um módulo dentro de `procedural_hands.gd`.** Esse arquivo só
  renderiza mãos (`sync`, `procedural_hands.gd:27–68`): recebe contatos e
  desenha slots. Ele não lê entrada, não conhece poses e não decide
  formas. A affordance decide; `procedural_hands.gd` só desenha o
  resultado.
- **Renderização no controlador existente.** `gameplay_ui_controller.gd`
  já é dono do HUD (`hud`, `create`, `:76–152`), já cria botões
  (`button`, `:37–46`), já posiciona controles (`layout`, `:190–256`) e
  já bloqueia entrada (`blocks_input`, `:153–161`). Os ícones, o olho, a
  linha e a instrução são `Control`s do mesmo `hud`, criados e
  posicionados por ele — como `center` e `restore` já são. Não duplicar
  um segundo sistema de UI.
- **O estado vive em `affordances.gd`; a tela vive no controlador.** O
  módulo expõe: a lista de formas da pose atual, a forma ativa (ou
  nenhuma), a visibilidade do olho, os extremos da linha (em pixels) e a
  instrução da forma ativa. O controlador lê esse estado a cada quadro
  (em `update`, `gameplay_ui_controller.gd:387`, corpo :387–392) e posiciona os
  controles. A separação é a mesma que já existe entre `sex_positions.gd`
  (estado) e `camera_overlay.gd`/`camera_rig.gd` (efeito).

### 7.2 Como se integra a cada sistema

| Sistema | Ponto de integração (arquivo:linha) | Como a affordance o usa |
|---|---|---|
| **Poses** | `sex_positions.gd:48` (`ORDER`), `:83` (`is_deprecated`), `:86–90` (`list_playable`), `gameplay.gd:213` (`select_position`) | A tabela da §5.1 é indexada pela pose atual (`positions.id`). A troca de pose limpa a forma ativa via `cancel_gestures` (`gameplay.gd:1376–1391`). |
| **Controle da peça** | `adult_interaction.gd:1201` (`drag_penis`), `:1018` (`_max_insert`), `:1245` (`touch_pull`) | A forma F4 só configura o gesto: trava o gesto no eixo (a mira já é zero na estação, `:1236–1241`). Não muda o ganho, o limite ou o eixo. A linha de F4 é desenhada a partir de `_max_insert()` — o valor do código, não um valor novo. |
| **Mãos seguidoras** | `gameplay.gd:1676` (`hand_contacts`), `:1717` (`hand_item`), `:1366` (`hands.sync`), `procedural_hands.gd:27` (`sync`) | A forma ativa injeta os seus alvos em `hand_contacts()` — ver a especificação completa em §7.2.1 (ramo novo, antes do bloco de abertura; dicionários construídos por `_hand()`, não por `hand_item()`; alvo = objetivo de `_drag_part()` no `opens` corrente). `sync` não distingue origem — só desenha. A forma não cria um segundo caminho de mãos. |
| **Grab por lado** | `gameplay.gd:40` (`contacts`), `contact_persist.gd:3–52`, `gameplay.gd:1393` (`toggle_contact_lock`), `:1400` (`release_side`), `:1421` (`side_busy`) | Nenhuma forma chama o travamento por lado. O mecanismo (`contacts`, `Persist.armed`, `toggle_contact_lock`, `release_side`, `side_busy`) continua a existir e é usado pelo arraste direto por lado (§6.4). |
| **Identificação da parte** | `adult_interaction.gd:1127` (`part_at`), `:1106` (`anchor`) | Os ícones usam `anchor(kind)` + `camera.unproject_position()` para se posicionar, e a regra de visibilidade (§2.1) é a mesma de `part_at` (na tela, à frente da câmera, raio 26 px). |
| **Arraste direto** | `adult_interaction.gd:1171` (`begin_touch`), `:1183` (`begin_grab`), `:1201` (`drag_penis`), `gameplay.gd:1469` (`start_gesture`) | O arraste direto não lê o estado das affordances. Um gesto novo solta a forma ativa antes de começar (§3.4). Nenhum caminho de `drag_penis` é alterado. |
| **Botão do canto superior direito** | `gameplay_ui_controller.gd:103` (`center`), `gameplay.gd:448` (`recenter`), `gameplay.gd:1247` (`restore_preferences`) | O olho é um botão novo ao lado de `center` (§2.2). `recenter()` não muda. `restore_preferences()` continua a chamar `recenter()` — o caminho de reset de fábrica **não muda** e não passa pelo olho. |
| **Ícones** | `gameplay/ui/icons.gd` (`PATHS`) | Sete glifos novos (§5.4). Nenhum glifo existente muda. |

### 7.2.1 A injeção da forma em `hand_contacts()` — especificação

[FIXO] O caminho é UM só — um ramo novo em `hand_contacts()`
(`gameplay.gd:1676–1692`), colocado depois do ciclo de
`hip_contact.held` (:1683–1685) e antes do bloco de abertura
(:1686–1689):

- **Onde entra o ramo novo.** Em `hand_contacts()`, não via
  `hip_contact.held` nem via `touch_part` forjado. Porquê: forjar
  entradas em `hip_contact.held` também alimentaria o controlador de
  deformação por lado — `hip_contact.step()` escreve as formas de
  mistura `contact_left`/`contact_right` a partir da pressão dos
  contatos retidos (`hip_contact.gd:43–53`) — e obrigaria a reconstruir
  o ponto por `surface_from_pixel()` (`gameplay.gd:1751–1755`); forjar
  `touch_part` sequestraria o caminho do arraste vivo — `_drag_part()`
  (`adult_interaction.gd:1878–1896`) aplica agarramentos e força
  central a partir de `touch_part`, e `hand_points()` (:2571–2589)
  devolve uma só mão e só quando `touch_part != ""`. O ramo novo só lê
  o estado da forma e acrescenta dicionários à lista `found`; nenhum
  outro caminho muda.
- **Os dicionários da forma NÃO passam por `hand_item()`.** São
  construídos com o mesmo construtor que `hand_points()` usa — `_hand()`
  (`adult_interaction.gd:2609`, corpo :2610–2613) — com
  `mesh="sketchfab"`. Porquê: `hand_item()` (`gameplay.gd:1717–1749`)
  calcula `curl` a partir de `contact_travel`/`contact_age` por id
  (:1718–1720), `normal` a partir do corpo agarrado ou, sem corpo, de
  `point − câmera` (:1734–1736), `slide` a partir de `contact_delta`
  (:1741–1743) e `side` a partir da metade da tela do pixel do ponteiro
  (:1746–1748). Um contato de forma não tem id de gesto vivo — por
  `hand_item()` receberia `curl` 0,06 (mão quase aberta), `side` da
  posição do rato e `slide` zero. Os dicionários da forma levam: `id`
  negativo e estável por posição da forma (−60 para a primeira mão,
  −61 para a segunda — estáveis entre quadros, porque `sync` usa o `id`
  como chave do slot em `procedural_hands.gd:27–68` e um `id` que muda
  a cada quadro recria a mão; sem colisão com os ids vivos (≥ 0), com
  `PINNED_SECOND` (−5, `gameplay.gd:45`), com `HAND_ID_TOUCH` (−42,
  `adult_interaction.gd:2597`) nem com os ids de apresentação −50/−51;
  chamar `_hand()` sempre com o `id` explícito — o omisso cunha um id
  novo a cada chamada, :2610–2612); `point` pela fórmula abaixo;
  `normal = (point − câmera.global_position).normalized()` (a mesma
  direção que `hand_points()` usa em :2581, palma para dentro do
  corpo); `curl` 0,62 (o mesmo valor da mão de toque em `hand_points()`
  :2581); `side` `"l"`/`"r"` pelo sufixo da parte (`_l` → `"l"`);
  `mesh="sketchfab"`. Para a F3 (cabeça), que não tem sufixo de lado, o
  `side` do dicionário é [A VERIFICAR]. Por o ramo ficar antes do bloco de abertura
  (:1686–1689), os dicionários da forma recebem a mesma normalização
  de `aperture` que os contatos de arraste quando há dois ou mais
  contatos; com uma só mão de forma (F3), `aperture` fica no omisso de
  `_hand()`, 0,8.
- **O alvo 3D exato da mão da forma é o objetivo de `_drag_part()` no
  `opens` corrente — não a âncora nua — para as formas de peito e
  quadril; a cabeça (forma F3) não passa por `_drag_part()` (ver o
  terceiro item abaixo).** A âncora nua é a posição de
  repouso (`opens = 0`); mal o gesto da forma puxa (`opens > 0`),
  `_drag_part()` desloca o ponto de agarramento exatamente pelos termos
  abaixo, e uma mão deixada na âncora ficaria a flutuar fora da
  superfície deslocada. Com `opens = clampf(pow(maxf(touch_pull,
  .001), .85), 0, 1)` (`adult_interaction.gd:1879`) e `side = −1.` se a
  parte termina em `"l"`, senão `1.` (`:1882` / `:1889`):
  - quadril/nádega (`glute_l`/`glute_r`): `anchor(part) +
    câmera.global_basis.x * side * 0,105 * opens −
    câmera.global_basis.z * 0,030 * opens`
    (`adult_interaction.gd:1892`);
  - peito (`breast_l`/`breast_r`): `anchor(part) −
    câmera.global_basis.z * 0,060 * opens +
    câmera.global_basis.x * 0,020 * side * opens`
    (`adult_interaction.gd:1884–1886`);
  - cabeça (forma F3): a âncora é `anchor("oral")`, o ponto da boca
    (papel `head`, `adult_interaction.gd:1106`), e a cabeça move-se por
    `core.apply_grip("head", ...)` como em `_auto_head`
    (`adult_interaction.gd:1949`). [A VERIFICAR] A fórmula exata do
    deslocamento da cabeça pelo gesto (quanto a cabeça avança/recua e
    qual o alcance máximo que a linha mostra) não existe no código —
    nenhum caminho de arraste move a cabeça hoje; o implementador tem de
    a definir antes de implementar F3 (ver §4.4).
  O `touch_pull` que alimenta `opens` é o do gesto da forma (a forma
  reutiliza as mesmas variáveis do arraste); com a forma ativa e sem
  gesto, `opens = 0` e o alvo é a âncora. F4 não injeta mãos (a peça, não
  uma mão). A F5 injeta duas mãos, uma por lado do quadril
  (`glute_l`/`glute_r`), com o alvo da fórmula do quadril acima
  (`adult_interaction.gd:1892`). Ao soltar a forma, o ramo deixa de emitir e
  `sync` desvanece os slots (`procedural_hands.gd:60–69`). A injeção
  não lê o estado do olho (§2.3): com o olho fechado a forma continua
  ativa e as mãos ficam nela — só os ícones, a linha e a instrução se
  escondem.

### 7.3 O que a implementação NÃO pode fazer

[FIXO]

- Não criar um segundo sistema de mãos, um segundo travamento por lado,
  nem um segundo arraste. As affordances configuram os sistemas que já
  existem; não os duplicam.
- Não escrever no esqueleto nem no Active Body. A forma define alvos de
  mãos seguidoras e limites de gesto — nunca forças nem poses de ossos.
- Não mudar `drag_penis`, `begin_touch`, `begin_grab`, `_drag_part`,
  `_max_insert`, `AIM_LIMIT` nem `AIM_GAIN`. Os limites que a linha
  mostra são os que o código já impõe; se um limite estiver errado, o
  defeito é do limite, não da linha — e corrige-se noutro trabalho, com
  a sua própria medição.
- Não tocar em `recenter()` nem em `restore_preferences()`.
- Não inventar sistema que `ARCHITECTURE.md` não lista. Se o código
  divergir desta especificação, o código manda e a especificação é
  corrigida no mesmo trabalho.

### 7.4 O que NÃO muda

[FIXO]

- **Active Body continua a ser a única autoridade motora do corpo.**
  (Regra da casa, `AGENTS.md`, seção Arquitetura.) Nenhuma affordance
  move o corpo, aplica força nele ou escreve nos seus ossos.
- **O arraste direto continua funcionando exatamente como hoje** — com a
  visualização ligada ou desligada (§2.4).
- **A troca de pose continua a ser fade + recarregar** (decisão
  registrada; `select_position`, `gameplay.gd:213`, com o fade em
  `_step_fade`). As affordances não criam transição nova nem mudam a
  existente.
- **A câmera continua como está.** A órbita por joystick (§8.2 do
  documento de desenho) é outro trabalho; este não mexe em
  `STATION_YAW`, `STATION_PITCH_*`, `framing` nem `camera_rig`.
- **As mãos dela continuam a ser dela.** Nenhuma forma as posiciona.
- **`_presentation_hands()` não volta a mostrar mãos.** A função hoje
  retorna lista vazia (`adult_interaction.gd:2428–2457`, "Nenhuma mão de
  apresentação em nenhuma pose") por decisão do dono. As mãos das formas
  entram por `hand_contacts()`/`hand_points()`
  (`adult_interaction.gd:2571–2589`), não por `_presentation_hands()`.

---

## 8. Testes: o que adicionar e o que atualizar

Todos os testes são `SceneTree` (`extends SceneTree`, `quit(0/1)` no fim),
no padrão dos testes existentes. Ver §9.1 para o comando.

### 8.1 Teste novo — `tests/s25_affordances_test.gd`

[FIXO] Um único arquivo novo, com estas asserções (cada `check` é uma
asserção com rótulo, no padrão de `tests/s25_partner_hands_test.gd`):

**T1 — O olho existe e está no canto superior direito.**
Afirma: `interface` tem um botão de olho; o seu tamanho é 44×44; a sua
posição é o canto superior direito do `hud` (à direita do botão
`center`); o seu glifo inicial é olho aberto.

**T2 — Os botões E/D não existem mais.**
Afirma: `interface.side_buttons.is_empty()`; `interface` não tem método
`add_side_button`, `refresh_lock` nem `place_sides`; `game` não tem
botões laterais visíveis em nenhum layout (compacto e não compacto).
(Esta é a asserção de remoção da §6.5 — nenhum teste a fazia antes.)

**T3 — O olho desliga só a visualização.**
Afirma: com o olho fechado, nenhum ícone de opção está visível e nenhuma
linha está visível; com o olho fechado, `begin_penis_touch` num pixel
sobre a peça continua a retornar `true` e `begin_touch` num pixel sobre
`breast_l` continua a retornar `true` (o grab direto não lê o olho).

**T4 — Escolher uma opção esconde as outras.**
Afirma: em `chest_close`, com o olho ligado, os ícones F2 e F4 estão
visíveis — são as formas que `chest_close` oferece (§5.1); F3 não aparece
ali. Ao escolher F2, o ícone F4 some e a linha central fica
visível; a instrução de F2 está visível.

**T5 — A forma trava as mãos na definição.**
Afirma: com F1 ativa em `rear`, `hand_contacts()` contém dois contatos
com `side` `"l"` e `"r"` e pontos próximos de `anchor("glute_l")` e
`anchor("glute_r")`; com F3 ativa em `oral`, `hand_contacts()` contém um
contato na cabeça, com ponto próximo de `anchor("oral")` (o ponto da
boca, papel `head`). O travamento por lado (`contacts.armed`) não é
afirmado aqui: nenhuma forma o usa — ele pertence ao arraste direto por
lado (§6.4), e a sua verificação (mapeamento E/D) continua no Apêndice A,
item A6.

**T6 — Soltar devolve as opções; trocar muda a forma.**
Afirma: soltar F1 (pelo controle de soltar da linha) faz os ícones
voltarem e `hand_contacts()` deixar de conter os contatos da forma;
escolher F5 depois de F1 troca direto, sem estado intermédio sem forma;
iniciar um arraste direto solta a forma ativa antes de o arraste assumir.

**T7 — A linha mostra o limite real do código.**
Afirma: com F4 ativa, os extremos da linha em pixels correspondem, por
`camera.unproject_position`, aos dois pontos 3D do tip no avanço 0 e no
avanço máximo — ao longo do eixo de entrada que `_place_attached()`
usa (`adult_interaction.gd:961–963`: `tip_at = target + tip_dir *
(standoff − advance)`; ou seja, os extremos são `target + tip_dir *
standoff`, no recuo total, e `target − tip_dir * INSERT_PAST`, no avanço
máximo, com `INSERT_PAST` = 0,068 m em `:101` e `standoff =
_pose_standoff()` em `:1012–1016`). Na prática o teste fixa o avanço em
0 e em `_max_insert()`, deixa `_place_attached()` posicionar a peça,
lê `tip.global_position` e projeta — não recalcula o eixo à mão. No
`chest` o eixo é o "up" do peito (`:868`, o tip desliza pelo decote com
`_pose_advance()`); na oral, `tip_dir` é a direção para a câmera. Com
F2 ativa em `chest_close`, a linha é vertical na tela e passa pelo
ponto médio entre `anchor("breast_l")` e `anchor("breast_r")`; com F5
ativa em `rear` (ou `prone`), a linha horizontal corresponde à abertura
máxima dos lados do quadril: os extremos da linha são as projeções dos
dois alvos no `opens` máximo — `anchor("glute_l")` e `anchor("glute_r")`
deslocados pela fórmula do quadril (`adult_interaction.gd:1892`,
`câmera.x × lado × 0,105 × opens − câmera.z × 0,030 × opens`, com
`opens = 1`) — e a linha passa pelo ponto médio do quadril.

**T8 — Troca de pose limpa a forma.**
Afirma: com F1 ativa em `rear`, `select_position("prone")` solta a forma
e recalcula as opções da nova pose (os ícones de `prone` aparecem, os de
`rear` não).

**T9 — A forma não move o corpo.**
Afirma: com qualquer forma ativa e sem gesto do jogador, a pelve não se
desloca além do assentamento (mesma tolerância de repouso usada pelo
teste de mãos do parceiro: janela de 120 quadros, `hi.y - lo.y < 0,004`,
deslocamento horizontal < 0,010 m). "Nenhum osso recebe escrita da
affordance" observa-se assim: (a) corrida diferencial — a mesma pose,
sem gesto do jogador, na mesma janela de 120 quadros, duas vezes (forma
ativa vs. nenhuma forma), comparando as transformações globais de todos
os ossos do esqueleto e da pelve; a diferença máxima entre as duas
corridas tem de ficar dentro da mesma tolerância de repouso acima — se
a forma escrevesse num osso, as corridas divergiriam; (b) verificação
estática — `affordances.gd` não referencia nenhuma API de escrita em
ossos (`Skeleton3D`, `set_bone_*`, `set_blend_shape_*`): a busca tem de
retornar zero ocorrências. A forma só injeta alvos em `hand_contacts()`
(§7.2.1).

### 8.2 Testes existentes — o que muda

| Teste | O que muda |
|---|---|
| `tests/adult_position_test.gd` | **Nada nas asserções existentes** (verificado: não referencia E/D). **Adicionar** ao fim: a asserção T2 (ausência dos botões E/D) — ou manter T2 só no teste novo e deixar este arquivo intacto. Recomendado: deixar este arquivo intacto e pôr T2 só em `s25_affordances_test.gd`, para o teste de poses não ganhar responsabilidade de UI. |
| `tests/s25_partner_hands_test.gd` | **Não mudar as asserções (a)/(c).** Sobre a asserção (b) — ver [A VERIFICAR] no Apêndice A: antes de qualquer mudança, rodar o teste no HEAD e registrar o baseline. A affordance não depende de `_presentation_hands()`. |
| `tests/direct_touch_test.gd` | **Não mudar.** É a rede de segurança do arraste direto: tem de continuar verde sem nenhuma alteração, provando que o grab direto não foi tocado. |
| `tests/adult_gameplay_test.gd` | **Não mudar.** Regressão geral da interação; rodar depois do trabalho. |

### 8.3 Regra de ouro dos testes

[FIXO] Nenhum teste é afrouxado para ficar verde (regra da casa,
`VALIDATION.md`: "Afrouxar asserção para ficar verde" está na lista do
que não repetir). Se T7 falhar porque a linha não bate com
`_max_insert()`, o defeito é da linha — corrige-se a linha. Se T3 falhar
porque o grab direto passou a ler o olho, o defeito é da integração —
corrige-se a integração.

---

## 9. Verificação

### 9.1 Como o implementador prova que funcionou (headless)

[FATO] O projeto usa Godot 4.7.2, binário em
`~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`
— a partir do checkout (`proj-5802/`), `../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` —
e testes `SceneTree` sem `--quit-after` (um processo Godot por vez no mesmo
projeto — regra da casa, `AGENTS.md`).

```bash
# 1. Verificação de sintaxe de cada arquivo novo/alterado (sem rodar o jogo).
# O `--path` (ou o `cd` prévio para DynamicInteraction/game) é obrigatório
# para que `res://` resolva:
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --check-only --path DynamicInteraction/game --script res://gameplay/affordances.gd
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --check-only --path DynamicInteraction/game --script res://gameplay/gameplay_ui_controller.gd

# 2. O teste novo (a partir de DynamicInteraction/game):
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path DynamicInteraction/game \
  -s res://tests/s25_affordances_test.gd

# 3. Regressão — os testes que tocam o mesmo código, um de cada vez:
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path DynamicInteraction/game \
  -s res://tests/adult_position_test.gd
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path DynamicInteraction/game \
  -s res://tests/s25_partner_hands_test.gd
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path DynamicInteraction/game \
  -s res://tests/direct_touch_test.gd
../godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path DynamicInteraction/game \
  -s res://tests/adult_gameplay_test.gd
```

[FIXO] Critério de aceite headless: o teste novo passa com zero falhas e
os quatro de regressão passam sem nenhuma alteração nas suas asserções.
Teste verde não é aprovação no aparelho (§9.2) — é só a prova de que a
lógica está certa.

**Antes de começar**, o implementador roda `s25_partner_hands_test.gd`
no HEAD limpo e anota o resultado (ver Apêndice A, item A2). Se ele já
falhar no HEAD limpo, o trabalho não o "quebrou" — regista-se o baseline
e não se mexe nas suas asserções para o fazer passar.

### 9.2 O que o dono verifica no aparelho (Galaxy S25)

O aparelho é o juiz (regra da casa, `AGENTS.md`: "Android decide a
experiência"; "Teste verde não aprova"). O pacote sai de
`DynamicInteraction/package_integration.py`, de um commit — nunca da
árvore suja. No aparelho, o dono verifica, nesta ordem:

1. **Os ícones aparecem e não poluem.** Em cada pose jogável, os ícones
   estão sobre as partes certas, com opacidade baixa, sem cobrir o rosto
   nem o ponto de interação.
2. **O olho funciona.** Olho fechado: ícones e linha somem; o grab direto
   continua igual. Olho aberto: tudo volta.
3. **Escolher trava a forma.** Ao escolher F1 no quadril, as duas mãos
   ficam uma de cada lado e um só gesto move as duas. Ao escolher F2 na
   frontal aproximada, a linha branca vertical aparece no centro e
   arrastar para cima junta os lados ao centro.
4. **A linha mostra o limite real.** Na peça, a linha vai do recuo total
   ao avanço máximo — e a peça para mesmo onde a linha termina. Se a peça
   for além da linha, o defeito é do limite, não da linha.
5. **Os botões E/D sumiram.** Não há mais "E" nem "D" em baixo, à
   esquerda, em nenhum layout (retrato/paisagem, compacto/não compacto).
6. **Nada regrediu.** As poses, a câmera, o arraste direto e as mãos
   flutuantes comportam-se como antes do trabalho.

---

## Apêndice A — divergências encontradas no HEAD `2402738`

Ler antes de implementar. Nenhuma delas bloqueia o trabalho; todas
mudam o que o implementador deve assumir.

**A1. `adult_position_test.gd` não referencia os botões E/D.**
A tarefa original afirmava que o teste referencia `toggle_contact_lock`
/ E-D. Verificado por busca no HEAD: zero ocorrências de
`toggle_contact_lock`, `refresh_lock`, `side_buttons` ou `contact_lock`
em `DynamicInteraction/game/tests/`. Consequência: não há teste a
corrigir — a asserção de remoção (T2, §8.1) é trabalho novo.

**A2. `_presentation_hands()` retorna lista vazia — o teste de mãos do
parceiro afirma o contrário.**
`adult_interaction.gd:2428–2457` (`_presentation_hands`) retorna `[]`
sempre ("Nenhuma mão de apresentação em nenhuma pose", decisão do dono,
S25 round 4). Mas `tests/s25_partner_hands_test.gd` (b) afirma que em
`prone` os ids `-50`/`-51` estão em `_presentation_hands()`. As duas
coisas não podem ser verdadeiras ao mesmo tempo no HEAD. Antes de mexer
em qualquer teste, rodar `s25_partner_hands_test.gd` no HEAD limpo e
registrar o baseline. A affordance **não** depende de
`_presentation_hands()` — as mãos das formas entram por
`hand_contacts()` / `hand_points()` (§7.2).

**A3. Não existe ícone de olho em `icons.gd`.**
Busca por `eye` em `gameplay/ui/icons.gd`: zero ocorrências. Os sete
glifos da §5.4 são todos novos.

**A4. Números de linha da tarefa original vs. HEAD — TODAS as citações
de `sex_positions.gd` estavam erradas.**
`POSITIONS` é `:13–46` (não `:4–36`), `ORDER` é `:48` (não `:37`),
`is_deprecated` é `:83`, `list_playable` é `:86–90` e `select` é
`:100–113` (não `:61–68` / `:64–68` / `:71–83` — esses intervalos nem
cobrem as funções que nomeavam). Em consequência estavam erradas também
as linhas de poses citadas a partir da tabela: `chest_close` :45 (não
:34), `rear` :29, `chair` :34, `prone` :43, `stand_lean` :44 (não
:19,25,31,32), `chair_lean` :41 e `surface` :46 (não :29,35). As demais
citações da tarefa original conferem: `gameplay.gd:213`
`select_position`, `:448` `recenter`, `:1247` `restore_preferences`,
`:1393` `toggle_contact_lock`; `adult_interaction.gd:49` `AIM_LIMIT`,
`:57` `AIM_GAIN`, `:1245` `touch_pull`, `:1878` `_drag_part`,
`gameplay_ui_controller.gd:103` botão central, `:275` `add_side_button`,
`:359` `refresh_lock`. Duas correções adicionais encontradas na revisão:
`_presentation_hands()` está em `adult_interaction.gd:2428`, não em
`:2588–2589` (essas linhas são o comentário dentro de `hand_points()`
que a referencia); `begin_touch` está em `:1171`, `begin_grab` em
`:1183`, `drag_penis` em `:1201`, `_penis_hit` em `:1151`, `part_at` em
`:1127` — todos conferem. Outras correções de citação feitas nesta
revisão: `_penis_hit` é `:1151–1164` (não `:1151–1169`),
`restore_preferences()` é `:1247–1260` (não `:1247–1262` — :1262 é
`save_preferences()`), e `AIM_LIMIT` é ±30° de mira, não 30 px (ver
§4.1).

**A5. O botão do canto superior direito tem dois destinos.**
O olho (§2.2) e o "voltar à visão padrão" do §8.2.1 do documento de
desenho querem o mesmo canto. Esta especificação resolve o conflito
reservando os dois lugares lado a lado (§2.2) e deixando o comportamento
de `recenter()` intacto. O trabalho do joystick/câmera (§8.2/§8.2.1) é
outro lote e não faz parte deste documento.

**A6. [A VERIFICAR] O mapeamento E=esquerdo / D=direito.**
Duas fontes apontam em sentidos que podem divergir porque usam
referenciais diferentes: `hip_contact.gd:21`
(`side:=int(point.x>0.)`) com `:53` (`contact_left if side==0`)
sugere o índice 0 como esquerdo (no espaço da malha, antes do skin);
`gameplay.gd:783` diz "o lado esquerdo é +X" (no espaço do corpo). Se
o espaço da malha espelhar o do corpo, o índice 0 é o direito.
Confirmar com uma sonda (um contato conhecido do lado esquerdo e o
`side`/`armed` resultante) antes de remover os botões; o mapeamento
importa para a remoção dos botões (§6) e para o arraste direto por lado,
que continua a existir fora das formas. Nenhuma forma depende dele: §6.2
e T5 não são mais condicionais a esta verificação.

---

## Apêndice B — pontos de integração (índice rápido)

| Ponto | Arquivo:linha |
|---|---|
| Botão central (canto superior direito, 44×44) | `gameplay_ui_controller.gd:103`, `:219–220` |
| Botões E/D (criação, toque, posição, estado) | `gameplay_ui_controller.gd:275–283`, `:337–357`, `:359–372` |
| `blocks_input` (inclui botões laterais) | `gameplay_ui_controller.gd:153–161` |
| `select_position` (troca de pose, fade) | `gameplay.gd:213` |
| `recenter()` (não muda) | `gameplay.gd:448–455` |
| `restore_preferences()` (chama `recenter()`; não muda) | `gameplay.gd:1247–1260` |
| `cancel_gestures` (limpa gestos e formas) | `gameplay.gd:1376–1391` |
| `toggle_contact_lock` / `release_side` / `side_busy` | `gameplay.gd:1393–1398`, `:1400–1419`, `:1421–1426` |
| `hand_contacts()` / `hand_item()` | `gameplay.gd:1676–1692`, `:1717` |
| `contacts` (`Persist`) | `gameplay.gd:40`, `gameplay/contact_persist.gd:3–52` |
| `part_at` / `anchor` | `adult_interaction.gd:1127–1150`, `:1106` |
| `_penis_hit` / `begin_touch` / `begin_grab` / `drag_penis` | `adult_interaction.gd:1151–1164`, `:1171–1181`, `:1183–1193`, `:1201–1246` |
| `touch_pull` (85 px = total) / `opens` | `adult_interaction.gd:1245`, `:1879` |
| `_drag_part` (alvos e forças por lado) | `adult_interaction.gd:1878–1896` |
| `_max_insert()` / `ZONE_DEPTH` / `AIM_LIMIT` / `AIM_GAIN` | `adult_interaction.gd:1018–1019`, `:52`, `:49`, `:57` |
| `hand_points()` / `_hand()` / `_presentation_hands()` | `adult_interaction.gd:2571–2589`, `:2609` (definição), corpo `:2610–2613`, `:2428–2457` |
| `partner_hands` (padrão ligado) | `adult_interaction.gd:2608` |
| `procedural_hands.gd` `sync` (só desenha) | `procedural_hands.gd:27–68` |
| Poses (`POSITIONS`, `ORDER`, `list_playable`, `select`) | `sex_positions.gd:13–46`, `:48`, `:86–90`, `:100–113` |
| Ícones existentes (sem olho) | `gameplay/ui/icons.gd` (`PATHS`) |
| Testes | `tests/s25_partner_hands_test.gd`, `tests/adult_position_test.gd`, `tests/direct_touch_test.gd`, `tests/adult_gameplay_test.gd` |
