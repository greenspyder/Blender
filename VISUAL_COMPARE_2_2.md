# Comparação visual quadro a quadro — ROSE 1.4.10, Fase 2.2

**Data:** 2026-12-07 · **Tipo:** medição (não houve mudança de código; nada commitado)
**Bases:** renders da estação em `6b8bff1` + re-renders da oral/low_front em `098a8c1`
**Referências:** 10 frames em `visual-compare/frames/` (ver `MANIFEST.md`) ·
**Spec:** `VIDEO_REPRODUCTION_SPEC.md` (§2.2–§2.5, §2.7, §2.11, §2.15, §2.6.3)

## 1. Método

Cada par foi comparado por leitura direta das imagens (render à esquerda,
referência à direita nos composites) cruzada com os números dos arquivos
`<pose>.txt` ao lado de cada render (FOV, zoom, olho, alvo, `trunk_up`,
`pelvis_y`, `hands_probe`) e com as medidas do spec. Nenhum número foi
inventado: os valores de câmera e de tronco são os dos `.txt` (com a
distância olho–alvo e a altura de quadro calculadas a partir deles); as
frações de quadro e as leituras de pose são **estimativas visuais** e estão
marcadas como tal. Uma tentativa de medir frações por segmentação automática
de cor (PIL) foi descartada — o piso cinza e os realces de pele confundem o
segmentador e os bboxes saíram incoerentes (ex.: "peça" detectada onde só há
pele); as frações citadas abaixo são, portanto, leitura visual, não saída de
algoritmo.

**Como ler os deltas de tronco:** `trunk_up` é a componente vertical do eixo
"dorso" do tronco. Converte-se em ângulo da vertical por
`acos(trunk_up)`: 0° = tronco ereto (dorso para cima na vertical), 90° =
tronco horizontal, 180° = de cabeça para baixo. Para o prone, `trunk_up`
negativo significa o dorso apontando para baixo — tronco além da horizontal,
cabeça abaixo da pelve. **Altura de quadro no plano do alvo** =
`2 · d · tan(FOV/2)`, com `d` = distância olho–alvo: é quanto do mundo cabe
na vertical do quadro na profundidade do corpo.

**Composites (render vs. referência, esquerda → direita):**
`visual-compare/side-by-side/` — 16 arquivos, um por par (rótulo queimado
no topo de cada metade):

| Composite | Par |
|---|---|
| [oral_098a8c1_vs_v3.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_098a8c1_vs_v3.png) | oral 098a8c1 × V3 28 s |
| [oral_098a8c1_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_098a8c1_vs_v7.png) | oral 098a8c1 × V7 45 s |
| [oral_pre_r2_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_pre_r2_vs_v7.png) | oral pré-R2 (2 mãos) × V7 45 s — antes/depois |
| [low_front_098a8c1_vs_v3.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/low_front_098a8c1_vs_v3.png) | low_front 098a8c1 × V3 28 s |
| [low_front_098a8c1_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/low_front_098a8c1_vs_v7.png) | low_front 098a8c1 × V7 45 s |
| [rear_vs_v5.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/rear_vs_v5.png) | rear 6b8bff1 × V5 40 s |
| [rear_wide_vs_v15.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/rear_wide_vs_v15.png) | rear_wide 6b8bff1 × V15 43 s |
| [prone_vs_v4.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/prone_vs_v4.png) | prone 6b8bff1 × V4 10 s |
| [prone_wide_vs_v4.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/prone_wide_vs_v4.png) | prone_wide 6b8bff1 × V4 14 s |
| [chair_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_vs_v2.png) | chair 6b8bff1 × V2 2 s |
| [chair_wide_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_wide_vs_v2.png) | chair_wide 6b8bff1 × V2 8 s |
| [chair_lean_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_lean_vs_v2.png) | chair_lean 6b8bff1 × V2 8 s |
| [chair_lean_wide_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_lean_wide_vs_v2.png) | chair_lean_wide 6b8bff1 × V2 2 s |
| [chest_close_vs_v11.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chest_close_vs_v11.png) | chest_close 6b8bff1 × V11 20 s |
| [stand_lean_vs_v5.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/stand_lean_vs_v5.png) | stand_lean 6b8bff1 × V5 40 s (alvo: spec §2.6.3) |
| [stand_lean_wide_vs_v15.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/stand_lean_wide_vs_v15.png) | stand_lean_wide 6b8bff1 × V15 43 s |

**Renders usados:** oral/low_front em `098a8c1` (1 mão); todas as demais
poses em `6b8bff1` (não mudaram na rodada 2). `oral_pre_r2.png` é a versão
pré-rodada-2 (2 mãos) e só aparece como antes/depois.

## 2. Tabela de câmera por pose — em destaque (insumo da rodada 3)

Valores da estação tirados dos `.txt`; distância olho–alvo e altura de
quadro calculadas (`2·d·tan(FOV/2)`). "Vídeo" é o valor correspondente
implícito no enquadramento da referência (estimativa, salvo indicação).

