# Plano de anatomia — Menu V2 (a frente maior)

**Decisão do dono (Lucas, 2026-12-10 00:33, DECIDIDO):** tudo deve ser
anatomicamente bonito e racional. **Status deste documento:** planejamento
(esta sessão). A criação é Blender-first e vem depois, quando houver avanço
nos principais + aprovação. Nada aqui foi corrigido, commitado ou empurrado.

**Restrição desta sessão (bloqueio de segurança):** os agentes da noite foram
bloqueados por um aviso de segurança do sistema ao rodar git, Blender ou
Godot sobre o repositório. **Este plano foi feito só por leitura de arquivos
+ parsing do GLB** — nenhum git, Blender ou Godot foi executado. As medições
marcadas **[MEDIDO — parsing]** são números tirados dos arquivos nesta
sessão; as marcadas **[A MEDIR — pós-desbloqueio]** exigem avaliação posada
(headless Godot / Blender) e têm protocolo + critério definidos aqui, não
número inventado.

**Personagem:** Hibana (Menu V2, branch `rose/menu-v2`, worktree
`phase-2-1-2/proj-hibana/`). **Nada da BUBUROSTO, da Burnice ou da Rosé foi
copiado para a Hibana** — cada número abaixo é dela (regra da casa). Onde um
número antigo (BUBUROSTO/Burnice) é citado, é só como contraste, marcado
como tal.

**Regras aplicadas:** não afrouxar nenhum limite; headless não é aprovação no
aparelho (o S25 é o juiz); renderizar → comparar com os vídeos → documentar
→ otimizar, sem parar (Lucas, 2026-12-10 00:26); anotar o que se aprendeu
(§10, Lucas, 2026-12-10 00:35).

---

## 0. O que foi medido nesta sessão (base de tudo abaixo)

Método: leitura de `adult_interaction.gd`, `contact_query.gd`,
`pelvis_plane_loader.gd`, das 7 poses `hibana_*.gd`, dos relatórios
`CLIPPING_AUDIT.md`, `PELVIS_PLANE001_FINDINGS.md`,
`PELVIS_SKINNED_PATCH_REPORT.md`, `MENU_V2_STATE_AUDIT.md`,
`newass/NEW_ASS_REPORT.md`, da spec e do `MEMORY.md` — e parsing direto
dos GLBs (`hibana.glb`, `hibana_pelvis_plane.glb`, `penis_hibana.glb`:
chunk JSON + posições de vértice do chunk BIN, sem Blender/Godot).

| # | Medição **[MEDIDO — parsing]** | Valor | Fonte / como |
|---|---|---|---|
| M1 | Âncora vaginal da Hibana | `HIBANA_ANCHORS["vaginal"] = (0, −0,033, 0,054)` × perna 0,9362 m = **(0, −30,9, +50,6) mm** no referencial local do `DEF-spine` ("pelvis" → `DEF-spine`, `rig/hibana.tres:14`) | `adult_interaction.gd:173-175` |
| M2 | Âncora vaginal vs pele (repouso) | Ponto-âncora em (0, 0,9587, −0,0356) no espaço do GLB; **vértice mais próximo de `body.011`: 2,9 mm** | parsing `hibana.glb` (DEF-spine rest (0; 1,0144; −0,0556); base sem flip de Z — a convenção com flip dá 36,4 mm, logo a sem-flip é a certa) |
| M3 | Âncora oral da Hibana | `(0, −0,030, 0,138)` × 0,9362 = (0, −28,1, +129,2) mm no `DEF-spine.006` (cabeça) | `adult_interaction.gd:174` |
| M4 | Âncora oral vs boca (repouso) | Ponto-âncora em (0, 1,5824, 0,1444); **distância ao centróide dos lábios (`skin.lips`): 0,3 mm**; vértice de lábio mais próximo: 4,8 mm | parsing `hibana.glb` (lábios: y 1,5751–1,5857, z 0,1385–0,1559) |
| M5 | Cavidade da boca (existe) vs garganta (não existe) | Boca (`mouth`): **y 1,569–1,609 (40 mm) × z 0,078–0,150 (72 mm de profundidade) × x ±0,032 (64 mm)**; dentes z 0,094–0,143; língua z 0,077–0,127. **Nenhuma geometria de garganta/tubo atrás da parede posterior (z ≈ 0,078).** Distância lábios → nuca ≈ **194 mm** (lábios z 0,144 → fundo da cabeça z ≈ −0,05) | parsing `hibana.glb` mesh 7 (`head.002`) |
| M6 | `hibana.glb` **não tem nenhum blend shape** | `targets=[0]` em **todas** as 12 primitivas das 9 malhas. `morph_cache` da Hibana é vazio no jogo | parsing `hibana.glb`; `adult_interaction.gd:410-416` (o cache é construído a partir de `get_blend_shape_count()`) |
| M7 | `VaginaOpen` não escreve nada na Hibana | `_dent_write("vaginal","VaginaOpen")` retorna sem escrever (`adult_interaction.gd:2236`: `if not morph_cache.has(morph):return`). O sinal de pressão (dent) existe; o canal visual não | `adult_interaction.gd:2123-2142, 2236-2239` + M6 |
| M8 | Patch da pelve (desenho externo) | Só existe para **ride** (`Plane.001`, 82 v / 48 f → 2844 v com Subsurf), **amazon** (`pussy`, 63 v / 30 f), **cum** (`pussy`, 36 v / 26 f). **base / ass / blow / boner NÃO têm patch** — o desenho é escondido nessas poses | `pelvis_plane_loader.gd:5-21` |
| M9 | Patch ride vs âncora vaginal | Patch rosa (`Material.004`) transformado por T_ride para o referencial do `DEF-spine`: extensão **y −54…+53 mm, z +31…+55 mm**; a âncora vaginal (y −30,9, z +50,6) cai **dentro da caixa do rosa, no terço inferior** (a 52 mm do centróide do rosa — o centróide é o meio do desenho inteiro, ânus + vagina) | parsing `hibana_pelvis_plane.glb` + T_ride do loader (convenção: colunas da Basis + flip de Z do import glTF) |
| M10 | Constância do patch rígido no ciclo | ride ~4 mm / 0,2°; amazon ~12 mm; cum 0,1 mm (corpo parado) | `pelvis_plane_loader.gd:22-27` |
| M11 | Peça (`penis.001`, `ab1015a`) | Base→ponta **124,4 mm**; `TIP_LENGTH` 0,124; `TIP_RADIUS` 0,022; `SHAFT_RADIUS` 0,024; esferas do sensor [−0,057, −0,119], raio 0,035. Checagem por PCA no GLB: glande (mat. `skin.coc.tip.002`) raio radial máx. **~19 mm** (Ø ~38 mm) — compatível com 22 mm | `MENU_V2_STATE_AUDIT.md:188`; parsing `penis_hibana.glb` |
| M12 | Caps de profundidade (código, não anatomia) | `INSERT_PAST` 0,068 (o tip vai **sempre 68 mm além da âncora**); `VAGINAL_DEPTH_MAX` 0,14; `ORAL_FEED_MAX` 0,095; `ZONE_DEPTH` 0,18; `VAGINAL_ENTRY` 0,005; `ORAL_ENTRY` 0,010 | `adult_interaction.gd:92-103, 1039-1048` |
| M13 | `ORAL_FEED_MAX` (95 mm) **excede a cavidade da boca (72 mm)** | Com o feed no máximo, o tip fica **~23 mm além da parede posterior da boca** — dentro do volume fechado da cabeça/pescoço, onde não há garganta | M5 + M12 |
| M14 | Satisfação hoje **não tem atrito nem lubrificação** | `stimulate()` (§4): taxa = `RATE_BASE` 5 + `clamp(depth/ZONE_DEPTH)·RATE_DEPTH` 26; oral ×1,15, peito ×0,9, zona certa ×1,25, velocidade ×0,55–1,7; `DECAY` 7/s. **Nenhum termo de atrito, de área de contato ou de lubrificação.** `grep friction/atrito` em `adult_interaction.gd` e `contact_query.gd` retorna zero | `adult_interaction.gd:55-57, 1447-1455, 1690-1692`; `CLIPPING_AUDIT.md §6.2` |
| M15 | Sucção hoje é só modulação senoidal da abertura | `SUCK_BASE` 2,2, `SUCK_SPEED` 8,5, `suck_phase` modula o `gape` (boca) — **não há afundamento da bochecha nem boca seguindo a peça na retirada** | `adult_interaction.gd:66-67, 2054-2063` |
| M16 | Ânus: **zero no código** | Nenhuma âncora, zona, portal, morph ou menção a `anal/asshole/anus` no jogo (só o comentário do loader: "anus/vagina" como desenho). Não há pose anal | grep em `DynamicInteraction/game/` + `pelvis_plane_loader.gd:5` |
| M17 | Canal vaginal interior: **0 faces** | Nenhuma geometria interior de canal no `hibana.glb` (só a pele fechada + o patch externo). O `body.011` do GLB é só `skin.001` (+ `glare.014`, `skin.nipple.005`) — **os materiais `vagina.001`/`asshole.001`/`inside.001` do `.blend` não sobreviveram ao GLB** | parsing `hibana.glb` mesh 3; `MEMORY.md` (canal interno 0 faces); `count_hibana_genital_faces.py` (o script que conta — rodar de novo no `.blend` é passo da criação) |
| M18 | Peça na `ass` nova (não commitada) | Base → pelve dele **8,6 mm** (conectada); ponta → pelve dela **52,8 mm** (engajada); reverse cowgirl, 0,6 Hz | `newass/NEW_ASS_REPORT.md` + `MEMORY.md` 2026-12-10 00:36 |
| M19 | Fluido como estado já tem ganchos | `fluid_renderer.gd`: `inside_vaginal_leak_rate()` / `inside_vaginal_drip_rate()` por pose — o "gozar dentro → vaza" já tem onde pousar | `ui/menu_v2/fluid_renderer.gd:67-70` |
| M20 | Atrito tem sinais, não tem modelo | Pressão normal N existe (dent, `adult_interaction.gd:1586-1600`); velocidade relativa existe (`tip_velocity`, `speed`); μ por local/estado **não existe**; precedente de idioma: `cloth/xpbd.gd:319,327-328` (amortecimento tangencial) e `direct/grip_physics.gd:31-33` (`friction_factor`) | `CLIPPING_AUDIT.md §6.2` |

