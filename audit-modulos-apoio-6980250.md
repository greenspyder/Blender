# Auditoria — módulos de apoio de `DynamicInteraction/game/` (exceto `gameplay/`)

- **Repo:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, branch `rose/buburosto-phase-2-2-refinement`, HEAD `6980250` (confirmado via `git rev-parse`).
- **Método:** somente leitura (`muse.read` + `grep -rn` no repo inteiro, incluindo `tests/` e `gameplay/`). Godot não foi rodado. Nenhum arquivo foi alterado.
- **Regra da casa verificada:** as funções proibidas `_lift_pelvis`, `_lean_along`, `_lean_chest`, `_open_thighs` têm **zero ocorrências** no repo inteiro (nem definição nem chamada).
- **Fato estrutural central:** `gameplay/gameplay.gd:1` faz `extends "res://rig/active/lab.gd"` e `gameplay/main.tscn` instancia `rig/balance_lab.tscn` com esse script. Ou seja: **o jogo principal É a cadeia `full_body_lab → balance_lab → active/lab → gameplay`**. Os "labs" de `rig/` não são só bancada — são a base do jogo. Já os labs de `direct/`, `dynamic/`, `precision/`, `mobile/` e `mechanics/` (via `direct_touch.tscn`, `dynamic.tscn`, `precision_lab.tscn`, `mobile_lab.tscn`, `mechanics_lab.tscn`, `demo.tscn`) são cenas separadas, não alcançáveis a partir da cena principal — mas **entram no ZIP** (o `package_integration.py:28-29` só exclui `authoring`, `tests`, `tools`, `tutorial`, `.godot` e `.py`/mídia).

---

## 1. Responsabilidades

### Jogo principal (herdado pela cena principal)

| Arquivo | O que faz | Funções públicas principais | Quem usa |
|---|---|---|---|
| `rig/active/active_body.gd` (717 L) | Única autoridade motora do corpo: constrói 16 RigidBody3D + juntas, mola de pose, feedforward de gravidade (P1), grip, `present()` espelha o físico no esqueleto | `build`, `make_segment`, `make_joint`, `update_limits`, `drive`, `apply_grip`, `support_outline`, `physical_pose`, `present`, `fit_skin_contact` | `rig/active/lab.gd`, `gameplay/gameplay.gd` (via herança), testes |
| `rig/active/segment.gd` (53 L) | RigidBody3D com detecção de apoio no chão (`grounded`, `support_point/normal`, impulso vertical) + clamp de estado/velocidade inválida | `_integrate_forces` | Só `active_body.gd` (cria via `Segment.new()`) |
| `rig/active/muscle_profile.gd` (56 L) | Resource de ganhos por grupo (rigidez, força/torque máx., limites, `weight_assist` 0.72) | `group`, `valid`, `bounds` | `lab.gd`, `active_body.gd`, `character_validator.gd`, `customization_manager.gd`, `rig/active/natural.tres`, `buburosto_muscles.tres` |
| `rig/active/pose_reference.gd` (116 L) | Captura/aplica poses como ângulos anatômicos + travel da pelve | `configure`, `capture`, `apply`, `apply_roles`, `snapshot`, `blend_from`, `clamp_angles` | `lab.gd`, `postural_memory.gd`, `pose_editor.gd`, testes |
| `rig/active/postural_memory.gd` (283 L) | Memória postural adaptativa (captura só estável/viável/baixo esforço; memória de perna de chão `floor_leg_reference`) | `observe`, `observe_feet`, `blend`, `floor_leg_reference`, `classify_supports` | Só `lab.gd` (+ testes) |
| `rig/active/support_response.gd` (69 L) | Intenção de passo/brace/tração a partir dos contatos medidos; só calcula, não aplica força | `advance` | `active_body.gd` (`traction`, `feet`), `gameplay.gd:1094` (`feet`), testes |
| `rig/active/postural_hold.gd` (20 L) | Tom de cabeça/tronco sem desligar quando o chão some | `effort`, `air_share` | `active_body.gd`, testes |
| `rig/active/pose_library.gd` (56 L) | Persiste poses do usuário em `user://active_ragdoll_poses.cfg` (máx. 48, formato 1) | `load_all`, `save_pose`, `replace_entries`, `valid_pose` | `lab.gd`, `pose_editor.gd`, testes |
| `rig/active/lab.gd` (711 L) | Cena ativa: assento/encosto, modos de referência (Automático/Personalizado/Livre), drag de segmento, editor de poses, memória postural, transições | `_ready`, `create_seat`, `create_backrest`, `select_move`, `tick_reference`, `postural_region`, `custom_support`, `capture_custom_pose` | **Base de `gameplay.gd`**; `lab.tscn` / `postural_lab.tscn` standalone |
| `rig/balance_lab.gd` (195 L) | Lab de equilíbrio/chão (caminhar, agachar, inclinar, apoio unilateral, perturbar) | `tick`, `path_z`, `squat_depth` (static), `step_adjustment`, `adjust_reference` | Base de `active/lab.gd`; `squat_depth` usado por `gameplay/action_composer.gd:91` |
| `rig/ground_balance.gd` (129 L) | Raio nas solas, casco de apoio, dinâmica vertical da raiz (altura/velocidade) | `configure`, `sense`, `foot_normal`, `verify_support`, `integrate` | Só `balance_lab.gd` |
| `rig/full_body_lab.gd` (329 L) | Cena base + helpers de UI (painel, dropdown, checkbox, overlay de linhas) + 7 poses de referência | `_ready`, `create_panel`, `choose_pose`, `add_controls`, `draw_pose` | Base de `balance_lab.gd`; `full_body_lab.tscn` |
| `rig/full_body_pose.gd` (175 L) | Solver procedural de pose (pelve/coluna/cabeça + IK de braços/pernas com polo, `foot_goals`) | `configure`, `apply`, `apply_arm`, `bend_knee`, `solve_leg`, `calculate_mass` | `full_body_lab.gd`, `balance_lab.gd` (via `solver`), `gameplay.gd:1146,1177` (`solve_leg` com alvo) |
| `rig/character_profile.gd` (156 L) | Contrato do esqueleto: pais, massas, limites, solas, colisores, morphs | `resolve`, `validate`, `sole_for`, `segment_mass`, `capabilities` | Todos os labs, `gameplay/`, `character_validator.gd`, `.tres` |
| `rig/character_validator.gd` (214 L) | Valida/prepara instância de personagem (bind, escala, pesos, figurinos) | `prepare`, `normalize_skin`, `attach_garments`, `inspect_meshes` | `full_body_lab.gd`, `gameplay/character_manager.gd`, `tools/validate_character.gd`, testes |
| `rig/legacy_rose_skin.gd` (113 L) | Adapta `rig121.glb` (9 ossos) para 16 ossos + redistribui pesos (via `mechanics/hip_skin.gd`) | `prepare`, `add_limbs`, `replace_skin` | Só via `bind_adapter` de `rig/rose_131.tres` — **legado que ainda sustenta a Rosé carregável** |
| `cloth/controller.gd` (424 L) | Orquestra roupa: figurinos, camadas, acessório, soltas, grip/arrastar, qualidade | `configure`, `prepare_outfits`, `set_outfit`, `set_layer_enabled`, `step`, `begin/drag/release`, `wardrobe_state` | `gameplay/gameplay.gd`, `gameplay/interaction_mode_manager.gd`, `gameplay/ui/wardrobe_view.gd`, testes |
| `cloth/worn_layer.gd` (534 L) | Roupa vestida sobre XPBD (partículas, regiões de ajuste, costuras, render) | `build`, `set_material`, `retire_piece`, `begin_grip`, `step`, `render` | Só `cloth/controller.gd` (+ testes) |
| `cloth/loose_garment.gd` (333 L) | Roupa solta: reticulado tetraédrico no espaço da peça, contato com envelope | `build`, `pick`, `step`, `render`, `support_plane_count` | Só `cloth/controller.gd` |
| `cloth/body_envelope.gd` (319 L) | Volumes convexos/cápsulas por osso a partir da pele apresentada (contato do tecido) | `build`, `update`, `contact` (static), `garment_contact` (static), `ray_entry` (static) | `cloth/controller.gd`, `cloth/xpbd.gd`, `gameplay/contact_query.gd:159` |
| `cloth/xpbd.gd` (603 L) | Solver XPBD (distâncias, dobra, contato analítico, hold, volume, costuras) — **NÃO TOCAR** | `build`, `step`, `set_material`, `begin_weighted_hold`, `select_particles`, `max_strain` | `cloth/accessory.gd`, `cloth/loose_garment.gd`, `cloth/worn_layer.gd`, testes |
| `cloth/accessory.gd` (101 L) | Tecido independente (grade 8×11 pendurada, "Tecido independente") | `build`, `pick`, `render` | Só `cloth/controller.gd` (+ testes) |
| `cloth/dynamic_surface.gd` (32 L) | Upload parcial de vértices/normais via RenderingServer | `configure`, `upload` | `accessory`, `loose_garment`, `worn_layer` |
| `cloth/fit_region.gd` (23 L) | Região de ajuste costurável (peso + deslocamento limitado) | `weight`, `limited` | Só `worn_layer.gd` |
| `cloth/garment_profile.gd` (62 L) | Resource de peça (faixa de apoio, célula, travel, `loose_contact`, variante) | `free_weight`, `cut`, `valid`, `variant`, `skin_and_attribute_flags` (static) | `controller`, `outfit_profile`, `loose_garment`, `assets/refine_buburosto.gd`, `.tres` de figurinos |
| `cloth/material_profile.gd` (23 L) | Resource de tecido (densidade, stretch, bend, damping, fricção, strain) | `valid`, `preset` (static) | `controller`, `garment_profile`, `xpbd`, `.tres` |
| `cloth/outfit_profile.gd` (23 L) | Resource de figurino (peças + personagens compatíveis) | `compatible`, `by_mesh` | `controller`, `character_validator`, `.tres` |

