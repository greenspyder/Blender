# Prompt — corrigir os 6 defeitos do teste S25 + affordances (a partir de `4804c0c`)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch
`rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual —
um chat novo não tem os commits e as edições locais.)

Você é um desenvolvedor Godot / artista técnico 3D. O dono testou o ZIP `a3c6f69` no aparelho
(Galaxy S25) e reportou 6 defeitos. A auditoria do código atual (commit `4804c0c`) encontrou
a causa de todos eles, com medidas. A sua tarefa é **corrigir os 6 defeitos + os itens de
affordances abaixo**, partindo do `4804c0c`.

## Ponto de partida

- **Parta do HEAD `4804c0c`** (o remoto atual: contato/abertura + detalhes + poses refeitas).
- **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como
  referência e fallback, nada dela é apagado, renomeado ou alterado. Nenhum número, peso ou
  banda medido numa personagem é copiado para a outra: cada valor da Burnice tem de ser medido
  na malha e no rig dela.
- O push voltou a funcionar. **Este prompt autoriza o push** dos commits deste trabalho.
- **Evite muitos testes:** meça só os portões listados abaixo (sondas curtas, uma por defeito)
  e faça só a verificação básica no fim. **Não rode as suítes de testes; elas são rodadas
  por aqui.**

## Primeiro passo (leitura obrigatória, antes de tudo)

Leia `BURNICE_HANDOFF.md` na raiz do repo, `docs/SIMILARITY.md` (os alvos de semelhança) e
`docs/AFFORDANCES.md` (a especificação das opções de interação, 1115 linhas). Depois instale
as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia
a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem
sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na
raiz do repo e em `phase-2-1-2/proj-5802/`.

## Parte A — Os 6 defeitos do teste S25 (com causa e portão)

### A1. A forma F2 (juntar os dois lados do tórax) não funciona

O que o dono viu: em `chest_close`, juntar os dois lados do tórax não faz nada.

A cadeia gesto→`pull`→driver **funciona** (`pull=1,0`, morph a 1,0). O que quebra é a
jusante, em três pontos:

- (a) O morph `breast_press_*` tem pico de só **6,1 mm** e empurra **PARA FORA**
  (`gameplay/opening_morph.gd:195-196, 238-244`) — o oposto de juntar. A separação entre
  as âncoras é 155,5 mm; o deslocamento máximo é ~4% dela, invisível.
- (b) `breast_shear_l/r` **não existem** (só 5 morphs no `morph_cache` da Burnice:
  `VaginaOpen`, `breast_press_l`, `breast_press_r`, `hip_press`, `mouth_open`) — o shear
  a 1,0 é descartado pelo guarda `morph_cache.has(smorph)`.
- (c) `chest_goal` (`gameplay/affordances.gd:143-149`) afasta as mãos: a `pull=1` ficam a
  **195,5 mm** (âncoras 155,5 mm) e 56 mm atrás do ponto de contacto.

Conserto: autorar um morph de **junção** por lado (deslocamento medial, para a linha
média, com alcance de centímetros medido na malha da Burnice — o `breast_press_*` atual
não serve, não reutilizar o sentido dele); autorar `breast_shear_l/r` (ou ligar o
`hand_shear` existente ao morph de junção); corrigir `chest_goal` para puxar cada mão
**para a linha média** à medida que o `pull` cresce e parar **na superfície** (não no
eixo da câmera). Portão: a `pull=1`, cada lado do tórax desloca-se ≥ ~20 mm para a
linha média (vértices medidos, não âncoras de osso).

### A2. A peça não segue o eixo do tórax em `chest_close`

O que o dono viu (print): peça na vertical entre os dois lados do tórax, com a massa
maior em cima e a haste descendo até à parte de baixo do corpo — lida como "ponta para
baixo".

Medido: haste a **73,5° do `up` do tórax**, tip **21,3 mm ABAIXO** do ponto médio do
tórax ao longo do `up` (o desenho `CHEST_TIP_UP` pede +78 mm acima, em direção ao
queixo). Causa (`gameplay/adult_interaction.gd:1020-1145`, ramo da estação): o
`approach` do tórax é a linha **lente → alvo**, nivelado por `_approach_level` — **não
há nenhum termo de eixo do tórax**; o `CHEST_TIP_UP` nunca é usado na colocação (só na
linha da F2, `gameplay/affordances.gd:179-186`); o `standoff` (0,075,
`gameplay/sex_positions.gd:57`) põe o tip 75 mm à frente do ponto médio em vez de acima
dele. O ramo vertical dedicado que existia em `d39d7e2` (haste seguia o `up` do tórax,
tip 86 mm acima do ponto médio) foi **apagado pelo commit `ed95646`** e substituído
pelo caminho genérico.

Nota: o "mira 1,2° em `chest_close`" do relatório anterior é uma **má atribuição** —
1,2° é a haste vs o eixo do canal nas poses de engate; em `chest_close` o mesmo ângulo
é 88,6°, que não mede mira (a zona é `"chest"`, nunca entra no ramo do canal).

Conserto: dar à zona `"chest"` um eixo próprio em `_place_attached`: `approach = up`
do tórax (tip para o queixo), tip a `CHEST_TIP_UP × leg` acima do ponto médio ao longo
desse `up`, com o `standoff` só como recuo frontal. Restaurar o ramo vertical (ou
equivalente). Portão: haste vs `up` do tórax ≤ ~10°, tip +78 mm acima do ponto médio
ao longo do `up`, em `chest_close` assentada ≥ 10 s (**declarar o caminho de chegada** —
o estado depende da transição: direto do boot dá 73,5°/−21,3 mm; após `stand_lean` dá
87,0°/−3,9 mm). Re-medir também a projeção na tela (a peça tem de se ler como barra
vertical com o tip em cima, não como tracinho escorçado).

### A3. A mira está invertida 180° nas poses de engate (+ cabeça/mão/yaw/rosto)

**A3a. Mira invertida (o defeito mais grave).** Em `prone`/`rear`/`chair`/`stand_lean`,
a haste está a **178,8° do canal real** (`+pelvis.y`) e o tip fica **45–69 mm fora** da
âncora, sem engajar. Causa: duas definições contraditórias do mesmo eixo coexistem no
código — `_zone` (`adult_interaction.gd:1545+`) usa **`+pelvis.y`** (confirmado
geometricamente: âncora→origem-do-centro alinha com `+y` a 0,98 em todas as poses),
mas `_anatomical_inward` (`adult_interaction.gd:907-912`) e `OpeningMorph._inward`
(`gameplay/opening_morph.gd:294-302`) retornam **`−pelvis.y`** (invertido por `7376bd8`;
o tubo do morph é escavado ao longo do eixo invertido). `a3c6f69` mirou com peso 0,98
no eixo errado. O "mira 1,2°" do refazimento foi medido contra o eixo invertido —
contra o canal real a mira **piorou** (146° → 178,8°).

Conserto: unificar as duas definições no eixo correto (`+pelvis.y`, o que `_zone` usa
e a geometria confirma) — reverter o flip do `7376bd8` em `_anatomical_inward` e em
`OpeningMorph._inward` (o tubo do morph passa a ser escavado ao longo do eixo correto).
Portão: haste vs `+pelvis.y` ≤ ~5° e profundidade `_zone` ≥ 0 (tip dentro da âncora)
nas quatro poses, assentadas ≥ 10 s.

**A3b. `oral`: cabeça e mão.** Cabeça a +28,2° (pedido −30°, no limite, rosto para
baixo) e mão que deriva após o `auto_hold` (69 mm aos ~3 s → 106 mm aos 10 s). Causa:
`a3c6f69` desabilitou `_lean`/`_auto_head` por inteiro (`adult_interaction.gd` ~2024,
~2155) — o `_lean` era o que puxava o rosto para cima (demais, até −60°); removido
por inteiro em vez de corrigido em magnitude, a cabeça cai para frente até o clamp.
Conserto: restaurar `_lean`/`_auto_head` na oral com magnitude corrigida (não
desabilitar por inteiro). Investigar a deriva da mão pós-`auto_hold` (o alvo do grip
desloca-se à medida que `auto_hold` sobe, `_oral_grip_point()`,
`adult_interaction.gd:2803`). Portão: pitch da cabeça dentro de ±10° do pedido em
regime; palma→alvo ≤ ~80 mm sem deriva para fora após o `auto_hold`. **Nota de
método:** a oral é cíclica (a satisfação sobe até 100, há clímax e reset, ~25 s) e a
base do corpo nunca estabiliza — medir numa janela definida do ciclo, não num "t+10"
arbitrário.

**A3c. `low_front`: yaw e mão.** Mão a ~150–167 mm (não 34 mm) e yaw do tórax a
−27°…−31° (não −3°, deriva ≈ −0,5°/s sem parar). Causa: sobre-correção de −24° no yaw
do tórax (`gameplay.gd`, preview de `low_front`) + deriva pós-`auto_hold` (mesma causa
da oral). Conserto: corrigir a sobre-correção de yaw e a deriva da mão. Portão: yaw do
tórax dentro de ±5° do pedido e palma→alvo ≤ ~80 mm em regime.

**A3d. `prone`: rosto para o chão.** `face_up` −0,82 (rosto para o chão). Causa: o
pedido de cabeça passou de (28°, 40°) para (0, 0, 0) em `5fba763`
(`gameplay.gd:735-775`) — o yaw de 40° era o que virava o rosto para o lado.
Conserto: restaurar um yaw de cabeça que vire o rosto para o lado, sem reintroduzir o
apoio da cabeça no chão. Portão: `face_up` ≥ ~0 com a cabeça fora do apoio.

**A3e. `free`: torção persiste e deriva.** Yaw +1,4° → −7,4°, roll do tórax até
−21,2°. Conserto: isolar a causa da deriva lenta antes de mexer; registar, não
ajustar o número para bater.

**A3f. Não mexer:** os troncos de `prone`/`rear`/`chair`/`stand_lean` confirmam o
refazimento (−0,511 / 47,8° / 20,1° / 54,0°). A contaminação `prone`→`stand_lean`
(17°/35°) **não se reproduziu** headless (joelhos 40,2°/40,1° = boot limpo) — não
perseguir; se aparecer no aparelho, reportar.

**A3g. Re-medir `core.leg`:** o código diz 1,069 m (`adult_interaction.gd:158`); o
comentário do refazimento e o boot dizem 0,972 m. Medir na malha/rig dela e corrigir o
valor errado.

### A4. A geometria da abertura (o dono lembra certo, em parte)

A auditoria verificou nos arquivos `.blend`: geometria existe em **3 arquivos de
cena** (`burnice_ceasar`, `burnice_lucy`, `burnice_burnice`), como malhas pequenas
separadas parenteadas ao osso `hips` — mas **não existe no modelo-base**
(`burnice_base.blend`, de onde saiu a personagem do jogo) nem no GLB do jogo (936
nós, nenhuma malha/material genital). A abertura posterior **não existe em nenhum
arquivo** (só o nome em metadados e num material de zero faces). O achado anterior
está confirmado: os materiais da abertura têm **zero faces** em todas as malhas.

**Não importar as malhas dos arquivos de cena; não modelar no Blender.** A abertura é
autorada em Godot como morph (decisão do dono). O que fazer nesta rodada: (a)
confirmar que o morph do canal (`VaginaOpen`) é escavado ao longo do eixo correto
(ver A3a — o tubo estava sendo escavado ao longo do eixo invertido); (b) se as
malhas dos arquivos de cena forem úteis como referência de forma, usá-las só como
referência visual, nunca como geometria importada. Não foi determinado se essas
malhas são abertura real ou patch fechado — não afirmar nem uma coisa nem outra.

### A5. O toque tem de ser físico e visível (clipping nas mãos)

O que o dono viu: as mãos que interagem com o tórax nem sequer mexem o tecido do
lugar, só fazem clipping; o toque precisa de ser físico e visível.

O contato da mão **CHEGA** ao driver (palmas a `best_u=1,00` nos elipsoides do
tórax; o arraste direto também funciona, `touch_pull=1,0`). Mas: (a) **não existe
morph de afundamento para dentro** — o dent da mão (`_hand_dent`) só escreve os
morphs de `HAND_DENT_ALL_MORPHS`, dos quais a Burnice só tem 3; o único efeito
possível é o `breast_press` de 6,1 mm **PARA FORA**; (b) a meta da mão fica
**106–110 mm atrás da superfície frontal** (palma na parede traseira do volume),
porque `chest_goal` empurra a mão 60 mm ao longo do eixo da câmera, sem seguir a
pele. A mão é comandada **através** do tecido; o tecido não deforma — clipping puro.

Conserto: autorar um morph de **afundamento para dentro** por lado (deslocamento para
a parede do tronco sob a palma, com alcance de centímetros no ponto de contacto e
recuperação lenta — o idioma do dent, não um colisor); fazer `chest_goal` seguir a
**superfície** (a palma para **na pele** — ponto de contacto + normal × espessura da
palma — nunca atrás do ponto de contacto); a pressão (`prox` do `_hand_dent`, que já
existe) passa a alimentar o morph de afundamento em vez do `breast_press` para fora.
Portão: com a mão F2 a `pull=1`, a superfície afunda ≥ ~10 mm sob a palma (vértices
medidos, não peso do morph) e a palma não cruza a pele (distância palma–superfície
≥ 0).

### A6. A forma F5 (abrir os lados) não abre nem fecha os lados

O que o dono viu (adendo): os lados também não abrem nem fecham.

O driver chega ao máximo (`hand_press=0,030`, `hand_shear=1,0`,
`driver_press=[1,1]` após ~10 s), mas: (a) **não existe canal visual** —
`contact_left/right` e `glute_shear_l/r` não existem, `hip_contact.meshes=0`
(`hip_contact.step` retorna logo no início), o `driver_press` é descartado; o único
morph que mexe é o `hip_press` (~0,7 mm); separação dos lados 154,0→153,9 mm; (b) as
**metas das mãos estão invertidas**: em `rear` a separação vai 154,0→**95,1 mm** (em
`prone`, 153,9→**56,2 mm**) — convergem para a linha média em vez de abrir, porque
`hip_goal` (`gameplay/affordances.gd:136-141`) usa o `x` da câmera (atrás da
personagem, `cam_x=−1`) com lado anatômico. A mesma inversão afeta a F1 (usa o mesmo
`hip_goal`).

Conserto: autorar os morphs dos lados na malha da Burnice (`contact_left/right` e/ou
`glute_shear_l/r`, medidos na malha dela — nunca copiar os da BUBUROSTO), com
direção **lateral** (afastar cada lado da linha média); corrigir `hip_goal` para usar
o **eixo lateral do corpo** (ex.: `x` do referencial do centro do corpo) em vez do
`x` da câmera, para "abrir" ser para fora seja qual for o lado da câmera. Portão: a
`pull=1` em `rear`, as metas das mãos ficam **mais afastadas** que as âncoras
(separação > 154 mm) e os vértices afastam-se visivelmente da linha média (medir
vértices, não âncoras).

## Parte B — Affordances (itens da auditoria, a partir de `4804c0c`)

Execute os itens abaixo, na ordem. Re-medir cada um em `4804c0c` antes de corrigir
(a auditoria foi feita em `d39d7e2`; alguns itens podem já estar diferentes).

### B1. (P0) O gesto da forma arranca onde o usuário toca — confirmado, não reimplementar

A auditoria em `4804c0c` confirmou que `claims_gesture()` existe
(`gameplay/affordances.gd:216-226`) e o gesto arranca no ponto médio da linha (F2 e
F5 medidos: `claims_gesture(mid)=true`, `pull=1,0` após 85 px). **Não reimplementar
o roteamento.** Só confirmar que continua a funcionar depois das mudanças desta
rodada, e dizer na instrução onde arrastar (ex.: "Arraste a linha para os lados para
abrir."). Não mude `part_at`, o teste de toque no objeto, nem os caminhos do arraste
direto — só a precedência quando há forma ativa.

### B2. (P0) Separar os ícones que se sobrepõem

Medido (px lógicos, botões de 44 px): em `prone`, os centros de F4 e F5 estão a
**6,8 px** (o verificador mediu 2,5 px noutra corrida) — o centro de F4 cai dentro
do botão de F5, logo F4 não é tocável em `prone`. Em `rear`, `chair` e `stand_lean`,
F1–F4 e F4–F5 estão a ~16–42 px. A causa é que F1/F5 partilham a âncora do ponto
médio entre os dois lados (só ±28 px em Y, `gameplay_ui_controller.gd:418-419`) e F4
não tem nenhum deslocamento em ecrã. Separe as âncoras no ecrã — por exemplo, F4
deslocado ao longo do eixo projetado do objeto, F1/F5 espalhados na horizontal em vez
de na vertical, ou um pequeno leque radial quando duas âncoras projetam a menos de
44 px. Critério: em cada pose jogável, a distância mínima entre centros de ícones
visíveis é **≥ 44 px**. Não mude as âncoras 3D nem as formas — só o deslocamento em
ecrã dos botões.

### B3. (P0) Instruções legíveis em retrato

A instrução começa no ponto médio da linha + (8, −22)
(`gameplay_ui_controller.gd:434`), sem quebra de linha, e é cortada na borda direita
— F1 corta 178,5 px, F3 136,8 px, F4 ~100 px, F2 51,7 px; F5 fica no limite na
largura lógica de 400 px. Ancore a instrução à esquerda (começar em x ≈ 10 px, ou
centrada no ecrã) com quebra de linha automática e largura máxima de 380 px, ou
encurte os textos; mantenha 13 px. Critério: com cada forma ativa, a borda direita
do texto fica dentro da largura lógica do HUD.

### B4. (P0) F3: o gesto tem de mover a cabeça na estação

Com o deslocamento do gesto no máximo, a coroa move-se **~0 mm** ao longo da direção
comandada em 2 s na pose `oral` (o verificador mediu −7,9 mm), e ~5 cm numa direção
não comandada ao fim de 3 s. Em `free` assentado o mesmo comando move ~14 mm ao
longo da direção em 2 s. O drive atual (`_drive_form_head`,
`gameplay/gameplay.gd:1365-1370`, mola com `dt*0.35`) perde para os grips da zona que
seguram o ponto de contacto da forma F3 no sítio. A linha mostra ±4,5 cm
(`HEAD_RANGE`, `gameplay/affordances.gd:7`) e o drive mira 4,0 cm — nem os dois
valores batem entre si. Defina **um** alcance para a cabeça (linha e drive com o
mesmo valor, medido) e dê ao drive autoridade suficiente para mover a cabeça na
estação sem soltar o engajamento — ou, se a cabeça não puder mover-se com o objeto
engajado, encurte a linha para o que o drive entrega e ajuste a instrução.
Critério: com F3 ativa e arraste completo, a coroa desloca-se ≥ 80% do alcance da
linha ao longo da direção comandada em ≤ 1 s, sem a base do corpo se mover além da
tolerância de repouso. Não toque nos grips da zona nem no Active Body sem medir o
defeito.

### B5. (P1) F4: gesto utilizável em todas as poses com estação

O eixo projetado entre `entry_retreat` e `entry_limit` tem 1,7 px em `low_front` —
abaixo do limiar de 4 px (`gameplay/affordances.gd:246`) — e o gesto não faz nada; em
`stand_lean` são 28 px e o ganho fica no mínimo (`span/40`). Quando o eixo projetado
for menor que o limiar, use um eixo de ecrã fixo (por exemplo, vertical) com o mesmo
mapeamento de ganho, ou esconda o gesto de F4 nessa pose e registe-o (a linha
continua a mostrar o limite). Critério: eixo projetado e ganho efetivo medidos por
pose; nenhuma pose com estação fica com o gesto F4 morto sem registo.

### B6. (P1) F1: o gesto precisa de direção (abrir e fechar)

Hoje `pull` segue `|Δx|` a partir da origem do toque
(`gameplay/affordances.gd:228`): arrastar para a esquerda abre tanto como para a
direita, e a instrução promete "abrir e fechar". Use o Δx com sinal ao longo do eixo
da linha (por exemplo, para a direita abre, para a esquerda fecha), com `pull` preso
a [0, 1]. Para F5, o "só abre" é da especificação (§4.6) e pode ficar.

### B7. (P1) Ícones descobríveis: opacidade e tamanho do glifo

O dono relatou opacidade 0,42 baixa demais no aparelho. O glifo renderiza a ~19 px
(`icon_max_width` 19, `gameplay_ui_controller.gd:54`) dentro de um quadrado de 44 px,
com traço `#f5d6e7` a 0,42 sobre o corpo. Suba a opacidade de repouso para **0,60**
e o glifo para **~28 px**, mantendo a área de toque 44×44. Verifique o contraste
sobre a pele em cada pose. Atualize a faixa da especificação (`docs/AFFORDANCES.md`
§2.1, 0,35–0,50) para o valor aprovado, no mesmo commit — a faixa atual foi
rejeitada no aparelho. Dê à forma F2 um deslocamento próprio em ecrã (afaste o ícone
do objeto vertical próximo a ele): na auditoria, o ícone de F2 está a 82,2 px do
ponto do objeto, sem sobreposição nesta build, e mesmo assim não foi encontrado no
aparelho — a causa mais provável é esta combinação de opacidade, glifo pequeno e
pouco contraste sobre o corpo.

