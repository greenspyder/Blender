> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE 1.4.10 — Fase 1: referenciais anatômicos e âncoras

Estado: **parcialmente concluída**. A referência espacial ficou definida e medida. Uma suíte que passava na Fase 0 passou a falhar, e uma asserção de encaixe oral que passava também falhou. As duas vêm de `observation.rest()` deixar de puxar o corpo para `sk`. Não foram “corrigidas” devolvendo o esqueleto numérico. A Fase 2 não começou.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Commit-base | `cc4c69049135aa713afc54e34d055b6ee500ca34` |
| Baseline | [VALIDATION_1_4_10_PHASE_0.md](VALIDATION_1_4_10_PHASE_0.md) |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Renderer | `gl_compatibility` |
| Cena | `res://gameplay/main.tscn` |
| Aparelho | Samsung Galaxy S25 **não executou** |

## 1. Commit-base e ambiente

HEAD antes das edições: `cc4c690`, branch `rose/piece-initial-entry-1.4.10`, ancestral confirmado. Árvore de jogo limpa. Fora do commit: `.godot/` e `*.uid` gerados pelo import. Não entram neste commit.

Host Linux x86_64, sem GPU. Testes: `godot --headless --path DynamicInteraction/game -s res://tests/<suite>.gd`, um processo por vez, sem `--quit-after`. `HOME=/tmp/rose-home-phase1`.

Capturas: Xvfb 1280×800, `--display-driver x11`, `--rendering-driver opengl3`, `--rendering-method gl_compatibility`, `llvmpipe`. Não são prova de Android.

Áudio dummy e `Malformed message!` no import continuam ambientais, como na Fase 0.

## 2. Diagnóstico inicial

A Fase 0, em `9c4a1db`, deu 6 PASS, 5 FAIL, 0 BLOCKED. O código ainda fazia isto:

- `observation.rest()` lia `game.sk` nas linhas 93 e 100–101.
- `hip_contact.begin()` usava `Vector3(0.084*sign, 0.925, -0.133)` / raios `(0.103, 0.132, 0.085)`.
- `BUBUROSTO_ANCHORS` não tinha sido medido na malha.
- Vários testes liam `g.sk` para escala e para o lado da câmera.
- A asserção “a câmera fica atrás das nádegas” passava com `g.sk.global_basis.z`. O quadro de `rear` não.

## 3. Arquitetura dos referenciais antes da mudança

Depois de `lab._ready` existem dois esqueletos com os mesmos índices:

- `core.skin` é o esqueleto visível. O modelo fica `top_level`. A pose segue os corpos rígidos. A escala de respiração e de volume é escrita aqui (`_compose_scale` → `phys_sk`).
- `game.sk` é uma cópia numérica sob `$Model`. Não acompanha o ragdoll.

`apply_grip(role, local_point, goal, dt)` trata `local_point` como local do corpo rígido e `goal` como mundo. `anchor()` lê `core.skin` e, fora da oral, multiplica o offset por `core.leg`. A oral usa `_mouth_local()`, medido nos lábios; a constante `BUBUROSTO_ANCHORS.oral` não entra nesse caminho.

`sex_positions.want()`, na posição `rear` (sem chave `pose`) e nas apresentações de costas que não são `prone`, já usava a horizontal de (meio dos glúteos − vagina). `prone` e as de frente usam `_model_basis()`. `adult_position_test` e `presentation_position_test` ainda comparavam a câmera com `g.sk.global_basis.z`.

`hip_contact.begin()` testa o ponto no espaço da malha antes do skin, o mesmo espaço dos vértices do `surface_picker`.

## 4. Inconsistências medidas

Sonda fora do repositório, um processo, Rosé no arranque e depois BUBUROSTO. `core.leg`: Rosé 0,836; BUBUROSTO 0,846.

Peito, ponto `Vector3(0, 0.08, 0) * leg`:

