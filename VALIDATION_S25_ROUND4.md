# Validação S25 — rodada de correção 4 (ROSE 1.4.10, BUBUROSTO)

- **Data:** 2026-12-07. **Branch:** `rose/buburosto-phase-2-2-refinement`.
  **HEAD:** `3c13c9e` (local; **sem push**).
  **Base:** `e94a5d2` (rodada 3).
- **Motor:** Godot 4.7.2 headless, `--fixed-fps 60`, um processo por vez,
  HOME limpo por corrida, sem `--quit-after` nos testes. Nenhum render
  nesta verificação (as correções são geométricas/comportamentais; o
  visual no aparelho é o juízo do dono).
- **Veredito: ESCOPO DA RODADA 4 VERIFICADO E FECHADO, COM O ITEM 8
  ABERTO.** Os itens 1–7 do escopo e as limpezas estão **executados e
  re-medidos com sondas próprias** (código conferido por commit + número
  medido de novo, não repetido do implementador); os três spot-checks
  direcionados passam (0 falhas); o ZIP está **verificado**. O item 8
  (clipping da peça) segue **aberto com causa medida** — exige trabalho
  de malha na fase toon/reshape, fora do alcance desta rodada por
  desenho. A **regressão completa foi pulada por decisão do dono
  (2026-12-07 18:02)** e **não é portão desta rodada**: ela passa a
  rodar uma vez por lote, antes de empacotar um ZIP para ele testar.
  Registre-se a tensão: este ZIP (`3c13c9e`) foi empacotado **sem** a
  regressão do lote — as incógnitas conhecidas são o buburosto 6 /
  tremor 2 / postural 2 da corrida incoerente das 20:45, não re-medidas
  na árvore final (ver §15). **Sem validação no S25** — headless não é
  aprovação no aparelho; o dono avalia o projeto em ~15% do objetivo,
  no aparelho (checkpoint 2026-12-07 19:11, decisão dele).

Verificação independente do relatório do implementador
(`s25-feedback/round4/S25_ROUND4_FINAL.md`): cada item foi conferido no
código (diff por commit) e re-medido com sonda própria. Os números
abaixo são os medidos nesta verificação, no HEAD final `3c13c9e`. Onde
o número do implementador não se reproduz exatamente, está marcado —
com a distinção entre "não reproduz o valor" e "não reproduz a
conclusão".

## 1. Veredito por item

