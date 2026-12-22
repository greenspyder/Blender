> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE 1.4.10 — Fase 0: validação de baseline

Medição somente. Nenhum arquivo de jogo foi editado. A Fase 1 não foi iniciada.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Commit medido | `9c4a1db38431dcacda95ae3735c4216cb893b0f5` (`9c4a1db`, "Add NEXT_STEPS_3 master implementation strategy") |
| Árvore antes da medição | limpa; `9c4a1db` é o HEAD e está presente |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Renderer do projeto | `gl_compatibility` (`project.godot`) |
| Cena | `res://gameplay/main.tscn` |
| Aparelho | Samsung Galaxy S25 **não executou** |

## 1. Ambiente

Host Linux x86_64, sem GPU. Os testes headless não desenharam. As capturas usaram Xvfb, driver de display `x11`, `--rendering-driver opengl3` e `--rendering-method gl_compatibility`.

Log de captura:

```text
OpenGL API 4.5 (Core Profile) Mesa 22.3.6 - Compatibility - Using Device: Mesa/X.org - llvmpipe (LLVM 15.0.6, 256 bits)
RENDER_METHOD gl_compatibility
ADAPTER llvmpipe (LLVM 15.0.6, 256 bits)
DISPLAY X11
```

- Áudio: sem dispositivo. Pulse ausente, ALSA sem placa. A engine caiu no driver dummy. Não é falha de jogo.
- Import do editor: `ERROR: Malformed message!` no adaptador de debug. Já documentado como inofensivo em [AGENTS.md](AGENTS.md).
- Import da BUBUROSTO: `queda_labio_mm -15.8 verts_boca 435 osso 67`. Bate com o critério de [VALIDATION.md](VALIDATION.md).
- A imagem base não tinha `libXcursor` nem `libXinerama`. Foram extraídos só para o processo de captura e **não** entraram no commit.
- Um processo Godot por vez. Nenhum teste de `SceneTree` recebeu `--quit-after`.

Comando dos testes, a partir de `DynamicInteraction/game`:

```text
godot --headless --path <game> -s res://tests/<suite>.gd
```

Os 11 testes compartilharam o mesmo diretório de usuário da engine. `piece_initial_entry_test.gd` limpa preferências no início. Os outros selecionam a posição que vão medir. A captura canônica usou um diretório de usuário novo.

## 2. Condições iniciais

- Código de jogo intocado em `9c4a1db`.
- Sem pasta `.godot` versionada. O import local gerou `.godot/` e alguns `*.uid`. Ficaram de fora do commit.
- `Dih.blend11.blend` não está na árvore.
- Arranque limpo da cena: personagem inicial **Rosé** (`res://assets/rig121.glb`), base 0, motor 1, estação desligada, peça em `State.ATTACHED` (índice 0).
- Depois de `select_character("buburosto")`: modelo `res://assets/buburosto.glb`. Roupa visível no arranque: `Forro` e `Sutia`. `Blusa` e `Calca` existem e nascem `visible=false`. Não é efeito de preferência suja: repetiu no diretório de usuário vazio.

## 3. Inventário dos 11 testes

Os onze são os nomeados em [NEXT_STEPS.md](NEXT_STEPS.md) e [NEXT_STEPS_3.md](NEXT_STEPS_3.md). `posture_capture.gd` e `gameplay_visual_check.gd` são ferramentas de captura, não suítes, e não entram nesta tabela.

