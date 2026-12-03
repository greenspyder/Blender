# ROSE 1.4.10 — Fase 2.1: eixo da dobradiça

Estado: **parcial**. O joelho deixou de dobrar para o lado. O hotfix da BUBUROSTO continua em zero. O olhar livre caiu de 16 falhas para 2. A fidelidade postural piorou de 4 para 11. Sem capturas. Sem Galaxy S25. A Fase 3 não começou.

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

Godot 4.7.2 headless, `--fixed-fps 60`, um processo, `HOME` limpo. Sem `--quit-after`.

| Teste | Fase 2 (`e2b3f90`) | Este código |
|---|---|---|
| `stability_observation_test` | FAIL 16 | FAIL 2 |
| `stability_hotfix_test` | PASS | PASS |
| `postural_fidelity_test` | FAIL 4 | FAIL 11 |

`stability_hotfix_test`: pelve livre da BUBUROSTO 0,020 m (limite 0,08; na Fase 2 era 0,018 m), peito 0,038 m, cabeça 0,021 m. `Estabilidade · 0`.

`stability_observation_test`: ciclos 7 e 8, o corpo andou 0,145 m e 0,138 m (limite 0,12). Os outros 18 ciclos e o fecho passaram.

`postural_fidelity_test`, entradas diretas, todas apoiadas: chair y 0,670 tronco 0,99 pés 0 banco sim; surface y 0,254 tronco −0,14; prone y 0,165 tronco 0,38 pés 2; chest_close y 0,911 pés 2; low_front y 0,591 pés 2; stand_lean y 0,850 pés 2. Falhas:

- `chair→surface` y 0,347, fora da faixa
- `prone→chair` y 0,901, banco sim, fora da faixa; dy 0,231
- `prone→surface` y 0,360
- `chest_close→chair` y 0,929, banco sim
- `chest_close→surface` y 0,347
- `low_front→chair` dy 0,121, y 0,791
- `low_front→surface` y 0,347
- `stand_lean→chair` dy 0,133, dtronco 0,29, y 0,803

A superfície, vinda de outra pose, para perto de 0,35 m (o teto da faixa é 0,28 m). A cadeira, vinda de bruços ou de perto do peito, fica em pé sobre o banco. A sonda isolada de `stand_lean` chegou a 0,65 m; o teste aceita a primeira altura estável dentro da faixa e para em 0,80 m.

Não foram repetidos neste código: `presentation_position_test`, `piece_initial_entry_test`, `adult_gameplay_test`, `adult_present_test`, `adult_position_test`, `adult_oral_climax_test`, `adult_underdesk_test`, `vitality_test`. Um código intermediário, com reserva de 0,50 do teto e sem segurar o banco, não vale como resultado daqui.

## 4. Pendências

- As voltas da cadeira que ficam acima de 0,82 m, e a superfície que para em 0,35 m.
- Os dois ciclos de olhar (0,145 m e 0,138 m).
- A cadeira da sonda ainda não chega aos joelhos de referência (95° contra 66°).
- Os oito testes não repetidos.
- Capturas e qualquer número no Galaxy S25.

A Fase 3 não começa com este commit.
