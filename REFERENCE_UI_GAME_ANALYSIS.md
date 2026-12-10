# Análise de vídeos de referência de interface/jogo — V31–V33

**Data:** 2026-12-10. **Autor:** agente de análise de UI/jogo. **Pedido do Lucas (2026-12-10 07:28):** analisar 3 vídeos de um jogo cuja interface e funcionamento são semelhantes ao que estamos planejando no ROSE, e pensar em como aplicar no nosso.

**Os 3 vídeos são 3 cenas do MESMO jogo** (mesma personagem — cabelo rosa, mesmo traço 2D anime, mesmo cromo de UI): cozinha/traseira (V31), cama/supina com carinho no peito (V32), cama/de bruços (V33). Cada um é uma referência distinta (cena + estado de UI diferentes) — por isso proponho os números **V31, V32 e V33** (ver §7 com o texto da spec para cada um).

## 1. Medições

| Vídeo | Arquivo | Duração | Resolução/fps | Frames | Tamanho | md5 |
|---|---|---|---|---|---|---|
| V31 | `video/e8/e8a9c65c88bd40499b0eb2bc532cca4d6f241b363a24403097b58e0413f63292.mp4` | 6,90 s | 640×360 @ 30 | 207 | 513.965 bytes | `73194a6d…` |
| V32 | `video/9b/9baf357dde90e31643af8772152bc142470529ea2cf926b4f270d5cfd60dd345.mp4` | 6,90 s | 640×360 @ 30 | 207 | 511.259 bytes | `42bb8f4b…` |
| V33 | `video/ed/edf056ce66f221638c9b0c8842b45ffcc4dcd6548a4e4894a47abe4ce6d4f033.mp4` | 6,93 s | 640×360 @ 30 | 208 | 434.347 bytes | `60703325…` |

Quadros em `reference_frames/ui_game/v31/`, `v32/`, `v33/` (7 quadros a 1 fps cada, `f_01`–`f_07`) + crops de detalhe (`*_btn_*.png`, `v33_inset_f*.png`, `v32_edge_*.png`, `v32_twobtn_*.png`). Scripts de medição: `reference_frames/ui_game/measure_ui.py`, `measure2.py`, `diag_colors.py`.

**Método das medições de medidor:** fração de pixels rosa na bbox do coração (545,8–618,58) — a bbox inclui as asas e o fundo, por isso o número subestima o preenchimento do corpo do coração; a estimativa visual (corpo do coração) vai entre parênteses. Barra ciano: fração de pixels ciano na bbox (550,295–628,328). Barra dourada: varredura de pixels dourados por linha no terço inferior direito.

## 2. As três cenas (o que acontece)

### 2.1 V31 — cozinha, traseira, avental de empregada

Ela está debruçada sobre o balcão da cozinha, de costas para a câmera, com os braços atrás da cabeça, avental branco com laço nas costas, meias brancas. POV do masculino: a peça (marrom) entra por baixo, entre as pernas dela, e o vaivém faz as nádegas balançarem. **A cena é uma faixa VERTICAL (retrato) centrada no quadro 640×360, com o quarto desfocado nas laterais** — o jogo é de retrato (mobile) gravado em paisagem com letterbox desfocado. Cenário: cozinha vivida (armários, utensílios, janela).

### 2.2 V32 — cama, supina, carinho no peito

Ela está deitada de costas na cama, pernas abertas e levantadas, camisa vermelha levantada expondo os seios, com uma mão do masculino (POV) segurando/apertando o seio dela. A peça entra por baixo, no centro inferior. A cena **preenche o quadro inteiro** (sem letterbox). Cenário: cama com travesseiro, criado-mudo com caixa de lenços e um objeto vermelho.

### 2.3 V33 — cama, de bruços, nádegas para a câmera

Ela está deitada de bruços na cama, nádegas para cima em direção à câmera, braços atrás da cabeça sobre o travesseiro, nua, cabelo rosa em tranças. POV do masculino: a peça entra por trás, por baixo. **Mosaico (censura em pixel) sobre a área de contato genital** — é do próprio jogo. A cena preenche o quadro inteiro. Cenário: cama com travesseiro cinza.

**Câmera em todos os três:** POV do masculino, primeira pessoa — as mãos dele e a peça entram pela borda inferior do quadro; o masculino nunca aparece de corpo inteiro. É o padrão de enquadramento deste jogo.

## 3. A interface (inventário completo)

Layout (coordenadas em 640×360, origem no canto superior esquerdo):

### 3.1 Topo-esquerda — botões de sistema

Botões quadrados arredondados, brancos com ícone rosa/preto, ~30×30 px, em fileira:

| Botão | Ícone | V31 | V32 | V33 |
|---|---|---|---|---|
| 1 | Livro rosa (livro/porta rosa com páginas brancas) | ✓ | ✓ | ✓ |
| 2 | Engrenagem (configurações) | ✓ | ✓ | ✓ |
| 3 | Camiseta rosa (roupa) | — | ✓ | ✓ |
| 4 | Letra "H" rosa | — | — | ✓ |

**O conjunto cresce por cena/modo:** 2 botões na V31, 3 na V32, 4 na V33. A camiseta só aparece quando há roupa para mexer; o "H" só aparece na cena H completa. Ou seja: os botões aparecem quando a função está disponível naquela cena — não são fixos.

### 3.2 Topo-centro — texto de diálogo (legenda)

Texto rosa com contorno, em japonês, no topo-centro:

- **V31:** "色んなシチュエーションでお楽しみ…♡" ("aproveite em várias situações…♡"). Aparece em t≈0–4 s e **some por fade em t≈5 s** (presente em `f_01`–`f_04`, ausente em `f_05`–`f_07`).
- **V32:** "たくさん可愛がってあげよう♡" ("vou te mimar bastante ♡"). **Persiste o clipe inteiro** (`f_01`–`f_07`).
- **V33:** nenhum texto de diálogo no topo.

Ou seja: a legenda aparece no topo, em rosa, e ou some por fade após ~4 s (V31) ou fica (V32) — provavelmente some quando uma nova fala chega ou após o tempo, e fica quando é a fala "atual" da cena.

### 3.3 Topo-direita — coração com asas (medidor de satisfação)

Coração rosa com asas, ~70×50 px, no canto superior direito. **Enche de baixo para cima, de rosa**: a parte inferior fica rosa e a parte superior fica cinza-escuro até encher.

Medido (fração de pixels rosa na bbox; estimativa visual do corpo do coração entre parênteses):

| Vídeo | t=0 s (`f_01`) | t=3 s (`f_04`) | t=6 s (`f_07`) |
|---|---|---|---|
| V31 | 0,14 (~15%) | 0,25 (~40%) | 0,42 (~85%) |
| V32 | 0,49 (~95%) | 0,52 (~98%) | 0,53 (~100%) |
| V33 | 0,22 (~10%) | 0,27 (~25%) | 0,37 (~50%) |

**O coração enche durante a cena, em ritmo diferente por cena:** rápido na V31 (15%→85% em 6 s), lento na V33 (10%→50%), e já cheio na V32 (começa ~95% e fica). Nenhum dos três clipes mostra o que acontece quando o coração chega a 100% (a V32 começa cheia e nada se dispara visivelmente) — **[NÃO OBSERVÁVEL]** o evento de coração cheio.

### 3.4 Olho azul sob o coração (só V32)

Um ícone pequeno azul em forma de olho (dois olhos?) logo abaixo do coração (~590,75). Só aparece na V32. Função exata **[NÃO OBSERVÁVEL]** — pode ser o toggle da câmera do rosto / do inset, ou um indicador de "olhar". Registrado como elemento, não como função confirmada.

### 3.5 Canto superior-esquerdo — close-up do rosto (inset, só V33)

Um **retângulo com o close do rosto dela ao vivo** (~5–205, 60–190), abaixo dos botões do topo-esquerda. Mostra o rosto dela de frente, corado (rubor forte nas bochechas), olhos verdes semicerrados olhando para o lado, boca pequena entreaberta. **A expressão é estável no clipe inteiro** (`f_01`–`f_07` praticamente idênticas; só micro-variação de antialiasing) — a cabeça dela está parada sobre o travesseiro (de bruços, braços atrás da cabeça), então o inset não se move. É uma segunda câmera no rosto, ao vivo, enquanto a vista principal fica no corpo.

**Este é o equivalente direto do close-up N2 "Olhar" do ROSE** — com uma diferença decisiva: no ROSE o "Olhar" **corta** a vista inteira para o rosto (e esconde o corpo); aqui o rosto fica num **inset persistente** e o corpo continua visível.

### 3.6 Baixo-esquerda — botões de ação/diálogo

Botões circulares brancos, ~28 px, em fileira no canto inferior esquerdo:

| Botão | V31 | V32 | V33 |
|---|---|---|---|
| Balão de fala (diálogo) | ✓ | ✓ | ✓ |
| Proibição (círculo vermelho com barra diagonal) | ✓ ×2 | ✓ ×1 | ✓ ×3 |

O balão de fala está em todos os três (é o toggle/abertura do diálogo). Os ícones de proibição são botões "NG" (proibido) — provavelmente toggles para proibir certas ações/conteúdos — e **a quantidade varia por cena** (2, 1, 3). O símbolo dentro de cada proibição não é legível a 640×360.

### 3.7 Borda direita — botões de ação pequenos (só V32)

Dois botões circulares pequenos acima do botão azul, na borda direita:

- **Perfil/silhueta** (~575,222): círculo branco com uma silhueta escura de perfil/cabeça.
- **Pessoa/"Y"** (~610,232): círculo cinza com um símbolo branco parecido com uma pessoa de braços levantados (um "Y" com haste).

Estáveis em `f_01`–`f_07`. Função exata **[NÃO OBSERVÁVEL]** — provavelmente ações contextuais (trocar pose/ação, menu da personagem). Registrados como botões de ação contextuais da borda direita.

### 3.8 Baixo-direita — botão azul com raio + barra ciano + barra dourada

O cluster do canto inferior direito, de cima para baixo:

**a) Botão circular azul com raio (o "botão de habilidade"):** círculo ~45 px de diâmetro, com um raio branco no centro e um **anel de carga ciano** ao redor. Um número no canto superior direito do círculo:

| Vídeo | Número | Centro do botão | Anel ciano |
|---|---|---|---|
| V31 | "10" | azul vivo (f_07) | ~3/4 cheio |
| V32 | "10" | **cinza escuro em f_01** (não pronto) → azul vivo em f_07 | ~2/3 cheio |
| V33 | "100" | azul vivo | ~3/4 cheio |

O centro fica **cinza escuro quando não está pronto** (V32 f_01) e **azul vivo quando está pronto/carregado** (V31 f_07, V33 f_07, V32 f_07). O anel ciano é o progresso de carga. O número é "10" na V31/V32 e **"100"** na V33 — o significado exato do número (custo? nível? contagem?) é **[NÃO OBSERVÁVEL]**; o que se observa é que ele muda por cena/estado. O raio sugere "habilidade especial / clímax / impulso" — é o botão de ação forte do jogo.

