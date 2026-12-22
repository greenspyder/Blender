> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE 1.4.10 — Fase 2: estabilidade física e fidelidade postural

Estado: **parcialmente concluída**. As seis apresentações entram apoiadas na visita direta, `rear` segura os dois pés sem Recovery, e o hotfix da BUBUROSTO continua em zero. A cadeira não chega à referência (pelve física ~0,71 m, referência 0,484 m). `postural_fidelity_test` ficou em 4 falhas, todas de repetir altura. Duas suítes que passavam na Fase 1 voltaram a falhar (`stability_observation_test`, `presentation_position_test`) e `piece_initial_entry_test` piorou de 18 para 24. Sem capturas novas. Sem Galaxy S25.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Commit-base | `9549e4aec8b3416dfebb453b3a1c18be32845378` |
| Fase 0 | [VALIDATION_1_4_10_PHASE_0.md](VALIDATION_1_4_10_PHASE_0.md) |
| Fase 1 | [VALIDATION_1_4_10_PHASE_1.md](VALIDATION_1_4_10_PHASE_1.md) |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Aparelho | Samsung Galaxy S25 **não executou** |

## 1. Commit-base

HEAD antes das edições: `9549e4a` (“Implement ROSE 1.4.10 Phase 1 anatomical references”), branch `rose/piece-initial-entry-1.4.10`. A Fase 1 não foi revertida:

- `observation.rest()` continua em `core.skin`, com `sk` só se a pele não existe.
- `hip_contact.begin()` mantém o elipsoide da Rosé.
- `BUBUROSTO_ANCHORS.vaginal` permanece `(0, 0.111, 0)`.
- `rear` usa `adult.rear_horizontal()`. O limiar 0,25 não foi reaberto.
- `sk` não voltou a ser o referencial anatômico principal.

## 2. Diagnóstico

Medido na Rosé (`core.leg` 0,836 m), salvo quando o teste troca para a BUBUROSTO.

- A dobradiça da canela gira no X do nó. No sentar, o X do corpo da canela alinha só ~0,17 com o X do mundo. Torque ao longo do corpo: ~60 N·m. No eixo livre do nó: ~6 N·m. O erro no eixo ficou em 1,44 rad e o ângulo geométrico do joelho ficou ~140° (pouca flexão). A pelve física estacionou em ~0,71 m com a referência em 0,484 m e o centro do banco em 0,418 m (caixa 0,10×`leg` de altura).
- Giro de +90° no yaw da dobradiça (eixo no −Z do pai) deixou o erro de joelho em ~0 e a pelve em 0,83–0,92 m: em pé contra o banco, pior. Foi desfeito.
- `stand_lean` na Fase 0 entrava em Recovery porque o tronco pedido já é baixo. Não é queda se os pés seguram e a velocidade vertical não é a de uma queda.
- `support_capacity` cortava a mola quando os pés saíam no deitar e no olhar livre.
- `place_pose_support("chair")` usava `sk.global_basis.z`. Na BUBUROSTO esse Z aponta para o peito.
- `rear` com o grip lateral de 7,5 cm perdia os dois pés em ~40 quadros, estado ainda 1, referência ainda em pé. Não era o eixo da câmera.
- `Rx(-90°)` deita de bruços. O meio-giro antigo estava invertido: a referência de bruços ficava de costas.

## 3. Arquivos

Investigados e, onde dito, alterados:

- `rig/active/active_body.gd` — `make_joint`, `update_limits`, `drive`.
- `gameplay/gameplay.gd` — `place_pose_support`, `_raise_before_chair`, `observe_recovery`, `tick`, `fit_floor_reference`, `adjust_reference`, `tick_reference`.
- `gameplay/adult_interaction.gd` — peso do contato vaginal em `rear` e o grip lateral das coxas.

Não alterados: `observation.gd`, `hip_contact.gd`, `sex_positions.gd`, `cloth/xpbd.gd`, `make_segment`, `EyeBone_*`, `Adulto.set_enabled`, testes. `joint_axes_degrees` da BUBUROSTO ficou vazio. Torques da Rosé não foram copiados.

