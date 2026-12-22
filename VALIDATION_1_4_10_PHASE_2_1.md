> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE 1.4.10 — Fase 2.1: eixo da dobradiça

Estado: **parcial**. O joelho deixou de dobrar para o lado. O hotfix da BUBUROSTO continua em zero. O olhar livre caiu de 16 falhas para 2 e a apresentação voltou a passar. A fidelidade postural piorou de 4 para 11. A entrada da peça foi de 24 para 20 e a apresentação adulta de 3 para 4. Sem capturas. Sem Galaxy S25. A Fase 3 não começou. Os onze testes rodaram.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Commit-base | `e2b3f90003d2d3ba94fd9dad245b3ed910442c5c` |
| Fase 2 | [VALIDATION_1_4_10_PHASE_2.md](VALIDATION_1_4_10_PHASE_2.md) |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Aparelho | Samsung Galaxy S25 **não executou** |

## 1. O que a Fase 2 deixou errado

A Fase 2 tirou o yaw de 90° da dobradiça e tratou o X do nó como o eixo livre. No Godot Physics 4.7.2 o eixo livre é o Z do nó (`m_rbAFrame`). Medido fora do personagem, dois corpos, gravidade zero, motor `DEFAULT`:

- Nó identidade, Z no mundo: torque em Z gira (~99 rad/s). Torque em X e em Y fica em zero.
- Yaw de 90° aplicado antes de ligar os corpos: o Z do nó fica em +X e o torque em X é o que gira.

Sem o yaw a canela dobrava no eixo do mundo. A pelve da Rosé caía de lado. O torque ia para o X, que estava travado.

## 2. O que mudou

`rig/active/active_body.gd`

- A dobradiça ganha de volta o yaw de 90°. Se o Z nasce para −X, um meio-giro o devolve a +X.
- A janela volta ao sinal negado: −116°…+4° na Rosé. É a janela em que a cadeira direta dobrou o joelho. A janela direta, com este eixo, deixava a perna reta.
- O eixo gravado no pai é esse Z. No quadril, que é 6DOF, o eixo guardado é a coluna do osso mais alinhada a +X no repouso de cada esqueleto. A BUBUROSTO não recebeu `joint_axes_degrees` nem torque copiado da Rosé.
- Não há reserva extra de teto fora da cadeira. O reforço de 0,16 no erro inteiro, da Fase 2, continua. Na cadeira e na frontal baixa, com a base 1 ou 2, soma-se 0,50 do teto ao longo do eixo quando o erro de flexão passa de 0,25 rad.

`gameplay/gameplay.gd`

- Com a pelve ainda acima de `seat_top + 0,36` e sem coxa no banco, o banco fica escondido. `seat_top` é `chão + 0,55×perna`. Numa sonda, mostrar o banco na hora levava a cadeira a y 0,92 e os joelhos a ~165° com ~70 N·m: o volume nascia dentro das coxas e empurrava o corpo para o batente reto. Segurando o banco, a mesma sonda (`stand_lean` → cadeira, Rosé) desceu a y 0,652, banco verdadeiro, joelhos 95°/103°, referência da pelve 0,582 m e joelhos de referência 66°.

A Fase 1 não foi revertida: `observation.rest()` segue em `core.skin`.

## 3. Testes neste código

Godot 4.7.2 headless, `--fixed-fps 60`, um processo, `HOME` limpo. Sem `--quit-after`. Os onze rodaram com o yaw, a janela negada e o banco escondido acima de `seat_top + 0,36`.

| Teste | Fase 0 | Fase 1 | Fase 2 | Fase 2.1 |
|---|---|---|---|---|
| `piece_initial_entry_test` | FAIL 18 | FAIL 18 | FAIL 24 | FAIL 20 |
| `adult_present_test` | FAIL 8 | FAIL 5 | FAIL 3 | FAIL 4 |
| `adult_gameplay_test` | PASS | FAIL 1 | FAIL 1 | FAIL 1 |
| `adult_position_test` | FAIL 4 | FAIL 2 | FAIL 2 | FAIL 2 |
| `adult_underdesk_test` | PASS | PASS | PASS | PASS |
| `adult_oral_climax_test` | FAIL 3 | FAIL 3 | FAIL 1 | FAIL 1 |
| `presentation_position_test` | PASS | PASS | FAIL 1 | PASS |
| `stability_hotfix_test` | PASS | PASS | PASS | PASS |
| `stability_observation_test` | PASS | PASS | FAIL 16 | FAIL 2 |
| `vitality_test` | PASS | PASS | PASS | PASS |
| `postural_fidelity_test` | FAIL 9 | FAIL 8 | FAIL 4 | FAIL 11 |

Contagem: **4 PASS, 7 FAIL**. A Fase 2, na tabela dela, tinha apresentação falhando; aqui a apresentação voltou a passar e a postura piorou.

