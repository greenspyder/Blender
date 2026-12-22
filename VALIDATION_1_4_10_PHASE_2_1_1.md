> Estado: histórico (era 1.4.10, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE 1.4.10 — Fase 2.1.1: transições da BUBUROSTO

Estado: **parcial**. A cadeira deixa de ficar em pé sobre o banco quando vem do peito ou de bruços. A superfície deixa de estacionar perto de 0,35 m, salvo a volta `prone→surface`, que para 6 mm acima da faixa. O hotfix da BUBUROSTO continua em zero, com a pelve livre em 0,020 m. O olhar livre continua nas mesmas duas falhas. Sem capturas. Sem Galaxy S25. A Fase 3 não começou.

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/piece-initial-entry-1.4.10` |
| Commit-base | `877e0ce99357a1f0d095d89492062375682f76a2` |
| Fase 2.1 | [VALIDATION_1_4_10_PHASE_2_1.md](VALIDATION_1_4_10_PHASE_2_1.md) |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Aparelho | Samsung Galaxy S25 **não executou** |

## 1. O que a Fase 2.1 deixou aberto

Na Rosé, com o yaw de 90° já restaurado:

- `prone→chair` y 0,901 e `chest_close→chair` y 0,929, banco verdadeiro, corpo em pé.
- Superfície vinda de outra pose perto de 0,35 m (faixa até 0,28 m).
- `postural_fidelity_test` com 11 falhas. As seis entradas diretas apoiadas.
- `stability_observation_test` ciclos 7 e 8: 0,145 m e 0,138 m (limite 0,12 m).

A prioridade desta etapa é a BUBUROSTO. A Rosé só entra porque as suítes de postura e de olhar rodam nela por omissão. Não houve cópia de eixo nem de torque.

## 2. O que mudou

`gameplay/gameplay.gd`

- O banco esconde enquanto a pelve está acima de `seat_top + 0,36`, mesmo se uma coxa já o tocou. O toque com a pelve alta punha um joelho no batente (~177°) e segurava o corpo em pé. `seat_top` continua `chão + 0,55×perna`.
- De costas, o pitch depois do meio-giro passou de −12° para −8°. −12° deixava a referência da pelve em 0,281 m, 1 mm fora da faixa, e o corpo oscilava até ~0,35 m.

`rig/active/active_body.gd`

- No chão, canela e coxa recebem correção só no eixo livre já gravado (`axis_in_parent`), no máximo 0,22 do teto daquele segmento, e só se o erro passa de 0,20 rad. Fora do chão a parcela continua 0,16 no erro inteiro, e a flexão da cadeira continua 0,50 no eixo.
- O momento de tronco no chão amortece a 0,85 em vez de 0,34. O ganho 2,4 não mudou.

Não mudou: yaw de 90°, janela negada da dobradiça, `observation.rest()` em `core.skin`, âncoras, `make_segment`, pano.

## 3. O que foi medido e não ficou

0,36 do teto no eixo livre, no chão: `postural_fidelity_test` voltou a 11. Bruços vindo de pé ou da frontal baixa parava perto de 0,39 m. `low_front→chair` caía a y 0,399. Foi desfeito.

Subir o torque de extensão fora do chão já tinha levado o olhar a 18 falhas na Fase 2.1. Não foi repetido.

## 4. BUBUROSTO

Perna 0,846 m. Sonda curta, não a suíte de postura (essa suíte não troca de personagem).

| Volta | Resultado |
|---|---|
| `chest_close` | y 0,852, pés 2, base 3 |
| `chest_close→chair` | y 0,702, coxa no banco, pés 2, base 1, estado 1 |
| `prone` aos 500 quadros | y 0,405, tronco 0,04 — ainda descendo |
| essa pose → `chair` | y 0,685, pés 0, coxa no banco, base 1 |
| `stand_lean→surface` | y 0,153, tronco −0,17, pés 0, base 7 |

Não ficou em pé sobre o banco nem parada em 0,35 m na superfície.

`stability_hotfix_test`: pelve livre 0,020 m (limite 0,08; igual à Fase 2.1), peito 0,022 m (era 0,038 m), cabeça 0,024 m (era 0,021 m). `Estabilidade · 0`.

## 5. Postura na Rosé

`postural_fidelity_test`, 6 falhas. Entradas diretas, todas apoiadas: chair y 0,668 tronco 0,99 pés 0 banco sim; surface y 0,262 tronco −0,23; prone y 0,176 tronco 0,36 pés 2; chest_close y 0,878 pés 2; low_front y 0,629 pés 2; stand_lean y 0,864 pés 2.

Voltaram a sentar: `chest_close→chair` y 0,660; `prone→chair` y 0,744, banco verdadeiro. Superfície vinda da cadeira, do peito, da frontal baixa e de pé: y 0,249, 0,258, 0,260 e 0,228.

Falhas que restam:

- `chair→prone` não apoia; y 0,356, dy 0,179, dtronco 0,35
- `surface→low_front` dy 0,144, y 0,485
- `prone→surface` y 0,286 (limite < 0,28)
- `low_front→prone` y 0,227 (limite < 0,22)

## 6. Os 11 testes

Godot 4.7.2 headless, `--fixed-fps 60`, um processo, `HOME` limpo. Sem `--quit-after`. A postura é a corrida que fechou em 6. As outras dez foram repetidas no mesmo código, com o mesmo checksum dos dois arquivos.

| Teste | Fase 2.1 | Fase 2.1.1 |
|---|---|---|
| `piece_initial_entry_test` | FAIL 20 | FAIL 24 |
| `adult_present_test` | FAIL 4 | FAIL 4 |
| `adult_gameplay_test` | FAIL 1 | FAIL 1 |
| `adult_position_test` | FAIL 2 | FAIL 1 |
| `adult_underdesk_test` | PASS | PASS |
| `adult_oral_climax_test` | FAIL 1 | FAIL 1 |
| `presentation_position_test` | PASS | PASS |
| `stability_hotfix_test` | PASS | PASS |
| `stability_observation_test` | FAIL 2 | FAIL 2 |
| `vitality_test` | PASS | PASS |
| `postural_fidelity_test` | FAIL 11 | FAIL 6 |

Contagem: **4 PASS, 7 FAIL**. Igual à Fase 2.1 no número de suítes. A postura melhorou. A entrada da peça piorou.

`piece_initial_entry_test`: 24. `rear` 0,086, `chair` 0,082 e `stand_lean` 0,083 ainda nascem fora, mais os manuais que já falhavam. Uma corrida intermediária, com outro ganho no chão, chegou a 3; esse ganho não é o deste código e a postura dele não era a de 6 falhas. Não conta.

`adult_position_test`: 1 — “a base fica baixa no quadro, presa no quadril”. Saiu “o tip fica abaixo dos olhos”.

`adult_present_test`: 4, o mesmo conjunto da Fase 2.1 — entrega entre os seios, contato de seios, mira ao agarrar a haste presa, mira suavizada.

`adult_gameplay_test`: 1, seio esquerdo classificado como `breast_r`. `rest()` não voltou para `sk`.

`adult_oral_climax_test`: 1, “a boca abre com a profundidade”.

`stability_observation_test`: os mesmos ciclos 7 e 8, 0,145 m e 0,138 m. As outras voltas e o fecho passaram. Não é regressão desta etapa.

`stability_hotfix_test`: pelve livre 0,020 m, peito 0,022 m, cabeça 0,024 m, assentou no quadro 182. `Estabilidade · 0`.

`presentation_position_test`, `vitality_test`, `adult_underdesk_test`: 0.

## 7. Pendências

- `chair→prone` na Rosé ainda para em 0,356 m. 0,36 do teto no chão piorava as outras voltas de bruços; o próximo passo é a referência do bruços vinda da cadeira, não mais torque.
- `prone→surface` e `low_front→prone` faltam 6 mm e 7 mm para a faixa.
- `surface→low_front` para em 0,485 m, 14 cm abaixo da visita direta.
- Os dois ciclos de olhar. A causa provável continua o passeio livre da pelve, não estas transições. Aumentar extensão já foi medido como pior.
- `piece_initial_entry_test` voltou a 24. A pose física mudou o encaixe. Não é motivo para devolver `rest()` a `sk`.
- Seio esquerdo, boca com a profundidade, e a base presa no quadril. Fora desta etapa.
- Capturas e qualquer número no Galaxy S25.

A Fase 3 não começa com este relatório.
