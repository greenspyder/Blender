# Conflito rig.001 vs rig.002 — investigação V-VAL-9 (Menu V2, `ride`)

**Data:** 2026-12-10 ~00:50 (-03). **Investigador:** agente de investigação V-VAL-9.
**Branch:** `rose/menu-v2`. **Natureza:** investigação e recomendação — **nada foi
corrigido, commitado ou empurrado**. Nenhum git, Blender ou Godot foi executado
(bloqueio de segurança da noite); o trabalho foi só por leitura de arquivos e
análise dos dumps JSON existentes (FK em Python puro sobre os deltas, sem
executar código do repositório).

**Último HEAD remoto conhecido:** `a455221` (fix da câmera principal,
`CAMERA_MAIN_FIX_REPORT.md`, por `MEMORY.md` atualizado durante esta sessão —
antes `79aa67c`). **Não verificado por `ls-remote` nesta sessão (bloqueado).**
Worktree local `f483e6f`, atrás do remoto e sujo — só referência, nunca base
de medição.

---

## 1. A pergunta

O rig-fix (`43ed801`) re-derivou a `ride` do `rig.001`/`kat.002` (o esqueleto que
casa com o GLB do jogo, 927 joints) porque o alvo antigo vinha do `rig.002`/
`kat.001` (924 bones) e errava o joelho em ~43°. A nova `ass` mediu que a
`ride` `rig.001`/`kat.002` é uma pose **reclinada/deitada** e usou a `rig.002`
(PC-confirmada pelo Lucas) como base — divergindo da lição do "rig errado".

**Pergunta:** a `ride` resultante do `43ed801` é a reclinada/deitada (não a
cavalgada que o Lucas confirmou no PC)? Ou as duas ações têm a mesma pose
visual e só os ângulos dos joelhos diferem (porque os rigs têm rests
diferentes)?

**Resposta curta: são poses visualmente diferentes — não é a mesma pose com
ângulos diferentes.** A `ride` do `43ed801` é a reclinada/deitada (pelve a
0,082 m, mãos 0,17 m abaixo do chão, corpo estendido 1,47 m). A base visual
correta da `ride` é a `rig.002`/`kat.001` (`be832c2`, PC-confirmada). A
recomendação é **reverter o `BASE_POSE` do `43ed801`** (só ele — ver §6) e
re-avaliar o diagnóstico do joelho com o alvo certo. O §7 lista o que ainda
falta medir para a decisão final do Lucas.

---

## 2. Evidências do lado A — o rig-fix (`43ed801`)

Fonte: `RIGFIX_RIDE_REPORT.md` + `delta-tools/rig001/out/hibana_ride_new.gd`
(o conteúdo do commit, verificado por comparação de arquivos, §4.3).

**O que o commit fez:** só `DynamicInteraction/game/poses/hibana_ride.gd`
— `BASE_POSE` inteiramente regenerado (177 ossos) a partir de
`delta-tools/rig001/delta/ride_delta.json` (frame 231, `rig.001`/`kat.002`)
+ 1 linha de comentário no cabeçalho. `MALE_BASE_POSE` e `CHANNELS`
**intactos** (diff 0 linhas nos dois blocos; diff total 358 linhas, todo no
`BASE_POSE` + cabeçalho). Ou seja: o commit trocou a base e **deixou os
canais de movimento antigos** (ajustados aos dumps de ciclo do rig errado,
relativos à base antiga) — inconsistente em princípio, reconhecido no
próprio relatório (§6: "os canais devem ser re-derivados").

**O defeito que motivou o fix (diagnóstico 2026-12-09 23:22, confirmado):**
o dump antigo `ride_f231.json` veio do `rig.002` (ação `kat.001`, 924 bones),
enquanto o GLB do jogo é o `rig.001` (ação `kat.002`, 927 joints). Joelho no
frame 231 — **rig.002: L 145,5° / R 154,5°; rig.001: L 86,6° / R 85,4°**
(medidos no Blender; o `BASE_POSE` antigo carregava `DEF-shin.L` 143,3° /
`DEF-shin.R` 147,3°). O erro espúrio de ~43° no `shin_r` era real **como
diferença entre os dois dumps** — ver §5 sobre o que ele significa.

**O que o rig-fix mediu da pose nova (Blender, espaço da armature):**

