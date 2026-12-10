# Auditoria de código — módulo `gameplay/` (exceto `adult_interaction.gd`)

**Alvo verificado:** repo `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, branch `rose/buburosto-phase-2-2-refinement`, HEAD `6980250`. Somente leitura + `grep -rn`; nenhum arquivo alterado, Godot não rodado.
**Nota de escopo:** `pose_library.gd` vive em `rig/active/`, `outfit_profile.gd` e `garment_profile.gd` em `cloth/` — não em `gameplay/`; foram auditados mesmo assim, como pedido.

## 1. Responsabilidades

| Arquivo | O que faz (1–2 linhas) | Funções públicas principais | Quem instancia/chama |
|---|---|---|---|
| `gameplay.gd` (1783 lin., estende `rig/active/lab.gd`) | Orquestrador do jogo: boot/preferências, máquina de fade, seleção de pose e suporte (cadeira/encosto), referência de piso, observador de recuperação, roteamento de input, passo de câmera/jogador | `select_position`, `_apply_position`, `select_base`, `tick`, `tick_reference`, `adjust_reference`, `posture_status`, `save/restore_preferences`, `request_action`, `action_state`, `toggle_observation`, `set_interaction`, `hand_contacts`, `recenter` | Cena principal (`main.tscn`); é a raiz do jogo |
| `sex_positions.gd` | Tabela `POSITIONS` + enquadramento de câmera por posição (olho/mira a partir do tip/âncora) | `select`, `leave`, `want`, `step`, `list`, `list_playable`, `is_deprecated`, `primary` | `gameplay.gd` (`positions.configure(self)`, `_apply_position`, `_physics_process`) |
| `contact_query.gd` | Geometria analítica pura (static): cápsula/elipsoide, varredura, portal/cavidade | `build`, `query_point`, `sweep_segment`, `cavity_depth` | Só `adult_interaction.gd:1461,1504,1532,1551` |
| `observation.gd` | Câmera livre: soltar/restaurar o olhar + repouso (respiração e olhar via `apply_grip`) | `release`, `restore`, `bind`, `step`, `rest` | `gameplay.gd` (`toggle_observation`, `_physics_process`) |
| `procedural_hands.gd` | Mãos flutuantes do parceiro (malha Sketchfab, sem colisor/esqueleto) | `sync`, `orient`, `pose`, `make_sketchfab_hand`, `clear`, `reveal` | `gameplay.gd:_process` (`hands.sync(...)`) |
| `gameplay_ui_controller.gd` | HUD inteiro: abas, painel, rail, stick, botões E/D e de altura, layout responsivo, bloqueio de input | `create`, `bind_game`, `layout`, `open_tab`, `set_minimal`, `blocks_input`, `refresh_actions`, `refresh_lock`, `set_knob` | `gameplay.gd` (`interface.bind_game()`, `create_panel()`, `interface.update(dt)`) |
| `camera_rig.gd` | Câmera orbital (único modo real) + helpers de afastamento mínimo | `apply`, `set_mode`, `toggle`, `first`, `separate`, `place_hand`, `push_from_camera` | `gameplay.gd` (`camera_rig.apply`, `set_mode(ORBITAL)`); `procedural_hands.gd:52` (`push_from_camera`) |
| `player_controller.gd` | Andar no chão relativo à guinada + altura (agachar/levantar) com colisão por esfera | `step`, `planar`, `clip`, `ground_y`, `adjust_height`, `at_top/at_bottom`, `adopt`, `from_screen` | `gameplay.gd:_physics_process` |
| `action_library.gd` | Só dados: `BASES`, `ACTIONS`, `PARAMETERS` | (constantes) | `action_composer.gd`, `actions_view.gd`, `gameplay.gd:517` |
| `action_composer.gd` | Máquina de ações cíclicas (agachar, flexão, balanço, braços, olhar): habilita/bloqueia, avança fase, gera offsets | `select_base`, `enable`, `reason`, `set_parameter`, `advance`, `offsets`, `apply`, `snapshot` | `gameplay.gd` (`composer.*`); `actions_view.gd` via `game.action_state()` |
| `hip_contact.gd` | Pressão por lado nos glúteos → mola → blend shapes `contact_left/right` | `configure`, `begin`, `motion`, `release`, `step` | `gameplay.gd` (input + `_physics_process`); `adult_interaction.gd:2193` escreve `driver_press` |
| `contact_persist.gd` | Armar E/D + dono do contato (quem segura o quê) | `toggle`, `retain`, `preferred`, `claim`, `identity_of`, `release_contact`, `transfer`, `disarm` | `gameplay.gd` (input, `cancel_gestures`, `toggle_contact_lock`) |
| `buburosto_vitality.gd` | Repouso da BUBUROSTO: sorriso/sobrancelha/olhar/balanço, só fora de posição/contato/clímax | `resting`, `expression`, `glance`, `step` | `gameplay.gd:1349` (`vitality.step`) |
| `character_manager.gd` | Prepara/troca personagem (valida, instancia, troca de cena preservando o modelo) | `prepare`, `initial`, `switch_to` | `gameplay.gd:103,108,1215` |
| `rig/active/pose_library.gd` | Persistência de poses customizadas (`user://active_ragdoll_poses.cfg`, máx. 48) | `load_all`, `save_pose`, `replace_entries`, `valid_pose` | `lab.gd:49,110,648-655`, `pose_editor.gd` — **não** é usado por `gameplay.gd` diretamente |
| `cloth/outfit_profile.gd` | Recurso de figurino: peças, compatibilidade por personagem/malha | `compatible`, `by_mesh` | `cloth/controller.gd:81`, `rig/character_validator.gd:159` |
| `cloth/garment_profile.gd` | Recurso de peça de roupa: banda de suporte, corte/alongamento, variante de malha | `valid`, `free_weight`, `cut`, `variant`, `skin_and_attribute_flags` | `cloth/controller.gd:114`, `cloth/worn_layer.gd:108,188,277`, `assets/refine_buburosto.gd` |
| `ui/actions_view.gd` | Aba Ações: posições, bases, editor de pose customizada, cartões de ação | `build`, `refresh`, `select_position`, `choose_pose`, `sync_pose`, `make_card`, `command` | `gameplay_ui_controller.gd:bind_game` |
| `ui/player_options.gd` | Aba Personagem (cartões) + Aba Ajustes (gráficos, física, sensibilidade, tamanho da peça, vibração, restaurar) | `build`, `selection`, `refresh` | `gameplay_ui_controller.gd:bind_game` |
| `ui/wardrobe_view.gd` | Aba Vestuário: figurinos, camadas, tecido, modo de ajuste por toque, acessório | `build`, `refresh` | `gameplay_ui_controller.gd:bind_game` |
| `ui/character_catalog.gd` | Recurso: lista de perfis → `entries()` | `entries` | `gameplay.gd:101`, `character_manager.gd:42`, `player_options.gd:15` |
| `ui/icons.gd` | Ícones SVG rasterizados e cacheados por chave | `get_icon` (static) | `gameplay_ui_controller.gd:47`, `actions_view.gd:138,143,151`, `player_options.gd:23` |

