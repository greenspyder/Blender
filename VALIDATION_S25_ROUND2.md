# Validação S25 — rodada de correção 2 (ROSE 1.4.10, BUBUROSTO)

- **Data:** 2026-12-07. **Branch:** `rose/buburosto-phase-2-2-refinement`.
  **HEAD:** `098a8c1` (local; remoto conferido — `git ls-remote origin
  rose/buburosto-phase-2-2-refinement` = `cc9f95c`, **sem push**).
  **Base:** `6b8bff1` (programa de correção, VALIDATION_S25_FEEDBACK.md).
- **Motor:** Godot 4.7.2 headless, `--fixed-fps 60`, um processo por vez,
  HOME limpo por corrida, sem `--quit-after`.
- **Veredito: PROGRAMA NÃO FECHADO.** Regressão **13 falhas não-G6**
  (baseline R7: 12; +1 líquido: +6 acima da baseline, −5 melhorias) —
  o total efetivo alegado pelo implementador **confirma-se exatamente**
  nesta passada independente, suíte a suíte e título a título. O portão
  **12/12 NÃO foi atingido**: restam 4 falhas da rear após transição,
  2 fora do escopo e 7 conhecidas da baseline R7. **Além disso, o G6
  estourou na minha passada** (`piece_contact` 6 falhas de relógio,
  máx. 566,2 µs) — total bruto desta verificação: **19**. Todos os
  itens da rodada 2 (AUTO ACAO, rest R, atribuição, arraste, higiene,
  sincronização) estão **verificados**. **Sem validação no S25** —
  headless não é aprovação no aparelho.

Verificação independente do relatório do implementador
(`s25-feedback/round2/S25_ROUND2_FINAL.md`): cada item foi conferido no
código (diff por commit) e re-medido. Os números abaixo são os medidos
nesta verificação, no HEAD final `098a8c1`. Onde o número do
implementador não se reproduz, está marcado.

## 1. Veredito por item

| Item | Commit | Veredito | Resumo |
|---|---|---|---|
| 1. AUTO ACAO | `d664c7c` | **VERIFICADO** | Re-selecionar a pose corrente no meio do fade chama `_apply_position` (re-attach + `clear_pose_residual`). AUTO ACAO chair 0,048/true/3,28 (exato); `piece_initial_entry` 0 falhas; `s25_fade` 14/14. O ajuste de sincronização é legítimo (ver §2). |
| 2. Rest R na oral | `bd32d67` | **VERIFICADO** | `hand_points()` oral retorna exatamente 1 mão (grip L id −40) na oral e na low_front; `s25_presentation` 0 falhas. |
| 3. Atribuição CC BY 4.0 | `f41f1bd` | **VERIFICADO** | Exceção estreita no empacotador; `assets/hands/CREDITS.md` **dentro do ZIP**, único `.md` além do `LEIA_PRIMEIRO.md`. |
| 4. "Arrastar move a peça" | `bd0e698` | **VERIFICADO, COM RESSALVA DE NÚMERO** | Sonda independente: tip **186,8 mm** ao fim do arraste (barra 15 mm), 1º passo 7,0 mm sem salto; `adult_present` 3→2. Os valores exatos alegados (8,7/17,7/155,3 mm) **não se reproduzem** — o arraste varia de corrida a corrida. |
| 5. Higiene | `e2c6e81` | **VERIFICADO** | Asserção duplicada removida; rótulo da barra dos braços corrigido (só texto, barra −250 mm intacta); barra de 40 mm para o **delta** do tip — `chest_close` repouso 95,7 mm, delta 0,2 mm, 0 falhas. Barra justificada, não afrouxamento (ver §6). |
| 6. Sincronização de dois testes | `098a8c1` | **VERIFICADO** | `presentation_position` e `adult_underdesk` sincronizados à decisão de uma mão — sincronização legítima, não afrouxamento (ver §7). Ambos 0 falhas **nesta passada completa**, não só na re-verificação individual. |
| 7. Regressão | — | **13 (não-G6) / 19 (bruto)** | Portão 12/12 **não atingido**. Ver §8. |
| 8. G5 / G6 | — | **G5 VERIFICADO; G6 NÃO** | G5 média **9,8 mm** confirmada nos logs do implementador; G6 falha em 1 de 4 corridas dele (164,6 µs) e na minha passada (566,2 µs). Ver §9. |
| 9. ZIP | — | **VERIFICADO** | SHA-256 recomputado **idêntico ao alegado**; 49.872.069 bytes, 278 arquivos; import exit=0, 0 "error"; BUBUROSTO repete `queda_labio_mm -15.8` e `verts_boca 435`. Ver §10. |

