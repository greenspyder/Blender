# R0 — Resultados das sondas de leitura (BUBUROSTO, 5802b16a)

Status: **medição apenas — nada foi corrigido, commitado ou alterado no
repositório.** Sondas fora do repositório, em `phase-2-2/`. Nenhuma
validação no Android.

| | |
|---|---|
| Base | checkout verificado `phase-2-1-2/proj-5802`, branch local `rose/buburosto-phase-2-2-refinement`, HEAD `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` (`phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`), `--headless --fixed-fps 60` |
| HOME | `/tmp/rose-home-r0` (limpo, criado para esta execução) |
| Personagem | `buburosto`, perna `0.84598444402218 m` (confirmado nas 3 corridas) |
| Invocação | `HOME=/tmp/rose-home-r0 <godot> --headless --fixed-fps 60 --path <proj>/DynamicInteraction/game -s <sonda>` — caminho absoluto fora de `res://`, validado primeiro com `r0_smoke.gd` (exit 0). Um processo Godot por vez; sondas `SceneTree`, sem `--quit-after`. |

## Arquivos desta entrega

| Arquivo | Conteúdo |
|---|---|
| `r0_probe_neck_drag_attach.gd` | Sonda (a) yaw, (b) ganho do arraste, (d) attach |
| `r0_probe_yaw2.gd` | Sonda (a) follow-up: controles adulto on/off e máximo em pose ereta |
| `r0_probe_prone.gd` | Sonda (c): cópia de `probe_buburosto.gd` + série do joelho |
| `r0_smoke.gd` | Smoke test da invocação por caminho absoluto |
| `r0-probe-neck-drag-attach.log` | Log bruto da sonda 1 (exit 0, ~42 s) |
| `r0-probe-yaw2.log` | Log bruto do follow-up de yaw (exit 0, ~23 s) |
| `r0-probe-prone.log` | Log bruto da sonda 2 (exit 0, ~146 s; 2.340 linhas `KNEE`) |
| `R0_PROBE_RESULTS.md` | Este relatório |

Aviso recorrente nas 3 corridas (não é erro da sonda): `WARNING:
Velocidade excepcional em palm_r / fore_r / foot_l` em
`rig/active/segment.gd:21`, uma ocorrência por corrida, sem falha.

## (a) Amplitude de yaw cervical — limite, yaw alcançável, rosto em rear

### Valor do limite (estático, código)

| Fonte | Valor |
|---|---|
| `rig/character_profile.gd:67` | `head_limit = Vector3(28, 40, 15)` graus — **yaw (Y) = 40°**. `rig/buburosto.tres` **não** sobrescreve `head_limit` (grep: nenhuma ocorrência de `limit` no arquivo); o limite é o mesmo da Rosé. |
| `rig/active/muscle_profile.gd:40-56` (`bounds()`) | `head` → `head_limit`, multiplicado por `limit_scale[group]`; `limit_scale` é 1,0 em todos os grupos (`buburosto_muscles.tres` não o sobrescreve). |
| `rig/active/pose_reference.gd` (`clamp_angles`) | `clamp_angles("head", (0,90,0))` medido na sonda → **(0, 40, 0)**. O clamp da referência corta 90° em 40°. |
| `rig/active/active_body.gd:159-181` (`update_limits`) | Junta `Generic6DOFJoint3D` da cabeça com limites angulares **x ±28°, y ±40°, z ±15°** (lido em runtime de `core.joints["head"]`). |
| `rig/full_body_pose.gd:42,157-159` (`angles()`) | A referência da cabeça é clampada por `head_limit` a cada `apply()`. |
| `rig/active/muscle_profile.gd:9-10` | Pescoço (grupo 2): `max_torque` **18 N·m** na BUBUROSTO (24 padrão). |

O jogo nunca comanda mais que **20°** de yaw de cabeça:
`gameplay/gameplay.gd:515` — `request.head = Vector3(-8, 20 if prone else 0, 0)`.
Em poses de pé o yaw comandado é sempre 0
(`rig/balance_lab.gd:84` zera `preview.head` a cada tick; só há
adições em X/Z em `gameplay.gd:588`).