## 4. O que mudou

**Dobradiça.** Sem o yaw de 90°. Se o X do nó nasce para −X, um meio-giro devolve +X. Limites da dobradiça no mesmo sinal do perfil: inferior `bounds[0].x` (−4°), superior `bounds[1].x` (+116°). O 6DOF continua negado. O eixo é gravado no frame do pai (`axis_in_parent`) porque o nó não acompanha a coxa.

**Mola.** `support_scale` vai ao valor cru a 6,5/s na subida e 4,5/s na descida. A força linear continua enquanto `support_scale > 0,02` e o tronco não está só na mão. Em pose de chão, o cru não passa de 0,82 para baixo: deitar tira os pés de propósito. Não há piso de força nas estações em pé. Nas canelas e coxas, fora do chão, soma-se `0,16 × max_torque` ao longo do erro inteiro, com parcela `clamp(erro/1,2)`. Sem isso a pelve livre da BUBUROSTO andava ~0,18 m. `0,55` do teto esticava o joelho.

**Flexão pedida.** Em `chair` e `low_front`, com a base 1 ou 2, um termo extra de `0,50 × max_torque` entra só no eixo da junta e só se o erro de flexão passa de 0,25 rad. Não aprofundou o sentar medido (a pelve continuou ~0,71 m). Não foi copiado para a BUBUROSTO como número de perfil.

**Recovery.** Estação ativa compara o tronco físico com o tronco da referência no mundo. Não conta queda se o vão é < 0,28 e o corpo não cai, ou se há pé, chão e `vy > −0,20×leg` com vão < 0,40. Na cadeira, com a pelve já acima do banco (`seat_top + 0,22`, `seat_top = chão + 0,55×leg`) e com coxa no banco ou pé sem queda (`vy > −0,35×leg`), também não conta. Abaixo disso a base 0 com pelve baixa continua armando o estado 4: é a subida que já existia. `chair_from_floor` trava essa subida depois que a pelve passa, para o sentar não recomeçar o Recovery no meio. Recovery global não foi desligado.

**Banco.** Some fora da cadeira. Na cadeira o centro horizontal é o meio dos glúteos (`core.skin`); a altura é `chão + 0,50×leg`; o +Z do banco é o posterior de `rear_horizontal()`, não `sk.global_basis.z`. Deslocar o banco `0,11×leg` para trás piorou a entrada direta e foi desfeito.

**Chão.** `Rx(−90°)` de bruços. Superfície: meio-giro em Z e depois −12° em X (peito abaixo da pelve). Bruços: +20° em X (peito acima). A amplitude de alívio da superfície passou de `0,58×leg` para `0,28×leg`. O alívio extra só fica enquanto o tronco ainda aponta para cima (> 0,20) e no máximo 2,2 s depois da transição.

**Rear.** Lombar +6°, peito +8°, cabeça −6°, viagem `(0, −0,012, 0,015)×leg` por cima da base 3. O grip lateral das coxas não entra. O contato vaginal fica com 12% do peso. A câmera continua em `rear_horizontal()`.

## 5. Estações (Rosé)

| Estação | O que a sonda e o teste mostraram |
|---|---|
| `chair` direta | y 0,710–0,786, coxas no banco, base 1, estado 1. Referência da pelve 0,484 m. Pés 0 ou 1. Sentada parcial, não o fundo da referência. |
| `surface` direta | y 0,155–0,257, tronco −0,14, base 7, de costas. |
| `prone` direta | y 0,17–0,205, tronco 0,29–0,39, pés 2, base 8, de bruços. |
| `stand_lean` direta | y 0,84–0,88, pés 2, tronco ~0,91–1,0, estado 1. |
| `chest_close` direta | y 0,83–0,96, pés 2, estado 1. |
| `low_front` direta | y 0,60–0,67, pés 2, base 2. |
| `rear` | 720 quadros com os dois pés, estado 1, y ~0,87, tronco físico ~0,86–0,92, referência ~0,99. Outra sonda fechou cedo no quadro 456: y 0,78, tronco 0,73, pés 2, estado 1. Inclinação estável em pé, não uma dobra funda. |