**Mais de uma responsabilidade clara:**
- `gameplay.gd` — pelo menos seis: boot/preferências, fade, pose+referência de piso, recuperação, input, câmera/jogador. É o god object do módulo.
- `gameplay_ui_controller.gd` — HUD + layout responsivo + bloqueio de input + status + stick/knob + botões laterais/de altura.
- `sex_positions.gd` — registro de posições **e** matemática de enquadramento de câmera **e** registro dormente do corte N2.
- `observation.gd` — detach/restauração de câmera **e** respiração/olhar em repouso (dois domínios distintos).
- **Duplicação de responsabilidade entre arquivos:** o enquadramento de câmera é calculado em quatro lugares — `sex_positions.want()` (olho/mira da estação), `observation.release()/step()/_finish()` (olho/yaw/pitch da câmera livre), `camera_overlay.gd` (`aim_view`, `orbit`, `apply` — o `framing`) e `camera_rig.apply()` (só repassa para `framing.apply`).

## 2. Código morto / legado

Verificado com `grep -rn` no repo inteiro (`DynamicInteraction/game/`). "Só usado por teste" está marcado como tal.

| Item | Evidência de ausência de uso |
|---|---|
| `foot_lock` | **0 ocorrências** em todo `game/` — remoção completa e limpa. |
| Botão/modo Adulto | 0 ocorrências de `mode_button`/`set_enabled` em `gameplay/`; só `tests/adult_oral_climax_test.gd:138-141` afirma a ausência. Restos são só comentários inocentes: `gameplay.gd:64` ("HUD adulto (camada 5)") e `buburosto_vitality.gd:3` ("humor adulto"). |
| `gameplay.gd:450-455` `set_view_mode()` / `toggle_view()` | **0 chamadas** em todo o repo (nem dentro de `gameplay.gd`). Morto. |
| `gameplay.gd:464-466` `add_controls()` | Override no-op; `lab.gd:311` define o real; ninguém chama `add_controls` numa instância de gameplay (só `full_body_lab.gd:65` chama o seu próprio). Override morto. |
| `gameplay.gd:55` `gesture_previous` | Declarado, nunca lido nem escrito. Membro morto. |
| `gameplay.gd:485,543` `reference_floor_corrections` | Só incrementado (`:543`); nunca lido. Contador morto. |
| `gameplay.gd:34` `pointer` (`InputContract.new()`) | Nunca usado; `InputContract.translate()` **nunca é chamado em lugar nenhum**. Instância morta. |
| `gameplay.gd:1763` `active_gesture()` | **0 chamadas** em todo o repo (só a definição). Morto. |
| `gameplay.gd:77-78` `base_speed` / `base_paused` | Só escritos por teste (`tests/gameplay_test.gd:108-116`); nenhum código do jogo os altera — o caminho pausa/velocidade só é acionado por teste. |
| `camera_rig.gd:2` const `FIRST` | Só referenciada por teste (`tests/immersive_contracts_test.gd:27-28`, que afirma que o modo fica `ORBITAL`). |
| `camera_rig.gd:8-9` `set_mode()` | Ignora o argumento — sempre força `ORBITAL`. Chamadores passam `ORBITAL` mesmo. API enganosa, não morta. |
| `camera_rig.gd:11-12` `toggle()` | Só chamada por teste (`immersive_contracts_test.gd:29`). |
| `camera_rig.gd:14-15` `reset_stand()` | **0 referências**. Morto. |
| `camera_rig.gd:31-39` `place_hand()` | **0 referências**. Morto. |
| `camera_rig.gd:24-29` `separate()` + `:4` `MIN_CLEARANCE` | Só usados por teste (`immersive_contracts_test.gd:23-25`). |
| `sex_positions.gd:60-63` `CUT_PERIOD/CUT_START/CUT_LENGTH/CUT_DISTANCE` | **Nunca lidos**; `cut_time` (`:73`) só é escrito (`:218` zera). Mecanismo do corte N2 dormente por decisão do dono — correto manter como registro, mas as constantes não são referenciadas nem pelo ramo dormente. |
| `sex_positions.gd` `list_playable()` | Só usada por testes (`surface_deprecation_test.gd:43`, `chair_lean_deprecation_test.gd:45`). |
| `action_composer.gd:75` `active_text()` | **0 referências**. Morto. |
| `cloth/outfit_profile.gd:19` `by_mesh()` | **0 referências**. Morto. |
| `ui/icons.gd` PATHS `"camera"` (`:9`), `"lock_open"` (`:28`), `"lock"` (`:29`) | Nunca pedidos por nenhum `get_icon`. Mortos. (As entradas `"Cadeira no encosto"`/`"Sobre superfície"` **são** pedidas em `actions_view.gd:37`, mesmo com o botão desabilitado.) |
| `ui/player_options.gd:9,46` `character_cards` | Escrito no jogo, lido **só por testes** (`character_lifecycle_test.gd:47`, `player_interface_test.gd:52,86`). |
| Ramos de execução `chair_lean`/`surface` em `gameplay.gd` | `:327,:346,:354` (`place_pose_support`), `:659` (`select_base`), `:684,:751` (`tick`), `:885` (`tick`, surface), `:959,:964,:969` (`fit_floor_reference`). **Inalcançáveis em produção:** `positions.select()` e `select_position()` recusam depreciadas; o restore de save também recusa; nenhum código de produção atribui `positions.id` diretamente. É código de execução, não só registro — diverge da regra "o registro fica, a execução sai". **Suspeito: confirmar antes de remover.** |
| `zoom_view` (`gameplay.gd:1459`) | No-op intencional, não morto: ponto único chamado pelos gestos, com comentário citando S25 round 3. Manter. |