| # | Script | Objetivo |
|---|---|---|
| 1 | `piece_initial_entry_test.gd` | Peça nasce fora do volume, entra por arraste e por autonomia, e não conta olho/nariz |
| 2 | `adult_present_test.gd` | `present("oral")` e `present("chest")`, encaixe, arraste e mira |
| 3 | `adult_gameplay_test.gd` | Peça dentro do quadro 400×400 e morph de seio |
| 4 | `adult_position_test.gd` | Estações, câmera traseira, contato e integridade |
| 5 | `adult_underdesk_test.gd` | Estação sob a mesa |
| 6 | `adult_oral_climax_test.gd` | Boca, peito e respiração no caminho até o clímax oral |
| 7 | `presentation_position_test.gd` | Vão inicial das seis apresentações |
| 8 | `stability_hotfix_test.gd` | Altura, boca em repouso e assentamento |
| 9 | `stability_observation_test.gd` | Vinte ciclos de olhar solto não arrastam o corpo |
| 10 | `vitality_test.gd` | Vitality da BUBUROSTO fora de estação |
| 11 | `postural_fidelity_test.gd` | Seis apresentações apoiam na entrada direta e repetem a pose em toda transição |

## 4. Resultado individual

| # | Teste | Exit | Tempo | Resultado | Falhas de asserção |
|---|---|---:|---:|---|---:|
| 1 | `piece_initial_entry_test` | 1 | 16 s | **FAIL** | 18 |
| 2 | `adult_present_test` | 1 | 5 s | **FAIL** | 8 |
| 3 | `adult_gameplay_test` | 0 | 5 s | **PASS** | 0 |
| 4 | `adult_position_test` | 1 | 10 s | **FAIL** | 4 |
| 5 | `adult_underdesk_test` | 0 | 9 s | **PASS** | 0 |
| 6 | `adult_oral_climax_test` | 1 | 7 s | **FAIL** | 3 |
| 7 | `presentation_position_test` | 0 | 11 s | **PASS** | 0 |
| 8 | `stability_hotfix_test` | 0 | 30 s | **PASS** | 0 |
| 9 | `stability_observation_test` | 0 | 13 s | **PASS** | 0 |
| 10 | `vitality_test` | 0 | 1 s | **PASS** | 0 |
| 11 | `postural_fidelity_test` | 1 | 180 s | **FAIL** | 9 |

Totais: **6 PASS, 5 FAIL, 0 BLOCKED**.

PASS aqui significa `failures` vazio e `quit(0)` depois das checagens do próprio script. Não significa experiência aprovada. `vitality_test` passou as asserções e ainda emitiu o erro já conhecido.

### 4.1 `piece_initial_entry_test` — FAIL, falha de sistema

O teste exige profundidade inicial abaixo da entrada e `_real_contact == false`. Medido:

| Posição | depth | real | Leitura |
|---|---:|---|---|
| oral | -0.055 | false | nasce fora |
| low_front | -0.085 | false | nasce fora |
| prone | -0.079 | false | nasce fora |
| rear | 0.063 | true | nasce dentro |
| chair | 0.074 | true | nasce dentro |
| stand_lean | 0.083 | true | nasce dentro |

Falhas: `rear`/`chair`/`stand_lean` não começam fora; arraste manual não insere em `rear`, `chair` e `low_front` (`low_front` ficou `real=false`, satisfação 0); puxar `rear` não sai (`real` volta a true); agarrar a peça solta na cadeira dá salto maior que 4 cm e não entra na cavidade; a ação cíclica da cadeira não insere (`depth=-0.059`, `real=false`); a autonomia oral inseriu (`real=true`). O bloqueio de olhos, nesse roteiro, segurou o contato (`real=false`, satisfação 0) e não entrou na lista de falhas.

Aviso: `Referência abaixo do apoio medido: 0.490 m`.

Isto não é asserção antiga pedindo o estado de antes. O script atual, commitado em `f95452e`/`3d21b9a`, exige nascer fora. O sistema não cumpre isso em `rear`, `chair` e `stand_lean`.

### 4.2 `adult_present_test` — FAIL, falha de sistema

Oito falhas: encaixe oral com a peça solta, profundidade mostrada, boca abrindo no encaixe, peça entregue entre os seios, contato de seios, arraste no espaço, agarrar a haste presa, mira suavizada.

Log: `present("oral")` com `prof -0.056`, alvo longe do tip. `present("chest")` com lateral `0.194` e satisfação `70.56` sem o encaixe pedido. Avisos `Velocidade excepcional` em `head` e `fore_r`.

