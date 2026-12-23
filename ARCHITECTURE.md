# ROSE · arquitetura

Ponta de código: branch `rose/menu-v2`. Cena que o jogo abre: `res://ui/menu_v2/menu_v2.tscn` (`project.godot` → `run/main_scene`). O texto a partir de «Legado V1» descreve o ragdoll de `gameplay/main.tscn`. Esse caminho ainda existe e abre pelo botão Menu V1. Não é mais a cena principal. A seção «Legado V1» está marcada como não conferida: não foi relida contra o código nesta leva.

## Menu V2 — quem chama quem

```
menu_v2.tscn
  menu_v2.gd
    POSES / POSE_DISPLAY          ordem e rótulo dos botões (lista estática)
    PoseRegistry.get_poses()      só id -> res://poses/hibana_<id>.gd
    PoseRegistry.open_menu_v1()   troca para gameplay/main.tscn
    pose_stage.tscn               meta pose_id + pose_script_path
      pose_stage.gd               filho: selo oral do blow (a cena aponta aqui)
        pose_stage_camera.gd      meio: enquadramento, órbita, zoom, trava, N2
        pose_stage_core.gd        pai: o resto do palco
        poses/hibana_<id>.gd      sample / frações / câmera / âncora
        internal_anatomy.gd       canais (não é parâmetro da pose)
        erection_model.gd         curvas por pose_id
        fluid_renderer.gd         fluido, json por pose
        lineart / roupa / nádega  corretivos json ao lado do palco
gameplay/main.tscn                V1, só pelo botão
  gameplay.gd extends rig/active/lab.gd
```

`pose_stage.gd` (1475 linhas, 30 funções) estende `pose_stage_camera.gd` (241 linhas, 9 funções), que estende `pose_stage_core.gd` (4785 linhas, 136 funções). O filho tem o bloco do selo oral, de `_seat_blow_hands` a `_vmean`. O pai declara seis desses métodos vazios (`_seat_blow_hands`, `_seal_blow_mouth`, `_blow_lips_snapshot`, `_garganta_drop`, `_garganta_bend_deg`, `_vmean`) só para o parser; no nó da cena roda o filho. A câmera, de `_frame_camera` a `_on_lock_pressed`, está no script do meio. O pai declara vazios `_frame_camera`, `_update_n2_camera`, `_update_camera`, `_zoom_by`, `_on_zoom_in_pressed`, `_on_zoom_out_pressed` e `_on_lock_pressed`. `_update_free_camera` e `_enter_free_camera` só são chamados de dentro do módulo da câmera. A cena não mudou de script.

Cada `poses/hibana_*.gd` expõe `POSE_ID` (igual ao nome do arquivo) e `POSE_NAME` (não vazio). O registro usa `POSE_NAME` no campo `name`. O menu não lê esse campo: o botão continua `POSE_DISPLAY`. O teste trava os dez rótulos atuais. `blow` não declara `POSE_ID` no mesmo arquivo que o corpo, porque `hibana_blow_grossa.gd` estende o corpo e o GDScript não deixa o filho redeclarar `const`. O corpo está em `poses/blow_body.gd` (não entra no registro: o prefixo obrigatório é `hibana_`). `hibana_blow.gd` só acrescenta `POSE_ID` e `POSE_NAME`. `DISPLAY_NAME`, onde ainda existe, é o mesmo texto que `POSE_NAME`.

`amazon_limpa` não está em `POSES` e não está em `res://poses/`. O script está em `res://archive/poses/hibana_amazon_limpa.gd`, com `POSE_ID` `amazon_limpa`. `male_base.gd` não entra no registro; o botão Male é outro caminho em `menu_v2.gd`.