**Consequência direta das medições:** a vagina está no lugar certo **em
repouso** (M2: 2,9 mm) e a boca está exata (M4: 0,3 mm) — o problema não é a
âncora. O problema é o que **falta ao redor dela**: não há abertura modelada
(M17), não há canal interior (M17), não há garganta (M5), a boca não tem
morph (M6), a `VaginaOpen` não escreve (M7), o desenho só existe em 3 das 7
poses (M8), o ânus não existe como dado (M16), e a profundidade é um cap
fixo (M12–M13). O plano abaixo constrói o que falta, sem tocar no que está
certo.

---

## 1. Vagina e ânus no lugar certo nas poses

### 1.1 Veredito por pose (repouso verificado; posado a medir pós-desbloqueio)

As âncoras são locais ao osso (`DEF-spine` para a vaginal, cabeça para a
oral) — **por construção elas acompanham a pose**. O que pode sair do lugar
na pose não é a âncora, e sim: (a) a pele deformada vs a âncora (o osso
`DEF-spine` carrega escala não-uniforme até 1,17× na `ride`; a pele é
deformada por `DEF-pelvis.L/R` + `DEF-spine`, que têm a **mesma origem** que
o `DEF-spine` — `PELVIS_SKINNED_PATCH_REPORT.md`); (b) o patch rígido vs a
pele (só medido na `ride`/`amazon`/`cum`, M10); (c) a existência do desenho
(M8). Por isso o veredito é dado em duas camadas: **repouso** (medido agora)
e **posado** (protocolo em §1.3).

| Pose | Zona | Patch (desenho) | Vagina (repouso) | Ânus (repouso) | O que falta / corrigir |
|---|---|---|---|---|---|
| `base` | — (neutra) | **Não existe** (`hibana_base.blend` não tem `Plane.001`) | No lugar (M2 — a âncora é a mesma em todas as poses) | Só como ideia: sem desenho, sem âncora (M16) | **Criar patch novo no Blender** (copiar o da `ride`, re-medir T no quadro base da `base`) + **autorar a âncora anal** (§1.2). Sem isso a `base` nunca mostra a anatomia — aceitável hoje (não há engajamento), obrigatório quando a `base` ganhar câmera traseira |
| `ride` | vaginal, 0,6 Hz | **Existe**, T constante ~4 mm (M10) | No lugar (M2 + M9: âncora dentro do rosa, terço inferior) | Desenho existe (parte superior do rosa); sem âncora | **Medir o gap patch↔pele nos extremos do ciclo** (a pelve desce ~0,7 m e as pernas abrem — o patch é rígido, a pele deforma). Se o gap passar de 10 mm no extremo, o caminho é o patch skinned (§1.4) ou T por fase |
| `blow` | oral, 1,33 Hz | **Não existe** | — (a vaginal não é usada) | — | Nada de vagina/ânus aqui. O trabalho do `blow` é a boca/garganta (§3) |
| `amazon` | vaginal, 1,2 Hz | **Existe**, T constante **~12 mm** (o pior dos três — M10) | No lugar em repouso; **re-medir T no pico do thrust** (a pelve dele levanta +200 mm, `be832c2`; o quadril dela tem rolagem lateral 17,1°) | Desenho existe; sem âncora | **Re-medir T no pico do thrust**; se passar de 10 mm, corrigir T por fase ou skinned (§1.4) |
| `ass` (nova, não commitada) | vaginal traseira, 0,6 Hz, reverse cowgirl | **Não existe** (o arquivo-fonte não tem patch) | Âncora correta por construção (segue o `DEF-spine` rodado 180°); **a verificar contra o patch quando ele existir** | Sem desenho, sem âncora | **Criar patch novo no Blender** (novo arquivo — a pelve dela está rodada 180° e sentada sobre ele; não reutilizar o T da `ride`). Peça já engajada (M18: 52,8 mm) — a abertura tem que estar onde a peça entra, não onde o T da `ride` diria |
| `boner` | peito (`chest_close`) | **Não existe** | — (a vaginal não é usada; a peça está vertical entre os seios) | — | Nada. Se um dia a câmera do `boner` mostrar a pelve, criar o patch — hoje fora do escopo |
| `cum` | vaginal, parada | **Existe**, T constante 0,1 mm (corpo parado) | No lugar | Desenho existe; sem âncora | Nada urgente. A `cum` é o palco do "gozar dentro → vaza" (§5.4) — o canal (§2) é pré-requisito do vazamento correto |

### 1.2 O ânus — onde deveria estar (estimativa medida, a firmar)

Não há âncora anal e nunca houve. A posição é derivável do que existe:

- **No desenho:** o rosa da `ride` (`Material.004`) transformado para o
  `DEF-spine` local ocupa **y −54…+53 mm, z +31…+55 mm** (M9). A vagina é o
  terço inferior (y ≈ −54…−15 mm, onde cai a âncora vaginal, y −30,9 mm).
  **O ânus é o terço superior do rosa: y ≈ +15…+53 mm, z ≈ +31…+55 mm, x = 0.**
  Estimativa de centro: **`DEF-spine` local (0, +32, +44) mm** — a firmar
  separando o rosa em dois aglomerados (o rosa tem duas manchas: a vaginal,
  maior e inferior, e a anal, menor e superior — separar por conectividade
  no `hibana_pelvis_plane.glb`).
- **Na pele:** a linha média do períneo (`body.011`, |x| < 20 mm) tem o
  ponto mais baixo em **y 0,791, z +0,029** e a banda y 0,94–1,02 cobre
  z −0,084…+0,085 (a fenda). O ânus fica na linha média, **~40–60 mm acima
  (posterior) da âncora vaginal, sobre a fenda** — coerente com o terço
  superior do rosa.
- **O que autorar:** `HIBANA_ANCHORS["anal"]` no mesmo referencial
  (`DEF-spine` local, × perna), medido no GLB em repouso pelo mesmo método
  da vaginal (meio do par bilateral mais alto da face inferior, confirmado
  contra o aglomerado superior do rosa). **Não copiar o offset da vaginal.**
  E um portal anal em `contact_query.gd` (mesma estrutura do vaginal, raio
  e profundidade próprios — o ânus é menor que a vagina; raio a medir no
  rosa). **Sem gameplay anal agora:** nenhuma pose usa o ânus e nenhum
  vídeo V1–V30 é referência de sexo anal — a âncora/portal é dado anatômico
  para o desenho e para o futuro, não uma zona de contato ativa. Não
  inventar comportamento que os vídeos não mostram.

### 1.3 Protocolo de checagem posada [A MEDIR — pós-desbloqueio]

Para cada pose (`ride`, `amazon`, `ass`, `cum` — as vaginais; `blow` para a
boca, §3.5), no quadro base **e** nos dois extremos do ciclo:

1. **Âncora vs pele:** distância da âncora vaginal ao vértice de `body.011`
   mais próximo, com a pose aplicada. Critério: **≤ 5 mm** (o repouso mede
   2,9 mm — M2; a pose não pode degradar mais que ~2 mm).
2. **Patch vs pele:** distância NN do patch à pele posada (o mesmo método
   do `PELVIS_SKINNED_PATCH_REPORT.md`: média/mediana/p90). Critério:
   **mediana ≤ 20 mm, p90 ≤ 40 mm** (o gap conhecido do decal é ~2–3 cm em
   repouso; na pose não pode virar decal flutuante nem enterrado).
3. **Peça vs abertura:** a peça entra pela abertura, não pela pele — o
   instrumento é a sonda malha-vs-malha do `CLIPPING_AUDIT.md §1`
   (penetração = raio − distância à pele posada). Critério: **0 mm de
   penetração fora do portal** (a regra do dono, §2.5.10).
4. **Render + olhar:** traseira/lateral da pelve em cada pose, comparar com
   V30 ato 4 (`f_077`: fenda estreita, nádegas redondas) e V25 (abertura em
   close). Se o render mostrar a peça entrando fora da fenda, a âncora está
   errada mesmo com o número bom — o olho manda.

### 1.4 Quando criar novos arquivos Blender (autorização do dono)

- **Patches para `base`, `ass`, `blow` (só se a câmera mostrar a pelve) e
  `boner` (idem):** os arquivos atuais não têm o objeto — **criar novo
  arquivo Blender** por pose, copiando o `Plane.001`/`pussy` da `ride` e
  re-ajustando à pelve daquela pose (o T não transfere entre poses —
  `pelvis_plane_loader.gd:13-15` provou: o patch da `ride` na `ass` caiu
  ~10 cm fora, na lombar).
