# Validação 2.2 — fechamento da R7 (ROSE 1.4.10, BUBUROSTO)

- **Data:** 2026-12-07. **Branch:** `rose/buburosto-phase-2-2-refinement`.
  **HEAD:** `cc9f95c` (local e remoto conferidos — `git ls-remote origin
  rose/buburosto-phase-2-2-refinement` = `cc9f95c`).
  **Baseline:** `5802b16a` (candidato 2.1.2).
- **Motor:** Godot 4.7.2 headless, `--fixed-fps 60`, um processo por vez,
  HOME limpo por corrida, sem `--quit-after`.
- **Veredito: R7 FECHADA.** Regressão **12/12 por corrida** (as mesmas 12
  falhas de baseline conhecido, nenhuma falha nova); portão **G5 PASSA**
  (média 32,53 mm ≤ 42 mm); portão **G6 PASSA** (máx. 139,5 µs < 160 µs);
  ZIP do candidato produzido e importado com sucesso. **Sem validação no
  S25** — headless não é aprovação no aparelho.

## 1. O que a R7 contém

A R7 é o fechamento da Fase 2.2: R6 partes 1–5 + driver de dent por lado +
N5 itens 1–3. O intervalo `5802b16a..cc9f95c` tem 79 commits e carrega
também os itens da Fase 2.2 que pousaram sobre a baseline antes da R6
parte 1 (R1 Surface depreciada, R4 entrada, R5 contato compartilhado +
CCD, sweep de medição 2026-12-05).

| Item | HEAD / commits | O que entrega |
|---|---|---|
| R6 parte 1 | `c49bc13` | Prone re-mirado 35,6°→**5,4°**; D2 alinhamento da boca, entrada 2→**0**; N3 variante `chair_lean`; N2 corte (close frontal); G7 separação dent/envelope |
| R6 parte 2 | `ae6a111` | Re-mira rear **6,3°** / chair **5,5°** / stand_lean **6,1°**; N3 parcial; trava de plantio do pé portada (default OFF) |
| R6 parte 3 | `c20dfa2` | N3 limite de inclinação da pelve 28°→58°; driver do hotfix isolado; mecanismo da trava isolado (chair fora do engajamento); `rear` na suíte postural da BUBUROSTO |
| R6 parte 4 | `7a2c4e9` | Métrica do hotfix max/média; singularidade `approach` da trava corrigida; geometria do `rear` (pelve y 0,44–0,56 m, tronco 28–35°) |
| R6 parte 5 | `d8074ed` | Inversão da entrada corrigida (3→**0**); gaps de posição corrigidos (5→2); G5 passa a ser a média de 4 corridas ≤ 42 mm |
| Driver de dent por lado (N5 item 1) | `102397e` | 6 morphs por lado autorados no import + driver analítico de pressão por lado; separação por lado exata; fix G7 no envelope |
| N5 item 2 | `c06fa03` (+ `c185a78` gate D4) | Mão dela como seguidora de alvo + poses; ids estáveis por lado; grip oral de uma mão (L do jogo, curl 0,82); driver da mão atrás de `dent_enabled` |
| N5 item 3 | `cc9f95c` | Mãos flutuantes do parceiro (`partner_hands` default off, ids −50/−51) para o titjob V11 (`chest_close`) e o prone V4 |

Verificação independente por item: R6 parte 5 VERIFICADO, item 1
VERIFICADO, item 2 VERIFICADO, item 3 VERIFICADO COM RESSALVAS
(ver `r6-logs/verify/`, `per-side-dent-driver/`,
`n5-hand-follower/`, `n5-floating-hands/verify/`). Regras da casa
seguidas em todos: só o pedido; sem alterar `cloth/xpbd.gd`,
colisores de `make_segment` nem estrutura de corpos/juntas; sem
chamar `_lift_pelvis`, `_lean_along`, `_lean_chest`, `_open_thighs`;
nenhum teste afrouxado.

## 2. Regressão — 12/12 por corrida

- **Runner:** `r7-logs/run_regression_r7.sh` (cópia do
  `run_regression_n5fh.sh`, diretório e SUMMARY próprios, retomável).
  Logs `r7-logs/regression/R7-regr-*-run{1,2}.log` (contato run1..4);
  resumo `r7-logs/regression/SUMMARY_REGRESSION_R7.tsv`; progresso
  `r7-logs/regression-progress.log`. Trava off, `partner_hands` off
  (comportamento default).
- **Baseline:** N5 item 3 (`REGRESSION_N5_FLOATING_HANDS.md`, HEAD
  `cc9f95c`), **12/12 por corrida**.

| Suíte | run1 | run2 | Baseline item 3 | Δ |
|---|---|---|---|---|
| piece_initial_entry_test | 0 | 0 | 0 / 0 | 0 |
| adult_present_test | 1 | 1 | 1 / 1 | 0 |
| adult_gameplay_test | 1 | 1 | 1 / 1 | 0 |
| adult_position_test | 2 | 2 | 2 / 2 | 0 |
| adult_underdesk_test | 0 | 0 | 0 / 0 | 0 |
| adult_oral_climax_test | 0 | 0 | 0 / 0 | 0 |
| presentation_position_test | 0 | 0 | 0 / 0 | 0 |
| stability_hotfix_test | 2 | 2 | 2 / 2 | 0 |
| stability_observation_test | 2 | 2 | 2 / 2 | 0 |
| vitality_test | 0 | 0 | 0 / 0 | 0 |
| postural_fidelity_test (Rosé) | 4 | 4 | 4 / 4 | 0 |
| surface_deprecation_test | 0 | 0 | 0 / 0 | 0 |
| buburosto_postural_fidelity_test | 0 | 0 | 0 / 0 | 0 |
| piece_contact_test (×4 corridas) | 0 / 0 / 0 / 0 | — | 0 / 0 / 0 / 0 | 0 |
| **Total** | **12** | **12** | **12 / 12** | **0** |