`|tronco_prone − tronco_surface|` no teste de postura foi maior que 0,2. As duas não são a mesma pose.

Vinda do chão, a cadeira sobe em base 0 / estado 4 e só então senta. Numa sonda: y 0,17 → 0,86 e depois y ~0,69 com coxa no banco, estado 1. No teste completo isso passou em `surface→chair` e `prone→chair` na corrida de 4 falhas.

## 6. Os 11 testes

Godot 4.7.2 headless, `--fixed-fps 60`, um processo, `HOME` limpo em `/tmp`. Sem `--quit-after`.

| Teste | Fase 0 | Fase 1 | Fase 2 |
|---|---|---|---|
| `piece_initial_entry_test` | FAIL 18 | FAIL 18 | FAIL 24 |
| `adult_present_test` | FAIL 8 | FAIL 5 | FAIL 3 |
| `adult_gameplay_test` | PASS | FAIL 1 | FAIL 1 |
| `adult_position_test` | FAIL 4 | FAIL 2 | FAIL 2 |
| `adult_underdesk_test` | PASS | PASS | PASS |
| `adult_oral_climax_test` | FAIL 3 | FAIL 3 | FAIL 1 |
| `presentation_position_test` | PASS | PASS | FAIL 1 |
| `stability_hotfix_test` | PASS | PASS | PASS |
| `stability_observation_test` | PASS | PASS | FAIL 16 |
| `vitality_test` | PASS | PASS | PASS |
| `postural_fidelity_test` | FAIL 9 | FAIL 8 | FAIL 4 |

Contagem: **5 PASS, 6 FAIL**. Igual à Fase 1 no número de suítes, não nas falhas.

`stability_hotfix_test` (BUBUROSTO, altura 1,776 m): pelve livre 0,018 m (limite 0,08), peito 0,050 m, cabeça 0,034 m, assentou no quadro 166, boca 0 em todas as bases pedidas. `Estabilidade · 0`.

`postural_fidelity_test` (Rosé), visitas diretas: chair y 0,786 tronco 0,94 pés 1 banco sim; surface y 0,155 tronco −0,14; prone y 0,205 tronco 0,29 pés 2; chest_close y 0,962 tronco 0,96 pés 2; low_front y 0,671 tronco 1,00 pés 2; stand_lean y 0,839 tronco 1,00 pés 2. Falhas, só repetir altura:

- `surface→chest_close` dy 0,135, y 0,827
- `surface→low_front` dy 0,177, y 0,494
- `prone→low_front` dy 0,139, y 0,532
- `low_front→chest_close` dy 0,126, y 0,836

Nenhuma dessas quatro perdeu apoio. O limite de dy é 0,12 m.

`stability_observation_test`: 16 falhas. O corpo anda 0,127–0,213 m enquanto o olho passeia (limite 0,12). Depois de 220 quadros livres a pelve já está em 0,713 m e a referência em 0,867 m; a força vertical na pelve ainda é ~312 N para cima, tração 1. As pernas seguram a altura baixa. A suíte passava na Fase 1 e numa corrida intermediária desta fase, antes da subida da cadeira e do termo de flexão.

`presentation_position_test`: `prone` câmera y 0,556 (limite < 0,55). O +20° que separa bruços de superfície levanta o quadro esses 6 mm.

`piece_initial_entry_test`: 24. Inclui `rear`, `chair` e `stand_lean` começando fora (profundidade 0,081, 0,084 e 0,084) e os manuais que já falhavam. Uma corrida intermediária, com o mesmo grip de `rear` e antes desta cadeira, tinha 3. A pose física mudou o encaixe. Não é motivo para devolver `rest()` a `sk`.

`adult_present_test`: 3 — peça centrada na boca, encaixe oral com peça solta, profundidade mostrada. Na Fase 1 eram 5.

