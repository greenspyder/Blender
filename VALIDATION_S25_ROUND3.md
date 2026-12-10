# Validação S25 — rodada de correção 3 (ROSE 1.4.10, BUBUROSTO)

- **Data:** 2026-12-07. **Branch:** `rose/buburosto-phase-2-2-refinement`.
  **HEAD:** `e94a5d2` (local; remoto segue `cc9f95c`, **sem push**).
  **Base:** `098a8c1` (rodada 2).
- **Motor:** Godot 4.7.2 headless, `--fixed-fps 60`, um processo por vez,
  HOME limpo por corrida, sem `--quit-after` nos testes; renders sob Xvfb
  (`--display-driver x11 --rendering-driver opengl3
  --rendering-method gl_compatibility`).
- **Veredito: PROGRAMA NÃO FECHADO.** O escopo 1–3 da rodada (mãos,
  câmeras, ZIP) está **verificado em substância** — nenhuma mão flutuante
  para ela, nenhuma mão geométrica em lugar nenhum, zoom travado, estações
  oral/rear puxadas, câmera solta no corpo, G5 e G6 passando. Mas a
  regressão **piorou: 16 falhas não-G6** (rodada 2: 13; baseline R7: 12) —
  o portão **12/12 NÃO foi atingido**, e as 3 falhas novas são
  **sistemáticas e atribuíveis à rodada 3** (reproduzem exatamente numa
  segunda passada; a base `098a8c1` reproduz exatamente os números da
  rodada 2). O item aberto do grip na haste **segue aberto**, e a minha
  medição mostra que o equilíbrio da palma solta **varia de corrida a
  corrida** (não é um ~0,11 m estável) e que a prova do clamp por "duas
  chamadas/quadro" **não se reproduz**. **Sem validação no S25** —
  headless e render na VM não são aprovação no aparelho.

Verificação independente do relatório do implementador
(`s25-feedback/round3/S25_ROUND3_FINAL.md`): cada item foi conferido no
código (diff por commit) e re-medido com sonda/render próprios. Os números
abaixo são os medidos nesta verificação, no HEAD final `e94a5d2`. Onde o
número do implementador não se reproduz, está marcado.

## 1. Veredito por item

| Item | Commits | Veredito | Resumo |
|---|---|---|---|
| 1. Mãos — remoção das flutuantes/geométrica | `56cf3bb`, `152ead6`, `b9973e8` | **VERIFICADO** | `make_hand`/`palm_mesh`/`add_segment`/`add_mesh` sumiram do código (só restam menções em comentários); ramos `chair`/`stand`/`chair_lean`, par ladeando do DETACHED, grip L/rest R/par livre de `hand_points()` removidos; `hand_points()` só emite parceiro + toque, ambos com `mesh=="sketchfab"`. |
| 1b. Mão real dela na oral | `152ead6` | **VERIFICADO, COM RESSALVAS DE NÚMERO** | Seguidor + flexão confirmados no código e na sonda: palma engajada mín. 0,029 m, média 0,053 m; flexão 34,0°; `hand_points=0`. O equilíbrio da solta varia (0,058–0,180 m entre janelas) — ver §3. |
| 1c. Grip na haste não confiável (aberto) | — | **CONFIRMADO COMO ABERTO** | Palma não envolve a haste de forma confiável (render: mão na bochecha/cabelo). O clamp de força está ativo (demanda 83–727 N vs teto 68 N), mas a prova "2× chamadas → 0,041 m" **não se reproduz** (mín. 0,067 m nos dois regimes; média piora). Ver §3. |
| 2. Mãos do parceiro — malha Sketchfab | `b9973e8` | **VERIFICADO** | Roteamento intacto (`hand_contacts()` repassa sem filtrar); `sync()` só cria slot com `mesh=="sketchfab"`; slots −50/−51 com 45 ossos, malha `hands_vr.fbx`, 0 SphereMesh/CapsuleMesh; renders próprios de prone e chest_close mostram mãos detalhadas (dedos/unhas). |
| 3a. Zoom travado | `6b336d2` | **VERIFICADO** | `zoom_view` virou no-op; sonda própria: zoom 2,62 inalterado após ×2 e ×0,5; `player_input_test` passa nos 2 checks de zoom (as 3 falhas restantes são pré-existentes, ver §8). |
| 3b. Estações oral/rear puxadas | `3117ed7` | **VERIFICADO (geometria); frações NÃO reproduzidas** | Olho/FOV/altura de quadro conferem (oral 0,712–0,716 m / 51,65°; rear 1,246–1,248 m / 48°). A tabela de frações de tela via `unproject` **não se reproduz** (artefato de método, ver §4) — a confirmação de enquadramento é pelos PNGs: cabeça dentro do quadro nas duas estações. |
| 3c. Câmera solta no corpo | `d1c74f3` | **VERIFICADO (geometria + PNG)** | `release()` recua e mira o centro do corpo, FOV 55°: oral livre olho 1,612–1,616 m; rear livre 2,146–2,148 m. PNGs próprios: corpo inteiro como assunto; peça fora do centro na oral livre; na rear livre a peça fica oclusa atrás das nádegas. Ver §4. |
| 4. Sincronização de testes | `f4e278c`, `e94a5d2` | **VERIFICADO, COM RESSALVA** | As sincronizações codificam decisões do dono; a calibração do underdesk (mín. em 900 q, barra 0,15) é um afrouxamento real da barra antiga, mas o check apertado vive no `s25_presentation_test` — e a minha média independente (0,053 m engajada) o sustenta. A barra da solta mede **mínimo, não equilíbrio**. Ver §5. |
| 5. Regressão | — | **16 não-G6 / 16 bruto** | Portão 12/12 **não atingido** (rodada 2: 13). +3 líquidos: `s25_tremor` +2 (novo), `postural_fidelity` (Rosé) +1; `buburosto` 4→4 com outra composição. Ver §6. |
| 6. G5 / G6 | — | **G5 VERIFICADO; G6 PASSA DESTA VEZ** | G5 média **10,9 mm** (4 corridas próprias). G6 máx. **148,0 µs** nas 4 corridas + 138,1 µs na regressão — passa nas 5/5 corridas desta verificação. Ver §7. |
| 7. ZIP | — | **VERIFICADO** | SHA-256 recomputado **idêntico ao alegado**; 49.873.399 bytes, 278 arquivos; import exit=0, 0 "error"; BUBUROSTO repete `queda_labio_mm -15.8` e `verts_boca 435`; cena principal 180 quadros exit=0, 0 `SCRIPT ERROR`. Ver §9. |
| 8. `player_input_test` 3 falhas | `6b336d2` | **PRÉ-EXISTENTES, CONFIRMADO** | Mesmos 3 títulos na base `098a8c1` e no HEAD; os checks de zoom passam nos dois. Ver §8. |