| Item | Commits | Veredito | Resumo |
|---|---|---|---|
| 1. chair_lean depreciada | `dfc5f09` | **VERIFICADO** | Registro mantido com `"deprecated":true`; teste de depreciação 0 falhas; jogável tem 8 posições, demais botões habilitados. |
| 2. chest_close vertical, sem mãos | `5aa7226`, `07c02f3` | **VERIFICADO (reprodução exata)** | Eixo **6,05°** da vertical, ponta–meio-seios **0,0677 m**, `hand_points=[]`; boca em repouso **0,004** (fechada). |
| 3. Palma ao agarrar para o corpo | `b63d4af` | **VERIFICADO (sinal; valor exato depende da fase)** | Rear: normal→corpo **0,936**, palma do slot **0,943** (impl. 0,829/0,663); prone −50/−51: **+0,417/+0,806** (impl. +0,552/+0,843) e palma do slot **+0,534/+0,845**. Oral/low_front: ver §4 (mínimo varia por janela). |
| 4. chair horizontal, sem clipping no assento | `ab5ae9f` | **VERIFICADO, custo confirmado** | Haste **76,66° → 9,72°** da horizontal (base medida por mim); haste–assento **0,056 → 0,128 m**; satisfação **16,0 → 8,2** / 240 ticks (~51%, impl. 16,7 → 8,9). |
| 5. rear sem corte automático | `fb73fc8` | **VERIFICADO** | Ativações **0** em 1500 ticks; olho z fica atrás (**−1,272..−1,238**); swing x ±0,07 em torno do `station_eye` (ver §6). |
| 6. Soltar/Apresentar/Adulto removidos com os modos | `1443eea`, `a4c036a`, `81b2c28`, `780777a` | **VERIFICADO, com a disposição confirmada** | Botões/modos sumiram; testes afirmam a remoção; nenhuma barra afrouxada (ver §7). O `look_button` "Soltar olhar" **é outro modo** (só câmera, confirmado em código) e a peça some com o olhar solto (`9dc945e` em vigor). |
| 7. Agarre por lado | `749e358` | **VERIFICADO (pressão só no código)** | `part_at` pega 0/±10/±20 px por lado; `begin_touch=true` por lado, com `touch_part` e mão −42 corretos. Pressão 0,72 confirmada **no código** (`hip_contact.gd:34`), não re-medida ao vivo. |
| 8. Clipping da peça | — | **CONFIRMADO COMO ABERTO, causa confirmada** | skin_pen máx. (triângulo, malha posada): rear **29,7 mm**, prone **29,1 mm**, chair **30,8 mm** (impl. 31/29/28). Linha central a **0,2–15,8 mm** da pele fechada — sem abertura modelada, qualquer haste engajada cruza a pele na entrada. |
| 9. Limpezas | `c664ead`, `5c2edec` | **VERIFICADO** | `foot_lock`/`FOOT_LOCK` **0** ocorrências, arquivo sumido; 4 funções mortas **0** ocorrências. |
| 10. Correções de fechamento | `81b2c28`, `780777a`, `3c13c9e` | **VERIFICADO** | As 4 existem no código e nos testes; nenhuma quebra nada (spot-checks §12). |
| 11. Spot-checks direcionados | — | **7/7 com 0 falhas, 0 SCRIPT ERROR** | `piece_initial_entry`, `adult_oral_climax`, `s25_presentation`, `chair_lean_deprecation`, `stability_hotfix`, `adult_present`, `piece_contact` — todos 0 na árvore final `3c13c9e`. |
| 12. G5 / G6 | — | **G5 NÃO MEDIDO; G6 PASSA DESTA VEZ** | G6 máx. **154,6 µs** (< 160) na minha corrida do `piece_contact` — passa, apesar do processo Godot alheio ainda rodando. G5: só o ponto único `pelve_amp=10,7 mm` (rodada 3: média 10,9 mm). |
| 13. ZIP | — | **VERIFICADO** | SHA-256 recomputado **idêntico ao alegado**; 49.847.621 bytes, 277 arquivos; import exit=0, 0 "error"; BUBUROSTO repete `queda_labio_mm -15.8` e `verts_boca 435`; cena principal 180 quadros exit=0, 0 `SCRIPT ERROR`. |
| 14. Regressão das 20:45 | — | **CONFIRMADO COMO NÃO COERENTE** | Rodou 20:45–20:58; os commits `07c02f3` (21:13), `1443eea` (21:15), `a4c036a` (21:17), `81b2c28`/`780777a` (21:45) e `3c13c9e` (21:51) são **todos posteriores**. Não usada como portão nem como resultado. |

## 2. Item 1 — chair_lean depreciada (VERIFICADO)

- **Código conferido:** `sex_positions.gd:41` — registro mantido com
  `"deprecated":true`, mesmo padrão D5/Surface; `ORDER` continua com
  as 10 posições.
- **Spot-check próprio** (`r4v-target-chair_lean_deprecation_test.log`):
  **0 falhas**. O teste afirma: registro com 10 posições, `chair_lean`
  marcada como depreciada, lista jogável com 8 (surface e chair_lean
  fora), botão da chair_lean desabilitado e marcado "depreciada",
  demais botões habilitados, `select_position("chair_lean")` rejeitada
  (fica `free`). "Nenhuma outra pose quebra" é o que esse teste cobre
  + os 7 spot-checks do §7, todos 0 falhas.

## 3. Item 2 — chest_close vertical, sem mãos (VERIFICADO, reprodução exata)

- **Código conferido (diff `5aa7226`):** ramo `zone_mode=="chest"` em
  `_place_attached()` — haste segue o "up" do peito, tip no decote
  acima do ponto médio dos seios (`CHEST_TIP_UP:=.08`); `_present_point`
  ("chest") usa o mesmo ajuste; ramo "chest" removido de
  `_presentation_hands()`; âncora `breast` (ponto médio) adicionada e
  zona "chest" mapeada para ela (antes caía no fallback da Rosé).