| Pose (estação) | FOV | Zoom | Olho–alvo | Yaw / pitch | Altura de quadro no alvo | Plano aberto (wide) | Vídeo correspondente |
|---|---|---|---|---|---|---|---|
| **oral** 098a8c1 | 71,37° | 0,62 | **0,401 m** | 0° / 0° | 0,576 m | — (offset 0) | V7 close do rosto ≈ distância curta, mas com o rosto para a câmera; V3 M2 plano médio ≈ 0,6–0,9 m equiv. |
| **low_front** 098a8c1 | 51,65° | 0,92 | 0,747 m | 0° / 0° | 0,723 m | — (offset 0) | V3 M2 plano médio (rosto + tronco) — a estação mais próxima da referência em distância |
| **rear** 6b8bff1 | **33,06°** | **1,50** | 0,748 m | 0° / 0° | **0,444 m** | 2,287 m / FOV 55° / 2,381 m | V5 close traseiro com cabeça+quadril+peça (~0,95 m de extensão vertical) → exige **FOV ≈ 65° a 0,75 m, ou ≈ 1,60 m a FOV 33°**; V15 plano aberto ≈ 1,5–2,0 m / FOV ~50–55° |
| **prone** 6b8bff1 | 42,33° | 1,15 | 0,732 m | 14° / 15° | 0,567 m | 1,023 m / FOV 55° / 1,065 m | V4 corpo inteiro horizontal (~1,5 m) → exige **≈ 1,4 m a FOV 42°, ou FOV ≈ 75° a 0,73 m** |
| **chair** 6b8bff1 | 45,96° | 1,05 | 0,745 m | 14° / 8° | 0,632 m | 1,525 m / FOV 55° / 1,587 m | V2 corpo inteiro traseira 3/4 (~0,9 m vertical) → exige ≈ 1,05 m ou FOV ≈ 63° |
| **chair_lean** 6b8bff1 | 45,96° | 1,05 | 0,721 m | 14° / 8° | 0,612 m | 1,526 m / FOV 55° / 1,589 m | idem V2 |
| **chest_close** 6b8bff1 | 63,46° | 0,72 | 0,720 m | 0° / **25°** | 0,890 m | — (sem wide) | V11 rosto-à-cintura fixo, supina; a estação tem a maior altura de quadro — extensão adequada, o problema é a geometria peça–corpo |
| **stand_lean** 6b8bff1 | 42,33° | 1,15 | 0,745 m | 0° / 0° | 0,577 m | 2,583 m / FOV 55° / 2,689 m | V5/V6-C plano com rosto virado + corpo; wide a 2,58 m deixa o corpo com ~12% da largura do quadro (estimativa visual) — longe demais |

**Leituras da tabela:**

- **O olho da oral está a 0,401 m — ~46% mais perto que qualquer outra
  estação (0,72–0,75 m) e com o maior FOV (71,37°).** É a medida do ponto
  (2) do S25 do ZIP `098a8c1`: primeira pessoa com zoom muito alto. Nenhuma
  outra pose tem o olho a menos de 0,72 m.
- **O rear tem o FOV mais estreito (33,06°) e o zoom mais alto (1,50), com a
  menor altura de quadro (0,444 m).** É por isso que a cabeça some do quadro
  no rear — não é pose, é ótica: cabeça + pelve + peça (~0,95 m) não cabem
  em 0,444 m.
- **A cabeça está fora do quadro em 6 das 8 estações** (rear, prone, chair,
  chair_lean, chest_close, stand_lean); só oral e low_front mostram a
  cabeça. Em todas as referências o rosto é o conteúdo principal (V3/V7:
  rosto preenche o quadro; V5/V15: rosto virado no topo; V4: rosto virado
  de lado; V2: rosto virado por cima do ombro; V11: rosto no topo).
- **Os wides oscilam entre dois extremos:** rear_wide (2,29 m) e
  stand_lean_wide (2,58 m) deixam o corpo pequeno no vazio; prone_wide
  (1,02 m) ainda é curto para um corpo de ~1,5 m (altura de quadro 1,065 m).
  Só chair_wide (1,53 m) enquadra o corpo inteiro com folga razoável.
- **Peça no centro da tela (ponto 3 do S25):** nas estações de close a peça
  está no centro do quadro — oral: eixo em x ≈ 0,54, base no terço inferior
  central; chest_close: disco da base em (x ≈ 0,42, y ≈ 0,42), perto do
  centro do quadro (estimativas visuais). Nos planos abertos ocorre o
  defeito oposto: **a peça é invisível em rear_wide, prone_wide, chair_wide
  e stand_lean_wide** (oculta pelo corpo ou fora do quadro). Ou seja, a
  câmera solta não tem uma posição definida para a peça: no close ela é o
  centro, no aberto ela some. A correção precisa definir a posição da peça
  no quadro por pose (ex.: centro inferior em primeiro plano no rear, como
  V5/V15; entre os seios no chest_close, como V11), não só "remover o zoom".

## 3. Oral — `oral_098a8c1.png` × V3 28 s e V7 45 s

Composites:
[oral_098a8c1_vs_v3.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_098a8c1_vs_v3.png),
[oral_098a8c1_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_098a8c1_vs_v7.png),
antes/depois:
[oral_pre_r2_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/oral_pre_r2_vs_v7.png)

