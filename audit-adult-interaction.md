# Auditoria — `adult_interaction.gd` (ROSE 1.4.10, BUBUROSTO)

- **Arquivo:** `DynamicInteraction/game/gameplay/adult_interaction.gd` — 2688 linhas
- **Branch:** `rose/buburosto-phase-2-2-refinement`, HEAD `6980250` (confirmado por `git rev-parse`)
- **Método:** somente leitura; `muse.read` integral + `grep -rn` no repo inteiro (incl. `tests/`, `tools/`, `direct/`, `diagnostics/`)
- **Arquivos de apoio lidos (só o necessário):** `gameplay/gameplay.gd` (24 chamadas `adult.*`), `gameplay/sex_positions.gd`, `gameplay/procedural_hands.gd`

---

## 1. Seções / responsabilidades

| Bloco | Linhas | Funções principais | Depende de |
|---|---|---|---|
| Cabeçalho/docs + sinais | 1–21 | `satisfaction_full`, `ejaculated` | — |
| Constantes de sintonia (peça, zona, inserção, autonomia, dent, rosto) | 23–128 | — | — |
| Âncoras por personagem | 129–153 | `ANCHORS`, `BUBUROSTO_ANCHORS`, `CHEST_MORPHS`, `HIP_MORPHS` | `core.leg` (escala) |
| Dent por lado (N5) | 161–186 | consts `HAND_DENT_*` | `game.hand_contacts()`, `ContactQuery` |
| Grupos de rosto/piscar | 188–200 | `FACE_GROUPS`, `BLINK_GROUPS` | `morph_cache` (malha `Model`) |
| Estado (membros) | 202–368 | ~70 `var` | `game`, `camera`, `core`, `sk`, `profile`, `muscles` |
| `configure` + construção (malha, saliva, boca, spray, cum, sensor, HUD) | 370–763 | `configure`, `_build_mesh`, `_build_saliva`, `_bind_face`, `_bind_mouth`, `_mouth_point`, `_build_cum`, `_cum_burst`, `_cum_step`, `_build_sensor`, `_build_hud`, `blocks_input`, `Reseta`, `_build_procedural` | `game.get_node("Model")`, `core.ids`/`core.skin`, `muscles.segment_layer` |
| Repouso / base da peça | 794–815 | `_posed`, `_rest`, `_rest_tilt`, `_tip_basis`, `_tip_reach` | `game.positions.id`, `game.framing` |
| Posicionamento na estação (o maior bloco de decisão) | 816–964 | `_place_attached` (149 linhas) | `game.framing.station_*`, `game.positions.id`, `_bone_frame`, `anchor()` |
| Estação / câmera / avanço | 965–1057 | `pin_station_piece`, `_viewing_free`, `_view_anchor`, `_pose_active`, `oral_advance`, `_station_lens_transform`, `_station_target`, `_pose_standoff`, `_max_insert`, `_pose_advance`, `_character_acting`, `_pose_engaged`, `_lens_transform`, `_station`, `cam_reach`, `attach_to`, `cam_tip` | `game.framing`, `game.positions.POSITIONS`, `game.composer.actions`, `game.transition_from` |
| Âncoras / ossos | 1058–1113 | `_phys_sk`, `_is_buburosto`, `_anchor_local`, `_model_basis`, `_bone_frame`, `_bone_point`, `anchor`, `rear_horizontal`, `anchors` | `core.ids`, `core.skin`/`sk`, `core.bodies` |
| Toque / arraste / mira | 1114–1296 | `_screen`, `_ray_distance`, `part_at`, `_penis_hit`, `begin_penis_touch`, `begin_touch`, `begin_grip`/`begin_grab`, `has_touch`, `drag_touch`, `drag_penis`, `_depth_axis`, `end_touch`, `cancel_touch`, `touching` | `camera` (projeção), `core.bodies` |
| Zonas / contato / satisfação / ejaculação | 1298–1443 | `set_zone`, `_zone_matches`, `_zone_radius`, `_favored`, `_overlap_kind`, `_zone`, `stimulate`, `_ejaculate` | `sensor` (Area3D), `core.bodies` |
| Resolvedor R5 (D2/D3) | 1434–1592 | `_resolve_reset`, `_resolve_piece`, `_finish_resolve` | `ContactQuery`, `game.cloth.envelope`, `game.positions.id` |
| Tick principal | 1594–1678 | `step` (85 linhas) | tudo acima; chama ~15 subsistemas por tick |
| Contato oral / inserção automática | 1679–1754 | `_oral_box_ok`, `_zone_ok`, `_oral_feeding`, `_auto_insertion` | `game.transition_from`, `_character_acting` |
| Contato real / lean / tracking | 1755–1870 | `_real_contact`, `_attached_contact`, `_contact_kinds`, `_follow_near`, `_lean`, `_oral_track`, `_nearest_kind` | `core.apply_grip` |
| Arraste de parte (por lado) | 1871–1890 | `_drag_part` | `core.apply_grip`, `core.bodies.pelvis.apply_central_force` |
| Humor / autonomia under-desk | 1891–1997 | `_mood`, `_autonomy`, `_auto_head`, `_chest_jiggle`, `_saliva_step`, `_oral_near` | `core.apply_grip`, `_zone` |
| Reações / dent | 1998–2226 | `_reactions` (98 linhas), `_dent`, `_hand_dent` (81 linhas), `_dent_write` | `game.hand_contacts()`, `game.hip_contact.driver_press`, `morph_cache` |
| Maxilar / respiração / pose traseira / olhar | 2227–2361 | `_oral_jaw`, `_breathing`, `_position_pose`, `_position_look` | `core.apply_grip`, `core.bodies.pelvis` |
| Apresentação | 2362–2472 | `_present_pose`, `clear_pose_residual`, `_presentation`, `_nudge`, `_flat`, `_glance`, `_glance_lens`, `_show_chest`, `_rest_chest`, `_presentation_hands` | `game.positions.POSITIONS` |
| Tremor / defaults / piscar | 2474–2527 | `_shudder`, `_apply_defaults`, `_face_value`, `blink` | `core.bodies` |
| Grip oral (mão real dela) / mãos visuais | 2528–2653 | `_oral_grip_point`, `_follow_oral_grip`, `_grip_finger_bones`, `_set_grip_fingers`, `hand_points`, `_hand`, `_hand_partner` | `core.skin` (ossos dos dedos), `procedural_hands.sync` (via `gameplay.gd:1689`) |
| Morphs / escala óssea | 2654–2688 | `_apply_morph`, `_pose_scale`, `_compose_scale`, `_morph_scale`, `_restore_scale` | `phys_sk.set_bone_pose_scale` |