### Yaw medido em runtime

Métrica: `physical_pose(role).basis * rest(role).basis.inverse() *
Vector3.BACK` — a mesma fórmula de "face" que o próprio jogo usa em
`gameplay/gameplay.gd:354` — projetada no plano horizontal; ângulo
com sinal entre as faces de cabeça/peito/pelve. `rosto-vs-camera` é o
ângulo entre a face da cabeça e a direção cabeça→câmera (0° = olhando
para a câmera, 180° = de costas para ela).

| Condição | cabeça-vs-peito (físico) | cabeça-vs-pelve | peito-vs-pelve | referência cabeça-vs-peito | rosto-vs-câmera |
|---|---|---|---|---|---|
| rear assentado, adulto **ligado** (sonda 1, 600 q) | **+37,37°** | +19,84° | −17,53° | −0,00° | 162,63° |
| rear assentado, adulto **ligado** (yaw2, 600 q) | **+14,46°** | −28,57° | −43,03° | −0,00° | 149,41° |
| rear assentado, adulto **desligado** (yaw2, 180 q) | **+6,63°** | +7,27° | +0,63° | −0,00° | 173,19° |
| prone assentado (sonda 1, 780 q) | 36,06° | −87,41° | −123,47° | 61,03° | 121,87° |
| CUSTOM, draft em prone, head.y=90 (sonda 1, 600 q) | −45,39° | +86,88° | +132,27° | 43,54° | 67,35° |
| **CUSTOM-ERETO, draft em rear, head.y=90, adulto desligado (yaw2, 600 q)** | **+51,05°** | **+51,39°** | +0,34° | **+48,92°** | 128,66° |
| CUSTOM-ERETO, head.y=90, adulto ligado (yaw2, 180 q) | +46,07° | +39,54° | −6,52° | +48,92° | 140,70° |

Leitura:

- **Máximo alcançável (pose ereta, comando máximo): cabeça-vs-peito
  físico +51,05°** (adulto desligado; referência +48,92°). O valor
  passa um pouco dos 40° do limite por junta porque a referência da
  cabeça (40°) soma-se a um yaw residual do peito capturado no draft
  (~9°); o físico acompanha a referência com ~2° de overshoot. A
  cadeia completa (pelve 32° + lombar 24° + peito 32° + cabeça 40° =
  128° teóricos) continua muito abaixo dos ~180° necessários.
- **Em rear normal o rosto não fica visível.** Com o adulto desligado
  (só pose + mola), a cabeça fica a 6,63° do peito e o rosto a 173°
  da câmera traseira — praticamente de costas. Com o adulto ligado,
  os grips torcem a cabeça (14–37° conforme a corrida) e o rosto
  chega a 149–163° da câmera — ainda longe de visível.
- **Os 14–37° de rear com o adulto ligado não vêm da pose** (a
  referência é 0°): vêm dos grips do sistema adulto — `_position_look`
  (`adult_interaction.gd:1962-1982`, ramo vaginal puxa a coroa da
  cabeça para trás/lado) e do grip de contato. Prova: com o adulto
  desligado o peito-vs-pelve vai de −43° para +0,63° e a cabeça
  volta para ~7°. A diferença entre as duas corridas com o adulto
  ligado (37,37° vs 14,46°; peito-vs-pelve −17,5° vs −43,0°) é fase
  do limit-cycle de rear (P2): valores pontuais de yaw em rear com o
  adulto ligado dependem da fase da oscilação.
- **Os números de prone da sonda 1 não são yaw válido.** Com o tronco
  horizontal, a projeção das faces no plano horizontal é degenerada
  (faces quase verticais); além disso, o componente Y do Euler da
  cabeça age em torno de um eixo horizontal depois que a pelve deita
  (`gameplay.gd:535-544` aplica `Rx(-90°)` só à pelve) — os "20° de
  yaw" pedidos em prone (`gameplay.gd:515`) são um rolamento no mundo,
  não um yaw. O mesmo vale para o CUSTOM com draft capturado em prone.
  A medida válida de máximo é a CUSTOM-ERETO.

