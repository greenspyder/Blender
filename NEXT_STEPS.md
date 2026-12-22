> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · próximos passos (`rose/piece-initial-entry-1.4.10`)

Estado atual na branch `rose/piece-initial-entry-1.4.10` (`29853c4`). Este arquivo consolida a retomada após a migração para `core.skin`, a separação de `BUBUROSTO_ANCHORS` e a reexportação uniforme de `DynamicInteraction/game/assets/dih.glb` a partir de `Dih.blend11.blend`.

Documentos de referência: [CHECKPOINT.md](CHECKPOINT.md) · [ARCHITECTURE.md](ARCHITECTURE.md) · [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) · [VALIDATION.md](VALIDATION.md) · [ROADMAP.md](ROADMAP.md) · [AGENTS.md](AGENTS.md) · [next_steps_2.md](next_steps_2.md) · [NEXT_STEPS_3.md](NEXT_STEPS_3.md).

## 1. Validação headless imediata no Godot 4.7.2

Executar **um processo Godot por vez** em `DynamicInteraction/game` (scripts de `SceneTree` encerram sozinhos; não usar `--quit-after 1`) para confirmar o efeito das correções de `29853c4` frente ao baseline pré-correção registrado no [CHECKPOINT.md](CHECKPOINT.md):

1. Prioridade alta (tinham falhas no baseline):
   - `tests/piece_initial_entry_test.gd` (baseline: 4 falhas — recuo em `rear` e `real=false` em `low_front`).
   - `tests/adult_present_test.gd` (baseline: 5 falhas — `PRESENT oral` fora da câmera).
   - `tests/adult_gameplay_test.gd` (baseline: 1 falha — `base_px.y` fora da visão normal 400×400).
   - `tests/adult_position_test.gd` (baseline: 1 falha conhecida na câmera traseira).
2. Regressão das demais suítes:
   - `tests/adult_underdesk_test.gd`
   - `tests/adult_oral_climax_test.gd`
   - `tests/presentation_position_test.gd`
   - `tests/stability_hotfix_test.gd`
   - `tests/stability_observation_test.gd`
   - `tests/vitality_test.gd`
   - `tests/postural_fidelity_test.gd`
3. Revisão de asserções em testes que ainda leem `g.sk`:
   - Conferir `tests/adult_position_test.gd` e `tests/presentation_position_test.gd` onde ainda consultam `g.sk` em vez de `core.skin`, seguindo a regra de [VALIDATION.md](VALIDATION.md) (não afrouxar asserção para mascarar defeito; validar com captura visual quando necessário).

## 2. Verificação visual e ajuste fino (PC / GL Compatibility)

1. Gerar capturas das posições (`oral`, `rear`, `low_front`, `chair`, `prone`, `stand_lean`, `chest_close`, `surface`), de `present("oral")` e `present("chest")`, e da visão normal com a peça reexportada (`TIP_LENGTH = 0.146 m`).
2. Confirmar visualmente:
   - Se a glande entra alinhada ao vão entre os lábios visíveis da BUBUROSTO (`oral` e `low_front`) sem subir para nariz/olhos.
   - Se as âncoras `BUBUROSTO_ANCHORS` (`vaginal`, `breast_l/r`, `glute_l/r`) e `cum_drops` acompanham a malha física sem desvios.
   - Se o material `DihSkin` (`dih_albedo` / `dih_roughness`) e a proporção uniforme de `dih.glb` estão corretos sob iluminação de cena.
   - Compatibilidade de regressão na personagem legada Rosé (`rig121.glb`).

## 3. Higiene do repositório antes de empacotar

1. Decidir sobre o arquivo-fonte `Dih.blend11.blend` (não versionado na raiz) e não incluir `.godot/`, `desktop.ini` nem `*.uid` soltos nos commits.
2. Conferir que `DynamicInteraction/game/project.godot` e arquivos `.import` estão limpos e com quebras de linha preservadas.

## 4. Pacote e validação no Samsung Galaxy S25

1. Somente após zerar as regressões headless e validar visualmente no PC:
   - Gerar o pacote a partir de um commit limpo com `DynamicInteraction/package_integration.py` (sem `--dirty`, verificando extração, `--import --quit`, subida de `main.tscn` e log da BUBUROSTO com `queda_labio_mm -15.8` e `verts_boca 435`).
   - Não sobrescrever tags/ZIPs intocáveis (`v1.4.9` a `v1.4.10`).
2. Executar no **Samsung Galaxy S25** pelo usuário para aceite real de experiência (geometria da peça, entrada oral/vaginal, toque/arraste, câmera de estação e postura), mantendo pendentes as dívidas listadas em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) e [ROADMAP.md](ROADMAP.md).
3. Atualizar [CHECKPOINT.md](CHECKPOINT.md) com as medições obtidas e (em commit textual separado, se houver novo pacote) os hashes do ZIP gerado.