**Quem chama `adult.*` fora do arquivo:** `gameplay.gd` (24 ocorrências: `configure`, `attach_to`, `clear_pose_residual`, `set_zone`, `_resolve_reset`, `anchor`, `rear_horizontal`, `set_piece_size`, `step`, `pin_station_piece`, `cancel_touch`, `blocks_input`, `begin_penis_touch`, `has_touch`, `end_touch`, `drag_penis`, `hand_points`, `touching`); `sex_positions.gd` (`anchor`, `_bone_frame`, `_model_basis`, `rear_horizontal`, `cam_reach`, `oral_advance`, `cam_tip`); `procedural_hands.gd` não chama `adult` — recebe os contatos de `gameplay.hand_contacts()` (`gameplay.gd:1689`, que agrega `adult.hand_points()`).

---

## 2. Código morto / legado

Critério: 0 ocorrências de chamada/leitura no repo inteiro (`gameplay/`, `tests/`, `tools/`, `direct/`, `diagnostics/`), salvo indicação contrária.

### 2.1 Funções mortas (só a definição)

| Item | Linha | Evidência |
|---|---|---|
| `Reseta()` | 756 | 1 ocorrência no repo inteiro (a definição). Nenhum chamador em `gameplay/`, `tests/` ou `.tscn`. Nome em PascalCase, destoando de todo o arquivo — API de outra era. |
| `_screen(kind)` | 1114 | 1 ocorrência (`func _screen`). Nunca chamada. |
| `anchors()` | 1109–1113 | 1 ocorrência (`anchors()`). Nunca chamada (os `anchors` achados fora são `set_anchors_and_offsets_preset` de UI). |
| `_flat(v)` | 2419 | 1 ocorrência. Nunca chamada. |
| `_glance(dt,...)` | 2424 | 2 ocorrências: definição + nada mais. Nunca chamada. |
| `_glance_lens(dt,lift)` | 2432 | 1 ocorrência. Nunca chamada. |
| `_nudge(role,...)` | 2412 | Só é chamada por `_glance`/`_glance_lens` (linhas 2430, 2440) — morta por transitividade. |
| `_view_anchor()` | 973 | Só é chamada por `_glance_lens` (linha 2438) — morta por transitividade. |
| `_hand_partner(...)` | 2649 | 1 ocorrência. Nunca chamada (o único produtor de mãos hoje é `hand_points()` → `_presentation_hands()`, que retorna `[]`). |