## 2. Item 1 — AUTO ACAO (VERIFICADO)

- **Código conferido:** `gameplay.gd:223-231` — o ramo de cancelamento
  do fade (re-selecionar a pose corrente) agora chama
  `_apply_position(next)` **antes** do ajuste de fase, portanto em
  todas as fases do fade (1, 2 e 3). `_apply_position` re-anexa a peça
  (`if adult.state != ATTACHED: reattach()`) e roda
  `clear_pose_residual`. O caminho sem fade já re-aplicava a pose.
- **Re-medição** (`piece_initial_entry_test`, 0 falhas, nesta
  verificação e na regressão): AUTO ACAO chair **depth 0,048,
  real=true, sat=3,28** — exato ao alegado (era −0,053/false/0,0 na
  rodada 1); AUTO ORAL inalterado (**0,042 / 5,62**). `s25_fade_test`
  **14/14** (14 linhas PASS, 0 falhas).
- **O ajuste de sincronização é legítimo, não afrouxamento.** O
  `satisfaction=0.` da oral passou a ser zerado **depois** da troca de
  pose (`wait_pose` + `occupy(6)`), e não antes. A evidência está no
  próprio log do implementador: a primeira corrida
  (`r2-item1-piece_initial_entry.log`) falhou exatamente nesse check
  ("oral começa fora e sem satisfação") **com o AUTO ACAO já passando**
  — o resíduo medido era da chair (~3,5 de satisfação rendendo durante
  o fade-out, quando a chair inserida ainda estava ativa), não da
  oral. A barra não mudou: a oral continua tendo de começar fora
  (`not _real_contact`, ainda asserido) e com satisfação zero, e a
  contagem da autonomia depois (sat>0,5 em 280 ticks) é inalterada.
  O que mudou foi o ponto de medição — "início da oral" passa a ser
  medido depois que a oral de fato começa. Ressalva: com o reset
  depois da troca, um eventual vazamento de satisfação da chair para
  a oral deixaria de ser capturado por este check — é o custo da
  correção, e está documentado aqui.

## 3. Item 2 — rest R na oral (VERIFICADO)

- **Código conferido:** `hand_points()` (`adult_interaction.gd`,
  contato=="oral") — o laço `for side in [-1., 1.]` foi substituído
  por um único append do lado −1 (grip L): `rest` a −0,030 m,
  `grip` a +0,088 m à frente, `curl` lerp 0,42→0,82 com `wrap`. O
  rest R (id −41, curl 0,30) não é mais retornado. A low_front cai
  no mesmo ramo e fica só com o grip L, como decidido.
- **Re-medição** (`s25_presentation_test`, 0 falhas): oral
  `hand_points().size()` **1, grip L: true**; low_front idem.
  O grip L (a mão dela, V7) continua; o rest R sumiu das duas poses.
  O defeito apontado pelo dono na rodada 1 — duas mãos na peça na
  captura oral — **está corrigido** neste HEAD.

## 4. Item 3 — atribuição CC BY 4.0 (VERIFICADO)

- **Código conferido:** `package_integration.py` — `LICENSED_ATTRIBUTION
  = {"assets/hands/CREDITS.md"}`; o filtro de `.md` agora exclui
  tudo **exceto** esse caminho (`str(relative) not in
  LICENSED_ATTRIBUTION`). Exceção estreita: um único caminho, não
  uma classe de arquivos.