- **Medição própria** (`r4v-probe-main.log`):
  eixo vs vertical **6,05°** (impl. 6,05°), ponta–meio-seios **0,0677 m**
  (impl. 0,0677 m), `hand_points=[]`, `zone_mode=chest`,
  `contact=breast`. **Os dois números reproduzem exatamente.**
- **Commit `07c02f3` (boca fechada no contato de peito em repouso):**
  o piso de boca 0,14 em `_reactions()` agora só aplica quando o
  contato não começa com "breast". Medido: boca (`mouth_open` /
  `Mouth_Open01`) **0,004** na chest_close assentada — fechada.
  `stability_hotfix_test` 0 falhas no meu spot-check (era 2 na corrida
  incoerente das 20:45, antes do `07c02f3`).

## 4. Item 3 — palmas para o corpo (VERIFICADO, com ressalva de fase)

- **Código conferido (diff `b63d4af`):** a `normal` virou a direção da
  palma (para dentro do corpo) nas fontes (`hand_item` em
  `gameplay.gd`, mão de toque em `adult_interaction.gd`) e o sinal do
  deslocamento foi invertido nos dois consumidores (`procedural_hands.sync`,
  `_hand_dent`) — a posição da mão fica byte-idêntica, só a orientação
  gira 180°. O ramo prone **não** foi invertido (a câmera fica na
  extremidade oposta, então o sentido antigo já apontava para dentro).
- **Medição própria — rear (toque em `glute_l`):**
  `normal_into_body_dot` **0,936** (impl. 0,829),
  palma do slot **0,943** (impl. 0,663). O sinal e a conclusão
  reproduzem; o valor exato depende da fase do ciclo e do pixel do
  toque (meu slot ficou em (−0,224, 0,616, −0,182), o dele em
  (−0,147, 0,534, −0,226)).
- **Medição própria — prone (ids −50/−51, com `touch_part` limpo):**
  normal→corpo **+0,417 / +0,806** (impl. +0,552/+0,843),
  palma do slot **+0,534 / +0,845**. **As duas palmas apontam para
  dentro do corpo.** O −50 não reproduz o valor exato (0,417 vs 0,552)
  — é fase do ciclo, não divergência de mecanismo. (Nota de método: a
  minha primeira sonda não imprimiu os ids do prone porque eu limpava
  só `touch_id=-99` sem limpar `touch_part` — e `hand_points()`
  retorna só a mão de toque enquanto `touch_part!=""`. Bug da sonda,
  não do produto; corrigido na sonda de foco.)
- **Medição própria — palma real dela na oral/low_front (o ponto que
  diverge):** o mínimo palma→grip **varia por janela e por estado** —
  oral mín. **0,074 m** e **0,103 m** em duas corridas; low_front mín.
  **0,022 m** (fresh), **0,008 m** (após oral), e **0,248 m** numa janela
  com um `touch_part="glute_l"` residual ativo da sessão. Os números do
  teste, nas condições do próprio teste, **reproduzem exatamente**
  (`s25_presentation_test`: low_front **0,063 m**, oral **0,074 m** —
  ver §12). Conclusão: o seguidor chega ao grip (mín. até 0,008 m), mas
  o mínimo é sensível à janela/ao estado — a barra de 0,10 m mede o
  mínimo, não o equilíbrio, mesma ressalva da rodada 3 (§5 do
  VALIDATION_S25_ROUND3). Não há evidência aqui de que o mecanismo
  tenha piorado; há evidência de que o número não é estável.

## 5. Item 4 — chair horizontal (VERIFICADO, custo confirmado)

- **Código conferido (diff `ab5ae9f`):** `CHAIR_INWARD_WEIGHT:=0.15`
  só para a chair (antes 0,90 no mesmo ramo que rear/stand_lean).
- **Medição própria — HEAD, duas corridas:** haste **9,78° / 9,72°**
  da horizontal (impl. 9,7°); haste–assento **0,1131 / 0,1275 m**
  (impl. 0,1242 m; raio 0,031 m); zona vaginal lateral **0,039 /
  0,065**, profundidade **0,011 / 0,020** (varia com a fase, contato
  `vaginal` nas duas); satisfação **7,9 / 8,2 por 240 ticks**
  (impl. 8,9).