### Conclusão para N7

**O rosto não pode ficar visível numa vista traseira por yaw cervical.**
Limite por junta e por referência: 40°; máximo medido cabeça-vs-peito:
~51°; orçamento total da cadeia: ~128°; necessário: ~180°. O jogo
só comanda 20° (só em prone). O fallback previsto no roadmap (face-cam
ou corte, N2) é necessário; não há gesto de "cabeça virada" alcançável
no rig atual.

Correção metodológica registrada: a linha `YAW-STATIC
solver.angles(head, (0,90,0))=(0,0,0)` no log da sonda 1 não é um
teste de clamp — `angles()` lê o pedido suavizado corrente (que era 0),
não um argumento de entrada. A evidência válida do clamp é
`pose_reference.clamp_angles(head, (0,90,0)) = (0,40,0)`.

## (b) Ganho do arraste da peça (drag gain)

### Código

- `gameplay/adult_interaction.gd:1175-1204` (`drag_penis`): `forward_px
  = delta.dot(depth_axis)`; `gain = _max_insert() / view_h`
  (`:1184`); `manual_insert_target += forward_px * gain`, clampado a
  `_max_insert()` (`:1188`); `manual_override = true` (`:1189`).
- `view_h = max(viewport_y * 0.22, 90)` (`:1183`).
- `_max_insert() = _pose_standoff() + INSERT_PAST` (`:865-866`),
  `INSERT_PAST = 0.068` (`:90`); `_pose_standoff()` (`:859-863`)
  devolve `push` (ou `gap` se `hip`): rear `push = 0.090`, oral `gap =
  0.055` (`sex_positions.gd:12-29`).
- `manual_insert` persegue o alvo com `lerp(dt * GRAB_EASE)`,
  `GRAB_EASE = 14` (`:1407`, `:54`) — é isto que limita o movimento
  do tip por tick.

### Medido (headless; viewport 400×400 → `view_h = 90`, piso)

Método: mesmo harness de `tests/piece_initial_entry_test.gd`
(`drag_attached`: toque no ponto médio tip–base, arraste ao longo de
`_depth_axis()`). Arraste de medição curto (80 px, 28 passos) para não
bater no clamp de `_max_insert()`; arraste rápido de 220 px num único
passo para o deslocamento máximo do tip por tick (§8.5 item 1).

| Posição | `standoff` | `_max_insert` | ganho analítico (`max_insert/90`) | Δ`manual_insert_target` medido / 80 px | \|Δtip\| medido / 80 px | profundidade (`_zone`) |
|---|---|---|---|---|---|---|
| rear (vaginal) | 0,0900 | 0,1580 | **0,001756 m/px** | 0,1404 → **0,001755 m/px** | 0,1700 → 0,002125 m/px | −0,012 → +0,007 |
| oral | 0,0550 | 0,1230 | **0,001367 m/px** | 0,0737 → **0,000921 m/px** | 0,0839 → 0,001048 m/px | −0,049 → +0,013 |

Arraste rápido (220 px num passo, 30 ticks amostrados):

| Posição | Δalvo num passo | passo máximo do tip | ticks > 42 mm | ticks > 37 mm |
|---|---|---|---|---|
| rear | 0,1580 (curso inteiro) | **0,0201 m** | 0 | 0 |
| oral | 0,1230 (curso inteiro) | **0,0171 m** | 0 | 0 |

Leitura:

- **Ganho real do arraste (alvo): rear 1,76 mm/px, oral 1,37 mm/px
  (analítico, `view_h = 90`).** Em rear o medido reproduz o analítico
  (0,001755 vs 0,001756). Em oral o realizado é 67% do analítico
  (0,000921): o eixo de profundidade na tela gira durante o arraste
  (peça perto da câmera, zoom 0,62), então a projeção do gesto sobre
  o eixo corrente encolhe — o ganho efetivo depende da geometria do
  quadro, não só da fórmula.
- **O tip move-se mais que o avanço inserido** (|Δtip| 0,170 m vs
  Δmanual 0,128 m em rear): o tip acompanha também o reposicionamento
  da estação/câmera e o movimento do corpo durante o arraste. O
  número "px→m do tip" (2,13 mm/px em rear) não é o ganho de entrada;
  o ganho de entrada é o do `manual_insert_target`.