### Laboratório (não é cena principal; cenas próprias, sem acesso pelo menu)

Cadeia de herança: `interaction.gd` → `precision/lab.gd` → `mobile/touch_lab.gd` → `mechanics/body_lab.gd` → `direct/direct_lab.gd` (5 níveis).

| Arquivo | O que faz | Quem usa |
|---|---|---|
| `interaction.gd` (177 L) | Demo do pirulito: arrastar, encaixar na boca (shape `mouth_open`, piscar `blink_l/r`), girar a Rosé | `demo.tscn`; classe base de `precision/lab.gd` e `dynamic/lab.gd`; testes |
| `precision/lab.gd` (179 L) | Lab de precisão: 2 mãos articuladas (5 dedos, `CURL`), detector de contato, resposta postural, API opt-in (`set_hand_target`, `set_look_target`, `set_reach_target`) | `precision_lab.tscn`; base de `mobile/touch_lab.gd`; testes |
| `precision/contact.gd` (58 L) | 12 zonas elipsoidais + `sample`/`sweep` (coordenadas absolutas da Rosé) | Só `precision/lab.gd` |
| `precision/hand.gd` (109 L) | Mão geométrica articulada (esferas + juntas Node3D) | Só `precision/lab.gd` |
| `precision/pose_solver.gd` (55 L) | Solver de 2 barras + polo (olhar + braços) | `precision/lab.gd`; base de `mechanics/posture.gd` |
| `precision/response.gd` (31 L) | Resposta postural a contatos (mola em `pose`/`arms`/`intensity`) | Só `precision/lab.gd` |
| `dynamic/lab.gd` (143 L) | Variante mais antiga/simplificada do lab de precisão (mãos blob, sem solver, sem API) | Só `dynamic.tscn` |
| `dynamic/contact.gd` (29 L) | 9 zonas elipsoidais, só `sample` | Só `dynamic/lab.gd` |
| `dynamic/hand.gd` (46 L) | Mão blob (5 esferas fixas) | Só `dynamic/lab.gd` |
| `dynamic/response.gd` (31 L) | Igual a `precision/response.gd` salvo o critério de braço | Só `dynamic/lab.gd` |
| `mobile/touch_lab.gd` (324 L) | Lab de toque: ferramentas (pirulito/mãos/espelho/multi/câmera), agarrar punho/pirulito, trilho de profundidade | `mobile_lab.tscn`; base de `mechanics/body_lab.gd`; `mobile/roteiro_teste.gd` |
| `mobile/roteiro_teste.gd` (65 L) | Teste sintético de toques (espelho, IDs, pinça, agarrar) | Só `mobile_test.tscn` |
| `mechanics/body_lab.gd` (227 L) | Lab do corpo: âncoras móveis, vínculos, remover/recolocar roupa (`Camisola`/`Short`), `idle_knees`/`fabric_pull` | `mechanics_lab.tscn`; base de `direct/direct_lab.gd`; testes |
| `mechanics/posture.gd` (148 L) | Solver de braços da Rosé (idle, `wardrobe_lift`, impacto, polo anatômico); usado pelo solver de corpo inteiro | `mechanics/body_lab.gd` (`solver`), `rig/full_body_pose.gd` |
| `mechanics/soft_tissue.gd` (150 L) | Dent por lado via morphs `chest_press`/`hip_press` (+ `_x/_y/_l`) — **só Rosé** (meshes `Body/Dress/Ribbon/Shorts/PocketL/PocketR`) | Só `direct/direct_lab.gd:42,673` (+ `tests/tissue_test.gd`) |
| `mechanics/hip_skin.gd` (63 L) | Corrige pesos do quadril do GLB da Rosé (remove influência de braço) | `rig/legacy_rose_skin.gd`, `direct/direct_lab.gd` |
| `mechanics/moving_contact.gd` (58 L) | Zonas elipsoidais móveis + `sample`/`sweep` (instância mutável) | Só `mechanics/body_lab.gd` |
| `direct/direct_lab.gd` (719 L) | Lab direto: gestos, grip, puxar roupa (`garment_pull`/`short_pull`), alça/cós, tecido mole, modos desktop/touch | Só `direct_touch.tscn`; testes |
| `direct/surface_picker.gd` (191 L) | Picking de triângulos com broad-phase por células + morphs antes do skinning | **Compartilhado**: `cloth/` (`accessory`, `loose_garment`, `controller` via picker), `gameplay/interaction_mode_manager.gd`, `direct/` |
| `direct/garment_pull.gd` (300 L) + `direct/short_pull.gd` (62 L) | Remoção de roupa por puxão com gaiola (`garment_cage.gd`) e máquina de estados | `direct_lab.gd`; testes (`short_pull_test`, `strap_test`, `platform_controls_test`) |
| `direct/garment_cage.gd` (138 L) | Malha física reduzida (célula 0.047 m) para o puxão | Só `garment_pull.gd` |
| `direct/strap.gd` (55 L) | Detecção da alça da camisola no bind (`y>=1.595`, `|x|>=.085`) | `direct_lab.gd`; testes |
| `direct/grip_physics.gd` (34 L) | Mola/amortecimento/limite de um ponto preso (estático) | `constraint_lab`, `direct_lab`, testes |
| `direct/touch_drag.gd` (59 L) | Roteador de gesto por índice de toque | `constraint_lab`, `direct_lab`, `drag_cube` |
| `direct/physics_meter.gd` (33 L) | Mede latência entrada→tick e média de cena | `constraint_lab`, `direct_lab`, `fabric` |
| `direct/control_mode.gd` (24 L) | Modo Auto/Desktop/Touchscreen (`user://rose_controls.cfg`) | `direct_lab`, testes |
| `direct/preferences.gd` (139 L) | Perfis de física Leve/Natural/Resistente (`user://rose_physics_126.cfg`, legado `rose_touch_122.cfg`) | `constraint_lab`, `direct_lab`, `fabric`, testes |
| `direct/fabric.gd` (341 L) | Protótipo de tecido em grade de partículas (anterior ao XPBD) | Só `direct/fabric.tscn` |
| `direct/fabric_palette.gd` (94 L) + `direct/fabric_profile.gd` (32 L, `class_name RoseFabricProfile`) | Presets de tecido editáveis (`user://rose_fabrics_129.cfg`) | `fabric.gd`; testes (`fabric_profiles_test`) |
| `direct/articulation_lab.gd` (203 L) | Bancada de sliders por articulação (ombro/cotovelo/punho/pelve/coluna/pescoço/joelho) | Só `direct/articulation_lab.tscn` (que instancia `direct_touch.tscn`) |
| `direct/constraint_lab.gd` (209 L) | Bancada determinística 1-DOF (trilho + dobradiça) | Só `direct/constraint_lab.tscn` |
| `direct/drag_cube.gd` (103 L) | Demo de arrastar um cubo | Só `direct/drag_cube.tscn` |