Prova sem palco: `tests/pose_registry_contract_test.gd`. O runner `tests/run_scenetree_no_stage.sh` lista os SceneTree cujo fonte não menciona `pose_stage` (87; 110 `tests/*.gd`, 97 estendem `SceneTree`, 6 citam `pose_stage`, entre eles `canal_wall_test.gd`, e 4 diagnósticos `*_capture.gd`/`*_diag.gd` ficam fora do glob padrão, só por argumento). Cada teste tem prazo (`TIMEOUT_SECS`, padrão 180): um SceneTree que erra e não chama `quit()` não trava a lista. Contagem e triagem vigentes em `docs/RODAR_E_TESTAR.md` (na ponta `a353467` os 88 de então rodaram: 55 PASS, 24 FAIL, 9 TIMEOUT — histórico, não a lista atual).

## Onde fica o parâmetro

| Sistema | Arquivo | O que é parâmetro |
|---|---|---|
| Lista do menu | `ui/menu_v2/menu_v2.gd` | `POSES`, `POSE_DISPLAY` |
| Descoberta | `ui/menu_v2/pose_registry.gd` | `POSES_DIR`, `POSE_PREFIX`, `V1_SCENE` |
| Pose | `poses/hibana_<id>.gd` | `POSE_ID`, `POSE_NAME`, câmera, fps, ciclo, base pose, âncora. Não copiar número de uma pose para outra |
| Corpo da blow | `poses/blow_body.gd` | o que `blow` e `blow_grossa` herdam, menos o id |
| Palco | `ui/menu_v2/pose_stage.gd` + `pose_stage_camera.gd` + `pose_stage_core.gd` | selo oral no filho; câmera no meio; mira, separação e corretivo no pai |
| Ereção | `ui/menu_v2/erection_model.gd` | `params_for(pose_id)` |
| Canal | `ui/menu_v2/internal_anatomy.gd` | `CANALS` |
| Fluido | `ui/menu_v2/fluid_*.json` | evento por pose |
| V1 corpo | `rig/active/*.gd`, `gameplay/*.gd` | perfil, compositor, câmera orbital |
| Fora do menu | `archive/poses/hibana_amazon_limpa.gd` | pose antiga, não descoberta |

## Fila de refatoração

Feito, um corte: o selo oral saiu de `pose_stage_core.gd` para o filho.

Feito, outro corte: a câmera saiu para `pose_stage_camera.gd`. Os quatro testes que instanciam `pose_stage.tscn` (`male_body_toggle_test`, `blow_grossa_xray_test`, `internal_anatomy_test`, `erection_model_test`) repetiram as mesmas linhas PASS/FAIL depois desse corte, na ponta `bb8c0a6`. Nessa ponta `erection_model_test` já falhava «palco blow murcho 1.00 -> duro 0.99 em 6s» e «palco blow haste cresce ate o normal (escala Y 0.981->0.981)». Não foi investigado. O commit posterior `dd0f01c` reescreveu essas asserções; esta leva não reexecutou o teste.

Feito: um vocabulário `POSE_ID`/`POSE_NAME`, sem trocar `POSE_DISPLAY`. Feito: `amazon_limpa` arquivada, com prova no teste de registro. Feito: o runner dos SceneTree sem palco, com prazo.

Próximo corte do palco: o bloco do corpo dele em `pose_stage_core.gd`, de `_load_male_body_state` a `_build_male_hands_only`. Um commit, com `male_body_toggle_test` antes e depois. Não é câmera, nem selo, nem corretivo de malha.

Não mexer nesta frente: anatomia, número de pose, malha, conteúdo adulto. Não há gdUnit4.

## Legado V1 — não conferido