- **Sem tunelamento por este critério:** mesmo com o alvo saltando o
  curso inteiro num passo, o tip move no máximo 20,1 mm/tick (rear)
  e 17,1 mm/tick (oral) — abaixo do raio do sensor (42 mm) e do raio
  da glande (37 mm). O limitador é o `lerp` de `GRAB_EASE = 14` em
  `adult.step`, não o ganho.
- **Caveat de viewport:** o ganho é `1/view_h`; no headless a viewport
  é 400×400 e `view_h` bate no piso de 90. Num aparelho com viewport
  mais alta o ganho em mm/px é proporcionalmente menor. Os valores
  acima valem para `view_h = 90`.

## (c) Prone da BUBUROSTO — reprodução + série do joelho (H-P0-1)

### Reprodução dos números-base do diagnóstico (§1)

Sonda 2, 780 quadros por pose direta, 600 antes de cada transição
(mesmo padrão da sonda original). Comparação com `DIAGNOSIS_2_2.md §1`:

| Medida | Diagnóstico | Esta corrida | Diferença |
|---|---|---|---|
| chair direta: tronco / pelve_y | 0,995 / 0,684 | 0,971 / 0,649 | −0,024 / −0,035 |
| surface direta: tronco / pelve_y | 0,044 / 0,105 | 0,126 / 0,101 | +0,082 / −0,004 |
| prone direta: tronco / pelve_y / pelve_up / peito_up | −0,004 / 0,177 / 0,227 / 0,226 | 0,139 / 0,193 / 0,352 / 0,018 | +0,143 / +0,016 / +0,125 / −0,208 |
| chest_close direta: tronco / pelve_y | 0,977 / 0,897 | 0,977 / 0,872 | 0 / −0,025 |
| low_front direta: tronco / pelve_y | 0,970 / 0,616 | 0,863 / 0,615 | −0,107 / −0,001 |
| stand_lean direta: tronco / pelve_y | 0,977 / 0,853 | 0,986 / 0,853 | +0,009 / 0 |
| chest_close→prone: tronco / pelve_y / peito_up | −0,159 / 0,459 / −0,327 | −0,165 / 0,466 / −0,269 | −0,006 / +0,007 / +0,058 |
| low_front→prone: tronco / pelve_y / peito_up | −0,102 / 0,446 / −0,353 | −0,207 / 0,468 / −0,288 | −0,105 / +0,022 / +0,065 |
| prone→stand_lean: tronco / pelve_y | 0,942 / 0,826 | 0,965 / 0,844 | +0,023 / +0,018 |
| rear deriva 600 q: amp x / amp z | 0,050 / 0,051 | 0,023 / 0,043 | −0,028 / −0,008 |

Leitura: **a assinatura reproduz** (pelve das transições para prone em
0,466–0,468 m, peito virado para baixo, deriva de rear de ~4–5 cm em
z), mas **os valores exatos variam entre corridas**: tronco direto até
±0,14, pelve direta até ±3,5 cm, deriva x de rear 2,3 vs 5,0 cm. O
diagnóstico já registrava "uma única corrida: variação entre execuções
não foi medida" — esta é a segunda amostra, e a variação é desta ordem.
Apoios também variam entre corridas (ex.: chair direta com só
`palm_r:assento` aqui vs `palmas+coxas:assento` no diagnóstico).
Números de uma corrida só não devem ser tratados como exatos.

Detalhe: na prone direta a pelve faz 0,101 → máx. 0,373 no meio da
entrada → 0,193 assentada (o alívio senoidal de `fit_floor_reference`,
`gameplay.gd:564-565`, amplitude prone `0,42·leg`).

### Série do joelho (H-P0-1) — 780 quadros por janela, 1 amostra/quadro