| medida | antiga (rig.002) | nova (rig.001) |
|---|---|---|
| tronco (pelve→peito), da vertical | 66,9° | 70,1° ("essencialmente igual") |
| direção das coxas | −X | +X (dot ≈ −0,99 — **invertida**) |
| pelve, altura (z) | 0,459 m | **0,08 m** |
| joelhos (nova) | — | quadris z 0,15 m, joelhos z 0,24 m, tornozelos z 0,04 m — "ajoelhada, canelas no chão/cama" |

**O veredito visual do rig-fix (§5.4):** "reads as the ride (Cavalgada), she
stays on him" — mas o próprio relatório registra "torso near-horizontal in
profile in BOTH" e "she sits lower, shins on the floor". O veredito visual é
o elo mais fraco do relatório: ele se apoia sobretudo no tronco inclinado,
que **é igual nos dois rigs** e portanto não discrimina nada (ver §5).

**Verificação física do rig-fix (§5.2, modo seat):** `shin_r` por papel
88,29° (antigo) → **45,11°** (novo), contra esperado ~45° — o fix "provou"
o alvo. Mas o esperado ~45° foi calculado **a partir do alvo rig.001**; com
o alvo rig.002 o esperado muda (ver §6.3).

---

## 3. Evidências do lado B — a nova `ass` (2026-12-10 00:36)

Fonte: `newass/NEW_ASS_REPORT.md` §2.1 + renders
`pose_render_check/newass_rig001_{side,front,motion}.png` + scripts
`newass/compare_ride_rigs.py`, `newass/fk_report.py`.

**O que a nova `ass` mediu (FK no palco Godot, mesma pipeline do rig-fix):**

| medida | `ride` rig.002 (`be832c2`, PC-confirmada) | `ride` rig.001 (`43ed801`) |
|---|---|---|
| pelve (Godot y) | **0,428 m** | **0,082 m** |
| cabeça | (−0,451; 0,781; 0,036) | (−0,860; 0,439; 0,019) |
| mãos (Godot y) | acima do chão | **−0,17 m (abaixo do chão)** |
| tronco, da vertical | ~52° ("ereto na vista lateral") | ~55° |
| corpo estendido em X | — | **1,36 m** |

**Render:** a `ride` rig.001 renderizada é ela "deitada/esticada sobre ele,
tronco quase horizontal — não lê como cavalgada sentada". O relatório do
rig-fix confirma os números (§5.3: pelve z 0,08 m, tronco ~70°).

**A decisão divergente:** a base dela na nova `ass` é a `ride` rig.002 rodada
180° (FK 0,00 mm); o "rig errado" foi classificado como "problema de
joelho/física híbrida, não da pose visual".

---

## 4. A medição decisiva desta investigação

Repeti a comparação lado a lado por leitura + FK puro-Python sobre os deltas
existentes — **os dois deltas aplicados ao mesmo rest do GLB**
(`delta-tools/glb_body011.npz`), ou seja, no referencial do próprio jogo,
sem passar pelo Blender. Fontes: `newass/game_ride_base.json` (o
`BASE_POSE` do jogo pré-rig-fix — verificado byte-idêntico a
`newass/ride_base_rig002.json`) vs `newass/her_delta_ride_rig001.json`
(verificado byte-idêntico a `delta-tools/rig001/delta/ride_delta.json`, a
fonte do `43ed801` — e o `BASE_POSE` de
`delta-tools/rig001/out/hibana_ride_new.gd` é byte-idêntico a esse delta,
diferença máxima 0,0 em 177 ossos). Script: `/tmp/cmp_ride_rigs.py`
(análise descartável, fora do repositório).

### 4.1 FK no palco Godot — posições globais (x, y, z; y = altura)