> Estado: histórico (era 1.4.9.3/1.4.10, etiquetado 2026-12-22
> sobre `fda54382`). Esta seção não é instrução vigente: comece
> pelo topo deste arquivo, [`AGENTS.md`](AGENTS.md) e
> [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · arquitetura em 1.4.9.3


O que o código faz na ponta `b0f218c` (com atualizações da branch `rose/piece-initial-entry-1.4.10` em `29853c4`; próximos passos em [NEXT_STEPS.md](NEXT_STEPS.md), [next_steps_2.md](next_steps_2.md) e [NEXT_STEPS_3.md](NEXT_STEPS_3.md)). Não descreve sistemas planejados. Árvore de jogo: `DynamicInteraction/game`. Cena principal: `res://gameplay/main.tscn`. `gameplay.gd` estende `rig/active/lab.gd`.

Dois solvers distintos. O corpo é um ragdoll de corpos rígidos com juntas e um motor PD em `active_body.drive`. O tecido solto é XPBD em `cloth/xpbd.gd`. Não são o mesmo código.

## Ordem de um quadro

`lab._physics_process` roda primeiro, porque `gameplay._physics_process` chama `super`:

1. `tick_reference`, um subpasso por quadro quando a física está em 120 Hz. `lab` grava `Engine.physics_ticks_per_second` com `muscles.physics_hz` (120 no perfil). O laço interno também usa 120, então o padrão não empilha subpassos.
2. `gameplay.tick_reference`: `observe_recovery`, marca `floor_pose` e `adaptive_stance`, `observe_actions` a cada 0,05 s, `composer.advance`, `super.tick_reference` (blend da transição e `adjust_reference`), replanta a referência de deitada/de bruços se a transição ainda corre.
3. `core.drive`: mede centro de massa e apoios, persegue a referência com força e torque limitados.
4. `pull_segment` e `core.present` (o esqueleto visual segue os corpos).

Depois, ainda em `gameplay._physics_process`:

5. Se há posição sexual, `positions.step`.
6. `stimulus`, `hip_contact`, `cloth.step`, `adult.step`.
7. Se a posição está ativa e o olhar não está solto, a câmera vira estação e o jogador não anda. O quadro termina.
8. Senão, `player.step` (só com `observation.returning == 0`), altura sem deixar a lente subir o teto em pé, `observation.step` / `rest`, `vitality.step`, `update_camera`. Com olhar solto e estação, `adult.pin_station_piece`.

`_process` só atualiza a interface e `hands.sync`. `apply_grip` aplica força e torque no corpo rígido na hora, dentro de `adult.step`, depois de `core.drive` e antes da integração do quadro. Não espera o `drive` seguinte.

## Active Body

| Peça | Arquivo | Função |
|---|---|---|
| Corpos, juntas, motor | `rig/active/active_body.gd` | `build`, `make_segment`, `make_joint`, `drive`, `apply_grip`, `measure` |
| Segmento rígido | `rig/active/segment.gd` | integra força; avisa "Velocidade excepcional" e corta o pico |
| Perfil muscular | `rig/active/muscle_profile.gd` | `STATES`: Animated, Active, Relaxed, Passive, Recovery. Forças em `state_strength` |
| Laboratório / cena de jogo | `rig/active/lab.gd` | referência, assento, transição, recuperação |
| Resposta de apoio | `rig/active/support_response.gd` | desloca a referência quando o apoio some, só em estado 0, 1 ou 4 conforme o caso |

Papéis: pelve, lombar, tórax, cabeça, braços, antebraços, mãos, coxas, canelas, pés. Cada um é um `RigidBody3D` com forma. As juntas são `Generic6DOFJoint3D` (ou dobradiça na canela), limites vindos do perfil. O osso visual não é o corpo físico: `present` copia o corpo para o esqueleto.

Estados motores, índice usado no código: 0 Animated (força 1,35), 1 Active (1), 2 Relaxed (0,32), 3 Passive (0), 4 Recovery (0,90, escalado por `recovery_phase`). `select_state` em `active_body.gd` zera a fase ao entrar em 4. O jogo também chama `select_state` em `lab.gd` / `gameplay.gd`.

`floor_pose` muda o motor: não trata o pé como perna de passo e tira a componente da força que empurra o corpo contra o chão. A referência de deitada/de bruços gira a pelve em `gameplay.tick` e `fit_floor_reference` planta o mais baixo entre cabeça, pelve, lombar e tórax.

O assento é um `StaticBody3D` criado em `lab.create_seat`. `set_seat_visible` mostra o mesh e liga a forma. Fora da cadeira a forma fica desligada.

Na Fase 2 o banco, quando a pose é cadeira, fica no meio dos glúteos de `core.skin`, na altura `chão + 0,50×comprimento da perna`, com +Z no posterior de `adult.rear_horizontal()` — não em `sk.global_basis.z`. Enquanto a pelve está acima de `seat_top + 0,36` o banco fica escondido, mesmo se uma coxa chegou a tocá-lo: esse toque com a pelve alta trava um joelho no batente reto. A dobradiça da canela, no Godot Physics, gira no Z do nó. Um yaw de 90° leva esse Z a +X, o eixo lateral medido nos dois esqueletos (osso X da Rosé, osso Z da BUBUROSTO). A janela fica a do perfil com o sinal negado (−116°…+4° na Rosé): é o lado em que o joelho dobra para a frente. `drive` não corta a mola num quadro: `support_scale` aproxima o apoio cru a 6,5/s ou 4,5/s; em pose de chão o cru não desce de 0,82. No chão, o erro ao longo desse eixo livre recebe no máximo 0,22 do teto, e o momento do tronco amortece a 0,85. Recovery continua no estado 4. Estação ativa não conta como queda só porque o tronco pedido é baixo; a subida do chão até a cadeira ainda usa esse estado e, ao passar da altura do banco, volta ao motor ativo.

## Compositor e referência dinâmica

`gameplay/action_library.gd` define as bases, nesta ordem: Em pé, Sentada, Agachada, Inclinação, Caminhada, Personalizada, Ajoelhada, Deitada, De bruços. Índices 0 a 8.

`gameplay/action_composer.gd` guarda a base e as ações cíclicas (agachar, flexão, balanço, braços, olhar). `select_base` só grava o índice. `reason` recusa ação cíclica sem pé ou assento, com tronco caído, ou com o centro de massa fora do polígono de apoio. `advance` soma a ação na prévia.

`rig/active/pose_reference.gd` é a referência dinâmica: viagem da pelve em comprimentos de perna e ângulos no referencial de repouso, com limites do perfil. `gameplay.adjust_reference` escreve essa prévia (agachamento, inclinação, recuperação, oral, traseira, em pé inclinada, frontal aproximada) e chama `composer.apply`. Não escreve osso de jogo por fora do motor.

`gameplay.select_base` troca a base, arma a transição (`start_pose_transition`, 0,60 s; piso pede pelo menos 1,15 s; superfície 3,4 s; de bruços 2,6 s) e, ao voltar a ficar em pé com a pelve baixa, entra no estado Recovery.

`rig/active/postural_memory.gd` observa apoios e, se a pose assenta, devolve um blend curto para a prévia. `pose_library.gd` grava poses customizadas. Não é memória de personalidade.

## Câmera e jogador

O jogador não é o corpo da personagem. `gameplay/player_controller.gd` move um ponto de câmera no plano, com agachar/em pé (`adopt`, `adjust_height`, `stand_height`, `crouch_height`). A altura em pé só muda em `adopt`. O laço de jogo impede que a lente suba esse teto.

`gameplay/camera_rig.gd` tem constantes orbital e primeira pessoa. `set_mode` não troca o modo: `gameplay.set_view_mode` força o orbital. O enquadramento útil é outro:

- Livre: órbita em torno do alvo. `camera_rig.apply` recentraliza. Um olho escrito à mão no mesmo quadro é perdido se o processo continuar.
- Estação: `sex_positions.gd` calcula olho e alvo a partir da âncora (boca, vagina ou meio do peito) e do lado pedido (`face`). `framing.station` congela esse quadro. O jogador ainda aplica poucos graus por cima.
- Olhar solto: `gameplay/observation.gd`. `release` guarda o quadro e marca `detached`. `restore` chama `_finish` no mesmo quadro. O blend de 0,45 s foi removido porque deixava `detached` preso. Com `detached`, Vitality e o vaivém oral não puxam o corpo, e a peça fica na lente da estação (`pin_station_piece`). `rest()` lê `core.skin` e só cai para `sk` se a pele não existe. O alvo da respiração e do olhar é a pose visível naquele quadro, com o mesmo deslocamento de antes. Não acumula.

## Interação adulta e posições

`gameplay/adult_interaction.gd`, nó na cena. Estados da peça: `ATTACHED`, `DETACHED`, `PRESENTED`. `set_enabled` é o botão Adulto: esconde a peça e limpa o estado. Não há segunda checagem de idade.

`step` conduz zona, oral, inserção dinâmica (`_oral_feeding`, `_auto_insertion`), barra, respiração, morphs e `_position_pose`. Apresentação (`_presentation`) só pede morph de peito e as mãos em `_presentation_hands`. `clear_pose_residual` zera spread, lean, o alvo de nudge e os acumuladores de inserção manual/automática. `_lift_pelvis`, `_lean_along`, `_lean_chest` e `_open_thighs` existem e não são chamados.

`gameplay/sex_positions.gd` lista `free`, `oral`, `rear` e as seis apresentações. `select` liga a estação. `gameplay.select_position` escolhe a base de novo mesmo se o índice já for o mesmo, coloca ou esconde o banco (`place_pose_support`) e limpa o resíduo antes de calcular o quadro. `_raise_before_chair` impede sentar com a pelve ainda no chão.

Em posições de estação, a peça usa a malha exportada de `Dih.blend11.blend` (`assets/dih.glb`, instanciada via `DefaultPieceScene` em `adult_interaction.gd`, escala uniforme reduzida mantendo a proporção original do `.blend`, com `TIP_LENGTH = 0.146 m`) e nasce fora do volume alvo (`gap` 0,055 m na oral e `push` 0,075–0,090 m nas demais), alinhada e apontando na direção da cavidade/zona da pose. Na oral, `_mouth_point` calcula o vão real entre os lábios superior e inferior (no espaço de `core.skin`), `_place_attached` alinha a glande diretamente ao plano da boca e `_oral_box_ok` bloqueia contato e satisfação quando o `tip` está acima da boca (região dos olhos/nariz). A inserção ocorre de forma dinâmica por arraste manual do jogador (em `ATTACHED` ao longo do eixo de profundidade da peça, ou em `DETACHED`/`PRESENTED` pelo espaço) ou automaticamente pela ação da personagem (autonomia após `AUTO_DELAY` ou ação cíclica no compositor). A barra de satisfação só contabiliza progresso quando `_real_contact` confirma a peça efetivamente dentro do volume alvo (`zone.depth >= ORAL_ENTRY` na oral e `VAGINAL_ENTRY..VAGINAL_DEPTH_MAX` na vaginal), fora da transição inicial. Para leitura anatômica do corpo visível, `adult_interaction.gd` (`_phys_sk()`, `_bone_frame`, `_bone_point`, `anchor`, `cum_root`, `_compose_scale`) e `sex_positions.gd` (`_model_basis()`, `posterior`) usam `core.skin` em vez do esqueleto numérico de referência `sk`, selecionando `BUBUROSTO_ANCHORS` quando `profile.character_id == "buburosto"` e preservando `ANCHORS` para a Rosé legada. Oral (base ajoelhada, `hip: true`) e traseira (base inclinação) continuam com os ajustes de referência em `adjust_reference` e `tick`.

Toque: `gameplay.gd` lê toque e mouse, `hip_contact.gd` segura o quadril, `contact_persist.gd` separa contato esquerdo e direito, `procedural_hands.gd` desenha as mãos. O elipsoide de `hip_contact.begin()` continua o da Rosé, `Vector3(0.084*sign, 0.925, -0.133)` com raios `(0.103, 0.132, 0.085)`, no espaço da malha antes do skin. A medição da Fase 1 achou esse volume na `Body` da Rosé (vértice mais próximo a 9,5 mm) e também sobre `Butt_L`/`Butt_R` da BUBUROSTO. O lado de trás da câmera de `rear` é `adult.rear_horizontal()`: horizontal de (meio dos glúteos − vagina), não `sk.global_basis.z`. O laboratório `mobile/touch_lab.gd` não é a cena principal.

## Rostos, morphs, Vitality

Importação da BUBUROSTO: `assets/refine_buburosto.gd`. A fundação aprovada em `d8c1236` mantém `Mouth_Open01` com mandíbula, dentes, língua e cavidade. No import atual o log repete `queda_labio_mm -15.8` e `verts_boca 435`.

`adult_interaction` escreve a boca, o queixo, a língua e o rubor quando a posição ou o contato pedem. `blink` é o relógio de piscada desse nó.

`gameplay/buburosto_vitality.gd` só corre com `character_id == buburosto`, fora de posição, contato, agarre, clímax, ejaculação, peça apresentada e zona. Escreve `Mouth_Smile01`, `Eye_Tired`, `Brow_Up_L/R` e compõe `EyeBone_L_A01` / `EyeBone_R_A01` sobre a rotação importada. Esses ossos não são segmentos do Active Body. Substituir o pose pela identidade tira o olho da órbita. O balanço do corpo, quando corre, é `apply_grip` curto na pelve. Com olhar solto, a função devolve o olho ao repouso e não pede o grip.

## Vestuário

`cloth/controller.gd` prepara o figurino (`outfit_profile.gd`, `garment_profile.gd`), a camada vestida (`worn_layer.gd`) e o pano solto. `cloth/xpbd.gd` resolve distância, dobra e contato contra `body_envelope.gd` e os colisores do corpo. `gameplay` chama `cloth.step` depois do `drive`.

O figurino de jogo da BUBUROSTO usado nas capturas neutras tem malhas `Blusa` e `Calca` por cima de sutiã e calcinha. hair11 não foi substituído (`assets/hair11.glb`).

Na 1.4.10, `garment_profile.loose_contact` seleciona o contato da blusa e da calça soltas da BUBUROSTO. O envelope usa os extremos da pele no referencial do osso e reajusta seus planos quando a caixa da pele é atualizada. Durante a varredura, o ponto anterior é transformado com o histórico do osso e o atual com a pose apresentada. O XPBD mantém as restrições de costura, forma e pega. A sonda triangular mede a superfície desenhada fora do tick de gameplay. O que ainda atravessa está em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md).

Não há solver de tecido mole para seio, nádega ou lábio. O jiggle desses volumes, descrito em [GUIDELINE.md](GUIDELINE.md), é resultado desejado, não um sistema presente. O Active Body e o XPBD da roupa não fazem esse papel.

## Personagens

`gameplay/ui/characters.tres` aponta para `rig/rose_131.tres` e `rig/buburosto.tres`. `character_manager.gd` instancia um modelo, valida com `rig/character_validator.gd` e troca a cena. Falha de modelo não derruba a cena atual. A prioridade de produto é BUBUROSTO. Rosé continua carregável e não recebe Vitality.

## O que não é o jogo principal

`direct/`, `mobile/`, `mechanics/`, `precision/`, `dynamic/` e `authoring/` são laboratórios. `tutorial/` e `tests/` não entram no ZIP. O pacote é `DynamicInteraction/package_integration.py`: `git archive` de `DynamicInteraction/game`, barras POSIX, sem `.godot`, `tests`, `tools`, `authoring`, `tutorial`, `.py` e `.md`. `project.godot` fica na raiz do ZIP. `LEIA_PRIMEIRO.md` é escrito na hora do pacote.