- **Se o patch rígido falhar no ciclo** (gap > 10 mm no extremo, §1.3 item
  2): o caminho skinned está **bloqueado até resolver o referencial**
  (`PELVIS_SKINNED_PATCH_REPORT.md`: o rest do GLB ≠ o rest do Blender,
  4,8 cm em `DEF-spine` — bakear o bind **no referencial do Skin do jogo**,
  critério < 5 mm vs rígido no quadro base). Não trocar o rígido sem isso.
- **Canal vaginal e garganta (§2, §3):** sempre arquivos novos — não há
  geometria para reaproveitar (M17, M5).

---

## 2. Canal vaginal interior

### 2.1 O que é (e o que não é)

Um **tubo interior real** — geometria com faces, parede interna, pregas e
fundo fechado — que começa na abertura (o intróito, onde hoje só há o
desenho rosa do patch) e segue para dentro do corpo, na direção do canal
anatômico. **Não é** uma textura, **não é** o patch externo, **não é** um
colisor: é malha visível pelo raio-X futuro (§2.5) e é a superfície que a
peça toca — é ela que gera o atrito (§4).

Referências: **V16** (§2.16.2 — o canal em corte frontal: paredes
rosadas/vermelhas, a haste dentro, filetes brancos ao redor da haste, o
branco como **estado persistente** do canal, não evento); **V18** (§2.18.2 —
o canal em corte de perfil: paredes com **pregas desenhadas**, a haste
entrando na horizontal, o anel oval vermelho da abertura); **V25** (§2.25.2
— a abertura se conforma ao diâmetro local: fenda ~30–35 px → oval ~45–47
px (~1,5×) antes do contato → ~60+ px (~2×) na glande → ~40 px na haste);
**V30** atos 2 e 4 (§2.30.4/§2.30.6 — a peça engajada o ato inteiro, a fenda
é uma linha fina, as bandas não abrem em cratera); **V29** (§2.29.1 — as
bandas se afastam lateralmente, nunca uma cratera).

### 2.2 Dimensões (alvos — a firmar na malha antes de modelar)

| Dimensão | Alvo | Base |
|---|---|---|
| Comprimento do canal (intróito → fundo) | **~140 mm** | `VAGINAL_DEPTH_MAX` 0,14 (M12) — o canal tem que acomodar a profundidade máxima que o jogo permite; a peça tem 124,4 mm (M11) e o tip vai 68 mm além da âncora (M12) |
| Diâmetro em repouso (colapsado) | **~0–15 mm** (fenda fechada, paredes em contato) | V25 quadro 100: fenda estreita ~30–35 px; V30 ato 4: "a fenda é uma linha fina" |
| Diâmetro ocupado (com a peça) | **= diâmetro local da peça** (glande Ø ~38–44 mm → haste Ø ~48 mm) | V25: a abertura acompanha o diâmetro local (glande ~60+ px, haste ~40 px) — **a abertura é uma fenda que se deforma, nunca um buraco fixo** |
| Espessura da parede | **~8–12 mm** | Espessura de tecido mole plausível para não z-fight com a pele externa; a firmar contra a pele (a pele externa na pelve tem ~2–3 cm de gap ao patch — M10) |
| Pregas (rugae) | **3–5 anéis de prega** ao longo do canal, altura ~2–3 mm | V18: "paredes internas rosadas/vermelhas com pregas desenhadas (dobras da parede vaginal, em relevo)" |
| Fundo (cérvix) | **Domo fechado**, não um buraco; a peça **não atravessa** o fundo | Anatomia: o canal termina no colo do útero; a regra de não-clipping (§2.5.10) proíbe atravessar |
| Direção do canal | Do intróito para **dentro e para cima, ~30–45° acima da horizontal** (em pé), seguindo o eixo da pelve | V18 perfil: a haste entra pela direita e segue para baixo-esquerda dentro do canal (na pose de quatro); o eixo do canal é o `inward` anatômico — o mesmo que o portal deveria mirar (`CLIPPING_AUDIT.md §2.3`: o tubo da cavidade hoje segue o eixo da peça, não o canal) |

**Atenção — a razão glande/haste está invertida nos números atuais:**
V25 mede a abertura na glande ~1,5× a abertura na haste (60+ px vs 40 px).
Os raios analíticos atuais têm **tip (22 mm) < haste (24 mm)** (M11) — o
contrário. Antes de modelar o canal, **medir o Ø da glande e o Ø da haste
na malha `penis.001` por secções perpendiculares ao eixo da haste** (a
medição por PCA desta sessão é grosseira: o eixo inclui base/bolas). Se a
malha confirmar glande < haste, corrigir os raios analíticos (ou a malha)
para a lei de V25 — senão o canal vai abrir mais na haste que na glande, o
inverso do vídeo.

### 2.3 Como se conecta ao que existe

1. **Abertura (intróito):** o anel de entrada do canal coincide com o
   centro do rosa da `ride`/`amazon`/`cum` (o terço inferior — M9) e com a
   âncora vaginal (M2). O patch externo continua existindo — ele é o
   **desenho externo** (lábios, pele); o canal é o **volume interno**. A
   costura é no anel: a borda do canal (primeiro anel de vértices) é
   soldada à borda interna do desenho, sem vão e sem sobreposição — o
   critério visual é V25 quadro 120: "os lábios se conformam ao formato da
   glande", sem buraco fixo e sem atravessamento.
2. **Abertura que se adapta (a lei de V25):** o anel de entrada **não é
   rígido** — ele é um morph/skinned dirigido pelo diâmetro local da peça
   que o atravessa: fechado (fenda) sem peça → oval ~1,5× com as mãos
   espalhando as nádegas (V25 quadro 110 — as mãos ajudam a abrir antes do
   contato) → ~2× na glande → conformado à haste. Os morphs de abertura
   são **novos** (não existe `VaginaOpen` na Hibana — M7): autorar
   `VaginaOpen` (e `VaginaOpen_L/R` por lado, no idioma do dent por lado —
   `per-side-dent-driver/`) no `.blend`, com alcance para **Ø 48 mm**
   (a `VaginaOpen` da BUBUROSTO tinha pico de 24,4 mm — insuficiente para
   62–74 mm de peça; `CLIPPING_AUDIT.md §2.6`).
3. **O canal segue a pose:** o canal é skinned aos mesmos ossos da pelve
   (`DEF-pelvis.L/R`, `DEF-spine`, `DEF-spine.001` — os ossos dominantes do
   patch, `PELVIS_SKINNED_PATCH_REPORT.md`) **no referencial do Skin do
   jogo** (lição do rest ≠ rest — §10). Não bakear no rest do Blender.
4. **As bandas (V29):** a abertura do canal é acompanhada pelo afastamento
   lateral das nádegas inteiras (o dent por lado já existe — `102397e`):
   quando a peça entra, as bandas se afastam lateralmente
   proporcionalmente à abertura, **nunca uma cratera** (V29-C2). O canal
   não é deformado por cratera — ele é **aberto** pelas bandas.
5. **O fluido dentro do canal:** o branco do V16 é estado persistente do
   canal (filetes ao redor da haste desde o quadro 0). O canal tem um
   material/estado de umidade próprio (§5) — o fluido não é só partícula
   fora do corpo (`spray`), ele **vive dentro do canal** e vaza por
   gravidade quando a peça sai (V6-D2: escorrimento sobre as coxas internas
   com a peça fora; V4: filete entre as nádegas até o lençol).

### 2.4 Passo a passo para criar no Blender (Blender-first)

1. **Base:** abrir `hibana_ride.blend` (é o arquivo que tem o `Plane.001`
   e a pose de referência vaginal; o rig certo é `rig.001`/`kat.002` para a
   personagem — lição do rig errado, §10 — confirmar antes de derivar).
2. **Medir antes de modelar:** no quadro base da `ride`, medir (a) a
   posição do intróito (âncora vaginal → M2), (b) o eixo do canal
   (`inward` anatômico — a direção em que a peça entra sem cruzar pele),
   (c) o Ø da glande e da haste da `penis.001` por secções, (d) a distância
   intróito→fundo disponível dentro do volume da pelve (não pode sair do
   corpo por trás — o fundo tem que caber dentro da pelve).
3. **Modelar o tubo:** tubo de **~140 mm**, secção circular, 16–24
   segmentos radiais, 10–14 anéis ao longo do comprimento; parede dupla
   (interna visível + externa para não ver através); **3–5 anéis de prega**
   (deslocamento radial senoidal ~2–3 mm, como as pregas do V18); fundo em
   domo fechado; anel de entrada com a borda alinhada ao rosa do patch.
   Material interno rosa/vermelho (`Material.004`-like, RGB ~0,825/0,458/
   0,517 — o rosa do patch) com rugosidade alta (tecido úmido, não plástico).
4. **Skinning:** pesar o tubo por `DEF-pelvis.L/R` (anel de entrada),
   `DEF-spine` (meio) e `DEF-spine.001` (fundo) — falloff suave ao longo do
   tubo; **bakear o bind no referencial do Skin do jogo** (critério < 5 mm
   vs o rígido no quadro base — §1.4).
5. **Shape keys de abertura:** `VaginaOpen` (anel de entrada 0 → Ø da
   haste), `VaginaOpen_Glans` (anel ~2× na passagem da glande — a lei de
   V25), `VaginaOpen_L` / `VaginaOpen_R` (por lado). Alcance: Ø 48 mm.
   Exportar com os shape keys (o GLB da Hibana hoje tem zero — M6; a
   exportação tem que preservá-los, como o `.blend` da BUBUROSTO
   preservava `Mouth_Open01`/`VaginaOpen`).
