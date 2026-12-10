# Porte S2 → ROSE 1.4.10 — resultados das sondas

Branch `rose/buburosto-phase-2-2-refinement`. Todas as sondas em
`~/workspace/rose-1.4.10/phase-2-2/port_probe_*.gd` (fora do
checkout); logs em `port-logs/`. Godot 4.7.2 headless, `--fixed-fps
60`. BUBUROSTO salvo indicação contrária.

## 1. ANTES (66a614c, R3)

- Prone direto: pelve 0,455 m, tronco −0,255, `pelvis_up` 0,252,
  `chest_up` −0,613, joelho 106,5°/105,2°, joelho-art y 0,047/0,051,
  canela-centro y 0,102/0,100, canela-fundo y 0,018/0,021, pés y
  0,125/0,112 (port-02).
- chest_close→prone: pelve 0,462, tronco −0,359, joelho 94,3°/95,0°.
- low_front→prone: pelve 0,469, tronco −0,313, joelho 103,8°/104,4°.
- Rear direto (v3): pelve assentada 0,8186 m; janela 600 q: min
  0,8121 / max 0,9116 / média 0,8353, amp 0,0995, amp_x 0,0263,
  amp_z 0,0721, deriva líquida (0,0042, 0,0025), contato vaginal,
  spread 0,565 (port-03; repetido em port-40 sobre a P1, idêntico).
- Observação (Rosé): ciclos 7 (0,145) e 8 (0,138) falham (port-04).

## 2. P1 — série de tentativas (resumo)

| Log | Estado | Prone direto (pelve / fundo) | low_front→prone |
|---|---|---|---|
| port-11 | joelho: coxa + 1/2 tronco, sem assist, sem lift | quebrado (joelho −3,3°) | — |
| port-14 | + projeção no eixo da dobradiça | quebrado (joelho −2,7°) | quebrado |
| port-15 | + assist 0,22 de volta | bom (0,416 / 0,000) | quebrado |
| port-16 | + lift de volta | pior que HEAD | quebrado |
| port-19 (P1d) | só chão + assist + sem lift no chão | bom (0,422 / 0,005) | quebrado (pelve 0,559) |
| port-21 (P1e) | + rampa (quietude de todos os corpos) | — | série: joelho não estica |
| port-22 | rampa nunca abre (trava=0,00) | HEAD-like (0,473) | — |
| port-23/25/27/28 | diagnóstico da rampa | palmas/antebraços giram até 33 rad/s; canela e pelve angular com picos de impulso — a quietude tem de ser só a velocidade linear da pelve | — |
| port-29 (P1h) | rampa abre (quietude da pelve) | bom (0,422 / 0,002) | quebrado (−3,0°/−2,7°) |
| port-30 (P1i) | + gate `reference_strength` | idêntico a port-29 (gate vazio em AUTOMATIC) | quebrado |
| port-31 | joelho de chão zerado (bisseção) | bom (0,420) | **bom (0,413)** |
| port-32 | P1 final (sem joelho de chão) | 0,420 | 0,413 |
| port-33 | P1 + ramo ereto (16x) | 0,417 | — |
| port-39 | P1 + reset da rampa na saída | 0,417 / −0,000 | 0,426 / 97,0°/97,9° |
| port-44 | call-site corrigido (sem feedforward) | idêntico a port-39 | — |
| port-45 | ramo ereto a 1x | 0,422 | 0,385 / 86,7°/83,4° |
| port-47 | joelho de chão a 1x (série) | — | joelho 99–112° todo o tempo, tq 0–2,9 N.m |
| port-48 | joelho de chão a 1x | 0,411 / −0,000 | 0,409 / 105,0°/93,5° |
| port-63 | revert da P2 (= P1-fix) | idêntico a port-48 | — |

## 3. P1 — números finais (port-48)

- Prone direto: pelve 0,411 m, tronco −0,340, joelho 106,2°/103,0°,
  joelho-art y 0,026/0,033, canela-centro 0,093/0,092, canela-fundo
  −0,000/0,003, apoios palm_l, palm_r, shin_l, foot_l, foot_r.
  Torque de joelho 0,6/0,7 N.m, rampa 1,00.