Consequência em cadeia: `_nudge_pose`/`_nudge_age` (2408–2409) ainda são lidos por `_presentation`/`clear_pose_residual`, mas `_nudge_goal` (2410) **só é escrito pelo morto `_nudge`** (linha 2416) e só é limpo (`clear()`, linhas 2369 e 2401) — ou seja, o dicionário está sempre vazio na prática.

### 2.2 Constantes mortas (contagem por fronteira de palavra = 1, só a definição)

| Constante | Linha |
|---|---|
| `PRESENT_EASE` | 66 |
| `DEPTH_GRAIN` | 57 |
| `DEPTH_MIN` | 58 |
| `DEPTH_MAX` | 59 (os outros 2 hits de `DEPTH_MAX` são `VAGINAL_DEPTH_MAX`, outra constante) |
| `DEPTH_REST` | 60 |
| `BASE_REACH` | 61 |
| `REACH_MAX` | 62 |
| `MANUAL_INSERT_GAIN` | 106 |
| `ORAL_EYE_CLEARANCE` | 305 |

### 2.3 Variáveis-membro mortas / vestigiais

| Item | Linha | Evidência |
|---|---|---|
| `var sway:=0.` | 217 | Nunca lida nem escrita no arquivo. A única outra ocorrência de `sway` é a **string** `"sway"` em `_character_acting` (linha 1018, chave do `composer`) — não confundir. |
| `var partner_hands:=true` | 2635 | Nunca lida por código do jogo. Só `tests/s25_presentation_test.gd:128,134` a escrevem. Sem efeito desde que `_presentation_hands()` passou a retornar `[]` (ver §2.5). |
| `var dent_enabled:=true` | 249 | Nunca atribuída `false` em lugar nenhum do repo (nenhuma escrita fora; `tests/` não a tocam). É lida em 1548–1562 e 2119–2161, mas está sempre `true` — a flag e os ramos `dent_enabled=false` são vestigiais. |
| `var hand_counter:=0` | 2614 | Só usado no ramo fallback de `_hand` (2637–2640, cunha id `-40-hand_counter`). Todos os call sites vivos passam id explícito (`HAND_ID_TOUCH` em 2604; `-50`/`-51` no morto `_hand_partner`). Ramo inalcançável na prática. O comentário em 2622–2626 admite isso ("hoje sem call site"). |
| `contact_resolve_blocked` | 239 | Só escrita (incremento em ~1500). Nunca lida em lugar nenhum. |
| `contact_resolve_pushed` / `contact_resolve_pushed_mm` | 240–241 | Só escritas. Nunca lidas. |
| `contact_resolve_clamped` | 242 | Escrita no arquivo; **lida só por teste** (`tests/piece_contact_test.gd:59,77,110`) — não é morta, é telemetria de teste. Idem `contact_us_sum`/`contact_us_count`/`contact_resolve_us_max` (lidos em `tests/piece_contact_test.gd:108,124`). |

### 2.4 Funções vivas só por teste (não mortas — registrar)

| Item | Linha | Uso |
|---|---|---|
| `drag_touch(id,pixel)` | 1194 | Código do jogo chama `drag_penis` direto (`gameplay.gd:1596`); `drag_touch` só é chamada por `tests/adult_gameplay_test.gd:62,64`. Wrapper fino, test-only. |
| `_oral_grip_point()` | 2543 | Chamada por `_follow_oral_grip` (vivo) **e** por `tests/adult_underdesk_test.gd:104,113` e `tests/s25_presentation_test.gd:51`. |
| `_presentation_hands()` | 2451 | Chamada por `hand_points()` (vivo, `gameplay.gd:1689`) e por `tests/s25_presentation_test.gd:73` e `tests/s25_partner_hands_test.gd:66`. Retorna `[]` sempre — mas o **registro histórico** nos comentários (2453–2470) é intencional (ver §7). |
| `blocks_input(pixel)` | 753–754 | Chamada viva em `gameplay.gd:1444`, mas o corpo é `return false` — stub permanente (ver "Achados"). |