- **Medição própria — BASE `e94a5d2`** (cópia limpa por `git archive`,
  import próprio, mesma sonda): haste **76,66°** (impl. 76,5°),
  haste–assento **0,0559 m** (impl. 0,0447 m — mesma ordem; acima do
  raio 0,031 m na minha janela, então o "raspar" da base é dependente
  de fase, não interseção em todo instante), satisfação **16,0 /
  240 ticks** (impl. 16,7).
- **Custo confirmado:** **16,0 → 8,2** (impl. 16,7 → 8,9) — ~51% da
  taxa de satisfação, o preço honesto da geometria horizontal (menos
  profundidade ao longo do `inward`). Contato e satisfação se mantêm.

## 6. Item 5 — rear sem corte automático (VERIFICADO, com nota de método)

- **Código conferido (diff `fb73fc8`):** o relógio do corte (`cut_time`,
  `CUT_PERIOD 20 / CUT_START 9 / CUT_LENGTH 4`) não anda mais;
  `cut_active` fica falso; constantes + ramo do overlay ficam
  dormentes para um gatilho explícito futuro.
- **Medição própria — fresh + 600 ticks extras após o assentamento:**
  ativações **0** em 1500 ticks; olho z **[−1,272, −1,238]** (fica
  atrás; impl. [−1,308, −1,271]); olho x **[−0,284, −0,143]**.
- **Nota de método (importante):** o olho x absoluto **não é
  comparável entre corridas** — o `station_eye` senta em x diferente
  por corrida (o meu: −0,214; o dele: −0,047), porque a estação segue
  o corpo, que oscila lateralmente no ciclo. Referenciado ao
  `station_eye`, o swing é **±0,07 m nos dois casos**. A minha primeira
  sonda mediu x [−0,499, +0,206] porque incluía o blend da câmera
  vindo da chair (o assentamento por pelve não espera a câmera); com
  600 ticks extras o intervalo fecha. O que está verificado: **0
  ativações e o olho sempre atrás**.

## 7. Item 6 — Soltar/Apresentar/Adulto removidos (VERIFICADO; a disposição resiste ao exame)

- **Código conferido:** botões `Soltar`/`Apresentar`/`Adulto` sumiram
  do HUD; `detach()`/`reattach()`/`toggle_attach()`, `State.ATTACHED/
  DETACHED` do adulto, `grip_*`, `DROPPED_HEIGHT`, `detach_button`,
  `mode_button`, `present_button`, `_held_contact()`/`_grip_goal()`/
  `_grip_kind()`, tecla P — **0 ocorrências** no `adult_interaction`
  (grep). `blocks_input()` do adulto virou `false`. Testes afirmam a
  remoção (`adult_gameplay_test:29-30`, `adult_position_test:113-117`,
  `adult_present_test:27`, `adult_oral_climax_test:141`,
  `piece_initial_entry_test:106`). Barras de satisfação e profundidade
  mantidas; nenhuma barra afrouxada nos diffs de teste conferidos
  (`780777a` — as sincronizações viram asserções de remoção).
- **A disposição — `actions_view.gd:139` (`look_button` "Soltar olhar"/
  "Voltar ao quadro") e o estado `detached` de `observation.gd` — foi
  checada com rigor e CONFIRMA-SE como outro modo:**
  - `toggle_observation()` (`gameplay.gd:1274`) só chama
    `observation.release()`/`restore()` + `update_camera()` +
    `refresh_actions()` — **nunca toca na peça nem no adulto**.
  - `observation.release()` só move a câmera (recua `FREE_PULL:=0,9` m,
    mira o centro do corpo, FOV 55°) e põe `detached=true`.
  - Em `_physics_process`, com `observation.detached`, o early-return
    da estação é pulado mas `stimulus`/`hip_contact`/`cloth`/
    `adult.step(dt)` **continuam rodando** — a ação continua.
  - O tooltip do botão diz: "A ação continua. Isto só solta ou
    devolve a câmera."
  - A decisão do dono de esconder a peça com o olhar solto (`9dc945e`)
    **permanece em vigor**: `pivot.visible = not _viewing_free() and
    not (...)` (`adult_interaction.gd:1586`), recalculada a cada tick;
    o log de freelook do implementador confirma
    (visível → invisível ao soltar → visível ao voltar).
  - Restos de "detach" em `gameplay/`: todos são `observation.detached`
    (o modo free-look) ou comentários sobre ele — `gameplay.gd:277`
    (comentário), `gameplay.gd:1275/1286/1331/1332`,
    `sex_positions.gd:204`, `buburosto_vitality.gd:39`,
    `adult_interaction.gd:1582` (comentário). Os `State.ATTACHED` de
    `interaction.gd`/`mobile/touch_lab.gd`/`direct/direct_lab.gd` e o
    sinal `detached` do tecido são **outros sistemas** (demo de doce,
    labs, roupa), corretamente intocados. A alegação do implementador
    ("só observation.detached + 1 comentário") é imprecisa na letra —
    há vários usos de `observation.detached` — mas correta na
    substância: **nenhum resto do modo de desengatar a peça**.