---

## 5. Melhorias estruturais e de experiência diagnosticadas no código (sem testes rodados ainda)

Leitura direta de `adult_interaction.gd`, `sex_positions.gd`, `camera_overlay.gd`, `gameplay.gd`, `lab.gd`, `active_body.gd`, `buburosto.tres` e `buburosto_muscles.tres` para orientar a próxima etapa de implementação:

### 5.1 Peça ancorada ao quadril do jogador (sem ficar presa na tela)

- **Onde está hoje:**
  - `adult_interaction.gd` (`REST_OFFSET`, `REST_POSED`, `_place_attached` linhas 761–818 e `pin_station_piece` linhas 821–824) prende a peça à `camera` como filha em `State.ATTACHED`, ou a crava em mundo alinhada ao plano da lente via `station_push` / `station_gap` (`sex_positions.gd:140-152`, `camera_overlay.gd:22-48`). Em visão livre (`REST_OFFSET = (0, -0.048, -0.52)`), o pivô fica praticamente diante da lente, passando sensação de objeto preso na tela.
- **O que mudar:**
  1. Ancorar a peça em **posição anatômica de quadril/baixo-ventre abaixo da câmera** (offset vertical negativo real abaixo do olho + pequeno avanço frontal), seguindo o **`yaw` horizontal** da câmera e desacoplada do `pitch` completo: ao olhar para a frente/cima a peça sai da visão naturalmente; ao olhar para baixo ela aparece por inteiro como parte do corpo do jogador.
  2. Remover o comportamento de "peça colada na lente/HUD" nas estações (`station_push` / `pin_station_piece`): a aproximação ao alvo deve acontecer pela posição da câmera/corpo do jogador e pelo avanço real da peça no eixo anatômico do quadril, mantendo entrada/recuo manuais suaves.

### 5.2 Modelo único de 3 modos da peça (`oral`, `vaginal`, `chest`) e botão "Apresentar"

- **Onde está hoje:**
  - `cycle_present()` (`adult_interaction.gd:980-984`) alterna apenas `["oral", "chest"]` (ignorando `vaginal`) e entra em `State.PRESENTED` com `_present_point()` + `_grip_goal()` (desanexando da câmera).
  - Em `vaginal`: `_zone()` (`1323-1324`) usa `inward = -frame.basis.y`, `_real_contact("vaginal")` (`1513-1514`) exige `depth in [0.005, 0.14)` e `lateral < ZONE_RADIUS * 1.45 * 0.8`, mas os sensores (`-0.065/-0.135`) e o ragdoll desalinhado quase sempre falham ou batem na coxa/pelve antes de entrar na caixa.
  - Em `chest` (titjob): `_zone_matches(kind)` (`1274-1275`) retorna **`false`** para `"breast"` / `"chest"`; `_contact_kinds()` (`1574`) mistura `"breast"` com `"breast_l"`/`"breast_r"`, enquanto `_real_contact("breast")` (`1516`) usa `inward = -chest.z` perpendicular ao tórax (perfurando o peito em vez de deslizar **entre** os dois seios); e `_present_point("chest")` (`1052-1055`) coloca a peça em `UP*0.17 + forward*0.10`, fora do canal mamário.
  - Além disso, existem ramificações divergentes entre `_posed()` (só `oral`), `_auto_insertion()` e `State.PRESENTED`.
- **O que mudar:**
  1. Unificar a interação em **exatamente 3 posições válidas da peça**: **`oral`** (boca — referência atual funcionando), **`vaginal`** (vagina) e **`chest`** (rente/entre os peitos — titjob), removendo variações paralelas.
  2. Fazer **"Apresentar"** (`cycle_present()`) alternar de forma direta e consistente entre as **3** (`oral` → `vaginal` → `chest`).
  3. Garantir que **toda posição de estação (`sex_positions.gd`) já inicie com sua posição de peça ativa e enquadrada**:
     - `oral`, `low_front` → `oral`
     - `rear`, `chair`, `prone`, `stand_lean` → `vaginal`
     - `chest_close`, `surface` → `chest`
  4. Corrigir a geometria de contato de cada modo:
     - **`chest` (titjob):** eixo de deslizamento paralelo ao esterno (`chest.y`) entre `breast_l` e `breast_r`, usando `CHEST_MORPHS` para juntar/comprimir os seios ao redor da haste e incluir `"breast"`/`"chest"` em `_zone_matches()` e `_real_contact()`.
     - **`vaginal`:** alinhar eixo de entrada/sensor à pelve real em `core.skin`, calibrar raio/profundidade e evitar bloqueio prematuro por colisão de coxas.