### 2.5 Ramos de poses/modos removidos — o que sobrou

| Item | Estado |
|---|---|
| `chair_lean` | Nenhum ramo de código no arquivo. Só comentários históricos (2254, 2256, 2463) e o registro em `sex_positions.gd:41` (`"deprecated":true`). `select()` bloqueia depreciadas (`sex_positions.gd:101`). **Nada a remover aqui.** |
| `Surface` / pose `"surface"` | **Ramos ainda executáveis:** `_dent_write` linha 2208 (`"surface":pose_amt=.16`) e `_presentation` linha 2405 (`elif pose=="surface":_show_chest(.16)`). Inalcançáveis via `select()` (bloqueia depreciadas), mas `_present_pose()` lê `POSITIONS[id].pose` direto — se `id` for forçado (teste/atribuição direta), o ramo roda. Suspeito, precisa de confirmação (não é morto comprovado). |
| Modo Adulto / botão Adulto | 0 menções no arquivo (só "toque adulto" no comentário da linha 1138). Consistente com a remoção (decisão do dono, 2026-12-07). |
| `foot_lock` | **0 ocorrências no repo inteiro** (grep em `*.gd`). Já sumiu por completo. |
| Estados `DETACHED` / `PRESENTED` | Não existe estado `PRESENTED` em lugar nenhum de `game/`. `detached` é **vivo**: `gameplay/observation.gd:4,63,82-83` e `gameplay.gd:1294,1305,1350-1351`; o comentário em `adult_interaction.gd:1617` ("observation.detached") está correto. |
| Mãos de apresentação | Removidas de fato: `_presentation_hands()` retorna `[]` (2451–2472); os ramos `"low"`, `"chest"`, `"chair"/"stand"/"chair_lean"`, `"prone"`, `"surface"` existem **só como comentário histórico** — registro intencional, ver §7. |
| `_build_procedural` | 764–793. Só é chamada se `model_scene==null` (`_build_mesh`, 539–541). O default é `dih.glb` (linha 27) e `tests/piece_initial_entry_test.gd:56` afirma `model_scene!=null`. Fallback latente, nunca exercitado no caminho normal — suspeito, não morto comprovado. |

---

## 3. Duplicação

1. **`_station_lens_transform()` (990–996) vs `_lens_transform()` (1028–1035):** o mesmo cálculo `Basis.looking_at(station_look − station_eye)` + `station_eye`; diferem só no guarda `view_free`. Dois helpers para a mesma transformada da lente da estação.
2. **Guarda "pose assentada" repetido 5×:** `game.get("transition_from")==null or game.transition_from.is_empty()` (com variações `not ... is_empty()`) em 1518, 1643, 1710, 1741, 1917.
3. **Guarda "tem framing/station" repetido:** `game!=null and game.framing!=null and game.framing.station` em 992, 1030 e 1038 (`_station()` já existe e é usada em outros pontos — mas essas três o reimplementam inline).
4. **Lookup de osso repetido ~10×:** `int(core.ids.get(role,-1))` + checagem `phys_sk==null` em `_bone_frame` (1083), `_bone_point` (1089), `_pose_scale` (2660), `_compose_scale` (2662), `_lean` (1823), `_oral_track` (1849), `_auto_head` (1945), `_oral_jaw` (2228), `_position_look` (2337), `_morph_scale` (2681). `_bone_frame`/`_bone_point` já encapsulam parte disso, mas cada chamador refaz o `ids.get`.
5. **Normalização de profundidade repetida ~8×:** `clampf(depth/ZONE_DEPTH,0.,1.)` em `_reactions` (2000), `_breathing` (2239), `_chest_jiggle` (1961), `_position_pose` (2282), `_saliva_step` (1978), `step` (via `t` implícito), `_oral_feeding`/`_auto_insertion` (variantes com `zone.depth`).
6. **Ponto médio dos seios repetido 3×:** `(anchor("breast_l")+anchor("breast_r"))*.5` em 855 (`_place_attached`, ramo chest), 1001 (`_station_target`) e 1251 (`_depth_axis`, ramo `"breast"`).
7. **Local da coroa repetido 4×:** `Vector3(0., .14–.16, 0.) * core.leg` com valores diferentes por função — `_lean` (1825: `.16`), `_auto_head` (1949: `.135`), `_position_look` (2339: `.15`), `_glance` (2427: `.14`, morta). Quatro constantes de "altura da coroa" sem nome.
8. **`_zone("oral")` / `_zone(zone_mode)` recalculado várias vezes por tick:** `step` → `_attached_contact` → `_zone`; depois `_oral_feeding`, `_auto_insertion`, `_autonomy`, `_reactions`, `_saliva_step` chamam `_zone` de novo — cada chamada refaz `_bone_frame` + produtos escalares. É duplicação de consulta (custo por tick), não só de texto.
9. **`_oral_box_ok(zone, …)` com escalas 1.0 / 1.15 / 1.35** espalhadas (1689, 1759, 1788) sem nome para o que cada escala significa.