### 4.3 `adult_gameplay_test` — PASS numérico, visual ainda HUD

`tip (200.0, 221.1)`, `base (200.0, 369.8)` dentro de `400×400`. Morph `Breast fix` = 0. A falha antiga de `base_px.y` fora do quadro **não se repetiu**. A captura da visão livre ainda mostra a peça colada na base da tela. O teste verde não descreve essa imagem.

### 4.4 `adult_position_test` — FAIL, mistura de asserção e pose

Falhas desta execução: "o peito respira no oral", "o tip fica abaixo dos olhos", "a base fica baixa no quadro, presa no quadril", "o volume do quadril sobe".

A asserção antiga "a câmera fica atrás das nádegas" **não falhou**. Olho medido `(-0.002, 1.001, 0.296)`, vagina `(-0.079, 0.923, -0.478)`. O teste continua lendo `g.sk.global_basis.z` na linha 145. A captura de `rear` não mostra uma câmera atrás das nádegas nem uma pose inclinada estável. A asserção passou; o quadro não. O referencial da câmera traseira continua em aberto. Não é autorização para afrouxar o teste.

### 4.5 `adult_underdesk_test` — PASS com aviso de velocidade

Zero falhas. Nove avisos `Velocidade excepcional` (`chest`, `head`, `upper_l`, `fore_l`, `upper_r`, `fore_r`, `lumbar`, `palm_l`, `palm_r`). O aviso de `segment.gd` continua, como em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md).

### 4.6 `adult_oral_climax_test` — FAIL

Três falhas: "a boca abre com a profundidade", "o peito expande", "a respiração oscila". Sete avisos de velocidade excepcional. Esta suíte não estava na lista das falhas já contadas (4/5/1/1). É falha nova em relação a esse registro, não uma recontagem dele.

### 4.7 `presentation_position_test` — PASS

| id | base | zona | vão |
|---|---:|---|---:|
| chair | 1 | vaginal | 0.059 |
| prone | 8 | vaginal | 0.085 |
| chest_close | 3 | chest | 0.075 |
| low_front | 2 | oral | 0.085 |
| stand_lean | 0 | vaginal | 0.059 |
| surface | 7 | chest | 0.075 |

O vão numérico não impede o colapso visto nas capturas. O teste não mede a pose desenhada.

### 4.8 `stability_hotfix_test` — PASS

BUBUROSTO, altura em pé `1.776`. Boca `0.0` nas seis apresentações. "assentou 181". Seguimento peito: pelve `0.042`, cabeça `0.04`. Zero falhas.

### 4.9 `stability_observation_test` — PASS

Vinte ciclos livres e vinte na cadeira, sem falha impressa. Não isola `observation.rest()` nem compara `sk` com `core.skin`.

### 4.10 `vitality_test` — PASS de asserção, erro preexistente

`Vitalidade · 0`. Dois `ERROR: Condition "!is_inside_tree()"`, backtrace `buburosto_vitality.gd` `_body` linhas 90 e 91, chamados a partir de `vitality_test.gd:14`. É o aviso já aberto. Não foi mascarado.

### 4.11 `postural_fidelity_test` — FAIL, pose

Visita direta:

| id | y | tronco | pés | mãos | assento | base | `pose_ok` |
|---|---:|---:|---:|---:|---|---:|---|
| chair | 0.844 | 0.85 | 1 | 0 | sim | 1 | não (y acima de 0.82) |
| surface | 0.153 | -0.07 | 2 | 0 | não | 7 | sim |
| prone | 0.105 | 0.26 | 1 | 2 | não | 8 | sim |
| chest_close | 0.933 | 0.94 | 2 | 0 | não | 3 | sim |
| low_front | 0.636 | 0.96 | 2 | 0 | não | 2 | sim |
| stand_lean | 0.811 | 0.98 | 2 | 0 | não | 0 | sim |