## 8. Item 7 — agarre por lado (VERIFICADO, pressão só no código)

- **Código conferido (diff `749e358`):** `part_at()` — limite da
  nádega 14 → **26 px** (igual ao do seio).
- **Medição própria (rear, `part_at` por offset de pixel):**
  `glute_l` pega em **0/±10/±20 px** e falha em +30 px; `glute_r`
  igual. `begin_touch=true` para cada lado, com `touch_part` correto
  (`glute_l`/`glute_r`) e mão **−42** em `hand_points()`.
- **Ressalva:** a pressão **0,72** não foi re-medida ao vivo por mim
  (o `hip_contact.begin` exige um dicionário de hit por raycast, que
  minha sonda não constrói) — ela é uma constante no código
  (`hip_contact.gd:34`, `held[id]={... "pressure":.72}`) e aparece no
  log do implementador. A independência por lado (o comportamento que
  o dono pediu) foi medida ao vivo; a pressão, só conferida no código.

## 9. Item 8 — clipping da peça (CONFIRMADO COMO ABERTO, causa confirmada)

- **Método próprio (não o do implementador):** malha `Corpo`
  (14.106 vértices, 25.378 triângulos) posada no CPU por skinning
  (`Skin` + `bone_global_pose`, 8 influências/vértice — verificado:
  somas de pesos = 1,000 no stride 8; no stride 4 o vértice 1 soma
  0,000), distância do ponto da haste ao **triângulo** mais próximo
  (não só ao vértice). `skin_pen = max(0, 0,031 − skin_d_tri)`.
  Amostras tip→base, poses rear/prone/chair, com contato `vaginal`
  confirmado antes de medir.
- **Medição própria (corrida corrigida, `r4v-probe-skin2.log`):**

  | pose | skin_pen máx. (tri) | impl. | skin_d_tri ao longo da haste |
  |---|---|---|---|
  | rear | **29,7 mm** | 31 mm | 1,3–12,8 mm |
  | prone | **29,1 mm** | 29 mm | 1,9–15,8 mm |
  | chair | **30,8 mm** | 28 mm | 0,2–7,8 mm |

- **Causa confirmada, com uma correção de faixa:** a linha central da
  haste corre a **0,2–15,8 mm** da pele perineal/pélvica fechada ao
  longo do comprimento engajado (o implementador alegou "2–8 mm" — a
  minha faixa é mais larga: o mínimo é 0,2 mm na chair, o máximo
  15,8 mm no prone). Como o raio da haste é 31 mm, a penetração visual
  é ~raio em vários pontos — a haste cruza a pele fechada na entrada,
  porque **a malha não tem abertura modelada**. Afastar a haste
  quebraria o contato (margem de profundidade do chair ~0,012–0,020 m,
  ver §5). Exige trabalho de malha na fase toon/reshape + checagem
  visual no S25. **Nenhum fix falso foi feito** (confirmado: nenhum
  commit da rodada toca a geometria da entrada).
- **Nota de método:** a minha primeira corrida da sonda usou stride 4
  e produziu `skin_d_tri > skin_d_vert` (impossível) — bug meu,
  descartado; só a corrida com stride 8 (somas de pesos = 1,000)
  conta, e nela `skin_d_tri ≤ skin_d_vert` em todas as amostras. A
  primeira corrida da chair também mediu um estado não engajado
  (`contact=""`) por assentamento curto; refeita com engajamento
  confirmado.

## 10. Item 9 — limpezas (VERIFICADO)

- `foot_lock` / `FOOT_LOCK`: **0 ocorrências** em toda a árvore
  (`*.gd`); `gameplay/foot_lock.gd` não existe.