`adult_oral_climax_test`: 1 — “a boca abre com a profundidade”. As duas falhas de peito/cabeça da Fase 1 não voltaram nesta corrida.

`adult_position_test`: 2 — “o tip fica abaixo dos olhos” e “a base fica baixa no quadro, presa no quadril”. São as pendências de lente/quadril, Fase 3. Uma corrida intermediária tinha só a do rosto.

`adult_gameplay_test`: 1 — “toque alcança o seio esquerdo”. Escala da pele 1,101. O classificador marca `breast_r`. A Fase 1 já descreveu: sem o puxão para `sk` o peito gira e o seio sai da janela de 26 px. A âncora não foi invertida e `rest()` não voltou para `sk`.

`vitality_test`: 0 asserções. Os dois `!is_inside_tree` de antes continuam. `adult_underdesk_test`: 0.

## 7. Capturas

Não houve pasta nova. O host desta corrida é headless; `posture_capture.gd` retorna sem gravar PNG nesse modo. As pastas `validation_1_4_10_phase_0/` e `validation_1_4_10_phase_1/` não foram mexidas. Isto não é validação visual no aparelho.

## 8. Regressões

Resolvidas em relação à Fase 1, no número:

- `postural_fidelity_test` 8 → 4, com as seis entradas diretas apoiadas.
- `adult_oral_climax_test` 3 → 1.
- `adult_present_test` 5 → 3.

Não resolvidas, herdadas:

- `adult_gameplay_test` seio esquerdo → `breast_r`. Fora de escopo corrigir invertendo âncora ou `rest()`.
- “a boca abre com a profundidade”.
- Tip/base no quadro (`adult_position_test`). Fase 3.

Introduzidas por esta fase, não resolvidas:

- `stability_observation_test` 0 → 16. A pelve livre desce e depois anda com o olho.
- `presentation_position_test` 0 → 1. Câmera de bruços 6 mm acima do limite.
- `piece_initial_entry_test` 18 → 24. A cavidade nasceu fora em `rear`, `chair` e `stand_lean`.

## 9. Pendências

Fase 3: ancorar a peça no quadril do jogador, não na lente. Não foi começada.

Fase 4: contato de peito e vaginal, modos oral/vaginal/peito. O seio que troca de lado e a boca que não abre com a profundidade ficam aqui se não forem só expectativa de teste. Não foi começada.

Desta fase, ainda abertas:

- Sentar até a referência (~0,48 m) sem esticar o joelho nem soltar o pé. O torque no eixo medido não fechou o erro de 1,44 rad.
- As quatro repetições de altura (dy 0,126–0,177).
- A pelve livre que desce de ~0,94 m para ~0,71 m em ~3 s.
- `rear` estável, mas a dobra física é rasa (tronco ~0,73–0,92 contra referência ~0,99).
- Capturas e qualquer número no Galaxy S25.

## 10. Aceite

| Critério | |
|---|---|
| Calibração articular justificada por medição, sem copiar perfil | sim — BUBUROSTO sem `joint_axes` novo |
| `stand_lean` estável na entrada direta | sim |
| Recovery sem falso positivo global, e ainda sobe do chão | parcial — a cadeira alta não reentra; o olhar livre ainda anda |
| `support_capacity` contínuo | sim — escala 6,5 / 4,5, piso só no chão |
| Cadeira realmente sentada | parcial — coxas no banco, pelve ~0,25 m acima da referência |
| `rear` no referencial da Fase 1, estável ≥ 10 s, estado ≠ 4 | sim na sonda de 720 quadros; dobra rasa |
| `prone` e `surface` são poses diferentes e apoiadas | sim na entrada direta |
| Regressões da Fase 1 resolvidas ou isoladas | isoladas (seio, boca); duas suítes novas pioraram |
| 11 testes executados | sim |
| Documentação | este arquivo |
| Commit e push | no mesmo branch, sem PR |

A Fase 3 não começa com este commit.