---

## 4. Acoplamentos perigosos

### 4.1 Escritas diretas em estado de outro sistema

| Linha | Escrita | Alvo |
|---|---|---|
| 2192–2193 | `game.hip_contact.driver_press = driver_press` | Escreve num membro de outro objeto de gameplay (`hip_contact`, instanciado em `gameplay.gd:33`) a partir do dent — acoplamento cruzado sem interface. |
| 683 | `drop.node.global_transform = …` (`_cum_step`) | Escreve transform global de nós filhos do esqueleto físico (`cum_root` é filho de `_phys_sk()`, linha 619). |
| 1840, 1858, 1878, 1886, 1954 | `core.apply_grip(...)` | Forças no Active Body — é o canal autorizado pelo cabeçalho ("só forças via `core.apply_grip`"), mas são 5 call sites com ganhos/constantes próprios. |
| 1887, ~2330, 2482–2484 | `core.bodies.pelvis.apply_central_force(...)` (`_drag_part`, `_position_pose`, `_shudder`) | Força direta em `RigidBody3D` **fora** do `apply_grip` — foge do canal documentado no cabeçalho. |
| 2674 | `phys_sk.set_bone_pose_scale(...)` (`_compose_scale`) | Escreve escala no esqueleto que o Active Body lê; o próprio comentário em 2668–2672 registra que isso já balançou o corpo a 0,21 Hz (S25 item 2). |
| 2592 | `sk.set_bone_pose_rotation(...)` (`_set_grip_fingers`) | Escreve rotação de pose dos dedos no esqueleto visível. |
| 1045–1052 | `pivot.reparent(camera, keep_global)` (`attach_to`) | Reparenta o nó da peça para a câmera — muda a hierarquia de cena. |
| 381 | `game.get_node("Model").find_children(...)` (`configure`) | Caminho de nó hardcoded (`"Model"`) + varredura de **toda** a malha para montar `morph_cache`. |
| 1621 | `pivot.visible = …` em `step()` | Sobrescreve a visibilidade **todo tick** — nenhuma outra escrita de `visible` sobrevive (o comentário em 1617–1620 admite isso). |
| 704–752 | `_build_hud()` | O arquivo constrói o próprio `CanvasLayer` + barras (`bar`, `depth_bar`, `caption`) — HUD é responsabilidade deste arquivo, não de `gameplay_ui_controller.gd`. |

### 4.2 Leituras frágeis de estado alheio (duck-typing, sem tipo)

- `var game`, `var core`, `var profile`, `var muscles`, `var root` (202–208) são **sem tipo**; o arquivo lê `game.framing.station_*` (822, 833, 974, 992–995, 1030–1033), `game.positions.POSITIONS` (1006), `game.positions.id` (795, 932–933), `game.composer.actions` com chaves-string `"flex"/"squat"/"sway"` e campos `enabled/paused/weight` (1017–1022), `game.transition_from` (1518, 1643, 1710, 1741, 1917), `game.cloth.envelope.volumes` (1449–1450), `game.hand_contacts()` via `has_method` (2121–2127) e `game.get("hip_contact")` (2192). Qualquer renomeação nesses sistemas quebra este arquivo em runtime, sem erro de compilação.
- `core.ids` / `core.leg` / `core.bodies` / `core.gravity` / `core.skin` são lidos em dezenas de pontos sem contrato tipado; `_phys_sk()` (1058–1060) tem fallback silencioso `core.skin` → `sk`.
- `muscles.segment_layer` (693) é lido com fallback `8` se `muscles==null` — número mágico de camada de colisão sem nome.

### 4.3 As 5 maiores funções