- `_lift_pelvis` / `_open_thighs` / `_lean_along` / `_lean_chest`:
  **0 ocorrências**. A AGENTS.md do checkout já proíbe chamá-las.
- Sem efeito visual esperado (a trava já estava desligada) — a
  remoção é limpeza, não correção de semelhança.

## 11. Item 10 — correções de fechamento (VERIFICADO)

1. **`_resolve_reset()` na troca de posição** — existe em
   `_apply_position` (`gameplay.gd:281`), com o comentário da rodada:
   a troca é um corte, e sem o `detach` nada mais limpava o dent oral
   na saída do oral. `_resolve_reset()` apaga só o dent oral
   (`adult_interaction.gd:1399`).
2. **Apagar dent E alvo do dent oral antes das seções encenadas** —
   `adult_oral_climax_test.gd:48-49` apaga `dent_values["oral"]` **e**
   `dent_targets["oral"]`; barras inalteradas (.12 / .02). O segundo
   erase é necessário porque `_dent` reconstrói o dent a partir do
   `dent_targets` (DENT_IN_RATE 0,025/s).
3. **Zerar satisfação após teleportar o pivô ao olho** —
   `piece_initial_entry_test.gd:181` (`adult.satisfaction=0.` após o
   teleporte, antes dos 35 ticks medidos); barra (== 0) inalterada.
4. **Remover janelas duplicadas de palm-gap** —
   `s25_presentation_test.gd` tem uma única janela por pose
   (low_front §81-83, oral §89-91); os comentários (§93, §136)
   registram que a segunda janela media o mesmo estado engajado e sua
   premissa (ciclo detach/reattach) sumiu com o modo.
- Nenhuma das 4 quebra nada: os 7 spot-checks do §12 passam com 0
  falhas na árvore final.

## 12. Item 11 — spot-checks direcionados (7/7, 0 falhas)

Runner `verify/scripts/run_targeted_verify.sh`, na árvore final
`3c13c9e`, HOME limpo por suíte, **0 `SCRIPT ERROR`** em todos os
logs (`verify/logs/r4v-target-*.log`):

| Suíte | esta verificação | Implementador (árvore final) |
|---|---|---|
| piece_initial_entry_test | **0** | 0 (era 1 — corrigido) |
| adult_oral_climax_test | **0** | 0 (era 3 — corrigido) |
| s25_presentation_test | **0** | 0 (era 2 — corrigido) |
| chair_lean_deprecation_test | **0** | 0 |
| stability_hotfix_test | **0** | 0 (confirma `07c02f3`) |
| adult_present_test | **0** | 0 |
| piece_contact_test | **0** | 3 (só G6 — ver §13) |

- Os valores do próprio `s25_presentation_test` reproduzem os do
  implementador: low_front **0,063 m**, oral **0,074 m** (impl. 0,063 /
  0,067 m).
- **Não re-medi nesta verificação:** `adult_position_test` (3) e
  `adult_gameplay_test` (1) — pré-existentes desde a rodada 3; os
  números são a alegação do implementador, não medição minha. Também
  não re-medi `s25_tremor`, `postural_fidelity` nem
  `buburosto_postural_fidelity` (ver §15).

## 13. Item 12 — G5 / G6

- **G5 (média de 4 corridas ≤ 42 mm): NÃO MEDIDO nesta rodada** (por
  decisão — não rodar suítes só para obtê-lo). Ponto único da corrida
  do `piece_contact`: `pelve_amp=10,7 mm` (rodada 3: média 10,9 mm).
- **G6 (custo < 160 µs/tick): PASSA DESTA VEZ.** Na minha corrida do
  `piece_contact_test` (0 falhas): chair **154,6**, low_front 143,5,
  prone 131,4, rear 137,1, stand_lean 149,1, oral 140,6 µs — máx.
  **154,6 µs**. O implementador mediu 179,0 / 177,4 / 169,0 µs na
  corrida das 21:45–21:50, com um processo Godot alheio
  (`test_foot_blowup.gd`, sandbox) em paralelo. **Esse processo ainda
  rodava durante a minha corrida** (PID 1777, ~2 h de execução) e o G6
  passou mesmo assim — o portão é sensível à carga da VM, não a
  regressão de código (nenhuma mudança da rodada 4 toca o resolvedor).
  Dent na mesma corrida: vaginal=21,0 mm, VaginaOpen=1,0, depth=0,019;
  `pen=0,0 mm` em todas as posições.