| Personagem | `sk` vs `core.skin` no arranque | 90 quadros depois |
|---|---:|---:|
| Rosé | 98 mm | 184 mm (`sk` parado, pele desce) |
| BUBUROSTO | 21 mm | não repetido |

A diferença cresce porque a pele segue o corpo e `sk` não. Não é um produto de matrizes acumulado dentro de `rest()`.

Elipsoide da Rosé na `Body` (1867 verts): 33 vértices à direita, centroide `(0,075, 0,925, -0,131)`; 35 à esquerda. Vértice mais próximo `(0,077, 0,921, -0,128)`, 9,5 mm, osso `ThighR`. O volume está na malha. Não foi inventado outro.

O mesmo elipsoide em `Corpo` (14106 verts): 168 e 173 vértices. `Butt_L` e `Butt_R` (13 vértices cada, centroides em z ≈ −0,152) caem dentro. O mais próximo está a 20 mm. `Quadril` repete o achado. Não há motivo geométrico para um segundo elipsoide.

Âncoras da BUBUROSTO, no local de `root_x` / `spine_03_x`, comparadas ao que `anchor()` aplica (`constante * leg`):

- Vagina. A constante `(0, 0.315, -0.010)` vira 0,266 m ao longo de +Y do osso. Esse eixo aponta para o chão (`Y ≈ (0, -0,994, -0,109)`). Mundo medido y = 0,704. `Quadril` começa em y = 0,795. A âncora fica ~9 cm abaixo da malha. O osso `vag` (sem vértices; é marcador) está em `(0, 0,911, -0,010)`, local de pelve `(0, 0,094, 0)`.
- Glúteos. A casca posterior de `Quadril` (±X, z < −0,10) fica a ~3,5 cm da âncora aplicada. O lado `l` é −X, o mesmo `side < 0` de `_presentation_hands`. `Butt_L` do arquivo está em +X; trocar o sinal para casar o nome do osso poria a mão esquerda na nádega direita. Não foi trocado.
- Seios. O volume em +Z (a frente: `spine_03_x` e o peito apontam +Z) tem o centroide a ~2,9 cm da âncora. Continua dentro do volume. Não foi movido.
- Oral de pé na BUBUROSTO: posterior horizontal = −Z, `sk.global_basis.z` = +Z, produto −1. Na Rosé os dois coincidem (+Z).

## 5. Alterações

- `observation.rest()` lê `core.skin` e só usa `game.sk` se `skin` não existe. Offset, fase e ganho do grip não mudaram. O alvo é recalculado a cada quadro.
- `hip_contact.begin()` mantém os números da Rosé. O comentário registra a medição. `refine_buburosto.gd` não mudou e não houve reimport.
- `BUBUROSTO_ANCHORS.vaginal` passou de `(0, 0.315, -0.010)` para `(0, 0.111, 0)`.
- `adult.rear_horizontal()` é o único cálculo de “atrás”. `sex_positions.want()` chama esse método nos dois ramos que já usavam o posterior. Frente, oral e `prone` continuam em `_model_basis()`.
- Testes de escala (`adult_position`, `adult_oral_climax`, `adult_underdesk`, `adult_gameplay`) leem `core.skin`, que é quem recebe `set_bone_pose_scale`. Limiares iguais.
- `adult_position_test` compara a câmera com `rear_horizontal()`, limiar 0,25.
- `presentation_position_test` usa `_model_basis()` na frente e em `prone`, no lugar de `g.sk`. Limiares 0,05 e 0,2.

Fora de escopo, e intocado: Recovery, cadeira, `prone`/`surface` como pose, torques, `support_capacity`, `drive()`, ancoragem da peça no quadril, geometria de contato de peito e vagina, unificação dos modos, shaders, wetness, morphs, animação. `place_pose_support` continua em `sk.global_basis.z`. Isso é Fase 2.

## 6. Arquivos

Jogo:

- `DynamicInteraction/game/gameplay/observation.gd`
- `DynamicInteraction/game/gameplay/hip_contact.gd`
- `DynamicInteraction/game/gameplay/adult_interaction.gd`
- `DynamicInteraction/game/gameplay/sex_positions.gd`

Testes, só o referencial:

- `DynamicInteraction/game/tests/adult_position_test.gd`
- `DynamicInteraction/game/tests/adult_oral_climax_test.gd`
- `DynamicInteraction/game/tests/adult_underdesk_test.gd`
- `DynamicInteraction/game/tests/adult_gameplay_test.gd`
- `DynamicInteraction/game/tests/presentation_position_test.gd`

Documentos: este arquivo, `CHECKPOINT.md`, `NEXT_STEPS_3.md`, `ARCHITECTURE.md`. `ROADMAP.md` não cita a fase; não foi editado.

## 7. Justificativa

O grip de repouso tem de mirar o osso que o jogador vê. Mirar `sk` segura o peito numa cópia que não cai com o ragdoll. A medição mostra esse vão abrindo de 98 mm para 184 mm na Rosé. Recalcular o alvo na pele não soma offset: no quadro seguinte o osso já está onde o corpo foi.

O elipsoide não mudou porque a medição o encontrou na Rosé e, no outro eixo da BUBUROSTO, sobre as nádegas. Um número novo seria arbitrário.

A vagina mudou porque o marcador importado e a malha discordam da constante, em dezenas de centímetros no eixo do osso, não em um ajuste visual.

A câmera de `rear` já seguia os glúteos. O teste seguia `sk`. Alinhar o teste ao mesmo vetor, sem baixar 0,25, é a correção. Não há câmera nova.

## 8. Calibração

| Valor | Origem |
|---|---|
| Elipsoide `(±0,084, 0,925, −0,133)`, raios `(0,103, 0,132, 0,085)` | Já estava no código. Confirmado na `Body` da Rosé, 9,5 mm. Cobre `Butt_L`/`Butt_R`. Mantido para as duas. |
| Vagina BUBUROSTO `(0, 0,111, 0)` | `(0, 0,094009, 0) / 0,845984`, local de repouso do osso `vag` em `root_x`. |
| Glúteos `(±0,112, 0,145, 0,173)` | Mantidos. ~3,5 cm da casca posterior de `Quadril`. |
| Seios `(±0,060, −0,006, 0,130)` | Mantidos. ~2,9 cm do centroide do volume frontal. |
| `ANCHORS` da Rosé | Não medidos como erro. O glúteo `(±0,092, 0,020, 0,090)` casa com a casca +Z da `Body` (`/leg` z = 0,092). |

## 9. Câmera `rear`

Referencial autoritativo: horizontal de `(anchor(glute_l)+anchor(glute_r))*0,5 - anchor(vaginal)`, normalizada. Se o comprimento for nulo, `-_model_basis().z` inteiro, como o ramo antigo. Implementado em `adult.rear_horizontal()`.

Não é `sk.global_basis.z`. Na BUBUROSTO em pé esse eixo aponta para o peito (+Z) e o posterior aponta para as nádegas (−Z).

A Fase 0 lia olho `(-0,002, 1,001, 0,296)` e vagina `(-0,079, 0,923, -0,478)`. Nesta fase, depois da vagina corrigida e do mesmo limiar: olho `(-0,263, 0,993, 0,188)`, vagina `(-0,138, 0,924, -0,575)`. A asserção de 0,25 continua passando. O corpo dobrado no chão continua sendo colapso de ragdoll, não um eixo de câmera por decidir. `prone` segue `-_model_basis()` horizontal, como `want()` já fazia, porque o eixo da pelve aponta para o chão.

## 10. Os 11 testes