6. **Repetir por pose:** o canal é um objeto por pose (como o patch — um
   por arquivo). `ride` primeiro (tem o patch e a referência); `amazon` e
   `cum` depois; `ass` (nova) junto com o seu patch.
7. **Importar e ligar:** o canal entra no jogo como malha skinned da
   Hibana (não como patch separado); o `_dent_write` passa a ter onde
   escrever (M7 resolvido); o `contact_query.gd` ganha o portal vaginal
   **medido no canal** (raio = raio do anel de entrada; profundidade =
   comprimento do canal — substituindo o `FALLBACK_PORTALS` da Rosé, que é
   o que a Hibana usa hoje, `contact_query.gd:58-60,75-78`).
8. **Validar:** render traseiro/lateral + raio-X de teste (o canal tem que
   ser visível em corte, como V16/V18) → comparar com V25 (a abertura
   acompanha o Ø local) e V30 ato 4 (fenda fina, sem cratera) → documentar
   discrepâncias → otimizar. Sem afrouxar: 0 mm de penetração fora do
   portal (§1.3 item 3).

### 2.5 O raio-X futuro (o canal é o pré-requisito)

A visão raio-X (Lucas, 2026-12-07 23:57, decidido — trabalho futuro) é uma
**janela de corte** sobre a pelve que mostra o canal em perfil/frontal com a
peça dentro — V16 (slot frontal x 0,433–0,558, y 0,58–0,78, estável desde o
quadro 0), V17 (a janela que surge) e V18 (oval lateral x 0,588–0,747,
y 0,447–0,703, eixo maior na diagonal acompanhando o canal). **Sem o canal
real não há o que mostrar na janela** — a janela de hoje mostraria pele
fechada. Por isso o canal (§2.4) vem antes do raio-X, e o raio-X é só o
**modo de apresentação** do canal: um shader de corte/transparência na pele
sobre a pelve + o canal renderizado por dentro. O raio-X não precisa de
geometria nova — precisa do canal + da janela. (A pose de quatro do V18 é
referência de pose futura — a ROSE não tem pose de quatro; não confundir com
o `prone`.)

---

## 3. Canal da garganta (para o `blow`)

### 3.1 O que existe e o que falta

Existe a **cavidade da boca**: 40 mm de altura × 72 mm de profundidade ×
64 mm de largura (M5), com dentes, língua e lábios modelados, e a boca que
abre por osso (`DEF-jaw_master`, ~10° — `hibana_blow.gd:85-90`) + o drive
dos lábios por translação (`3931ebf`, pico 70,6 mm). **Falta tudo atrás da
parede posterior (z ≈ 0,078): não há garganta** — nenhum tubo, nenhum
fundo, nenhum limite anatômico. Hoje o `ORAL_FEED_MAX` (95 mm) empurra o tip
23 mm para dentro do volume fechado da cabeça (M13), e o `INSERT_PAST`
(68 mm além da âncora) crava o tip sem perguntar o que há atrás.

Referências: **V30 ato 3** (§2.30.5 — oral 1,33 Hz, cabeça para ~1,5 s
antes do fluido, fluido em fio crescente por gravidade, sem pulso, sem
reação); **V24** (§2.24.2 — a bochecha afunda na retirada/sucção, cheia no
fundo; a boca abre no tamanho da peça; saliva contínua; ciclo 0,48 Hz
assimétrico, recuo lento ~1 s + empurrão rápido ~0,35 s); **V26** (§2.26 —
cabeça para ~4,0 s antes do fluido; fluido cresce gradual, sem jato aéreo;
haste NÃO pulsa); **V28** (§2.28 — fluido em três ondas; peça nem visível).

### 3.2 Dimensões (alvos — a firmar na malha da cabeça)

| Dimensão | Alvo | Base |
|---|---|---|
| Comprimento da boca (lábios → parede posterior) | **~72 mm** (medido, M5) | parsing `head.002` |
| Comprimento da garganta (parede posterior → fundo) | **~40–50 mm** | A garganta (faringe) desce atrás do palato mole; o tubo tem que caber entre a parede posterior e a coluna cervical sem atravessar a nuca |
| Comprimento total do canal oral (lábios → fundo) | **~115–120 mm** | 72 + 45 — é o comprimento que o `ORAL_FEED_MAX` (95 mm) tem que respeitar com margem |
| **Limite de introdução (hard stop)** | **120 mm a partir dos lábios** | Ver §3.3 — nunca perto da nuca (194 mm) |
| Diâmetro do tubo | **= diâmetro local da peça** (haste Ø ~48 mm, glande Ø ~38–44 mm); colapsado ~15–20 mm | Mesma lei de V25 (a abertura acompanha o Ø local); a boca abre no tamanho da peça (V24-C4, `3931ebf` 70,6 mm) |
| Direção | Dos lábios para **trás e para baixo**, ~20–30° abaixo da horizontal, curvando para a faringe | A peça entra pela boca e desce — não vai reta para trás (é o que a faria sair pela nuca) |

### 3.3 O limite de introdução + engasgo + retração (Lucas, 2026-12-10 00:28, DECIDIDO)

Três comportamentos, com números:

1. **A peça NUNCA sai pela nuca.** A distância lábios → nuca é ~194 mm
   (M5). O hard stop fica em **120 mm a partir dos lábios** — 74 mm de
   margem até a nuca. Em termos do código: o `ORAL_FEED_MAX` (95 mm) passa
   a ser **limitado pela capacidade** (`min(ORAL_FEED_MAX, 120 mm − margem)`)
   e o `_max_insert()` oral passa a depender do canal, não de cap fixo
   (`CLIPPING_AUDIT.md §2.7`: hoje a profundidade é um cap fixo, nunca a
   capacidade). A peça que for grande demais **não entra toda** — a regra
   de não-clipping da oral (§2.5.10): "a boca se adapta até o máximo, e
   além do máximo a inserção é limitada".
2. **Limite de introdução com dois patamares:**
   - **Zona confortável: 0–70 mm** (dentro da boca, até a parede
     posterior). É onde o ciclo oral normal vive (V30 ato 3: a peça entra
     e sai da boca a 1,33 Hz sem ir ao fundo).
   - **Zona de garganta: 70–95 mm** (o tip passa a parede posterior e
     entra na garganta). Permitido, mas é onde mora o engasgo.
   - **Hard stop: 120 mm.** Além dele, não entra mais — a peça para, não
     atravessa.
3. **Engasgo + retração:** se o tip passar de **~75 mm** (a parede
   posterior + 3 mm — o ponto em que a glande cruza o palato mole), dispara
   o reflexo de engasgo: (a) **visível** — a garganta contrai (morph do
   tubo), a cabeça recua levemente, a boca abre um pouco mais (o gesto é
   keyframed no Blender — autorização Blender-first, Lucas 2026-12-10
   00:24 — não um atalho em Godot); (b) **mecânico** — a peça **retrai**
   para **~55 mm** (de volta à zona confortável) e fica bloqueada de
   re-entrar na zona de garganta por ~1–2 s (um cooldown — não é punição,
   é o reflexo). O engasgo é um **evento discreto e visível**, não um
   estado contínuo: ele acontece no cruzamento do limite, não a cada ciclo.
   Referência de ritmo: o engasgo não existe em V24/V26/V28/V30 ato 3 (a
   peça nunca vai tão fundo neles) — por isso o limite é **desenho
   anatômico** (a distância boca→garganta no modelo), não medição de vídeo;
   os vídeos dão o comportamento normal (o que NÃO dispara o engasgo).

### 3.4 A sucção (V24) e o bloqueio da entrada desalinhada (Lucas, 2026-12-10 00:24, DECIDIDO)

Dois comportamentos da "reação da boca" ao contato — distintos da abertura
`3931ebf` (que é só o tamanho):

1. **Sucção na retirada (V24):** ao puxar para fora, ela **suga** — a
   **bochecha afunda** (concavidade ao redor da boca, V24 quadros ~45/~122)
   e **a boca vai no sentido da peça saindo** (os lábios acompanham a peça
   enquanto ela sai). Na posição funda a bochecha está cheia/neutra
   (quadros ~15/~30/~184). É **canal de fase do ciclo, não do fluido**
   (acontece na retirada de cada ciclo). O que falta: um morph
   `Cheek_Suck` (bochecha afundando) + o drive dos lábios seguindo a peça
   na retirada (hoje o `suck` só modula o `gape` senoidalmente — M15).
   Blender-first (a deformação da bochecha é gesto keyframed); o Godot
   decide **quando** (a fase do ciclo — a retirada).
2. **Bloqueio da entrada desalinhada:** se a peça for introduzida no
   **canto** da boca (fora do centro), ela **NÃO entra** — é bloqueada e só
   entra quando alinhada. É o portão da abertura: alinhada → entra;
   desalinhada → bloqueada. O que falta: (a) o teste de alinhamento em
   tempo real no Godot (o tip está dentro do raio do portal oral? — hoje a
   janela de `entering` tem 53 mm de tolerância lateral, `CLIPPING_AUDIT.md
   §2.2` — tem que fechar para a ordem do raio do portal); (b) o gesto de
   ser bloqueada keyframed no Blender (a peça parando no canto da boca).
   Godot decide (alinhado/não), Blender mostra (o gesto).

### 3.5 Passo a passo para criar no Blender (Blender-first)

1. **Base:** `hibana_blow.blend` (o arquivo do `blow`; rig certo
   `rig.001`/`kat.002` — §10).