## 14. Item 13 — ZIP do candidato `3c13c9e` (VERIFICADO)

- **Arquivo:**
  `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_3c13c9e.zip`
- **Tamanho:** 49.847.621 bytes (277 arquivos) — exato ao alegado.
- **SHA-256 (recomputado):**
  `0349e886fecbc0aedf1d4fe043547c64c5a43e9f8633fe4ba66f10af5aab7e40`
  — **idêntico ao alegado**.
- **Conteúdo:** `project.godot` na raiz; sem `tests/`/`tools/`/
  `tutorial/`/`authoring/`/`.godot/`/`.py`; só dois `.md`:
  `LEIA_PRIMEIRO.md` e `assets/hands/CREDITS.md`; sem `foot_lock`.
- **Verificação do ZIP (nesta verificação):** extraído em
  `/tmp/r4v-zip-check` (removido após o uso), import
  `--import --quit` **exit=0**, **0** "error" no log
  (`verify/logs/r4v-verify-zip-import.log`); o import da BUBUROSTO
  repete `queda_labio_mm -15.8` (1×) e `verts_boca 435` (1×);
  cena principal (`res://gameplay/main.tscn`) subida headless por 180
  quadros, **exit=0**, 0 `SCRIPT ERROR`
  (`verify/logs/r4v-verify-zip-main-scene.log`).
- **Ressalva menor (mesma das rodadas 2 e 3):** o log da cena principal
  contém só o banner do Godot — não há no log evidência textual da
  corrida de 180 quadros (exit=0 e 0 `SCRIPT ERROR` são a evidência).
  O import — o portão do pacote — passou com evidência completa.
- **Não enviado a lugar nenhum. Sem push.**

## 15. Item 14 — a corrida de 22 suítes das 20:45 (NÃO COERENTE, confirmado)

- `logs/regression/SUMMARY_REGRESSION_S25_ROUND4.tsv`: **18 falhas**,
  0 SCRIPT ERROR (buburosto 6, adult_position 3, stability_hotfix 2,
  postural_fidelity 2, s25_tremor 2, piece_contact 2, adult_gameplay 1).
- **Timestamps provam a incoerência:** a corrida rodou **20:45–20:58**
  (`regression-runner.out`, mtimes dos logs), mas os commits
  `07c02f3` (21:13), `1443eea` (21:15), `a4c036a` (21:17),
  `81b2c28`/`780777a` (21:45) e `3c13c9e` (21:51) são **todos
  posteriores**. A corrida mediu uma árvore sem a remoção do Adulto/
  Apresentar, sem o `07c02f3` e sem a remoção do Soltar — e com arquivos
  sendo editados ao vivo. **Não usada como portão nem como resultado
  de regressão.** Em particular: o `stability_hotfix` 2 e o
  `piece_contact` 2 dessa corrida estão explicados (pré-`07c02f3` e
  dent pré-fechamento) e ambos medem **0 na árvore final** (§12);
  o buburosto 6 / tremor 2 / postural 2 **não foram re-medidos** na
  árvore final e seguem como incógnitas conhecidas até a regressão do
  lote.

## 16. Caveats que valem

- **A regressão completa foi pulada por decisão do dono (2026-12-07
  18:02) e não é portão desta rodada.** Ela passa a rodar uma vez por
  lote, antes de empacotar um ZIP para ele testar. Este ZIP foi
  empacotado sem ela — ver §15 para as incógnitas que ficam.
- **O mínimo palma→grip não é um número estável** (§4): medi 0,008–
  0,248 m em janelas/estados diferentes para as mesmas poses; o teste
  mede o mínimo nas condições dele e passa (0,063/0,074 m). A barra
  não prova o equilíbrio assentado — mesma ressalva da rodada 3.
- **Os valores de palma no prone/rear e de zona no chair dependem da
  fase do ciclo** — o sinal (para dentro do corpo / contato) reproduz;
  o valor exato, nem sempre (prone −50: 0,417 vs 0,552 alegado).