### Ferramenta de autoria (import / diagnóstico, fora do jogo)

| Arquivo | O que faz | Quem usa |
|---|---|---|
| `assets/refine_buburosto.gd` (610 L) | `EditorScenePostImport` de `buburosto.glb` (via `assets/buburosto.glb.import:38`): remove cabelo GLB, anexa `hair11`, fecha couro cabeludo, materiais de pele/olhos, restaura morphs, ajusta roupa ao corpo (`fit_shell`/`fit_lining`), cria morphs de pressão e de peito, chama `buburosto_oral.apply` e `buburosto_gusset.rebuild` | Só o importador do Godot (roda no import, não em runtime) |
| `assets/buburosto_oral.gd` (325 L) | Constrói cavidade oral (dentes, língua, cavidade, garganta) + reescreve `Mouth_Open01`/`Mouth_A01` a partir da queda do lábio; imprime `queda_labio_mm` / `verts_boca` | Só `refine_buburosto.gd` |
| `assets/buburosto_gusset.gd` (107 L) | Reconstrói a entreperna da calça (remove ilha interna, costura 4 camadas) | Só `refine_buburosto.gd:262` |
| `diagnostics/buburosto_face.gd` (75 L) | Cena neutra com sliders `Mouth_A01`/`Mouth_Open01` | Só `diagnostics/buburosto_face.tscn` (nenhuma referência a essa cena) |
| `diagnostics/buburosto_face_capture.gd` | `SceneTree` CLI: 5 aberturas × 3 ângulos, pasta via argumento | Ninguém (só execução manual por linha de comando) |
| `diagnostics/buburosto_presence_capture.gd` | `SceneTree` CLI: rostos de repouso 1.4.9 com `buburosto_vitality` | Ninguém (só CLI) |
| `authoring/*.py` (`prepare_buburosto.py`, `prepare_rose_layers.py`, `hair11_glb.py`) + `BUBUROSTO_Jogo.blend` | Scripts Blender de preparo de modelo | **Zero referências** em `.gd`/`.tscn`/`.md` do repo — órfãos documentais |