2. **Medir antes de modelar:** (a) a boca (já medida — M5); (b) a distância
   lábios → parede posterior → nuca ao longo do caminho curvo da garganta
   (não em linha reta — o tubo curva para baixo); (c) o Ø da glande/haste
   (§2.2 — a mesma medição serve aqui).
3. **Modelar o tubo:** da parede posterior (z ≈ 0,078) descendo ~40–50 mm
   em curva suave para trás-baixo, terminando em domo fechado (o esôfago
   não é um buraco aberto — a peça não desce ao estômago); secção circular
   16 segmentos; parede dupla; material rosa/vermelho úmido (o interior da
   boca — `mouth` — já existe como referência de cor).
4. **Skinning:** pesar ao `DEF-jaw` (entrada), aos ossos do pescoço
   (`DEF-spine.005/006` — a cabeça/pescoço) e ao `DEF-spine.004` (fundo);
   bind no referencial do Skin do jogo (§1.4).
5. **Shape keys:** `Throat_Open` (o tubo dilata ao Ø local da peça),
   `Throat_Gag` (a contração do engasgo — o tubo aperta + a parede
   posterior avança), `Cheek_Suck` (a bochecha afunda — na verdade é um
   morph da **face externa**, não do tubo: pesar na bochecha, não na
   garganta), `Mouth_Follow` (os lábios seguindo a peça na retirada — ou
   drive por translação como o `3931ebf`, se o rig não levar).
6. **Animar (Blender-first):** a sucção (bochecha afundando na retirada),
   a boca seguindo a peça para fora, o engasgo (contração + recuo da
   cabeça), o bloqueio no canto — como clips keyframed, importados pelo
   método delta como as poses.
7. **Ligar no jogo:** o `ORAL_FEED_MAX` e o `_max_insert()` oral passam a
   usar o comprimento do canal (120 mm hard stop, §3.3); o teste de
   alinhamento fecha a janela de `entering`; o engasgo dispara a retração
   para 55 mm + cooldown.
8. **Validar:** render do `blow` em perfil (comparar com V24: bochecha
   afunda no recuo, cheia no fundo; boca no tamanho da peça) e frontal 3/4
   (comparar com V30 ato 3: 1,33 Hz, cabeça para antes do fluido, fio
   crescente por gravidade) → documentar → otimizar. Critério: 0 mm de
   penetração fora da boca; o tip nunca passa de 120 mm; o engasgo é
   visível quando dispara.

---

## 4. Satisfação = atrito em todo o pênis

### 4.1 O modelo (substitui e estende o `stimulate()` atual)

**Princípio (Lucas, 2026-12-10 00:33):** a satisfação é **equivalente ao
atrito em todo o pênis** — a peça dentro do canal (vaginal ou garganta)
sofre atrito em **toda a sua superfície de contato**, e é esse atrito que
gera a satisfação. Hoje o `stimulate()` só vê profundidade e velocidade
(M14) — ele não sabe onde a peça toca, quanto dela está dentro, nem com que
força.

**O modelo — por segmento, ao longo da peça:**

```
Dividir a peça em N = 8 segmentos iguais ao longo do seu comprimento
(124,4 mm → ~15,5 mm por segmento, do tip à base).

Para cada segmento i, em cada tick:
  c_i   = fração do segmento dentro do canal (0 fora, 1 dentro)
          — depende da profundidade de inserção d e da posição do segmento
  N_i   = pressão normal no segmento = pressão do dent naquela profundidade
          (o sinal já existe — M20; o dent hoje é um escalar por região,
          aqui ele vira um perfil N(s) ao longo do canal: máximo no anel
          de entrada + no rebordo da glande, menor no meio do canal)
  μ_i   = μ(zona, estado) — §4.2
  v_i   = velocidade relativa peça↔canal naquele segmento (o vaivém:
          todos os segmentos têm ~o mesmo v no deslizamento axial)
  dF_i  = μ_i · N_i · c_i            (força de atrito no segmento)
  dS_i  = k · dF_i · |v_i| · dt      (contribuição à satisfação)
  S_rate = Σ_i dS_i  (+ termo base de profundidade, o atual, com peso menor)
```

- **"Em todo o pênis" é literal:** a satisfação é a **soma sobre os
  segmentos em contato** — uma peça mais comprida dentro do canal gera mais
  atrito total que uma ponta só; uma peça retirada (c_i = 0 em todos) gera
  zero por atrito (só o termo base, que decai — `DECAY` 7/s).
- **O atrito se opõe ao movimento** (`F = μ·N·(−v̂)` — `CLIPPING_AUDIT.md
  §6.2`): ele também é a **resistência sentida** ao arrastar a peça
  (`drag_penis`/`manual_insert`) — com mais atrito, o mesmo gesto avança
  menos. É o canal do "sentir". O atrito alimenta **três** saídas: (a) a
  satisfação (este modelo); (b) a resistência do arraste; (c) a deformação
  do tecido (a componente tangencial soma ao dent — o "puxão" da pele).
- **Custo:** O(1) por tick, só quando `contact != ""` e só na região ativa
  (a restrição de performance do `CLIPPING_AUDIT.md §6.1` — nada de colisão
  de corpo inteiro, nada de malha-vs-malha em runtime).

### 4.2 μ por local e por estado (valores de desenho — os vídeos não dão μ)

**Honestidade:** nenhum vídeo mede coeficiente de atrito — o V30 não dá
número de atrito (`ROADMAP_NEXT_PHASE.md`, item 2). Os valores abaixo são
**escolhas de desenho** (a calibrar pelo protocolo de §4.3), não medições.
O que os vídeos dão é a **ordem** e o **comportamento**:

| Local (zona) | μ seco | μ lubrificado | Por quê (vídeo) |
|---|---|---|---|
| Vagina (canal) | 0,50 | 0,22 | V5 §2.5.11: a peça grossa mantém a fenda aberta (encaixe); o avanço estacionário NÃO fica mais lento com o tamanho — o atrito é sentido como encaixe/pressão, não como freio permanente |
| Boca/garganta | 0,35 | 0,20 | V24: saliva contínua (a boca está sempre molhada); V30 ato 3: a peça desliza a 1,33 Hz sem travar |
| Seios (titjob) | 0,60 | 0,35 | V30 ato 5: as mãos bombeiam em curso curto com a peça fixa — o atrito é o que segura a peça entre os seios; V11: o titjob continua durante o fluido (o fluido lubrifica mas não solta) |
| Mãos ↔ pele (grip) | 0,70 | 0,50 | As mãos seguram (não deslizam) — o grip é atrito alto por desenho (padrão `grip_physics.gd:31-33`, `friction_factor`) |
| Nádegas ↔ peça (deslize) | 0,45 | 0,25 | V25: a peça desliza sobre a pele até a abertura (a regra de não-clipping) — o deslize tem que ter resistência, senão a peça atravessa sem sentir a pele |

- **O driver é a magnitude (comprimento + grossura, dois eixos)** — não o
  tempo (`MEMORY.md`, spec §1.4.1/§2.5.11): uma peça mais grossa desloca
  mais tecido (N maior no anel de entrada — a fenda abre mais, V25) e uma
  peça mais comprida tem mais segmentos em contato (Σ maior). Os dois eixos
  entram no modelo por vias diferentes (N vs Σc_i) — é por isso que o
  modelo é por segmento.
- **A "resistência" NÃO é avanço mais lento permanente** (V5 §2.5.11): o
  estacionário é independente do tamanho. O que existe é o **transitório
  de degrau de tamanho**: ~1,8× mais lento por ~8–10 s após um aumento de
  magnitude (T3: avanço 18 → 10 quadros). No modelo, isto é o **transitório
  de adaptação**: quando a magnitude dá um degrau, μ_eff sobe ×1,8 e a
  abertura (VaginaOpen) ainda está se adaptando — e os dois relaxam para o
  estacionário em ~8–10 s. Não implementar avanço permanentemente mais
  lento para peça maior (contradiz o vídeo).

### 4.3 Calibração (protocolo — `CLIPPING_AUDIT.md §6.2`, estendido)

No estado engajado, por pose/local, registrar o triplo (pressão do dent N,
`tip_velocity` v, avanço do arraste manual) em **3 regimes** (parado,
deslizamento lento, deslizamento rápido) × **2 estados** (seco,
lubrificado). Derivar μ̂ por local/estado a partir da resistência observada
(avanço por unidade de gesto). Critério: μ̂ ordena os locais como a tabela
de §4.2 (seios > vagina > boca, seco > lubrificado em cada local) e a
satisfação responde a ele (a taxa sobe com μ·N·|v| e cai a zero com a peça
fora). **Não copiar μ entre locais nem entre personagens** (a regra das
âncoras/portais).

### 4.4 O que muda no código (quando for implementar)

- `stimulate(kind, depth, dt)` ganha os termos de atrito: a taxa passa a
  ser `base(depth) + Σ_i k·μ_i·N_i·c_i·|v_i|` — o termo atual de profundidade
  fica como base (não some — a profundidade continua sendo parte do
  estímulo), e o atrito vira o termo dominante quando a peça está engajada
  e deslizando.
- `contact_query.gd` ganha o perfil N(s) ao longo do canal (o portal
  medido no canal, §2.4 item 7 — o tubo da cavidade passa a seguir o
  `inward` do canal, não o eixo da peça, `CLIPPING_AUDIT.md §2.3`).
- O arraste manual (`drag_penis`/`manual_insert`) ganha a resistência
  `μ·N` — o gesto avança menos com mais atrito (o "sentir").