Nove falhas: cadeira na visita direta, e altura que não repete em `stand_lean` depois de `chair` (dy 0.135), `low_front` depois de `surface` (0.158), `chair` depois de `prone` (0.136), `low_front` depois de `prone` (0.155), `chair` depois de `chest_close` (0.158), `chair` depois de `low_front` (0.171), `chair` depois de `stand_lean` (0.141), `low_front` depois de `stand_lean` (0.145).

`surface` e `prone` passaram a faixa numérica. As capturas não mostram deitada sobre uma superfície nem de bruços com quadril no ar. Faixa verde não é pose certa.

## 5. Capturas

Renderer confirmado no processo: `gl_compatibility`, llvmpipe, 960×720. Cada estação esperou 240 ticks de física antes do quadro. Não substitui o S25.

Conjunto canônico, diretório de usuário vazio:

`validation_1_4_10_phase_0/captures/reference_clean_userdata/`

| Arquivo | O que é |
|---|---|
| `buburosto_free_ui.png` | Visão livre com HUD. BUBUROSTO em pé, roupa íntima, peça na base da tela |
| `buburosto_free_station.png` | A mesma visão com HUD mínimo |
| `buburosto_oral_station.png` | `oral`, base 6, zona oral, motor 1 |
| `buburosto_rear_station.png` | `rear`, base 3, zona vaginal, motor 1. Corpo dobrado no chão, não uma inclinação estável |
| `buburosto_low_front_station.png` | `low_front`, base 2 |
| `buburosto_chair_station.png` | `chair`, base 1. Não senta no banco |
| `buburosto_prone_station.png` | `prone`, base 8. Quase em pé, não de bruços |
| `buburosto_stand_lean_station.png` | `stand_lean`, base 0, **motor 4 (Recovery)** |
| `buburosto_chest_close_station.png` | `chest_close`, base 3, zona chest |
| `buburosto_surface_station.png` | `surface`, base 7, zona chest. Não está deitada numa mesa |
| `buburosto_present_oral.png` | `present("oral")`, estado 2, `present=oral`, base ainda 7 (herdada de `surface`) |
| `buburosto_present_chest.png` | `present("chest")`, estado 2. Peça fora do vale dos seios, para cima |
| `rose_free_station.png` | Rosé `rig121.glb`, livre, em pé |
| `rose_oral_station.png` | Rosé em `oral` |
| `rose_rear_station.png` | Rosé em `rear`, também colapsada |

Segundo conjunto, **não canônico**: `validation_1_4_10_phase_0/captures/reference/`. O diretório de usuário ainda tinha a última posição dos testes (`low_front`). Foi preservado e não substitui o conjunto limpo. `rose_rear_station.png` coincidiu em tamanho com o do conjunto limpo.

`posture_capture.gd`, `stability_capture.gd`, `gameplay_visual_check.gd` e `oral_frame_diag.gd` não foram executados como processos separados. `posture_capture.gd` não cobre `oral`, `rear`, visão livre nem `present`, esconde `Blusa`/`Calca` e não grava se o display for headless. A sonda que gravou os PNG ficou fora do repositório, só chamou a cena (`select_position`, `present`, `select_character`, `get_texture`) e não foi commitada.

## 6. Erros e warnings relevantes

- Import: `Malformed message!` no debug adapter.
- Captura: sem áudio, driver dummy. VSync não suportado pelo llvmpipe.
- `Velocidade excepcional` em `piece_initial_entry` (indireto, via referência de apoio), `adult_present` (2), `adult_underdesk` (9), `adult_oral_climax` (7), `postural_fidelity` (5: pés e braço direito).
- `vitality_test`: dois `!is_inside_tree` em `buburosto_vitality.gd`.
- Nenhum `SCRIPT ERROR`. Nenhum teste ficou preso. Nenhum exit 124.

## 7. Problemas reproduzidos

