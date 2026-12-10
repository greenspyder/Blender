# Validação S25 — programa de correção por feedback do aparelho (ROSE 1.4.10, BUBUROSTO)

- **Data:** 2026-12-07. **Branch:** `rose/buburosto-phase-2-2-refinement`.
  **HEAD:** `6b8bff1` (local; remoto conferido — `git ls-remote origin
  rose/buburosto-phase-2-2-refinement` = `cc9f95c`, **sem push**).
  **Baseline:** `cc9f95c` (candidato R7, VALIDATION_2_2.md).
- **Motor:** Godot 4.7.2 headless, `--fixed-fps 60`, um processo por vez,
  HOME limpo por corrida, sem `--quit-after`.
- **Veredito: PROGRAMA NÃO FECHADO.** Regressão **16 falhas** (baseline R7:
  12; +4 líquido: +9 novas, −5 melhorias), confirmada numa passada
  independente. As 8 suítes novas do programa passam (0 falhas), mas há
  **duas regressões abertas com causa conhecida** (AUTO ACAO, item 5; rear
  após transição, sem causa fechada) e **o item 6 não removeu as mãos da
  captura oral**. O candidato `6b8bff1` foi empacotado e o ZIP verificado
  por import — com uma ressalva de licenciamento (a atribuição CC BY 4.0
  não vai no ZIP). **Sem validação no S25** — headless não é aprovação no
  aparelho.

Verificação independente do relatório do implementador
(`s25-feedback/S25_FEEDBACK_FINAL.md`): cada item foi conferido no código
(diff por commit) e re-medido. Os números abaixo são os medidos nesta
verificação, no HEAD final `6b8bff1`, cada um reproduzido em duas corridas
idênticas (suítes S25 + regressão). Onde o número do implementador não se
reproduz, está marcado — em dois casos os números dele são de medição
intermediária (após o item 2), não do HEAD final.

## 1. Veredito por item

| Item | Commit | Veredito | Resumo |
|---|---|---|---|
| 1. Peça vai para os lados | `9a53b64` | **VERIFICADO** | aim 0,0° em todas as poses; haste máx. 1,3°; inserção axial oral 0,027→0,123. Ressalva: `chest_close` ainda desloca o tip 95,7 mm lateralmente (fora das barras do teste). |
| 2. Tremor / pose à força | `7ceb59f` | **VERIFICADO COM RESSALVAS** | Pelve pico-a-pico ≤ 15 mm em todas as poses (0 falhas), mas os valores por pose do implementador não se reproduzem no HEAD final (oral 10,5 mm, não 3,9; prone 6,8, não 14,9). Torque segue **saturado (1,0)** em pelve/lombar/peito na oral, rear e prone — a pose continua sendo mantida à força. |
| 3. Cabeça no prone | `748cc63` | **VERIFICADO (melhor que o alegado)** | Centro da cabeça 0,122–0,128 m, rosto de lado — e o ponto mais baixo da cabeça **toca o chão** (0,000 m, apoio "Piso" em 162/240 quadros), não "2–3 cm acima" como alegado. Peito segue a 0,18 m do chão. |
| 4. Câmera presa | `fe03a48` | **VERIFICADO** | Alcance Q1 inalterado (yaw 14°, pitch −58°/+12°); ganhos .30/.25 °/px; 30 px → yaw −9,0°; 500 px → travas exatas; segundo dedo vira câmera com a peça segurada. |
| 5. Fade | `101da6c` + `98b4520` | **VERIFICADO (com efeito colateral)** | `CanvasLayer` 50 + `ColorRect` preto; 0,30 + 0,50 + 0,40 s; teste 14/14. Efeito colateral: o cancelamento de fade ao re-selecionar a pose corrente **pula o `_apply_position`** — é a causa raiz da regressão AUTO ACAO (§4). |
| 6. Mãos de apresentação na oral | `d192434` | **PARCIAL — NÃO VERIFICADO como correção da captura** | O ramo `"low"` foi removido (low_front: `_presentation_hands()` vazio). Mas as duas mãos da captura 1 (oral) **continuam lá**: são o grip L + o rest R de `hand_points()` (contato=="oral"), que o item não tocou. |
| 7. Mão do Sketchfab | `89dbfc4` | **VERIFICADO, COM RESSALVA DE LICENÇA** | `hands_vr.fbx` + textura em `assets/hands/`; slots −50/−51 usam a malha; `partner_hands` nasce `true`; atribuição CC BY 4.0 em `assets/hands/CREDITS.md`. **Ressalva: o `CREDITS.md` NÃO vai no ZIP** — o empacotador exclui todos os `.md`. |