- **Não inventar sistema novo** (`ARCHITECTURE.md`): usar o `stimulate`,
  o dent e o `contact_query` que já existem; se o código divergir do
  documento, o código manda e o documento é corrigido no mesmo commit.

---

## 5. Lubrificação

### 5.1 O paradoxo aparente (e a resolução)

A lubrificação **reduz o atrito** (a peça desliza mais fácil) mas **aumenta
a satisfação** (Lucas, 2026-12-10 00:33). Se satisfação = atrito, como
menos atrito dá mais prazer? A resolução está nos vídeos: **a lubrificação
não é só "menos atrito" — é um estado do canal que muda o que o atrito
significa.**

- **V5 §2.5.11 (adendo):** o fluido (lubrificação visível) aparece em
  t≈18,7 s e **NÃO marca a mudança de ritmo** — os ciclos rápidos já
  existem antes dele, e a aceleração de T3 acontece com o fluido já
  presente. **Lubrificação visível e ritmo são canais separados.** O fluido
  não acelera o ciclo — ele muda o estado do contato.
- **V16 §2.16.2:** o branco dentro do canal é **persistente (estado)**,
  não evento — está lá desde o quadro 0, ao redor da haste, sem onset.
- **V30 §2.30.8:** o fluido **persiste através de um corte** (o evento 1
  oral → o ato 4 traseiro: a peça continua molhada) — fluido como estado,
  não como evento de um quadro só.
- **V6-C1 (§1.4.1):** há **limpeza completa** ~288–290 s (os filetes
  diminuem) e o loop seguinte é limpo — o estado de lubrificação tem
  **fim** (não é permanente).

### 5.2 O modelo — lubrificação → atrito → satisfação

```
L ∈ [0, 1] — o estado de lubrificação do canal (0 seco, 1 totalmente molhado)

Fontes de L (por zona):
  oral:     saliva (contínua — V24: fio de saliva no canto da boca na maioria
            dos quadros; SALIVA_AMOUNT 22 já existe) + fluido de clímax
  vaginal:  umidade por excitação (sobe com a satisfação acumulada) + fluido
            de clímax (o "gozar dentro" — §5.4)
  seios:     fluido de clímax (V30 ato 5: filetes sobre o peito) + suor/oleosidade

Efeito 1 — no atrito (física):
  μ_eff(L) = μ_seco · (1 − 0,55·L)
  (a L=1, o atrito cai ~55% — a peça desliza mais fácil; o número 0,55 é
  desenho, a calibrar por §4.3)

Efeito 2 — na satisfação (prazer):
  S_rate(L) = S_rate_atrito · (1 + 0,6·L) · (1 + 0,4·L_wet)
  onde L_wet é a umidade da parede do canal (o "molhado" que se vê — o
  brilho do V16/V30). A L=1, a taxa de satisfação sobe ~60% mesmo com o
  atrito menor — porque o contato molhado transmite mais (a parede
  adere/desliza de forma contínua, sem o "seco" que trava), e porque a
  lubrificação é ela mesma um sinal de excitação (o corpo responde ao
  próprio estado).

Efeito 3 — na adaptação (o transitório de §4.2):
  O degrau de tamanho facilita mais rápido com L alto: o tempo de
  adaptação (8–10 s) cai para ~4–5 s quando L > 0,7 — é o "a vagina se
  adaptar e lubrificar" do dono (§2.5.11 adendo). A lubrificação é o que
  faz o transitório terminar.

Dinâmica de L:
  dL/dt = +fontes (saliva contínua; umidade ∝ satisfação; fluido no clímax)
          − decaimento lento (evaporação/limpeza — V6-C1: limpeza completa
          em ~2 s de fade; fora do clímax, L decai em ~30–60 s sem fonte)
  L NÃO zera no corte de pose (V30: a peça continua molhada no ato seguinte)
  — L é estado do corpo, não da pose. L zera na limpeza (V6-C1) ou no
  reinício (V6-C2 loop limpo).
```

- **Saliva ≠ fluido de clímax** (spec §3.2, V24-C5): a saliva é contínua e
  pré-clímax (lubrificação oral de base); o fluido de clímax é o evento que
  eleva L de golpe e persiste como estado. Não confundir os dois no modelo
  (a saliva alimenta L_oral continuamente; o fluido alimenta L de qualquer
  zona no clímax e persiste).
- **O fluido como estado tem onde viver:** dentro do canal (§2.3 item 5)
  e sobre a pele (o `fluid_renderer.gd` já tem `inside_vaginal_leak_rate` /
  `drip_rate` — M19). A lubrificação L é o **número** que liga o fluido
  visível ao atrito/satisfação.

### 5.3 O que medir para calibrar L (não inventar)

- A ordem de grandeza de L por zona vem dos vídeos: oral sempre molhada
  (saliva contínua — L_oral base ~0,5); vaginal seca no início (V5 T1 seco
  nos primeiros ~15,7 s — L_vaginal base ~0,1) e molhada depois do fluido
  (t≈18,7 s — L sobe para ~0,8); seios secos até o fluido (V30 ato 5 —
  L_seios 0 até t≈89,75 s).
- O protocolo de §4.3 (3 regimes × 2 estados) é o que mede μ(L) — os dois
  estados são L≈0 e L≈1; os valores intermediários interpolam.

### 5.4 Gozar dentro → o fluido vaza (parte do caminho dentro)

"Gozar dentro" tem que ser possível nas duas zonas (oral e vaginal —
`MEMORY.md`). Depois de gozar dentro, o fluido **vaza/escorre para fora
por gravidade** (V6-D2: escorrimento sobre as coxas internas com a peça
fora; V4: filete entre as nádegas até o lençol; V8/V15: gotejamento por
gravidade, poça/estrias) — **parte do caminho dentro (fluido como estado
do loop)**. No modelo: o clímax engajado deposita fluido **dentro do canal**
(L → 1 dentro do canal + volume interno); quando a peça sai (ou no
decorrer do ciclo), o volume interno vaza pela abertura por gravidade
(`inside_vaginal_leak_rate` / `drip_rate` por pose — M19) e escorre sobre
a pele. O canal (§2) é o que torna isto possível: sem canal não há "dentro"
onde depositar — hoje o fluido só existe fora do corpo (`spray`).

---

## 6. Use o que o Claude desenvolveu (sandbox — padrões provados, a portar manualmente)

**Regra da casa:** o sandbox (Claude Code) só faz física genérica, nunca
código ROSE; os padrões provados são portados **manualmente por Muse**, só
após a fase acordada e só se medirem melhor; **nunca pôr o nome do produto
(ROSE/BUBUROSTO/greenspyder/Blender) num prompt ou arquivo de tarefa do
Claude**; **não reenviar o que o Claude recusou** (o pipeline paralelo —
recusado 2026-12-04 — e a tarefa de produto Hibana).

| Padrão do sandbox | Estado (auditoria Muse) | Onde ajuda na anatomia |
|---|---|---|
| **Híbrido** (Active Body — o corpo físico; o render/delta é o alvo, a física decide a reação ao toque e volta ao alvo) | `AUDIT_HYBRID.md`: **VERIFIED WITH CAVEATS** (estabilidade por ciclo verificada; os 60 s são alegação manual, não reproduzida) | **É o mecanismo do corpo reagindo à peça e ao toque.** O canal não é um colisor rígido — a parede do canal reage à peça (abre, deforma, volta) pelo híbrido: o delta/render é o alvo, a física resolve a penetração local e retorna ao alvo. Também é o mecanismo do §1.3 (a pele deformada vs a âncora) e do titjob (a peça entre os seios com as mãos — o corpo reage, não é poseada). Sem o híbrido, o canal seria uma malha estática que a peça atravessa |
| **Grip** (a pegada da mão — `direct/grip_physics.gd:31-33`, `friction_factor`) | Padrão provado, usado como precedente de atrito (`CLIPPING_AUDIT.md §6.2`) | **As mãos que seguram/espalham.** V25: as mãos do parceiro espalham as nádegas e ajudam a abrir a abertura antes do contato — o grip é o mecanismo (a mão agarra a nádega, o atrito segura, o espalhamento abre). V30 ato 5: as duas mãos dela seguram a peça (dedos enrolados na haste) — o grip com atrito alto (§4.2). V21: a pegada oral (uma mão, punho frouxo) — o grip com atrito baixo. O grip é também o que impede a mão de atravessar a peça |
| **Tecido (XPBD — pano/roupa)** (`cloth/xpbd.gd`) | Integrado (a ponta publicada é `rose/final-cloth-contact-integration-1.4.10`, `dc66ecb`); o amortecimento tangencial por `material.friction` é precedente de atrito (§6.2) | **A roupa ao redor da anatomia.** V14 (a física de roupas — o tecido justo segue o corpo com lag zero, o decote estica); V20 (ela puxa o jeans para baixo com as duas mãos — a roupa desce mas não some); V30 atos 3–5 (a blusa abre no peito mas as mangas continuam — a parte de cima abre na frente, não some). O canal e a abertura têm que funcionar **com a roupa** (a calcinha afastada, não removida — V30 atos 2/4) — o tecido é o que move a roupa para fora do caminho sem a apagar |
| **Cloth-undress** (a roupa saindo) | `AUDIT_CLOTH_UNDRESS.md`: **VERIFIED WITH CAVEATS** (funcional 33/35; performance NÃO verificada nesta VM — é starvation do scheduler, não custo do solver) | **O despir como pré-requisito da anatomia.** V20 (o jeans descendo), V12 (o auto-despir — a primeira recompensa de gameplay), V30 (a calcinha afastada). A abertura só é acessível quando a roupa sai do caminho — o undress é o mecanismo que expõe a anatomia sem a remover |
| **Imgcompare / bone-pose validator** | Ferramentas de auditoria do sandbox | **A validação visual** (§8): comparar render vs referência quadro a quadro; validar a pose (o validador de ossos) antes de aceitar o canal/a garganta |