`stability_hotfix_test` (BUBUROSTO, altura 1,776 m): pelve livre 0,020 m (limite 0,08; na Fase 2 era 0,018 m), peito 0,038 m, cabeça 0,021 m, assentou no quadro 200, boca 0 em todas as bases pedidas. `Estabilidade · 0`.

`stability_observation_test` (Rosé): ciclos 7 e 8, o corpo andou 0,145 m e 0,138 m (limite 0,12). Os outros 18 ciclos e o fecho passaram. Na Fase 2 eram 16 ciclos, com a pelve já baixa antes do passeio.

`presentation_position_test`: 0. Câmera de bruços y 0,333 (limite < 0,55). Na Fase 2 era 0,556.

`postural_fidelity_test`, entradas diretas, todas apoiadas: chair y 0,670 tronco 0,99 pés 0 banco sim base 1; surface y 0,254 tronco −0,14; prone y 0,165 tronco 0,38 pés 2; chest_close y 0,911 pés 2; low_front y 0,591 pés 2; stand_lean y 0,850 pés 2. A referência da cadeira continua 0,484 m. Falhas, só transições:

- `chair→surface` fora da faixa (y 0,347)
- `prone→chair` não apoia; y 0,901, dy 0,231, banco sim
- `prone→surface` fora da faixa (y 0,360)
- `chest_close→chair` não apoia; y 0,929, dy 0,259
- `chest_close→surface` fora da faixa (y 0,347)
- `low_front→chair` dy 0,121, y 0,791
- `low_front→surface` fora da faixa (y 0,347)
- `stand_lean→chair` dy 0,133, dtronco 0,29, y 0,803

A superfície, vinda de outra pose, para perto de 0,35 m (o teto da faixa é 0,28 m). A cadeira, vinda de bruços ou de perto do peito, fica em pé sobre o banco. A sonda isolada de `stand_lean` chegou a 0,65 m; o teste aceita a primeira altura estável dentro da faixa e para em 0,80 m.

`piece_initial_entry_test`: 20. `rear`, `chair` e `stand_lean` ainda nascem fora (profundidade 0,085, 0,082 e 0,085). Na Fase 2 eram 24, com as mesmas três estações fora. Não é motivo para devolver `rest()` a `sk`.

`adult_gameplay_test`: 1 — “toque alcança o seio esquerdo”. Escala 1,101. O classificador marca `breast_r`. A âncora não foi invertida.

`adult_present_test`: 4 — “a peça é entregue entre os seios”, “há contato de seios na apresentação”, “agarrar a haste presa mira”, “a mira chega suavizada”. Na Fase 2 eram 3, de centragem oral. O conjunto mudou; não melhorou.

`adult_position_test`: 2 — “o tip fica abaixo dos olhos” e “a base fica baixa no quadro, presa no quadril”. Fase 3. Não foi mexido.

`adult_oral_climax_test`: 1 — “a boca abre com a profundidade”.

`adult_underdesk_test`: 0, com os avisos de partícula XPBD de antes. `vitality_test`: 0 asserções. Os `!is_inside_tree` de antes continuam.

## 4. Experimentos que não ficaram

Medidos e descartados. Não estão neste código.

- Reserva de extensão no eixo livre, 0,50 do teto da canela e 0,28 do quadril, sem esconder o banco: olhar 4 falhas, postura 14, pelve livre da BUBUROSTO 0,060 m. A cadeira direta ia a y 0,655 com pés 0.
- A mesma reserva com 0,62 do teto: olhar 18 falhas.
- Teto inteiro na canela, ou 1,0 na canela e 0,7 no quadril em direção à referência: um joelho ia a ~168° e a cadeira ficava em pé. Uma corrida do olhar chegou a 0 falhas e a postura a 12.
- 0,55 do teto ao longo do erro inteiro, já na Fase 2: esticava o joelho. A parcela que ficou é 0,16.
- Tratar o X do nó como eixo livre, que foi a Fase 2: a pelve da Rosé caía de ~0,96 m para ~0,68 m.

## 5. Pendências

- As voltas da cadeira que ficam acima de 0,82 m, e a superfície que para em 0,35 m. Esconder o banco destravou a sonda isolada; no teste completo a volta ainda para em pé.
- A cadeira direta (y 0,670, pés 0) não chega à referência 0,484 m. A sonda de `stand_lean` parou em joelhos 95°/103° contra 66° de referência.
- Os dois ciclos de olhar (0,145 m e 0,138 m). Subir o torque de extensão piorou esse teste.
- `rear`, `chair` e `stand_lean` ainda nascem fora da cavidade.
- O toque no seio esquerdo continua em `breast_r`. A boca não abre com a profundidade. A apresentação ganhou duas falhas de mira.
- Capturas e qualquer número no Galaxy S25. `posture_capture.gd` não grava PNG em headless. As pastas das Fases 0 e 1 não foram mexidas.

A fundação física não está pronta para a Fase 3. O próximo passo, ainda dentro desta fase, é a volta para a cadeira sem deixar o corpo em pé sobre o banco, e os dois ciclos de olhar, sem aumentar o teto. A Fase 3 não começa com este relatório.