**b) Barra ciano angulada (paralelogramo):** logo abaixo do botão azul, uma barra inclinada (sobe para a direita), cinza quando vazia e **ciano quando cheia, da esquerda para a direita**, com um **pequeno triângulo rosa** como marcador (em V32 o triângulo está no meio da barra; em V33, na ponta esquerda). Medido (fração ciano na bbox): V31 0,06→0,19 (crescendo); V32 0,12→0,18 (crescendo devagar); V33 0,00 (vazia, cinza, o clipe inteiro). É um segundo medidor — provavelmente a carga/estamina da habilidade do botão azul, ou um medidor de progresso da ação. O triângulo rosa parece ser um limiar (quando o preenchimento passa dele, algo destrava).

**c) Barra dourada horizontal (muito embaixo):** uma barra fina horizontal no rodapé (~490–632, y≈336–342), dourada quando cheia, com um **pequeno ícone de lâmpada/luz na ponta esquerda** (~490,342). Medido: **cheia na V31 e na V33** (fileiras douradas com 66–120 px de 160 por linha) e **vazia na V32** (só uma linha fina dourada na borda superior, o corpo escuro). **Não muda dentro de nenhum clipe de 7 s** — é um valor persistente (por save/cena), não dirigido pela ação imediata. O significado exato é **[NÃO OBSERVÁVEL]**, mas o comportamento (persistente, cheio/vazio por cena, não muda em 7 s) é o de uma barra de **progresso/nível persistente** — e o ícone de lâmpada na ponta sugere "nível" ou "dica".

### 3.9 Onomatopeias (textos de efeito sonoro)

Textos grandes em japonês, brancos com contorno preto, estilo mangá, que **aparecem e somem perto do ponto de contato, mudando a cada impulso do ciclo**:

- **V31:** textos grandes dos dois lados do corpo dela, mudando a cada segundo (ex.: "ぱん" — tapa; "ぐちゅ" — som molhado). Aparecem no impulso e somem no retorno.
- **V32:** "ぱん" e "ぐちゅ" perto do contato (peito/peça), mudando com o movimento da mão e da peça.
- **V33:** ausentes em `f_01`–`f_02`; a partir de `f_03` aparece "ぐちゅ" sobre as nádegas, e em `f_07` um "ぱん" grande dos dois lados. Ou seja: as onomatopeias **começam junto com a intensificação da ação** — não estão lá desde o início.

São o feedback visual do impacto/contato: cada impulso gera um texto de efeito no ponto de contato.

### 3.10 Texto pequeno de status (só V32)

Duas linhas de texto japonês pequeno no lado direito (~505,115–140), abaixo do criado-mudo. **Não legível a 640×360** — provavelmente nomes das ações atuais ou status. Registrado como existente, conteúdo [NÃO OBSERVÁVEL].

### 3.11 Mosaico (só V33)

Censura em pixel (mosaico) sobre a área de contato genital, o clipe inteiro. É do próprio jogo (padrão japonês). Não é um elemento de UI interativo.

## 4. A mecânica (o que acontece quando)

O que dá para inferir dos 3 clipes de ~7 s cada (sem ver nenhum toque do jogador — são gravações de gameplay, e nenhum botão é pressionado visivelmente):

1. **O coração (satisfação) enche com a ação.** Na V31 ele vai de ~15% a ~85% em 6 s de vaivém; na V33, de ~10% a ~50%; na V32 já começa ~95%. A taxa de enchimento varia por cena/ação — a V31 (traseira, vaivém contínuo) enche mais rápido que a V33 (de bruços). O coração é o medidor principal da cena.
2. **A barra ciano enche junto, mais devagar.** Na V31 vai de 0,06 a 0,19; na V32, de 0,12 a 0,18; na V33 fica em 0,00. Ela acompanha a ação mas não é o mesmo medidor que o coração (na V33 o coração enche e a barra ciano fica vazia).
3. **O botão azul carrega e fica pronto.** O centro cinza→azul (V32 f_01→f_07) e o anel ciano ~2/3→~3/4 sugerem carga progressiva até ficar usável. Nenhum clipe mostra o botão sendo pressionado nem o que ele dispara — **[NÃO OBSERVÁVEL]** o efeito do botão.
4. **A personagem reage com a expressão e o corpo, não com texto.** Na V32 ela está de olhos fechados/boca entreaberta o clipe inteiro (expressão estável de prazer); na V33 o inset mostra o rosto corado e semicerrado, estável. Não há mudança de expressão ligada a um evento nos 7 s (não há clímax visível em nenhum dos três).
5. **A barra dourada não reage à ação imediata.** Cheia na V31/V33, vazia na V32, sem mudar em 7 s — é persistente (nível/save), não um medidor da cena.
6. **As onomatopeias marcam cada impulso.** Cada ciclo de vaivém gera um texto de efeito no ponto de contato; elas aparecem e somem com o movimento (e na V33 só começam quando a ação intensifica, em t≈2 s).
7. **O diálogo aparece no topo e some.** Na V31 a fala some por fade após ~4 s; na V32 a fala persiste. Nenhuma nova fala chega nos 7 s.
8. **A câmera é POV fixa do masculino.** Nenhum dos três clipes mostra movimento de câmera (não há órbita nem zoom visível) — a câmera fica no POV e o movimento é o da personagem/peça. **[NÃO OBSERVÁVEL]** se o jogo tem câmera livre (não aparece nestes clipes).

## 5. Mapeamento UI → ROSE