### Arquivos/funções sem nenhum usuário (nem jogo, nem teste, nem lab)

- `diagnostics/buburosto_face_capture.gd`, `diagnostics/buburosto_presence_capture.gd` — 0 referências (só CLI).
- `diagnostics/buburosto_face.tscn` — 0 referências.
- `authoring/*.py` + `BUBUROSTO_Jogo.blend` — 0 referências.
- `rig/active/lab.gd:174` `backrest_top()` — 0 chamadas (o jogo posiciona o encosto direto em `gameplay.gd:363-365`).
- `cloth/outfit_profile.gd:19` `by_mesh()` — 0 chamadas.
- `rig/character_profile.gd:44` `shape_keys` — nenhum código lê; só `rig/rose_131.tres:33` o define (Rosé).
- `cloth/loose_garment.gd:21` `sleeping_time` — declarado, nunca atribuído/lido.
- `rig/active/active_body.gd:497` `_pelvis_on_seat()`, `:483` `_hip_load_moment()`, `:520` `_apply_ankle_load_torque()` — definidos, nunca chamados (ver §2).
- `rig/active/active_body.gd:77` `_balance_foot_tau` — declarado ("zero até a P2 medir"), nunca lido.
- `rig/active/postural_memory.gd:23` `MARGIN` — const nunca usada.
- `direct/drag_cube.gd`, `direct/fabric.gd`, `direct/constraint_lab.gd`, `direct/articulation_lab.gd` — só referenciados pela própria `.tscn` (cenas standalone órfãs; `fabric.gd` não é usado nem por testes — só `fabric_profile`/`fabric_palette` são).

---

## 2. Código morto / legado

### Funções proibidas
Zero ocorrências de `_lift_pelvis`, `_lean_along`, `_lean_chest`, `_open_thighs` no repo inteiro. Nada a registrar.

### Morto confirmado (grep no repo inteiro)
- `rig/active/active_body.gd:551-616` `_gravity_compensation()`: o `return` de `:594` torna **inalcançável todo o ramo ereto** (`:595-614`, juntas do tronco/quadris + comentário "Perna ereta (joelho/tornozelo com o pé no chão): NÃO portado"). É história documentada da decisão port-46 (o ramo desligado por medição), não bug — mas é ~20 linhas de código morto dentro do arquivo mais crítico do jogo.
- `rig/active/active_body.gd:483` `_hip_load_moment()` e `:520` `_apply_ankle_load_torque()` — só seriam chamados pelo bloco inalcançável acima; hoje nunca executam.
- `rig/active/active_body.gd:497` `_pelvis_on_seat()` — 0 chamadas (o limiar 0,20 m assento-vs-chão não é consultado por ninguém).
- `rig/active/active_body.gd:57-58` `gravity_comp_torque` / `gravity_comp_capped` — escritos em `_apply_load_torque()` (`:502-511`) e `_apply_ankle_load_torque()` (`:546-547`), **nunca lidos** em lugar nenhum (a telemetria de teto não tem consumidor).
- `rig/active/segment.gd:10-11` `impulse_y` / `impulse_point` — telemetria R6P2 escrita em `_integrate_forces()`, nunca lida (o comentário `:6-9` diz "só leitura", mas não há leitor).
- `rig/active/support_response.gd:4` `offset` — escrito em `advance()`, nunca lido fora do arquivo (só o próprio `lerp`); `brace` e `steps` só são lidos por `tests/support_response_test.gd:12,19`; `predicted_error` só é consumido dentro de `advance()`.
- `rig/active/postural_memory.gd:23` `MARGIN := 1.0` — const sem uso; `suspended` e `contacts_only` só são lidos por `tests/postural_memory_test.gd:27,87`.
- `rig/active/lab.gd:174` `backrest_top()` — 0 chamadas (ver §1).
- `cloth/outfit_profile.gd:19` `by_mesh()` — 0 chamadas.
- `rig/active/pose_library.gd:46` `replace_entries()` — só chamado internamente por `save_pose()`; é API pública sem outro usuário (não é morto, é ponto de extensão sem uso).
- `rig/full_body_pose.gd:101` `solve_leg(side, relative_goal=null)` — o parâmetro só é passado por `gameplay.gd:1146,1177`; a chamada interna `:59` passa `null`. Vivo, mas o default `null` é o caminho do lab.

### Legado Rosé (morto para a BUBUROSTO, mas vivo no lab)
- `mechanics/soft_tissue.gd:7-8` `AREAS` com meshes `Body/Dress/Ribbon/Shorts/PocketL/PocketR` e centros em bind da Rosé — só `direct/direct_lab.gd:42,673` usa; na BUBUROSTO (`Corpo/Quadril/Blusa/Calca/Sutia/Forro`) `setup()` não encontra nenhuma região. **Não sustenta nada do jogo atual.**
- `mechanics/hip_skin.gd` — corrige pesos do GLB da Rosé (`Base/Spine/UpperL…`); usado por `legacy_rose_skin.gd` e `direct_lab.gd`. Só Rosé.
- `mechanics/moving_contact.gd`, `precision/contact.gd`, `dynamic/contact.gd` — zonas em coordenadas absolutas da Rosé (cabeça y 1,92 m etc.); os labs que as usam carregam `rig121.glb`/`rig11.glb`/`full.glb`, não a BUBUROSTO.
- `direct/fabric.gd` + `direct/garment_cage.gd` — motor de tecido protótipo anterior ao XPBD; `fabric.tscn` é cena standalone.
- `direct/garment_pull.gd` / `short_pull.gd` — sistema de remoção de roupa paralelo ao de `cloth/controller.gd` (ver §3).
- `interaction.gd` + `demo.tscn` (`rose_portrait.glb`) — demo do pirulito; vive como classe base dos labs de toque (ver §4).
- `direct/preferences.gd:6` `LEGACY_PATH="user://rose_touch_122.cfg"` — ainda carregado como fallback em `:37` (intencional, não morto).
- **Legado que ainda sustenta a Rosé carregável (NÃO é morto):** `rig/legacy_rose_skin.gd` (via `bind_adapter` em `rig/rose_131.tres`), `rig/character_profile.gd:38-41` `add_legacy_rose_bones`, `rig/full_body_lab.gd:14` / `full_body_lab.tscn` (perfil `rose_131.tres`). Remover quebraria o carregamento da Rosé nos labs.