| Função | Linhas | Tamanho | O que faz |
|---|---|---|---|
| `_place_attached()` | 816–964 | **149** | Posiciona a peça em todos os ramos: oral embutida, chest vertical, approach genérico (oral/vaginal com pesos `inward` por estação — R6), olho solto, repouso. 4 ramos + comentários R6 extensos inline. |
| `_resolve_piece()` | 1446–1587 | **142** | Resolvedor R5: varredura de segmento, clamp por tick, empurrão da haste, dent da peça, dent de pressão, telemetria. 6 responsabilidades num só corpo. |
| `_reactions(dt)` | 1998–2095 | **98** | Expressões faciais (boca, língua, olhar, rubor, sobrancelha) + climax + loop de escrita de morphs + `blink()`. |
| `step(dt)` | 1594–1678 | **85** | Tick principal: velocidade do tip, visibilidade, ejaculação, mira, inserção, contato, satisfação, ereção, HUD, e 12 chamadas de subsistema. |
| `_hand_dent(dt)` | 2114–2194 | **81** | Dent por lado: consulta de elipsoides, proximidade da palma, shear, arraste do jogador, dinâmica in/out, escrita de morphs + `hip_contact.driver_press`. |

Outras longas relevantes: `_position_pose` 62 linhas (2273–2334), `drag_penis` 48 (1197–1244), `_mouth_point` 46 (474–519), `_autonomy` 45 (1897–1941), `blink` 44 (2499–2542, inclui `blink_clock` fora de ordem — ver §5).

---

## 5. Comentários desatualizados

1. **`_position_look`, docstring em 2335–2337:** "Na posição oral ela olha para cima, na direção da peça. O `_lean` leva a coroa para o eixo, que fica abaixo dos olhos, então o rosto baixaria; aqui a coroa volta e sobe um pouco, devolvendo o queixo erguido." — **O ramo oral foi removido** (o próprio comentário em 2344–2351 registra "SEM o ramo oral", sonda `s25-probe-oral-nolook`). A função hoje só trata vaginal/rear (guarda em 2353). A docstring descreve um comportamento que não existe mais.
2. **`_dent_write` / `_presentation`, ramos `"surface"` (2208, 2405):** nenhum comentário marca que a pose está depreciada; o código trata `"surface"` como pose normal. O único registro da depreciação está em `sex_positions.gd:46` e no comentário histórico de `_presentation_hands` (2470). Quem lê só este arquivo não sabe que o ramo é legado.
3. **Comentário em 2622–2623:** "sem colisao com os dela (-40/-41/-42)" — os ids `-40`/`-41` foram removidos na round 3 (o próprio comentário em 2620–2621 diz isso); a frase cita ids que não existem mais como se fossem o espaço atual. Estale, mas inofensiva — é contexto histórico.
4. **`_presentation_hands`, comentário em 2463:** `"chair"/"stand"/"chair_lean" (S25 round 3)` — correto como história; **não** é desatualizado. Registrado aqui só para não confundir com o item 2: este bloco é registro intencional (ver §7).
5. **Comentário em 1617–1620** ("com o olhar solto … a peça some") cita `observation.detached` — verificado: o estado existe e é vivo (`observation.gd:4,63`). **Correto, não desatualizado.**
6. **Cabeçalho, linha 17:** "A peça fica sempre engajada na posição escolhida." — impreciso após a decisão "Soltar olhar" (a peça some sem posição escolhida, linha 1621); a frase só vale dentro da estação. Menor.
7. **`_glance` / `_glance_lens` / `_flat` (2419–2440):** nenhum comentário explica por que existem sem chamador — ao contrário de `_presentation_hands`, que documenta a remoção. Morte silenciosa, sem registro.

---

## 6. Gaps de contexto — os 10 números mágicos / decisões sem referência mais importantes