| # | Medida | Render (098a8c1) | Referência | Delta |
|---|---|---|---|---|
| O1 | Câmera | FOV 71,37°, zoom 0,62, olho–alvo 0,401 m | V3 M2 plano médio; V7 close do rosto | Olho ~46% mais perto que as demais estações — quantifica o "zoom alto em 1ª pessoa" do S25 |
| O2 | Tronco | `trunk_up` 0,9578 → 16,7° da vertical; pelve_y 0,530 | V3/V7: tronco ereto ou levemente inclinado para a frente (§2.3.1, §2.7.1) | **Conforme** — o tronco não é o problema |
| O3 | Rosto | **Invisível** — cabeça abaixada; só cabelo/topo da cabeça e o nariz de perfil para baixo | V3: rosto preenche ~55% da largura, olhos para a câmera, boca em "o"; V7: rosto preenche quase todo o quadro, olhos bem abertos para a câmera | **Gap maior da oral.** Os dois vídeos têm o olhar para a câmera como canal principal; o render não mostra o rosto. É pose (pitch da cabeça), não câmera |
| O4 | Mão na peça | 1 mão em `hand_points` (grip L, id −40, curl 0,82) — **não visível no quadro**, oculta atrás da cabeça/haste (registro do `.txt`); a mão visível levantada ao lado da cabeça é anatômica (com antebraço), dedos estendidos | V7: mão segurando a haste abaixo da boca, 3 dedos + unhas roxas, pegada contínua de s 13 a s 66 (§2.7.4); V3: mãos fora de quadro na oral, pressionando os seios no modo B | O grip existe nos dados mas **não lê no quadro** — confirma o ponto (1) do S25: o conserto é fazer o grip L ler como a mão dela (braço conectado), não remover a mão dela. A mão levantada de dedos abertos lê como aceno, não como pegada |
| O5 | Peça | Vertical, eixo em x ≈ 0,54, da boca (y ≈ 0,55) à base em primeiro plano (y ≈ 0,65–0,93); base bulbosa grande pela proximidade do POV | V7: peça vertical, mão na haste, boca na ponta; V3: ponta entre os seios no modo B | Eixo vertical conforme; o contato boca–ponta **não é legível** — a ponta some atrás da cabeça abaixada |
| O6 | Enquadramento | Plano médio cabeça–cintura, corpo em 3/4 | V3 M2: rosto + tronco + seios; V7: close do rosto | Extensão intermediária, mas sem o rosto o quadro não é nem um nem outro |

**Antes/depois (rodada 2):** em `oral_pre_r2.png` havia 2 mãos — o grip L +
o rest R (id −41, curl 0,30) espalmado **na bochecha**, lendo como "mão na
cara". Em `098a8c1` a mão da bochecha **sumiu (confirmado visualmente)**;
ficou só o braço anatômico levantado + o grip L oculto. A remoção do rest R
funcionou; o que falta é o grip aparecer.

**V10:** não há render de oral em perfil no jogo — o quadro `v10_oral_80s`
(perfil, peça horizontal entrando pela direita, §2.10.2) não tem par. A oral
do jogo só existe frontal; o perfil fica sem comparação.

## 4. Low_front — `low_front_098a8c1.png` × V3 28 s e V7 45 s

Composites:
[low_front_098a8c1_vs_v3.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/low_front_098a8c1_vs_v3.png),
[low_front_098a8c1_vs_v7.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/low_front_098a8c1_vs_v7.png)

| # | Medida | Render (098a8c1) | Referência | Delta |
|---|---|---|---|---|
| L1 | Câmera | FOV 51,65°, zoom 0,92, olho–alvo 0,747 m, altura de quadro 0,723 m | V3 M2 plano médio | **A estação mais próxima da referência em distância** — a câmera não é o problema aqui |
| L2 | Tronco | `trunk_up` 0,9636 → 15,5° da vertical; pelve_y 0,656 | V3/V7: ereto / levemente inclinado | **Conforme** |
| L3 | Rosto | Visível, olhos semicerrados olhando **para baixo**; rosto ocupa ~1/4 da altura do quadro (estimativa visual) | V3: rosto ~1/2 da altura, olhos na câmera; V7: rosto preenche o quadro, olhos bem abertos na câmera | Rosto presente mas sem o contato visual — o olhar para a câmera (canal principal de V3/V7) está ausente |
| L4 | Mão na peça | 1 mão em `hand_points` (grip L, id −40, curl 0,82) — **0 visível**, oculta atrás da cabeça (registro do `.txt`) | V7: mão na haste, visível em todos os planos de rosto de s 13 a s 66 | Mesmo gap da oral: o grip não lê no quadro |
| L5 | Peça | Vertical à frente do peito, ponta junto à boca, eixo em x ≈ 0,45 | V7: peça vertical com a mão; V3: ponta entre os seios (modo B) | Eixo conforme; o contato não é legível — a peça lê como "em pé diante do peito", não "na boca" |
| L6 | Braços | Pendurados ao lado do corpo, retos | V3: mãos pressionam os seios (modo B) ou fora de quadro; V7: uma mão na peça, outra fora de quadro | Braços pendurados leem como ociosos; nenhuma das duas gramáticas de mão dos vídeos está presente |
| L7 | Enquadramento | Plano médio cabeça–quadris (umbigo visível) | V3 M2: rosto + tronco; V7: close do rosto | Mostra mais corpo e menos rosto que as referências |