- **Verificação no ZIP:** `assets/hands/` contém `CREDITS.md`,
  `hands_vr.fbx`, `hands_vr_base_color.png` (+ `.import`). Os únicos
  `.md` do pacote são `assets/hands/CREDITS.md` e o
  `LEIA_PRIMEIRO.md` gerado — conferido com `unzip -l` (278
  arquivos). O conteúdo é a atribuição completa (PolyOne Studio,
  "Free Pack - VR Hands (Rigged)", CC BY 4.0, URL do Sketchfab).
  A ressalva de licença da rodada 1 **está resolvida**.

## 5. Item 4 — "arrastar move a peça" (VERIFICADO, COM RESSALVA DE NÚMERO)

- **Código conferido:** `begin_grab` registra `grip_free_origin =
  tip.global_position` (`bd0e698`); `_grip_goal`, quando nenhuma
  zona está a menos de 0,16 m (`kind==""`) e a peça está solta
  **agarrada** (`grip_active`), usa como meta `grip_free_origin +
  camera.global_basis * (grip_local * local_scale)` — sem salto
  inicial. Sem agarrar, retorna sem meta: a peça apenas apresentada
  continua parada. O caminho com zona próxima não mudou.
- **Re-medição** (sonda independente `r2v-probe-drag.log`, réplica
  exata do trecho de arraste de `adult_present_test.gd`, 14 passos):
  tip **7,0 mm** no 1º passo, **31,7 mm** no 2º, **186,8 mm** ao fim
  do arraste (barra 15 mm), estado DETACHED. O arraste move a peça
  e não há salto inicial — o fix está confirmado.