## 2. Item 1 — remoção das mãos flutuantes/geométrica (VERIFICADO)

- **Código conferido (diff `098a8c1..e94a5d2`, 12 arquivos):**
  `grep -rn "make_hand|palm_mesh|add_segment|add_mesh" --include="*.gd"` na
  árvore só retorna **menções em comentários** (`procedural_hands.gd:7`,
  `adult_interaction.gd:6,15,158`); nenhuma definição ou chamada restante.
  `_hand_actor`, `_hand_side`, `HAND_ID_L`/`HAND_ID_R` — **0 ocorrências**.
  `_presentation_hands()` só tem os ramos `prone` e `chest`, ambos
  guardados por `partner_hands` e emitindo `_hand_partner` (ids −50/−51,
  `mesh=="sketchfab"`); os ramos `chair`/`stand`/`chair_lean` sumiram.
  `hand_points()` = ramo de toque (id −42, `mesh="sketchfab"`) +
  `_presentation_hands()` — **nada mais emite mão**.
- **Ressalva de nomenclatura:** `_build_procedural` em
  `adult_interaction.gd:814` **continua existindo** — é o fallback
  geométrico da **peça** (cápsula + esfera), não de mão, e é pré-existente
  (fora do escopo: "nenhuma mão geométrica", não "nenhuma geometria").
- **Tabela removido-vs-ficou do relatório do implementador (§1a/§1b):**
  confere item a item contra o código, com uma imprecisão de redação:
  `make_sketchfab_hand` **não tem guarda explícita** de falha
  (`push_error`/early-return) — `load(HAND_SCENE)` falharia alto se o FBX
  sumisse, e `get_node("Skeleton3D")` também; não há fallback silencioso
  (confirmado: `sync()` ignora contatos sem `mesh=="sketchfab"`), mas o
  "falha alto" é por exceção do motor, não por guarda escrita. Sem efeito
  prático.
- **Sonda própria** (`r3v-probe-hands.log`, `r3v-probe-hands2.log`):
  oral/low_front/prone/chest_close/rear/chair/stand_lean/chair_lean —
  `hand_points=0` em todas as poses sem parceiro; prone/chest_close com
  parceiro on: 2 mãos, ids [−50,−51], mesh `sketchfab`; com parceiro off:
  0. `s25_presentation_test` 0 falhas e `presentation_position_test`
  0 falhas na regressão desta verificação.

## 3. Item 1b/1c — a mão real dela na oral (VERIFICADO, COM RESSALVAS)