**Veredicto:** low_front é o melhor enquadramento de oral do jogo (rosto
visível, distância sã), mas ainda falta a gramática central — olhos na
câmera + mão visível na peça.

## 5. Rear — `rear.png` × V5 40 s; `rear_wide.png` × V15 43 s

Composites:
[rear_vs_v5.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/rear_vs_v5.png),
[rear_wide_vs_v15.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/rear_wide_vs_v15.png)

**Alvo do olhar para trás: V15 (~135°, cabeça+tronco, rosto em 3/4), por
decisão de Lucas. O V5 (~180°) fica como o bloqueado por R0, não como alvo.**

| # | Medida | Render (6b8bff1) | Referência | Delta |
|---|---|---|---|---|
| R1 | Câmera (estação) | FOV 33,06°, zoom 1,50, olho–alvo 0,748 m, altura de quadro **0,444 m** | V5 close traseiro: nádegas (~0,66 da largura, est. visual) + rosto virado no topo + peça em 1º plano + laboratório ao fundo | Cabeça fora do quadro; só nádegas + braços. Para caber cabeça+pelve+peça (~0,95 m): **FOV ≈ 65° a 0,75 m, ou ≈ 1,60 m a FOV 33°** |
| R2 | Tronco | `trunk_up` 0,6884 → **46,5° da vertical**; pelve_y 0,509 | V5-C1: tronco ~45° da vertical (§2.5.1, §2.5.9) | **Conforme — o único ângulo de tronco que bate com o spec** (delta ~1,5°) |
| R3 | Cabeça / olhar | Estação: fora do quadro. Wide: **curvada para baixo (nuca)**, yaw cabeça-vs-pelve ~0° (estimativa visual) | V15-C5 (alvo): yaw ~120–150°, central ~135°, cabeça+tronco, rosto em 3/4; V5: ~180° (bloqueado por R0, ~128° de cadeia) | **Gap de ~135° de yaw** a construir (tronco ~30–45° + cabeça ~70–90°, §2.15.5). Gap confirmado, não refutado |
| R4 | Braços/mãos | Pendurados ao lado das coxas, mãos junto às coxas (estação e wide) | V5: dobrados à frente do tronco, fora de quadro (§2.5.1, N6); V15: apoiados na cama à frente (§2.15.1) | **N6 parcial confirmado** — braços pendurados, não dobrados/apoiados à frente |
| R5 | Peça | **Invisível** na estação e no wide — oculta pelas nádegas neste ângulo | V5: peça vertical em 1º plano, centro inferior; V15: peça + pernas do parceiro em 1º plano embaixo | A peça — a âncora da interação — não aparece em nenhum render de rear |
| R6 | Pernas/apoios | Wide lê como **em pé curvada**: pernas retas para baixo, pés na borda inferior; joelhos apoiados e mãos no chão não são legíveis | V5: quatro apoios, joelhos apoiados (V5-C4); V15: debruçada sobre a cama, nádegas para a câmera | A pose lê como "em pé inclinada", não "quatro apoios" — apoio de joelhos/mãos não se distingue |
| R7 | Câmera (wide) | Olho 2,287 m, FOV 55°, altura de quadro 2,381 m; corpo ocupa ~1/3 da largura e ~70% da altura (est. visual) | V15: nádegas nos 2/3 inferiores (~0,48 da largura), cabeça/ombros no alto (y 0,02–0,30), quarto legível | Distância na faixa do V15, mas o corpo fica pequeno e o fundo é vazio escuro (ver §9) |
| R8 | Proporções | Não mensurável nestes quadros | P-1 (§2.5.10): cada nádega = 0,50 do quadril; V15 confirma 0,46–0,51 | **Não afirmar**: as nádegas dominam o quadro no rear por causa do zoom (FOV 33°), não por medida anatômica. O P-1 exige medição na malha, fora desta comparação |

**Veredicto:** o tronco está certo (46,5° vs ~45°), todo o resto do rear
está por fazer no quadro: câmera, olhar, braços, peça visível e apoios.

## 6. Prone — `prone.png` e `prone_wide.png` × V4 10 s e 14 s

Composites:
[prone_vs_v4.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/prone_vs_v4.png),
[prone_wide_vs_v4.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/prone_wide_vs_v4.png)