## 2. Item 1 — peça vai para os lados (VERIFICADO)

- **Código conferido:** `drag_penis`, ramo station, zera `aim`/`aim_target`
  (`adult_interaction.gd`, `9a53b64`); `steer` removido dos dois ramos de
  `_place_attached` (oral e vaginal) — a base passa a ser o eixo do alvo.
- **Re-medição** (`s25_piece_lateral_test`, 0 falhas, duas corridas
  idênticas): aim máx. **0,0°** em todas as 7 poses (oral, rear, chair,
  chair_lean, low_front, prone, stand_lean, chest_close); haste máx.
  **1,3°** (axial oral; o implementador alegou 0,0–1,1°); inserção axial
  oral **0,027 → 0,123** (exato); rear 0,035 → 0,158; demais 0,032–0,034 →
  0,143–0,153.
- **Observação (não é falha do teste, mas do objetivo):** no arraste
  lateral em `chest_close` o tip desloca-se **95,7 mm** lateralmente
  (nas demais poses: 5,3–25,8 mm). O teste só barra `aim` (≤ 0,5°) e haste
  (≤ 2,0°) — o deslocamento lateral do tip não tem barra. Se "nunca para
  os lados" vale também para o `chest_close`, falta uma barra (e um fix)
  para esse caso.

## 3. Item 2 — tremor (VERIFICADO COM RESSALVAS)

- **Código conferido:** as quatro remoções estão no código —
  grip de respiração em `_breathing` (só resta `_compose_scale`), feedback
  do `support_response` em `adjust_reference` (bloco removido), inchaço do
  peito em `_compose_scale` (`swell:=1.`, sem o termo de `breath_value`),
  ramo oral de `_position_look` (removido; o vaginal fica). Braços:
  rear S1 (24,60,0)/swing 45; oral `arm_l` (150,120,0)/swing 0;
  `chest_close` preview (10,128,0)/swing 90.
- **Re-medição** (`s25_tremor_test`, 0 falhas, duas corridas idênticas),
  pelve pico-a-pico detrended:

| pose | implementador | **esta verificação** |
|---|---|---|
| oral | 3,9 | **10,5** |
| rear | 6,4 | **3,1** |
| chair | 1,4 | **1,8** |
| chair_lean | 4,4 | **9,3** |
| low_front | 3,1 | **4,1** |
| prone | 14,9 | **6,8** |
| stand_lean | 0,4 | **0,4** |
| chest_close | 0,5 | **0,4** |

  Todas ≤ 15 mm (barra do teste) — o veredito "tremor abaixo da barra"
  está confirmado. Mas os valores por pose do implementador **não se
  reproduzem no HEAD final**: a medição dele é intermediária (log
  `s25-tremor-after-item2m`, após o item 2; os itens 3–7 mudaram as poses
  depois). Os números da tabela acima, no HEAD final, são os válidos.
  A rotação da cabeça na oral segue alta: **rot_p2p 10,08°** (o dele:
  4,67°) — a cabeça ainda balança 10° pico-a-pico na oral, mesmo com a
  pelve quieta.
- **Esforço saturado — CONFIRMADO, e mais extenso que o alegado.**
  Sonda independente (`applied_torque / max_torque`, 60 quadros após
  assentar, em regime permanente):