- **Código conferido:** `_follow_oral_grip(dt)` no fim de `step()`
  (`adult_interaction.gd:1858`); ganho `GRIP_FOLLOW_GAIN:=0.5`;
  `core.apply_grip("palm_l", Vector3.ZERO, point, dt*0.5)` — o mecanismo
  do próprio Active Body, sem autoridade motora nova. Flexão dos dedos no
  esqueleto: `GRIP_FINGER_CURL_DEG:=40.`, eixo `Vector3.BACK` (Z local),
  `shut` 0,45→0,85 por `auto_hold`, polegar a 50%; relaxa fora do grip
  (slerp dt*6). O ponto do grip é o mesmo que a mão flutuante ocupava
  (repouso→grip por `auto_hold`; solta: ponto fixo).
- **Medição própria — oral engajada** (600 q, sonda independente com
  **mínimo E média** dos últimos 120 q, não só mínimo):
  `auto_hold=1,00`, palma→ponto **mín. 0,029 m, média 0,053 m**;
  flexão do indicador **34,0°** (exato ao alegado: 40° × 0,85);
  ponta→palma 0,182 m; `hand_points=0`. O "0,059 m" do implementador é
  compatível com um instante/média da mesma distribuição; o mín. 0,032 m
  dele reproduz-se (0,029 m aqui).
- **Medição própria — oral solta (DETACHED), o ponto que diverge:**
  a peça solta **re-engaja sozinha** — numa janela de 600 q, só os
  primeiros **81 quadros** ficaram DETACHED (média **0,180 m** neles) e
  os 519 restantes já re-engajados (média 0,049 m). Ou seja, a média
  "0,058 m" da minha primeira sonda era dominada por quadros
  re-engajados. Em janelas com o estado DETACHED mantido à força
  (sonda `r3v-probe-clamp`, re-solta a cada re-engaje):
  **média 0,078 m, mín. 0,067 m, 600/600 quadros DETACHED** — e, nas
  condições exatas do `r3-free-hand2` do implementador (780 q de
  assentamento + soltar o olhar + 630 q), medi **média 0,058 m, mín.
  0,028 m, 630/630 DETACHED** — contra os **0,117–0,118 m estáveis**
  alegados por ele nas mesmas condições nominais. **O equilíbrio da
  palma solta não é um número estável: medi 0,058 / 0,078 / 0,180 m em
  janelas diferentes.** O "~0,11 m" dele é uma observação de uma corrida,
  não uma constante do mecanismo.
- **Causa (clamp de força) — parcialmente confirmada, prova não
  reproduzida:** o mecanismo existe no código — `apply_grip`
  (`active_body.gd:654`) limita a força a `settings.max_force[group]`;
  a palma é o grupo 5, teto **68 N** (`buburosto_muscles.tres`). A minha
  sonda replicou a fórmula da demanda no equilíbrio: **83,1 N** (solta
  assentada) e **726,9 N** (transiente) — acima do teto nos dois casos,
  logo a força aplicada **está saturada**. Mas a prova do implementador
  ("duas chamadas/quadro chegam a 0,041 m, provando o clamp") **não se
  reproduz**: na minha janela controlada DETACHED, 2× grip deu
  **mín. 0,067 m (igual ao 1×) e média 0,078 → 0,123 m (pior)** — dobrar
  a força aplicada não aproxima a palma; aumenta a oscilação sem melhorar
  a maior aproximação. O clamp é real, mas **não está provado que seja a
  causa única** do equilíbrio curto — e subir `max_force` não tem
  evidência de que resolveria sozinho.
- **Render próprio (VM, não S25):** na oral estação (`r3v_oral_station.png`)
  a mão dela é real e ligada ao braço (antebraço visível vindo do ombro),
  com os dedos curvados junto ao cabelo/têmpora — **nada flutuante, nada
  geométrico, mas NÃO enrolada na haste** (a haste passa pela boca sem a
  mão). Na oral livre (`r3v_oral_free.png`) a mão cai no cabelo nesta
  corrida. O critério do dono (mão dela ligada ao braço, nada flutuante/
  geométrico) **está cumprido**; o que falta é a mão enrolada na haste
  (V7) — **item aberto, confirmado**.

## 4. Item 2 — câmeras (VERIFICADO na geometria; frações NÃO reproduzidas)

### 4a. Zoom travado (VERIFICADO)

- `zoom_view(factor)` (`gameplay.gd:1452`) virou no-op (`return`). Sonda
  própria: zoom **2,62 inalterado** após `zoom_view(2.0)` e após
  `zoom_view(0.5)`. Os 2 checks de zoom do `player_input_test` passam
  (ver §8).

### 4b. Estações oral e rear (VERIFICADO — olho/FOV/altura de quadro)

Medições próprias (sonda `r3v-probe-cam.log` headless + renders
`r3v_render.gd` sob Xvfb, retrato 720×1560; olho–alvo medido até
`station_look`):