Estado atual do Menu V2 usado como base (remote `cc27729`, 2026-12-10 07:31): botões no topo-direita ("Olhar", "Travar", "Animação", "Velocidade" — a velocidade agora cicla **1× → 1,25× → 1,5× → 0,5× → 0,25× → 1×**), "Roupa: ON/OFF" (provisório, só visibilidade), "Affordances: ON/OFF" (canto), "Menu V1" (em configurações), câmera livre padrão, fluido como label no stage, diálogo ainda não implementado no Menu V2 (legenda pt-BR leve, ligada às ações, deferida até ~70% de semelhança), satisfação = atrito (modelo novo: `S_rate = Σ k·μ·N·c·|v|` sobre a peça inteira, sem display ainda), "botada" = o corpo dele faz o impulso (a peça segue o quadril dele, nunca se move sozinha).

| # | Elemento do jogo | O que é no jogo | Sistema ROSE correspondente | Veredito |
|---|---|---|---|---|
| U1 | Coração com asas (topo-direita) | Satisfação; enche de baixo para cima com a ação | **Satisfação = atrito** (modelo novo, sem display) | **ADOTAR** — o medidor visível da satisfação |
| U2 | Barra dourada (rodapé) | Barra persistente (nível/save); não muda em 7 s | **Afeto (Q12/Q15)** — um número, visível, destrava poses (Q16, escada de intimidade) | **ADOTAR** — o display do afeto |
| U3 | Inset do rosto (canto sup.-esq., V33) | Close do rosto ao vivo, persistente, sem esconder o corpo | **N2 "Olhar"** (botão manual; hoje corta a vista inteira para o rosto) | **ADOTAR** — como alternativa/toggle ao corte cheio |
| U4 | Botão azul com raio + anel + número | Habilidade especial; carrega (anel), fica pronto (azul vivo), número 10/100 | **"Botada"** (o impulso dele) + clímax/fluido | **ADOTAR** — o gatilho visível da botada/clímax |
| U5 | Barra ciano angulada (sob o botão azul) | Segundo medidor; enche com a ação; triângulo rosa = limiar | Carga da botada (ainda não existe como medidor) | **ADOTAR** — junto com U4, como barra de carga |
| U6 | Camiseta rosa (topo-esq.) | Roupa; só aparece quando há roupa para mexer | **"Roupa: ON/OFF"** (provisório, só visibilidade) | **ADOTAR** — o ícone no lugar do texto; depois, menu de peças |
| U7 | Balão de fala (baixo-esq.) | Diálogo (abrir/toggle) | **Diálogo** (legenda pt-BR, deferido) | **ADOTAR** — com o sistema de diálogo (P3) |
| U8 | Texto de diálogo rosa (topo-centro) | Fala da personagem; some por fade após ~4 s (V31) | **Diálogo** (legenda pt-BR) | **ADOTAR** — o formato (topo, rosa, fade ~4 s) |
| U9 | Onomatopeias (perto do contato) | Feedback do impulso/contato, um texto por ciclo | Nenhum equivalente | **ADOTAR** — feedback barato, muito "jogo" (P3) |
| U10 | Livro rosa (topo-esq.) | Menu principal / galeria / itens (função exata [NÃO OBSERVÁVEL]) | Menu de poses do Menu V2 (não há botão persistente no stage) | **ADOTAR (baixa prioridade)** — botão persistente "Menu" no stage |
| U11 | Engrenagem (topo-esq.) | Configurações | **Tela de configurações do Menu V2** (deferida, não cancelada) | **ADOTAR** — o ícone, quando a tela existir |
| U12 | Olho azul sob o coração (V32) | Função [NÃO OBSERVÁVEL] (talvez toggle do inset/câmera do rosto) | N2 "Olhar" | **NÃO adotar sozinho** — usar como indicador de estado do inset (U3) |
| U13 | Botões pequenos da borda direita (V32) | Ações contextuais (função [NÃO OBSERVÁVEL]) | Affordances (bolas clicáveis nas zonas) | **NÃO adotar** — o ROSE já tem affordances no corpo; botão na borda duplicaria |
| U14 | Ícones de proibição (baixo-esq.) | Toggles "NG" (proibir ações/conteúdos); 1–3 por cena | Nenhum equivalente planejado | **NÃO adotar** — específico do jogo; não há o que proibir no ROSE |
| U15 | Letra "H" rosa (topo-esq., V33) | Modo H (provável toggle de modo adulto) | Nenhum — o botão "Adulto" foi removido; o ROSE é sempre adulto | **NÃO adotar** — contradiz a decisão de remover o modo adulto |
| U16 | Texto pequeno de status (V32, direita) | Conteúdo [NÃO OBSERVÁVEL] a 640×360 | Nenhum | **NÃO adotar** — função desconhecida |
| U17 | Mosaico (V33) | Censura do jogo sobre o contato | Nenhum — o ROSE não censura | **NÃO adotar** — o ROSE é de uso pessoal, sem censura |
| U18 | POV do masculino (câmera) | Primeira pessoa, câmera fixa no POV | Câmera livre (padrão, decisão do Lucas 2026-12-09 23:33); câmeras de par 3/4 por pose | **NÃO re-adotar como padrão** — o ROSE escolheu câmera livre; o POV pode voltar só como opção, com decisão do Lucas |
| U19 | Faixa vertical retrato (V31) | O jogo é de retrato (mobile), gravado com letterbox | O ROSE roda no Galaxy S25 (mobile) | **Considerar** — layout retrato no stage do celular; não é uma proposta firme |

## 6. Propostas concretas para o Menu V2

Ordem de adoção (por valor / dependência). **Contexto de prioridade (Lucas, 2026-12-10 07:35):** a qualidade visual geral (boca, bunda, vagina/ânus, pênis, masculino) é o que ele está julgando agora e reprioriza o ciclo 2 — as propostas de UI abaixo são **secundárias** a essa frente; nenhuma delas deve atrasar a correção da aparência/clipping/anatomia. A UI aqui é o que vem depois que o corpo estiver bonito.