| osso | rig.002 (PC-confirmada) | rig.001 (`43ed801`) | diff |
|---|---|---|---|
| `DEF-spine` (pelve) | (+0,008; **+0,428**; +0,011) | (−0,348; **+0,082**; −0,027) | **497,5 mm** |
| `DEF-spine.006` (cabeça) | (−0,451; **+0,780**; +0,036) | (−0,860; **+0,439**; +0,019) | **533,3 mm** |
| `DEF-thigh.L` | (−0,056; +0,354; +0,188) | (−0,399; +0,158; −0,101) | 489,1 mm |
| `DEF-shin.L` | (−0,389; +0,254; +0,460) | (+0,031; +0,256; −0,306) | 873,6 mm |
| `DEF-foot.L` | (−0,050; +0,114; +0,345) | (+0,460; +0,061; −0,178) | 732,1 mm |
| `DEF-foot.R` | (−0,098; +0,117; −0,212) | (+0,501; +0,100; +0,127) | 688,3 mm |
| `DEF-hand.L` | (−0,544; **+0,525**; +0,188) | (−0,767; **−0,174**; −0,366) | 919,3 mm |
| `DEF-hand.R` | (−0,512; **+0,465**; −0,137) | (−0,823; **−0,177**; +0,392) | 888,1 mm |
| `DEF-breast.L` | (−0,310; +0,710; +0,118) | (−0,836; +0,229; −0,079) | 739,5 mm |
| `DEF-upper_arm.L` | (−0,330; +0,680; +0,178) | (−0,787; +0,244; −0,139) | 706,3 mm |
| `DEF-forearm.L` | (−0,404; +0,538; +0,273) | (−0,944; −0,101; −0,197) | 959,5 mm |

Diferenças de **350–970 mm por osso** — não é ruído de rest nem de
convenção de eixos.

### 4.2 Medidas globais da pose

| medida | rig.002 | rig.001 | leitura |
|---|---|---|---|
| pelve y | 0,428 m | 0,082 m | **−346 mm** (ela senta no chão, não sobre ele) |
| cabeça y | 0,780 m | 0,439 m | −341 mm |
| mãos y | +0,47 / +0,53 m | **−0,17 / −0,18 m** | mãos 17 cm **abaixo do chão** (fisicamente impossível no palco) |
| tronco pelve→cabeça, da vertical | 52,5° | 55,2° | **praticamente igual — NÃO discrimina** |
| comprimento pelve→cabeça | 0,579 m | 0,626 m | difere 47 mm — não é transformação rígida |
| extensão do corpo em X | 0,55 m (compacta) | **1,47 m** (esticada) | ela ocupa quase 3× mais comprimento |
| pés | y ≈ 0,11 m (no chão) | y ≈ 0,06–0,10 m | parecidos — não discriminam |

### 4.3 Confirmação independente nos dumps brutos do Blender

- Direção das coxas (eixo Y dos ossos `DEF-thigh`, espaço da armature):
  dot rig.002·rig.001 = **−0,993 (L e R)** — invertidas, reproduzindo o
  `RIGFIX_RIDE_REPORT.md` §5.3.
- Cabeça da pelve (`DEF-spine`, z = altura no Blender): antiga **0,459 m**,
  nova **0,080 m**. Cabeça (`DEF-spine.006`): antiga z 0,780 m, nova z
  0,419 m. Mãos: antigas z +0,533/+0,475 m; novas z **−0,041/−0,049 m**
  (abaixo de zero já no Blender).
- Atenção ao confound: os dois dumps têm `root` diferentes (rig.002: escala
  uniforme 1,020522, sem rotação; rig.001: rotação ~90° em Z + escala
  1,033881) — os objetos armature têm orientações distintas no `.blend`.
  Por isso a comparação em espaço Blender é secundária; a comparação
  decisiva é a do §4.1/§4.2, no rest comum do GLB.

### 4.4 Renders olhados nesta sessão

- `pose_render_check/ride_old_side.png` (rig.002): ela curvada sobre ele,
  cabeça escondida (dobrada para baixo atrás dele — como o rig-fix §5.4
  registra), pernas para baixo com pés no chão.
- `pose_render_check/newass_rig001_side.png` (rig.001): composição parecida
  neste ângulo fixo, mas a cabeça dela aparece (massa de cabelo claro no
  topo) e o corpo lê mais estendido. **Os dois quadros `_side` são pouco
  discriminantes** — as câmaras são relativas ao mundo, não à pose
  (V-VAL-5) — e é por isso que o veredito aqui se apoia nos números FK, não
  no "olhômetro" desses dois quadros. O render lado a lado com câmara
  travada por pose e roupa OFF ainda falta (ver §7).

---

## 5. Veredito: poses diferentes, não a mesma pose com ângulos diferentes

**A hipótese "mesma pose visual, só os joelhos diferem por rests diferentes"
está refutada, por quatro razões independentes:**

1. **As posições globais diferem em até ~970 mm no mesmo referencial**
   (§4.1). Se fosse a mesma pose com rests diferentes, o método delta (que
   expressa a pose em locais relativos ao rest do GLB) reproduziria as
   mesmas posições globais no palco. Não reproduz.