| | Oral estação (base → esta verificação) | Rear estação (base → esta verificação) |
|---|---|---|
| Olho–alvo | 0,401 m → **0,712–0,716 m** (impl. 0,724; render dele 0,716) | 0,748 m → **1,246–1,248 m** (impl. 1,265; render dele 1,248) |
| FOV | 71,37° → **51,65°** (exato) | 33,06° → **48,00°** (exato) |
| Altura de quadro | 0,576 m → **0,689–0,693 m** (impl. 0,701) | 0,444 m → **1,110–1,111 m** (impl. 1,127) |
| Zoom / lens / pull | zoom 0,92; lens 0,55 | zoom 1,00; pull 0,50; shift +0,03 |

- O `pull` só afeta `want_eye` no ramo não-hip (`sex_positions.gd:178`) —
  não toca o `push` (standoff da peça). Conferido no código.
- **Cabeça dentro do quadro nas duas estações (PNGs próprios):** oral —
  cabeça+cabelo no topo, rosto em perfil com os olhos para baixo, boca na
  peça; rear — cabeça/cabelo no topo, nádegas centradas, pernas visíveis.
  O gap de pose permanece: rosto invisível de frente na oral (cabeça
  abaixada), olhar ~0° no rear, braços pendurados — fora do escopo, como
  no relatório do implementador.

### 4c. Câmera solta (VERIFICADO — geometria + PNG)

- `release()` (`observation.gd`): recua o olho `FREE_PULL:=0,9` m, mira o
  centro do corpo ((pelve+peito)/2) e fixa `FREE_FOV:=55°`. Medido:
  oral livre olho **1,612–1,616 m**, FOV **55,00°** (impl. 1,624 m);
  rear livre olho **2,146–2,148 m**, FOV **55,00°** (impl. 2,157 m).
  Salvar/restaurar intocado (conferido no diff).
- **PNGs próprios:** oral livre — corpo inteiro (cabeça–joelhos) como
  assunto, peça acima do centro (ponta visível ~ (0,51, 0,40) por leitura
  visual); rear livre — corpo inteiro centrado, cabeça dentro do quadro,
  peça **oclusa atrás das nádegas** (engajada) — fora do centro por
  ausência, não por posição medida.
- **RESSALVA DE MÉTODO — a tabela de frações não se reproduz:** as
  frações por `camera.unproject_position` na minha sonda saem
  sistematicamente deslocadas (ex.: rear estação: todos os pontos em
  x ≈ 0,28) enquanto os PNGs mostram o corpo **centrado** (x ≈ 0,50
  visual). As frações do implementador também não batem com os próprios
  PNGs dele em leitura visual (ex.: tip da oral (0,54, 0,42) alegado vs
  boca visível ~(0,42, 0,35) no `r3_oral_station.png` — a ponta está
  oclusa dentro da boca, e o anchor da boca é um ponto ósseo, não os
  lábios visíveis). As frações de tela, portanto, **não são evidência
  independente aqui** — nem as dele, nem as minhas. O que está verificado
  são a geometria (olho/FOV/altura de quadro, acima) e o enquadramento
  lido nos PNGs. A correção de câmera em si não depende das frações.

### 4d. Renders próprios (VM, não S25)

6 PNGs 720×1560 em `s25-feedback/round3/verify/renders/` (receita do
`render_compare.gd`: assenta 780 q, esconde HUDs, resolução só na
captura); logs `r3v-render-{oral,rear,prone,chest}.log`.

- **Oral estação:** olho 0,716 m, FOV 51,65°. Mão dela real no cabelo/
  têmpora (ver §3); peça na boca, base à direita do centro.
- **Oral livre:** olho 1,616 m, FOV 55°. Corpo inteiro; peça acima do
  centro; mão no cabelo nesta corrida.
- **Rear estação:** olho 1,248 m, FOV 48°. Cabeça dentro do quadro no
  topo; nádegas centradas; peça oclusa (engajada); braços pendurados.
- **Rear livre:** olho 2,148 m, FOV 55°. Corpo inteiro; cabeça dentro;
  peça oclusa.
- **Prone estação:** olho 0,735 m, FOV 42,33° (câmera do prone NÃO
  mexida). As mãos do parceiro são a **malha do Sketchfab** (dedos,
  unhas, palma detalhados) no topo do quadro — idênticas em caráter às
  do render do implementador. Estação segue em close extremo.
- **Chest_close estação:** olho 0,720 m, FOV 63,46°. Mãos do parceiro
  (Sketchfab, com unhas) nos ombros; mãos DELA (anatômicas, com
  antebraço) nos seios; peça vertical à frente do abdômen (0,209 m —
  item aberto conhecido); cabeça inteira no quadro.

## 5. Item 4 — sincronização de testes (VERIFICADO, COM RESSALVA)