**O que NÃO usar / NÃO reenviar:** o pipeline paralelo (recusado); qualquer
tarefa com nome de produto no sandbox; colisão pesada de corpo inteiro (a
decisão é abertura que se adapta + deslizamento tangencial, não colisor
geral — `ROADMAP_NEXT_PHASE.md`); o `far_factor`/lineart (fechado — §10).

---

## 7. Quais vídeos (V1–V30) sustentam cada decisão

| Decisão | Vídeos | O que cada um dá |
|---|---|---|
| Canal vaginal existe e é um volume (não textura) | **V16** §2.16.2, **V18** §2.18.2, **V30** atos 2/4 | V16: o canal em corte frontal, peça dentro, filetes brancos persistentes; V18: o canal em perfil com pregas, haste na horizontal; V30: a peça engajada, fenda fina |
| Abertura acompanha o Ø local (glande > haste) | **V25** §2.25.2, **V23** (mesma fonte) | V25: fenda 30–35 px → oval 45–47 px (1,5×) antes do contato → 60+ px (2×) na glande → 40 px na haste |
| Bandas abrem para os lados, nunca cratera | **V29** §2.29.1, **V25** §2.25.3, **V30** ato 4 | V29: afastamento lateral simétrico, ~0,2 Hz, sem afundamento; V25: as mãos espalham as nádegas e ajudam a abrir; V30: rolamento, não alternância |
| Garganta existe; limite de introdução; engasgo | **V30** ato 3, **V24**, **V26**, **V28** | V30 ato 3: o oral da Hibana (1,33 Hz, cabeça para, fio por gravidade); V24: a boca no tamanho da peça + saliva; V26: cabeça para ~4 s antes do fluido, sem pulso; V28: fluido em três ondas (a gramática de ondas NÃO é do V30) |
| Sucção = bochecha afunda na retirada | **V24** §2.24.2 | A bochecha afunda no recuo (quadros ~45/~122) e fica cheia no fundo (~15/~30/~184); canal de fase do ciclo, não do fluido |
| Satisfação = atrito (magnitude em 2 eixos) | **V5** §2.5.11, **V15** (P-1), **V30** atos 2/4 | V5: a escada é comprimento + grossura; o estacionário é independente do tamanho; o transitório é ~1,8× por ~8–10 s; V15: confirma P-1 (0,46–0,51) |
| Lubrificação aumenta a satisfação (fluido = estado) | **V5** §2.5.11 adendo, **V16**, **V30** §2.30.8, **V6**-C1/D2, **V4**, **V8** | V5: o fluido aparece t≈18,7 s e NÃO marca o ritmo; V16: o branco é estado persistente; V30: o fluido persiste através do corte; V6-C1: limpeza completa; V6-D2/V4/V8: o vazamento por gravidade depois de gozar dentro |
| Gramática do fluido (oral pode ser aéreo; traseira nunca) | **V3, V7, V9, V19, V26, V28** (oral) vs **V4, V5, V6-B/C/D, V8, V13, V15** (traseira) | §1.4.1: oral aéreo em 3 de 8; traseira nunca jato aéreo, sempre depositado |
| Sem pulso da haste, sem contração das bolas | **V26, V27, V28** | V26: haste 74–76 px constante; V27: bolas balançam travadas ao ciclo 0,6 Hz, sem contração própria; V28: peça nem visível — achado negativo medido |
| Pegada (mãos) | **V21** (oral, uma mão frouxa), **V30** ato 5 (titjob, duas mãos), **V7** (uma mão na peça), **V19** (mão do parceiro na cabeça) | V21: a referência de pegada oral; V30 ato 5: a pegada de duas mãos mais clara do conjunto; V19: segunda referência de 'mão na cabeça' após V9 |
| Ritmos por ato (não por zona) | **V30** (0,62 / 1,33 / 1,20 Hz), **V27** (0,6 Hz), **V24** (0,48 Hz), **V23** (1,6 Hz), **V17** (~3,0 Hz) | O ritmo é por ato: traseiro 0,62 Hz (ato 2) → oral 1,33 Hz (ato 3) → traseiro 1,20 Hz (ato 4) |
| Personagem-referência / proporções | **V5** §2.5.10, **V15** | P-1 (nádega 0,50 do quadril), P-3/P-4 (seios), P-5–P-10 (rosto/ombros/cabelo/óculos) — os alvos do reshape; o canal tem que caber nesse corpo, não num corpo genérico |
| Roupa (o tecido ao redor da anatomia) | **V14** (física de roupas), **V20** (jeans descendo), **V30** atos 3–5 (blusa aberta, mangas ficam), **V12** (auto-despir) | V14: tecido justo segue o corpo com lag zero, decote estica, pingente é o único solto; V20: a roupa desce mas não some |
| Pose de quatro (futura — não é `prone`) | **V18** §2.18.6, **V22** (vaginal supina, futura), **V21** (oral de bruços, futura) | V18: a ROSE não tem pose de quatro — referência de pose futura; V22/V21: poses futuras (vaginal supina, oral de bruços com pernas levantadas) |
| Transição sutil (não é anatomia, mas é o contexto do canal) | **V16** §2.16.3 | O recline ~0,75 s sem corte nem fade, com o engajamento continuando — o canal tem que continuar engajado durante transições simples |
| Cenário/quarto (o canal não vive no vazio) | **V15** (quarto vivido), **V30** ato 1 (quarto/sala com janelas) | O quarto é o contexto; a anatomia é vista nele, não num palco vazio |
| Não usados para nenhuma decisão (sem anatomia) | V1 (clímax elidido), V2 (cadeira, sem fluido), V10 (oral, depósito sem jato — citado na gramática), V11 (titjob, fluido sem jato — citado), V13 (traseira, filetes na haste retirada) | Citados onde sustentam a gramática (§1.4.1); V1/V2 não dão anatomia e não foram usados para inventar nenhuma |

**Regra de honestidade:** onde os vídeos **não mostram** algo (μ de atrito;
o engasgo — nenhum vídeo mostra a peça indo fundo o bastante para
engasgar; o interior da garganta — nenhum vídeo mostra a faringe por
dentro; o ânus em uso — nenhum vídeo V1–V30 é sexo anal), o plano diz
**"desenho anatômico, não medição"** e dá o número como alvo a validar no
modelo e no S25 — não como fato do vídeo. **Quando a referência falta,
perguntar ao Lucas em vez de inventar comportamento** (síntese de
alinhamento).

---

## 8. Sequenciamento (o que dispara quando)

| Etapa | O que | Quando | Depende de |
|---|---|---|---|
| **Planejamento** (este documento) | Os canais, a colocação, a satisfação = atrito, a lubrificação — com V1–V30 | **Agora** (só leitura/documentação — sem git/Blender/Godot, por causa do bloqueio) | — |
| **Medição posada** (§1.3, §3.5, §2.2) | Âncora vs pele por pose; patch vs pele por pose; Ø glande/haste na malha; boca→nuca ao longo da curva | Após o desbloqueio (headless Godot/Blender liberados); **antes** de modelar | Desbloqueio do Lucas |
| **Checagem + correção da colocação** (§1) | Patches novos (`base`, `ass`); âncora anal; T da `amazon` no pico do thrust | Após os principais + após a medição | Os principais (as poses têm que estar estáveis — o T é medido no quadro base) |
| **Criação dos canais** (§2.4, §3.5) | Canal vaginal + garganta no Blender, importar corretamente | Após os principais + após a medição; Blender-first | A colocação certa (§1); o reshape (as proporções P-1–P-10 — o canal tem que caber no corpo remodelado, não no atual) |
| **Abertura que se adapta + reação da boca** (§2.3 item 2, §3.4) | Morphs `VaginaOpen` (+ por lado), `Cheek_Suck`, `Throat_Gag`; teste de alinhamento; sucção por fase | Junto com os canais | Os canais existirem; o fix da boca (`3931ebf` validado vs V30) |
| **Satisfação = atrito + lubrificação** (§4, §5) | `stimulate()` com atrito por segmento; μ por local/estado; L com fontes/decaimento; resistência do arraste | Após os canais existirem; junto com o atrito (item 2 do `ROADMAP_NEXT_PHASE.md`) | Os canais (o atrito só faz sentido com a peça dentro de um canal, não no vazio); o contato/engajamento certo |
| **Raio-X** (§2.5) | A janela de corte sobre o canal | Futuro (fase de features), após os canais + o toon | Os canais; a decisão de apresentação da janela |
| **Validação persistente** | Validar cada entrega contra V1–V30, disparar melhoria se achar discrepância | Sempre, depois de cada entrega (o agente persistente) | — |

**Critérios de aceite (não afrouxar):**
- 0 mm de penetração malha-vs-malha fora do portal, em todas as poses
  vaginais e no `blow` (o instrumento é a sonda do `CLIPPING_AUDIT.md §1`,
  não o G3 analítico — que é cego para o defeito, §2.8).
- A abertura acompanha o Ø local da peça (V25-C2/C3: 1,5× antes do contato,
  2× na glande, conformada à haste).