### P1 — adotar primeiro

**P1.1 — Medidor de satisfação: coração com asas no topo-direita (U1).**
- Um coração com asas no canto superior direito do stage, enchendo de baixo para cima em rosa, dirigido pelo modelo de satisfação = atrito (`S_rate` sobre a peça inteira; lubrificação multiplica).
- Por que primeiro: hoje a satisfação é invisível — o jogador não vê o efeito do atrito que o `ANATOMY_PLAN.md` define como o núcleo do prazer. O coração torna o modelo legível sem texto.
- Comportamento: enche com a ação (ritmo por pose/ato, como na V31 vs V33); não zera ao trocar de pose (o fluido é estado; a satisfação também deve persistir por sessão, não por pose — decisão a confirmar com o Lucas na hora de implementar). Quando chegar a 100%: **[NÃO OBSERVÁVEL]** nos vídeos o que acontece — não inventar um evento; na implementação, 100% = "pronta" (desbloqueia a botada, P2.1) em vez de disparar sozinho.
- Onde: `pose_stage.gd` (HUD do stage); o coração fica no topo-direita, acima dos botões atuais (que hoje ocupam o topo-direita — rearranjar: botões de câmera descem ou vão para o topo-esquerda, como no jogo).

**P1.2 — Barra de afeto dourada no rodapé (U2).**
- Uma barra fina dourada no rodapé do stage, com um pequeno ícone na ponta esquerda (no jogo é uma lâmpada; no ROSE pode ser um coração pequeno), mostrando o **afeto (Q12/Q15)** — o número único que destrava poses na escada de intimidade (Q16).
- Por que: o afeto já está no desenho do ROSE como "um número, visível ao jogador" — este jogo mostra exatamente como exibi-lo sem poluir a tela: uma barra fina no rodapé, persistente, que não muda dentro de uma cena (só entre sessões/ações que mudam o afeto).
- Comportamento: não muda durante um ciclo de 7 s; muda quando o afeto muda (diálogo, presente, pose nova destravada). Cheia/vazia conforme o save — como na V31/V33 (cheia) vs V32 (vazia).

### P2 — depois do P1

**P2.1 — Botão da "botada": círculo azul com raio + anel de carga, no baixo-direita (U4 + U5).**
- Um botão circular azul com raio branco no canto inferior direito, com um anel de carga ciano ao redor e, abaixo dele, a barra ciano angulada com o triângulo rosa de limiar.
- Comportamento: o anel e a barra enchem com o atrito/satisfação; o centro fica cinza escuro enquanto não está pronto e **azul vivo quando está pronto** (como na V32 f_01→f_07); ao tocar, dispara a **botada** — o corpo dele faz o impulso (o quadril dele avança, a peça segue o quadril, nunca se move sozinha — `ROADMAP_NEXT_PHASE.md`). O número no canto do botão (10/100 no jogo) pode mostrar a força/custo da botada — o valor exato é decisão de implementação (o número do jogo não tem significado confirmado).
- Por que: hoje a botada não tem gatilho visível; o botão dá ao jogador um controle tátil do clímax/impulso, em vez de um evento automático invisível. É o equivalente do "botão de habilidade" do jogo.
- Onde: `pose_stage.gd`; a botada em si é o trabalho de affordance/interação (não é só o botão — o botão é o gatilho, o impulso é o corpo dele).

**P2.2 — Inset do rosto no canto superior-esquerdo, como alternativa ao corte do "Olhar" (U3).**
- Um retângulo com o close do rosto dela ao vivo no canto superior-esquerdo (abaixo dos botões do topo-esquerda), mostrando a expressão dela (rubor, olhos, boca) enquanto a vista principal fica no corpo.
- Comportamento: toggle (ícone de olho, U12, como indicador de estado) — ligado: o inset aparece; desligado: some. O botão "Olhar" atual (corte cheio para o rosto) **continua existindo** — o inset é uma opção a mais, não um substituto: o corte cheio é o N2 (close frontal de 4 s); o inset é o "olhar persistente" (ver o rosto o tempo todo sem perder o corpo).
- Por que: no jogo (V33) o inset é o que permite ver a reação dela (rubor, olhos semicerrados, boca) sem perder a cena — e a reação é o que o Lucas quer ver (a gramática de reação da spec §2.5.2/§2.5.3 é por intensidade acumulada, não por evento de fluido; o rosto é onde ela se lê).
- Implementação: uma segunda câmera (ou um `SubViewport` com a câmera do rosto) renderizada no canto — o mesmo mecanismo do N2, só que em viewport pequena e persistente em vez de corte cheio.

**P2.3 — Ícone de camiseta para a roupa (U6).**
- Trocar o texto "Roupa: ON/OFF" por um botão com ícone de camiseta rosa no topo-esquerda (o mesmo lugar do jogo), que só aparece quando há roupa para mexer (no jogo a camiseta só aparece na V32/V33 — quando a roupa está em jogo).
- Depois (não agora): o botão abre um menu de peças (tirar a blusa, depois a calcinha, etc.) em vez do toggle binário atual — o `AUDIT_CLOTH_UNDRESS.md` já documenta a remoção por peças como trabalho futuro; o ícone é o passo de UI que o antecede.
- Onde: `pose_stage.gd` (o toggle atual é provisório, só visibilidade).

### P3 — com o sistema correspondente (polimento)