### Labs duplicados entre si
- `dynamic/*` é subconjunto estrito de `precision/*` (ver §3) e só vive por `dynamic.tscn`.
- `direct/constraint_lab.gd`, `direct/articulation_lab.gd`, `direct/drag_cube.gd`, `direct/fabric.gd` são 4 cenas-bancada independentes sem compartilhamento entre si.

---

## 3. Duplicação

- **Zonas de contato elipsoidais ×3** — `precision/contact.gd:4-18` e `mechanics/moving_contact.gd:5-19` são **idênticas** (12 zonas, mesmos centros/raios, mesmo `sample()` e `sweep()`; diferem só `const/static` vs `var`/instância). `dynamic/contact.gd:4-14` é o mesmo `sample()` com 9 zonas (sem `manga_*`/`short`) e sem `sweep()`. Três cópias dos mesmos números da Rosé.
- **Resposta postural ×2** — `precision/response.gd` vs `dynamic/response.gd`: idênticas salvo o critério de braço (`:18`: `surface.y>1.43 and |x|>.13` vs `region` começando com `ombro`/`braco`).
- **Mão ×2** — `precision/hand.gd` (5 dedos articulados, tabela `CURL`) vs `dynamic/hand.gd` (blob de 5 esferas fixas); mesma assinatura `advance(point, dt, roll, debug_on, detector)`.
- **Lab ×2** — `precision/lab.gd` vs `dynamic/lab.gd`: o de precisão é superconjunto (solver, API `set_hand_target`/`set_look_target`/`set_reach_target`, poses de mão, settings `Abertura/Suavização/Velocidade/Cursor`); o dinâmico é a versão anterior sem esses recursos.
- **IK de braço ×2** — `precision/pose_solver.gd:solve()` (olhar + 2 barras) vs `mechanics/posture.gd:solve_arm()` (estende o anterior e reimplementa com `wardrobe_lift`, impacto de contato e polo anatômico). `rig/full_body_pose.gd:68` usa `posture` (o mais completo); `precision/lab.gd` usa o `pose_solver` simples.
- **Motor de tecido ×2** — `direct/fabric.gd` (grade de partículas com arestas/dobra próprias) vs `cloth/xpbd.gd` + `cloth/worn_layer.gd` (produção). `direct/garment_cage.gd` (malha reduzida, `CELL := .047`) vs `cloth/loose_garment.gd` (reticulado tetraédrico).
- **Remoção de roupa ×2** — `direct/garment_pull.gd` + `short_pull.gd` (máquina de estados `WORN → PULLING → … → RESTING` com gaiola) vs `cloth/controller.gd:344-379` `drag()` → `loose_garment.build()` (arrastar além de `leg*.09` solta a peça).
- **Casco de apoio ×2** — `rig/ground_balance.gd:70-124` `integrate()` (retângulos de sola) vs `rig/active/active_body.gd:645` `support_outline()` (cantos do pé + pelve + canela); `support_response.gd:21` usa o segundo. Dois cálculos de hull com geometrias diferentes.
- **Alvos de pé ×2** — `rig/ground_balance.gd:targets` (ponto/normal por sola) vs `rig/full_body_pose.gd:foot_goals` (Transform3D por sola, escrito por `balance_lab.gd:118-122`).
- **Aplicação de pose ×2** — `rig/active/pose_reference.gd:apply()` (dicionário de ângulos + travel) vs `rig/full_body_pose.gd:29` `apply()` (dicionário de request + `plant` + IK). Dois vocabulários de pose no mesmo projeto.
- **Sistemas de preset ×3** — `direct/preferences.gd:22` `PRESETS`, `direct/fabric_palette.gd` + `fabric_profile.gd`, `cloth/material_profile.gd:17` `preset()` (+ `rig/active/muscle_profile.gd:8` `PRESETS`).
- **Duplicação com `gameplay/` (dentro do escopo da pergunta):** `gameplay/contact_query.gd:22,159` **reutiliza** `BodyEnvelope.contact` (bom — não duplica); `gameplay/action_composer.gd:91` reutiliza `GroundMotion.squat_depth` (ruim — depende de um lab, ver §4). Não há cópia de cálculo de frame/âncora/apoio/envelope em `gameplay/` — o jogo consome os módulos de apoio, não os reimplementa. A exceção parcial é `gameplay/gameplay.gd:1149,1172` (`compose_custom_reference`, `fit_custom_feet`), que sobrescrevem os ganchos vazios de `lab.gd:707,710`.

---

## 4. Acoplamentos perigosos