**Não mortos (apesar de parecer):** `step_adjustment` (`gameplay.gd:1093`) é override de `balance_lab.gd:130`, chamado em `balance_lab.gd:116`; `reference_time_delta` (`:1782`) é override de `balance_lab.gd:194`, chamado em `balance_lab.gd:79`; `create_panel` é chamado por `lab.gd:69` via polimorfismo; `restore_original` é chamado por `lab.gd:668` e testes; `recenter` é chamado pelo botão central e testes; `set_haptics`/`set_sensitivity`/`set_piece_size` são passados como Callable/sinal, por isso o `grep` não os acha.

## 3. Duplicação

1. **Teste "coxa apoiada no assento" duplicado:** `gameplay.gd:406-408` (`_raise_before_chair`) e `gameplay.gd:604-606` (`observe_recovery`) — mesma condição.
2. **Passo de estímulo/contato/tecido/adulto duplicado:** `gameplay.gd:1309-1312` e `:1314-1317` — as mesmas 4 linhas.
3. **Sincronização `framing.eye` ↔ `player.position`:** em `_apply_position` (`:252-255`), `recenter` (`:441`), `_physics_process` (`:1318-1345`), `observation.release`, `observation.step` e `observation._finish`.
4. **Três geometrias de glúteo diferentes:** `_seat_anchor` (`gameplay.gd:369-375`); elipsoides R5 em `contact_query.gd` (`BUBUROSTO_REGIONS`, centros ±0,100); elipsoide medido na malha da Rosé em `hip_contact.gd:24-26`.
5. **Cálculo de olho/yaw/pitch da câmera** em `sex_positions.want()`, `observation.release()/step()/_finish()` e `camera_overlay.gd` — ver §1.
6. **`camera_rig.apply()` é um repasse fino** para `framing.apply(camera)`; `gameplay.update_camera()` é um one-liner sobre ele.
7. **Reset dos `framing.station_*`:** `sex_positions.leave()` zera; `select()` e `want()` os reescrevem parcialmente em vários pontos.
8. **Três máquinas de grip paralelas em `_input`/`start_gesture`:** `drag_id` + `second_grip` + `hip_contact.held` + `contacts` (E/D).