Método: `flex_error` recomputado pela sonda com a mesma matemática de
`active_body.drive()` (`rig/active/active_body.gd:292-308`): erro de
rotação alvo-vs-corpo projetado no `axis_in_parent` da junta; torque
aplicado lido de `core.applied_torque[role]` (escrito a cada `drive`);
teto = `max_torque[grupo 7] × authority` (BUBUROSTO: 81 N·m, teto
observado subindo 74,25 → 81,00 nos primeiros quadros por rampa de
`gain`); ângulo do joelho = rotação relativa coxa↔canela em torno do
eixo da dobradiça. Série completa nas 2.340 linhas `KNEE` do log.

| Janela | pelve_y (início → fim; mín; máx) | \|flex_error\| máx (l/r) | quadros com \|flex\| > 0,20 (l/r) | torque/teto máx (l/r) | joelho assentado (l/r) | flex assentado |
|---|---|---|---|---|---|---|
| prone direta | 0,101 → 0,193; 0,101; 0,373 | 0,317 / 0,308 rad | 113 / 89 de 780 | 0,05 / 0,04 | −1,8° / −1,8° | +0,17 rad |
| chest_close→prone | 0,856 → 0,466; 0,440; 0,889 | 1,860 / 1,846 rad | **780 / 780** | 0,31 / 0,30 | 112,2° / 112,5° | −1,82 rad |
| low_front→prone | 0,605 → 0,468; 0,433; 0,616 | 1,863 / 1,880 rad | **780 / 780** | 0,33 / 0,31 | 109,9° / 115,4° | −1,78 / −1,88 rad |

Amostras (chest_close→prone): f=0 pelve 0,856, flex −0,66/−0,62,
joelho 66,5°/39,2°, torque 11,9/10,6 N·m, hold 0,57/0,52; f=120 pelve
0,840, flex −0,56/−0,64, joelho 71,5°/59,4°; f=300 pelve 0,514, flex
−1,82/−1,82, joelho 112,2°/112,2°, torque 22,9/22,9 N·m, hold 1,00;
f=779 pelve 0,466, flex −1,82/−1,83, joelho 112,2°/112,5°, torque
22,9/23,5 N·m. `floor_pose=true` em todas as amostras.
`flex_error` negativo em 780/780 quadros nas duas transições.

Leitura para H-P0-1 ("o joelho de chão 0,22 sem gate segura a pelve"):

- **O gate está aberto 100% do tempo e o `hold` satura em 1,00** nas
  duas transições — o assistente está permanentemente engajado, como
  prevê a hipótese.
- **Mas o torque não satura.** O torque aplicado nas canelas chega a
  no máximo ~31–33% do teto de 81 N·m (~23 N·m assentado; a parcela
  do assistente é no máximo `0,22 × 81 ≈ 17,8 N·m`). O joelho não
  está limitado por torque.
- **O joelho trava geometricamente perto do limite de flexão.**
  Assentado, os joelhos ficam em ~110–115° — encostados no limite
  articular de 116° (`knee_limit.y`, `character_profile.gd:69`) — com
  os pés plantados no chão e `flex_error` estacionado em −1,82 rad
  (~104° de erro: a referência quer a perna quase reta, `knee ≈ 8°`
  em `gameplay.gd:512`). Os ~23 N·m aplicados não estendem o joelho
  contra a alavanca do peso corporal com os pés plantados.
- **Refinamento da hipótese, não confirmação simples:** os dados
  mostram assistente engajado + joelho travado dobrado + pelve
  estacionada em 0,44–0,47 m, mas não mostram saturação de torque. O
  bloqueio que se observa é geométrico (joelho no limite de flexão +
  pés plantados), não de orçamento de torque. Isolar o papel causal
  do assistente exigiria A/B com ele desligado — isso seria mudança
  de código, fora do escopo desta sonda; fica como pergunta para a
  instrumentação seguinte, não como conclusão.

## (d) Attach da câmera ao pivot da peça

### Código

`gameplay/adult_interaction.gd:906-917` (`attach_to`):

```gdscript
func attach_to(camera_:Camera3D,keep_global:=false)->void:
	camera=camera_
	if pivot.get_parent()!=camera:pivot.reparent(camera,keep_global)
```