| pose | pelve | lombar | peito | cabeça |
|---|---|---|---|---|
| oral | **1,000** | **1,000** | **1,000** | 0,331 |
| rear | **1,000** | **1,000** | **1,000** | 0,087 |
| prone | **1,000** | **1,000** | **1,000** | 0,153 |
| chair_lean | 0,000 | 0,007 | 0,010 | 0,162 |
| low_front | 0,047 | 0,010 | 0,013 | 0,292 |
| chest_close | 0,009 | 0,002 | 0,001 | 0,003 |
| stand_lean | 0,011 | 0,001 | 0,001 | 0,001 |
| chair | 0,009 | 0,008 | 0,012 | 0,032 |

  Pelve, lombar **e peito** saturam em 1,000 na oral, rear e prone (o
  implementador alegou pelve/lombar). A pose continua sendo mantida à
  força nessas três poses — o item 2 tirou a oscilação, não o esforço.
  `chair_lean` **não** reproduziu a saturação alegada (máx. 0,162 em
  regime permanente; o log do implementador dizia lombar 1,0 — a sonda
  dele não foi salva no repo, então o método dele não pode ser conferido;
  pode ser transiente de assentamento).
- **Braços fora do alvo — CONFIRMADO.** `s25_arms_test`, 0 falhas
  (duas corridas idênticas): rear cima **−209/−202 mm**; oral mão L à
  boca **167 mm** (o implementador alegou 208–219 mm — a minha medição é
  melhor, mas ainda longe); `chest_close` mãos aos seios **227/225 mm**
  (exato). As mãos passam na barra (< 300 mm) mas ficam a **17–23 cm**
  dos alvos — é o "piso do mecanismo" do implementador, não um alcance.
- **Barra do `s25_arms_test` −200 → −250 mm — RECALIBRAÇÃO JUSTIFICADA,
  não afrouxamento.** A barra foi movida após falha observada, mas com
  medição e margem documentadas, e continua discriminando os dois
  estados: mãos levantadas medem −174…−210 mm (minha corrida: −202/−209)
  e mãos penduradas ~−380 mm (sonda do implementador) — a barra −250 mm
  fica 40 mm acima do pior caso levantado e 130 mm abaixo do pendurado.
  **A barra NÃO foi revertida** (reverter faria o teste reprovar a
  configuração pretendida por variância do mecanismo). Duas correções ao
  rótulo, porém: (a) "acima da altura do joelho" **não corresponde à
  geometria medida** — medi o joelho (shin) a **−640/−695 mm** abaixo do
  peito no mesmo referencial (coxa −434/−463 mm); o joelho está muito
  abaixo de −250 mm, então o rótulo do teste está errado nas duas
  versões da barra e deve ser corrigido; (b) com a barra antiga, a minha
  corrida reprovaria (L −209 < −200) — a recalibração foi, de fato,
  decisiva para o PASS, o que é o motivo de documentá-la aqui com os
  números em vez de escondê-la.

## 4. Item 3 — cabeça no prone (VERIFICADO, melhor que o alegado)

- **Código conferido:** tick prone em `gameplay.gd` (`748cc63`): swing
  120° → **150°**, cabeça (−8,20,0) → **(28,40,0)**.
- **Re-medição** (`s25_prone_head_test`, 0 falhas): cabeça_y **0,128 m**,
  rosto_up **0,03** (o implementador alegou 0,08), mãos 287/310 mm em
  direção à cabeça, y 0,01/0,02, tronco −0,52, pose válida.
- **A cabeça está de fato NO chão — a alegação "2–3 cm acima" está
  errada.** Sonda independente no HEAD final (colisor convexo da cabeça,
  chão y = 0,0): ponto mais baixo da cabeça **mín. −0,002 / máx. 0,004 /
  média 0,000 m em 240 quadros**; centro 0,123–0,128 m; `grounded` em
  **162/240 quadros com apoio "Piso"**. O implementador inferiu "2–3 cm"
  a partir da altura do centro (0,128 m); o colisor convexo (da malha)
  estende-se ~12,5 cm abaixo do centro e toca o chão. O rosto está de
  lado (rosto_up 0,10–0,12; azimute 23–37° em relação à frente do peito).
  Ressalvas: o contato pisca (67% dos quadros com apoio — a cabeça
  encosta mas não assenta de forma contínua); o peito segue a **0,181–
  0,184 m** do chão (centro 0,263–0,269 m) — o peito-no-chão do V4 segue
  exigindo tronco ≈ −0,77, fora da banda postural; decisão do dono.