## 4. Acoplamentos perigosos (5 piores)

1. **`gameplay.gd:281` — `adult._resolve_reset()`:** chamada direta a método privado de `adult_interaction` no meio de `_apply_position`.
2. **Métodos privados do adulto usados por dois outros arquivos:** `sex_positions.gd:138` (`adult._bone_frame`), `:142,:160` (`adult._model_basis`, com guarda `has_method`), `:166` (`adult._model_basis()` **sem** guarda no ramo `else`) e `contact_query.gd:106` (`adult._bone_frame`), `:124` (`adult._zone`).
3. **`gameplay.gd` como god object — acesso direto e profundo a `core`:** `core.bodies/state/active_support/rms/support_response/adaptive_stance/floor_pose/hold_stance/fold_knees/ids/offsets/com/recovery_phase/state_strength` e métodos `physical_pose/rest/apply_grip/support_coordinate/fit_skin_contact` — dezenas de sítios. Soma-se acesso direto a `cloth`, `adult`, `camera`/`framing`, `player`, `positions`, `observation`, `vitality`, `stimulus`, `hip_contact`, `contacts`, `hands`, `interface`, `composer`, `interaction_mode`. 1783 linhas, 21 preloads/instâncias no topo.
4. **Ciclo RefCounted UI ↔ views, quebrado manualmente:** `gameplay_ui_controller.gd` guarda `actions/wardrobe/options` (RefCounted); cada view guarda `ui` de volta e `game` via `ui.game`. O ciclo só não vaza porque `gameplay.gd:1283-1286` (`_exit_tree`) anula as referências à mão. O mesmo padrão existe em `sex_positions.gd` (`game`/`adult` guardados) — lá o dono é um Node, não RefCounted, então não forma ciclo refcontado.
5. **`_ready()` (`gameplay.gd:100-185`) conhece a assinatura de configuração de todos os subsistemas:** qualquer mudança de assinatura quebra o boot. (Acoplamento por herança: `gameplay.gd` estende `lab.gd` e depende de `balance_lab.gd` chamar os hooks nos momentos certos.)

## 5. Comentários desatualizados