### 5.3 Diagnóstico de "Traseira / Nádegas" (`rear`) e colapso do ragdoll nas posições

- **Onde está hoje:**
  - `rear` usa `base: 3` (`Inclinação`), onde `adjust_reference()` (`gameplay.gd:505-520`) soma `lumbar` `+17°+15° = +32°`, `chest` `+12°+24° = +36°`, `head` `-14°` e `travel` `+(0, -0.03, +0.06)*leg`. Porém `buburosto.tres` limita `lumbar_limit=(26,24,18)` e `chest_limit=(29,32,22)`, `buburosto_muscles.tres` reduz `max_torque` (`pelvis=113`, `lumbar/chest=79`, `thigh=105`), e `joint_axes_degrees` está vazio (`{}`), gerando divergência entre o frame das juntas `Generic6DOFJoint3D` em `active_body.make_joint()` (`116`) e os ângulos do compositor.
  - **Disparo falso de queda em poses inclinadas:** `observe_recovery()` (`gameplay.gd:349`) entra em `Recovery` (`state=4`, força reduzida) sempre que `up < 0.52` ou `height < 0.56` em `base in [0, 3, 4]`, derrubando poses intencionais como `rear` e `stand_lean`.
  - **Corte brusco de suporte em `active_body.drive()` (`263`):** `factor = minf(1., support_capacity / reaction.length())` multiplica todas as forças lineares pela capacidade dos corpos atualmente em `active_support`; qualquer micro-perda de contato de um pé zera a sustentação do tronco/pernas e colapsa o corpo.
  - **Posições sem apoio físico compatível:**
    - `chair`: `place_pose_support()` (`gameplay.gd:205`) ainda orienta o banco usando `sk.global_basis.z` (eixo errado para BUBUROSTO) e `_raise_before_chair()` (`219-232`) alterna entre `base 0` e `base 1` disparando `Recovery`.
    - `prone` / `surface`: `tick()` + `fit_floor_reference()` (`422-491`) plantam a pelve no chão e zeram a força para baixo, mas injetam ondas senoidais de `clearance` (até `0.58*leg`) sem apoio real sob o quadril (`prone`) ou mesa (`surface`).
    - `stand_lean` / `chest_close` / `low_front`: sobrecarregam tornozelo/quadril sem abertura de base de pés nem compensação de centro de massa (`COM`) dentro do `support_outline`.
- **O que investigar e evoluir estruturalmente no ragdoll:**
  1. Auditar e calibrar `joint_axes_degrees`, limites articulares (`pelvis_limit`, `lumbar_limit`, `chest_limit`, `hip_limit`) e rigidez/torque de `buburosto_muscles.tres` para que `rear` e demais poses não saturem batentes mecânicos nem entrem em singularidade.
  2. Isolar `observe_recovery()` quando uma estação intencional estiver ativa (`positions.active()`), ou ajustar limiares por posição para que inclinações profundas não disparem recuperação de queda.
  3. Suavizar a transição de `support_capacity` e `floor_pose` em `active_body.drive()` (histerese/amortecimento de perda de contato, melhor distribuição de carga entre pés, joelhos, mãos e banco).
  4. Corrigir `place_pose_support("chair")` para usar o referencial físico da BUBUROSTO (`core.skin` / `_model_basis`) e revisar a cinemática de `rear` (base estável de pernas + flexão de quadril sem colapso) e apoios reais de `prone`/`surface`/`low_front`.

### 5.4 Ritmo realista da satisfação até o pico (clímax mais lento)

- **Onde está hoje:**
  - `adult_interaction.gd` (`49-51`, `1334-1342`): `RATE_BASE = 5.0`, `RATE_DEPTH = 26.0`, `DECAY = 7.0`, com multiplicadores `×1.15` (oral), `×1.25` (zona da posição) e `×clamp(0.55 + speed*6.0, 0.55, 1.7)` — somando até **~75,7 %/s** (clímax em apenas **1,3 a 3 segundos**).
- **O que mudar:**
  1. Reduzir `RATE_BASE` e `RATE_DEPTH` para um ritmo realista (**~20–45 segundos** de estímulo constante até 100%, em vez de ~2 s), com curva progressiva (crescimento gradual no início, maior resposta à cadência e profundidade sustentada perto do pico).
  2. Suavizar `DECAY` para que pequenas pausas ou troca de modo não drenem a barra instantaneamente (`7.0 %/s` atual é agressivo para pausas reais).
  3. Revisar expectativas temporais em `tests/adult_oral_climax_test.gd` e workflows depois de definir o novo tempo-alvo.