| Suíte | Fase 0 | Fase 1 | O que mudou |
|---|---|---|---|
| `piece_initial_entry_test` | FAIL 18 | FAIL 18 | Mesmas asserções. Profundidade inicial: rear 0,063→0,069, chair 0,074→0,078, stand_lean 0,083→0,084. |
| `adult_present_test` | FAIL 8 | FAIL 5 | Saíram “a boca abre no encaixe oral”, “agarrar a haste presa mira”, “a mira chega suavizada”. |
| `adult_gameplay_test` | PASS 0 | FAIL 1 | **Regressão.** O toque que parte de `anchor(breast_l)` classifica `breast_r`. A escala na pele foi 1,101. |
| `adult_position_test` | FAIL 4 | FAIL 2 | Saíram “o peito respira no oral” e “o volume do quadril sobe”. Ficam “o tip fica abaixo dos olhos” e “a base fica baixa no quadro”. A câmera atrás das nádegas continua passando. |
| `adult_underdesk_test` | PASS 0 | PASS 0 | A leitura de escala foi para a pele. O critério (finita e positiva) não foi afrouxado. |
| `adult_oral_climax_test` | FAIL 3 | FAIL 3 | Saíram “o peito expande” e “a respiração oscila”. Entraram “o encaixe oral acontece” e “a boca varia no ritmo da sucção”. “A boca abre com a profundidade” continua. |
| `presentation_position_test` | PASS 0 | PASS 0 | Frente e `prone` leem `_model_basis()`. Limiares iguais. |
| `stability_hotfix_test` | PASS 0 | PASS 0 | |
| `stability_observation_test` | PASS 0 | PASS 0 | |
| `vitality_test` | PASS 0 | PASS 0 | Os dois `!is_inside_tree` continuam. Zero asserção falha. |
| `postural_fidelity_test` | FAIL 9 | FAIL 8 | O conjunto de alturas mudou. Ver abaixo. |

Contagem: **5 PASS, 6 FAIL, 0 BLOCKED**. Na Fase 0 eram 6, 5 e 0.

`postural_fidelity_test`, Fase 0 e não mais nesta fase: `low_front` depois de `surface` (0,158), `low_front` depois de `prone` (0,155), `chair` depois de `stand_lean` (0,141), `low_front` depois de `stand_lean` (0,145). Novas: `chair` depois de `surface` (0,140), `low_front` depois de `chest_close` (0,139), `stand_lean` depois de `chest_close` (0,135). `chair` na visita direta permanece. São faixas de altura da pose, não o referencial da câmera. Não foram perseguidas.

`hip_contact_gameplay_test` não está nos 11. O centro que ele procura não mudou, e a medição o coloca a 20 mm de um vértice de `Corpo` dentro do elipsoide. Não foi reexecutado.

## 11. Capturas

Pasta nova: `validation_1_4_10_phase_1/captures/`. A Fase 0 canônica permanece em `validation_1_4_10_phase_0/captures/reference_clean_userdata/` e não foi sobrescrita.

Log da captura:

```text
OpenGL API 4.5 (Core Profile) Mesa 22.3.6 - Compatibility - Using Device: Mesa/X.org - llvmpipe (LLVM 15.0.6, 256 bits)
RENDER_METHOD gl_compatibility
ADAPTER llvmpipe (LLVM 15.0.6, 256 bits)
DISPLAY X11
```

15 PNG 960×720, todos com `err 0`. `stand_lean` ainda entra no motor 4 (Recovery) dentro da captura. Isso não foi tratado.

A Fase 0 canônica, no mesmo enquadramento, mostra o ventre e a vulva de frente: a câmera está do lado do peito, não atrás das nádegas, embora o produto com `sk.z` passasse de 0,25. Nesta fase o PNG de `rear` mostra as nádegas e a parte de trás das coxas, com a lente baixa. O corpo continua dobrado no chão. O eixo mudou; a pose não.

## 12. O que foi resolvido