- `gameplay.gd:324-325` — "A variante `chair_lean` (N3) soma o encosto na borda anterior do assento." Descreve como comportamento vivo um ramo inalcançável. Idem os comentários longos do ramo `chair_lean` em `tick` (`:~825-860`) e `fit_floor_reference:956-958`.
- `gameplay.gd:885-890` — ramo `surface`: "Deitada no chão, pernas quase retas…" descreve como vivo o comportamento da pose depreciada (mesmo caso em `:659`, `:964`, `:969`).
- `camera_rig.gd:1-2` — "A perspectiva do jogador é a orbital. O afastamento mínimo continua disponível." O afastamento mínimo só é exercido por teste; nenhum caminho do jogo o usa.
- `hip_contact.gd:19-21` — "O mesmo volume cobre Butt_L e Butt_R em Corpo/Quadril da BUBUROSTO. Não é um número novo." O elipsoide foi medido na malha da **Rosé**; afirmar que cobre a BUBUROSTO sem medição dela contraria a regra do projeto. Afirmação não verificada, não fato.
- `procedural_hands.gd` — o **nome do arquivo** está desatualizado: o conteúdo renderiza só a malha Sketchfab e o comentário (`:5-8`) diz que a mão geométrica/procedural "FOI DESCARTADA". O arquivo chama-se `procedural_hands.gd` e a classe se chama `Hands` — o nome mente sobre o que o arquivo faz.
- Verificados e **corretos**: `gameplay.gd:64` (HUD adulto camada 5); `sex_positions.gd:53-59` (corte N2 dormente); `gameplay.gd:1459-1462` (`zoom_view` no-op); `buburosto_vitality.gd:3` ("humor adulto").

## 6. Gaps de contexto — 10 números/decisões sem referência

1. `buburosto_vitality.gd:6-7,26-33` — `YAW .13`, `PITCH .08`; sorriso `.22+.16·sin(t·.31)`, sobrancelhas, `tired`, olhar. Nenhuma referência a vídeo/spec/medição.
2. `player_controller.gd:5-15` — `max_speed 1.7`, `acceleration 7.`, `deceleration 9.`, `radius .28`, `body_height .85`, `stand_height 1.7`, `crouch_height .62`, `height_rate .95`, `floor_clearance .42`. Sem fonte.
3. `hip_contact.gd:21-26,53` — elipsoide medido na Rosé; pressão base `.72`, mola `230·erro − 18·velocidade`, clamp, flick. Sem referência de sonda para a BUBUROSTO nem origem das constantes da mola.
4. `gameplay.gd:403,429,439,611` — assento: `seat_top = chão + 0.55·leg`, esconder se `hip.y > seat_top+0.36`, `hip_clears_seat` se `≥ seat_top+0.22`. Origem dos três limiares não citada.
5. `gameplay.gd:563,573,581,596` — `observe_recovery`: limiares sem fonte.
6. `gameplay.gd:659-660,964-965,969` — `select_base`: `surface 3.4 s`, `prone 2.6 s`, default `1.15 s`; `fit_floor_reference`: amplitudes `.16/.28/.42` e janela `+2.2 s`. Sem referência de medição.
7. `gameplay.gd:1740-1746` — `hand_item`: `curl` e "breve" (`age<.16`, `travel<14`). Sem fonte.
8. `observation.gd:17-18` — `FREE_PULL 0.9`, `FREE_FOV 55.` Têm comentário (S25 round 3), mas não a origem numérica.
9. `gameplay_ui_controller.gd:230-260` — layout: rail máx. `640 px` / `143 px`, painel `55%/520 px`, `scale_factor 1.72` / `1.15`. Sem referência (decisão de layout do S25 sem sonda citada).
10. `action_composer.gd:56-62` — `advance`: suporte `1./.46/.25`, `smoothstep`, taxas; `offsets`: `leg_travel`. Sem fonte.

## 7. O que NÃO tocar