1. **Peça nasce dentro** em `rear`, `chair` e `stand_lean` (`_real_contact` true).
2. **Arraste e autonomia não entram** onde o teste pede, salvo a autonomia oral.
3. **`present("oral")` e `present("chest")` não encaixam.** A captura de peito mostra a peça acima da cabeça, não entre os seios. `cycle_present()` no código ainda alterna só `oral` e `chest`.
4. **`rear` não é uma inclinação estável** nem uma câmera claramente atrás das nádegas, na BUBUROSTO e na Rosé. A asserção de `g.sk` passou mesmo assim.
5. **`chair` não senta.** y 0.844 na suíte postural; a imagem não mostra o corpo no banco.
6. **`prone` e `surface` não são as poses do nome.** A faixa de `postural_fidelity_test` deixa as duas passarem na visita direta.
7. **`stand_lean` entra em Recovery** (`core.state == 4`) em menos de 240 ticks, nos dois diretórios de usuário.
8. **Peça na visão livre continua na lente**, embaixo do centro. `adult_gameplay_test` não vê isso como falha.
9. **Roupa externa nasce escondida** (`Blusa` e `Calca` false). Íntima visível.
10. **Avisos de velocidade excepcional** e o erro `!is_inside_tree` continuam.

## 8. Pendências não verificadas

- Galaxy S25. Nenhuma captura daqui é aceite de aparelho.
- Lista completa de blend shapes em `buburosto_face_morphs.bin` além dos nomes já citados no código (`Mouth_Open01`, `Mouth_A01`, `Mouth_Smile01`, `Mouth_Pero01` e os grupos em `FACE_GROUPS`).
- `hip_contact.begin()` em runtime. O código segue com `Vector3(0.084*sign, 0.925, -0.133)`. `hip_contact_gameplay_test.gd` não faz parte dos 11.
- Deslocamento real entre `observation.rest()` em `game.sk` e `core.skin`. As linhas 93 e 100–101 ainda leem `game.sk`. Nenhum teste desta bateria isolou esse delta.
- `BUBUROSTO_ANCHORS` contra a malha em repouso. As constantes continuam as do checkpoint. Não houve medição de vértices.
- Torque de junta em `stand_lean` contra `chest_close`. `joint_axes_degrees` não está em `buburosto_muscles.tres` (vale `{}` do perfil). `max_torque` no arquivo: `PackedFloat32Array(113, 79, 18, 34, 22, 9, 105, 81, 57)`. Não foi instrumentado em runtime.
- `Dih.blend11.blend` ausente da árvore. Não dava para conferir a fonte do GLB.
- Toque real, háptica e custo no telefone.

## 9. Comparação com o estado documentado

O registro anterior, em [NEXT_STEPS.md](NEXT_STEPS.md) e [CHECKPOINT.md](CHECKPOINT.md), dizia que os 11 testes **não tinham sido reexecutados** depois das alterações, com um baseline mais velho de 4 falhas em `piece_initial_entry_test`, 5 em `adult_present_test`, 1 em `adult_gameplay_test` e 1 em `adult_position_test` (câmera traseira). Esse baseline não é a mesma execução: os scripts de entrada mudaram em `f95452e` e `3d21b9a`.

| Item documentado | Nesta medição |
|---|---|
| 4 falhas de entrada (`rear` recua, `low_front` com `real=false`) | 18 falhas. `low_front` agora nasce fora. `rear`/`chair`/`stand_lean` nascem dentro |
| 5 falhas de `present` oral fora da câmera | 8 falhas. Oral e peito falham o encaixe |
| 1 falha de `base_px.y` fora de 400×400 | não reproduzida. 0 falhas. A imagem continua com a peça na lente |
| 1 falha da câmera traseira, de propósito | asserção não falhou. O quadro de `rear` continua errado. O teste ainda usa `g.sk` |
| `vitality_test` com `!is_inside_tree` | reproduzido, com 0 falhas de asserção |
| Cadeira, de bruços, superfície e em pé inclinada sem prova | reproduzidos no PC, sem aparelho. `stand_lean` dispara Recovery |
| Contato residual da calça (pico 52,62 mm) | não reexecutado. Fora dos 11 |
| Android | continua sem medição |

## 10. Itens pedidos na Fase 0