- **Ressalva: os valores exatos do implementador não se reproduzem.**
  Ele alega 8,7 / 17,7 / **155,3 mm**; medi 7,0 / 31,7 / **186,8 mm**.
  Não há log de sonda do arraste salvo pelo implementador (o número
  só existe no relatório dele), então não dá para conferir o método
  dele — mas a divergência é coerente com variância de corrida: o
  arraste é física em tempo real sobre um corpo que oscila, e o
  próprio teste só barra 15 mm. O número 155,3 mm não é um valor
  estável; o que é estável é "move muito acima da barra". O
  `adult_present_test` confirma: **3 → 2 falhas** (restam "a peça é
  entregue entre os seios" e "há contato de seios na apresentação").

## 6. Item 5 — higiene (VERIFICADO)

- **(a) Asserção duplicada:** removida a segunda ocorrência idêntica
  de "cadeira após transição ainda espera fora antes da ação"
  (`piece_initial_entry_test.gd`) — uma ocorrência restante, conferida
  no diff. Se um dia reprovar, contará uma vez.
- **(b) Rótulo da barra dos braços:** só texto — "acima da altura do
  joelho" → "levantadas, não penduradas". A barra **−250 mm não
  mudou** (o `check` é idêntico). `s25_arms_test` 0 falhas na
  regressão desta verificação.
- **(c) Barra do deslocamento lateral do tip — JUSTIFICADA, não
  afrouxamento.** O teste agora mede `lat_repouso` antes do arraste
  e barra o **delta** (40 mm = teto das demais poses 25,8 mm +
  margem). Re-medição (`s25_piece_lateral_test`, 0 falhas):
  `chest_close` **lat_max 95,7 mm, lat_repouso 95,7 mm,
  lat_delta_max 0,2 mm** — exato ao log do implementador. O lateral
  absoluto de 95,7 mm existe **antes de qualquer arraste** (repouso
  = máximo) e o arraste o move 0,2 mm: ele é geometria estática da
  estação (o alvo é o meio dos seios), não deslocamento causado pelo
  arraste. Barrar o absoluto mediria a estação, não o gesto — e
  reprovaria um arraste que não move o tip. Deltas medidos nas
  demais poses: 0,0–9,1 mm, todos abaixo dos 40 mm. Nenhum fix de
  código foi necessário no caminho do arraste. Duas notas: (i) o
  relatório do implementador escreve "repouso 94,9 mm" num trecho,
  mas o log dele e a minha medição dizem **95,7 mm** — inconsistência
  de texto no relatório, não no código; (ii) o lateral absoluto do
  `chest_close` continua sem barra como propriedade da estação — é
  a mesma geometria que aparece na falha aberta "a peça é entregue
  entre os seios" (0,209 m), que segue fora do escopo.

## 7. Item 6 — sincronização de dois testes (VERIFICADO)

- **`presentation_position_test:69`:** na zona oral (low_front)
  espera 1 mão; nas demais, 2. **`adult_underdesk_test:84`:**
  espera 1 mão à haste (a dela, L). Ambas as mudanças codificam a
  decisão do dono (uma mão na oral, V7) — e só ela.
- **Não é afrouxamento:** os checks que discriminam o comportamento
  continuam valendo. No underdesk, o teste de alcance
  (`grip_reach > rest_reach + .04`, a mão avança no eixo ao segurar)
  segue asserido e passa; na apresentação, os checks por pose
  (base, zona, olhar) seguem intactos e as demais zonas seguem
  exigindo 2 mãos. Nenhuma barra numérica foi movida e nenhum
  comportamento deixou de ser verificado — só a contagem de mãos na
  zona oral, que o código mudou por decisão.
- **Reforço desta verificação:** a passada do implementador rodou
  **antes** do commit de sincronização (por isso marcou 1+1 e
  re-verificou os dois individualmente). A minha passada completa
  rodou **no HEAD final, com a sincronização incluída**, e ambos os
  testes dão **0 falhas na passada** — o "total efetivo 13" é o que
  a árvore final mede de fato, não uma soma de corridas separadas.

## 8. Regressão — 13 não-G6 (19 bruto), baseline R7: 12

- **Runner:** `s25-feedback/round2/verify/run_regression_verify.sh`
  (cópia da lógica do verificador da rodada 1, diretório e SUMMARY
  próprios). Logs `verify/logs/regression/r2v-regr-*.log`; resumo
  `verify/logs/regression/SUMMARY_REGRESSION_S25_ROUND2_VERIFY.tsv`.
  Trava off, `partner_hands` ON (default atual). **Uma passada, 22
  suítes.** **0 `SCRIPT ERROR`** nos 22 logs. Os avisos "Velocidade
  excepcional" repetem-se com as **mesmas contagens** do implementador
  e da rodada 1 (ex.: underdesk 14, lateral 14, tremor 14, surface 10)
  — transiente pré-existente, determinístico.

| Suíte | esta verificação | Implementador (efetivo) | Baseline R7 | Δ vs R7 |
|---|---|---|---|---|
| piece_initial_entry_test | **0** | 0 | 0 | 0 |
| adult_present_test | **2** | 2 | 1 | +1 (fora do escopo) |
| adult_gameplay_test | 1 | 1 | 1 | 0 |
| adult_position_test | **3** | 3 | 2 | +1 (fora do escopo) |
| adult_underdesk_test | **0** | 0* | 0 | 0 |
| adult_oral_climax_test | 0 | 0 | 0 | 0 |
| presentation_position_test | **0** | 0* | 0 | 0 |
| stability_hotfix_test | **0** | 0 | 2 | −2 |
| stability_observation_test | **0** | 0 | 2 | −2 |
| vitality_test | 0 | 0 | 0 | 0 |
| postural_fidelity_test (Rosé) | **3** | 3 | 4 | −1 |
| surface_deprecation_test | 0 | 0 | 0 | 0 |
| buburosto_postural_fidelity_test | **4** | 4 | 0 | **+4** |
| piece_contact_test | **6 (G6)** | 0 | 0 | ver §9 |
| s25_piece_lateral_test | 0 | 0 | — | — |
| s25_tremor_test | 0 | 0 | — | — |
| s25_arms_test | 0 | 0 | — | — |
| s25_prone_head_test | 0 | 0 | — | — |
| s25_camera_test | 0 | 0 | — | — |
| s25_fade_test | 0 | 0 | — | — |
| s25_presentation_test | 0 | 0 | — | — |
| s25_partner_hands_test | 0 | 0 | — | — |
| **Total** | **19 (13 sem G6)** | **15 (13*)** | **12** | **+1 (+7 bruto)** |

\* O implementador marcou 1+1 nessas duas suítes na passada dele
(pré-sincronização) e re-verificou individualmente em 0; na minha
passada, no HEAD final, ambas já dão 0.

  Contagem: 12 (R7) − 5 melhorias (`stability_hotfix` 2,
  `stability_observation` 2, `postural_fidelity` 1) + 6 acima da
  baseline (2 fora do escopo + 4 da rear) = **13**. O portão 12/12
  **não foi atingido** — falta 1 falha líquida, e as 4 da rear são o
  bloqueio.

### Falhas restantes (títulos exatos, conferidos nos logs)

- **adult_present 2:** "a peça é entregue entre os seios" (fora do
  escopo, lateral **0,209 m** vs 0,1125 — re-medido, exato);
  "há contato de seios na apresentação" (baseline R7).
- **adult_position 3:** "o peito respira no oral" (fora do escopo,
  respiração por morph); "o tip fica abaixo dos olhos"; "a base fica
  baixa no quadro, presa no quadril" (baseline R7).
- **adult_gameplay 1:** "toque alcança o seio esquerdo" (baseline R7).
- **postural_fidelity (Rosé) 3:** "chair depois de low_front repete a
  altura (0,143)"; "prone apoia depois de low_front"; "chair depois de
  stand_lean repete o tronco (0,38)" (baseline 4, melhoria preservada).
- **buburosto_postural_fidelity 4:** "rear apoia depois de chair";
  "rear apoia depois de low_front"; "rear depois de low_front repete
  o tronco (0,29)"; "low_front depois de rear repete a altura
  (0,212)" — idênticas às da rodada 1 (ver §11).
- **piece_contact 6 (só G6, relógio):** "chair G6 custo 566,2
  us/tick", "low_front G6 custo 216,6 us/tick", "prone G6 custo
  164,0 us/tick", "rear G6 custo 208,2 us/tick", "stand_lean G6
  custo 165,2 us/tick", "oral G6 custo 170,4 us/tick" (ver §9).

## 9. Portões G5 e G6

### G5 — RE-ESTABELECIDO: média 9,8 mm (≤ 42 mm) — CONFIRMADO

4 corridas do `piece_contact_test` nos logs do implementador
(`r2-g5-contact-{1..4}.log`): `pelve_amp` **12,2 / 5,2 / 10,9 /
10,9 mm**; média (12,2+5,2+10,9+10,9)/4 = **9,8 mm**. Os 4 logs
estão completos e conferem. A minha corrida única do contato
marcou `pelve_amp` **13,1 mm** (consistente com a média; uma
corrida não faz média de 4). Nota: o implementador relata que a
corrida 3 foi interrompida por um reinício do runtime e refeita —
o log parcial interrompido não está no disco, então o redo não é
conferível; os 4 logs válidos, porém, sustentam a média por si sós.

### G6 — NÃO re-estabelecido (marginal, e pior na minha passada)

Máx. `custo=` por corrida do implementador: **128,8 / 164,6 /
158,1 / 153,6 µs** — conferido nos 4 logs. O portão é máx. < 160 µs
e a **corrida 2 estourou** (o próprio `piece_contact_test` falhou
nela: "oral G6 custo 164.6 us/tick"). O código do resolve
(`_resolve_piece`, `ContactQuery`) **não foi tocado** nesta rodada
— é um portão de relógio no limite, não uma regressão de código.

**Na minha passada o G6 estourou mais:** `piece_contact` 6 falhas,
custo máx. por pose **566,2 / 216,6 / 164,0 / 208,2 / 165,2 /
170,4 µs**. As demais métricas da mesma corrida são idênticas às
do implementador (`max_passo`, `pelve_amp` 13,1 mm, dent 21,0 mm,
depth 0,041) — só o relógio mudou. E há causa ambiental medida:
durante a minha passada havia **outros processos Godot rodando em
paralelo nesta VM compartilhada** (um `xvfb-run` Godot e um Godot
do sandbox-ragdoll-d2), numa célula de 1,5 CPU compartilhada.
O valor 566,2 µs da chair está 4× fora da banda 118–165 µs vista
em todas as outras corridas — é pico de contenção, não custo do
resolve. Conclusão: o G6 falha como portão em **2 de 5 corridas
observadas** (a corrida 2 do implementador e a minha passada) — o
portão está no limite do relógio desta máquina, e uma corrida
isolada não o decide para nenhum dos lados. Não re-rodei o contato
para pescar um número melhor (regra de processo: regressão uma vez).

## 10. Pacote — ZIP do candidato `098a8c1` (VERIFICADO)

- **Arquivo:**
  `~/workspace/rose-1.4.10/phase-2-2/ROSE_1_4_10_Phase_2_2_Candidate_098a8c1.zip`
- **Tamanho:** 49.872.069 bytes (278 arquivos) — exato ao alegado.
- **SHA-256 (recomputado):**
  `735ea8a6f264fb06770a35e18ba5db521643a2f2cb33e0841a6f901d1a9c9b84`
  — **idêntico ao alegado**.
- **Produzido por:** `DynamicInteraction/package_integration.py --ref
  098a8c1` a partir do commit limpo. **Não enviado a lugar nenhum.
  Sem push.**
- **Verificação do ZIP (nesta verificação):** extraído em
  `/tmp/r2v-zip-check`, `project.godot` na raiz, import
  `--import --quit` **exit=0**, **0** "error" no log
  (`verify/logs/r2v-verify-zip-import.log`); o import da BUBUROSTO
  repete `queda_labio_mm -15.8` (1×) e `verts_boca 435` (1×);
  `assets/hands/CREDITS.md` presente (único `.md` além do
  `LEIA_PRIMEIRO.md` gerado); sem `tests`/`tools`/`tutorial`/
  `authoring`/`.godot`/`.py` no pacote.
- **Ressalva menor:** o log do implementador da cena principal
  (`round2/logs/r2-verify-zip-main-scene.log`) contém só o banner do
  Godot — não há evidência no log da corrida de 180 quadros alegada
  (exit=0, 0 `SCRIPT ERROR`). Não re-rodei a cena principal: o item
  não faz parte do escopo de verificação pedido aqui, e o import —
  que é o portão do pacote — passou.

## 11. Abertos — confirmados nos logs/medições do implementador

### Rear após transição (4 falhas) — ABERTA, causa medida

- **Diagnóstico medido (sonda `r2-item4a-probe-rear2.log`,
  conferida linha a linha):** na chair→rear o tronco fica em 1,0
  durante o fade e **cai devagar depois dele** (0,99→0,68 em ~450
  ticks) até flatline a **0,68** (banda 0,75–0,92), pelve 0,507 m;
  o torque de pelve/lombar/peito fica em **1,0 (saturado) durante
  toda a queda** (na chair assentada: 0,01–0,05). A rear direta
  "passa" (tronco 0,89) só porque o `settle()` do teste captura o
  tronco ainda em trânsito pela banda. A "low_front depois de rear"
  (dy 0,212) é consequência da mesma queda.
- **Retune de torque REFUTADO por medição (sonda
  `r2-item4a-probe-rear3.log`):** com Pelve/Coluna a 10× o cap
  (1130 / 790 N·m), o tronco **continua caindo** — mínimo **0,61**
  (pior que os 0,68 com cap) — e os pés vão assimétricos (pé R fica
  à frente, z ~0,06, enquanto o L vai a −0,46). A saturação é
  **sintoma**, não causa: o problema está na coordenação
  referência/apoio/pernas da transição para a rear. Braços e
  `adaptive_stance` já estavam descartados por medição na rodada 1.
- As 4 falhas são idênticas às da rodada 1, com os mesmos valores
  (tronco 0,29; dy 0,212) — nenhuma mudança nesta rodada.

### Fora do escopo (2 falhas) — CONFIRMADAS nesta verificação

- **"Peça entre os seios":** lateral **0,209 m** (vs 0,1125),
  re-medido no `adult_present_test` desta verificação (valor
  idêntico, 0,20935919880867).
- **"O peito respira no oral":** falha no `adult_position_test`
  desta verificação; respiração por morph é follow-up, fora do
  escopo desta rodada.

## 12. Caveats que valem

- **A regressão não é 12/12.** 13 falhas não-G6 (19 com o G6 da
  minha passada), com a rear após transição como bloqueio aberto.
- **O G6 é um portão de relógio no limite nesta máquina.** Falha em
  2 de 5 corridas observadas; o resolve não foi tocado; houve
  contenção de CPU medida durante a minha passada. Não é regressão
  de código, mas também não está re-estabelecido.
- **Os valores de arraste do implementador não se reproduzem
  exatamente** (186,8 mm medidos vs 155,3 mm alegados; 1º passo 7,0
  vs 8,7 mm) — o arraste varia de corrida a corrida; o fix (mover
  bem acima da barra de 15 mm, sem salto) está confirmado.
- **O relatório do implementador escreve "repouso 94,9 mm"** para o
  `chest_close` num trecho, mas o log dele e a minha medição dizem
  **95,7 mm** — inconsistência de texto, sem efeito no código.
- **O log da cena principal do ZIP não evidencia a corrida alegada**
  (só o banner) — o import, que é o portão do pacote, passou.
- **Torque saturado** em pelve/lombar/peito na oral, rear e prone
  (1,000) — a pose continua sendo mantida à força (rodada 1,
  confirmado nas sondas desta rodada).
- **Números do implementador que se reproduzem exatamente:** AUTO
  ACAO 0,048/3,28; AUTO ORAL 0,042/5,62; fade 14/14; 1 mão na oral
  e na low_front; lateral `chest_close` 95,7/0,2 mm; G5 9,8 mm;
  SHA-256 do ZIP; todos os títulos de falha da regressão.
- **Headless não é aprovação no aparelho.** Nada aqui é homologado
  até a validação no Galaxy S25.

## 13. O que ficou (para o dono)

1. **Rear após transição (4 falhas)** — causa medida (§11): o tronco
   cai devagar após o fade e estabiliza abaixo da banda com torque
   saturado; subir o cap 10× não segura o tronco e desestabiliza os
   pés. Fix próprio: investigação da coordenação
   referência/apoio/pernas da rear (não é retune de torque).
2. **"Peça entre os seios" (0,209 m)** — fora do escopo desta rodada.
3. **Respiração do peito por morph** — fora do escopo desta rodada.
4. **G6 marginal** — falha em 2 de 5 corridas observadas (máx.
   164,6 µs do implementador; 566,2 µs na minha passada, com
   contenção de CPU); o resolve não foi tocado; portão de relógio
   no limite.
5. **Banda postural do prone** — peito-no-chão (V4) precisa de tronco
   ≈ −0,77 (fora do escopo, como na rodada 1).
6. **Fluido** — fora deste programa; candidato a ajuda do Claude no
   sandbox (só o mecanismo genérico de jato).
7. **Torque saturado** em pelve/lombar/peito na oral, rear e prone
   (1,000) — a pose continua sendo mantida à força; o item 2 da
   rodada 1 tirou a oscilação, não o esforço.
8. **Cabeça no prone toca o chão**, mas o contato pisca; o peito segue
   a 0,18 m do chão (rodada 1, sem mudança aqui).
9. **Mãos a 17–23 cm dos alvos** (oral 167 mm, `chest_close` 225–227 mm)
   — passam na barra de 300 mm, mas não chegam aos alvos (rodada 1).

## 14. Arquivos desta verificação

- Relatório: `~/workspace/rose-1.4.10/phase-2-2/VALIDATION_S25_ROUND2.md`
  (este arquivo).
- Runner de regressão:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round2/verify/run_regression_verify.sh`
- Runner de re-medição:
  `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round2/verify/run_remeasure.sh`
- Logs: `~/workspace/rose-1.4.10/phase-2-2/s25-feedback/round2/verify/logs/`
  (`r2v-probe-drag.log`, `r2v-*.log`,
  `regression/r2v-regr-*.log`,
  `regression/SUMMARY_REGRESSION_S25_ROUND2_VERIFY.tsv`,
  `r2v-verify-zip-import.log`).
- Sonda de arraste (`/tmp/r2v_probe_drag.gd`, cópia temporária em
  `tests/`, **removida após o uso** — árvore conferida limpa,
  HEAD `098a8c1`, sem commit, sem push).
