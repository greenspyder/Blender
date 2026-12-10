# Auditoria das poses — Burnice na ROSE 1.4.10

**Data:** 2026-12-08. **Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`,
branch `rose/buburosto-phase-2-2-refinement`, **HEAD `d39d7e2`** (`Document reference similarity targets for Phase 2`).
**Godot:** 4.7.2 (`phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`), `--headless --fixed-fps 60`.
**Personagem auditada:** Burnice (padrão de inicialização; confirmado no boot: `character=burnice`).
A BUBUROSTO foi medida com as mesmas sondas como referência intacta — **nada dela foi editado nem é proposto mudar**.
**Motivo:** relato do dono no Galaxy S25 — as poses não parecem naturais; em algumas a mão tenta
pegar na peça e trava; a pose em si fica errada — a `prone` ainda está toda errada; isso acontece com várias poses.

**Nota de contexto:** durante esta auditoria chegou a notícia de uma entrega do Grok (contato/abertura,
4 commits locais, push recusado `401`, remoto em `8a4f948`). Esses commits **não estão neste checkout**
(`git log` continua em `d39d7e2`) — nenhuma medida aqui os inclui. O prompt (`PROMPT_NEXT_AI_POSES.md`)
pede para empurrar os commits pendentes antes de começar e **re-medir a mira** depois desse trabalho,
porque ele mexe no canal e pode ter alterado os números de mira da §5.

**Regras aplicadas:** só leitura + sondas; nenhum código do jogo foi alterado; nenhum commit; nenhuma sonda
versionada (tudo em `/tmp`). Active Body é a única autoridade motora. Headless mede; o S25 é o juiz.
Nenhum teste afrouxado; nenhum número inventado — o que não foi medido está marcado "não medido".

## 1. Método

**Sondas SceneTree** (não versionadas): `/tmp/pose_audit_probe.gd` (8 poses em sequência),
`/tmp/pose_audit_probe2.gd` (uma pose por processo, boot limpo — os números deste relatório são dela,
salvo indicação contrária) e `/tmp/pose_audit_probe3.gd` (série temporal + estado engajado +
referência vs. físico). Reproduzir com:
`godot --headless --fixed-fps 60 --path DynamicInteraction/game -s /tmp/pose_audit_probe2.gd -- <pose> [burnice|buburosto]`.

**Assentamento:** após `select_position`, espera até a pelve ficar estável (janela de 120 quadros:
`hi.y-lo.y < 4 mm` e deriva horizontal `< 10 mm`, até 1800 quadros) + 120 quadros. Cada pose foi
medida em boot limpo (sonda 2) e, para `prone`/`stand_lean`/`chest_close`, a sonda 1 (sequência)
mostrou contaminação por ordem de transição — ver §8.12.

**Definições de medida:**
- `trunk_up` = `(peito − pelve).normalizado · UP`. Tronco da vertical = `acos(trunk_up)`; em `prone` o
  valor é negativo (peito abaixo da pelve): tronco abaixo da horizontal = `acos(−trunk_up) − 90°`.
- Ângulos de junta = ângulo relativo entre os corpos físicos pai/filho, projetado no eixo da
  dobradiça (`axis_in_parent` quando existe, como em `tests/s25_prone_head_test.gd`); sinal indica
  o sentido do eixo — comparar magnitudes entre os lados, não o sinal cru.
- `inward` (eixo anatômico do canal) = `+pelvis.y` do `_bone_frame("pelvis")` na Burnice e
  `−pelvis.y` na BUBUROSTO — a definição do próprio `_zone()` (`adult_interaction.gd:1402-1440`).
  O eixo da peça é `−pivot.z`. O ângulo mira×`inward` é medido com o `_bone_frame`, não com o corpo
  físico da pelve: os dois diferem ~33° em `prone` (o corpo físico está a 85° de pitch; o osso, a ~56°).
- Mãos no referencial do peito: `(palma − peito)` em coordenadas do corpo do peito (x = lateral,
  y = para a cabeça, z = para a frente do peito) — a mesma convenção do `s25_prone_head_test.gd`.
- Cabeça: medida no corpo físico (`core.bodies.head`), não no `_bone_frame` — os dois diferem até ~17°.
- `leg`: Burnice **1,069 m**; BUBUROSTO **0,846 m**. Bandas absolutas da suíte postural foram
  escritas para a BUBUROSTO; onde a escala importa, este relatório dá também o valor escalado por
  `leg` (×1,264).

**Leitura prévia:** `AGENTS.md` (raiz e checkout), `docs/SIMILARITY.md`,
`phase-2-2/CLIPPING_AUDIT.md`, `VIDEO_REPRODUCTION_SPEC.md` (§0.4, §2.1–§2.5, §2.7, §2.11, §2.15,
§2.17, §2.21) e os frames em `phase-2-2/reference-frames/`.

## 2. Tabela-resumo — Burnice, boot limpo, assentada

| pose | base | pelve_y (m) | tronco da vertical | joelho E/D | cabeça (pitch/yaw/roll) | mira×`inward` | mão |
|---|---|---|---|---|---|---|---|
| `free` | 0 | 1,023 | 14° | 25°/27° | 5°/23°/−30° | — | palmas assimétricas (326/−142 mm lateral) |
| `oral` | 6 | 0,429 | ~8° (ereto) | 112°/112° | −60°/−4°/−17° | boca 13,8° | palma→alvo 281 mm; 62 mm após +10 s (variável) |
| `rear` | 6 | 0,449–0,458 | **63–65°** | 107°/110° | 61°/18°/3° | **50,7°** | palmas no ar, 26 cm acima do chão |
| `chair` | 1 | 0,672 | ~16° | 98°/96° | 18°/1°/−9° | **48,9°** | palmas no assento |
| `low_front` | 2 | 0,646 | ~14° | 102°/98° | 37°/−26°/27° | boca 12,2° | palma→alvo 176 mm; 121 mm após +10 s (variável) |
| `prone` | 8 | **0,529–0,537** | **39° abaixo da horizontal** | **88°/106°** | 3°/166°/160° | 3,3° | cabeça no chão; joelhos assimétricos |
| `stand_lean` | 0 | 1,018 | **35°** | 28°/28° | 26°/0°/0° | **29,8°** | palmas ao lado do corpo |
| `chest_close` | 3 | 1,019 | 32° | 28°/27° | 10°/11°/−8° | tip 86 mm acima do meio dos seios | palmas a 23 cm dos seios |

Alvos de referência (spec): `rear` tronco ~45° (V5-C1); `stand_lean` tronco 45–70° (V1-C1);
`prone` tronco horizontal, cabeça virada de lado sem encostar, joelhos como apoio (V4 §2.4);
`low_front` hipótese de trabalho: joelhos no chão + tronco ereto (V3 §2.3).

## 3. Medidas por pose (Burnice; BUBUROSTO como referência)

### 3.1 `free` (Livre, base 0)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 1,023 m | 0,861 m |
| tronco (`trunk_up`) | 0,97 | 0,99 |
| quadril E/D | −14°/−15° | −66°/−68° |
| joelho E/D | 25°/27° | 53°/57° |
| ombro E/D | −25°/+45° | +61°/−80° |
| cotovelo E/D | −12°/+11° | −89°/+91° |
| cabeça (pitch/yaw/roll) | 5°/23°/**−30°** | 14°/5°/−24° |
| apoios | `foot_l`, `foot_r` (estáveis) | `foot_l`, `foot_r` (estáveis) |
| palmas (ref. peito, mm) | (326,−381,80) / (−142,−450,−24) | (200,−245,−159) / (−153,−282,−17) |

**Lido:** em repouso assentado, o tronco superior torce: peito yaw 8,8° / roll −15,9° e cabeça
yaw 22,8° / roll −30,5° na Burnice. A referência do solver é **simétrica** (sonda 3: `upper_l`
(−1,4°, 6,9°, −159,8°) vs `upper_r` (−1,4°, −6,9°, +159,8°); peito e cabeça com yaw/roll 0) —
o corpo físico desvia dela. O mesmo padrão existe na BUBUROSTO (peito yaw −23,9°, cabeça roll
−23,8°), em direção e magnitude diferentes, e ela ainda agacha mais (joelhos 53–57° vs 25–27°).
É um defeito **sistêmico, não específico da Burnice**; a causa não foi isolada (candidatos:
assimetria do spawn congelada pelo atrito, puxão do tecido, realimentação do peso dos braços —
ver §8.9). Não há alvo autorado para o `free` — a pose não tem referência de vídeo.

### 3.2 `oral` (base 6, ajoelhada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 0,429 m | 0,527 m |
| tronco (`trunk_up`) | 0,99 (ereto) | 0,95 |
| quadril E/D | −18°/−18° | −17°/−14° |
| joelho E/D | 112°/112° | 111°/112° |
| ombro E / cotovelo E | **96° / −124°** | 132° / −131° |
| cabeça (pitch/yaw/roll) | **−60°**/−4°/−17° | **+19°**/7°/−9° |
| `face_up` (rosto·UP) | **0,86** (rosto para o teto) | −0,33 |
| apoios (t0/t1/t2) | `[shin_r]` → `[foot_l, shin_r]` → `[shin_l, foot_l, shin_r, foot_r]` | `[foot_l, shin_r]` → `[shin_l, foot_l, shin_r]` → `[shin_l, shin_r, foot_r]` |
| palma E (ref. peito, mm) | (23, **179**, 53) — 179 mm acima do peito | (129, 195, −46) |
| tip–âncora oral | 41 mm | 39 mm |
| eixo×boca | 13,8° | 10,5° |
| palma E→alvo do grip | 281 mm no assentamento; 272 / 225 / **62 mm** a +2/+5/+10 s | 138 mm; 61 / 73 / 80 mm a +2/+5/+10 s |

**Lido:** (a) a cabeça da Burnice inclina **−60°** (rosto para o teto) contra um pedido de −30°
(`gameplay.gd:880-884`) e um limite de pitch de 28° (`rig/character_profile.gd:73` — default, nenhum
`.tres` o sobrescreve). Na BUBUROSTO a mesma pose mede **+19°** (rosto para a frente/baixo). O
enquadramento de referência (V7, `v07_13s_entrada-da-mao-segura-haste.png`) mostra o rosto de frente
para o POV, cabeça nivelada — a Burnice está 60° fora disso. (b) O apoio de ajoelhar monta devagar:
no assentamento só `shin_r` sustenta; o conjunto completo só aparece ~2 s depois — o critério de
assentamento (pelve estável) não garante apoios estáveis. (c) A mão: ver §4.

### 3.3 `rear` (base 6, ajoelhada curvada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 0,449–0,458 m | 0,506 m |
| tronco (`trunk_up`) | 0,43–0,45 → **63–65° da vertical** | 0,68 → **47°** |
| quadril E/D | −51°/−50° (sonda 1: −38°/−33°) | −38°/−39° |
| joelho E/D | 107°/110° | 112°/112° |
| cabeça (pitch) | 61° | 50° |
| `face_up` | −0,87 (rosto para baixo/frente) | −0,76 |
| apoios (t0/t1/t2) | `[foot_l, shin_r, foot_r]` → completo → `[thigh_l, shin_l, foot_l, shin_r, foot_r]` | `[shin_l, foot_r]` estável nas 3 amostras |
| palmas (ref. peito, mm) | (272,−240,295) / (−240,−161,355); y = 0,26 m | (216,−195,295) / (−259,−205,235) |
| tip–âncora | 17–90 mm, ciclando com `auto_insert` 0→0,145 (período ~7 s) | 68 mm no assentamento |
| eixo×`inward` (osso) | **50,7°** estável até +5 s (13,8–16° no 1º ~1 s, não reproduzido) | **4,9°** |

**Lido:** o tronco da Burnice está **18–20° além do alvo** (~45°, V5-C1; BUBUROSTO 47°).
O pedido é o mesmo nas duas (`gameplay.gd:835-870`: pelve 30° + lombar 12° + peito 14°, rampa 1–3 s)
— a diferença é da Burnice (perna mais longa; o `fit` de ajoelhar a deixa com a pelve mais baixa,
0,45 vs 0,51 m, e o tronco mais inclinado). As mãos ficam no ar a 0,26 m do chão, dobradas à frente
do tronco — convenção N6 (V5: mãos [NÃO OBSERVÁVEL] no loop traseiro), não desvio do V5; contra o
V15 (braços apoiados na cama à frente) é lacuna. Os apoios tremem: `shin_l` entra e sai, `thigh_l`
entra em t2. A mira: ver §5.

### 3.4 `chair` (base 1, sentada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 0,672 m | 0,693 m |
| tronco (`trunk_up`) | 0,96 (~16°; sonda 1: 0,99) | 1,00 (ereto) |
| quadril E/D | −70°/−70° | −83°/−83° |
| joelho E/D | 98°/96° | 104°/105° |
| cabeça (pitch) | 18° (sonda 1: 21°) | 25° |
| apoios | `palm_l`, `palm_r`, `thigh_l/r`, `foot_l/r` (estáveis) | idênticos |
| palmas (ref. peito, mm) | (199,−414,122) / (−257,−400,119) | (274,−378,−4) / (−132,−415,4) |
| tip–âncora | 40–68 mm, ciclando (`auto_insert` 0,14 const.) | 68 mm |
| eixo×`inward` (osso) | **48,9°** (deriva 48,6→50,8° em 12 s) | **72,3°** |

**Lido:** o tronco é **ereto nas duas personagens** — o "inclinada" do nome não existe no corpo
(não há pedido de inclinação para a base 1; ver §8.8). As palmas apoiam no assento ao lado do
quadril (31–41 mm abaixo da pelve) nas duas. A mira é a pior das duas personagens (ver §5).
Não há referência de vídeo para a `chair` sentada: V2 é a variante depreciada `chair_lean`
(ajoelhada de frente para o encosto); o mais próximo é V17 ("sentada ereta" na cama, coxas
afastadas, mãos do parceiro nos quadris) — a ROSE tem as coxas juntas e as mãos F1 vão para as
nádegas, não para os quadris/coxas.

### 3.5 `low_front` (base 2, agachada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 0,646 m | 0,705→0,718 m (subindo) |
| tronco (`trunk_up`) | 0,97 (ereto) | 0,97 |
| quadril E/D | −68°/−64° | −54°/−56° |
| joelho E/D | 102°/98° | 103°/103° |
| ombro E / cotovelo E | **−116° / −110°** | 81° / −136° |
| cabeça (pitch/yaw/roll) | 37°/−26°/27° | 24°/32°/−1° |
| peito (yaw) | −33° (sonda 1: −7°) | +32° |
| apoios | `foot_l`, `foot_r` (estáveis) | `foot_l`, `foot_r` (estáveis) |
| palma E (ref. peito, mm) | (−68, 157, 6) | (−34, 61, 47) |
| tip–âncora oral | 46 mm | 44 mm |
| eixo×boca | 12,2° | 22,4° |
| palma E→alvo do grip | 176 mm; 174 / 145 / **121 mm** a +2/+5/+10 s | 166 mm; 146 / 144 / 167 mm (estagna) |

**Lido:** a `low_front` é um **agachamento profundo** (base 2: pés plantados, pelve 0,65 m,
joelhos ~100°) — não ajoelhada. A hipótese de trabalho do spec é "joelhos no chão + tronco ereto"
(V3 §2.3: pernas [NÃO OBSERVÁVEL] no vídeo; decidir por convenção — joelhos no chão). O tronco
ereto confere (0,97); as pernas não. O tronco **torce de forma variável entre execuções**
(peito yaw −33° vs −7° na sonda 1; cabeça roll 27°) — a pose não é repetível em yaw/roll.
O braço E não tem pedido de referência (a base 2 não passa pelo ramo de piso de `gameplay.gd:698`;
não há preview de braço para `low_front` em `adjust_reference`) — ele é movido só pelo grip
(ombro −116°, cotovelo −110°). A mão: ver §4.

### 3.6 `prone` (base 8, de bruços) — a mais citada como errada

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | **0,529–0,537 m** | 0,395 m |
| tronco (`trunk_up`) | **−0,63 → 39° abaixo da horizontal** | −0,52 → 31° abaixo |
| quadril E/D | −74°/−78° | −87°/−84° |
| joelho E/D | **88°/106°** | 97°/94° |
| ombro E/D | **93°/−79°** | 131°/−127° |
| cotovelo E/D | −76°/−95° | −74°/−80° |
| cabeça_y | **0,053 m** | 0,130 m |
| `face_up` | −0,06 (rosto de lado ✓) | 0,02 ✓ |
| apoios (t0/t1/t2) | **`head` presente nas 3 amostras**; `fore_l/r`, `palm_l/r`, `foot_l`; `thigh_r` em t0/t2 | `palm_l/r`, `foot_l`, `shin_r`/`shin_l`; **sem `head`** |
| palmas (ref. peito, mm) | (343,264,−71) / (−195,282,132) | (371,217,34) / (−195,317,41) |
| tip–âncora | 6–85 mm, ciclando (`auto_insert` 0→0,14; período ~4 s, longa permanência em 0) | 43 mm |
| eixo×`inward` (osso) | 3,3° | 6,3° |

**Lido — quatro desvios medidos, todos reproduzidos em boot limpo e em sequência:**
1. **Tronco fora da banda postural:** −0,63, fora de −0,55..−0,10 (banda do
   `tests/s25_prone_head_test.gd:90`). A BUBUROSTO fica em −0,52 (dentro). O V4 pede tronco
   horizontal com o peito apoiado na cama; a Burnice está em "V" invertido íngreme (pelve 0,53,
   peito ~0,26 m).
2. **Cabeça apoiada no chão:** centro a 0,053 m; `head` em `active_support` nas três amostras.
   Na BUBUROSTO o centro está a 0,13 m e a cabeça **não** apoia (folga ~3 cm, o alvo do item 3 do
   S25: "a 2-3 cm do chão, e não encostada"). O rosto virado de lado confere (`face_up` −0,06).
3. **Pernas assimétricas:** joelhos 88° vs 106° (18° de diferença; BUBUROSTO 97°/94°, 3°).
   `thigh_r` entra no apoio em t0/t2 e só `foot_l` apoia — a perna direita trabalha diferente da
   esquerda.
4. **Braços assimétricos:** ombros 93° vs −79° (BUBUROSTO ±131°/127°, simétricos). As palmas
   estão à frente ao lado da cabeça (264/282 mm em direção à cabeça, critério S25 > 200 mm ✓),
   mas a esquerda está 343 mm para o lado contra 195 mm da direita (a BUBUROSTO tem a mesma
   assimetria lateral, 371/−195 — esse traço é compartilhado, não específico da Burnice).

A pelve 0,53 m está 10 mm acima do teto absoluto da banda (0,52 m); escalada pela perna
(0,395 m × 1,069/0,846 ≈ 0,50 m) está ~30 mm acima do equivalente da BUBUROSTO. A mira está
certa (3,3°) — o problema da `prone` é postural, não de mira.

### 3.7 `stand_lean` (base 0, em pé inclinada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 1,018 m | 0,953 m |
| tronco (`trunk_up`) | 0,82 → **35°** | 0,95 → **18°** |
| peito (pitch) | 36° | 37° |
| quadril E/D | −16°/−16° | −24°/−23° |
| joelho E/D | 28°/28° | 34°/35° |
| cabeça (pitch) | 26° | 31° |
| `face_up` | −0,43 | −0,51 |
| apoios | `foot_l`, `foot_r` (estáveis) | idênticos |
| palmas (ref. peito, mm) | (238,−420,59) / (−239,−420,58) — ao lado do corpo | (213,−385,69) / (−210,−385,70) |
| tip–âncora | 41 mm | 41 mm |
| eixo×`inward` (osso) | **29,8°** | 6,2° |

**Lido:** o tronco está a **35°** (Burnice) e 18° (BUBUROSTO) contra **45–70°** do V1-C1
([ESTIMATIVA] ±5°). As duas erram; a Burnice está mais perto. O joelho (28°/34°) fica na faixa
do V1 (~15–30°, BUBUROSTO um pouco acima). **Não há pedido de braço para `stand_lean`**
(`gameplay.gd:1035-1038`: só lombar 16° + peito 18° + cabeça −6°) — as mãos ficam penduradas ao
lado do corpo, enquanto o V1 as tem **entrelaçadas entre os joelhos, encostadas na face interna
das coxas/joelhos** (§2.1). A mira: ver §5.

### 3.8 `chest_close` (base 3, frontal aproximada)

| grandeza | Burnice | BUBUROSTO |
|---|---|---|
| pelve_y | 1,019 m | 0,953 m |
| tronco (`trunk_up`) | 0,84 → 32° | 0,95 → 18° |
| peito (pitch) | 30° | 32° |
| quadril E/D | −16°/−16° | −24°/−24° |
| joelho E/D | 28°/27° | 34°/35° |
| ombro E/D | +44°/−48° | +62°/−62° |
| cotovelo E/D | −124°/+124° | −124°/+124° |
| cabeça (pitch) | 10° | 15° |
| palmas (ref. peito, mm) | (184,15,179) / (−180,27,179) | (150,29,158) / (−149,28,158) |
| tip–meio dos seios | **86 mm acima** | 68 mm acima |
| `auto_insert` | 0,0 | 0,0 |

**Lido:** o corpo é praticamente idêntico nas duas personagens (o `trunk_up` difere porque a pelve
da Burnice fica mais atrás: cabeça–pelve horizontal 0,327 m vs 0,136 m). Os braços são o pose C3
(`gameplay.gd:1041-1054`: `(10,128)`/swing 90): mãos a ~23 cm dos seios, cotovelos dobrados 124°.
O spec §0.4 diz que `chest_close` é **gesto de apresentação sobreposto a uma pose, não uma pose** —
e o V11 mostra o corpo **supino**, não em pé inclinado: o corpo em pé não tem referência de vídeo.
Sobre as mãos, ver §6/§8.7.

## 4. A mão que trava — o seguidor de alvo na oral / `low_front`

**O mecanismo.** A mão dela é a mão real dela (esqueleto), levada ao alvo por
`_follow_oral_grip` (`adult_interaction.gd:2588-2597`) → `core.apply_grip("palm_l", Vector3.ZERO, ponto, dt*0.5)`
(`GRIP_FOLLOW_GAIN` 0,5; `adult_interaction.gd:2561`). O alvo é `_oral_grip_point()` (:2576-2586):
pivô + 0,13 m à frente, interpolado para +0,088 m à frente quando `auto_hold` → 1. A força é
limitada por `settings.max_force[grupo]` em `apply_grip` (`rig/active/active_body.gd:530-560`):
palma (grupo 5) = **91** na Burnice (`rig/active/burnice_muscles.tres:8`), 68 na BUBUROSTO.
O comentário em `adult_interaction.gd:2547-2560` documenta o piso conhecido: na peça solta a palma
para a ~0,08–0,11 m do alvo — "o limite é o clamp, não o ganho".

**Medido (série temporal, palma E → alvo):**

| pose/personagem | assentamento | +2 s | +5 s | +10 s |
|---|---|---|---|---|
| `oral` / Burnice (boot limpo) | 281 mm | 272 mm | 164 mm | 62 mm |
| `oral` / Burnice (sequência) | 322 mm | 314 mm | 320 mm | **236 mm** |
| `oral` / BUBUROSTO | 138 mm | 61 mm | 73 mm | 80 mm |
| `low_front` / Burnice (boot limpo) | 176 mm | 174 mm | 174 mm | **121 mm** |
| `low_front` / Burnice (sequência) | 202 mm | 209 mm | 190 mm | 26 mm (mas `auto_hold` → 0) |
| `low_front` / BUBUROSTO | 166 mm | 146 mm | 144 mm | 167 mm (estagna) |

**Lido:**
1. **A convergência é lenta e variável entre execuções.** Na `oral` a mão leva > 10 s para chegar
   a 62 mm num boot e **trava a 236 mm** noutro (mesma sonda, mesma pose). Na `low_front` ela
   chega a 26 mm num boot e fica a 121 mm noutro. O dono vê a mão parada longe do alvo — é este
   comportamento: o grip não tem convergência garantida no tempo de uma sessão.
2. **O braço segura a mão no alto.** Na `oral` o pedido de braço é `arm_l=(150,120,0)`/swing 0
   (`gameplay.gd:880-900`, varredura O2): a palma fica **179 mm acima do peito**, com o cotovelo
   dobrado **−124°**, enquanto o alvo está **abaixo da boca** (alvo y 0,766–0,781 m; boca 0,845 m).
   A mão viaja de cima para baixo contra o pedido do braço; o grip (`max_force` 91) não vence o
   braço depressa. Na `low_front` não há pedido de braço — o grip sozinho dobra o ombro a −116°
   e o cotovelo a −110°.
3. **O piso do mecanismo é ~60–80 mm.** Mesmo quando converge, a palma para a 62–80 mm do alvo
   (BUBUROSTO oral: 61–80 mm estáveis; Burnice oral: 62 mm). O spec §2.21.3 já registra o problema
   ("a mão dela para na bochecha/cabelo e não chega à peça") e o V21 mostra o alvo: a mão **na**
   haste, junto à boca, punho frouxo, mantida sem bombear. A 62 mm a mão ainda não toca a haste.
4. **`auto_hold` não é a chegada da mão.** `hold_want` (`adult_interaction.gd:1979`) depende de
   proximidade da cabeça e calma (`near`, `calm`), não da mão: na `low_front` (sequência) a mão
   chegou a 26 mm aos +10 s **e o `auto_hold` cortou para 0** — o grip desligou com a mão no alvo.
   O `auto_hold` = 1,0 durante toda a série na `oral` (as duas execuções) e na `low_front` (boot limpo).
5. **As mãos do parceiro não travam — não têm física.** `hand_points()` devolve **0 em todas as
   poses** (`_presentation_hands` retorna `[]` sempre, `adult_interaction.gd:2484-2506`). As mãos
   flutuantes do parceiro só existem como **alvos calculados** das affordances (ver §6): são
   colocadas exatamente no ponto calculado, sem seguidor, sem clamp — não há "trava" nelas. A mão
   que trava é só a dela, no seguidor.

## 5. Mira do ponto de interação — o eixo está fora do canal

**O mecanismo.** `_place_attached` (`adult_interaction.gd:860-999`) mistura o `inward` anatômico
com a horizontal câmera→alvo: `approach = inward·w + horiz·(1−w)`. Os pesos
(`adult_interaction.gd:80,87,978`):
`APPROACH_INWARD_WEIGHT` 0,90 só vale em `prone` (qualquer personagem) e em `rear`/`stand_lean`
**só na BUBUROSTO**; na Burnice `rear`/`stand_lean` vale 0,45; `CHAIR_INWARD_WEIGHT` 0,15 na
`chair` (todas as personagens).

**Medido — ângulo eixo×`inward` (referencial do osso, estado assentado):**

| pose | Burnice | BUBUROSTO | peso `inward` |
|---|---|---|---|
| `prone` | **3,3°** | 6,3° | 0,90 |
| `rear` | **50,7°** | 4,9° | 0,45 / 0,90 |
| `stand_lean` | **29,8°** | 6,2° | 0,45 / 0,90 |
| `chair` | **48,9°** | 72,3° | 0,15 |
| `oral` (eixo×boca) | 13,8° | 10,5° | — |
| `low_front` (eixo×boca) | 12,2° | 22,4° | — |

**Lido:**
1. **`rear` e `chair` estão ~50° fora do canal na Burnice, em regime permanente.** Série temporal
   (sonda 3, `rear`): ~13,8–16,0° no primeiro ~1 s após o assentamento (hipótese não reproduzida
   pelo verificador — amostras precoces 32–34°), depois **50,7° estáveis até +5 s; em 1 de 3 boots
   caiu para ~17° aos +10 s com perda de apoios**, inalterados pela inserção manual máxima (50,7° engajada). `chair`: 48,6→50,8° em
   12 s (deriva lenta). A `CLIPPING_AUDIT.md` §1 mediu `rear` 19,4° na Burnice — consistente com a
   **janela transitória** do primeiro segundo (provável fim da rampa `rear_ramp`, `gameplay.gd:853`),
   não com o regime permanente. O conserto tem de ser validado com janela ≥ 10 s, não no 1º segundo.
2. **A causa é o peso, não a geometria da Burnice.** Com 0,90 a BUBUROSTO mede 4,9°/6,2° em
   `rear`/`stand_lean`; com 0,45 a Burnice mede 50,7°/29,8°. O `prone` (0,90 nas duas) mede 3,3°/6,3°.
   O peso 0,90 **não pode ser copiado** para a Burnice sem validação própria — é parâmetro de
   mecanismo, e a regra da casa proíbe copiar número de uma personagem para a outra; a Burnice
   precisa do próprio peso medido na malha dela (o 0,45 atual é o valor a substituir, com medição).
3. **`chair` é a pior mira nas duas personagens** (49°/72°) por causa do peso 0,15 — e a
   `CLIPPING_AUDIT.md` §2.3 já tinha medido o tubo da cavidade 45–65° fora do `inward` nela.
4. **A oral mira bem** (12–14° Burnice; 10–22° BUBUROSTO) — o problema da oral é a cabeça
   (§3.2) e a mão (§4), não a mira.
5. **Distância tip–âncora (regime):** `oral` 38–41 mm; `rear` 17–90 mm ciclando com o `auto_insert`
   (0→0,145, período ~7 s); `chair` 40–68 mm; `low_front` 44–48 mm; `prone` 6–85 mm ciclando
   (período ~4 s, longa permanência em 0); `stand_lean` 41–49 mm; `chest_close` 86 mm acima do
   meio dos seios (por desenho: `CHEST_TIP_UP` 0,08 × `leg`, `adult_interaction.gd:48,899`).
   Com inserção manual máxima o tip fica a **68 mm** da âncora em todas as vaginais
   (`INSERT_PAST` 0,068, `:101`) — a profundidade é um cap fixo, não anatômico (já registrado
   na `CLIPPING_AUDIT.md` §2.7).

## 6. Mãos de apresentação e affordances

- **Nenhuma mão de apresentação em nenhuma pose:** `hand_points()` = 0 em todas as 8 poses
  (as duas personagens). `_presentation_hands()` retorna `[]` sempre (`adult_interaction.gd:2484-2506`,
  com o histórico dos ramos removidos). As mãos flutuantes do parceiro do `prone`/`chest_close`
  (V4/V11) **não existem** por padrão — só como affordance ativa.
- **Affordances (alvos calculados, sem física):** com a forma ativa e `pull=1`, os alvos das mãos
  do parceiro ficam a distâncias exatas das âncoras, iguais nas duas personagens:
  F1 (`rear`/`chair`/`prone`/`stand_lean`) **109 mm** das âncoras das nádegas
  (`HIP_OPEN` 0,105 + `HIP_IN` 0,030, `affordances.gd:8-9,164-168`); F2 (`chest_close`)
  **63 mm** das âncoras dos seios (`CHEST_IN` 0,060 + `CHEST_SIDE` 0,020, `:10-11,170-174`);
  F3 (`oral`/`low_front`) **0 mm** da âncora oral (mão única do parceiro na boca, `:207`).
  São pontos, não corpos — não há o que "travar" aqui; o que pode estar errado é o ponto
  (ver §8.7: a F2 põe as mãos do parceiro nos seios, o que é correto no V11; a mão DELA nos
  seios é que não é).

## 7. Comparação com as referências

### 7.1 O que foi comparado (spec + frames extraídos)

| pose ROSE | referência usada | o que confere | o que difere (medido) |
|---|---|---|---|
| `prone` | V4 §2.4 + `v04_01s_e1-inicio-maos-quadril.png` | rosto de lado ✓; braços à frente ao lado da cabeça ✓ (> 200 mm em direção à cabeça); quadril como ponto mais alto ✓ | tronco 39° abaixo da horizontal vs horizontal; cabeça **apoiada** no chão (0,053 m, em `active_support`) vs cabeça erguida sem encostar; joelhos 88°/106° assimétricos; ombros 93°/−79° assimétricos |
| `rear` | V5 §2.5 (V5-C1, V5-C4) + V15 §2.15 + `v15_10s_de-costas-nuca.png` | joelhos no chão ✓; quadril como ponto mais alto ✓ | tronco 63–65° vs ~45° (V5-C1); mira 50,7° fora do canal; mãos no ar vs braços apoiados à frente (V15; no V5 as mãos são [NÃO OBSERVÁVEL] — convenção N6) |
| `oral` | V7 §2.7 + `v07_13s_entrada-da-mao-segura-haste.png`; V21 §2.21.3 | mira 13,8° ✓; ajoelhada ✓ | cabeça −60° (rosto para o teto) vs rosto de frente para o POV; mão a 62–236 mm do alvo vs mão **na** haste junto à boca (V21: punho frouxo, mantida) |
| `low_front` | V3 §2.3 | tronco ereto ✓; zona oral ✓ (D4) | **agachamento** (pés plantados, pelve 0,65 m) vs hipótese "joelhos no chão + tronco ereto"; tronco torce entre execuções (peito yaw −33°/−7°) |
| `stand_lean` | V1 §2.1 (V1-C1) + `v01_17s_r1-ciclo-traseiro-meio.png` | joelhos ~28° (faixa ~15–30°) ✓; pés plantados ✓ | tronco 35° vs 45–70°; **mãos ao lado do corpo** vs entrelaçadas entre os joelhos |
| `chest_close` | V11 §2.11.2/§2.11.3 + `v11_12-4s_titjob-com-maos.png` | haste na vertical entre os seios ✓ (decisão S25); mãos F2 do parceiro a 63 mm dos seios ✓ (V11 12,4–27,8 s) | corpo em pé inclinado vs corpo **supino** no V11 (a pose não tem referência corporal — §0.4: gesto sobreposto); **mãos DELA nos seios** (C3, a 23 cm) vs no V11 as mãos dela nunca participam — as mãos nos seios são as flutuantes do parceiro |
| `chair` | V17 §2.17 ("sentada ereta") — a mais próxima; V2 §2.2 é a variante depreciada | tronco ereto ✓ ("sentada ereta") | coxas juntas vs afastadas; sem mãos do parceiro nos quadris (F1 vai para as nádegas); mira 48,9°; "inclinada" sem inclinação no corpo |
| `free` | — (sem referência) | — | torção do tronco superior (ver §3.1) |

### 7.2 O que NÃO foi comparado — e por quê

- **Cenas do amplected (`.blend`): não abertas.** Não há binário do Blender neste ambiente
  (`which blender` vazio; busca em `/` sem resultado) e só **418 MB de RAM livre** (8 GB total)
  para arquivos de 150–572 MB (`burnice_blow.blend` 446 MB, `burnice_burnice.blend` 572 MB,
  `yuri_backshots.blend` 311 MB, `burnice_ceasar.blend` 474 MB, `burnice_lucy.blend` 453 MB,
  `yuri_backshots_alt.blend` 478 MB). O Blender já foi OOM-killed duas vezes numa auditoria
  anterior — abrir um arquivo aqui repetiria o limite. **Não invento número de `.blend`.**
  Reutilizo o que a `CLIPPING_AUDIT.md` §4.1 já estabeleceu em `yuri_backshots.blend`
  (tip dentro do volume fechado, sem abertura modelada — 78 arestas de borda, maior loop o aro
  do pescoço; a fonte intersecciona e esconde pela fenda) e o §4.2 (`burnice_blow.blend` não
  medido — engajamento não capturado). **Nenhum mapeamento vídeo↔amplected é afirmado** —
  não foi validado pelo dono.
- **Visual no S25:** nada aqui é aprovação no aparelho. Todos os números são headless.
- **Geometria do assento da `chair` vs. perna:** não medido (o topo do assento é
  `$Ground + 0,55·leg`, `gameplay.gd:417` — não conferi a altura efetiva contra o joelho medido).

## 8. Defeitos priorizados

### P0 — corrigir primeiro

**D1. `prone` toda errada (postura).** Tronco −0,63 (fora da banda −0,55..−0,10); cabeça apoiada
no chão (0,053 m, `head` em `active_support`); joelhos 88°/106°; ombros 93°/−79°.
*Causa provável:* o pedido de bruços (`gameplay.gd:735-760`: lombar 26°/peito 29° no limite da
banda, `swing` 150°, cabeça (28°,40°)) + o `fit` de bruços (`gameplay.gd:953-975`: a altura da
pelve segue as pernas) foram autorados para a geometria da BUBUROSTO (perna 0,846 m, D1);
na Burnice (perna 1,069 m) o mesmo pedido assenta mais íngreme, com a cabeça no chão e as
pernas/braços assimétricos.
*O conserto precisa mudar:* re-ajustar o pedido de bruços e o `fit` para a perna da Burnice
(pelve, inclinação do tronco e altura da cabeça — cabeça a ~3 cm do chão, sem apoiar, como na
BUBUROSTO), e simetrizar joelhos/ombros; validar contra a banda postural **e** contra o V4
(tronco horizontal, peito apoiado). Não é remodelagem de proporções.

**D2. A mão dela trava ao pegar no alvo (`oral`/`low_front`).** Convergência lenta e variável:
`oral` 62 mm num boot, 236 mm noutro aos +10 s; `low_front` 121 mm num boot, 26 mm noutro
(com `auto_hold` cortado). Piso do mecanismo ~60–80 mm — a mão nunca toca a haste.
*Causa provável:* o pedido de braço segura a mão no alto (`oral`: `arm_l=(150,120,0)`,
`gameplay.gd:880-900` — palma 179 mm acima do peito, cotovelo −124°) enquanto o alvo está
abaixo da boca; o grip (`apply_grip`, `rig/active/active_body.gd:530-560`, `max_force` 91 na
palma) não vence o braço no tempo de uma sessão; e `hold_want` (`adult_interaction.gd:1979`)
é gated na cabeça, não na mão.
*O conserto precisa mudar:* baixar o pedido de braço da `oral` para o alvo (a mão tem de chegar
**na** haste junto à boca, como no V21), e/ou subir a autoridade do grip no caminho oral, e
gatar o `auto_hold` também na chegada da mão; validar com série temporal (palma→alvo ≤ ~80 mm
em ≤ 5 s, nas duas execuções). Não subir `max_force` sem medir — é decisão de física.

**D3. Mira do ponto de interação fora do canal (`rear` 50,7°, `chair` 48,9°, `stand_lean` 29,8°).**
*Causa provável:* os pesos de mistura em `_place_attached` (`adult_interaction.gd:80,87,978`):
0,45 na Burnice em `rear`/`stand_lean` (0,90 só na BUBUROSTO e no `prone`), 0,15 na `chair`.
*Causa confirmada pelo contraste:* com 0,90 a BUBUROSTO mede 4,9°/6,2°; com 0,45 a Burnice mede
50,7°/29,8°; `prone` (0,90 nas duas) mede 3,3°/6,3°.
*O conserto precisa mudar:* autorar o peso `inward` da Burnice por pose, medido na malha dela
(nunca copiar o 0,90 da BUBUROSTO), até o eixo ficar a poucos graus do `inward` em regime
permanente (janela ≥ 10 s — não no 1º segundo, ver §5.1); re-medir depois do trabalho de
contato/abertura, que mexe no canal.

### P1 — poses que não parecem naturais

**D4. `rear`: tronco 63–65° vs ~45° (V5-C1).** Mesmo pedido nas duas personagens
(`gameplay.gd:835-870`); na Burnice assenta 18–20° além (BUBUROSTO 47°). *Conserto:* reduzir o
pedido de inclinação da `rear` na Burnice (pelve/lombar/peito) e/ou o `fit` de ajoelhar, até o
tronco assentar a ~45°; validar que a oscilação lenta não volta a crescer (a R6 já registrou
oscilação até ~53°).

**D5. `stand_lean`: tronco 35° vs 45–70° (V1-C1), sem as mãos entre os joelhos.** Não há pedido
de braço para a pose (`gameplay.gd:1035-1038` — só lombar/peito/cabeça). *Conserto:* subir a
inclinação do tronco para a faixa 45–70° e autorar os braços (mãos entrelaçadas entre os joelhos,
na face interna das coxas), como no V1; validar que os pés continuam plantados.

**D6. `low_front`: agachamento em vez de ajoelhada.** Base 2 (`sex_positions.gd:50`;
`gameplay.gd:1006` baixa o corpo 0,27·`leg` = agachar) contra a hipótese "joelhos no chão +
tronco ereto" (V3 §2.3). *Conserto:* decidir com o dono — ou levar a `low_front` para a base de
ajoelhar (6, como a `oral`), ou registrar o agachamento como a convenção de produto e corrigir o
spec. Além disso, a torção do tronco varia entre execuções (peito yaw −33°/−7°) — estabilizar.

**D7. `chest_close`: as mãos DELA nos seios.** O pose C3 (`gameplay.gd:1041-1054`) põe as mãos
dela a 23 cm dos seios (piso do mecanismo: o ombro está 15 cm para o lado e a direção do braço
sempre aponta para fora — o comentário no código diz isso). No V11 as mãos dela **nunca**
participam — as mãos nos seios são as **flutuantes do parceiro** (12,4–27,8 s). O comentário
"as maos dela nos seios (V11, titjob)" (`gameplay.gd:1041`) atribui ao V11 o que o V11 não
mostra. *Conserto:* decidir com o dono — ou as mãos dela saem dos seios (V11: braço direito
levantado ao lado da cabeça, esquerdo ao lado do corpo) e a pressão fica com as mãos F2 do
parceiro, ou as mãos dela passam a alcançar de fato os seios (o que exige vencer o piso de 23 cm).

**D8. `chair`: "inclinada" sem inclinação + mira 48,9°.** Tronco ereto nas duas personagens; não
há pedido de inclinação para a base 1. *Conserto:* decidir com o dono o que "inclinada" significa
no corpo (a referência mais próxima, V17, é "sentada ereta") — ou autorar a inclinação, ou
renomear/registrar como sentada ereta; e corrigir a mira (D3, peso 0,15).

**D9. `oral`: cabeça a −60° (rosto para o teto).** Pedido −30° (`gameplay.gd:880-884`) já acima
do limite de 28° (`rig/character_profile.gd:73`); medido −50°/−60° na Burnice vs +19° na
BUBUROSTO. *Conserto:* investigar por que a cabeça da Burnice ultrapassa o pedido em 2×
(os grips `_auto_head` (`adult_interaction.gd:1984-2000`) e `_lean` (`:1855`) puxam a cabeça para o alvo)
e trazer o rosto para a frente, para o POV, como no V7.

### P2 — registrar e acompanhar

**D10. `free`: torção do tronco superior em repouso** (cabeça yaw 23°/roll −30° na Burnice;
presente nas duas personagens, com a referência do solver simétrica). Causa não isolada.
*Conserto:* isolar (spawn, tecido, `observation.gd:159-170` — o olhar lateral é só ±3 cm, não
explica 30°) antes de mexer no repouso.

**D11. Apoios de ajoelhar marginais.** Em `oral` o conjunto completo só monta ~2 s depois do
assentamento; em `rear` `shin_l`/`thigh_l` entram e saem; na BUBUROSTO o `rear` é estável mas
parcial (`[shin_l, foot_r]`). *Conserto:* medir os apoios numa janela de 10 s (não num instante)
quando mexer no `fit` de piso.

**D12. Contaminação por ordem de transição.** Na sonda 1, `prone`→`stand_lean` deixou o corpo em
estado de recuperação (4) com joelhos 55°/8°; em boot limpo o `stand_lean` é simétrico (28°/28°).
O latch de chão não se quebra na saída (`gameplay.gd:1114-1126`). *Conserto:* validar cada pose
em boot limpo **e** após cada transição de chegada, e limpar o residual de recuperação na troca
(`_apply_position` já chama `clear_pose_residual`/`_resolve_reset`, `gameplay.gd:261-300` —
verificar se cobre o latch).

## 9. O que não foi medido

- Visual no S25 (nenhum número aqui é aprovação no aparelho).
- Poses dos ossos nos `.blend` do amplected (sem Blender no ambiente; §7.2).
- Atrito por local (não existe no código; protocolo na `CLIPPING_AUDIT.md` §6.2).
- Custo de runtime de qualquer conserto (o portão G6 continua valendo).
- Geometria do assento da `chair` vs. perna; vão labial em mm direto (a boca da Burnice não
  tem morph — `CLIPPING_AUDIT.md` §2.5).
- A causa isolada da torção do `free` (D10) e da variabilidade run-to-run do grip (D2) —
  as duas precisam de sonda dedicada (série temporal com mais repetições).

## 10. Sondas e reprodutibilidade

- `/tmp/pose_audit_probe.gd` — 8 poses em sequência (contaminada por ordem; útil para o D12).
- `/tmp/pose_audit_probe2.gd` — uma pose por processo: `-s /tmp/pose_audit_probe2.gd -- <pose> [burnice|buburosto]`.
- `/tmp/pose_audit_probe3.gd` — série temporal 10 s + inserção manual máxima + referência vs. físico.
- Logs: `/tmp/pose_audit_run1.log`, `/tmp/pose_audit_<pose>.log`,
  `/tmp/pose_audit_bubu_<pose>.log`, `/tmp/pose_audit3_<pose>.log`.
- Artefato da sonda 1: a chamada de affordance F2 em `chest_close` falhou uma vez com
  `Invalid access to property 'affordances' on a previously freed object` — **artefato da sonda,
  não defeito do jogo**: a sonda 2 reproduziu as mãos F2 limpas nas duas personagens (63 mm).

## Apêndice — onde mora cada número

- Poses e bases: `gameplay/sex_positions.gd:13-54` (`POSITIONS`), `:56` (`ORDER` jogável sem
  `chair_lean`/`surface`, depreciadas).
- Pedidos de pose: `gameplay/gameplay.gd:698-760` (ramo de piso: ajoelhar/bruços),
  `:832-848` (`rear`), `:888-897` (`oral`), `:1006-1085` (`adjust_reference`: base 2/3,
  `rear`, `oral`, `stand_lean`, `chest_close`), `:950-975` (`fit_floor_reference`).
- Mira da peça: `gameplay/adult_interaction.gd:80,87,860-999` (`_place_attached`),
  `:1402-1440` (`_zone`/`inward`), `:101` (`INSERT_PAST`).
- Mão seguidora: `gameplay/adult_interaction.gd:2547-2597` (ganho, alvo, dedos),
  `:1979-1980` (`hold_want`/`auto_hold`), `:1981,1984,1988-2000` (`_auto_head`),
  `rig/active/active_body.gd:530-560` (`apply_grip`), `rig/active/burnice_muscles.tres:8`
  (`max_force` palma 91), `rig/active/muscle_profile.gd:4` (grupos).
- Mãos de apresentação/affordances: `gameplay/adult_interaction.gd:2484-2506`
  (`_presentation_hands` → `[]`), `gameplay/affordances.gd:10-13,164-206` (alvos F1/F2/F3).
- Troca de pose: `gameplay/gameplay.gd:220-288` (`select_position`/`_apply_position`/fade),
  `:1114-1126` (latch de chão).
- Referências: `phase-2-2/VIDEO_REPRODUCTION_SPEC.md` §0.4, §2.1 (V1-C1), §2.3 (V3),
  §2.4 (V4), §2.5 (V5-C1/C4), §2.7 (V7), §2.11 (V11), §2.15 (V15), §2.17 (V17), §2.21 (V21);
  `phase-2-2/reference-frames/` (v01, v04, v07, v11, v15, v17, v21).