- **O olho x da rear só é comparável referenciado ao `station_eye`**
  (§6) — e o assentamento por pelve não espera o blend da câmera.
- **G6 passou desta vez (154,6 µs máx.), mas segue no limite do
  relógio** desta VM; havia processo Godot alheio em paralelo durante
  esta verificação. Não é regressão de código.
- **G5 não foi medido** — só o ponto único 10,7 mm.
- **A pressão 0,72 do agarre por lado foi conferida no código, não
  medida ao vivo** (§8).
- **Números do implementador que se reproduzem exatamente:** SHA-256
  do ZIP; tamanho/arquivos; chest 6,05° / 0,0677 m / `hand_points=[]`;
  gaps do `s25_presentation_test` (0,063 / 0,074 m); chair base 76,66°
  e satisfação base 16,0; 0 ativações do corte; foot_lock/funções
  mortas 0; skin_pen 29–31 mm nas três poses.
- **Números que NÃO se reproduzem exatamente (mesma conclusão):**
  palma rear 0,936/0,943 vs 0,829/0,663; prone −50 0,417 vs 0,552;
  satisfação chair 7,9–8,2 vs 8,9; haste–assento base 0,0559 vs
  0,0447 m; olho x/z absolutos da rear; G6 154,6 vs 179,0 µs (a meu
  favor); faixa de skin_d 0,2–15,8 mm vs "2–8 mm" alegados.
- **Headless não é aprovação no aparelho.** Nada aqui é homologado até
  a validação no Galaxy S25.

## 17. O que ficou (para o dono)

1. **Item 8 (clipping da peça) — aberto, com causa medida (§9).**
   Precisa de trabalho de malha (abertura modelada) na fase
   toon/reshape + checagem visual no S25. Não é fechável por código
   de posicionamento sem quebrar o contato.
2. **Regressão do lote não rodada na árvore final** — buburosto 6 /
   tremor 2 / postural 2 da corrida incoerente seguem não medidos em
   `3c13c9e`. Rodar uma vez antes do próximo ZIP, por lote.
3. **Pré-existentes não re-medidos aqui:** `adult_position` 3,
   `adult_gameplay` 1 (alegação do implementador, inalterados desde a
   rodada 3).
4. **G5 não medido** — medir na próxima passada do lote (média de 4).
5. **Grip na haste / mão dela na oral — ADIADO**, fora da rodada 4,
   intocado (o mínimo palma→grip varia por janela, §4).
6. **Olhar para trás ~0° vs alvo V15 ~135°; prone em rampa + estação
   em close extremo; chair sem encosto; stand_lean ereta; ambiente
   vazio** — fora do escopo, herdados.
7. **Sem validação no S25** — nada desta rodada foi homologado no
   aparelho; headless + ZIP verificado não são aprovação.

## 18. Arquivos desta verificação

- Relatório: `~/workspace/rose-1.4.10/phase-2-2/VALIDATION_S25_ROUND4.md`
  (este arquivo).
- Runner de spot-check:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round4/verify/scripts/run_targeted_verify.sh`
- Sondas próprias:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round4/verify/scripts/r4v_probe_main.gd`,
  `r4v_probe_focus.gd`, `r4v_probe_chair.gd`, `r4v_probe_skin.gd`,
  `r4v_probe_diag.gd`
  (cópias temporárias em `tests/` **removidas após o uso** — árvore
  conferida limpa, HEAD `3c13c9e`, 0 mudanças rastreadas, sem push).
- Logs: `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round4/verify/logs/`
  (`r4v-probe-main.log`, `r4v-probe-focus.log`,
  `r4v-probe-chair-head.log`, `r4v-probe-chair-base.log`,
  `r4v-base-import.log`, `r4v-probe-diag.log`,
  `r4v-probe-skin.log` [descartado — bug de stride, ver §9],
  `r4v-probe-skin2.log`, `r4v-target-*.log` (7 suítes),
  `r4v-verify-zip-import.log`, `r4v-verify-zip-main-scene.log`).
- A cópia da base `e94a5d2` usada na comparação da chair foi removida
  após o uso; reproduzir com `git archive e94a5d2
  DynamicInteraction/game` + `--import --quit`.
- A cópia extraída do ZIP (`/tmp/r4v-zip-check`) foi removida após o uso.