**P3.1 — Diálogo: balão de fala no baixo-esquerda + legenda rosa no topo com fade ~4 s (U7 + U8).**
- Um botão de balão de fala no canto inferior esquerdo (toggle da legenda) e as falas dela em texto rosa no topo-centro, com **fade após ~4 s** (o padrão da V31) — não persistentes.
- Com o sistema de diálogo (legenda pt-BR leve, ligada às ações; deferido até ~70% de semelhança; não é chatbot livre). A oferta de pose pelo diálogo (ideia do Lucas, 2026-12-07 20:46 — ela pergunta em legenda se quer que ela fique naquela posição) usa este mesmo formato.
- Onde: quando o diálogo chegar; o botão e o formato vêm daqui.

**P3.2 — Onomatopeias no ponto de contato (U9).**
- Um texto curto de efeito sonoro que aparece no ponto de contato a cada impulso do ciclo e some no retorno — em pt-BR ("tapa", "chuac", "ploc"), branco com contorno preto, estilo mangá, levemente rotacionado, como no jogo (que usa "ぱん", "ぐちゅ").
- Por que: é o feedback mais barato do conjunto (um `Label3D`/label ancorado no ponto de contato, disparado pela fase do ciclo) e é o que mais faz a cena parecer "jogo" em vez de "viewer". Na V33 as onomatopeias só começam quando a ação intensifica (t≈2 s) — no ROSE, ligar a intensidade do SFX à intensidade do ciclo (não mostrar no regime lento, mostrar no rápido).
- Onde: `pose_stage.gd` / camada de feedback do ciclo; disparado pela fase do ciclo (o mesmo `loop_fraction()` que hoje move a boca — mas o SFX é feedback, não drive de anatomia).

**P3.3 — Botão persistente "Menu" no stage (U10) + engrenagem na tela de configurações (U11).**
- Um botão de livro/menu no topo-esquerda do stage para voltar à seleção de poses sem sair da cena; e, quando a tela de configurações do Menu V2 existir (deferida, não cancelada), usar o ícone de engrenagem no topo-esquerda (o mesmo lugar do jogo) em vez de texto.
- Baixa prioridade — o stage já tem os botões no topo-direita; isto é arrumação.

### O que NÃO adotar (com motivo)

- **"H" (U15):** é um toggle de modo adulto; o ROSE removeu o botão "Adulto" e é sempre adulto — não há modo a alternar.
- **Ícones de proibição (U14):** toggles "NG" específicos do jogo (proibir ações/conteúdos); o ROSE não tem o que proibir — e o equivalente de "bloqueio" já existe como regra de anatomia (a peça não entra se desalinhada; decisão do Lucas, 2026-12-10 00:24).
- **Mosaico (U17):** censura do jogo japonês; o ROSE é de uso pessoal e não censura.
- **POV do masculino como padrão (U18):** o Lucas escolheu a câmera livre como padrão (2026-12-09 23:33) e as câmeras de par 3/4 por pose são o equivalente do enquadramento deste jogo. O POV pode voltar só como **opção**, com decisão dele — não re-adotar por conta própria.
- **Botões da borda direita (U13):** o ROSE já tem affordances clicáveis **no corpo** (bolas nas zonas); um botão na borda duplicaria o mesmo conceito.
- **Texto pequeno de status (U16):** conteúdo não legível a 640×360; função desconhecida — não dá para mapear.
- **Olho azul sozinho (U12):** função não confirmada; usar só como indicador de estado do inset (P2.2), não como botão independente.

### Nota sobre o retrato (U19)

A V31 mostra o jogo em **retrato** (faixa vertical com letterbox desfocado) — o jogo é mobile-first. O ROSE roda no Galaxy S25 (celular). Quando o stage for levado ao celular, o layout deve ser pensado em retrato primeiro (HUD nas bordas, sem cobrir o corpo) — não é uma proposta de implementação agora, é uma nota para o trabalho de layout mobile.

## 7. Decisão V31–V33 e texto proposto para a spec

**Decisão: os 3 vídeos são referências distintas — viram V31, V32 e V33.** Justificativa: mesmo jogo e mesma personagem, mas **cenas diferentes** (cozinha/traseira, cama/supina com carinho no peito, cama/de bruços) e **estados de UI diferentes** (2/3/4 botões no topo-esquerda, coração ~15%/95%/10% no início, barra dourada cheia/vazia/cheia, inset do rosto só na V33, mosaico só na V33). Cada um documenta um pedaço diferente da UI e da mecânica — juntar os três numa só entrada perderia o que cada cena mostra de único.

**Não editei a spec** (`VIDEO_REPRODUCTION_SPEC.md`) — o texto abaixo é a proposta, para o Lucas (ou o coordenador) aprovar antes de entrar na §2.31–§2.33. A `REFERENCE_INDEX_FOR_AI.md` também não foi tocada (a linha dos novos vídeos segue o mesmo formato das linhas V1–V30 quando a spec for atualizada).

### 7.1 Proposta §2.31 — V31 (cozinha, traseira)