### B8. (P1) A pegada fecha ao agarrar

Com a forma ativa, o `curl` das mãos é fixo em 0,62
(`gameplay/affordances.gd:184-207`), o polegar nunca é articulado (`pose()` só
percorre os quatro dedos, `gameplay/procedural_hands.gd:133-141`) e a palma fica a
26,8 mm fixos do ponto de contacto (`procedural_hands.gd:51`). Varie o `curl` com o
estado da forma (por exemplo, rampa de ~0,3 em repouso para ~0,85 com a forma ativa
/ com o `pull`), articule o polegar junto, e aproxime a palma do ponto de contacto à
medida que o `curl` sobe. Critério: `curl`, ângulo do polegar e distância
palma–superfície medidos com a forma ativa vs. inativa. Só as mãos do parceiro; não
toque na BUBUROSTO nem remodele proporções.

### B9. (P2, DECIDIDO) Troca direta de forma — ícones visíveis e esbatidos

A especificação promete troca direta ao tocar noutra opção (§3.4), mas as outras
opções somem ao escolher uma (§3.1) — na interface não há outra opção tocável.
**Decisão (tomada pelo dono pela regra da opção recomendada, para máxima semelhança
com o comportamento documentado): manter os outros ícones visíveis e esbatidos com
uma forma ativa, para a troca ser um toque.** Ajuste a spec §3.1 no mesmo commit. O
controle × da linha continua a ser o caminho de soltar. Não mude este comportamento
sem decisão — esta é a decisão.