## 5. Item 4 — câmera (VERIFICADO)

- **Código conferido:** ganhos da estação .12/.10 → **.30/.25 °/px**
  (`camera_overlay.gd`); alcance inalterado — `STATION_YAW` 14°,
  `STATION_PITCH_DOWN` 58°, `STATION_PITCH_UP` 12°; segundo dedo vira
  gesto de câmera (`start_gesture`: `id!=drag_id` em vez de `drag_id<0`).
- **Re-medição** (`s25_camera_test`, 0 falhas): 30 px → yaw **−9,0°**;
  40 px → pitch **+10,0°**; 500 px → travas **−14° / +58° / −12°**
  (exatas); segundo dedo move a câmera com o primeiro segurando a peça.

## 6. Item 5 — fade (VERIFICADO, com efeito colateral)

- **Código conferido:** `CanvasLayer` **50** + `ColorRect` preto em
  `gameplay.gd`; fases 0,30 s (escurecer) → troca no primeiro quadro do
  preto → hold 0,50 s → 0,40 s (clarear); total 1,2 s; `98b4520` reinicia
  o escurecimento para pedido durante o preto (`_fade_switched=false`).
- **Re-medição** (`s25_fade_test`, **14/14**): abertura sem flash preto;
  preto com a pose antiga ainda ativa; troca no preto; segundo pedido
  substitui a pendente; pedido na fase 2 não se perde.
- **Efeito colateral (causa raiz da regressão AUTO ACAO, §9):** ao
  re-selecionar a pose corrente com o fade em curso, `select_position`
  cancela o fade **sem chamar `_apply_position`** — pulando o re-attach
  da peça e o `clear_pose_residual`. Não é só um artefato de teste: no
  jogo, re-tocar a pose corrente no meio de um fade também pularia o
  re-attach (ex.: peça solta com "Soltar" não voltaria ao re-tocar a
  pose).

## 7. Item 6 — mãos de apresentação na oral (PARCIAL)

- **Código conferido:** o ramo `"low"` de `_presentation_hands()` foi
  removido (`d192434`); `low_front` (`"pose":"low"`) cai no ramo de
  contato oral de `hand_points()`. A "oral" **não tem chave `"pose"`**
  (`sex_positions.gd`) — `_present_pose()` retorna `""` e
  `_presentation_hands()` retorna `[]` na oral. **A discrepância do
  implementador está correta.**
- **As duas mãos da captura oral CONTINUAM LÁ — fato medido, não
  opinião.** Sonda independente no HEAD final, peça engajada
  (ATTACHED), contato oral: `hand_points()` retorna **2 mãos** na oral
  **e** na low_front — id **−40 (lado l, curl 0,82**, grip) e id **−41
  (lado r, curl 0,30**, em repouso na base da haste, a 127–138 mm da
  base do pivot). Na captura 1, a mão enrolada na haste é o grip L
  (correto, V7 — deve ficar) e os dedos espalmados à direita da peça são
  o rest R. O `s25_presentation_test` (0 falhas) só verifica que o ramo
  `"low"` não produz mais mãos e que o grip L continua — ele **não**
  verifica a remoção das mãos da captura oral, porque elas nunca vieram
  daquele ramo. **A decisão de remover o rest R é do dono; o fato é:
  ele está lá.**
- O que o item entregou de fato: removeu as duas mãos de apresentação
  da **low_front** (que não é a pose das capturas 1–2). O defeito
  apontado pelo dono ("duas mãos de apresentação na peça na pose oral")
  **não está corrigido** no candidato `6b8bff1`.

## 8. Item 7 — mão do Sketchfab (VERIFICADO, COM RESSALVA DE LICENÇA)

- **Código e arquivos conferidos:** `hands_vr.fbx` (660.000 bytes) +
  `hands_vr_base_color.png` importados em `assets/hands/` com `.import`;
  `procedural_hands.gd`: slots **−50/−51** usam `make_sketchfab_hand`
  (os demais continuam procedurais); `partner_hands` **false → true**
  (`adult_interaction.gd:2856`); atribuição CC BY 4.0 em
  `assets/hands/CREDITS.md` (**PolyOne Studio**, URL do Sketchfab).