- **O jogo herda o lab.** `gameplay/gameplay.gd:1` estende `rig/active/lab.gd`; o `_ready()` do lab (cria assento/encosto `:121,149`, carrega a biblioteca de poses, muda `Engine.physics_ticks_per_second` para `muscles.physics_hz`, `configure_space()` `:114`) roda dentro do jogo. `gameplay.gd:461-466` sobrescreve `create_panel`/`add_controls` como no-op, então a UI do lab não é construída no jogo — mas qualquer mudança em `lab.gd:_ready`, `tick_reference` ou nos ganchos (`adjust_reference`, `step_adjustment`, `custom_support`, `needs_diagnostics`) atinge o jogo. O `_input`/`_unhandled_input` do lab (`:507-561`, drag de segmento via `pick_drag`) está sobrescrito por `gameplay.gd:1441,1565`, logo **morto no jogo e vivo só na cena standalone** — armadilha para quem editar achando que afeta o jogo.
- **`gameplay/action_composer.gd:2,91`** faz `preload("res://rig/balance_lab.gd")` só para usar o `static squat_depth()` — o jogo depende de um arquivo de lab por uma função estática.
- **`cloth/body_envelope.gd:20,117-120`** lê `game.get("adult")` e `adult.get("pose_morph_weights")` (pesos de dent publicados pelo adulto) — o módulo de tecido conhece o objeto adulto do `gameplay/` e resolve com preguiça porque `cloth.configure` roda antes de `Adult.new()` (comentário `:108-116` documenta o bug anterior). Acoplamento tecido → gameplay/adulto.
- **`cloth/controller.gd`** trata `game` como duck-typed: `game.profile`, `game.core`, `game.seat`, `game.camera`, `game.interaction_mode`, `game.save_preferences()` (`:49-424`); chama `game.interaction_mode.sync_garments()` (`:126,374`). Qualquer renomeação em `gameplay.gd` quebra o tecido sem erro de compilação.
- **Conhecimento de pose adulta fora de `gameplay/`:** `rig/active/lab.gd:149-178` cria/mostra o encosto da variante `chair_lean` e `gameplay.gd:324-365` o posiciona (a variante está depreciada nos dados, ver Achados); `rig/active/active_body.gd:390,557-585` tem hold de joelho de chão calibrado para `prone`/`low_front`/`chest_close` (nomes de poses adultas em comentários e na calibragem); `rig/active/postural_memory.gd:176` comenta "(oral)". O núcleo genérico carrega calibragem específica de pose adulta.
- **Conteúdo adulto fora de `gameplay/`:** `assets/refine_buburosto.gd:391` `add_pressure_shapes` e `:455` `add_breast_shapes` criam morphs `chest_press`/`hip_press`; `assets/buburosto_oral.gd` constrói a cavidade oral (dentes/língua/garganta). É trabalho de import/autoria, não runtime — mas é detalhe de interação adulta fora de `gameplay/`. `mechanics/soft_tissue.gd:1-8` (`Peito D/E`, `Glúteo D/E`) idem, restrito ao lab da Rosé.
- **`diagnostics/buburosto_presence_capture.gd:4`** faz `preload("res://gameplay/buburosto_vitality.gd")` — diagnóstico depende do gameplay.
- **`rig/character_validator.gd:3`** faz `preload("res://cloth/outfit_profile.gd")` — rig depende de cloth (validação de figurino).
- **`rig/full_body_pose.gd:5`** faz `preload("res://mechanics/posture.gd")`, que estende `precision/pose_solver.gd` — cadeia rig → mechanics → precision.
- **Herança profunda:** `interaction.gd` → `precision/lab.gd` → `mobile/touch_lab.gd` → `mechanics/body_lab.gd` → `direct/direct_lab.gd` (5 níveis, 4 diretórios); `full_body_lab.gd` → `balance_lab.gd` → `active/lab.gd` → `gameplay.gd` (4 níveis). A demo do pirulito (`interaction.gd`, com `State`, `toggle_lollipop`, `_follow_mouth`) é classe base de todos os labs de toque — o `State.ATTACHED` do pirulito é lido em `mobile/touch_lab.gd:95,174,185`, `mechanics/body_lab.gd:139` e `direct/direct_lab.gd:542`.
- **Acoplamento bom (não é problema):** `gameplay/contact_query.gd:22,159` usa `BodyEnvelope.contact`; `direct/surface_picker.gd` é compartilhado por `cloth/` e `gameplay/interaction_mode_manager.gd:2`.

---

## 5. Comentários desatualizados

- `rig/active/lab.gd:312` — `show_message(content,"Active Ragdoll · 1.3.3.1")`: o rótulo de versão é 1.3.3.1; o produto é 1.4.10. Idem `rig/balance_lab.gd:32` (`"Active Ragdoll · 1.3.3"`), `rig/active/lab.gd:331` (botão `"Voltar ao equilíbrio 1.3.2"`) e `rig/full_body_lab.gd:118` (botão `"Equilíbrio e chão · 1.3.2"`).
- `direct/articulation_lab.gd:2` — `"Interface de diagnóstico. O nó Rose executa o mesmo IK e skin da cena principal."`: a cena (`articulation_lab.tscn:9`) instancia `direct_touch.tscn` (`rig121.glb`, Rosé), enquanto a cena principal é a BUBUROSTO com Active Body — não é mais o mesmo IK nem o mesmo skin.
- `rig/active/lab.gd:149-151` — `create_backrest()`: `"Encosto da variante chair_lean (N3)…"`: não diz que a variante está **depreciada** (`gameplay/sex_positions.gd:41`, `deprecated:true`, decisão do dono 2026-12-07) e que o jogo ainda a constrói/posiciona (`gameplay.gd:324-365`).
- `rig/active/postural_memory.gd:1-5` — cabeçalho `"POSTURAL MEMORY — 1.3.5.1.2 · Adaptive Postural Intelligence"`: tag de versão 1.3.5.1.2 num arquivo corrente da 1.4.10 (histórico, não descreve o estado atual).
- `mechanics/posture.gd:27` — `"A bancada usa o mesmo solver da Rosé."`: parcialmente desatualizado — `posture.gd` hoje é usado também por `rig/full_body_pose.gd` (caminho da BUBUROSTO), não só pela bancada da Rosé.
- Não desatualizados (verificado e mantido): `rig/active/active_body.gd:45-47` (remoção/religamento do joelho de chão port-31/port-47, consistente com `:557`); `rig/active/lab.gd:244-258` (remoção do freeze da referência, consistente com o código); `assets/refine_buburosto.gd:2` ("aplicado uma vez ao importar a derivada").

---

## 6. Gaps de contexto — os 10 mais importantes