- As bandas abrem para os lados, nunca cratera (V29-C2).
- O tip nunca passa de 120 mm nos lábios; o engasgo dispara a ~75 mm e
  retrai para ~55 mm; a peça nunca chega à nuca (194 mm).
- A satisfação responde ao atrito por segmento (peça fora = zero por
  atrito) e à lubrificação (L=1 → +60% na taxa, −55% em μ).
- Custo O(1) por tick, só na região ativa (nada de colisão de corpo inteiro,
  nada de malha-vs-malha em runtime — `CLIPPING_AUDIT.md §6.1`).
- Validação visual no S25 por pose (o juiz final é o Lucas no aparelho).

---

## 9. O que NÃO foi medido (bloqueado — não inventar número)

- **Âncora vs pele posada** por pose (§1.3): exige a pose aplicada (headless
  Godot) — o repouso (M2: 2,9 mm) não prova a pose.
- **Patch vs pele posada** fora da `ride` (a `amazon` só tem T no quadro
  base; o pico do thrust não foi medido).
- **Ø da glande vs Ø da haste na malha `penis.001`** por secções
  perpendiculares (a PCA desta sessão mistura base/bolas; a razão 22 vs
  24 mm é analítica, não da malha).
- **O aglomerado anal do rosa** (a separação vagina/ânus no patch — M9 dá
  a caixa, não os dois centros).
- **μ por local/estado** (não existe no código e nenhum vídeo mede — §4.3
  é o protocolo, não o resultado).
- **A distância boca→nuca ao longo da curva da garganta** (M5 dá a linha
  reta, 194 mm; a curva é mais longa — medir no `.blend`).
- **Visual no S25:** nada aqui é aprovação no aparelho.

---

## 10. O que aprendi (para o próximo agente — Lucas, 2026-12-10 00:35, DECIDIDO)

*Depois de cada entrega, o agente escreve o que aprendeu — o contexto, o
que foi medido, o que funcionou, o que não funcionou, as armadilhas, as
decisões. Não perder o contexto entre entregas. Esta seção é o registro
desta sessão; o próximo agente lê isto antes de começar.*

### Contexto em que trabalhei
- Sessão de planejamento puro, sob o bloqueio de segurança da noite
  (git/Blender/Godot proibidos pelo aviso do sistema). Trabalhei só por
  leitura de arquivos + parsing do GLB com Python (chunk JSON + posições
  de vértice do chunk BIN). **O parsing do GLB funciona e é suficiente
  para verificar âncoras, cavidades e raios** — não é preciso rodar o jogo
  para saber se a âncora está na pele.
- Li antes: `MEMORY.md` inteiro, `LESSONS_LEARNED.md` (as 11 lições da
  noite), `ROADMAP_NEXT_PHASE.md` (a diretriz maior + itens 1–4), a spec
  §1.4.1, §2.5.10/§2.5.11, §2.16, §2.18, §2.24, §2.25, §2.29, §2.30,
  `CLIPPING_AUDIT.md`, `PELVIS_PLANE001_FINDINGS.md`,
  `PELVIS_SKINNED_PATCH_REPORT.md`, `MENU_V2_STATE_AUDIT.md`,
  `newass/NEW_ASS_REPORT.md`, e o código (`adult_interaction.gd`,
  `contact_query.gd`, `pelvis_plane_loader.gd`, as 7 poses).

### O que medi (e que não estava medido)
- A âncora vaginal está **a 2,9 mm da pele em repouso** e **dentro do rosa
  do patch** — ninguém tinha verificado isto por parsing; o código só dizia
  que ela era "o meio do par bilateral mais baixo". A âncora oral está a
  **0,3 mm do centróide dos lábios** — exata.
- A boca tem **72 mm de profundidade** e **não há garganta** — e o
  `ORAL_FEED_MAX` (95 mm) já excede a boca em 23 mm. Isto não estava
  escrito em nenhum relatório: o `CLIPPING_AUDIT.md` mediu a penetração
  (30,7 mm oral) mas não a profundidade da cavidade.
- O `hibana.glb` tem **zero blend shapes** — por isso a `VaginaOpen` não
  escreve nada e a boca só abre por osso. Isto explica por que o dent
  "existe mas não se vê" na Hibana.
- Os raios analíticos da peça têm **tip < haste (22 vs 24 mm)** — o
  inverso da lei de V25 (glande 1,5× haste). Não sei se a malha confirma
  isto; ficou como medição pendente (§2.2) em vez de afirmação.

### O que funcionou
- **Parsing do GLB com Python** (ler o JSON + decodificar POSITION do BIN)
  para medir âncoras, cavidades e raios — rápido, exato, sem tocar no
  bloqueio. A convenção certa para a âncora foi a **sem flip de Z** (2,9 mm
  vs 36,4 mm com flip) — a base do osso já carrega a rotação; testar as
  duas convenções e ficar com a que cai na pele é o método.
- **O patch transformado por T_ride** caiu dentro da caixa do rosa com a
  âncora dentro (colunas da Basis + flip de Z do import glTF) — a
  combinação certa foi achada testando as 4 (colunas/linhas × flip/não).
- **Ler o `LESSONS_LEARNED.md` antes** evitou três erros: não derivei nada
  do rig errado (só usei o GLB do jogo + os `.gd` que já citam o rig
  certo); não propus o patch skinned sem o referencial (o rest ≠ rest é a
  causa conhecida); não propus `far_factor`/lineart (fechado).

### O que não funcionou / armadilhas
- **O nome da malha no GLB não é o nome do objeto no Blender** (`Plane.001`
  no GLB é a malha de `body.006`, um pedaço do pescoço — não o patch da
  pelve). Quem procurar "Plane.001" no `hibana.glb` achando que é o patch
  vai medir o lugar errado. O patch da pelve vive no GLB separado
  (`hibana_pelvis_plane.glb`, malha `Plane.008`).
- **A primeira conta do patch à mão deu 184 mm de erro** — a Basis do T
  tem escala/shear (o `DEF-spine` tem escala não-uniforme no quadro base),
  então conta de cabeça não vale; o Python com as 4 convenções vale.
- **Os materiais `vagina.001`/`asshole.001` do `.blend` não estão no GLB**
  — o `body.011` do jogo é só `skin.001`. Quem contar faces de genital no
  GLB vai achar zero e concluir errado que "não há desenho" — o desenho
  está no patch, não na pele. (Isto já estava no MEMORY como "0 faces era
  só o canal interno" — confirmei pelo parsing.)
- **A `ass` do `poses/` (antiga) não é a `ass` nova** — a nova está em
  `newass/hibana_ass_new.gd`, não commitada. Quem ler só `poses/` vai
  planejar sobre a pose errada (a antiga tem o vão de 0,745 m, D-ASS-2).
- **O `MEMORY.md` mudou durante a sessão** (três entradas novas: o
  "não perca contexto", a `ass` nova, e o fix da câmera principal
  `a455221`). Ler o MEMORY no início não basta — o próximo agente deve
  reler o diff/ o arquivo antes de fechar o plano.
- **O fix da câmera (`a455221`, 2026-12-10 00:42) pousou durante esta
  sessão** — o palco agora enquadra o corpo inteiro (`ride` 0,73, `amazon`
  0,75, `boner` 0,65 de altura do quadro). Isto torna a falta de patch em
  `base`/`ass`/`blow`/`boner` (§1.1) **mais visível**: a pelve aparece no
  quadro e não há desenho nela. A criação dos patches (§1.4) ganha
  prioridade por causa do enquadramento novo — não é só completude, é o
  que a câmera mostra agora.

### Decisões que tomei (e por quê)
- **Não propus colisão de corpo inteiro nem malha-vs-malha em runtime**
  (a regra de performance do `CLIPPING_AUDIT.md §6.1` é inegociável) — o
  canal é geometria + morphs + atrito analítico por segmento, não colisor.
- **Modelei a lubrificação como estado com dois efeitos** (μ cai 55%,
  satisfação sobe 60%) em vez de "menos atrito = menos prazer" — porque o
  Lucas decidiu que a lubrificação aumenta a satisfação, e os vídeos
  mostram o fluido como estado separado do ritmo (V5: o fluido não marca o
  ritmo; V30: persiste através do corte).
- **O engasgo em ~75 mm com retração para ~55 mm e hard stop em 120 mm**
  são números de desenho a partir da boca medida (72 mm) e da nuca
  (194 mm) — não de vídeo (nenhum vídeo mostra engasgo). Marquei-os como
  desenho, não como medição.
- **O ânus ganhou âncora + portal como dado, sem gameplay** — nenhum vídeo
  V1–V30 é sexo anal; inventar gameplay anal seria inventar comportamento.
- **Deixei o raio-X como apresentação do canal, não como geometria nova**
  — sem o canal não há o que mostrar na janela; o canal é o pré-requisito.

### Para o próximo agente (o que fazer primeiro quando o bloqueio cair)
1. Reler este plano + o `MEMORY.md` (que muda durante as sessões) + o
   `LESSONS_LEARNED.md`.
2. Rodar o protocolo de §1.3 (âncora vs pele posada por pose) e medir o Ø
   glande/haste na malha `penis.001` por secções — são as duas medições que
   destravam o modelo do canal (§2.2).
3. Não re-medir o que já está aqui (M1–M20) — usar os números e citar a
   fonte. Se um número divergir, medir de novo e corrigir este plano no
   mesmo commit (o código manda; o documento acompanha).
4. O validador persistente (o agente que fica rodando) deve usar §7 como
   índice: cada entrega é comparada com os vídeos da sua linha, não só
   com o V30.