## O que NÃO fazer

- Não rodar as suítes de testes (a verificação é feita por aqui) — ver "Entrega".
- Não afrouxe testes, não mude o arraste da peça, `begin_touch`, `begin_grab`,
  `_drag_part`, `_max_insert`, `AIM_LIMIT` nem `AIM_GAIN`.
- Não toque em `cloth/xpbd.gd`, nos colisores de `active_body.make_segment`, nem na
  estrutura de corpos e juntas.
- Não toque na BUBUROSTO nem na Rosé; foque só na Burnice.
- Não remodele proporções nem crie poses novas.
- Não modelar no Blender — as aberturas são autoradas em Godot como morphs.
- Não importar as malhas dos arquivos de cena para o jogo sem decisão explícita do
  dono.
- Não criar um segundo sistema de mãos, um segundo travamento por lado, nem um
  segundo arraste. As opções configuram os sistemas que já existem.
- Não inventar sistema que `ARCHITECTURE.md` não lista.
- Se o código divergir de `docs/AFFORDANCES.md`, o código manda e a especificação é
  corrigida no mesmo tipo de commit (regra da casa).

## Regras inegociáveis

- **Active Body é a única autoridade motora do corpo.** Não passar esse papel ao
  tecido, a um soft-body novo ou a um grip de apresentação. Não alterar
  `cloth/xpbd.gd`, os colisores de `active_body.make_segment`, nem a estrutura de
  corpos e juntas.