As 12 falhas restantes por corrida são todas de baseline conhecido
(`present` 1, `gameplay` 1, `position` 2 antigas, `stability_hotfix`
2, `stability_observation` 2, `postural` Rosé 4). Nenhuma falha nova.

**Mais forte que a contagem:** os 26 logs das 13 suítes não-contato
são **byte-idênticos** aos do item 3 (`diff` vazio, run1 e run2). Nos
4 logs do contato, filtradas as variáveis conhecidas por corrida
(`pelve_amp`, `custo=`, `depth_amp`/`depth` e o aviso pré-existente
"Velocidade excepcional" + backtrace), o resto é **idêntico** ao item
3: `max_passo`/`pen` iguais em todas as poses (chair 0,5 mm;
low_front 3,6 mm; prone 5,7 mm; rear 2,2 mm; stand_lean 4,5 mm; oral
11,2 mm; pen 0,0 mm). O aviso "Velocidade excepcional" aparece 0×
(run1/run4), 2× (run2) e 1× (run3) — dentro da faixa do item 3
(0×/1×), transiente pré-existente. **0 `SCRIPT ERROR`** nos 30 logs.
A marginal da BUBUROSTO repete-se: `chest_close→stand_lean` dy
**0,117** (limiar 0,12) nas 2 corridas.

## 3. Portões G5 e G6

### G5 — média de 4 corridas ≤ 42 mm: PASSA

| corrida | pelve_amp (mm) |
|---|---|
| run1 | 35,2 |
| run2 | 35,2 |
| run3 | 31,9 |
| run4 | 27,8 |
| **média** | **32,53 → PASSA** |

(Item 3: 39,4/29,6/30,5/30,1, média 32,40. Parte 5: média 33,5.
O portão vive no runner não versionado — é a média do `pelve_amp`
das 4 corridas do contato.)

### G6 — custo do resolve da peça < 160 µs/tick: PASSA

`custo=` nos 4 logs do contato (n=24): **110,0–139,5 µs, todos
<160 µs**. (Item 3 impl.: 114,5–129,4 µs; item 3 verificador:
118,2–153,8 µs.) O máx. observado até aqui continua a ser o **153,8
µs** do verificador do item 3 (run3, `stand_lean`) — 6,2 µs abaixo do
portão. **A vigiar** nas próximas corridas; nenhuma ação neste
fechamento.

## 4. Caveats que valem

- **BUBUROSTO 0/0 é marginal:** dy 0,117 vs limiar 0,12 — 3 mm de
  margem (`chest_close→stand_lean`). O `rear`→`prone` segue sem fix
  robusto (plano: waypoint "pé atrás do corpo" no planejador).
- **Trava do pé desligada por padrão** (ligada piora o `rear`;
  penetração de 85,8 mm sentada-prona com a trava ligada).
- **Mãos a 100% de opacidade** (item 2) — mudança visual intencional,
  sem validação no S25.
- **Fade + recarregar NÃO confirmado no código** — `select_position`
  faz blend de câmera de 2,4 s, não fade de tela explícito; [A
  VERIFICAR] antes de implementar o menu.
- **A assimetria `chest_close` não se reproduz** (transiente de fase)
  — nunca citar como fato. Pressões são valores instantâneos
  oscilantes — comparar alvos/curvas.
- **Headless não é aprovação no aparelho.** Nada aqui é homologado
  até a validação no Galaxy S25.

## 5. Pacote — ZIP do candidato R7

- **Arquivo:**
  `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_cc9f95c.zip`
- **Tamanho:** 43.979.558 bytes (273 arquivos)
- **SHA-256:**
  `952109ad8d86006a0ffebf501736673167c5f9d82a03b18c30556e1e3548c90c`
- **Produzido por:** `DynamicInteraction/package_integration.py
  --ref cc9f95c` a partir do commit limpo (conteúdo via `git archive`
  na revisão — a árvore suja, só `.godot`/`.uid` não versionados, não
  entra). **Não enviado a lugar nenhum.**
- **Verificação do ZIP:** extraído em `/tmp/r7-zip-check`,
  `project.godot` na raiz, import `--import --quit` exit=0, 0
  "error" no log; o import da BUBUROSTO repete
  `queda_labio_mm -15.8` e `verts_boca 435`. Log em
  `r7-logs/zip-import.log`.
- **Este ZIP substitui o candidato 5802b16a** (2.1.2) como candidato
  para a validação no S25 — inclui tudo desde o 5802b16a.

## 6. Próximo passo

1. **Validação no S25 do candidato `cc9f95c`** (roteiro a adaptar do
   `S25_ROTEIRO_2_1_2.md`; o `S25_RESULTADO_2_1_2.md` do 5802b16a não
   foi preenchido e fica superseded por este candidato).
2. Consolidar a Fase 2 (incl. suíte postural própria da BUBUROSTO).
3. Só então a fase de features (magnitude do estímulo + escada de
   reações + marcadores P-5; fluido como estado do loop; menu +
   conversa; toon + reshape) e, depois, a Fase 3.