- **`s25_presentation_test`:** o helper `palm_gap` mede o **MÍNIMO** da
  palma→ponto em 300 q (5 s), barras 0,10 m (engajada) / 0,15 m (solta).
  O mínimo mede a maior aproximação, não o equilíbrio: a minha média
  engajada é 0,053 m (o mínimo 0,029 m a lisonjeia) e a média solta em
  janela DETACHED mantida é 0,078 m — com uma janela chegando a 0,180 m
  de média. A barra da solta (0,15 m, mínimo) **não captura** o
  equilíbrio ruim. Não é afrouxamento da decisão (a decisão é "nenhuma
  flutuante", verificada por `hand_points=0`), mas o teste não prova o
  grip assentado na solta.
- **`adult_underdesk_test` (`e94a5d2`):** mínimo em 900 q (15 s), barra
  **0,15 m** (antes: instante, 0,10 m). É um afrouxamento real da barra
  numérica, calibrado pela distribuição alegada (0,081–0,119 m em 9
  corridas — **não re-medi por mim**; o teste passa com 0 falhas). A
  justificativa procede em parte: a verificação apertada vive no
  `s25_presentation_test` (0,10 m, assentado) e na minha média
  independente (0,053 m engajada). O check "a mão avança no eixo"
  foi reescrito para comparar a palma de maior aproximação com o ponto
  de repouso — proxy mais fraco que o anterior (que comparava dois
  `hand_points`), mas o comportamento que ele protegia (avanço ao
  segurar) segue coberto pelo seguidor medido aqui.
- **`presentation_position_test`:** zona oral → 0 mãos; chest_close/prone
  → 2 mãos do parceiro (−50/−51); demais → 0. Codifica a decisão do dono.
- **`adaptive_response_test`:** metade de mão removida — testava só o
  `pose()` procedural descartado (spread, limites de junta, "os dedos não
  dobram iguais"). Remoção legítima (mecanismo descartado), com perda de
  cobertura registrada: **nenhum teste mais afirma diferenciação por
  dedo** — o `pose()` Sketchfab dobra todos os dedos iguais por desenho.
- **`s25_partner_hands_test`:** −50/−51 com `mesh="sketchfab"` criam
  slot; −40 não cria slot. **0 falhas.**
- **`hand_capture.gd`:** captura as poses ósseas da malha Sketchfab
  (45+45 linhas). Não rodei (ferramenta, não suíte).
- **`player_input_test`:** pinça/roda afirmam zoom inalterado. Ver §8.

## 6. Regressão — 16 não-G6 (16 bruto), baseline R7: 12, rodada 2: 13

- **Runner:** `s25-feedback/round3/verify/scripts/run_regression_verify.sh`
  (mesma lista da rodada 2). Logs
  `verify/logs/regression/r3v-regr-*.log`; resumo
  `verify/logs/regression/SUMMARY_REGRESSION_S25_ROUND3_VERIFY.tsv`.
  Trava off, `partner_hands` ON (default). **Uma passada, 22 suítes.**
  **0 `SCRIPT ERROR`** nos 22 logs. Os avisos "Velocidade excepcional"
  repetem-se com as mesmas contagens da rodada 2 — transiente
  pré-existente.

| Suíte | esta verificação | Rodada 2 (`098a8c1`) | Baseline R7 | Δ vs R2 |
|---|---|---|---|---|
| piece_initial_entry_test | **0** | 0 | 0 | 0 |
| adult_present_test | **2** | 2 | 1 | 0 |
| adult_gameplay_test | 1 | 1 | 1 | 0 |
| adult_position_test | **3** | 3 | 2 | 0 |
| adult_underdesk_test | **0** | 0 | 0 | 0 |
| adult_oral_climax_test | 0 | 0 | 0 | 0 |
| presentation_position_test | **0** | 0 | 0 | 0 |
| stability_hotfix_test | **0** | 0 | 2 | 0 |
| stability_observation_test | **0** | 0 | 2 | 0 |
| vitality_test | 0 | 0 | 0 | 0 |
| postural_fidelity_test (Rosé) | **4** | 3 | 4 | **+1** |
| surface_deprecation_test | 0 | 0 | 0 | 0 |
| buburosto_postural_fidelity_test | **4** | 4 | 0 | 0 (outra composição) |
| piece_contact_test | **0** | 0 (+6 G6) | 0 | 0 (G6 passa aqui) |
| s25_piece_lateral_test | 0 | 0 | — | 0 |
| s25_tremor_test | **2** | 0 | — | **+2 (novo)** |
| s25_arms_test | 0 | 0 | — | 0 |
| s25_prone_head_test | 0 | 0 | — | 0 |
| s25_camera_test | 0 | 0 | — | 0 |
| s25_fade_test | 0 | 0 | — | 0 |
| s25_presentation_test | 0 | 0 | — | 0 |
| s25_partner_hands_test | 0 | 0 | — | 0 |
| **Total** | **16 (16 bruto)** | **13 (19 bruto)** | **12** | **+3** |

Contagem: 13 (R2) + 2 (`s25_tremor`, novo) + 1 (`postural_fidelity`)
= **16**. O portão 12/12 **não foi atingido** — falta 4 falhas líquidas.

### Falhas restantes (títulos exatos, conferidos nos logs)

- **adult_present 2:** "a peça é entregue entre os seios" (fora do
  escopo, lateral **0,209 m** vs 0,1125); "há contato de seios na
  apresentação" (baseline R7).
- **adult_position 3:** "o peito respira no oral" (fora do escopo,
  respiração por morph); "o tip fica abaixo dos olhos"; "a base fica
  baixa no quadro, presa no quadril" (baseline R7).
- **adult_gameplay 1:** "toque alcança o seio esquerdo" (baseline R7).
- **postural_fidelity (Rosé) 4 — NOVO, ver §6a:** "prone apoia depois
  de chair"; "prone depois de chair repete a altura (0.225)"; "prone
  depois de chair repete o tronco (0.37)"; "chair depois de chest_close
  repete o tronco (0.82)".
- **buburosto_postural_fidelity 4 — MESMA CONTA, OUTRA COMPOSIÇÃO,
  ver §6b:** "rear apoia depois de chair"; "rear apoia depois de prone";
  "rear apoia depois de stand_lean"; "low_front depois de rear repete a
  altura (0.161)".
- **s25_tremor 2 — NOVO, ver §6a:** "oral pelve quieta (pico-a-pico
  16.6 mm)" (barra 15,0); "oral cabeca quieta (pico-a-pico 26.4 mm)"
  (barra 20,0).

### 6a. As 3 falhas novas são sistemáticas e atribuíveis à rodada 3

A física é determinística nestas suítes, e medi dos dois lados:

- **Base `098a8c1`** (cópia limpa por `git archive 098a8c1
  DynamicInteraction/game`, import próprio, mesmos comandos):
  `s25_tremor_test` **0 falhas** (oral pelve 10,5 / cabeça 14,8 mm);
  `postural_fidelity_test` **3 falhas, títulos e valores idênticos aos
  da rodada 2** ("chair depois de low_front repete a altura (0.143)";
  "prone apoia depois de low_front"; "chair depois de stand_lean repete
  o tronco (0.38)"); `buburosto_postural_fidelity_test` **4 falhas,
  títulos e valores idênticos aos da rodada 2** (tronco 0.29; altura
  0.212). A cópia da base reproduz a rodada 2 **exatamente** — a base
  está íntegra e a comparação é válida.
- **Segunda passada no HEAD `e94a5d2`** (só diagnóstico, fora da
  contagem da regressão): `s25_tremor_test` reproduz **bit a bit**
  (16,6 / 10,8 / 26,4 mm; mesmas 2 falhas); `postural_fidelity_test`
  reproduz **exatamente** (mesmos 4 títulos e valores 0.225/0.37/0.82).
  Não é variância de corrida.
- **Suspeitos (hipótese, não prova):** para o tremor da oral, o único
  mecanismo de física novo na zona oral é o seguidor
  (`_follow_oral_grip`, força de até 68 N na palma a cada passo, mesmo
  com `manual_override=true`, que o teste de tremor liga) — a low_front
  (também zona oral) também subiu (pelve 4,1 → 8,9 mm; peito 3,9 →
  10,9 mm), sem estourar a barra. Para o rear (pelve 3,1 → 9,0 mm;
  peito 3,1 → 12,7 mm) e para o postural da Rosé, o suspeito é o
  **pivot da peça ser filho da câmera** (`gameplay.gd:164`
  `adult.attach_to(camera)`; `adult_interaction.gd:1080` reparent): a
  câmera da rear recuou 0,5 m e a da oral mudou de distância/FOV, logo a
  geometria de contato peça–corpo mudou nessas poses — e no postural o
  estado do braço deslocado pelo seguidor nas visitas à low_front é
  carregado pelas voltas seguintes (a suíte faz todas as transições numa
  só cena). Investigação pendente para o implementador; o que está
  provado aqui é que o delta é **real, determinístico e da rodada 3**.

### 6b. BUBUROSTO rear após transição — mesma conta (4), outro formato

Na rodada 2: rear não apoia depois de chair/low_front (2×) + tronco
depois de low_front (0,29) + altura low_front-depois-de-rear (0,212).
Agora: rear não apoia depois de **chair/prone/stand_lean (3×)** +
altura low_front-depois-de-rear (**0,161**, menor). Sumiu o
tronco-repetido; o "rear apoia" espalhou-se para mais uma origem. O
bloqueio **continua aberto** — e a mudança de formato é coerente com a
câmera da rear ter mexido na geometria de contato (ver §6a). Não é
melhoria nem piora líquida: é o mesmo defeito com outra cara.

## 7. Portões G5 e G6

### G5 — PASSA: média 10,9 mm (≤ 42 mm) — 4 corridas próprias

`piece_contact_test`, 4 corridas independentes
(`verify/logs/r3v-g5-contact-{1..4}.log`): `pelve_amp` **12,7 / 9,7 /
9,8 / 11,4 mm**; média (12,7+9,7+9,8+11,4)/4 = **10,9 mm**. A corrida
única da regressão marcou 12,6 mm (consistente). G5 **re-estabelecido
nesta verificação** (rodada 2: 9,8 mm).

### G6 — PASSA DESTA VEZ: máx. 148,0 µs (< 160 µs) — 5/5 corridas

Máx. `custo=` por corrida: **121,1 / 127,4 / 127,9 / 148,0 µs** (as 4 do
G5) e **138,1 µs** na corrida da regressão (0 falhas). O resolve não foi
tocado nesta rodada — o portão continua sendo de relógio no limite, e
um processo Godot do sandbox-ragdoll-d2 rodava em paralelo na VM durante
parte desta verificação (contenção medida na rodada 2, mesma classe).
Desta vez passou em todas as corridas observadas; não re-rodei para
pescar número melhor.

## 8. `player_input_test` — 3 falhas PRÉ-EXISTENTES (confirmado)

- **HEAD `e94a5d2`:** exit=1, `["toque na silhueta prende segmento",
  "arraste corporal mantém intenção fora da silhueta", "mouse esquerdo
  seleciona corpo"]` — os 2 checks de zoom (**pinça/ roda não mudam
  mais o zoom**) **passam**.
- **Base `098a8c1`:** exit=1, **os mesmos 3 títulos, idênticos** (e os
  checks antigos de zoom — pinça aproxima / roda afasta — passam lá, com
  o comportamento antigo). A alegação do implementador (stash na base
  `f4e278c`) confirma-se por medição direta: as 3 falhas são de
  toque/seleção do corpo, anteriores ao travamento do zoom, **não
  causadas pela rodada 3**. O diff da rodada 3 nesse teste só tocou os
  2 checks de zoom.

## 9. Pacote — ZIP do candidato `e94a5d2` (VERIFICADO)

- **Arquivo:**
  `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_e94a5d2.zip`
- **Tamanho:** 49.873.399 bytes (278 arquivos) — exato ao alegado.
- **SHA-256 (recomputado):**
  `73d9153403516b99d5a83d76894d8d9b42dceb3dc5700528cf43eb6731fb3c59`
  — **idêntico ao alegado**.
- **Produzido por:** `DynamicInteraction/package_integration.py --ref
  e94a5d2` a partir do commit limpo. **Não enviado a lugar nenhum.
  Sem push.**
- **Verificação do ZIP (nesta verificação):** extraído em
  `/tmp/r3v-zip-check`, `project.godot` na raiz, import
  `--import --quit` **exit=0**, **0** "error" no log
  (`verify/logs/r3v-verify-zip-import.log`); o import da BUBUROSTO
  repete `queda_labio_mm -15.8` (1×) e `verts_boca 435` (1×);
  `assets/hands/CREDITS.md` presente (único `.md` além do
  `LEIA_PRIMEIRO.md` gerado); sem `tests`/`tools`/`tutorial`/
  `authoring`/`.godot`/`.py` no pacote (278 arquivos conferidos).
  Cena principal (`res://gameplay/main.tscn`) subida headless por 180
  quadros, **exit=0**, 0 `SCRIPT ERROR`
  (`verify/logs/r3v-verify-zip-main-scene.log`).
- **Ressalva menor (mesma da rodada 2):** o log da cena principal
  contém só o banner do Godot — não há no log evidência textual da
  corrida de 180 quadros (exit=0 e 0 `SCRIPT ERROR` são a evidência).
  O import — o portão do pacote — passou com evidência completa.

## 10. Caveats que valem

- **A regressão não é 12/12 — piorou para 16.** As 3 falhas novas são
  determinísticas e da rodada 3 (§6a). O programa não fecha nesta
  rodada.
- **O grip na haste não é confiável e o equilíbrio não é estável.**
  Engajada a palma chega perto (média 0,053 m); solta, o equilíbrio
  varia 0,058–0,180 m entre janelas e o render mostra a mão na
  bochecha/cabelo, não na haste. O clamp está ativo, mas a prova por
  2× chamadas não se reproduz — subir `max_force` não tem evidência
  de que bastaria.
- **As frações de tela por `unproject` não são confiáveis neste
  harness** (§4c) — nem as do implementador nem as minhas batem com os
  PNGs. As conclusões de câmera desta verificação apoiam-se na
  geometria (olho/FOV/altura) e na leitura visual dos PNGs, não nas
  frações.
- **G6 passou desta vez (148,0 µs máx.), mas segue no limite do
  relógio** desta máquina; houve processo Godot alheio em paralelo
  durante parte da verificação. Não é regressão de código.
- **`/tmp` (tmpfs 512 MB) encheu** durante uma tentativa de extrair o
  `git archive` completo da base (o repo tem ~360 MB de capturas
  versionadas) — limpo na hora, sem impacto nas medições; a comparação
  de base foi refeita só com `DynamicInteraction/game` (74 MB).
  Reprodução: `git archive 098a8c1 DynamicInteraction/game | tar -x -C
  <dir>` + `--import --quit` antes de rodar (sem o import, a cópia
  limpa falha ao carregar recursos).
- **Torque saturado** em pelve/lombar/peito na oral, rear e prone
  (1,000) — herdado, sem mudança aqui.
- **Números do implementador que se reproduzem exatamente:** SHA-256 do
  ZIP; tamanho/arquivos; zoom no-op; flexão 34,0°; mín. da palma ~0,03 m;
  slots −50/−51 Sketchfab (45 ossos); olho/FOV das estações e das livres
  (±0,01–0,02 m); G5 na faixa (10,9 vs 9,8 mm na rodada 2); 3 falhas do
  `player_input_test` (mesmos títulos).
- **Números que NÃO se reproduzem:** equilíbrio da palma solta ~0,117 m
  (medi 0,058–0,180 m); "2× chamadas → 0,041 m" (medi mín. 0,067 m nos
  dois regimes, média pior); frações de tela da §3b/§3c (ver §4c).
- **Headless não é aprovação no aparelho.** Nada aqui é homologado até
  a validação no Galaxy S25.

## 11. O que ficou (para o dono)

1. **Regressão 16 não-G6 (portão 12/12 não atingido, pior que a rodada
   2).** Novas: tremor da oral (2) + postural da Rosé (1 líquida);
   BUBUROSTO rear após transição segue com 4, em outro formato.
   Investigar os suspeitos do §6a (seguidor do grip na oral; pivot da
   peça filho da câmera + câmera da rear) antes de qualquer nova
   rodada — são efeitos colaterais da própria correção, não ruído.
2. **Grip na haste não é confiável (aberto, §3).** A mão dela é real e
   ligada ao braço, mas para na bochecha/cabelo; o equilíbrio varia
   por corrida. Fix próprio: mecanismo de alcance (subir `max_force`
   é decisão de física e não tem evidência de que baste sozinho).
3. **"Peça entre os seios" (0,209 m)** — fora do escopo desta rodada.
4. **Respiração do peito por morph** — fora do escopo desta rodada.
5. **Rear após transição (4 falhas, outro formato)** — coordenação
   referência/apoio/pernas, não torque; a câmera da rear mexeu no
   formato do defeito.
6. **Olhar para trás ~0° vs alvo V15 ~135°; prone em rampa + estação
   em close extremo; chair sem encosto; stand_lean ereta (19,1°);
   ambiente vazio** — fora do escopo, herdados.
7. **`player_input_test`: 3 falhas pré-existentes** (toque/seleção do
   corpo) — confirmadas na base e no HEAD.
8. **Banda postural do prone; torque saturado; respiração por morph**
   — herdados da rodada 2, fora do escopo.
9. **Sem validação no S25** — nada desta rodada foi homologado no
   aparelho; headless + render na VM não são aprovação.

## 12. Arquivos desta verificação

- Relatório: `~/workspace/rose-1.4.10/phase-2-2/VALIDATION_S25_ROUND3.md`
  (este arquivo).
- Runner de regressão:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round3/verify/scripts/run_regression_verify.sh`
- Runner do G5:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round3/verify/scripts/run_g5.sh`
- Sondas próprias:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round3/verify/scripts/r3v_probe_hands.gd`,
  `r3v_probe_cam.gd`, `r3v_probe_clamp.gd`, `r3v_render.gd`
  (cópias temporárias em `tests/` **removidas após o uso** — árvore
  conferida limpa, HEAD `e94a5d2`, sem commit, sem push).
- Logs: `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round3/verify/logs/`
  (`r3v-probe-hands*.log`, `r3v-probe-cam.log`, `r3v-probe-clamp.log`,
  `r3v-render-*.log`, `r3v-g5-contact-{1..4}.log`,
  `r3v-player-input-head.log`, `r3v-base-098a8c1-{tremor,postural,
  buburosto,player-input}.log`, `r3v-diag-{tremor,postural}-2nd.log`,
  `r3v-verify-zip-import.log`, `r3v-verify-zip-main-scene.log`,
  `regression/r3v-regr-*.log`,
  `regression/SUMMARY_REGRESSION_S25_ROUND3_VERIFY.tsv`).
- Renders próprios:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round3/verify/renders/`
  (`r3v_oral_station.png`, `r3v_oral_free.png`, `r3v_rear_station.png`,
  `r3v_rear_free.png`, `r3v_prone_station.png`,
  `r3v_chest_close_station.png`).
- A cópia da base `098a8c1` usada nas comparações foi removida após o
  uso; reproduzir com `git archive 098a8c1 DynamicInteraction/game`
  + `--import --quit`.