- **Re-medição** (`s25_partner_hands_test`, 0 falhas): `partner_hands`
  nasce `true`; `chest_close` e `prone` usam os ids **−50/−51**; slots
  com meta `sketchfab`, malha `SM_HandsVR_Male`, outra mão colapsada
  (escala 0,0,0), dedos para −Z da raiz, palma para +Y, curl **10,5°**
  a 0,4; slot −40 (mão dela) continua procedural.
- **RESSALVA DE LICENÇA — o ZIP não carrega a atribuição.**
  `package_integration.py:249` exclui **todos** os arquivos `.md` do
  pacote (só o `LEIA_PRIMEIRO.md` gerado entra). Conferido no ZIP:
  `assets/hands/` contém só fbx/fbx.import/png/png.import — o
  `CREDITS.md` **não está no candidato**. A malha CC BY 4.0 seria
  distribuída sem a atribuição exigida pela licença. Antes de
  distribuir o ZIP: exceção no empacotador para o `CREDITS.md`, ou a
  atribuição dentro do `LEIA_PRIMEIRO.md` / dos créditos do jogo.

## 9. Regressão — 16 falhas confirmadas (baseline R7: 12)

- **Runner:** `s25-feedback/verify/run_regression_verify.sh` (cópia da
  lógica do implementador, diretório e SUMMARY próprios, retomável).
  Logs `verify/logs/regression/verify-regr-*.log`; resumo
  `verify/logs/regression/SUMMARY_REGRESSION_S25_VERIFY.tsv`. Trava off,
  `partner_hands` ON (default atual). **Uma passada, 22 suítes.**
  **0 `SCRIPT ERROR`** nos 22 logs. Os avisos "Velocidade excepcional"
  repetem-se por suíte com as **mesmas contagens** do implementador
  (ex.: underdesk 14, lateral 14, tremor 14, surface 10) — transiente
  pré-existente, determinístico.

| Suíte | esta verificação | Baseline R7 | Δ |
|---|---|---|---|
| piece_initial_entry_test | **2** | 0 | **+2** |
| adult_present_test | **3** | 1 | **+2** |
| adult_gameplay_test | 1 | 1 | 0 |
| adult_position_test | **3** | 2 | **+1** |
| adult_underdesk_test | 0 | 0 | 0 |
| adult_oral_climax_test | 0 | 0 | 0 |
| presentation_position_test | 0 | 0 | 0 |
| stability_hotfix_test | **0** | 2 | −2 |
| stability_observation_test | **0** | 2 | −2 |
| vitality_test | 0 | 0 | 0 |
| postural_fidelity_test (Rosé) | **3** | 4 | −1 |
| surface_deprecation_test | 0 | 0 | 0 |
| buburosto_postural_fidelity_test | **4** | 0 | **+4** |
| piece_contact_test | 0 | 0 | 0 |
| s25_piece_lateral_test | 0 | — | — |
| s25_tremor_test | 0 | — | — |
| s25_arms_test | 0 | — | — |
| s25_prone_head_test | 0 | — | — |
| s25_camera_test | 0 | — | — |
| s25_fade_test | 0 | — | — |
| s25_presentation_test | 0 | — | — |
| s25_partner_hands_test | 0 | — | — |
| **Total** | **16** | **12** | **+4** |

(+9 novas, −5 melhorias. Nota: o "era 1/era 2" do relatório do
implementador para `presentation_position` e `surface_deprecation`
refere-se a estados intermediários do programa, não à baseline R7 —
na R7 ambas eram 0 e continuam 0.)

### Falhas novas (títulos exatos, conferidos nos logs)

- **piece_initial_entry 2** (baseline 0): "ação da personagem insere
  automaticamente na cavidade genital"; "ação da personagem contabiliza
  satisfação depois da inserção". Medido: AUTO ACAO chair **depth
  −0,053, real=false, sat=0,0**.
- **buburosto_postural_fidelity 4** (baseline 0): "rear apoia depois de
  chair"; "rear apoia depois de low_front"; "rear depois de low_front
  repete o tronco (0,29)"; "low_front depois de rear repete a altura
  (0,212)". Tronco do rear após transição 0,04–0,29 (banda 0,75–0,92).