> **2.31 V31 — Jogo de referência de UI (1/3): cozinha, traseira, coração enchendo**
>
> **Arquivo:** `video/e8/e8a9c65c88bd40499b0eb2bc532cca4d6f241b363a24403097b58e0413f63292.mp4` (513.965 bytes, 6,90 s, 640×360@30). 2D anime, mesmo jogo de V32/V33 (mesma personagem de cabelo rosa). Quadros em `reference_frames/ui_game/v31/` (7 quadros a 1 fps). **Referência de interface, não de pose.**
>
> **A cena:** ela debruçada sobre o balcão da cozinha, de costas, braços atrás da cabeça, avental de empregada; POV do masculino; vaivém traseiro. **A cena é uma faixa vertical (retrato) centrada no quadro, com o quarto desfocado nas laterais** — o jogo é mobile de retrato gravado em paisagem.
>
> **A UI:** topo-esquerda com 2 botões (livro rosa, engrenagem); topo-centro com texto de diálogo rosa que some por fade em t≈5 s ("色んなシチュエーションでお楽しみ…♡"); topo-direita com o **coração com asas enchendo de baixo para cima, de ~15% a ~85% em 6 s** (fração rosa na bbox 0,14→0,42); baixo-esquerda com balão de fala + 2 proibições; baixo-direita com botão azul com raio ("10", anel ~3/4, centro azul vivo) + barra ciano angulada crescendo (0,06→0,19) + barra dourada cheia (persistente). Onomatopeias grandes ("ぱん", "ぐちゅ") perto do contato, uma por impulso.
>
> **O que isto acrescenta à ROSE:** o coração é o medidor visível da satisfação (que no ROSE é atrito — P1.1); a barra dourada é o display do afeto persistente (P1.2); a legenda some por fade ~4 s (P3.1); as onomatopeias marcam cada impulso (P3.2). A faixa retrato é a nota de layout mobile.

### 7.2 Proposta §2.32 — V32 (cama, supina, carinho no peito)

> **2.32 V32 — Jogo de referência de UI (2/3): cama, supina, coração já cheio**
>
> **Arquivo:** `video/9b/9baf357dde90e31643af8772152bc142470529ea2cf926b4f270d5cfd60dd345.mp4` (511.259 bytes, 6,90 s, 640×360@30). 2D anime, mesmo jogo de V31/V33. Quadros em `reference_frames/ui_game/v32/` (7 quadros a 1 fps). **Referência de interface, não de pose.**
>
> **A cena:** ela supina na cama, pernas abertas e levantadas, camisa vermelha levantada expondo os seios, mão do masculino (POV) no seio dela; a peça entra por baixo. A cena preenche o quadro inteiro.
>
> **A UI:** topo-esquerda com 3 botões (livro rosa, engrenagem, **camiseta rosa** — a roupa só aparece quando há roupa para mexer); topo-centro com diálogo rosa que persiste o clipe inteiro ("たくさん可愛がってあげよう♡"); topo-direita com o **coração já ~95% cheio desde o início** (0,49→0,53) + um pequeno ícone de olho azul abaixo dele; borda direita com 2 botões circulares pequenos (perfil/silhueta e pessoa/"Y"); baixo-esquerda com balão de fala + 1 proibição; baixo-direita com botão azul ("10") cujo **centro vai de cinza escuro (f_01, não pronto) a azul vivo (f_07, pronto)** com o anel ~2/3 cheio + barra ciano crescendo devagar (0,12→0,18) + **barra dourada VAZIA** (o único dos três com a barra vazia). Duas linhas de texto pequeno de status na direita, não legíveis a 640×360.
>
> **O que isto acrescenta à ROSE:** o botão azul mostra o estado "não pronto → pronto" (cinza→azul) — o modelo do gatilho da botada (P2.1); a camiseta é o ícone da roupa (P2.3); a barra dourada vazia prova que ela é persistente (não é da cena); o coração já cheio mostra o estado de satisfação alta sem evento visível — **[NÃO OBSERVÁVEL]** o que o coração cheio dispara.

### 7.3 Proposta §2.33 — V33 (cama, de bruços, inset do rosto)

> **2.33 V33 — Jogo de referência de UI (3/3): cama, de bruços, inset do rosto**
>
> **Arquivo:** `video/ed/edf056ce66f221638c9b0c8842b45ffcc4dcd6548a4e4894a47abe4ce6d4f033.mp4` (434.347 bytes, 6,93 s, 640×360@30). 2D anime, mesmo jogo de V31/V32. Quadros em `reference_frames/ui_game/v33/` (7 quadros a 1 fps). **Referência de interface, não de pose.**
>
> **A cena:** ela de bruços na cama, nádegas para cima, braços atrás da cabeça sobre o travesseiro, nua; POV do masculino por trás. **Mosaico sobre a área de contato** (censura do próprio jogo). A cena preenche o quadro inteiro.
>
> **A UI:** topo-esquerda com 4 botões (livro rosa, engrenagem, camiseta rosa, **"H" rosa** — só nesta cena); **inset do rosto no canto superior-esquerdo** (~5–205, 60–190): close do rosto dela ao vivo, corado, olhos verdes semicerrados, boca entreaberta, **expressão estável o clipe inteiro** (a cabeça está parada no travesseiro); topo-direita com o coração enchendo devagar, de ~10% a ~50% (0,22→0,37); baixo-esquerda com balão de fala + 3 proibições; baixo-direita com botão azul ("100", anel ~3/4, centro azul vivo) + **barra ciano vazia (0,00)** + barra dourada cheia. Sem diálogo no topo. Onomatopeias a partir de t≈2 s ("ぐちゅ" sobre as nádegas, "ぱん" grande em t≈6 s) — só começam quando a ação intensifica.
>
> **O que isto acrescenta à ROSE:** o inset do rosto é o equivalente do N2 "Olhar" **sem cortar a cena** — a proposta P2.2 (inset persistente como alternativa ao corte cheio); o "100" no botão azul (vs "10" na V31/V32) mostra que o número muda por cena/estado — significado **[NÃO OBSERVÁVEL]**; o "H" é o toggle de modo adulto do jogo — **não adotar** (o ROSE removeu o botão Adulto); o mosaico é censura — **não adotar**.

### 7.4 Critérios verificáveis (propostos, para a spec)