| Item | Classe |
|---|---|
| Import `queda_labio_mm -15.8` / `verts_boca 435` | confirmado funcional |
| Projeto abre em `gl_compatibility` e a cena principal sobe | confirmado funcional |
| Rosé `rig121.glb` ainda carrega | confirmado funcional. `rear` da Rosé também colapsa |
| `adult_underdesk`, `presentation_position`, `stability_hotfix`, `stability_observation` | confirmado funcional nas asserções atuais |
| `adult_gameplay` quadro 400×400 | asserção ok; experiência de "peça fora do HUD" não confirmada |
| `observation.rest()` em `game.sk` | código igual ao documento; delta não medido |
| `hip_contact.begin()` calibrado na Rosé | código igual; runtime não medido |
| `BUBUROSTO_ANCHORS` | constantes presentes; não medidas na malha |
| `joint_axes_degrees` vazio e torques do arquivo | código confirmado; sem curva de torque |
| `observe_recovery()` em pose intencional | reproduzido: `stand_lean` vai a estado 4 |
| `support_capacity` | não instrumentado. O colapso é visível, a causa no `drive()` não foi separada |
| `place_pose_support("chair")` ainda usa `sk.global_basis.z` | código igual (linha 205). A cadeira não apoia na imagem |
| `rear`, `prone`, `surface` | problema reproduzido na imagem. Parte das faixas numéricas passa |
| `State.ATTACHED` | índice 0 no arranque das estações. `present` vai ao índice 2. Reanexar não foi o que quebrou estas capturas |
| Estações oral / vaginal / chest | zona ativa confere com o mapa (`oral`/`low_front` oral, `rear`/`chair`/`prone`/`stand_lean` vaginal, `chest_close`/`surface` chest). O contato real não |
| Câmera de `rear` | asserção antiga não reproduzida; problema visual reproduzido; decisão de referencial aberta |
| Morphs e materiais da peça | `dih.glb` importou. Não houve inspeção de shader nem inventário de morphs auxiliares |
| Android | não verificado |

## 11. Diagnóstico da fundação

A fundação compila, importa e roda. Não está estável o bastante para tratar a 1.4.10 desta branch como baseline verde.

O que segura: a cena sobe, a troca Rosé/BUBUROSTO funciona, o log facial da BUBUROSTO fecha, seis suítes passam as próprias asserções, e o vão inicial das apresentações está na faixa do teste.

O que não segura: a peça não nasce fora nas estações vaginais, `present` não entrega oral nem peito, `rear`/`chair`/`prone`/`surface`/`stand_lean` não são as poses que o nome diz, e `stand_lean` cai em Recovery. Várias asserções verdes (`adult_gameplay`, faixas de `prone`/`surface`, câmera traseira via `g.sk`) não descrevem o quadro.

Nada disso foi corrigido nesta fase.

## 12. Recomendação antes da Fase 1

A Fase 0, como medição, está registrada. A Fase 1 **não deve começar sem autorização**.

Quando for autorizada, o escopo dela continua o do documento mestre, e só esse:

- `observation.rest()` ainda em `game.sk`.
- `hip_contact.begin()` ainda na caixa da Rosé. Medir na malha antes de mover o número.
- Decidir o referencial da câmera de `rear` sem afrouxar `adult_position_test`.
- Não usar esta fase para "consertar" Recovery, `support_capacity`, a cadeira ou o contato de `chest`/`vaginal`. Isso é Fase 2 e Fase 4. Esconder o colapso dentro de um ajuste de âncora repetiria o erro que [VALIDATION.md](VALIDATION.md) proíbe.

Critério objetivo para dar a Fase 0 por concluída:

- Os 11 testes têm PASS, FAIL ou BLOCKED nesta tabela. Têm.
- As capturas pedidas existem, ou a impossibilidade está escrita. Existem, no conjunto limpo, em `gl_compatibility`.
- O relatório distingue falha de sistema, asserção que não se repetiu e o que não foi medido.
- Nenhum fonte de jogo mudou.
- O commit documental aponta para este arquivo.

Continua de fora: aceite no Galaxy S25.
