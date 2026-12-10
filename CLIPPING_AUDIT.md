# Auditoria de clipping — a peça nunca cruza a pele

**Data:** 2026-12-08. **Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`,
branch `rose/buburosto-phase-2-2-refinement`, HEAD `3de8d84`. **Godot:** 4.7.2
(`phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`), `--headless --fixed-fps 60`.
**Nota:** durante a auditoria pousou `af19692` ("Document reference similarity
targets for Phase 2", só `docs/SIMILARITY.md`) — nenhuma linha de código do
jogo mudou; as medições, feitas em `3de8d84`, continuam válidas.
**Método:** code-first — ler o código, achar o defeito específico, medir com sondas
headless temporárias (não versionadas, em `/tmp/clip_probe.gd` e `/tmp/clip_shapes.gd`;
reproduzir com `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s /tmp/clip_probe.gd`).
**Regra do dono:** a peça nunca cruza a pele em nenhum momento, em nenhuma pose.
Headless mede; o Galaxy S25 é o juiz — nenhum número aqui é aprovação no aparelho.

## 1. O defeito medido (malha-vs-malha, pele posada)

Método: 9 amostras tip→base da peça, raio 37 mm no tip e 31 mm na haste
(`contact_query.gd:25-26`), distância ponto-triângulo à pele posada via
`surface_picker` (só superfícies de pele: Burnice `body_011`/`head_002`;
BUBUROSTO `Corpo`/`Rosto`/`Quadril`/`Pescoco`). Penetração = `raio − distância`
à pele. Estado: pose assentada (400 ticks) + inserção manual máxima
(`manual_insert_target = _max_insert()`). `depth`/`lat` são de `_zone()`.

| personagem | pose | meshPen | amostra | pele | minDist | depth | lat | eixo×inward | contato real |
|---|---|---|---|---|---|---|---|---|---|
| BUBUROSTO | oral | **30,7 mm** | s1 | Rosto | 0,3 mm | 67,4 | 8,6 | 7,3° | true |
| BUBUROSTO | rear | **29,9 mm** | s5 | Quadril | 1,1 mm | 67,8 | 5,7 | 4,8° | true |
| BUBUROSTO | chair | **30,2 mm** | s5 | Corpo | 0,8 mm | 28,3 | 61,8 | 65,4° | true |
| BUBUROSTO | prone | **30,8 mm** | s5 | Quadril | 0,2 mm | 67,6 | 7,5 | 6,3° | true |
| BUBUROSTO | stand_lean | **30,8 mm** | s8 | Quadril | 0,2 mm | 67,6 | 7,4 | 6,3° | true |
| BUBUROSTO | low_front | **34,9 mm** | s0 | Pescoco | 1,2 mm | 56,9 | 37,2 | 9,1° | **false** |
| BUBUROSTO | chest_close | 0,6 mm | s0 | Corpo | 36,4 mm | 0,0 | 75,3 | 90,0° | true |
| Burnice | oral | **26,8 mm** | s8 | head_002 | 4,2 mm | 67,0 | 11,9 | 10,0° | true |
| Burnice | rear | **30,4 mm** | s2 | body_011 | 0,6 mm | 64,1 | 22,6 | 19,4° | true |
| Burnice | chair | **35,9 mm** | s0 | body_011 | 1,1 mm | 47,6 | 48,5 | 45,6° | true |
| Burnice | prone | **32,6 mm** | s0 | body_011 | 4,4 mm | 67,9 | 4,5 | 3,8° | true |
| Burnice | stand_lean | **27,0 mm** | s3 | body_011 | 4,0 mm | 56,9 | 37,1 | 33,1° | true |
| Burnice | low_front | **25,9 mm** | s8 | head_002 | 5,1 mm | 50,1 | 46,0 | 11,6° | **false** |
| Burnice | chest_close | 7,7 mm | s4 | body_011 | 23,3 mm | 0,0 | 57,5 | 90,0° | true |

Leitura:

- **O número anterior (28–31 mm, BUBUROSTO) está confirmado e é o raio da haste:**
  vaginal 29,9–30,8 mm, oral 30,7 mm. A Burnice mede 27,0–35,9 mm vaginal,
  25,9–26,8 mm oral. Pior caso: Burnice `chair`, 35,9 mm; BUBUROSTO `low_front`,
  34,9 mm.
- **A centerline da peça corre SOBRE a pele, não por uma abertura:**
  `minDist` 0,2–5,1 mm com raio 31–37 mm — a haste está enterrada até quase o
  raio inteiro em pele fechada. Não há abertura modelada em nenhuma das duas
  malhas (ver §5).
- **O tip é cravado a 68,0 mm da âncora em todas as poses** (`tipAnchor` 67,9–68,1 mm):
  é `INSERT_PAST` (0,068 m), não uma profundidade anatômica. A profundidade é
  limitada por um cap fixo, nunca pela capacidade da boca/garganta ou da vagina.
- **`low_front` erra o alvo nas duas personagens:** lateral 37–46 mm,
  `real=false`, e a peça termina enterrada no pescoço (BUBUROSTO, 34,9 mm em
  `Pescoco`) / com 87,2 mm de penetração analítica no peito (Burnice, §3).
- **`chest_close` é o único ponto sem clipping relevante** (0,6 / 7,7 mm).
- **Variância entre execuções:** `depth`/`lat`/`eixo×inward` variam entre execuções — `chair` BUBUROSTO mediu depth 14–28 mm e eixo 65–78° em execuções diferentes (o verificador mediu 14,4–17,4 mm / 75,2–77,8° em 3 repetições; a oral varia em menor grau). As colunas de zona/ângulo da tabela são instantâneos de uma execução; a coluna robusta é o `meshPen` (~30 mm BUBUROSTO, ~35–36 mm Burnice `chair`, spread ~2 mm).

## 2. Causa no código

### 2.1 O resolvedor só empurra para fora — nunca desliza para o portal

`gameplay/adult_interaction.gd:1477` (`_resolve_piece`): varredura do tip +
clamp de 25 mm/tick (`contact_query.gd:30`, `STEP_BUDGET`) + empurrão ao longo
da normal do volume bloqueador. **Não existe nenhum termo tangencial:**
nada move a peça ao longo da superfície em direção à abertura. A regra do dono
(deslizar sobre a pele até a abertura e recentralizar) não tem nenhum código
correspondente — é o mecanismo que falta.

### 2.2 A janela de "entrada" engole o erro

`adult_interaction.gd:1525-1533`: `entering = dep > 0 and lat < portal.radius + TIP_RADIUS`.
O raio do portal é 16 mm e o do tip é 37 mm — **a janela lateral é 53 mm**.
O tip pode estar 53 mm fora do eixo da abertura e ainda ser tratado como
"entrando pelo portal", pulando a varredura (`:1534`) e o empurrão (`:1610`).
Com 53 mm de tolerância lateral e 37 mm de raio, a borda do tip pode estar
90 mm fora do eixo e o resolvedor acha que está dentro.

### 2.3 O tubo da cavidade é esculpido ao longo da peça, não do canal

`gameplay/contact_query.gd:37` (`CAVITY_MOUTH` 0,25 m), `:138-141`: o tubo livre (a linha 142 é a atribuição do portal)
vai da âncora −0,25 m (para fora) até `depth` para dentro, **ao longo do eixo
da peça** (`axis = -pivot.z`, passado por `_resolve_piece`), com raio =
raio da peça + 2 mm (`_inside_cavity`). Quando o approach está 42–56° fora do
`inward` (R5-6, citado no próprio arquivo), o tubo corta a pele: o resolvedor
trata como livre um corredor que atravessa pele fechada. Medido agora:
`chair` BUBUROSTO 65,4° fora do `inward`, `chair` Burnice 45,6°,
`stand_lean` Burnice 33,1° — é nessas poses que o tubo mais diverge do canal.

### 2.4 A Burnice não tem dado autorado de contato — cai no fallback da Rosé

`contact_query.gd:75-77` (`_portal`): só a BUBUROSTO tem portais;
a Burnice usa `FALLBACK_PORTALS` (`:58-60`, raio 16 mm / profundidade 140 mm,
legado da Rosé, nunca medido na malha dela). `:103-105`: os elipsoides de
região (`BUBUROSTO_REGIONS`, `:43-51`) só existem para a BUBUROSTO — a Burnice
não tem bloqueio de seio/nádega. O portal da Burnice é centrado na âncora dela
(`BURNICE_ANCHORS`, `adult_interaction.gd:154-161`), mas com raio/profundidade
de outra personagem. **Nada da Burnice foi copiado da BUBUROSTO e nada deve ser:
os dados dela precisam ser medidos na própria malha.**

### 2.5 A boca não abre para o tamanho da peça — e na Burnice não abre de todo

- `adult_interaction.gd:2026` (`_reactions`), `:2049-2055`: a abertura é
  `ORAL_GAPE_SOFT + proximidade` e, engajada, `ORAL_GAPE_MIN + 0,26·gap_t`
  (`gap_t = oral_inside/0,055`). **A grossura da peça nunca entra na conta.**
  Não há nenhum termo com `TIP_RADIUS`/`SHAFT_RADIUS` na boca.
- `adult_interaction.gd:2255` (`_oral_jaw`): o maxilar cai no máximo
  `0,022·core.leg` (23,5 mm Burnice / 18,6 mm BUBUROSTO), também sem a grossura.
- **Capacidade medida (pico de deslocamento do morph, valor 1,0):**
  BUBUROSTO `Mouth_Open01` = **17,1 mm** (valor 0,90 no engajamento).
  Mesmo no limite generoso (lábio superior e inferior movendo o pico em
  sentidos opostos), a abertura máxima é ~34 mm — contra 62 mm de haste e
  74 mm de tip. A boca **não pode** abrir para o tamanho da peça com o morph atual.
- **Burnice: não existe morph de boca.** `adult.face = {}` e `morph_cache`
  vazio (sonda `/tmp/clip_shapes.gd`): o GLB dela não tem **nenhum** blend shape
  no Godot — nem boca, nem `VaginaOpen`, nem pressões de peito/quadril.
  `_bind_mouth` não acha morph (`adult_interaction.gd:458-477`) e a âncora oral
  cai no fallback `ANCHORS.oral`. A única resposta de boca da Burnice é o grip
  do maxilar (`_oral_jaw`).

### 2.6 A vagina não abre para a peça — na Burnice o dent não escreve em nada

- BUBUROSTO `VaginaOpen`: pico medido **24,4 mm**, valor 1,00 no engajamento
  (dent no cap, 21,0 mm = `DENT_CAP`, `adult_interaction.gd:171`). O morph
  existe, mas 24,4 mm de deslocamento máximo não acomoda 62–74 mm de peça.
- Burnice: `VaginaOpen` **não existe**. O dent é calculado (21,0 mm) mas
  `_dent_write` retorna sem escrever (`adult_interaction.gd:2223-2224`:
  `if not morph_cache.has(morph): return`). O sinal de pressão existe; o canal
  visual que ele alimentaria não existe.
- Não há abertura modelada na malha de nenhuma das duas (ver §5).

### 2.7 A profundidade não é limitada pela capacidade — é um cap fixo

`adult_interaction.gd:1039-1042` (`_max_insert = _pose_standoff() + INSERT_PAST`,
`INSERT_PAST` 0,068 em `:101`): o tip vai sempre 68 mm além da âncora.
`ORAL_FEED_MAX` 0,095 (`:93`) e `VAGINAL_DEPTH_MAX` 0,14 (`:92`, usado em
`_real_contact` `:1790`) são fixos e independentes do tamanho da peça e da
capacidade da boca/garganta. Não existe "peça grande demais não entra toda".

### 2.8 O portão analítico (G3) é cego para este defeito — por construção

`tests/piece_contact_test.gd` (G3) mede penetração com a mesma `ContactQuery`:
a cavidade esculpida isenta a haste e o envelope é gordo. Resultado medido
agora, no mesmo estado engajado:

| pose | analítico (ContactQuery) | malha-vs-malha |
|---|---|---|
| oral/rear/chair/prone/stand_lean/low_front (oral+vaginal) | **0,0 mm** | 25,9–35,9 mm |
| Burnice `low_front` | 87,2 mm (chest) | 25,9 mm |
| Burnice `chest_close` | 48,0 mm (chest) | 7,7 mm |
| BUBUROSTO `chest_close` | 17,6 mm (lumbar) | 0,6 mm |

O G3 passa (0,0 mm) enquanto a pele é cruzada por 26–36 mm. **O teste não
está errado — ele mede outra coisa** (a consulta analítica, não a pele).
Qualquer fix que se apoie só no G3 vai "passar" sem corrigir o defeito.
A sonda malha-vs-malha desta auditoria é o instrumento certo para o fix
(medir na pele posada via `surface_picker`); ela é instrumento de auditoria,
não mecanismo de runtime (ver §6).

## 3. Dependência: o eixo da peça

O fix de clipping constrói sobre o eixo corrigido — o Grok está corrigindo o
eixo agora no prompt das affordances (defeito atribuído ao commit `18b6400`,
que girou a malha −90° em X).

**Medido nesta auditoria, em HEAD `3de8d84`, a rotação da malha está certa:**
eixo da haste a **5,2°** de `-Z` do pivot nas duas personagens (`axis = (−0,055, −0,073, −0,996)`),
ponta da malha a −126,9 mm (Burnice; BUBUROSTO −128,1 mm) = `tip_reach` com ereção 0 (`TIP_LENGTH` 0,141),
ponta da malha vs marcador do tip a 11,6 mm (Burnice; BUBUROSTO 11,7 mm), raio da haste na malha 28,0 mm
(× `SHAFT_RADIUS` 31 mm / `TIP_RADIUS` 37 mm), `custom.rotation = (−1,571, 0, 0)`,
`custom.scale = 2,188` uniforme (`adult_interaction.gd:564-580`,
`_align_piece_model`). O "mirar para baixo" **não se reproduz como erro de
rotação da malha** neste HEAD.

O que continua errado é a **mira da estação**: o eixo da peça vs o `inward`
anatômico mede até 65,4° (`chair` BUBUROSTO), 45,6° (`chair` Burnice),
33,1° (`stand_lean` Burnice) — isso é `_place_attached`
(`adult_interaction.gd:850-999`), a mistura approach/inward, não a rotação
da malha. E o `low_front` erra o alvo (lateral 37–46 mm, §1).

**Consequência para o prompt:** partir de `3de8d84` (ou do HEAD mais recente
quando for enviado, se o fix de eixo já pousou) e **re-medir o eixo com a
sonda antes de construir sobre ele** — o fix de clipping não deve assumir o
eixo, deve verificá-lo (`angle_negZ` ≤ ~5° e `axisVsInward` por pose).
A base da peça estende-se 47,2 mm atrás do pivot (Burnice; BUBUROSTO 47,7 mm) (`+Z`, o escroto): o fix
precisa levar em conta que a base também pode tocar (queixo/peito na oral).

## 4. Comparação com os arquivos de cena do Blender

`blender-models/` (Git LFS), Blender 4.0.2 headless, sondas em
`/tmp/blender_piece_contact.py`, `/tmp/blender_probe4.py`, `/tmp/blender_opening.py`
(sem modificar os `.blend`).

### 4.1 `yuri_backshots.blend` — peça `penis.001`, corpo `body.002`

Peça rigada (`RIG-Armature.001`, grupos `DEF-Bone*`), corpo feminino `body.002`
(6.503 verts). Amostras no quadro animado (sonda corrigida: cópia em memória
sem SUBSURF/WAVE/DISPLACE, só ARMATURE — a primeira sonda usou vértices crus e
não viu a deformação):

| frame | tip | dist. tip–pele | pior amostra |
|---|---|---|---|
| 30 | dentro | 10,8 mm | 14,4 mm (s8) |
| 60 | dentro | 12,0 mm | 13,1 mm (s8) |
| 100 | dentro | 28,9 mm | 31,6 mm (s7) |
| 140 | dentro | 23,0 mm | 41,3 mm (s7) |
| 180 | fora | 9,7 mm | 64,1 mm (s7) |
| 200 | dentro | 23,0 mm | 41,3 mm (s7) |

Caveat: a haste curva e o eixo reto da sonda vira entre os frames 60→100,
inflando o raio nas amostras 100+ — os números 100+ são limite superior, não
medida fina. Os números 30/60 (haste reta) são sólidos. O `worst_pen` é
sensível à janela de raio usada na seção transversal (frame 30: 10,8 mm com
janela 0,04 vs 14,4 mm com 0,05) — o achado sólido é tip-dentro + distância
do tip, não o pior-amostra.

**A fonte não tem abertura modelada:** análise de arestas de borda em
`body.002`/`body.004` — 78 arestas de borda; o maior loop é o aro do pescoço
(51×60 mm, 18 verts); o resto são fragmentos de 4–6 verts (9–28 mm). **Não
existe loop de abertura no intróito.** Na fonte, o tip fica *dentro* do volume
fechado do corpo (10–29 mm da pele mais próxima) e o cruzamento é escondido
pela fenda — é visual, não geométrico.

**Consequência:** "comparar com o Blender e ajustar até bater" (prompt antigo)
não pode significar zero interseção geométrica igual à fonte — a fonte mesma
intersecciona. A regra do dono (zero cruzamento + deslize + abertura que se
adapta) é **mais estrita que a geometria da fonte**; a fonte serve como
referência de *onde* a peça desliza (fenda), *onde* entra (intróito) e *como*
a cena enquadra o contato para escondê-lo — não como prova de zero clipping.

### 4.2 `burnice_blow.blend` — NÃO medido

A sonda não capturou o engajamento: a peça (`penis.comdom`, 814 verts) saiu
com transformação estática nos frames 540–845, o span dos verts `DEF-Bone`
deu 292 mm (vazamento dos grupos `ball`/`mask` no filtro — a haste tem
~147 mm na fonte) e o tip ficou 136–150 mm do corpo feminino mais próximo.
**Não invento número aqui:** falta identificar o quadro engajado e o corpo
que executa (há três corpos femininos no arquivo) e corrigir o filtro de
grupos (excluir `ball` e `mask`, não só `balls.bone`). É trabalho da
implementação do fix, não desta auditoria.

### 4.3 Referências de spec

`VIDEO_REPRODUCTION_SPEC.md` §2.5.10 (abertura/comportamento) e §2.25, e a
regra decidida em §"Regra de não-clipping" (2026-12-07): traseira desliza e
recentraliza sem cruzar; oral abre exatamente para o tamanho da peça e, se
grande demais, não entra toda. O relatório de paridade R2
(`~/workspace/burnice-work/r2/PARITY_REPORT.md`, `BURNICE_PARITY_REPORT_R2.md`)
**não foi usado como fonte de medidas** — está refutado pelo dono; nenhuma
medida dele foi reutilizada sem verificação.

## 5. O que o fix precisa fazer

1. **Deslizamento tangencial até a abertura** (`_resolve_piece`): quando a
   peça encontraria pele, ela desliza *sobre* a superfície em direção ao
   portal e recentraliza nele — um termo tangencial guiado pela geometria do
   portal, não só empurrão normal. Sem isso, qualquer approach fora do
   `inward` continua cruzando.
2. **Fechar a janela de `entering`:** a tolerância lateral (hoje 53 mm) tem
   de ser da ordem do raio do portal, não do raio do portal + raio do tip —
   ou o teste tem de exigir que o tip esteja de fato sobre a abertura.
3. **Alinhar o tubo da cavidade ao canal, não à peça:** a cavidade esculpida
   precisa seguir o `inward` anatômico (ou o approach corrigido), nunca um
   eixo 33–65° fora dele. O approach da estação (`_place_attached`) precisa
   mirar o canal — é parte do fix, não pré-requisito externo.
4. **Autorar os dados da Burnice na própria malha dela:** portais e regiões
   em `contact_query.gd` medidos na `body_011`/`head_002`, nunca copiados da
   BUBUROSTO nem do fallback da Rosé.
5. **Abertura que se adapta à peça (boca e vagina):**
   - BUBUROSTO: `Mouth_Open01` precisa de alcance para 62–74 mm (hoje 17,1 mm
     de pico); `VaginaOpen` precisa de alcance para a peça (hoje 24,4 mm).
   - Burnice: **autorar os morphs** — hoje não existe nenhum. Sem eles, não
     há boca que abra nem vagina que abra; o dent escreve no vazio.
   - A abertura é guiada pela **grossura da peça** até o máximo; além do
     máximo, a profundidade é limitada pela capacidade (`_max_insert`,
     `ORAL_FEED_MAX` passam a depender da capacidade, não de caps fixos).
   - A boca abre exatamente para o tamanho da peça: o canal de expressão
     (`_reactions`) precisa de um termo de grossura — hoje só há proximidade
     e profundidade.
6. **Corrigir a mira do `low_front`** (lateral 37–46 mm, tip no pescoço/peito)
   e do `chair` (eixo até 65° fora do canal) como parte do fix — são os
   piores casos medidos.
7. **Medir o fix na pele, não na consulta:** o portão de aceitação é a sonda
   malha-vs-malha (§1), não o G3 analítico (que é cego para o defeito, §2.8).
   O G3 continua como rede de segurança da consulta; o critério de clipping
   é zero penetração malha-vs-malha em todas as poses, nas duas personagens.
8. **Verificar o eixo antes de construir sobre ele** (§3): re-medir
   `angle_negZ` e `axisVsInward` no HEAD de partida.

## 6. Direção da solução — requisitos duros do dono

### 6.1 Performance é inegociável (2026-12-08 13:51)

**Nada que trave ou deixe lento o aplicativo.** Proibido: colisão da peça
contra o corpo inteiro; qualquer sistema pesado que cheque a peça contra tudo
a cada quadro; malha-vs-malha em runtime. O fix é **local e O(1) por tick**:

- **O corpo reage ao toque e à pressão, não a peça colide com um corpo
  rígido.** A superfície se deforma sob o contato e a pressão e se recupera
  (resposta de tecido mole no ponto de contato). Os canais já existem e já
  são locais: o dent (`DENT_CAP` 0,021, `DENT_IN_RATE` 0,025, `DENT_OUT_RATE`
  0,007, `adult_interaction.gd:171-173,2124-2140`) escreve morphs de pressão
  por região com entrada rápida e saída lenta — é a deformação com recuperação,
  e só escreve morphs. O fix estende esse idioma (pressão → deformação local
  → recuperação), não cria um colisor geral.
- **A penetração realmente abre os locais onde penetra.** As aberturas (boca,
  vagina) abrem/deformam para acomodar a peça, guiadas pelo tamanho/grossura
  dela, até o limite de capacidade (§5 item 5). É a abertura que se adapta à
  peça, não a peça colidindo com pele fechada.
- **Não fazer tudo ser tocável pela peça.** A peça nem vai tocar em tudo.
  Só os pontos de contato reais precisam de resposta: o portal ativo e a
  região sob o tip/haste naquele tick. Nada de colisão geral da peça contra
  o corpo inteiro.
- A sonda malha-vs-malha desta auditoria é **instrumento de auditoria**,
  não mecanismo de runtime: ela roda fora do jogo, por pose, para medir o
  fix — nunca dentro do loop do jogo.

### 6.2 Atrito por local (2026-12-08 13:52)

**Medir o atrito da peça nos locais da personagem é necessário** — sem isso
titjob, blowjob e penetração não fazem sentido. Cada local tem um perfil de
atrito diferente (peito, boca, vagina), e o atrito é o que dá a sensação de
resistência e de contato real: ele alimenta a resposta do corpo e a reação.

**O que define o atrito (modelo de contato):**

- **Pressão normal no contato (N):** o quanto a peça pressiona a superfície.
  O sinal já existe — é a pressão do dent (`dent_targets`/`dent_values`,
  calculada em `_resolve_piece` a partir da penetração desejada do tip na
  região, `adult_interaction.gd:1586-1600`, e consumida em `_dent`). Para a
  Burnice o sinal é calculado mas o morph não existe (§2.6) — o N existe
  mesmo sem o canal visual, e o modelo de atrito pode usá-lo nas duas
  personagens.
- **Superfície/local (μ):** o coeficiente varia por local (peito ≠ boca ≠
  vagina) e por estado (ex.: lubrificação — saliva `SALIVA_AMOUNT`,
  `adult_interaction.gd:119`, e o estado de fluido `spray`/`_cum_step` já
  existem como estados do jogo). μ é **por local e por estado**, medido/
  autorado por local — nunca copiado entre locais nem entre personagens
  (a mesma regra das âncoras e dos portais).
- **Velocidade relativa (v):** o quanto a peça desliza. O sinal já existe —
  `tip_velocity` e `speed` (`step()`, `adult_interaction.gd:1622+`).
- **O atrito se opõe ao movimento:** `F = μ(local, estado) · N · (−v̂)`.
  É a resistência que o usuário sente ao arrastar a peça.

**Como ele se conecta com a deformação e a reação:**

- **Arraste:** o atrito modula a resistência do arraste manual
  (`drag_penis` / `manual_insert`, `adult_interaction.gd:1222+`) — com mais
  atrito, o mesmo gesto avança menos; com lubrificação, avança mais. É o
  canal do "sentir" — sem ele o arraste é sem resistência, e o contato não
  parece real.
- **Deformação do tecido:** o atrito modula a taxa do dent — a pressão
  tangencial arrasta a superfície junto com a peça (o "puxão" da pele),
  somando à pressão normal. O dent hoje só vê a componente normal; o fix
  soma a componente tangencial (μ·N na direção do deslizamento) ao alvo de
  deformação da região.
- **Reação:** o atrito modula a satisfação/reação (`stimulate`,
  `adult_interaction.gd:1435`, que hoje usa profundidade e velocidade) — a
  resistência sentida é parte do estímulo, por local.

**Como medir por local (protocolo):** no estado engajado, por pose/local,
registrar o triplo (pressão do dent N, `tip_velocity` v, avanço do arraste
manual) em três regimes — parado, deslizamento lento, deslizamento rápido —
e em dois estados — seco e lubrificado. Derivar μ̂ por local/estado a partir
da resistência observada (avanço por unidade de gesto). Custo: O(1) por tick,
só quando `contact != ""` e só na região ativa — a mesma restrição de
performance do §6.1. Precedentes no código (reutilizar o idioma, não inventar
outro solver): `cloth/xpbd.gd:319,327-328` (amortecimento tangencial por
`material.friction`, normal travada) e `direct/grip_physics.gd:31-33`
(`friction_factor`). **A peça hoje não tem atrito nenhum** — grep por
`friction`/`atrito` em `gameplay/adult_interaction.gd` e
`gameplay/contact_query.gd` retorna zero.

## 7. O que NÃO foi medido

- **Visual no S25:** nada aqui é aprovação no aparelho. O fix precisa do
  julgamento do dono no S25, por pose.
- **`burnice_blow.blend`:** engajamento não capturado (§4.2) — sonda com
  defeito, não dado.
- **Vão labial em mm direto:** a capacidade da boca foi medida como pico de
  deslocamento do morph (17,1 mm), não como vão entre lábios em quadro —
  o limite superior (~34 mm) já prova a insuficiência; o vão exato é
  refinamento do fix.
- **Atrito (μ por local):** não existe no código e não foi medido — é trabalho
  do fix, com o protocolo do §6.2. Nenhum número de μ é afirmado aqui.
- **Custo de runtime do fix:** o fix precisa provar que não custa (G6,
  `< 160 µs/tick` de média do resolvedor, `piece_contact_test.gd`) — a
  auditoria não mediu custo de nada que ainda não existe.

## 8. Regras da casa aplicadas

- Auditoria code-first; teste como rede de segurança, não como trabalho.
  Nenhum código do jogo foi alterado; nenhum commit foi feito; nenhuma
  sonda foi versionada (tudo em `/tmp`).
- Nada copiado entre personagens: BUBUROSTO e Burnice medidas separadamente,
  com os próprios números.
- Nenhum teste afrouxado; nenhum número do relatório de paridade R2
  reutilizado (refutado).
- O prompt atualizado (`PROMPT_NEXT_AI_BURNICE_CLIPPING.md`) leva os achados
  desta auditoria, a direção do §6 e o modelo de atrito do §6.2, em linguagem
  neutra.