| # | Comportamento | Critério | Método |
|---|---|---|---|
| V31-C1 | Coração enche com a ação | Fração rosa na bbox 0,14 (t=0 s) → 0,42 (t=6 s); visual ~15%→~85% | `v31/f_01`–`f_07`; `measure_ui.py` |
| V31-C2 | Legenda some por fade | Texto rosa presente t=0–4 s, ausente t≥5 s | `v31/f_01`–`f_07` |
| V31-C3 | Barra ciano cresce | Fração ciano 0,06→0,19 | `v31/f_01`–`f_07`; `measure2.py` |
| V32-C1 | Coração já cheio | Fração rosa 0,49–0,53 o clipe inteiro (~95%→~100%) | `v32/f_01`–`f_07` |
| V32-C2 | Botão azul não pronto → pronto | Centro cinza escuro (f_01) → azul vivo (f_07) | `v32_btn_f01.png`; `v32/f_07` |
| V32-C3 | Barra dourada vazia | Só a borda superior dourada; corpo escuro | `v32/f_01` (varredura de linhas) |
| V33-C1 | Inset do rosto ao vivo, estável | Retângulo (~5–205, 60–190), rosto corado, olhos semicerrados, boca entreaberta; expressão igual em f_01–f_07 | `v33_inset_f01/03/05/07.png` |
| V33-C2 | Coração enche devagar | Fração rosa 0,22→0,37; visual ~10%→~50% | `v33/f_01`–`f_07` |
| V33-C3 | Barra ciano vazia | Fração ciano 0,00 o clipe inteiro | `v33/f_01`–`f_07`; `measure2.py` |
| V33-C4 | Onomatopeias começam com a intensificação | Ausentes em f_01–f_02; "ぐちゅ" a partir de f_03; "ぱん" grande em f_07 | `v33/f_01`–`f_07` |

## 8. Limites e o que NÃO dá para saber destes vídeos

- **Nenhum botão é pressionado visivelmente.** São gravações de gameplay sem toque do jogador — as funções dos botões (livro, engrenagem, camiseta, "H", balão, proibições, perfil, "Y", botão azul) são inferidas pelo ícone e pelo contexto, não demonstradas. O que o botão azul dispara ao ser tocado é **[NÃO OBSERVÁVEL]**.
- **O que acontece com o coração em 100% é [NÃO OBSERVÁVEL].** A V32 começa com o coração ~95% e nada se dispara.
- **O significado do número do botão azul ("10" vs "100") é [NÃO OBSERVÁVEL].** Pode ser custo, nível, contagem — só se observa que muda por cena/estado.
- **O significado exato da barra dourada é [NÃO OBSERVÁVEL].** O comportamento (persistente, não muda em 7 s, cheia/vazia por cena) é o de nível/save — a leitura como "afeto" (P1.2) é um mapeamento para o desenho do ROSE (Q12/Q15), não uma leitura confirmada do jogo.
- **O olho azul (V32) e os botões da borda direita (V32) têm função [NÃO OBSERVÁVEL].**
- **As duas linhas de texto pequeno (V32) não são legíveis a 640×360.**
- **Os símbolos dentro dos ícones de proibição não são legíveis.**
- **A câmera livre é [NÃO OBSERVÁVEL]** nestes clipes — a câmera fica no POV o tempo todo; não dá para saber se o jogo tem câmera livre.
- **O texto japonês foi transcrito à vista** (o OCR não foi rodado; as transcrições das falas são leituras dos quadros e podem ter erro de um caractere).
- **Os 3 clipes têm só ~7 s cada.** Nenhum mostra um ciclo completo de progressão (coração chegando a 100%, clímax, troca de cena, destravamento). Tudo o que é "progressão" aqui é extrapolação de 7 s.

## 9. Referências (arquivos)

- **Relatório (este arquivo):** `~/workspace/rose-1.4.10/phase-2-2/REFERENCE_UI_GAME_ANALYSIS.md`
- **Quadros:** `~/workspace/rose-1.4.10/phase-2-2/reference_frames/ui_game/v31/f_01.png`–`f_07.png`, `v32/f_01.png`–`f_07.png`, `v33/f_01.png`–`f_07.png`
- **Crops de detalhe:** `v31_btn_f01.png`, `v31_btn_f07.png`, `v32_btn_f01.png`, `v32_btn_f07.png`, `v33_btn_f01.png`, `v33_btn_f07.png` (botão azul + barras); `v33_inset_f01.png`, `v33_inset_f03.png`, `v33_inset_f05.png`, `v33_inset_f07.png` (inset do rosto); `v32_edge_01/03/05/07.png`, `v32_twobtn_01.png`, `v32_twobtn_07.png` (botões da borda direita); `v31_topleft.png` (livro + engrenagem); `v31_topicon.png` (o "quadrado escuro" do topo da V31 é um quadro na parede da cena, **não** é UI)
- **Scripts de medição:** `reference_frames/ui_game/measure_ui.py`, `measure2.py`, `diag_colors.py`
- **Vídeos originais:** `~/workspace/user/media_library/video/e8/e8a9c65c88bd40499b0eb2bc532cca4d6f241b363a24403097b58e0413f63292.mp4`, `~/workspace/user/media_library/video/9b/9baf357dde90e31643af8772152bc142470529ea2cf926b4f270d5cfd60dd345.mp4`, `~/workspace/user/media_library/video/ed/edf056ce66f221638c9b0c8842b45ffcc4dcd6548a4e4894a47abe4ce6d4f033.mp4`
- **Nada foi tocado no jogo:** nenhuma alteração em arquivo do jogo, nenhum teste rodado, nenhum commit. Só leitura/análise e este relatório.