Chamadores: `set_enabled(false)` (`:700`, `attach_to(camera)`) e
`reattach()` (`:1017`, `attach_to(game.camera,true)`).

### Evidência runtime (sonda 1, após os testes de arraste em rear/oral)

| Momento | `pivot.get_parent()` | `adult.state` |
|---|---|---|
| antes (repouso após arrastes) | `Camera3D` | 0 (`ATTACHED`) |
| após `detach()` (+5 q) | `Gameplay` (`Node3D`) | 1 (`DETACHED`) |
| após `attach_to(game.camera)` (+5 q) | `Camera3D` | 0 (`ATTACHED`) |

Confirmações: `pivot.get_parent() == game.camera` → `true`;
`adult.camera == game.camera` → `true`. **O `attach_to` reparenta o
pivot da peça à câmera, como diz o código.**

## Divergências entre código e documentação encontradas

1. **Variação entre corridas (novo dado).** O diagnóstico §0.3 dizia
   que a variação entre execuções não foi medida. Medida agora, em
   segunda corrida: poses diretas variam até ±0,14 de tronco e ±3,5 cm
   de pelve; deriva x de rear 2,3 vs 5,0 cm; yaw físico em rear com o
   adulto ligado 14° vs 37°. Os números-base do diagnóstico reproduzem
   em assinatura, não em valor exato.
2. **Yaw em rear não é da pose — é dos grips (não estava no
   diagnóstico).** A referência de rear comanda yaw 0 de cabeça, mas
   o corpo físico torce 14–37° com o adulto ligado (0° de referência
   vs 6,6° físico com o adulto desligado). Fonte: `_position_look` /
   grips de contato (`adult_interaction.gd:1962-1982` e `:1532-1565`).
3. **O "yaw 20°" de prone não é yaw no mundo.** `gameplay.gd:515`
   pede `head.y = 20` em prone, mas com o tronco horizontal o
   componente Y do Euler age em torno de um eixo horizontal; a
   documentação/roadmap fala em "limite de yaw" sem esta ressalva.
4. **Ganho realizado de oral ≠ ganho analítico.** O diagnóstico e o
   roadmap citam o ganho como `_max_insert()/view_h`; medido, oral
   realiza 67% do analítico (0,000921 vs 0,001367 m/px) por rotação do
   eixo de profundidade na tela durante o arraste. Em rear o realizado
   é 100% do analítico.
5. **Metodologia da sonda (correção própria, não do código).** A linha
   `solver.angles(head, (0,90,0)) = (0,0,0)` no log da sonda 1 não
   testa o clamp — `angles()` lê o pedido suavizado corrente. A
   evidência válida do clamp é `pose_reference.clamp_angles`.
6. **Arquivos gerados no checkout durante as corridas.** Nenhum arquivo
   rastreado foi modificado (`git status` só mostra `??`). O Godot
   gerou 4 `.uid` novos sem rastreio (`posture_capture`,
   `stability_capture`, `stability_hotfix_test`,
   `stability_observation_test`), mesma classe dos 5 já presentes
   antes deste trabalho (`.godot/` e `observation*.uid`). Não foram
   removidos nem versionados.

## Limitações registradas

- **Uma corrida por sonda** (exceto yaw em rear, medido em duas
  corridas com resultados diferentes — ver §(a)). A variação
  reportada em §(c) é uma segunda amostra, não uma distribuição.
- **Só headless, viewport 400×400.** O ganho de arraste depende de
  `view_h`; no S25 os mm/px serão menores. Nada aqui valida Android.
- **Série do joelho é por quadro de sonda (60 Hz), não por subpasso
  de física (120 Hz):** `applied_torque`/`targets` são lidos após
  cada `physics_frame`; há no máximo 1 quadro de defasagem em relação
  ao `drive()` corrente. Os valores assentados (estáveis por centenas
  de quadros) não dependem disso.
- **Causalidade de H-P0-1 não isolada:** a sonda mede engajamento e
  torque, mas não desliga o assistente (mudança de código). Ver §(c).
- **Yaw em prone não mensurável pela métrica de plano horizontal:**
  registrado em §(a); a medida válida de máximo é a CUSTOM-ERETO.