1. `rig/active/muscle_profile.gd:11-16` — arrays `stiffness`, `max_force`, `max_torque` (ex.: pelve 110/650/150): o comentário diz só "para a massa declarada no perfil". Falta: onde/como foram medidos, para qual massa, em que data/série.
2. `rig/active/active_body.gd:245` `drive()` — parcela de perna `0.16` do teto, reforço de flexão `0.50`, hold de joelho `0.22`, momento de tronco `2.4` com amortecimento `0.85`, piso de suporte `0.82`, taxas `6.5/4.5`: há referências a séries port-*, mas nenhuma aponta para vídeo/spec/decisão do dono — são calibragens sem fonte única.
3. `rig/active/support_response.gd:15-69` — todos os limiares (desvio `.16`, offset `.20`, gatilho de passo `leg*.085`, pouso `.26/.32`, passo `.34 s`, cooldown `.32 s`, altura `.095`, fator de predição `.70`, queda `.45`/`.48`, tração mínima `.08`): **nenhuma fonte citada**.
4. `rig/active/postural_memory.gd:14-24` — `MAX_COM_SPEED 0.55`, `MAX_RMS 0.075`, `MIN_STABLE 0.40`, `SETTLE_AFTER_RELEASE 0.35`, `COMMIT_ALPHA 0.08`, `STRENGTH 0.85`: nenhum vídeo/spec/decisão citado.
5. `rig/ground_balance.gd:27-124` — banda de contato `1.65×`, verificação `1.8×`, normal mínima `.65`, limite de correção `leg*.18`, clamp de reação `gravity*4.`: sem fonte.
6. `cloth/body_envelope.gd` — peso rígido `.57`, 3 faixas longitudinais, refit a `1/18 s`, margem `.012`: sem fonte.
7. `cloth/xpbd.gd:5-10` — `FLOOR_TRANSLATION_SHARE .46`, `SKIN_TRANSLATION_GAIN 1.5`, `SURFACE_CORRECTION_LIMIT .052`, `SURFACE_TRAVEL_RATE .34*60`: sem fonte (e proibido alterar — documentar, não mexer).
8. `rig/active/pose_reference.gd:12-13` — `TRAVEL_MIN (-1.5,-0.94,-1.5)` / `TRAVEL_MAX (1.5,0.45,1.5)`: limites anatômicos de travel da pelve sem referência.
9. `interaction.gd:5-7,46-47,136,156,169` — `snap_radius 0.12`, `reaction_radius 0.45`, `mouth_speed 8.0`, blink `4.1/3.8/0.095`, offset `0.8`, ângulos `(-0.65, 0, 0.22)`, giro `±0.62`: calibragem da demo sem fonte.
10. `assets/refine_buburosto.gd:154-165` `edge_distance()` (decote `1.228+.116*strap`, barras `1.129/1.006`, `.156-x`) e `assets/buburosto_oral.gd:5-10` (`CHIN_DROP 0.011`, `LIP_ROLL 0.0054` etc.): curvas e deslocamentos do bind da BUBUROSTO sem nota de medição — só a verificação de saída existe (`buburosto_oral.gd:99` imprime `queda_labio_mm`/`verts_boca`, esperado `-15.8`/`435`).

Também sem fonte, fora do top 10: limites articulares em `rig/character_profile.gd:70-82` (pelve 28/32/20, quadril 86/32/42, joelho 4/116 etc.); centros das `AREAS` em `mechanics/soft_tissue.gd:7-8`; zonas de `precision/contact.gd:4-18`.

---

## 7. O que NÃO tocar

- **`cloth/xpbd.gd` — proibido alterar** (regra da casa; só auditado/leitura aqui). Inclui as constantes `:5-10` e o `step()` `:158`.
- **Colisores de `active_body.make_segment()` (`:108-166`)** — caixa/cápsula/esfera por papel, `radius_factor`, colisor de pé com `sole_for()`; e a estrutura de corpos/juntas (`make_joint()` `:167`, `update_limits()` `:209`, eixo Z da dobradiça com yaw de 90°). Qualquer toque muda o contato medido.
- **Pose importado `EyeBone_*_A01`** — nenhuma ocorrência na minha área (só `gameplay/buburosto_vitality.gd:74`, `diagnostics/buburosto_presence_capture.gd:88`, `tests/vitality_test.gd:17-25`); não substituir por identidade.
- **`rig/legacy_rose_skin.gd`** — sustenta a Rosé carregável (`rose_131.tres`); remover quebra os labs que carregam a Rosé.
- **`assets/refine_buburosto.gd` + `buburosto_oral.gd` + `buburosto_gusset.gd`** — rodam no import do `buburosto.glb`; reimportar muda a malha. Verificação de saída: `queda_labio_mm -15.8`, `verts_boca 435`.
- **`rig/active/postural_memory.gd` `floor_leg_reference()` (`:173`)** — lógica R2/C4 medida (joelho de chão, semeadura, `weight .65`); e `observe()`/gates de estabilidade.
- **`rig/active/support_response.gd:15` `advance()`** — passo/brace/tração calibrados; o jogo lê `feet` e `traction`.
- **`rig/ground_balance.gd:70` `integrate()`** — dinâmica vertical da raiz; o lab e o jogo dependem dela.
- **`rig/active/pose_library.gd`** — formato em disco (`user://active_ragdoll_poses.cfg`, `FORMAT 1`, máx. 48); mudar o formato órfã poses salvas do usuário.
- **`cloth/body_envelope.gd:contact()` / `garment_contact()`** — usados por `gameplay/contact_query.gd:159` (contato da peça); mudar o envelope muda o contato medido no jogo.
- **As cadeias de herança** (`full_body_lab → balance_lab → active/lab → gameplay`; `interaction → precision → mobile → mechanics → direct`) — reordenar quebra cenas e o jogo.
- **`rig/active/muscle_profile.gd` arrays de ganho** — reorganizar valores é mudança de comportamento; só documentar a fonte (ver §6 item 1).

---

## Achados (não corrigir — só listar)