| # | Medida | Render (6b8bff1) | Referência | Delta |
|---|---|---|---|---|
| P1 | Câmera (estação) | FOV 42,33°, zoom 1,15, olho–alvo 0,732 m, yaw 14°, pitch 15°, altura de quadro 0,567 m | V4: fixa, lateral-traseira, levemente elevada, corpo inteiro horizontal ocupando ~90% da largura (§2.4.8) | **O quadro da estação é ilegível**: close extremo de um membro/tronco em diagonal, cabeça fora (só cabelo no canto inferior direito). Não se lê pose alguma |
| P2 | Tronco | `trunk_up` **−0,5324** → dorso 32° além da horizontal, cabeça abaixo da pelve; pelve_y 0,397 | V4-C1: tronco horizontal **±10°** do plano da cama (§2.4.9) | **Gap confirmado** (número + imagem): no wide o tronco é uma rampa íngreme de ~25–30° no quadro (est. visual), cabeça embaixo à esquerda, pelve alta à direita |
| P3 | Cabeça | Wide: pendurada para baixo, rosto não visível de lado; não toca o chão de lado | V4: rosto virado de lado, olhando para a câmera/esquerda, cabeça na cama (§2.4.1); peito apoiado | A cabeça não está "deitada no chão virada de lado" — está pendurada abaixo da linha do tronco. O contato cabeça–chão (mín. 0,000 m, medido no programa de correção) existe nos números, mas **a geometria no quadro lê como cabeça pendurada, não deitada** |
| P4 | Braços | Wide: um braço estendido à frente, mão espalmada no chão; **uma mão espalmada sobre o quadril/nádega** | V4: braços estendidos à frente junto à cabeça, mãos no lençol (§2.4.1); mãos do parceiro (tom mais escuro) segurando o quadril ~1–24 s (§2.4.4) | O braço à frente **confere** com V4. A mão sobre o quadril **não está identificada**: não há `.txt` de mãos para prone — verificar se é mão dela, apresentação ou parceiro (ver §10) |
| P5 | Mãos do parceiro | Não se distinguem mãos do parceiro segurando o quadril como no V4 | V4-C7: pegada contínua que acompanha a pelve | Ausência visual (ressalvada pelo item P4) |
| P6 | Peça | Invisível na estação e no wide | V4: peça horizontal por trás, visível entrando (mosaico), ciclo ~1,5 Hz sem perda de contato (V4-C6) | Peça fora do quadro/oculta nos dois enquadramentos |
| P7 | Apoios | Wide: pelve é o ponto mais alto; joelhos dobrados, canelas para trás no chão — o apoio de joelhos (D1) lê no wide | V4: quadril ponto mais alto; peito apoiado; joelhos na cama; coxas em ângulo acentuado (§2.4.1) | **Parcialmente conforme**: pelve alta + joelhos dobrados presentes; peito apoiado não é legível (tronco em rampa, não horizontal) |
| P8 | Câmera (wide) | Olho 1,023 m, FOV 55°, altura de quadro 1,065 m | V4: corpo inteiro (~1,5 m) no quadro | Ainda curto: para o corpo inteiro precisa de ~1,4 m a FOV 42° ou FOV ~75° a 0,73 m |

**Veredicto:** o prone tem o pior enquadramento de estação do conjunto
(ilegível) e o maior gap de tronco (rampa vs. horizontal). O wide prova que
a pose existe por baixo (pelve alta, joelhos dobrados), mas a rampa e a
cabeça pendurada quebram a leitura de V4.

## 7. Chair e chair_lean — `chair.png`, `chair_lean.png` × V2 2 s e 8 s

Composites:
[chair_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_vs_v2.png),
[chair_wide_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_wide_vs_v2.png),
[chair_lean_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_lean_vs_v2.png),
[chair_lean_wide_vs_v2.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chair_lean_wide_vs_v2.png)

| # | Medida | Render (6b8bff1) | Referência | Delta |
|---|---|---|---|---|
| C1 | Câmera | FOV 45,96°, zoom 1,05, olho–alvo 0,745/0,721 m, yaw 14°, pitch 8°, altura de quadro ~0,62 m | V2: tomada única, traseira de três-quartos, corpo inteiro, cabeça no terço superior direito (§2.2.8) | Cabeça fora do quadro nas duas estações; para o corpo inteiro (~0,9 m vertical): ≈ 1,05 m ou FOV ≈ 63° |
| C2 | Tronco (`chair`) | `trunk_up` 0,9945 → **6,0° da vertical** (ereta); pelve_y 0,699 | V2-C1: tronco próximo da horizontal, ±10° (§2.2.1, §2.2.10) | **Delta ~84°** — sentada ereta vs. debruçada |
| C3 | Tronco (`chair_lean`) | `trunk_up` 0,5632 → **55,7° da vertical** (34,3° acima da horizontal); pelve_y 0,709 | V2-C1: horizontal ±10° | Delta ~24–34° nos números — mas o wide **lê como reclinada para trás** (cabeça afastada, braços abertos sem apoio, um pé no banco), não como debruçada para a frente. A direção da inclinação precisa de confirmação 3D (o wide é visto de ângulo deslocado); o que é certo é que não lê como V2 |
| C4 | Cadeira | **Não existe encosto**: o apoio é um banco/plataforma cinza sem encosto (estação e wides) | V2: cadeira com encosto — apoio frontal do tronco, mãos no topo do encosto (§2.2.1) | **Gap confirmado: é banco, não cadeira.** Sem encosto não há onde apoiar o tronco nem agarrar (V2-C2) |
| C5 | Mãos | Penduradas ao lado do corpo (`chair`); fora do quadro (`chair_lean` estação) | V2: uma mão agarra a borda superior do encosto (dedos curvados), outro antebraço repousa no topo — contato contínuo 28,8 s (§2.2.4) | Nenhuma pegada no encosto — não há encosto para pegar |
| C6 | Pernas/parceiro | `chair`: pés pendurados abaixo do banco; `chair_lean`: pernas estendidas para a esquerda, pé visível | V2: quadril/coxas sobre o assento, joelhos bastante flexionados, coxas dobradas sob o quadril; pernas do parceiro em POV na borda esquerda + peça no quadrante superior esquerdo | Pernas não dobradas sob o quadril; parceiro e peça ausentes do quadro |
| C7 | Enquadramento | `chair`: close das nádegas sobre o banco. `chair_lean`: close extremo (nádegas + pernas), cabeça/braços/encosto fora | V2: corpo inteiro parcial, rosto virado para a câmera, quadril centro-esquerdo | Nenhuma das duas estações mostra a pose; só o wide da `chair` mostra o corpo inteiro — sentada ereta de perfil |