2. **Não é uma transformação rígida.** O comprimento pelve→cabeça muda
   (0,579 m vs 0,626 m) e a pelve cai 346 mm enquanto os pés ficam no mesmo
   lugar — a articulação da coluna e das pernas é outra. Nenhuma rotação de
   armature ou diferença de rest faz isso.
3. **As coxas apontam para lados opostos com o tronco igual** (dot −0,993,
   tronco 52,5° vs 55,2°). Uma diferença de rest rodaria todos os ossos
   juntos; aqui o tronco coincide e as pernas invertem — é outra pose de
   pernas.
4. **As mãos trocam de lugar de forma impossível:** +0,5 m (altura do
   peito/dele, plausível como apoio) vs −0,17 m (embaixo do chão). Nenhuma
   convenção de rest move as mãos 700 mm para baixo do piso.

**O que os dois rigs têm em comum:** o tronco inclinado para a frente
(~52–55° no palco Godot; ~67–70° no Blender) e o ritmo do ciclo (0,6 Hz).
É só isso. A semelhança que fez o rig-fix dizer "reads as the ride" é
exatamente o único parâmetro que não discrimina.

**Correção de linguagem (importante para a decisão):** a nova `ass`
descreve a rig.002 como "sentada ereta", mas 52,5° da vertical **não** é
ereta — é curvada para a frente. Isso é consistente com a referência: o
V30 ato 2 (§2.30.4) diz "ela está **de quatro/debruçada**", vaivém traseiro
0,62 Hz. A `ride` PC-confirmada é uma cavalgada curvada/ajoelhada compacta
e alta (pelve 0,428 m, mãos a ~0,5 m, corpo compacto em 0,55 m) — **não**
uma sentada ereta e **não** a reclinada/deitada da rig.001 (pelve 0,082 m,
mãos sob o chão, corpo estendido 1,47 m).

**Consequência direta:** sim — o `43ed801` entregou uma `ride` que **não**
é a cavalgada que o Lucas confirmou no PC. A `ride` atual no remoto é a
reclinada/deitada.

---

## 6. Recomendação

### 6.1 Decisão recomendada (para o Lucas / coordenador)

**Reverter o `BASE_POSE` do `43ed801` para o `be832c2` (rig.002/`kat.001`)**
como base visual da `ride`. Em termos concretos: restaurar, em
`DynamicInteraction/game/poses/hibana_ride.gd`, o bloco `BASE_POSE` do
`be832c2` (conteúdo de referência local:
`delta-tools/rig001/out/hibana_ride_be832c2.gd` — **confirmar contra o
remoto antes de aplicar**, pois o remoto já está em `a455221`; o revert é
sobre o HEAD atual, não um reset para `be832c2`). Corrigir também a linha
de comentário inserida pelo `43ed801` (linha 327), que afirma a
re-derivação; o cabeçalho do arquivo já diz `kat.001`/`rig.002`, que volta
a ser verdade.

**O que NÃO reverter:**

- **As ferramentas do rig-fix** (`dump_pose_frame.py`, `dump_cycle.py` com
  a regra de seleção por pose — arquivos de trabalho, nem versionados):
  a regra continua correta como identificação de esqueleto. O erro não
  estava na ferramenta; estava em assumir que "rig do GLB" = "ação da
  pose".
- **O `RIGFIX_RIDE_REPORT.md`:** fica como registro; acrescentar-lhe um
  adendo com este veredito (não reescrever a história).
- **A nova `ass`:** ela já foi construída sobre a rig.002 — **não** mudar
  a base dela. O follow-up que o `NEW_ASS_REPORT.md` §6 item 4 registra
  ("re-derivar os canais do ciclo rig.001") fica **cancelado**: os canais
  da `ride` são da rig.002 e devem continuar sendo.

### 6.2 Por que reverter em vez de "manter com correção dos joelhos"