| # | Linha | Valor | O que falta explicar |
|---|---|---|---|
| 1 | 48 | `HIDE_UP := .52` | De onde vem 0,52 de componente Y para esconder a peça? Sem vídeo/spec/decisão citada. |
| 2 | 49–50 | `ZONE_RADIUS := .075`, `ZONE_DEPTH := .18` | Raio/profundidade da zona de contato — sem fonte (geometria da personagem? medição? chute inicial?). Tudo em `stimulate`/`_zone_ok`/`_real_contact` depende deles. |
| 3 | 39–40 | `TIP_LENGTH := .146`, `TIP_RISE := .10` | Comprimento do marcador e altura fixa do tip na oral. O comentário (36–38) explica o *efeito*, não a origem (medido na `dih.glb`? na BUBUROSTO?). |
| 4 | 63–65 | `ERECTION_MIN := .90`, `ERECTION_MAX := 1.18`, `ERECTION_RATE := .55` | Faixa de ereção 0,90–1,18 — sem referência a vídeo ou medição. |
| 5 | 110–112 | `CLIMAX_TIME := 2.4`, `CUM_LIFE := 4.4`, `SPURT_GAP := .26` | Durações do climax/cum — sem fonte. |
| 6 | 47 | `AIM_LIMIT := Vector2(30., 30.)` | Limite de mira ±30° — sem fonte. |
| 7 | ~1145, ~1161 | raio `26.` px em `part_at` e `34.` px em `_penis_hit` (+ `rect.grow(34.)`) | O 26 px tem comentário (S25 round 4, dedo ~25 px a 720 px); o 34 px não tem justificativa nenhuma, e ambos dependem da largura da tela sem normalização. |
| 8 | 2500–2501 | ciclo de piscar `4.3` s, janela `.09` | Ritmo de piscada sem fonte (média humana? medido em vídeo?). |
| 9 | 1255 | `shaft.length_squared() > 16.` em `_depth_axis` | Limiar de 16 px² (haste de 4 px) para o ramo da haste — sem fonte. |
| 10 | 615–665 | 26 gotas de cum (16 rosto / 10 peito), caps 13/9, `spread` .052/.085 | Contagem e distribuição das manchas de ejaculação sem referência a vídeo. |

Menções honrosas (fora do top 10): `RATE_BASE 5.` / `RATE_DEPTH 26.` (51–52, taxa de satisfação); `AUTO_*` (115–124, tempos de autonomia); `speed > .02` como "stroking" em `step` (~1655); `.55 + speed*6.` em `stimulate` (1409); `1.30` / `.55` em `_follow_near` (1808–1809); `60` quadros de expiração do `drag_anchor` (documentado no comentário 344–358, R6 parte 5 — este **tem** referência, citado como exemplo positivo).

---

## 7. O que NÃO tocar

- **Registro das depreciações** — o bloco de comentários em `_presentation_hands` (2453–2470) e os ramos `"surface"`/`"chair_lean"` no `POSITIONS` de `sex_positions.gd`: são história deliberada ("preservar código e história ao depreciar", AGENTS.md). Remover o comentário apaga o porquê.
- **Lógica de contato D2/D3 (R5)** — `_resolve_piece` (1446–1587), `_resolve_reset` (1434–1443) e `ContactQuery`: o resolvedor, o corte na troca de posição, o clamp por tick e a telemetria (`contact_us_*`, `contact_resolve_clamped`) são o coração da contenção da peça. Qualquer reorganização aqui precisa re-medir entry/lateral por estação.
- **Máquina de estados da peça** — `set_zone` (1298), `manual_insert`/`auto_insert`/`oral_feed`/`oral_stroke`, `_oral_feeding` (1694), `_auto_insertion` (1726) e a ordem de `step()` (1594): a sequência "contato → estímulo → satisfação → ejaculação" e os resets por troca de zona são comportamento estabelecido.
- **Ramos de `_place_attached`** — em especial o ramo chest vertical (844–860, decisão S25 round 4) e o deslocamento do tip na oral pela direção à câmera (866–891, fix `6980250`): ambos corrigem defeitos medidos no aparelho.
- **Dent e `pose_morph_weights`** — `_dent`/`_hand_dent`/`_dent_write` (2096–2226): `pose_morph_weights` é lido por `cloth/body_envelope.gd:120` (refit do envelope). Mexer na escrita quebra o tecido.
- **Seguidor da mão real dela** — `_follow_oral_grip` + `_grip_finger_bones`/`_set_grip_fingers` (2543–2592) e o ganho `GRIP_FOLLOW_GAIN := 0.5` medido por sonda: é a mão da V7, decisão do dono (nunca flutuante para ela).
- **`drag_anchor`** (359–360, lógica em 1201–1225): correção R6 parte 5 item (a) do arraste invertido; a âncora de 60 quadros é comportamento medido.
- **A string `"sway"` em `_character_acting` (1018)** não é a variável morta `sway` (217): não remover a chave do `composer` junto com a variável.
- **Fallback Rosé (`ANCHORS`, 129–136)** — a BUBUROSTO usa `BUBUROSTO_ANCHORS`, mas `_anchor_local` cai para `ANCHORS` quando a chave falta; remover o dicionário legado quebra a Rosé, que ainda é personagem suportada.