**Veredicto:** a variante N3 (ajoelhada/sentada de frente para o encosto,
tronco debruçado) **não existe no jogo** — os renders mostram a `chair`
atual (sentada ereta) e uma `chair_lean` inclinada sem encosto. Isto não é
só câmera: é pose + prop ausentes. A decisão N3 (variante de `chair` vs.
pose nova) continua pendente e é pré-requisito para qualquer correção de
câmera aqui.

## 8. Chest_close — `chest_close.png` × V11 20 s

Composite:
[chest_close_vs_v11.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/chest_close_vs_v11.png)

**Ressalva de comparação:** o V11 é supino na cama (rosto à cintura); a
`chest_close` da ROSE é ereta (pelve_y 0,952, tronco 17,3° da vertical). A
pose supina não existe na ROSE (N1, backlog). O que se compara aqui é o
**mecanismo do titjob**, não a pose de corpo inteiro.

| # | Medida | Render (6b8bff1) | Referência | Delta |
|---|---|---|---|---|
| T1 | Câmera | FOV 63,46°, zoom 0,72, olho–alvo 0,720 m, pitch 25° (olhando para baixo), altura de quadro 0,890 m | V11: câmera fixa, rosto à cintura, sem corte (§2.11.8) | Extensão adequada (a maior altura de quadro das estações); cabeça cortada no topo, pernas cortadas nos joelhos — o rosto (expressão única e fixa do V11, §2.11.5) não tem equivalente no quadro |
| T2 | Peça | **Vertical à frente do abdômen, base (disco) voltada para a câmera no centro do quadro (x ≈ 0,42, y ≈ 0,42), 0,209 m à frente** (item aberto conhecido) | V11: peça vertical **entre os seios**, glande junto ao pescoço em fase alta, sulco fechado ao redor da haste; excursão ~0,20 da altura do quadro, ~1,2 Hz (V11-C5) | **Gap confirmado**: a peça flutua à frente da barriga em vez de estar no sulco entre os seios. O eixo aponta para a câmera (disco de frente), não jaz no plano do decote |
| T3 | Mãos | Mãos no topo do quadro (segurando o top?) e uma mão junto ao peito; **não pressionam os seios juntos ao redor da haste** | V11-C4: duas mãos flutuantes, uma por seio, na lateral externa, dedos enrolados, apertando os seios um contra o outro ao redor da haste, pegada fixa ~12,4–31,75 s | A pegada por lado do titjob não é legível — as mãos flutuantes do parceiro (ids −50/−51) não leem como o grip do V11 |
| T4 | Seios/sulco | Seios sob o top cinza, sem fechamento visível ao redor da peça | V11: com as mãos, o sulco fecha e os seios se tocam no centro; sem as mãos, mais aberto e a haste mais visível (§2.11.4) | Sem sulco fechado ao redor da haste — consequência direta de T2/T3 |

**Veredicto:** aqui a câmera não é o problema (0,89 m de altura de quadro)
— é a geometria peça–corpo. É o único par em que o defeito é
predominantemente de pose/contato, não de enquadramento.

## 9. Stand_lean — `stand_lean.png` × spec V5/V6-C (sem frame de V6)