- **Manter o `43ed801` e corrigir só os joelhos não devolve a pose.**
  O problema não é o joelho: é a pelve 346 mm mais baixa, as mãos sob o
  chão e o corpo estendido 1,47 m. Endireitar o tronco (o "splice com a
  `base`" que a nova `ass` menciona) seria construir uma terceira pose, não
  corrigir um ângulo — trabalho maior, sem referência no `.blend`, e que
  descartaria a pose PC-confirmada que já existe.
- **Reverter restaura a consistência base↔canais.** Os canais da `ride`
  foram ajustados a partir dos dumps de ciclo rig.002 relativos à base
  rig.002. O `43ed801` deixou base rig.001 + canais rig.002 (inconsistente
  em princípio, `RIGFIX_RIDE_REPORT.md` §6). O revert fecha essa
  inconsistência sem trabalho adicional.
- **A correção dos joelhos continua possível — com o alvo certo (§6.3).**

### 6.3 O diagnóstico do joelho precisa ser refeito com o alvo certo

O ponto mais delicado: o "erro de ~43°" não era erro de tracking — era
**erro de alvo**. O diagnóstico comparou o jogo (que reproduz a pose
rig.002) com o joelho da pose rig.001, que é outra pose. Evidência de que
o tracking estava bom com o alvo certo: no `RIGFIX_RIDE_REPORT.md` §5.2,
o `shin_r` antigo em modo seat media **88,29°** contra um resíduo mínimo
do alvo antigo de **87,37°** — ou seja, a física já chegava
essencialmente ao ótimo do alvo rig.002. O rig-fix "corrigiu" o número
trocando o alvo, não melhorando o tracking.

**Recomendação:** re-rodar a sonda do `shin` com o alvo rig.002
restaurado (base + seat) e re-avaliar: se o `shin_r` ficar perto do
resíduo mínimo do alvo rig.002, o defeito de tracking some e sobra só o
limite cinemático conhecido (o twist que a dobradiça 1-DOF não representa,
`max_deg` ~53° ≫ critério — `RIGFIX_RIDE_REPORT.md` §6, inalterado por
esta decisão). Se ainda houver erro real, ele deve ser medido contra o
alvo certo, não contra a outra pose.

### 6.4 A lição do "rig errado" precisa de um adendo (não de revogação)

A lição continua válida **como identificação de esqueleto**: o GLB tem 927
joints = `rig.001`; derivar deltas do esqueleto errado corrompe o retarget.
O que esta investigação acrescenta:

> **O esqueleto e a ação são coisas diferentes.** A contagem de ossos
> identifica o rig que casa com o GLB; ela **não** identifica qual ação
> guarda a pose. No `hibana_ride.blend`, `kat.001` (rig.002) e `kat.002`
> (rig.001) guardam **poses diferentes no mesmo frame 231** — possivelmente
> animações diferentes, ou o mesmo take com frames dessincronizados (o
> `RIGFIX_RIDE_REPORT.md` §2 já sinaliza a suspeita para amazon/blow:
> "kat.002 at the kat.001 frame numbers is suspect"). **Antes de trocar a
> base de uma pose, comparar o FK da nova base com o da antiga no palco —
> pelve, mãos, extensão — e só trocar se a pose visual for a mesma.** Um
> número de joelho certo não valida uma pose errada.

O cabeçalho `.gd` dizendo `kat.001` continua sendo sinal de atenção (a
regra do `VALIDATION_LOOP.md` §7 item 1) — mas atenção, não condenação
automática: `ass` e `boner` já provaram que `kat.001` é a ação certa
naqueles arquivos (`RIGFIX_RIDE_REPORT.md` §2), e a `ride` agora prova o
mesmo.

---

## 7. Incerteza e o que falta medir (a decisão final não é só minha)

**Confiança no veredito "poses diferentes": alta.** Três fontes
independentes concordam (FK no palco com rest comum; dumps brutos do
Blender; renders + números dos dois relatórios). A única evidência em
contrário é a frase "reads as the ride" do rig-fix — que se apoia no
tronco inclinado, o parâmetro que não discrimina.

**O que esta investigação NÃO pôde estabelecer (bloqueio git/Blender/Godot):**

1. **O conteúdo exato do `43ed801` no remoto.** Verifiquei o arquivo
   local `delta-tools/rig001/out/hibana_ride_new.gd` (o rig-fix afirma que
   é o conteúdo commitado) e a sua igualdade com o delta rig.001 — mas
   **não** confirmei o commit no remoto. Antes do revert, alguém com
   acesso precisa confirmar que o `hibana_ride.gd` do HEAD remoto
   (`a455221`) é esse arquivo (e não uma versão posterior alterada).
2. **Se `kat.002` guarda a pose da cavalgada em outro frame.** Hipótese
   aberta: `kat.002` pode ser a mesma animação com a timeline deslocada —
   o frame 231 dela seria outro momento (reclinada) e a cavalgada estaria
   em outro frame. **Medição necessária (Blender, pós-desbloqueio):**
   varrer `kat.002` (ex. f1–f300) e procurar o frame cujo FK bata com a
   ride rig.002 (pelve y ≈ 0,43 m, mãos y ≈ +0,5 m, extensão X ≈ 0,55 m,
   joelhos ~145°). **Se existir**, re-derivar a `ride` do `rig.001` nesse
   frame — o melhor dos dois mundos (esqueleto que casa com o GLB **e**
   pose PC-confirmada) — e o `43ed801` teria errado só o frame, não o rig.
   **Se não existir**, `kat.002` é outra animação e a `ride` fica na
   rig.002/`kat.001` definitivamente.
3. **Render lado a lado fresco, no HEAD atual.** `ride` rig.001 (HEAD) vs
   `ride` rig.002 (`be832c2`), frente + lado + traseira, roupa ON **e**
   OFF, câmara travada por pose (V-VAL-5: nomear pelo que se vê, não pelo
   sufixo), peça em quadro. É o que falta para o **portão final do Lucas
   no PC/S25** — o FK decide a investigação, o Lucas decide o produto.
4. **A sonda do `shin` com o alvo rig.002 (§6.3)** — pós-revert, no HEAD
   atual.
5. **Ordem exata dos commits no remoto** (`16a5f53` / `43ed801` /
   `79aa67c` / `a455221`): não estabelecida por verificação direta nesta
   sessão; não afirmar a linearidade sem `ls-remote`.

---

## 8. Fontes lidas

- `RIGFIX_RIDE_REPORT.md` (o fix, §2/§5/§6) e `LESSONS_LEARNED.md`
  (a lição do rig errado).
- `newass/NEW_ASS_REPORT.md` §2.1/§5–§7 e `VALIDATION_LOOP.md` §1.2
  (V-VAL-9), §7 item 1.
- `VIDEO_REPRODUCTION_SPEC.md` §2.30.4 (ato 2: "de quatro/debruçada",
  0,62 Hz) e §2.30.6.
- Arquivos comparados por leitura/diff (sem git): `delta-tools/ride_f231.json`
  (rig.002), `delta-tools/rig001/ride_f231.json` (rig.001),
  `delta-tools/rig001/delta/ride_delta.json`,
  `newass/her_delta_ride_rig001.json`,
  `newass/game_ride_base.json` (= `newass/ride_base_rig002.json`),
  `delta-tools/rig001/out/hibana_ride_{be832c2,new}.gd`,
  `phase-2-1-2/proj-hibana/DynamicInteraction/game/poses/hibana_ride.gd`
  (worktree local `f483e6f`, pré-rig-fix, só referência),
  `delta-tools/dump_pose_frame.py` (regra de seleção).
- Renders olhados: `pose_render_check/ride_old_side.png`,
  `pose_render_check/newass_rig001_side.png` (os `ride_new_*` do rig-fix
  não foram re-olhados nesta sessão — mesma pose que o `newass_rig001_*`).
- Scripts de análise: `newass/fk_report.py` (FK reutilizado),
  `newass/compare_ride_rigs.py` (a comparação já desenhada pelo agente da
  nova `ass`); `/tmp/cmp_ride_rigs.py` (a comparação rodada aqui —
  descartável, fora do repositório).

## 9. Aprendizado (para o próximo agente — Lucas, 2026-12-10 00:35)

- **Um alvo numericamente certo pode ser a pose errada.** O rig-fix
  provou o joelho com rigor (Blender + sonda + render) e mesmo assim
  trocou a pose — porque validou o ângulo, não a pose. A verificação de
  uma re-derivação tem que começar pelo FK global (pelve/mãos/extensão),
  não pelo osso que motivou o fix.
- **O parâmetro que motiva o fix raramente é o que discrimina a pose.**
  Aqui o tronco inclinado era igual nos dois rigs e foi usado como prova
  visual ("reads as the ride"); os discriminadores eram altura, mãos e
  extensão — que ninguém tinha comparado lado a lado até a nova `ass`.
- **"Rig certo" ≠ "ação certa".** O `.blend` tem vários rigs e várias
  ações; o esqueleto do GLB identifica o rig, a confirmação visual (PC do
  Lucas) identifica a ação. As duas verificações são independentes e as
  duas são obrigatórias.
- **O remoto anda durante o trabalho** (nesta sessão: `79aa67c` →
  `a455221` por atualização da memória): registrar o HEAD como "último
  conhecido, não verificado" e re-verificar antes de qualquer afirmação
  sobre ele.