- chest_close→prone: pelve 0,414, joelho 97,6°/104,8°, fundo
  0,001/−0,002, torque 3,5/0,3 N.m.
- low_front→prone: pelve 0,409, joelho 105,0°/93,5°, fundo
  0,037/0,001, torque 2,1/5,6 N.m.
- Rear após prone: pelve média 0,8274, amp 0,0824, net
  (0,0046, 0,0095), contato vaginal.
- Suíte BUBUROSTO: 0 falhas (port-48). Regressão: 40/corrida.

## 4. O erro de call-site 16x

`_gravity_compensation()` estava dentro do laço `for role in
bodies:` de `drive()` — 16 corpos, 16 aplicações por quadro. A
telemetria mostra o valor de uma chamada, então os logs pareciam
certos enquanto a física recebia 16x. Isso invalida as medições
de port-11 a port-33 com ramos de feedforward ligados (o ramo
ereto "travando o passeio" e o joelho "esticando" eram o artefato).
Corrigido em `0917ab1` (uma chamada por `drive()`, fora do laço);
re-medido a 1x: joelho de chão OK, ramo ereto ainda regressivo
(+5/corrida: postural 6→10, buburosto 0→2, present 4→5; ganhos
entrada 24→23, position 2→1) e mantido desligado.

## 5. P2 — XCoM (medições ANTES e DEPOIS)

### 5.1 Antes (P1)

- XCoM geométrico em rear assentado: |err| 0,047–0,055 m,
  quase todo em −z (COM atrás da referência); na excursão lenta
  cai para 0,029–0,039 e inverte o sinal em z (port-41).
- XCoM geométrico na pose de boot (BUBUROSTO): |err| 0,043–0,053,
  quase todo em +z (COM à frente) (port-42).
- XCoM geométrico na pose de boot (Rosé): |err| 0,034–0,089;
  o COM acompanha o COM-alvo (|errT| ~0,005 com desp 0,2 m) —
  a referência segue o jogador (port-43).
- Direção à frente: pés→dedos = +Z na BUBUROSTO; `−pelvis.basis.z`
  aponta para trás; `+pelvis.basis.z` aponta para a frente
  (port-41/42/43).

### 5.2 Depois (P2 ligada, port-54/56/57/61)

- Rear (v3): pelve assentada 0,8090 m; janela 600 q: min 0,8052 /
  max 0,9091 / média 0,8294, amp 0,1039, amp_x 0,1186, amp_z
  0,1372, deriva líquida (0,0322, −0,0817), contato vaginal,
  spread 0,559. **Pior que a P1 em tudo** (amp_x 4,5x).
- Observação (teste real, port-62): ciclos 7 (0,145) e 8 (0,138)
  — idênticos à P1. Sem efeito.
- Telemetria (port-56): tilt 0,028–0,031 assentado, 0,076 na
  excursão; quadril 0,000 em rear, 0,062 no ciclo 6 da observação;
  torque de tornozelo 0,7–2,6 N.m em rear, até 4,6 N.m no arrasto;
  linha de base rear (−0,016, −0,035), boot (−0,009, +0,007).
- A P2 foi removida (revert para `0917ab1`, verificado em
  port-63, idêntico a port-48).

## 6. Sondas

- `port_probe_prone.gd` — prone direto + chest_close→prone +
  low_front→prone + janela rear (protocolo v3).
- `port_probe_serie.gd` — série por quadro (low_front→prone).
- `port_probe_dbg.gd` — depuração curta de prone direto.
- `port_probe_ramp.gd`, `port_probe_ramp2.gd` — diagnóstico da rampa.
- `port_probe_standlean.gd` — chair/stand_lean/chest_close/prone.
- `port_probe_isolado.gd` — stand_lean isolado, chest_close→prone.
- `port_probe_buburosto_dbg.gd` — cópia da suíte BUBUROSTO com
  assinatura completa nas voltas.
- `port_probe_xcom.gd` — XCoM em rear e nos ciclos de observação.
- `port_probe_p2.gd` — telemetria da P2 (tilt/erro/quadril/tau).
- `port_probe_gates.gd` — gates da P2 em rear.
- Runner de regressão: `port-logs/regression/run_verify_p1.sh`
  (adaptado de `r3-logs/verification/run_verify_r3.sh`).