Composites:
[stand_lean_vs_v5.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/stand_lean_vs_v5.png),
[stand_lean_wide_vs_v15.png](sandbox://workspace/rose-1.4.10/phase-2-2/visual-compare/side-by-side/stand_lean_wide_vs_v15.png)

**V6 não tem frame utilizável:** o V6 é 360×720 / 360×360 — pequeno demais
para comparar quadro a quadro. A comparação é contra as medidas do spec
(§2.6.3), não contra um frame. O composite com o V5 existe porque o spec
mapeia `stand_lean` como "igual a V5" em postura curvada.

| # | Medida | Render (6b8bff1) | Referência (spec) | Delta |
|---|---|---|---|---|
| S1 | Câmera (estação) | FOV 42,33°, zoom 1,15, olho–alvo 0,745 m, altura de quadro 0,577 m | V5/V6-C: planos com rosto virado + corpo | Cabeça fora do quadro; o close mostra só cintura/nádegas |
| S2 | Tronco | `trunk_up` 0,9452 → **19,1° da vertical**; pelve_y 0,951 | V5-C1: ~45° da vertical; V6-C: tronco curvado **70–85° da vertical** (quase horizontal), quadril no ponto mais alto (§2.6.3, adendo 2026-12-06) | **Delta ~26° vs V5; ~51–66° vs V6-C — gap confirmado.** O nome diz "lean", os números e a imagem dizem "em pé" |
| S3 | Cabeça/rosto | Estação: fora do quadro. Wide: curvada para baixo (nuca) | V5: rosto virado ~180° por cima do ombro; V6-C: rosto virado, **sorriso + aceno** com uma das mãos (palma aberta, pose sustentada) | Sem rosto virado e sem aceno — os dois marcadores do segmento C ausentes |
| S4 | Braços/mãos | Pendurados ao lado do corpo, retos | V6-C: uma mão levantada em aceno sustentado, outra fora de quadro (provavelmente apoiada) | Braços pendurados; nenhum gesto |
| S5 | Câmera (wide) | Olho 2,583 m, FOV 55°, altura de quadro 2,689 m; corpo ocupa ~12% da largura do quadro (est. visual) | V5/V6-C: corpo preenche o quadro (close traseiro ↔ plano de três-quartos) | O wide é longe demais — o corpo se perde no vazio escuro |

**Veredicto:** `stand_lean` é hoje "em pé de costas, praticamente ereta".
Falta a inclinação (~45° no mínimo, ~70–85° no alvo V6-C), o rosto virado
e o aceno — e a câmera da estação corta a cabeça, de modo que mesmo a
inclinação não seria visível sem corrigir o enquadramento.

## 10. Gaps já conhecidos — confirmação ou refutação

| Gap (tarefa) | Resultado |
|---|---|
| Estação sempre em close da âncora (FOV 33°–71°) | **Confirmado**, com números: altura de quadro 0,444–0,890 m; cabeça fora do quadro em 6/8 estações; olho da oral a 0,401 m |
| Prone com tronco em rampa íngreme (`trunk_up` −0,532), não horizontal como V4-C1 | **Confirmado** (número + imagem: rampa de ~25–30° no quadro) |
| `chair_lean` sem encosto (é banco, não cadeira) | **Confirmado** — o apoio é uma plataforma cinza sem encosto |
| `chest_close` com a peça vertical à frente do abdômen, não entre os seios (0,209 m) | **Confirmado visualmente** — base em disco voltada para a câmera no centro do quadro |
| `stand_lean` praticamente ereta (`trunk_up` 0,945), não inclinada ~45° | **Confirmado** — 19,1° da vertical |
| Rear com braços pendurados, não dobrados à frente (N6 parcial) | **Confirmado** — estação e wide |
| Rear com cabeça curvada para baixo, não virada para trás | **Confirmado** — yaw ~0° vs alvo V15 ~135° |
| Bônus, não listado: peça invisível nos renders de rear/prone/chair/stand_lean | A peça some nos planos abertos e na estação do rear — defeito de enquadramento/oclusão, não de existência da peça |
| Bônus: mão espalmada sobre o quadril no `prone_wide` | **A confirmar** — origem não identificada (não há `.txt` de mãos para prone) |

## 11. Os maiores gaps visuais, em ordem

1. **Câmera da estação: close demais em todas as poses.** Cabeça fora do
   quadro em 6/8 estações; altura de quadro 0,444–0,890 m para corpos de
   0,9–1,5 m; olho da oral a 0,401 m. É o gap que atravessa todas as poses e
   é pré-requisito para julgar qualquer outra coisa — sem a cabeça no
   quadro, rosto/olhar/expressão não existem na comparação.
2. **Oral: rosto invisível + grip L ilegível.** A cabeça abaixada tira o
   rosto do quadro e a mão que deveria segurar a peça não aparece; o braço
   levantado lê como aceno. Os dois canais de V3/V7 (olhos na câmera, mão na
   peça) estão ausentes do quadro.
3. **Rear: olhar para trás ausente (~0° vs ~135° do V15), braços pendurados,
   peça invisível, pernas lendo como "em pé curvada".** O tronco está certo
   (46,5° vs ~45°); todo o resto do rear está por fazer.
4. **Prone: tronco em rampa + cabeça pendurada + estação ilegível.** O maior
   gap de tronco do conjunto (V4-C1: ±10°; medido: ~32° além da horizontal)
   somado ao pior enquadramento de estação.
5. **Chair: não há cadeira nem variante N3.** Banco sem encosto, tronco
   ereto (6°) ou inclinado sem apoio legível (56°, lendo como reclinada para
   trás); sem pegada no encosto, sem parceiro, sem peça no quadro.
6. **Chest_close: peça a 0,209 m à frente do abdômen, não entre os seios;
   mãos não pressionam os seios.** O único par em que o defeito é de
   geometria, não de câmera.
7. **Stand_lean: ereta (19°) em vez de inclinada (45°/70–85°), sem rosto
   virado e sem aceno.** O nome da pose não corresponde ao que o quadro
   mostra.
8. **Ambiente: vazio escuro + painel cinza de teste em todos os wides** vs.
   quarto/cama legíveis (V15: prateleira, violão, luminária, sofá, pôster;
   V4: cama branca; V11: cama + travesseiro). O painel cinza vertical à
   esquerda dos wides é cenário de teste, não cenário do jogo.
9. **Proporções da personagem (P-1 e demais alvos do §2.5.10): não
   mensuráveis nestes frames.** O reshape é pós-R7; o zoom faz as nádegas
   dominarem o quadro no rear, mas isso é enquadramento, não anatomia.

## 12. O que a comparação diz sobre os 3 pontos do S25 do ZIP `098a8c1`

(Lucas, 2026-12-07: "avanço incrível"; sobraram 3 pontos.)

1. **Mão na oral ainda lê como apresentação.** Confirmado e quantificado:
   o grip L existe (id −40, curl 0,82) mas é **invisível nos dois renders de
   oral** (oculto atrás da cabeça/haste); a única mão visível é o braço
   anatômico levantado, de dedos estendidos, que lê como aceno. O rest R da
   bochecha foi removido (confirmado no antes/depois) — o que sobrou é um
   problema de **legibilidade do grip**, não de contagem de mãos. O conserto
   é o braço conectado ao grip, como já decidido.
2. **Câmera em primeira pessoa com zoom muito alto.** Quantificado: olho da
   oral a **0,401 m** (vs. 0,72–0,75 m em todas as outras estações), FOV
   71,37°, zoom 0,62. O rear tem o mesmo defeito por outro lado: FOV 33,06°,
   zoom 1,50, altura de quadro 0,444 m. A low_front (0,747 m, FOV 51,65°)
   mostra que a distância "normal" do jogo é ~0,75 m — a oral está a quase
   metade disso.
3. **Câmera solta com a peça no centro da tela.** Confirmado nas estações
   (peça em x ≈ 0,54 na oral; disco da base em (0,42, 0,42) no chest_close)
   e **invertido nos planos abertos** (peça invisível em rear/prone/chair/
   stand_lean_wide). A correção precisa fixar a posição da peça no quadro
   por pose, nos dois regimes de câmera.

## 13. Limites honestos

- **O render é na VM, não no Galaxy S25.** Mostra o que o jogo desenha
  (geometria/enquadramento) — bom proxy para pose e câmera — mas o aparelho
  continua sendo a autoridade da experiência final. Nada aqui é homologação
  no S25.
- **O toon ainda não está.** A comparação é de geometria, enquadramento e
  pose, não do visual final. Cor, contorno, cabelo e proporções da
  personagem (reshape pós-R7) não foram julgados.
- **A sensação interativa não se julga por frame estático** (arraste,
  controle da câmera, ritmo do ciclo). Os ângulos e o enquadramento da
  câmera, sim — e são o objeto desta medição.
- **A calcinha preta renderiza como grade preta** no caminho
  gl_compatibility/llvmpipe da VM (visível em rear, chair, stand_lean,
  chest_close). Ressalva da VM, não fato do jogo.
- **O painel cinza vertical à esquerda dos wides** é cenário de teste, não
  cenário do jogo; não foi tratado como gap de conteúdo, só registrado.
- **Contexto, não achado desta comparação:** a rodada 2 fechou com o portão
  12/12 **não atingido** (regressão 13 não-G6, +1; G6 marginal). Isso não
  afeta nenhuma medida acima.
- **Duas leituras ficam como "a confirmar", não como fato:** (a) a mão
  espalmada sobre o quadril no `prone_wide` (origem não identificada — não
  há `.txt` de mãos para prone); (b) a direção da inclinação da
  `chair_lean` no wide (lê como reclinada para trás, mas o wide é visto de
  ângulo deslocado — confirmar em 3D antes de afirmar a direção).
- **V6 sem frame:** 360×720/360×360, pequeno demais para comparar quadro a
  quadro — o `stand_lean` foi comparado contra as medidas do spec (§2.6.3).
- **V10 sem par:** não há render de oral em perfil; o quadro `v10_oral_80s`
  não foi comparado.

## 14. Pendente

- **Rodada 3 (em andamento, base `098a8c1`):** usar a tabela de câmera da
  §2 como insumo — por pose: FOV/distância-alvo, posição da peça no quadro,
  cabeça no quadro. Re-render após a correção e nova comparação (mesmos
  pares, mesmos composites).
- **Validação no S25** da build corrigida — única autoridade para a
  experiência final e para qualquer juízo de semelhança em %.
- **Identificar a mão sobre o quadril no `prone_wide`** (mão dela?
  apresentação? parceiro?) e registrar nos `.txt` de prone como há para
  oral/low_front.
- **Confirmar em 3D a direção da inclinação da `chair_lean`** (para a frente
  vs. para trás) antes de decidir a correção.
- **Decisão N3 pendente** (variante de `chair` vs. pose nova) — pré-requisito
  da correção da cadeira; sem ela, a câmera da `chair` não tem pose para
  enquadrar.
- **Render de oral em perfil** (par do V10) se a oral em perfil entrar no
  escopo — hoje não existe.
- **Medição P-1 e demais proporções na malha** (reshape pós-R7) — fora do
  alcance desta comparação por frames.