- **adult_position 3** (baseline 2): **nova** — "o peito respira no
  oral" (item 2 removeu o inchaço; respiração por morph é follow-up);
  as outras duas são de baseline ("o tip fica abaixo dos olhos";
  "a base fica baixa no quadro, presa no quadril").
- **adult_present 3** (baseline 1): **novas** — "a peça é entregue
  entre os seios" (lateral **0,209 m** vs 0,1125, conferido no log) e
  "arrastar move a peça no espaço"; "há contato de seios na
  apresentação" é de baseline.

### Melhorias

- `stability_hotfix` 2 → **0**; `stability_observation` 2 → **0**;
  `postural_fidelity` (Rosé) 4 → **3** (ficam: "chair depois de
  low_front repete a altura (0,143)"; "prone apoia depois de
  low_front"; "chair depois de stand_lean repete o tronco (0,38)").

### AUTO ACAO — causa raiz corrigida (o diagnóstico do implementador está errado)

O implementador atribui a falha à interação do item 1 (remoção do
`steer`) com o portão `pose_near`. **O código refuta isso:**

1. `_zone()` (`adult_interaction.gd`) calcula `depth`/`lateral` só a
   partir da **posição** do tip em relação à âncora — o `steer` só
   rotacionava a base da peça, nunca moveu o tip. Ele não pode afetar
   `pose_near` (que usa a distância tip→`zone.point`).
2. `pose_near` só é calculado com `state != DETACHED`; com a peça
   solta ele fica 0 e `auto_idle` decai — mas isso é consequência, não
   causa.
3. **A causa é o fade (item 5).** A seção 3 do teste solta a peça
   (`detach()`); a seção 4 re-seleciona `"chair"` — a **mesma** pose —
   com o fade da seção 3 ainda em curso (~86–90 ticks decorridos de
   144: fade-out 36 + hold 60 + fade-in 48). Nesse caminho,
   `select_position` trata o pedido como cancelamento e **não chama
   `_apply_position`** (`gameplay.gd`) — então o re-attach de
   `_apply_position:246` (`if adult.state != ATTACHED: reattach()`)
   nunca roda e a peça fica DETACHED.
4. Com a peça DETACHED, `_auto_insertion` retorna no início zerando
   `auto_insert` (`adult_interaction.gd:1909`) — o flex não insere
   (depth −0,053, sat 0,0).
5. **Controle no mesmo teste:** o AUTO ORAL **passa** (depth 0,042,
   real=true, sat 5,62) — porque "oral" é uma pose **diferente**, o fade
   corre de fato, `_apply_position` roda e a peça é re-engajada.

Sem o fade (baseline), `select_position` aplicava na hora e o re-attach
acontecia. O fix pertence ao fade: re-selecionar a pose corrente no meio
do fade deve re-engajar a peça (e rodar `clear_pose_residual`), ou o
cancelamento deve passar por `_apply_position`.

### Nota de higiene de teste

`6b8bff1` duplicou uma asserção em `piece_initial_entry_test.gd`
(linhas 132–133: "cadeira após transição ainda espera fora antes da
ação" duas vezes, idênticas). Passou nas duas corridas aqui, mas se um
dia reprovar contará duas vezes. Remover a duplicata.

## 10. Portões G5 e G6

### G5 — NÃO re-estabelecido (regra de processo)

Corrida única do contato: `pelve_amp` **9,7 mm** (implementador: 7,9 mm;
referência R7: média 32,53 mm). Uma corrida não faz média de 4 — o G5
segue não re-estabelecido neste programa, conforme a regra do dono. (A
queda face à média R7 é coerente com o item 2: `pelve_amp` mede a
amplitude da pelve no regime do prone, e o tremor da pelve caiu.)

### G6 — custo do resolve da peça < 160 µs/tick: PASSA

`custo=` no log do contato (n=6): **máx. 137,6 µs** (implementador:
138,4 µs). Todos < 160 µs.

## 11. Pacote — ZIP do candidato `6b8bff1`

- **Arquivo:**
  `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_6b8bff1.zip`
- **Tamanho:** 49.870.151 bytes (277 arquivos)
- **SHA-256:**
  `471582152061409ab2d5f8a750eb42e3b621e99f57e7ba85d934ac73006ad866`
- **Produzido por:** `DynamicInteraction/package_integration.py --ref
  6b8bff1` a partir do commit limpo (conteúdo via `git archive` na
  revisão). **Não enviado a lugar nenhum. Sem push.**
- **Verificação do ZIP:** extraído em `/tmp/s25-zip-check`,
  `project.godot` na raiz, import `--import --quit` **exit=0**, **0**
  "error" no log; o import da BUBUROSTO repete `queda_labio_mm -15.8`
  (1×) e `verts_boca 435` (1×); `hands_vr.fbx` reimportado sem erro;
  sem `tests`/`tools`/`tutorial`/`authoring`/`.godot`/`.py` no pacote.
  Log em `s25-feedback/verify/logs/verify-zip-import.log`.
- **Ressalva:** o `assets/hands/CREDITS.md` (atribuição CC BY 4.0) **não
  está no ZIP** — o empacotador exclui `.md` (§8). O ZIP é válido como
  build, mas não deve ser distribuído sem resolver a atribuição.

## 12. Caveats que valem

- **A regressão não é 12/12.** 16 falhas, com 2 regressões abertas
  (AUTO ACAO com causa raiz conhecida no fade; rear após transição sem
  causa fechada — saturação de torque do tronco é a hipótese restante,
  mas braços e `adaptive_stance` já foram descartados por medição).
- **O item 6 não removeu as mãos da captura oral.** O rest R
  (id −41, curl 0,30) continua na base da peça na oral — decisão do
  dono pendente.
- **Torque saturado** em pelve/lombar/peito na oral, rear e prone
  (1,000) — a pose continua sendo mantida à força; o item 2 tirou a
  oscilação, não o esforço.
- **Mãos a 17–23 cm dos alvos** (oral 167 mm, `chest_close` 225–227 mm)
  — passam na barra de 300 mm, mas não chegam aos alvos.
- **Cabeça no prone toca o chão**, mas o contato pisca (162/240
  quadros) e o peito segue a 0,18 m do chão.
- **Números do implementador que não se reproduzem no HEAD final:**
  tremor por pose (oral 10,5 não 3,9; prone 6,8 não 14,9; chair_lean
  9,3 não 4,4), oral mão-boca (167 mm, não 208–219), cabeça "2–3 cm
  acima do chão" (toca o chão). Medidos duas vezes, idênticos.
- **Headless não é aprovação no aparelho.** Nada aqui é homologado
  até a validação no Galaxy S25.

## 13. O que ficou (para o dono)

1. **AUTO ACAO** — fix no fade (re-selecionar a pose corrente no meio
   do fade deve re-engajar a peça); o diagnóstico "steer × pose_near"
   está refutado pelo código.
2. **Rear após transição** (4 falhas) — retune/alinhamento de
   referência; hipótese restante: saturação de torque do tronco.
3. **Rest R na oral** — remover `hand_points()` contato=="oral" lado R
   (id −41)? As capturas 1–2 continuam com duas mãos na peça.
4. **Atribuição CC BY 4.0 no ZIP** — `CREDITS.md` fora do pacote;
   resolver antes de distribuir.
5. **Respiração do peito por morph** — "o peito respira no oral"
   (falha nova no `adult_position_test`).
6. **"Peça entregue entre os seios"** (lateral 0,209 m vs 0,1125) e
   "arrastar move a peça" — falhas novas no `adult_present_test`.
7. **Banda postural do prone** — peito-no-chão (V4) precisa de tronco
   ≈ −0,77.
8. **Rótulo da barra dos braços** — "acima da altura do joelho" não
   corresponde à geometria (joelho a −640/−695 mm); corrigir o texto do
   teste (a barra −250 mm em si está justificada).
9. **Deslocamento lateral do tip em `chest_close`** (95,7 mm) sem barra.
10. **Fluido** — fora deste programa; candidato a ajuda do Claude no
    sandbox (só o mecanismo genérico de jato).