- `rest()` não mira mais a cópia numérica.
- A vagina da BUBUROSTO deixa o vão abaixo de `Quadril` e passa a coincidir com o osso `vag`.
- O elipsoide da Rosé ficou justificado, e a BUBUROSTO não ganhou um número diferente sem medida.
- Glúteos e seios da BUBUROSTO foram medidos e mantidos.
- Escala de peito e de quadril nos testes lê o esqueleto que o jogo escreve. Duas falhas de `adult_position_test` e duas de respiração em `adult_oral_climax_test` saíram por isso, sem baixar limiar.
- `rear` tem um vetor só, compartilhado pela câmera e pelo teste. O limiar 0,25 segurou.

## 13. O que permanece

- Peça nasce dentro em `rear`, `chair` e `stand_lean` (18 falhas de entrada).
- `present` ainda falha encaixe oral, profundidade, entrega entre os seios, contato de seios e arraste (5).
- Tip abaixo dos olhos e base baixa no quadro (2). Isso é peça na lente, Fase 3.
- Boca que não abre com a profundidade, encaixe oral do climax e ritmo da sucção (3).
- Cadeira, `stand_lean`, alturas de transição e Recovery. Fase 2.
- Quadro de `rear` com o corpo no chão. O eixo está definido; a pose não.
- `vitality_test` com `!is_inside_tree` no stub. Já estava.
- Sem Galaxy S25.

## 14. Regressões

1. `adult_gameplay_test`: 0 → 1. `begin_touch` no pixel de `breast_l` grava `touch_part = breast_r`. Na Fase 0 o mesmo teste passava. As âncoras da Rosé não mudaram. O que mudou foi `rest()`: o grip deixou de puxar peito e cabeça para um ponto de `sk` que, na Rosé, estava 98–184 mm acima da pele. Sem esse puxão o peito livre gira e o seio esquerdo sai de trás da classificação de 26 px. A escala impressa (1,101) teria passado o critério de volume. Não afrouxei a asserção e não devolvi `sk`.

2. `adult_oral_climax_test`: “o encaixe oral acontece” e “a boca varia no ritmo da sucção” passaram na Fase 0 e falharam aqui. A suíte já falhava (3). A troca é a mesma: a cabeça livre não é mais atraída para `sk` antes de `present("oral")`. As duas falhas de escala do peito, que eram leitura do esqueleto errado, passaram.

3. `postural_fidelity_test`: o total caiu de 9 para 8, mas três alturas que passavam cruzaram a faixa. Efeito colateral do mesmo grip. Não é regressão de referencial a “consertar” com torque ou Recovery.

Nenhuma suíte que estava verde além de `adult_gameplay_test` ficou vermelha. `stability_hotfix`, `stability_observation`, `presentation_position`, `adult_underdesk` e `vitality` continuam verdes.

## 15. Fase 2

A Fase 2 herda um corpo livre que não é mais segurado em `sk`. O colapso de `rear`, a cadeira, `stand_lean` em Recovery, `prone`, `surface` e `place_pose_support` em `sk.global_basis.z` continuam dela. O eixo de câmera de `rear` não deve ser reaberto para esconder esse colapso. O toque que agora cai em `breast_r` também não se resolve trocando o sinal da âncora: na Fase 0, com as mesmas âncoras e com o grip em `sk`, o seio esquerdo era alcançado.

## 16. Critérios de aceite

| Critério | Estado |
|---|---|
| `observation.rest()` em `core.skin` | atendido |
| `hip_contact.begin()` na caixa medida da Rosé | atendido; números mantidos de propósito |
| `BUBUROSTO_ANCHORS` validadas | atendido; só a vagina mudou |
| Referencial de `rear` definido e usado no teste, limiar intacto | atendido |
| Testes de escala e de lado alinhados ao esqueleto físico | atendido |
| 11 testes reexecutados | atendido |
| Sem regressão introduzida por resolver | **não atendido** (`adult_gameplay_test`, encaixe oral do climax) |
| Documentação | atendido |
| Commit e push | ver o commit desta fase |

A fase fica **parcialmente concluída** por causa das regressões da seção 14. Elas não autorizam voltar `rest()` para `sk`.