- **Não remodelar proporções.** Nenhuma mudança de geometria da malha, de rig, de
  esqueleto ou de nomes de ossos. Não mudar a pose de repouso. Não editar o arquivo
  `.blend`.
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no
  aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Se uma banda não passa, o
  conserto está errado — não a banda. Medir em janela ≥ 10 s em regime permanente; o
  primeiro segundo após a troca de pose é transitório e não vale como medida.
  **Exceção de método:** a `oral` é cíclica (ver A3b) — medir numa janela definida do
  ciclo, não num "t+10" arbitrário.
- **Commits pequenos**, mensagem em inglês no imperativo, autor `ROSE <dev@local>`
  via variáveis de ambiente, sem `git config`. Não versione `.godot`, `__pycache__`,
  `*.uid` soltos ou sondas temporárias. Sondas ficam em `/tmp`, fora do repo.
- **Performance é inegociável.** Nada que trave ou deixe lento o aplicativo. O
  conserto é local e O(1) por tick; nada de checagem geral por quadro.
- Trabalhe com **implementador e verificador independentes** — só reporte o que o
  verificador confirmou com as próprias sondas.

## Entrega (imediata após a finalização)

1. **Meça cada portão** com sondas curtas próprias (uma por defeito — não as suítes
   de testes). **Não rode as suítes de testes; elas são rodadas por aqui.**
2. **Verificação básica:** o modelo importa e a cena principal abre com 0
   `SCRIPT ERROR`.
3. **Commite imediatamente após a finalização** (commits pequenos, no imperativo,
   em inglês).
4. **Empacote o ZIP imediatamente após a finalização**, a partir do commit limpo,
   com `DynamicInteraction/package_integration.py` — **nome, tamanho e SHA-256** no
   relatório final.
5. **Empurre a branch** (`git push origin rose/buburosto-phase-2-2-refinement`).
   Este prompt autoriza o push. Se o push falhar, reporte o bloqueio e entregue o
   ZIP local.

Relatório final com: o que mudou por item (A1–A6, B1–B9), os valores medidos por
portão (tabela antes/depois, com o caminho de chegada declarado para `chest_close` e
a janela do ciclo declarada para a `oral`), os commits (hashes), a verificação
básica (importação + cena principal com 0 `SCRIPT ERROR`), o push (confirmado ou o
bloqueio reportado), e o ZIP empacotado a partir do commit limpo — **nome, tamanho e
SHA-256**. Se algum item não for exequível como descrito, diga qual, porquê, e o que
propõe em vez dele — não invente um comportamento diferente em silêncio.