## Achados (não corrigir — só listar)

1. `blocks_input()` (753–754) sempre retorna `false`, mas `gameplay.gd:1444` a consulta como portão de input — o portão é um no-op.
2. `_position_pose` (~2330) e `_drag_part` (1887) aplicam `apply_central_force` direto no `RigidBody3D`, fora do canal `apply_grip` documentado no cabeçalho.
3. `step()` (1621) sobrescreve `pivot.visible` todo tick — qualquer outra tentativa de controlar a visibilidade da peça é desfeita no tick seguinte.
4. `_zone()` é recalculado 5–8 vezes por tick por funções diferentes (`step`, `_oral_feeding`, `_auto_insertion`, `_autonomy`, `_reactions`, `_saliva_step`) sem cache — custo, não comportamento.
5. `_oral_grip_point()` (2543) usa `Vector3.ZERO` como sentinela de "sem grip" — um ponto-alvo real em `(0,0,0)` seria indistinguível (improvável, mas o padrão é frágil).
6. `Reseta()` (756) em PascalCase destoa de todo o arquivo — indício de API legada de outra época (além de morta, ver §2.1).

---

## Tabela-resumo

| Categoria | Itens |
|---|---|
| **Remoção segura** (0 referências no repo inteiro) | `Reseta()` (756); `var sway` (217); consts `PRESENT_EASE` (66), `DEPTH_GRAIN` (57), `DEPTH_MIN` (58), `DEPTH_MAX` (59), `DEPTH_REST` (60), `BASE_REACH` (61), `REACH_MAX` (62), `MANUAL_INSERT_GAIN` (106), `ORAL_EYE_CLEARANCE` (305); `_screen` (1114); `anchors()` (1109); `_flat` (2419); `_glance` (2424); `_glance_lens` (2432); `_nudge` (2412) + `_view_anchor` (973) + `_nudge_goal` (2410, sempre vazio); `_hand_partner` (2649) + `HAND_ID_PARTNER_L/R` (2628–2629); contadores write-only `contact_resolve_blocked` (239), `contact_resolve_pushed`/`_pushed_mm` (240–241); `foot_lock` já não existe (0 ocorrências). |
| **Suspeito — precisa de confirmação** | `partner_hands` (2635, nunca lida pelo jogo; só testes a escrevem); `dent_enabled` (249, sempre `true`, nunca setada `false`); ramos `"surface"` em `_dent_write` (2208) e `_presentation` (2405) — inalcançáveis via `select()`, mas executáveis se `id` forçado; `_build_procedural` (764, só se `model_scene==null`); `hand_counter` + fallback de `_hand` (2614, 2637–2640); `drag_touch` (1194, test-only); `blocks_input` sempre `false` (753). |
| **Reorganização sugerida** (extração/mover, sem mudar comportamento) | Extrair helper `_station_lens()` único de `_station_lens_transform` (990) + `_lens_transform` (1028); helper `_pose_settled()` para o guarda `transition_from` (5×); helper `_bone_id(role)` para o lookup `core.ids` (~10×); helper `_depth_t()` para `clampf(depth/ZONE_DEPTH,0.,1.)` (~8×); helper `breast_mid()` para o ponto médio dos seios (3×); nomear as 4 alturas de coroa (1825, 1949, 2339, 2427); quebrar `_place_attached` (149 lin.), `_resolve_piece` (142 lin.), `_reactions` (98 lin.), `step` (85 lin.), `_hand_dent` (81 lin.) em sub-rotinas por ramo. |
| **Não tocar** | Registro histórico de depreciações (2453–2470); resolvedor R5/D2/D3 (1434–1592) + telemetria; máquina de estados da peça (`set_zone`, inserts, `step`); ramos chest-vertical e oral-`out` de `_place_attached`; dent + `pose_morph_weights` (lido por `cloth/body_envelope.gd:120`); seguidor da mão real dela (`_follow_oral_grip`, ganho 0,5 medido); `drag_anchor` (R6 p5); chave `"sway"` do composer (1018); fallback Rosé `ANCHORS`. |
