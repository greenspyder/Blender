# Auditoria S25 (ZIP `a3c6f69`) — achados A: interação e contato (defeitos 1, 2, 5, 6)

**Data:** 2026-12-08 · **Autor:** auditoria de interação/contato (Muse, subagente)
**Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-audit-a3c6f69/`, detached HEAD **`4804c0c`**
**Personagem:** Burnice (confirmado no boot: `character=burnice`, `leg=0,972 m` nesta corrida).
BUBUROSTO intacta, nada dela foi alterado. **Nenhum código do jogo foi modificado,
nenhum commit, nenhum ZIP, nenhuma suíte rodada.** Os únicos ficheiros novos no
worktree são `.godot/` e `*.uid`, gerados pela importação que já corria em segundo
plano quando a auditoria começou.
**Godot:** 4.7.2 (`phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`),
`--headless --fixed-fps 60`, um processo por vez. Sondas `SceneTree` temporárias em
`/tmp` (`audit_a_shaft.gd`, `audit_a_f2f5.gd`, `audit_a_series.gd`, `audit_a_hipgoal.gd`),
não versionadas. **Janela de medida ≥ 10 s após o assentamento** (critério de
assentamento da pelve do `s25_affordances_test.gd` + 600 quadros), salvo indicação
contrária. **Headless mede; o Galaxy S25 é o juiz — nenhum número aqui é aprovação
no aparelho.**
**Print do dono:** `~/workspace/user/files/1796763361545_29_f8o0.jpeg` (lido):
Burnice de frente em `chest_close`, peça na vertical entre os seios com a massa
maior em cima e a haste descendo até à pelve; seios separados, sem se fecharem ao
redor da peça.

**Caveat de viewport:** o headless corre a 400×400; o S25 em retrato é 400×867
lógico. As projeções em px abaixo são da viewport 400×400 — a geometria 3D (mm,
graus) não depende dela.

**Leitura prévia:** `AFFORDANCES_AUDIT.md`, `CLIPPING_AUDIT.md`, `POSE_AUDIT.md`,
`docs/AFFORDANCES.md`, `docs/SIMILARITY.md` (§8 atrito, §6 toque/tecido).

## 0. Resumo — o que mudou desde a auditoria das affordances (`d39d7e2`)

O defeito P0-1 da `AFFORDANCES_AUDIT.md` ("o gesto da forma não arranca onde o
usuário toca; só fundo vazio") **não se reproduz em `4804c0c`**: `claims_gesture()`
existe agora (`gameplay/affordances.gd:216-226`) e o gesto arranca no ponto médio
da linha (F2 e F5 medidos: `claims_gesture(mid)=true`, `has_gesture=true`,
`pull=1,0` após 85 px). O roteamento forma → gesto → `pull` → driver **funciona**
nos quatro defeitos. **O que quebra, nos quatro casos, é a jusante do `pull`:
os morphs que o `pull` deveria mover não existem, são pequenos demais, empurram
na direção errada, ou as metas das mãos apontam para o lado errado.** Nenhum dos
quatro defeitos é um gesto que não chega ao driver.

Mapa dos morphs da Burnice (medido no boot, `morph_cache`): só **5 chaves** —
`VaginaOpen`, `breast_press_l`, `breast_press_r`, `hip_press`, `mouth_open`.
**Não existem** `contact_left`, `contact_right`, `breast_shear_l/r`,
`glute_shear_l/r`, `chest_press`. Picos medidos no boot (`OPEN`/`SOFT`):
`breast_press_l/r` 88 vértices, pico **6,1 mm**; `hip_press` 190 vértices, pico
**6,3 mm** (`opening_morph.gd:89` só autora estes três morphs moles).

---

## 1. Defeito 1 — F2 (juntar os seios) não funciona

**O que o dono viu:** em `chest_close`, juntar os seios não faz nada.

**Veredito: causa encontrada — não é o roteamento; são três falhas a jusante
do `pull`, todas medidas.**

### 1.1 O caminho da forma funciona (medido)

`chest_close` assentada + 10 s, Burnice:

| Passo | Medido |
|---|---|
| Ícones oferecidos | `["F2", "F4"]` |
| Linha F2 (`line_world`) | `[(-0,002, 1,233, 0,219), (-0,002, 1,307, 0,245)]` — vertical, 74 mm ao longo do `up` do peito |
| `claims_gesture(ponto médio da linha)` | `true` |
| `start_gesture` → `has_gesture` | `true`, forma continua `F2` |
| Arraste para cima 85 px → `pull` | **1,0** (mantido após +2 s) |
| `_hand_dent`: `hand_press_targets` peito E/D | **0,015** (= `HAND_DENT_BREAST_CAP`) |
| `hand_shear_targets` peito E/D | **1,0** |
| `hand_press_values` / `hand_shear_values` | 0,015 / 1,0 |
| `ease_morphs["breast_press_l/r"]` | **1,0** |
| Peso do morph no nó (`get_blend_shape_value`) | **1,0** nos dois lados |

Ou seja: o gesto chega ao driver e o driver escreve o morph com peso máximo.
A cadeia `affordances.gd:216` (`claims_gesture`) → `gameplay.gd:1540`
(`start_gesture`) → `affordances.gd:268-276` (`drag_gesture`, F2) →
`adult_interaction.gd:2444-2454` (ramo da forma em `_hand_dent`) →
`adult_interaction.gd:2476` (`ease_morphs`) → `adult_interaction.gd:2360-2366`
(aplicação via `morph_cache`) está **intacta**.

### 1.2 Por que nada se vê — três causas

**(a) O morph é minúsculo e empurra para o lado errado.**
`breast_press_l/r` tem pico de **6,1 mm a peso 1,0** (medido no boot e
confirmado por leitura das `blend_shape_arrays`). A separação entre as
âncoras dos seios é **155,5 mm** — o deslocamento máximo é ~4% dela, invisível
à escala do S25. E a direção é a oposta de "juntar": `_soft_deltas`
(`gameplay/opening_morph.gd:195-196, 238-244`) desloca ao longo de
`out_l = unit(breast_l − chest_origin)` — **para fora e para a frente** do
peito, afastando cada seio da linha média. "Juntar" exige deslocamento
**medial** (para a linha média), de centímetros. O morph, a peso máximo,
**infla os seios para fora** em vez de os juntar.

**(b) O canal de movimento lateral (shear) não existe.**
`hand_shear_values` chega a 1,0 nos dois lados, mas `breast_shear_l/r` **não
existem** na malha — a escrita é descartada pelo guarda
`if morph_cache.has(smorph)` (`gameplay/adult_interaction.gd:2477-2480`).
O único canal lateral que o driver conhece não tem morph para escrever.

**(c) As mãos movem-se para o lado errado.**
`chest_goal` (`gameplay/affordances.gd:143-149`):
`point − câmera.z·CHEST_IN·opens + câmera.x·CHEST_SIDE·side·opens`.
Medido (pull 0 → 1):

| | mão E (l) | mão D (r) | separação |
|---|---|---|---|
| pull 0 (na âncora) | (−0,079, 1,233, 0,220) | (0,076, 1,234, 0,219) | 155,5 mm |
| pull 1 | (−0,099, 1,255, 0,164) | (0,096, 1,256, 0,164) | **195,3 mm** |

As mãos afastam-se **20 mm cada uma da linha média** (o termo `CHEST_SIDE`
empurra cada mão para fora) e descem **56 mm para trás** da âncora do mamilo,
para dentro do peito (ver §3: a palma fica na parede de trás do volume do
seio). Em vez de pressionarem os seios um contra o outro, as mãos abrem-se
e afundam-se no peito.

### 1.3 Conserto recomendado

1. Autorar um morph de **junção** por seio (deslocamento medial, para a linha
   média, com alcance de centímetros medido na malha da Burnice) — o
   `breast_press_*` atual (6,1 mm para fora) não serve; não reutilizar o
   sentido dele.
2. Autorar `breast_shear_l/r` (ou ligar o `hand_shear` existente ao morph de
   junção), para o canal lateral do driver ter onde escrever.
3. Corrigir `chest_goal` (`affordances.gd:148`): o termo lateral deve puxar
   cada mão **para a linha média** à medida que o `pull` cresce, e o termo
   `CHEST_IN` deve seguir a **superfície do seio** (parar na pele), não o
   eixo da câmera.
4. Portão: a `pull=1`, cada seio desloca-se ≥ ~20 mm para a linha média
   (vértices, não âncoras de osso — as âncoras não se movem com morphs:
   155,5 mm antes e depois).

---

## 2. Defeito 2 — A peça ainda aponta para baixo (`chest_close`)

**O que o dono viu (print):** peça na vertical entre os seios, massa maior em
cima, haste descendo até à pelve — lida como "ponta para baixo".

**Veredito: causa encontrada (parcialmente) — a peça NÃO segue o eixo do peito
em `chest_close`; e o "1,2° vs 89°" não é uma discrepância, é uma má atribuição.**

### 2.1 Medidas do eixo da haste (assentada + 10 s; `shaft = tip − pivot`)

| Pose | haste vs `inward` pélvico | haste vs vertical | tip − base (Y) |
|---|---|---|---|
| `rear` | **1,2°** | 124,7° | −72,2 mm |
| `chair` | **1,2°** | 146,3° | −105,6 mm |
| `prone` | **1,2°** | 45,0° | +89,7 mm |
| `stand_lean` | **1,2°** | 128,7° | −79,3 mm |
| `oral` | 0,0° vs `inward` oral | 116,2° | −73,5 mm |
| `low_front` | 0,0° vs `inward` oral | 34,9° | +125,4 mm |
| **`chest_close`** | **88,6°** vs `inward` pélvico | **54,5°** | **+73,6 mm** |

Os 1,2° confirmam o re-aim do `a3c6f69` nas quatro poses vaginais. Em
`chest_close` a haste mede **(0,000, 0,580, −0,815)**: 54,5° da vertical,
**73,5° do `up` do peito**, **163,5° do `forward` do peito** (ou seja, aponta
16,5° para dentro do peito, quase perpendicular à superfície), tip **21,3 mm
ABAIXO** do ponto médio dos seios ao longo do `up` do peito e **71,9 mm À
FRENTE** dele ao longo do `forward` do peito.

### 2.2 O 1,2° vs 89°, resolvido

Os dois números medem coisas diferentes e os dois estão certos:

- **1,2°** = haste vs `inward` pélvico (`_anatomical_inward("vaginal")`) nas
  **poses vaginais**. É o peso 0,98 do `a3c6f69`
  (`gameplay/adult_interaction.gd:1104-1106`), que só se aplica a
  `prone`/`rear`/`chair`/`stand_lean`.
- **88,6° (≈89°)** = haste vs `inward` pélvico em **`chest_close`**. A zona
  de `chest_close` é `"chest"` — nunca entra no ramo vaginal de
  `_place_attached` (`gameplay/adult_interaction.gd:1049`); o peso 0,98 e o
  `keep_pitch` (`:1127-1130`) não se aplicam, e o eixo pélvico não significa
  nada para uma estação de peito.

O relatório do refazimento ("mira 1,2° em `chest_close`") é uma **má
atribuição**: o 1,2° nunca foi medido em `chest_close`. Não há discrepância
a reconciliar — há um número medido no sítio errado.

### 2.3 O defeito real e persistente em `chest_close`

O esperado (V11 titjob; comentário de `CHEST_TIP_UP`,
`gameplay/adult_interaction.gd:44-49`): haste **paralela ao `up` do peito**,
tip ~78 mm (`0,08 × leg`) **acima** do ponto médio dos seios, em direção ao
queixo. Medido: haste a **73,5° do `up` do peito** e tip **21,3 mm abaixo**
do ponto médio. A peça **não jaz entre os seios** — espetam-se para fora do
peito, em direção à câmera.

Causa (`gameplay/adult_interaction.gd:1020-1145`, ramo da estação):
o `approach` do peito é a linha **lente → alvo**
(`toward = target − base_rest`, `approach = toward.normalizado()`),
nivelado por `_approach_level` (`:1128-1130`). **Não há nenhum termo de eixo
do peito**: o `CHEST_TIP_UP` nunca é usado na colocação (só na linha da F2,
`gameplay/affordances.gd:179-186`), e o `standoff` (`push` 0,075,
`gameplay/sex_positions.gd:57`) põe o tip **75 mm à frente** do ponto médio
dos seios, em vez de acima dele. A estação do peito mira a câmera, não o
peito.

### 2.4 O print — o que o headless reproduz e o que não reproduz

Perfil de raio da malha da peça (espaço do pivot, medido): ponta (z=−130 mm)
**r≈16–17 mm**; haste **r≈25 mm**; base/escroto (z=+10…+50 mm) **r≈45–58 mm**.
A ponta é estreita; **a massa gorda é a base**.

No estado assentado headless, a peça projeta-se na câmera da estação como um
**tracinho de 23,3 px, tip 23,3 px ACIMA da base** (viewport 400×400) — curta
e escorçada, tip para cima. **Isto não reproduz o print** (barra vertical
longa, massa gorda em cima). Verifiquei analiticamente que, com a câmera sem
rolamento, nenhuma câmera frontal/lateral/de cima/de baixo projeta a haste
assentada `(0, 0,580, −0,815)` como uma barra longa com o tip em baixo — a
projeção longa com o tip em baixo exigiria o eixo invertido no mundo ou a
câmera rodada ~180°. A única janela de tip-para-baixo medida é o **fade de
transição**: de `rear` para `chest_close`, aos +30 quadros o tip está
**74,3 mm ABAIXO** da base (haste 125,8° da vertical, zona ainda `vaginal`);
aos +60 quadros já virou para tip-para-cima (53,4°). Ou seja: o print pode
ser um quadro da transição (o dono gravou vídeo), ou um estado que o
assentamento headless não reproduz — **não invento outra causa**. O que é
certo e corrigível independentemente do print é o §2.3: a haste está 73,5°
fora do eixo do peito no estado assentado.

### 2.5 Conserto recomendado

Dar à zona `"chest"` um eixo próprio em `_place_attached`: `approach =
up` do peito (tip para o queixo), tip a `CHEST_TIP_UP × leg` acima do ponto
médio dos seios ao longo desse `up`, com o `standoff` só como recuo frontal.
Portão: haste vs `up` do peito ≤ ~10°, tip +78 mm acima do ponto médio ao
longo do `up`, em `chest_close` assentada ≥ 10 s. Re-medir também a projeção
na tela (a peça tem de se ler como barra vertical com o tip em cima, não
como tracinho escorçado).

---

## 3. Defeito 5 — Clipping: as mãos nos seios só fazem clipping, sem mexer nada

**O que o dono viu:** as mãos que interagem com os seios nem sequer os mexem
do lugar, só fazem clipping; o toque precisa de ser físico e visível.

**Veredito: causa encontrada.**

### 3.1 O contato da mão CHEGA ao driver (medido)

Com F2 ativa e `pull=1,0` em `chest_close`:

- `ContactQuery.build` devolve **4 elipsoides** para a Burnice (regiões
  autoradas em `authored_contact`: `breast_l/r`, `glute_l/r` —
  `gameplay/contact_query.gd:118-124`, `gameplay/opening_morph.gd:364-389`).
- Palmas das mãos F2: `best_u = 1,00` vs os elipsoides dos seios, dentro da
  banda de pressão 0,90–1,40 (`gameplay/adult_interaction.gd:194-195`).
  A proximidade alimenta `_hand_dent` (`:2392-2430`).
- Arraste direto também funciona: `begin_touch` no pixel do seio →
  `touch_part="breast_l"` → arraste → `touch_pull=1,0` →
  `hand_press_targets["breast_l"]=0,015` → morph a 1,0.
- A mão DELA não alimenta o driver: `hand_contacts()` em `chest_close`
  devolve só as mãos da forma (ids −60/−61); as mãos de apresentação
  devolvem `[]` e a mão dela não é um contacto. (Em `chest_close` as mãos
  dela estão a ~23 cm dos seios, pose C3 — nem tocam.)

### 3.2 Por que o tecido não responde — o dent da mão não tem onde morder

1. **Não existe morph de afundamento para dentro.** O dent da peça
   (`_dent`) só responde à peça. O dent da mão (`_hand_dent`) só escreve os
   8 morphs de `HAND_DENT_ALL_MORPHS`, dos quais a Burnice só tem 3
   (`breast_press_l/r`, `hip_press`). O único efeito possível de uma mão
   num seio é o `breast_press` a peso 1,0 = **6,1 mm para FORA**
   (`opening_morph.gd:195-196, 238-244` — ver §1.2a). O tecido não afunda
   sob a mão, não se move com ela, não há `breast_shear_*`.
2. **A meta da mão fica DENTRO do peito.** A mão F2 a `pull=1` fica a
   (−0,099, 1,255, 0,164); a âncora do mamilo está a
   (−0,079, 1,233, 0,220). A palma fica a **z=0,169**, ou seja, na **parede
   de trás do elipsoide do seio** (centro z=0,219, raio z=0,056 → parede
   traseira z=0,163), **106 mm atrás da superfície frontal** (z≈0,275).
   Causa: `chest_goal` (`gameplay/affordances.gd:148`) empurra a mão
   `CHEST_IN=0,060` ao longo do **eixo da câmera**, sem seguir a pele.
   A mão é comandada **através** do seio até à parede traseira — e como o
   seio não deforma para a receber, o resultado é clipping puro.
3. A mão tem colisor? Não é essa a questão: as mãos visuais não têm física
   (`hand_points()` = 0; são pontos calculados). A resposta do tecido
   teria de vir do dent — que não tem canal para dentro.

### 3.3 Conserto recomendado

1. Autorar um morph de **afundamento para dentro** por seio (deslocamento
   para a parede do peito sob a palma, com alcance de centímetros no ponto
   de contacto e recuperação lenta — o idioma do dent, não um colisor).
2. Fazer `chest_goal` seguir a **superfície**: a palma para **na pele**
   (ponto de contacto + normal × espessura da palma), nunca 56 mm atrás do
   mamilo; a pressão (`prox` do `_hand_dent`, que já existe) passa a
   alimentar o morph de afundamento em vez do `breast_press` para fora.
3. Portão: com a mão F2 a `pull=1`, a superfície do seio afunda ≥ ~10 mm
   sob a palma (vértices medidos, não peso do morph) e a palma não cruza a
   pele (distância palma–superfície ≥ 0).

---

## 4. Defeito 6 — F5 (abrir os lados do quadril) não abre nem fecha as nádegas

**O que o dono viu (adendo 2026-12-08 18:00):** as nádegas também não abrem
nem fecham.

**Veredito: causa encontrada — dupla quebra: não existe canal visual nenhum
para os glúteos na Burnice, e as metas das mãos estão invertidas.**

### 4.1 O caminho da forma funciona; o driver chega ao máximo (medido)

Em `rear`, F5, após arraste de 85 px: `claims_gesture(mid)=true`,
`has_gesture=true`, **`pull=1,0`**. Em `_hand_dent`:

| Sinal | Valor a `pull=1` |
|---|---|
| `hand_press_targets` glúteo E/D | **0,030** (= `HAND_DENT_GLUTE_CAP`) |
| `hand_shear_targets` glúteo E/D | **1,0** |
| `hand_press_values` / `hand_shear_values` | 0,030 / 1,0 |
| `hip_contact.driver_press` | **[1,0, 1,0]** |

### 4.2 Nada acontece — os três sumidouros estão vazios

1. **`contact_left`/`contact_right` não existem** na Burnice (não estão no
   `morph_cache`). `hip_contact.configure` (`gameplay/hip_contact.gd:13-15`)
   só recolhe malhas com o blend shape `contact_left` → **`meshes = 0`**.
   `hip_contact.step` (`:44`) retorna logo no início — o `driver_press`
   `[1,0, 1,0]` é **descartado**, nunca escrito em malha nenhuma.
   (`_hand_dent` desvia a pressão dos glúteos para o `driver_press` em vez
   de `ease_morphs`: `gameplay/adult_interaction.gd:2472-2476, 2481`.)
2. **`glute_shear_l/r` não existem** — a escrita do shear é descartada pelo
   guarda `morph_cache.has(smorph)` (`:2477-2480`), apesar de
   `hand_shear_values=1,0`.
3. O único morph que mexe é o `hip_press`: peso 0,117, pico 6,3 mm **para
   fora** → **~0,7 mm** de protuberância. Separação entre as âncoras dos
   glúteos: **154,0 mm antes → 153,9 mm depois** (as âncoras são de osso e
   não se movem com morphs de qualquer forma).

### 4.3 As metas das mãos estão invertidas nas poses em que a F5 existe

`hip_goal` (`gameplay/affordances.gd:136-141`):
`point + câmera.x·side·HIP_OPEN·opens − câmera.z·HIP_IN·opens`.
`side` é anatómico (−1 para `_l`); `câmera.x` é da câmera. Em `rear`,
`chair`, `prone` e `stand_lean` a câmera está **atrás** da personagem
(`câmera.x = (−1, 0, 0)`), por isso o termo lateral troca de sinal e
"abrir" vira "fechar". Medido (metas a `pull=1`, 109,2 mm das âncoras):

| Pose | separação das âncoras | separação das metas a `pull=1` |
|---|---|---|
| `rear` | 154,0 mm | **95,1 mm** |
| `prone` | 153,9 mm | **56,2 mm** |

As mãos **convergem para a linha média** (em `prone` ficam a 56 mm uma da
outra, quase a tocar-se sobre a fenda) em vez de se afastarem para abrir
os lados. A mesma inversão afeta a F1 (usa o mesmo `hip_goal`).

### 4.4 Conserto recomendado

1. Autorar os morphs dos glúteos na malha da Burnice (`contact_left/right`
   e/ou `glute_shear_l/r`, medidos na malha dela — nunca copiar os da
   BUBUROSTO), com direção **lateral** (afastar cada nádega da linha média).
2. Corrigir `hip_goal` (`affordances.gd:141`): usar o **eixo lateral do
   corpo** (ex.: `x` do referencial da pelve) em vez do `x` da câmera, para
   "abrir" ser para fora seja qual for o lado da câmera.
3. Portão: a `pull=1` em `rear`, as metas das mãos ficam **mais afastadas**
   que as âncoras (separação > 154 mm) e os vértices dos glúteos
   afastam-se visivelmente da linha média (medir vértices, não âncoras).

---

## 5. Sondas e reprodutibilidade

- `/tmp/audit_a_shaft.gd` — eixo da haste por pose + `morph_cache` +
  `authored_contact` + `hip_contact.meshes` (`/tmp/audit_a_shaft.log`).
- `/tmp/audit_a_f2f5.gd` — modos `profile` (perfil de raio da malha da peça
  + projeção na tela), `f2`, `f5`, `hand` (`/tmp/audit_a_profile.log`,
  `/tmp/audit_a_f2.log`, `/tmp/audit_a_f5.log`, `/tmp/audit_a_hand.log`).
- `/tmp/audit_a_series.gd` — série temporal da haste em `chest_close`
  (direto, de `rear`, de `oral`) (`/tmp/audit_a_series_*.log`).
- `/tmp/audit_a_hipgoal.gd` — metas F1/F5 vs âncoras (`/tmp/audit_a_hipgoal.log`).
- Comandos: `godot --headless --fixed-fps 60 --path DynamicInteraction/game
  -s /tmp/<sonda>.gd -- <modo>` a partir do worktree de auditoria.
- Números-chave a reter: F2/F5 `pull=1,0` com morph a 1,0 mas pico 6,1/6,3 mm
  para fora; `breast_shear`/`glute_shear`/`contact_left/right` inexistentes;
  `hip_contact.meshes=0`; mãos F2 a 195 mm (âncoras 155,5 mm); mãos F5 em
  `rear` a 95,1 mm (âncoras 154,0 mm); haste `chest_close` 73,5° do `up` do
  peito, tip 21,3 mm abaixo do ponto médio; haste vs `inward` 1,2° nas
  vaginais, 88,6° em `chest_close`.

## 6. O que NÃO foi medido

- Visual no S25 (nenhum número aqui é aprovação no aparelho).
- O print não foi reproduzido pelo estado assentado headless (§2.4) — a
  janela de tip-para-baixo medida dura ~0,5 s na transição vinda de `rear`;
  um quadro do vídeo do dono pode ser dessa janela, ou de um estado que o
  assentamento headless não reproduz. Não se afirma outra causa.
- Atrito por local (μ) — não é preciso para estes quatro defeitos.
- Custo de runtime de qualquer conserto (o portão G6 continua a valer).