- O ramo ereto de `_gravity_compensation()` está desligado por decisão medida (port-46), mas o código morto permanece após o `return` (`active_body.gd:594-614`).
- `chair_lean` está depreciada nos dados (`sex_positions.gd:41`) mas o encosto continua sendo criado (`lab.gd:149`) e posicionado/exibido pelo jogo (`gameplay.gd:324-365`); `backrest_top()` (`lab.gd:174`) não tem chamadas.
- Os labs `direct/`/`dynamic/`/`precision/`/`mobile/`/`mechanics/` usam modelos da Rosé (`rig121.glb`, `rig11.glb`, `full.glb`, `rose_portrait.glb`) — nada do que eles medem prova a BUBUROSTO.
- `direct/fabric.gd`, `direct/garment_cage.gd`, `direct/garment_pull.gd` são um segundo motor de tecido/remoção, anterior ao XPBD, ainda carregável pelas cenas standalone.
- As cenas de lab (`direct_touch.tscn`, `dynamic.tscn`, `precision_lab.tscn`, `mobile_lab.tscn`, `mechanics_lab.tscn`, `demo.tscn`, `rig/*/lab.tscn`) **entram no ZIP**; só são alcançáveis por troca de cena a partir dos botões dos labs, não pelo menu do jogo.
- `diagnostics/buburosto_face_capture.gd` e `buburosto_presence_capture.gd` não têm ponto de entrada em cena ou teste (só CLI com pasta como argumento).
- `interaction.gd` (demo do pirulito) é classe base de todos os labs de toque — o estado do pirulito (`State.ATTACHED` etc.) é lido fora da demo.

---

## Tabela-resumo

| Item | Classificação | Nota |
|---|---|---|
| Funções proibidas (`_lift_pelvis` etc.) | — | Zero ocorrências; nada a fazer |
| `active_body.gd:594-614` ramo ereto inalcançável (+ `_hip_load_moment`, `_apply_ankle_load_torque`) | **Remoção segura** (com ressalva) | Código morto pós-`return`; manter o comentário de decisão port-46 ao remover |
| `active_body.gd:497` `_pelvis_on_seat()`, `:77` `_balance_foot_tau`, `:57-58` `gravity_comp_torque/capped` (só escrita) | **Remoção segura** | Sem leitores; confirmar que nenhuma ferramenta externa lê `gravity_comp_*` (grep: nenhuma) |
| `segment.gd:10-11` `impulse_y`/`impulse_point` | **Remoção segura** | Telemetria sem leitor |
| `support_response.gd:4` `offset` (só escrita) | **Suspeito** | Pode ser saída futura planejada; confirmar com o dono antes de remover |
| `postural_memory.gd:23` `MARGIN`, `suspended`, `contacts_only` (só testes leem) | **Suspeito** | `MARGIN` é remoção segura; `suspended`/`contacts_only` são diagnóstico usado por testes — confirmar |
| `lab.gd:174` `backrest_top()` | **Remoção segura** | 0 chamadas; o jogo posiciona o encosto direto |
| `outfit_profile.gd:19` `by_mesh()` | **Remoção segura** | 0 chamadas |
| `loose_garment.gd:21` `sleeping_time` | **Remoção segura** | Declarado, nunca usado |
| `character_profile.gd:44` `shape_keys` | **Suspeito** | Só `rose_131.tres` define; pode ser campo de compatibilidade — confirmar |
| `diagnostics/*_capture.gd`, `diagnostics/buburosto_face.tscn`, `authoring/*.py` | **Suspeito** | Órfãos de referência; as capturas são CLI e os `.py` são Blender — confirmar se ainda se usam antes de remover |
| `direct/drag_cube.gd`, `direct/fabric.gd`, `direct/constraint_lab.gd`, `direct/articulation_lab.gd` (+ `.tscn`) | **Suspeito** | Cenas standalone órfãs; `fabric.gd` é motor antigo — confirmar se alguma validação ainda as abre |
| `dynamic/*` (lab/contato/mão/resposta) | **Reorganização sugerida** | Subconjunto de `precision/*`; extrair o comum (zonas, resposta, mão) para um módulo único ou remover `dynamic/` mantendo `dynamic.tscn` apontado para `precision/` — precisa de decisão (as cenas têm modelos diferentes: `full.glb` vs `rig11.glb`) |
| `precision/contact.gd` vs `mechanics/moving_contact.gd` | **Reorganização sugerida** | Zonas idênticas; unificar num único detector (manter a variante mutável do `moving_contact` como subclasse/parâmetro) |
| `direct/garment_pull.gd`/`short_pull.gd`/`garment_cage.gd` vs `cloth/controller`+`loose_garment` | **Reorganização sugerida** | Dois sistemas de remoção de roupa; o do `cloth/` é o do jogo — o do `direct/` só vive no lab |
| `gameplay/action_composer.gd:2` preload de `rig/balance_lab.gd` por `squat_depth()` | **Reorganização sugerida** | Mover `squat_depth()` (static puro) para um util compartilhado ou para `full_body_pose.gd` |
| `cloth/body_envelope.gd:117-120` leitura de `game.adult.pose_morph_weights` | **Reorganização sugerida** | Inverter a dependência (o adulto injeta os pesos no envelope em vez de o envelope ler o jogo) |
| `cloth/controller.gd` `game` duck-typed | **Reorganização sugerida** | Tipar/documentar a interface esperada do `game` (perfil, core, seat, câmera, interaction_mode, save_preferences) |
| `lab.gd:312,331`, `balance_lab.gd:32`, `full_body_lab.gd:118`, `articulation_lab.gd:2`, `lab.gd:149-151` comentários/rótulos desatualizados | **Reorganização sugerida** | Só texto; corrigir rótulos de versão e o comentário da `chair_lean`/articulação |
| `cloth/xpbd.gd`, colisores de `make_segment`, estrutura corpos/juntas, `EyeBone_*_A01`, `legacy_rose_skin.gd`, `refine_buburosto.gd`+oral+gusset, `postural_memory.floor_leg_reference`, `support_response.advance`, `ground_balance.integrate`, `pose_library` formato, `body_envelope.contact`, cadeias de herança, ganhos de `muscle_profile` | **Não tocar** | Ver §7 |