- **Registro das depreciadas:** `sex_positions.gd` `POSITIONS`/`ORDER` com `chair_lean` e `surface` marcadas `deprecated:true`, `is_deprecated()`, `list()` completo e botões desabilitados com "(depreciada)" — afirmado por testes de depreciação. O registro fica; só os ramos de execução (§2) são candidatos a remoção.
- **Corte N2 dormente:** `sex_positions.gd:53-63` + `step():218-219` — decisão do dono (S25 round 4); o mecanismo fica para gatilho explícito futuro.
- **Fade de troca de pose** (`gameplay.gd:56-75,178-185,207-310`): `FADE_OUT .30 / HOLD .50 / IN .40`, camada 50 acima do HUD — decisão S25 item 5 (V1). Não reorganizar a máquina.
- **Zoom removido:** `zoom_view` no-op — decisão S25 round 3; manter como ponto único.
- **Mão geométrica descartada / mãos do parceiro Sketchfab:** `procedural_hands.gd` — decisão do dono 2026-12-07; nunca reintroduzir `make_hand` geométrica; mãos dela nunca passam por aqui.
- **Botões Soltar/Apresentar/Adulto removidos:** não recriar; o produto é só adulto.
- **Decisões de pose em `tick`/`adjust_reference`:** valores de braço/cabeça/pelve por posição são resultado de varreduras medidas citadas nos comentários — não "limpar" nem reordenar sem nova sonda.
- **Nomeação espelhada:** `procedural_hands.gd:104-108` ("l" do jogo = mão anatômica direita) e `gameplay.gd` mão L do jogo na oral — decisão verificada (N5 item 2); não "corrigir" o espelho.
- **Quebra manual do ciclo RefCounted** em `gameplay.gd:1283-1286` (`_exit_tree`) — remover sem substituir reintroduz vazamento.
- **`step_adjustment`/`reference_time_delta`/`create_panel`/`restore_original`:** parecem mortos, mas são overrides de hooks de `lab.gd`/`balance_lab.gd` — vivos por polimorfismo.

## Achados (não corrigir — só listar)

- `sex_positions.gd:166`: `adult._model_basis()` sem guarda `has_method` no ramo `else` (as linhas 142/160 guardam). Inconsistência latente; em produção o adulto sempre tem o método.
- `camera_rig.set_mode()` ignora o argumento e força `ORBITAL` — API que mente; os chamadores já passam `ORBITAL`, e o teste afirma esse comportamento.
- `gameplay.gd:250` e `:275`: `adult.clear_pose_residual()` chamado duas vezes em `_apply_position` — duplicação dentro da mesma função, sem efeito observável declarado.
- `hip_contact.gd:21`: `side := int(point.x > 0.)` usa o sinal de X no espaço da malha; a relação desse lado com a nomeação espelhada não está documentada aqui.
- `contact_persist.gd:preferred()`: retorna `-1` quando os dois lados estão armados — ambiguidade silenciosa.

## Tabela-resumo

| Item | Classificação |
|---|---|
| `foot_lock` — 0 ocorrências | Remoção já feita / nada a fazer |
| `set_view_mode` / `toggle_view` (`gameplay.gd:450-455`) | **Remoção segura** (0 chamadas) |
| `add_controls` no-op (`gameplay.gd:464-466`) | **Remoção segura** (override nunca invocado) |
| `gesture_previous` (`gameplay.gd:55`), `reference_floor_corrections` (`:485,543`), `pointer` (`:34`), `active_gesture()` (`:1763`) | **Remoção segura** (mortos; `pointer` + `InputContract.translate` sem uso) |
| `camera_rig.reset_stand()` (`:14-15`), `place_hand()` (`:31-39`) | **Remoção segura** (0 referências) |
| `action_composer.active_text()` (`:75`), `outfit_profile.by_mesh()` (`:19`) | **Remoção segura** (0 referências) |
| PATHS `"camera"`/`"lock"`/`"lock_open"` (`icons.gd:9,28-29`) | **Remoção segura** (nunca pedidos) |
| Ramos de execução `chair_lean`/`surface` em `gameplay.gd` | **Suspeito — precisa de confirmação** |
| `base_speed`/`base_paused` (`gameplay.gd:77-78`) | **Suspeito** (só teste os escreve) |
| `camera_rig.set_mode()` ignorar o argumento; `toggle()`/`separate()`/`FIRST` só de teste | **Suspeito** (decisão Q1/orbital pode justificar; confirmar) |
| `character_cards` lido só por testes | **Suspeito** (manter se os testes dependem dele) |
| `CUT_*` nunca lidos; `cut_time` só escrito | **Suspeito** (registro dormente intencional) |
| Extrair helper do teste "coxa no assento"; unificar o passo estímulo/contato/tecido/adulto; extrair helper de sincronização olho/jogador | **Reorganização sugerida** |
| Unificar as três geometrias de glúteo; centralizar o cálculo de enquadramento de câmera | **Reorganização sugerida** (exige medir e decidir fonte única) |
| Renomear `procedural_hands.gd` | **Reorganização sugerida** (renomeação; checar referências antes) |
| Registro de depreciadas, corte N2 dormente, fade, zoom removido, mãos Sketchfab, botões removidos, valores de pose medidos, nomeação espelhada, quebra do ciclo em `_exit_tree`, hooks de `lab`/`balance_lab` | **Não tocar** |
