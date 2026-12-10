# Porte S2 → ROSE 1.4.10 — implementação (P1/P2)

Branch `rose/buburosto-phase-2-2-refinement`. Base: R3, HEAD `66a614c`.
Checkout `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, Godot 4.7.2
headless (`--headless --fixed-fps 60`, um processo por vez, HOME limpo
em /tmp, testes SceneTree sem `--quit-after`).

Regressão de referência (R3): **40 falhas/corrida**, 13 suítes × 2
corridas, logs byte-idênticos (`r3-logs/REGRESSION_R3.md`).

## 0. O erro de call-site (16x) — ler primeiro

A P1 foi implementada e medida primeiro com um erro de call-site:
`_gravity_compensation()` estava **dentro** do laço `for role in bodies:`
de `drive()` (`active_body.gd`), então o feedforward era aplicado
**16x por quadro** (16 corpos). A telemetria (`gravity_comp_torque`)
registra o valor de UMA chamada, então os logs mostravam torques
plausíveis (7–14 N.m) enquanto a física recebia 16x isso.

Consequências medidas com o erro (todas invalidadas depois da correção):

- Ramo ereto (tronco/quadris): observação 2 → 18 falhas, postural
  6 → 28, hotfix 0 → 2, presentation 0 → 1 (port-33).
- Joelho de chão: joelho −3° em low_front→prone (port-29/30).

Depois da correção (uma chamada por `drive()`, fora do laço), os
mesmos ramos medidos a 1x deram resultados diferentes — ver §1 e §2.
**Nenhuma conclusão da fase com o erro sobrevive sem re-medição a 1x.**
O commit `95513c9` (P1) carrega o erro: nele o feedforward é um no-op
(os dois ramos desligados) e só a rampa age. A correção é o commit
seguinte (P1-fix), que religa o joelho de chão a 1x e tira a chamada
do laço.

## 1. P1 — modelo de carga por perna

### 1.1 O que ficou

- **Rampa de carga (`floor_load_ramp`)**: o `weight_assist` (força
  vertical na pelve) some só com o corpo assentado e deitado
  (`floor_pose`, `|trunk_up| < 0,5`, velocidade linear da pelve
  `< 0,5 m/s`, 0,15 s de quietude acumulada). Sobe em ~0,5 s.
  **Zera no ato** ao sair da pose de chão (`floor_pose` falso ou
  `|trunk_up| >= 0,5`): com decaimento lento o lift ficava
  parcialmente fora por ~0,65 s dentro da transição e a saída do
  prone assentava as pernas de outro jeito (BUBUROSTO 3 falhas,
  port-37; com o reset, 0 falhas, port-38).
- **Joelho de chão (1x)**: coxa + metade da pelve cada, projetado no
  eixo da dobradiça, gate canela ≤ 0,10 m, escalado pela rampa.
  Torque assentado 0,6–5,6 N.m. **Não** estica o joelho a 1x
  (low_front→prone fica em 93–105°, série port-47).
- **Assistente de joelho 0,22 (R2) mantido**: é hold de ângulo contra
  a mola (referência ~71° vs físico ~106°), não mecanismo de carga.
- **Ramo ereto (tronco/quadris) DESLIGADO**: a 1x, total 45
  falhas/corrida contra 40 (postural 6 → 10, buburosto 0 → 2,
  present 4 → 5; ganhos entrada 24 → 23, position 2 → 1).
  Os torques deslocam as alturas assentadas entre visitas e quebram
  a repetibilidade (limite 0,12 m). Ver §1.3.
- **Perna ereta (joelho/tornozelo com pé no chão) DESLIGADO**:
  medido a 16x (port-18) e mantido desligado — o agachamento do
  sandbox também não se sustenta, e o pé da ROSE não tem a inércia
  rotacional ×10 do sandbox (`FOOT_INERTIA_SCALE`, não portável sem
  tocar `make_segment`).

### 1.2 Medições (BUBUROSTO, prone)

| | ANTES (66a614c) | P1-final |
|---|---|---|
| Prone direto: pelve / tronco | 0,455 m / −0,255 | 0,411–0,422 m / −0,34 a −0,40 |
| Prone direto: joelho-art y | 0,047 / 0,051 | 0,026 / 0,033 |
| Prone direto: canela-centro y | 0,102 / 0,100 | 0,091 / 0,092 |
| Prone direto: canela-fundo y | 0,018 / 0,021 | −0,000 / 0,003 |
| chest_close→prone: pelve | 0,462 | 0,414 |
| low_front→prone: pelve / joelho | 0,469 / 103,8°/104,4° | 0,409 / 105,0°/93,5° |
| Suíte BUBUROSTO | 0 falhas | 0 falhas |

Gate da P1: joelhos a ~0 m em prone (fundo ~0, canela apoiada),
sem regressão na suíte da BUBUROSTO — **atendido**.

### 1.3 O que foi tentado e falhou (sem afrouxar critérios)

- Feedforward de joelho com metade do TRONCO (fórmula do kneel do
  sandbox): levanta a canela e estende o joelho além do reto. Em
  prone o tronco é horizontal e se apoia no peito/mãos, não passa
  pelo joelho. Trocado por metade da pelve.
- Torque de joelho sem projeção no eixo da dobradiça: a componente
  de rolamento abre a perna para o lado (x −0,35) e o braço cresce
  junto. Só o componente no eixo da dobradiça é carga do joelho.
- Rampa com quietude de todos os corpos: braços/mãos giram até
  33 rad/s mesmo assentados — a rampa nunca abria. Quietude medida
  só na velocidade linear da pelve.
- Gate de `reference_strength >= 0,99`: vazio em AUTOMATIC (fica
  sempre em 1,0; port-30 reproduziu port-29 byte a byte). Removido.
- Ramo ereto a 1x: regressão líquida (+5/corrida, §1.1). Fica fora.
- Mecanismo correto do sandbox para poses de contato
  (`_apply_contact_gravity_comp`, distribuição de carga virtual
  sobre os pontos de contato): **não portado** neste passo — é o
  próximo candidato se a rampa + joelho não bastarem no S25.

## 2. P2 — estratégia de quadril (XCoM + PI)

### 2.1 Medições ANTES (P1, `95513c9`)

- Rear direto (v3, BUBUROSTO): pelve assentada 0,8186 m; janela de
  600 q: min 0,8121 / max 0,9116 / média 0,8353, amp 0,0995,
  amp_x 0,0263, amp_z 0,0721, deriva líquida (0,0042, 0,0025),
  contato vaginal, spread 0,565 (port-40).
- Observação (Rosé, personagem padrão): ciclos 7 (0,145) e 8
  (0,138) falham; resto passa.
- XCoM geométrico (meio-tornozelo + 0,03 m à frente): erro estático
  ~0,05 m em rear (COM atrás da referência) e ~0,05 m na pose de
  boot (COM à frente) — **o offset estático depende da pose**.
  Com o limiar do sandbox (0,04 m) o quadril dispararia sempre e
  o integrador PI saturaria no teto de 0,25 rad. Por isso a P2 usa
  erro **corrigido pela linha de base da pose** (ver §2.2).
- Direção à frente: geométrica (pés → dedos), não `−pelvis.basis.z`:
  na BUBUROSTO `−basis.z` aponta para trás (−Z); `+basis.z` e os
  pés apontam +Z. Verificado em rear e boot (port-41/42/43).
- O arrasto da observação é a referência seguindo o jogador: o COM
  físico acompanha o COM-alvo (|errT| ~0,005 com desp 0,2 m), então
  o erro vs alvo não vê o arrasto — o erro tem de ser vs a âncora
  geométrica estática (tornozelos), não vs o alvo móvel.

### 2.2 O que foi implementado — e removido

A P2 foi implementada (`_apply_balance` em `active_body.gd`: XCoM
geométrico corrigido pela linha de base da pose, tilt PI KP 1,5 /
KI 2,0 teto 0,25 rad, quadril acima de 0,04 m até 0,6 rad, tornozelo
COP-limitado ganho 0,3), medida, e **removida** — não passou nos
gates. O código não ficou na árvore (revertido para `0917ab1`); o
que fica é esta medição.

### 2.3 Por que não passou

- **Rear piorou**: deriva líquida (0,0042, 0,0025) → (0,0322, −0,0817);
  amp 0,0995 → 0,1039; amp_x 0,0263 → 0,1186; amp_z 0,0721 → 0,1372;
  pelve assentada 0,8186 → 0,8090 m (port-57/61). O tilt, mesmo
  pequeno (0,03 rad), desloca o equilíbrio delicado do rear (peça
  acoplada); as transições liga/desliga do controle excitam a
  oscilação em vez de amortecê-la.
- **Observação não mudou**: ciclos 7 (0,145) e 8 (0,138) — idênticos
  à P1 (port-62). O quadril dispara (0,062 rad no ciclo 6) mas o
  arrasto continua.
- **O arrasto não é um problema de XCoM**: o COM físico acompanha
  o COM-alvo (|errT| ~0,005 com desp 0,2 m) — a referência segue o
  jogador e a mola arrasta o corpo junto. Não há erro XCoM para
  corrigir; o mecanismo certo é a referência não seguir o jogador
  (falha de fase, R3), não o balanço.
- **A linha de base é frágil**: o offset estático do erro XCoM
  (~0,05 m) depende da pose e a referência do rear tem um ciclo
  próprio (a ação adulta move a pelve ~0,10 m), então nenhuma trava
  de "pose assentada" segura: com dwells curtos a linha de base era
  capturada no offset da pose anterior (tilt saturado a 0,25 rad,
  port-51/54); com dwells de 1,0 s ela acerta (~0,01) mas o controle
  desliga no meio da excursão (a trava reseta no ciclo) e volta com
  a linha de base saltada.
- **O quadril quase não dispara em rear**: |err| 0,010–0,016
  assentado (limiar 0,04) — a oscilação é menor que o limiar, e o
  limiar não pode baixar sem disparar no ruído da linha de base.

Conclusão: a estratégia XCoM/PI/quadril do sandbox não transfere
para a ROSE como está. A deriva do rear e os ciclos 7–8 seguem
abertos, para decisão do usuário (candidatos: corrigir a referência
seguir o jogador na observação; investigar o driver da oscilação
lenta do rear em vez de amortecê-la por fora).

## 3. P3 — ajoelhar: NÃO portado

Decisão (ordem do usuário): não portar o `layout_offset` nem o
avanço por fim de interpolação. O ajoelhar fica fora do porte; a
S2 registrou a dependência de ordem como bug já corrigido lá, e a
integração na ROSE espera a correção do integrador no sandbox +
re-verificação 16× por par.

## 4. Correção de documentação (R3 §4)

`r3-logs/R3_IMPLEMENTATION.md` §4, linha 238: a célula "Rosé: flex
aceito? … SIM (pés=2, pelve 0,756, floor=false)" usa números
intermediários C1–C4. O final C6 é pelve_y=0,821, floor=true
(`r3-c6-chair-onlyV5-rose.log` linha 26, `R4S … pelve_y=0.821 …
floor=true … apoios=foot_l,foot_r`, flex aceito). Corrigida só a
tabela, sem reescrever o §4.
**Caveat**: o arquivo não é versionado no repositório (só
`docs/phase-2-2/` tem um subconjunto versionado) — a correção fica
no arquivo de trabalho; não há commit possível sem versionar o
arquivo, o que não foi feito.

## 5. Verificação

- Import exit 0, boot 300 quadros exit 0.
- Regressão completa das 13 suítes, 2 corridas, logs byte-idênticos
  (`port-logs/regression/`, `run_verify_p1.sh`, `SUMMARY.tsv`):

| Suíte | P1-fix run1 | P1-fix run2 | R3 (40) |
|---|---|---|---|
| piece_initial_entry_test | 24 | 24 | 24 |
| adult_present_test | 4 | 4 | 4 |
| adult_gameplay_test | 1 | 1 | 1 |
| adult_position_test | 2 | 2 | 2 |
| adult_underdesk_test | 0 | 0 | 0 |
| adult_oral_climax_test | 1 | 1 | 1 |
| presentation_position_test | 0 | 0 | 0 |
| stability_hotfix_test | 0 | 0 | 0 |
| stability_observation_test | 2 | 2 | 2 |
| vitality_test | 0 | 0 | 0 |
| postural_fidelity_test | 6 | 6 | 6 |
| surface_deprecation_test | 0 | 0 | 0 |
| buburosto_postural_fidelity_test | 0 | 0 | 0 |
| **Total** | **40** | **40** | **40** |

- Sondas em `~/workspace/rose-1.4.10/phase-2-2/port_probe_*.gd`
  (fora do checkout); logs em `port-logs/` (ver
  `PORT_PROBE_RESULTS.md`).

## 6. Limitações honestas e S25

- Tudo headless a 60 Hz; nada validado no Galaxy S25.
- O ganho 1,0 do feedforward foi medido a 60 Hz; dt variável no
  Android não foi testado.
- A oscilação lenta do rear (~0,10 m em ~200 q) persiste como
  fenômeno; a P2 mede se o balanço a amortece.
- Joelhos em prone: a canela-centro fica a ~0,09 m (o fundo toca
  ~0 m, mas o centro da canela não é o apoio) — D1 está na
  referência e no gate, mas a ancoragem de cadeia fechada continua
  trabalho futuro.
