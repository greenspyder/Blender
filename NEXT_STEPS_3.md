> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · NEXT_STEPS_3: Estratégia Mestre de Implementação

**Repositório:** `greenspyder/Blender` · **Branch atual:** `rose/piece-initial-entry-1.4.10` (`d5adc7e`, pós-`29853c4`) · **Motor:** Godot 4.7.2 (`gl_compatibility`) · **Personagem prioritária:** BUBUROSTO (`rig/buburosto.tres`; Rosé `rig121.glb` legada) · **Referência alvo:** Samsung Galaxy S25.

Este plano mestre cruza [CHECKPOINT.md](CHECKPOINT.md), [ARCHITECTURE.md](ARCHITECTURE.md), [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md), [VALIDATION.md](VALIDATION.md), [ROADMAP.md](ROADMAP.md), [NEXT_STEPS.md](NEXT_STEPS.md) e [next_steps_2.md](next_steps_2.md) sem repetir os diagnósticos detalhados já registrados neles.

---

## 1. Regras e Estratégia de Desenvolvimento

1. **Uma responsabilidade por branch:** nunca misturar física/ragdoll, geometria de contato, modos de apresentação e efeitos visuais no mesmo commit/branch.
2. **Ordem rígida de dependência:** não implementar efeitos visuais (`wetness`, suor, gotículas extras, olho ativo) nem calibrar ritmo de clímax antes de fechar:
   - a validação do baseline `29853c4` (Fase 0);
   - a estabilidade estrutural do ragdoll e juntas (Fase 2);
   - a ancoragem no quadril e a geometria de contato dos 3 modos (Fases 3 e 4).
3. **Sem refatoração ao redor:** preservar Active Body como única autoridade motora (`active_body.drive`), não alterar `cloth/xpbd.gd`, os colisores de `active_body.make_segment`, `EyeBone_*_A01` (sempre compor sobre `eye_rest`), a fundação facial `d8c1236`, nem o botão Adulto (`set_enabled`). Não chamar `_lift_pelvis`, `_lean_along`, `_lean_chest`, `_open_thighs`.
4. **Sem repetir diagnósticos nem abordagens descartadas:** não reabrir falhas descartadas de [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) (correção só de borda ou difusão têxtil, grips de levantamento, afrouxamento de asserções como `adult_position_test` traseira sem decisão de referencial).
5. **Regra de validação ([VALIDATION.md](VALIDATION.md)):** um processo Godot por vez em `DynamicInteraction/game` (sem `--quit-after 1` em `SceneTree`), comparar sempre baseline vs. candidata no mesmo gesto/relógio, manter `queda_labio_mm -15.8` / `verts_boca 435` no import e **nunca declarar aprovação Android sem execução pelo usuário no Galaxy S25**.

---

## 2. Mapa de Dependências entre Fases

```text
[Fase 0: Validação da fundação 1.4.10 + branch atual (29853c4)]
        │
        ▼
[Fase 1: Coerência de referenciais anatômicos, âncoras e testes]
        │
        ▼
[Fase 2: Estabilidade física/postural (juntas, Recovery, drive, rear, chair, floor)]
        │
        ▼
[Fase 3: Ancoragem ao quadril do jogador (sem prender na tela)]
        │
        ▼
[Fase 4: Unificação dos 3 modos (oral, vaginal, chest) + "Apresentar" + contato real]
        │
        ├──────────────────┬──────────────────┐
        ▼                  ▼                  ▼
[Fase 5: Mãos      [Fase 6: Wetness   [Fase 7: Clímax 25-45s +
 procedurais e      em DihSkin pós-    jiggle estendido +
 olhar ativo]       penetração]        háptica + suor leve]
 (paralelo F4+)     (paralelo F4+)     (paralelo F4+; final após F6)
        │                  │                  │
        └──────────────────┼──────────────────┘
                           ▼
        [Fase 8: Higiene, pacote ZIP e aceite no Galaxy S25]
```

### Paralelismo seguro vs. bloqueios reais
- **Estritamente sequenciais:** `Fase 0 → Fase 1 → Fase 2 → Fase 3 → Fase 4 → Fase 8`.
  - Ajustar peça/contato em `rear`/`chair` (Fases 3–4) antes de estabilizar o ragdoll (Fase 2) mascara bugs de postura.
  - Unificar `cycle_present()` e contatos `chest`/`vaginal` (Fase 4) antes da ancoragem ao quadril (Fase 3) duplica código de posicionamento.
- **Paralelizáveis após a Fase 4** (branches separadas a partir da ponta estabilizada da Fase 4):
  - **Fase 5** (Mãos procedurais + Olhar ativo `EyeBone_*_A01`).
  - **Fase 6** (`wetness` / `wet_depth` em `DihSkin` + gotículas/fios na retirada).
  - **Fase 7** (Ritmo de clímax 25–45 s + `_chest_jiggle` estendido + háptica + `roughness`/suor).
- **Fora do caminho crítico atual (pós-aceite ou escopo separado):** contato residual do vestuário 1.4.10 (`cloth/controller.gd` / `garment_profile.loose_contact`, pico `52,62 mm` na calça e queda da blusa, ver [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md)).

---

---

## 4. Definição das Fases

### Fase 0 — Validação da fundação 1.4.10 e do estado `29853c4`
- **Objetivo:** estabelecer o baseline real (testes + capturas PC) do que já foi commitado em `rose/piece-initial-entry-1.4.10` (`29853c4`) sobre a base `1.4.10`, sem alterar código.
- **Arquivos/funções envolvidos:** `DynamicInteraction/game/tests/` (`piece_initial_entry_test.gd`, `adult_present_test.gd`, `adult_gameplay_test.gd`, `adult_position_test.gd`, `adult_underdesk_test.gd`, `adult_oral_climax_test.gd`, `presentation_position_test.gd`, `stability_hotfix_test.gd`, `stability_observation_test.gd`, `vitality_test.gd`, `postural_fidelity_test.gd`, `posture_capture.gd`, `gameplay_visual_check.gd`), `assets/buburosto.glb`, `assets/dih.glb`.
- **Pré-requisitos:** árvore limpa de edições temporárias; um único processo Godot 4.7.2 por vez.
- **Implementação esperada:** nenhuma alteração de código; apenas execução sequencial dos testes, verificação do log de import da BUBUROSTO (`queda_labio_mm -15.8`, `verts_boca 435`), geração de capturas das 8 posições + `present("oral")` / `present("chest")` e registro dos números em [CHECKPOINT.md](CHECKPOINT.md).
- **Riscos de regressão:** confundir falha de referência em teste antigo (`g.sk`) com bug novo de jogo; misturar métricas da Rosé com BUBUROSTO.
- **Critérios objetivos de aceitação:** tabela completa de pass/fail de todas as 11 suítes e capturas salvas para `oral`, `rear`, `low_front`, `chair`, `prone`, `stand_lean`, `chest_close`, `surface` e visão livre, com regressão de `rig121.glb` conferida.
- **Testes necessários:** os 11 scripts listados acima + captura visual em `gl_compatibility`.
- **Condição para avançar:** baseline numérico e visual pós-`29853c4` documentado (qualquer falha remanescente separada entre bug de código vs. asserção antiga em `g.sk`).

### Fase 0 — medição em `9c4a1db` (não substitui o plano acima)

Executada sem alterar código. Relatório: [VALIDATION_1_4_10_PHASE_0.md](VALIDATION_1_4_10_PHASE_0.md).

- 6 PASS, 5 FAIL, 0 BLOCKED. FAIL: `piece_initial_entry_test` 18, `adult_present_test` 8, `adult_position_test` 4, `adult_oral_climax_test` 3, `postural_fidelity_test` 9.
- A asserção "a câmera fica atrás das nádegas" não falhou. O quadro de `rear` falha. O teste ainda lê `g.sk`.
- Capturas em `validation_1_4_10_phase_0/captures/reference_clean_userdata/`, `gl_compatibility`, llvmpipe. Sem S25.
- Fase 1 não iniciada.

---

### Fase 1 — Referenciais anatômicos, âncoras e coerência física
- **Objetivo:** eliminar leituras residuais no esqueleto numérico `sk` ou coordenadas legadas da Rosé em módulos físicos/visuais da BUBUROSTO e alinhar os testes ao referencial físico (`core.skin`).
- **Arquivos/funções envolvidos:**
  - `gameplay/observation.gd` (`rest()` — usa `game.sk` nas linhas `93`, `100-101`).
  - `gameplay/hip_contact.gd` (`begin()` — usa `Vector3(0.084*sign, 0.925, -0.133)` calibrado na Rosé, linha `18`).
  - `gameplay/adult_interaction.gd` (`BUBUROSTO_ANCHORS`, `_bone_frame`, `_bone_point`, `anchor`, `_model_basis`).
  - `tests/adult_position_test.gd`, `tests/presentation_position_test.gd`, `tests/hip_contact_gameplay_test.gd` (revisar leituras de `g.sk` / coordenadas Rosé e decidir explicitamente o referencial da câmera de `rear`).
- **Pré-requisitos:** Fase 0 concluída (para saber exatamente o que falhou por causa de `g.sk`).
- **Implementação esperada:** migrar `observation.rest()` para `core.skin`; medir na malha `Corpo`/`Quadril` da BUBUROSTO a zona de `hip_contact.begin()` mantendo compatibilidade com Rosé; validar coordenadas de `BUBUROSTO_ANCHORS` (`vaginal`, `breast_l/r`, `glute_l/r`) contra a malha em repouso/pose; atualizar testes que leem `g.sk` sem afrouxar critérios de câmera/posição.
- **Riscos de regressão:** quebrar `observation_test.gd` / `stability_observation_test.gd` / `hip_contact_gameplay_test.gd` ou desviar câmeras da Rosé legada (`rig121.glb`).
- **Critérios objetivos de aceitação:** toque unilateral e bilateral de nádega funcionando na BUBUROSTO (`hip_contact_gameplay_test`), zero deslocamento por `observation.rest()` entre `sk` e `core.skin`, e decisão fechada para a câmera traseira (`rear`).
- **Testes necessários:** `observation_test.gd`, `stability_observation_test.gd`, `hip_contact_gameplay_test.gd`, `adult_position_test.gd`, `presentation_position_test.gd`.
- **Condição para avançar:** 0 falhas nessas suítes (ou única pendência conhecida explicitamente documentada) e âncoras da BUBUROSTO confirmadas visualmente.

### Fase 1 — medição e implementação sobre `cc4c690`

O plano acima não foi reescrito. Relatório: [VALIDATION_1_4_10_PHASE_1.md](VALIDATION_1_4_10_PHASE_1.md).

- `observation.rest()` lê `core.skin`. No arranque o peito da Rosé diferia 98 mm de `sk`; 90 quadros depois, 184 mm. O alvo passa a ser recalculado na pele visível.
- `hip_contact.begin()` mantém o elipsoide da Rosé. Na `Body`, 33/35 vértices e 9,5 mm até o mais próximo. Em `Corpo`, `Butt_L` e `Butt_R` caem dentro do mesmo volume.
- `BUBUROSTO_ANCHORS.vaginal` era `(0, 0.315, -0.010)` e caía abaixo de `Quadril`. Passou a `(0, 0.111, 0)`, origem do osso `vag` no repouso de `root_x` dividida por `core.leg` 0,846. Glúteos e seios ficaram: erro de cerca de 3 cm, dentro do volume, lado `l` = −X.
- Referencial de `rear`: `adult.rear_horizontal()`, horizontal de (meio dos glúteos − vagina). Não é `sk.global_basis.z`. Na BUBUROSTO em pé os dois são opostos (produto −1). O limiar 0,25 não mudou e a asserção continuou passando.
- 11 testes: 5 PASS, 6 FAIL, 0 BLOCKED. `adult_position_test` 4→2. `adult_present_test` 8→5. `postural_fidelity_test` 9→8, com o conjunto de alturas trocado. `adult_gameplay_test` 0→1 (`breast_r` no lugar de `breast_l`). `adult_oral_climax_test` continua em 3, mas trocou escala do peito por encaixe oral. Capturas em `validation_1_4_10_phase_1/captures/`. Sem S25.
- Fase 2 medida à parte, parcial. A postura livre perdeu o puxão acidental para `sk`; isso não foi desfeito. Ver [VALIDATION_1_4_10_PHASE_2.md](VALIDATION_1_4_10_PHASE_2.md).

## 3. Pontos Não Confirmados no Estado Atual

Confirmar explicitamente antes de assumir como verdade:
1. **Baseline pós-`29853c4`:** os 11 testes e as capturas em `gl_compatibility` listados em [NEXT_STEPS.md](NEXT_STEPS.md) **não foram executados** após `29853c4` (não há medição atual das 4 falhas de `piece_initial_entry_test`, 5 de `adult_present_test`, 1 de `adult_gameplay_test` e 1 de `adult_position_test`).
2. **Desempenho e experiência no Samsung Galaxy S25:** `v1.4.10` (`dc66ecb`) e `rose/piece-initial-entry-1.4.10` **não têm nenhuma medição ou aceite no aparelho**.
3. **Referencial oficial da câmera traseira (`rear`):** aberto em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md) se vale `glute -> vaginal` (`sex_positions.want`) ou `+Z` do esqueleto (`adult_position_test.gd:145-147`). A Fase 1 fechou esta pergunta: vale `adult.rear_horizontal()` (horizontal de glúteos − vagina). O texto da pergunta permanece.

---

### Fase 2 — Estabilidade física e postural (`rear`, `chair`, pisos e motor)
- **Objetivo:** impedir colapso do ragdoll em `rear` e demais estações, corrigir o referencial do banco em `chair`, evitar falso disparo de `Recovery` e suavizar cortes bruscos de suporte em `active_body.drive()`.
- **Arquivos/funções envolvidos:**
  - `rig/buburosto.tres` (`lumbar_limit`, `chest_limit`, `pelvis_limit`), `rig/active/buburosto_muscles.tres` (`joint_axes_degrees`, `max_torque`).
  - `rig/active/active_body.gd` (`make_joint()`, `update_limits()`, `drive()` linha `263` `support_capacity`, `support_response.gd`).
  - `gameplay/gameplay.gd` (`observe_recovery()` linhas `333-380`, `adjust_reference()` linhas `505-532`, `place_pose_support()` linha `205`, `_raise_before_chair()` linhas `219-232`, `tick()` / `fit_floor_reference()` linhas `422-491`).
- **Pré-requisitos:** Fases 0 e 1 concluídas.
- **Implementação esperada:**
  1. Auditar frames locais de `Generic6DOFJoint3D` em `make_joint()` vs. `pose_reference.gd`, calibrando `joint_axes_degrees`, limites e torques da BUBUROSTO para suportar `rear` sem bater em batente.
  2. Blindar `observe_recovery()` contra poses intencionais quando `positions.active()` (sem desligar recuperação em quedas reais fora de estação).
  3. Suavizar transições de `support_capacity` em `active_body.drive()` (histerese/amortecimento contra perda instantânea de contato plantar).
  4. Corrigir `place_pose_support("chair")` para usar `core.skin` / `_model_basis()` em vez de `sk.global_basis.z`, e revisar cinemática estável de `rear`, `stand_lean`, `chest_close`, `low_front` e transições de `prone`/`surface` (respeitando que não há geometria de mesa, conforme [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md)).
- **Riscos de regressão:** instabilidade em queda livre (`fall_cycle_test.gd`), flutuação em `chair`/`prone`/`surface`, estouro de velocidade (`segment_fault_test.gd`) ou quebra da Rosé. **Proibido:** alterar `make_segment` sem defeito medido ou chamar `_lift_pelvis`/`_lean_*`.
- **Critérios objetivos de aceitação:** `rear` sustenta inclinação estável por ≥10 s sem `core.state == 4` e sem colapso; todas as 6 apresentações passam na entrada direta e em todas as transições (`src -> dst`) em `postural_fidelity_test.gd` sem flutuar; `stability_hotfix_test.gd` com 0 falhas.
- **Testes necessários:** `postural_fidelity_test.gd`, `stability_hotfix_test.gd`, `fall_cycle_test.gd`, `balance_test.gd`, `active_ragdoll_test.gd`, `support_response_test.gd`, `segment_fault_test.gd`, `postural_integration_test.gd`, `posture_capture.gd`.
- **Condição para avançar:** 0 falhas em `postural_fidelity_test.gd` e `stability_hotfix_test.gd` + capturas comprovando `rear` e `chair` apoiados.

### Fase 2 — medição sobre `9549e4a`

O plano acima não foi reescrito. Relatório: [VALIDATION_1_4_10_PHASE_2.md](VALIDATION_1_4_10_PHASE_2.md). Estado: parcial.

- Dobradiça da canela no X do nó (−4°…+116°). O yaw de 90° foi medido de novo e deixava a cadeira em pé (pelve 0,83–0,92 m). Não voltou.
- `support_scale` 6,5 / 4,5. Piso 0,82 só em pose de chão. Parcela 0,16 do torque nas pernas: sem ela a BUBUROSTO livre andava ~0,18 m; com ela, 0,018 m no hotfix.
- Banco no meio dos glúteos, posterior `rear_horizontal()`, não `sk.z`.
- `rear`: grip lateral das coxas desligado nessa estação; contato vaginal a 12% do peso. 720 quadros, dois pés, estado 1. Dobra rasa.
- Bruços +20° e superfície −12° em X, depois de `Rx(−90°)`. Entradas diretas apoiadas e troncos diferentes.
- 11 testes: 5 PASS, 6 FAIL. `postural_fidelity_test` 8→4. `adult_oral_climax_test` 3→1. `adult_present_test` 5→3. `stability_hotfix_test` 0. Pioraram `stability_observation_test` (16), `presentation_position_test` (1) e `piece_initial_entry_test` (24). `adult_gameplay_test` continua 1 (`breast_r`). Sem capturas novas. Sem S25.
- A cadeira física para cerca de 0,71 m; a referência fica em 0,484 m. Não está aceita como sentada completa.
- Fase 3 não iniciada. A condição de 0 falhas em postura e hotfix não foi atingida.

### Fase 2.1 — eixo da dobradiça sobre `e2b3f90`

O plano da Fase 2 não foi reescrito. Relatório: [VALIDATION_1_4_10_PHASE_2_1.md](VALIDATION_1_4_10_PHASE_2_1.md). Estado: parcial. A Fase 3 não começou.

- A dobradiça do Godot Physics gira no Z do nó. A Fase 2 tinha alinhado o X e a perna dobrava de lado. O yaw de 90° voltou: o Z vai para +X. Medido num par de corpos, sem o personagem, e no repouso da Rosé e da BUBUROSTO. Não houve cópia de torque nem de `joint_axes_degrees`.
- A janela da dobradiça voltou ao sinal negado (−116°…+4° na Rosé). É a janela em que a cadeira direta dobrou o joelho.
- O banco fica escondido enquanto a pelve passa de `seat_top + 0,36`. Com ele visível nessa altura, uma sonda ia a y 0,92 e joelhos ~165°. Sem ele, `stand_lean` → cadeira desceu a y 0,652, banco verdadeiro, joelhos 95°/103° (referência 66°).
- `stability_observation_test` 16→2 (0,145 m e 0,138 m; limite 0,12). `presentation_position_test` 1→0 (câmera de bruços y 0,333). `stability_hotfix_test` 0: pelve livre da BUBUROSTO 0,020 m, peito 0,038 m, cabeça 0,021 m, assentou no quadro 200. `postural_fidelity_test` 4→11. As seis entradas diretas continuam apoiadas; a cadeira direta ficou em y 0,670. A superfície vinda de outra pose para perto de 0,35 m. A cadeira vinda de bruços ou de perto do peito fica em pé sobre o banco.
- `piece_initial_entry_test` 24→20. `rear` 0,085, `chair` 0,082 e `stand_lean` 0,085 ainda nascem fora. `adult_gameplay_test` continua 1 (`breast_r`). `adult_oral_climax_test` continua 1. `adult_present_test` 3→4. `adult_position_test` continua 2.
- Sem capturas. Sem Galaxy S25. A fundação física não está pronta para a Fase 3.

### Fase 2.1.1 — transições da BUBUROSTO sobre `877e0ce`

O plano da Fase 2 não foi reescrito. Relatório: [VALIDATION_1_4_10_PHASE_2_1_1.md](VALIDATION_1_4_10_PHASE_2_1_1.md). Estado: parcial. A Fase 3 não começou.

- O yaw de 90° e a janela negada ficaram. A parcela de 0,16 no erro da perna, fora do chão, ficou. A pelve livre da BUBUROSTO continuou em 0,020 m.
- O banco não permanece visível só porque uma coxa o tocou com a pelve ainda acima de `seat_top + 0,36`. Esse toque deixava um joelho a ~177° e o corpo em pé sobre o assento.
- De costas, o acréscimo em X passou de −12° para −8°. No chão, o erro no eixo livre da perna recebe no máximo 0,22 do teto de cada personagem. O momento do tronco no chão amortece a 0,85, não a 0,34. 0,36 do teto foi medido e desfeito: o bruços vindo de pé parava perto de 0,39 m.
- Na Rosé, `postural_fidelity_test` 11→6. As seis entradas diretas seguem apoiadas. Cadeira vinda do peito y 0,660; vinda de bruços y 0,744. Superfície vinda de pé ou da cadeira fica em 0,23–0,26 m, não em 0,35 m. Ainda falham `chair→prone` (y 0,356), `prone→surface` (y 0,286), `low_front→prone` (y 0,227) e `surface→low_front` (dy 0,144).
- Na BUBUROSTO (perna 0,846 m): peito→cadeira y 0,702 com coxa no banco; bruços incompleto→cadeira y 0,685, pés 0; em pé→superfície y 0,153, tronco −0,17.
- `stability_observation_test` continua em 2 (0,145 m e 0,138 m). Subir o torque de extensão já tinha piorado esse teste na Fase 2.1. `stability_hotfix_test` 0: pelve livre 0,020 m, peito 0,022 m, cabeça 0,024 m. `piece_initial_entry_test` 20→24 (`rear` 0,086, `chair` 0,082, `stand_lean` 0,083 ainda fora). `adult_position_test` 2→1 (resta a base presa no quadril). `adult_present_test` continua em 4, o mesmo conjunto de seio e mira. Sem capturas. Sem Galaxy S25.

### Fase 2.2 — R1: Surface depreciada (decisão D5)

Decisão de produto (2026-12-04): a Surface está depreciada e fora da experiência jogável; o botão aparece desabilitado como "depreciada" no menu "Posição". Implementada na branch `rose/buburosto-phase-2-2-refinement` a partir de `5802b16a` (commits `797efa2`..`a7c107d`): flag `"deprecated":true` no registro, `list_playable()` com 8 posições, `list()` intacto com 9, guardas em `select()`, `select_position`, restauração de save e `save_preferences()`. Código, configurações, identificadores e histórico da Surface preservados; base 7 ("Deitada") intacta. Teste novo `surface_deprecation_test.gd` em 0. Regressão sem regressão de produto confirmada (entrada 24/24 igual ao baseline; `postural_fidelity_test` 8/6 com 5 poses — sequência alterada pela remoção, sem mudança de física). A Fase 3 não começou. Pendente: D1–D4.

### Fase 2.2 — R2: prone de bruços com apoio nos joelhos + suíte da BUBUROSTO (decisão D1)

Decisão de produto (2026-12-04): ela se apoia nos próprios joelhos (D1). Implementada na branch `rose/buburosto-phase-2-2-refinement` (commits `67e7ad2` C3, `5494378` C4, `e832a02` C5): flip do prone para barriga para baixo em rigs frente=+Z (a referência estava de costas na BUBUROSTO), referência de escora de joelhos (quadril −86°, joelho 108°, lombar +26°, peito +29°, braços 120° — só na BUBUROSTO; a Rosé fica idêntica), assistente de joelho de chão com gate na orientação do tronco, joelhos como apoio, memória de perna semeada no chão (o alvo de pé no chão por IK foi tentado em 3 variantes e revertido — o `solve_leg` não serve para pelve a ~90°), e suíte nova `buburosto_postural_fidelity_test.gd` com faixas medidas na BUBUROSTO (prone pelve 0,38–0,52 m, `chest_up < −0,40`), 0/0 em duas corridas e 8 falhas só no prone contra o comportamento antigo. Medições: prone direta pelve 0,453–0,474 m, tronco −0,25 a −0,39, joelho 102–112°, dois pés no chão. Verificação: import e boot exit 0; `stability_hotfix_test`, `presentation_position_test` e `surface_deprecation_test` 0/0; `postural_fidelity_test` (Rosé) 8/8 — mesma contagem da R1, distribuição mudada (direta de prone agora passa; repetições falham; prone da Rosé biestável); entrada da peça 21/21 (era 24 — as 3 orais sumiram; 1 falha nova, `ação cíclica aceita na cadeira`, para investigar). Limitações: joelhos pairam a ~0,10 m sem carregar peso; referência de joelho em ~73–84°; base 7 mede como bruços de verdade (rótulo possivelmente trocado, fora de escopo). A Fase 3 não começou. Próximas fases: R3 (rear, transições chão→em pé, câmera≠pose), R4 (low front, oral, alinhamento do rear), R5 (contato). D2–D4 decididas (D2: correção na peça, remover o puxar-o-corpo; D3: sistema compartilhado de contato + CCD/subpassos; D4: oral).

### Fase 2.2 — R3: rear, transições chão→em pé, câmera≠pose (2026-12-04)

Implementada na branch `rose/buburosto-phase-2-2-refinement`, HEAD `2def9ec`, 6 commits acima de `3f6f607`: `79ea699` (C1: corte do grip da pelve em rear, peso 0,12 → 0, D2), `376249b` (C2: guarda de origem na Recovery para saídas do chão, `stop_recovery` nunca restaura prior 4, saída de estado 4 assentado), `4aa852f` (C3: desacoplo dos guards `_viewing_free()` do estado attached — revertido na C5), `dc26593` (C4: limpeza de chão ao re-selecionar a cadeira + histerese do assento — ambas revertidas), `7eec4ae` (C5: reversão da C3), `2def9ec` (C6: reversão da quebra do latch de chão, da histerese, da suspensão do grip e da projeção do eixo de coxa). Escopo: só o específico da ROSE; ajoelhar/levantar, CCD e modelo de carga ficam fora (sandbox S2, não portar ainda). Medições: rear pelve 0,646–0,648 m → **0,812–0,819 m** (excursão lenta de ~0,10 m persiste — ciclo-limite intrínseco, driver aberto); prone→stand_lean `pelve_up` 0,747 (estado 4 travado) → **0,987**, `peito_up` 0,993, restarts 0; soltar o olho em rear não sobe mais a pelve (0,818 → 0,818 → 0,817); ação cíclica aceita na cadeira (Rosé V5): recusada → **aceita** (pés=2). Oscilação lenta: candidato do deadband de joelho **refutado** por sonda — não tocada. Arraste manual com sinal **invertido** medido (IN tira, OUT insere) — correção de modelo na R4 (C9). Bisseção C6: a histerese quebrou a observação e a quebra do latch quebrou o hotfix e a BUBUROSTO; o desacoplo foi inocentado. Regressão final 13 suítes × 2 (byte-idênticas por suíte): **40 falhas/corrida** (baseline R2: 39) — entrada 24, present 4, gameplay 1, position 2, oral_climax 1, hotfix 0, observation 2, postural 6, buburosto 0. Trade-off medido: o corte do grip de rear quebra o toque manual em oral (entrada 21 → 24; câmera oral olha para cima, `lens_up` 0,594 > `HIDE_UP` 0,52, pivot esconde, `_penis_hit` falha) — provado por restauração do peso R2 (×0,12 → entrada 21, lista idêntica à da R2); auto oral funciona. Correção na R4 (C9). Limites abertos: driver da oscilação lenta; Rosé pós-flex na cadeira; V1 prone→chair não completa em 100 q (gap do mecanismo de ajoelhar/levantar); soltar o olho fora de rear ainda desliga o grip (falta *hold* com alvo fixo). Sem validação no Galaxy S25. A Fase 3 não começou. Próximas fases: R4 (low front, oral, alinhamento do rear — inclui o toque oral e o modelo de arraste), R5 (contato).

### Porte S2 — P1 (carga por perna) e P2 (quadril) (2026-12-05)

Implementado na branch `rose/buburosto-phase-2-2-refinement`, sobre a R3 (`66a614c`): `95513c9` (P1: rampa de carga no chão) e `0917ab1` (P1-fix: correção do call-site do feedforward e joelho de chão a 1x). P1 fica: rampa (`floor_load_ramp` desliga o `weight_assist` só assentado e deitado, zera no ato ao sair da pose) + joelho de chão (coxa + metade da pelve, eixo da dobradiça, torque assentado 0,6–5,6 N.m) + assistente 0,22 como hold de ângulo. Medições: prone BUBUROSTO pelve 0,455 → **0,411 m**, canela-fundo 0,018/0,021 → **−0,000/0,003 m**; suíte BUBUROSTO 0/0. Achado: `_gravity_compensation()` estava dentro do laço de corpos de `drive()` — feedforward aplicado **16x por quadro**, o que invalida as primeiras medições da P1 (ramo ereto "travando o passeio" e joelho "esticando" eram o artefato); re-medido a 1x, o joelho funciona e o ramo ereto ainda regressa (+5/corrida) e fica desligado. P2 (XCoM + PI + quadril) implementada, medida e **removida**: rear piorou (deriva (0,0042, 0,0025) → (0,0322, −0,0817), amp_x 0,0263 → 0,1186) e a observação não mudou (ciclos 7/8: 0,145/0,138) — o erro XCoM tem offset estático dependente da pose, a referência do rear cicla, e o arrasto da observação é a referência seguindo o jogador (não há erro XCoM para corrigir). P3 (ajoelhar) não portado, por decisão. Regressão final 13 suítes × 2 (byte-idênticas por suíte): **40 falhas/corrida** (igual à R3). Sem validação no Galaxy S25. A Fase 3 não começou. Próximas fases: R4 (low front, oral, alinhamento do rear), R5 (contato com CCD); driver da oscilação lenta do rear e ciclos 7–8 da observação seguem abertos.


---

### Fase 2.2 · R6 parte 1 — concluída (HEAD `edfd5e7`); parte 2 concluída (HEAD `ee14240`)

A R6 parte 1 está concluída e medida (14/16 falhas/corrida contra 16 da R5 — excluindo o ruído de carga do G6, 12/corrida; relatórios em [phase-2-2/r6-logs/R6_IMPLEMENTATION.md](phase-2-2/r6-logs/R6_IMPLEMENTATION.md), [phase-2-2/r6-logs/R6_PROBE_RESULTS.md](phase-2-2/r6-logs/R6_PROBE_RESULTS.md) e [phase-2-2/r6-logs/REGRESSION_R6.md](phase-2-2/r6-logs/REGRESSION_R6.md)). Decisões de Lucas (2026-12-05): N1 backlog; N2 corte para close frontal; N3 variante de `chair`; N5 adiado (esperar o Claude); D2 restaurar o alinhamento de boca sem o puxão; G7 autorizado, arquitetura por conta de Muse. Feito: prone re-mirado (5,4°/5,2 mm); `_lean` bissectado (em rear estabiliza — sem corte); D2 restaurada (entry 2 → 0); `chair_lean` criada (parcial — ver abaixo); corte para close frontal em rear (ciclo 20 s, 4 s a partir de 9 s); G7 separado por construção (b). N1 backlog e N5 adiado continuam sem nada a fazer. A folha N1–N7/P-1–P-7 está completa (decisões de Lucas em 2026-12-05): N4 fora de escopo; N6 respondida pelos vídeos por pose; P-1 (b) permanência no pós-clímax; P-2 e P-3 ignorar por enquanto; P-4 (a) mostrar o jato (referência: arcos da V3); P-5 (a) sim; P-7 ignorar por enquanto; peça no clímax ignorar por enquanto. Sequência decidida: estilo toon priorizado após a R7; depois dele, o parceiro masculino visível.

A R6 parte 2 está concluída e medida (12 falhas/corrida nas 2 corridas, idêntico ao baseline da parte 1; relatórios em [phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md](phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md) e [phase-2-2/r6-logs/REGRESSION_R6_PART2.md](phase-2-2/r6-logs/REGRESSION_R6_PART2.md)). Feito: rear/chair/stand_lean re-mirados (6,3°/5,5°/6,1°, sem custo de entry, com portão `_is_buburosto()` — a Rosé fica byte-idêntica); mecanismo do custo do hotfix isolado (a causa é o peso 0,90, não a supressão; o seguimento oscila e o endpoint amostra a fase — sem fix no escopo); `chair_lean` com trava de deriva fortalecida e splay ±12° (joelhos ambos na borda traseira — mas a spec segue inalcançável sem mudar o limite da pelve de 28° para ~58°); trava de plantio do pé portada do sandbox S2d (limiares re-medidos, default desligado — com ela ligada há 2 regressões na BUBUROSTO, incluindo penetração de 85,8 mm na prone); G6 re-medido quieto (0 falhas; carregado 2/corrida — ruído de carga confirmado).

Itens que a R6 parte 2 deixa para a parte 3 / decisões (medidos, não hipóteses):
- N3: aceitar o parcial (ajoelhar limpo e estável, tronco ~39°) ou autorizar a mudança do limite de inclinação da pelve de 28° para ~58° (decisão do Lucas).
- Isolar o driver da elevação em `chest_close` e decidir se o gate por endpoint do hotfix é o instrumento certo (o +2 segue; passa/falha é sorte de fase).
- Isolar o mecanismo da penetração de 85,8 mm da trava de plantio na prone com a peça inserida antes de qualquer uso da trava (default segue desligado).
- Transição prone→chair (V1, espera o Claude — gap do ajoelhar/levantar) e mão ativa (N5, espera o Claude; depois da elevação com ajuda das mãos, a fila é o acoplamento da mão ao ragdoll).
- Validação no Galaxy S25 (nada da R6 é aprovação de aparelho) e comparação lado a lado com os vídeos de referência (a estimativa pós-R5 é 65–70%, não medição).

---

### Fase 3 — Ancoragem anatômica ao quadril do jogador (descolar da lente/HUD)
- **Objetivo:** transformar a peça em `State.ATTACHED` em parte do corpo do jogador ancorada na altura pélvica abaixo da câmera, seguindo o `yaw` horizontal sem parecer colada na tela.
- **Arquivos/funções envolvidos:**
  - `gameplay/adult_interaction.gd` (`REST_OFFSET`, `REST_POSED`, `TILT_POSED`, `_place_attached()`, `pin_station_piece()`, `_station_lens_transform()`, `cam_tip()`, `cam_reach()`, `attach_to()`, `reattach()`).
  - `gameplay/camera_overlay.gd` (`station_push`, `station_gap`, `station_shift`, `apply()`, `aim_view()`).
  - `gameplay/sex_positions.gd` (`want()` linhas `140-156`, tabela `POSITIONS`).
  - `gameplay/gameplay.gd` (`_physics_process` linha `827`).
- **Pré-requisitos:** Fase 2 concluída (estabilidade postural garante alvos físicos parados durante o alinhamento).
- **Implementação esperada:**
  1. Em `State.ATTACHED` livre, posicionar a base da peça abaixo do olho (altura pélvica real adaptada à altura do `player`, pequeno avanço frontal) seguindo o `yaw` horizontal da câmera com acoplamento mínimo de `pitch` — olhando para a frente/rosto a peça sai do topo da tela; olhando para baixo aparece inteira.
  2. Nas estações, remover a lógica de "peça cravada como elemento de tela" (`station_push` / `pin_station_piece` acoplando na lente): `sex_positions.want()` posiciona o olho do jogador para que o vetor natural quadril → zona alinhe a peça com margem de `aim`, e o avanço manual/autônomo ocorra no eixo real do corpo.
- **Riscos de regressão:** peça sumir do quadro na `oral` quando o jogador espera vê-la entrando por baixo, quebra de `detach`/`reattach` ou `aim_view`, ou perda de contato em `piece_initial_entry_test.gd`.
- **Critérios objetivos de aceitação:** em visão livre horizontal, o centro da tela fica desobstruído e olhar para baixo revela a base e haste completas; em estações (`oral`, `rear`, `chair`, etc.), soltar o olhar (`observation.release`) mantém a peça fixa no espaço do quadril da estação sem acompanhar a câmera livre; captura visual confirma aspecto natural não-HUD.
- **Testes necessários:** `adult_gameplay_test.gd`, `piece_initial_entry_test.gd`, `adult_position_test.gd`, `adult_underdesk_test.gd`, `stability_observation_test.gd`.
- **Condição para avançar:** comportamento validado em todas as estações sem regressão de câmera/olhar solto.

4. **Torque medido nas juntas em `stand_lean` vs `chest_close`:** causa exata da pouca flexão (torque vs. apoio plantar) ainda não instrumentada.
5. **Morphs auxiliares em `buburosto_face_morphs.bin`:** não foi confirmado quais blend shapes de sucção/protrusão labial existem além de `Mouth_Open01`, `Mouth_A01`, `Mouth_Smile01` e `Mouth_Pero01`.
6. **Destino de `Dih.blend11.blend`** (não versionado na raiz) e avisos já abertos (`vitality_test` `!is_inside_tree`, `segment.gd` `"Velocidade excepcional"`).


---

### Fase 4 — Unificação dos 3 modos (`oral`, `vaginal`, `chest`), "Apresentar" e contato real
- **Objetivo:** consolidar toda a interação adulta em exatamente 3 modos canônicos (`oral`, `vaginal`, `chest`), corrigir `cycle_present()`, iniciar toda estação com seu modo ativo/alinhado e corrigir a geometria de contato de `chest` (*titjob*) e `vaginal`.
- **Arquivos/funções envolvidos:**
  - `gameplay/adult_interaction.gd` (`cycle_present()`, `present()`, `_present_point()`, `_zone_matches()`, `_favored()`, `_contact_kinds()`, `_zone()`, `_real_contact()`, `_attached_contact()`, `_held_contact()`, `_auto_insertion()`, `_posed()`, `CHEST_MORPHS`).
  - `gameplay/sex_positions.gd` (`POSITIONS`: `oral`/`low_front` → `oral`, `rear`/`chair`/`prone`/`stand_lean` → `vaginal`, `chest_close`/`surface` → `chest`).
  - `gameplay/gameplay.gd` (`select_position()` linha `182`).
- **Pré-requisitos:** Fases 2 e 3 concluídas.
- **Implementação esperada:**
  1. `cycle_present()` passa a ciclar os 3 modos (`oral` → `vaginal` → `chest` → `oral`) mantendo coerência com a ancoragem da Fase 3.
  2. Unificar ramificações divergentes entre `_posed()`, `_auto_insertion()` e `State.PRESENTED`.
  3. **`chest` (*titjob*):** definir canal longitudinal ao longo do esterno (`chest.y`) centrado entre `anchor("breast_l")` e `anchor("breast_r")`, medir lateralidade entre os dois seios sem exigir penetração perpendicular em `-chest.z`, ativar `CHEST_MORPHS` (`chest_press`/`Breast fix`) para compressão bilateral e habilitar `_zone_matches("chest"/"breast")` e `_real_contact`.
  4. **`vaginal`:** validar eixo de entrada e sensores (`z = -0.065, -0.135`) nas 4 posições (`rear`, `chair`, `prone`, `stand_lean`) sem colisão espúria com `thigh_l`/`thigh_r` e sem saída da caixa de tolerância.
  5. Garantir que toda estação já inicie com seu modo ativo, fora do volume alvo e alinhado para inserção manual ou autônoma.
- **Riscos de regressão:** quebrar `oral` (já funcional), misturar contato de `breast_l/r` com `chest` central no toque direto com mão, ou disparar satisfação antes da entrada real.
- **Critérios objetivos de aceitação:** `oral`, `vaginal` e `chest` entram e saem por arraste manual e autonomia com `_real_contact` fiel (`false` antes da entrada, `true` no volume); `cycle_present()` percorre os 3 modos sem falha; em `chest_close` e `surface`, os seios comprimem ao redor da haste sem perfurar o tórax.
- **Testes necessários:** `piece_initial_entry_test.gd`, `adult_present_test.gd`, `adult_position_test.gd`, `presentation_position_test.gd`, `adult_underdesk_test.gd`, `adult_gameplay_test.gd`.
- **Condição para avançar:** 0 falhas nas suítes de entrada, apresentação e contato nos 3 modos (este é o marco que libera em paralelo as Fases 5, 6 e 7).

---

### Fase 5 — Mãos procedurais e olhar ativo (`EyeBone_L_A01` / `EyeBone_R_A01`) *(paralela pós-Fase 4)*
- **Objetivo:** aprimorar envolvimento/pose das mãos visuais nos 3 modos e ativar o olhar da BUBUROSTO durante aproximação, apresentação e contato sem quebrar o repouso importado.
- **Arquivos/funções envolvidos:**
  - `gameplay/procedural_hands.gd` (`sync()`, `orient()`, `pose()`).
  - `gameplay/adult_interaction.gd` (`hand_points()`, `_presentation_hands()`, `_reactions()`, `Reseta()`, `blink()`).
  - `gameplay/buburosto_vitality.gd` (padrão `eye_rest` em `_eyes()`, `resting()`).
- **Pré-requisitos:** Fase 4 concluída (âncoras, haste e zona de `chest`/`oral`/`vaginal` estabilizadas).
- **Implementação esperada:**
  1. Ajustar `hand_points()` / `_presentation_hands()` e curvatura em `procedural_hands.gd` para envolver haste/seios/glúteos conforme geometria real de cada um dos 3 modos (inclusive transição `ATTACHED` ↔ `DETACHED`/`PRESENTED`).
  2. Compor rotação de `EyeBone_L_A01` / `EyeBone_R_A01` **sobre o repouso importado (`eye_rest`)** (nunca substituir por identidade!) durante interação adulta: acompanhar `tip` na aproximação de `oral`/`chest`, contato visual breve com a câmera em `oral` e por cima do ombro em `rear`, além de elevação sutil perto do clímax (`Eye_WUp`), restaurando exatamente `eye_rest` ao sair ou soltar olhar.
- **Riscos de regressão:** olho sair da órbita se `eye_rest` não for capturado antes da escrita (violação de regra crítica de `AGENTS.md`), conflito de escrita entre `buburosto_vitality.gd` e `adult_interaction.gd`, mãos atravessando seios/câmera.
- **Critérios objetivos de aceitação:** `vitality_test.gd` verde; ao entrar e sair de `oral`/`rear`/`chest`, `EyeBone_*_A01` retorna ao `eye_rest` exato; capturas mostram mãos apoiadas sem flutuação grosseira e olhar alinhado à glande/câmera.
- **Testes necessários:** `vitality_test.gd`, `hand_capture.gd`, `adult_underdesk_test.gd`, `adult_present_test.gd`.
- **Condição para avançar:** capturas aprovadas e regressão zero em `vitality_test.gd`.


---

### Fase 6 — Wetness pós-penetração e efeitos visuais da peça *(paralela pós-Fase 4)*
- **Objetivo:** tornar a superfície da peça (`dih.glb` / `DihSkin`) visivelmente molhada na porção penetrada após contato `oral`, `vaginal` ou `chest` (com secagem lenta fora de contato e micro-fios na retirada), mantendo orçamento mobile em `gl_compatibility`.
- **Arquivos/funções envolvidos:**
  - `gameplay/adult_interaction.gd` (`_build_mesh()`, `step()`, `set_enabled()`, `_saliva_step()`, `_ejaculate()`, `wetness`, `wet_depth`).
  - `assets/dih.glb` (leitura de `DihSkin`, `dih_albedo`, `dih_roughness` — sem precisar reexportar se `VERTEX.z` já vai de `0` a `-0.146`).
  - Novo shader leve ou duplicação dinâmica de `StandardMaterial3D` (`clearcoat_enabled`) em `form`.
- **Pré-requisitos:** Fase 4 concluída (`_real_contact` e `depth` confiáveis nos 3 modos).
- **Implementação esperada:**
  1. Rastrear `wetness` (`0.0 → 1.0`) e `wet_depth` (profundidade máxima alcançada em `-Z` local durante `_real_contact` ou pós-ejaculação), com secagem gradual (~25–45 s fora de contato) e reset imediato ao desabilitar `Adulto` (`set_enabled(false)`).
  2. Aplicar no material de `form` (preservando `dih_albedo` e `dih_roughness`) brilho úmido localizado da ponta até `wet_depth` (via `clearcoat` dinâmico em `StandardMaterial3D` ou shader espacial leve em `VERTEX.z` compatível com `gl_compatibility`).
  3. Emitir fios/gotículas curtas na retirada lenta de `oral`/`vaginal` quando `wetness > 0.4`.
- **Riscos de regressão:** queda de frame-rate / compilação de shader no Galaxy S25 (`gl_compatibility`), aspecto plástico/metálico exagerado violando [GUIDELINE.md](GUIDELINE.md), ou perda da textura `dih_albedo` quando `model_scene` for instanciada.
- **Critérios objetivos de aceitação:** penetração rasa molha só glande; penetraç��o profunda molha haste até `wet_depth`; fora de contato seca gradualmente; `set_enabled(false)` limpa umidade; sem erros de shader em `gl_compatibility` e custo de frame sem degradação relevante (`gameplay_cost_test.gd`).
- **Testes necessários:** teste unitário/direcionado de `wetness` / `wet_depth` + `gameplay_cost_test.gd` + captura visual em close antes/depois da penetração (em `oral`, `vaginal` e `chest`).
- **Condição para avançar:** capturas comprovando transição seca → molhada localizada e zero erro no renderer `gl_compatibility`.

---

### Fase 7 — Ritmo realista até o clímax, respostas secundárias e háptica *(pós-Fase 4; ajuste fino após Fase 6)*
- **Objetivo:** calibrar o ritmo de satisfação para ~25–45 s de estímulo contínuo, estender inércia secundária de peito/quadril e micro-respostas de pele/lábios, e ampliar feedback tátil no Android.
- **Arquivos/funções envolvidos:**
  - `gameplay/adult_interaction.gd` (`RATE_BASE`, `RATE_DEPTH`, `DECAY`, `stimulate()`, `_breathing()`, `_chest_jiggle()`, `_compose_scale()`, `_reactions()`, `_shudder()`).
  - `gameplay/gameplay.gd` (`pulse_haptic()` linhas `1235-1237`), `assets/refine_buburosto.gd` / materiais de pele (`roughness` dinâmica sutil no calor/rubor), `assets/buburosto_face_morphs.bin` (auditoria opcional de morph labial para suc��ão).
  - `tests/adult_oral_climax_test.gd` e `.github/workflows/rose-adult-positions.yml` (atualizar contagens de ticks apenas após fechar constantes finais).
- **Pré-requisitos:** Fase 4 concluída (e idealmente após Fase 6 para sincronizar umidade + clímax).
- **Implementação esperada:**
  1. Ajustar curva de `stimulate()` para progressão não-linear (~25–45 s até 100%) e `DECAY` moderado (~1,5–2,2 %/s) para pausas e troca em `Apresentar`.
  2. Estender `_chest_jiggle()` com inércia pós-movimento (0,3–0,6 s após parar, como pede [GUIDELINE.md](GUIDELINE.md)) para `chest` (*titjob*) e impactos em `vaginal` (`rear`, `prone`, `chair`).
  3. Acoplar redução sutil de `roughness` com `blush` em satisfação alta, verificar morph labial auxiliar (sem reabrir `buburosto_oral.gd` nem `d8c1236`) e disparar `pulse_haptic()` curto (respeitando `haptics_enabled`) no encaixe inicial, batida de fundo em ritmo alto e ejaculação.
- **Riscos de regressão:** quebrar `adult_oral_climax_test.gd` ou o workflow `.github/workflows/rose-adult-positions.yml` por expectativa de tempo curto; oscilação infinita em `_chest_jiggle`; vibração excessiva no mobile.
- **Critérios objetivos de aceitação:** tempo medido de 0 a 100% entre 25 e 45 s em estímulo típico; jiggle decai suavemente em 0,3–0,6 s ao parar; `adult_oral_climax_test.gd` e `adult_underdesk_test.gd` verdes com os novos parâmetros.
- **Testes necessários:** `adult_oral_climax_test.gd`, `adult_underdesk_test.gd`, `adult_gameplay_test.gd`, `gameplay_cost_test.gd`, `active_cost_test.gd`.

---

### Fase 8 — Higiene, empacotamento ZIP e aceite no Samsung Galaxy S25
- **Objetivo:** preparar release candidata limpa, verificar extração/import/arranque conforme [AGENTS.md](AGENTS.md) e submeter ao teste real do usuário no Samsung Galaxy S25.
- **Arquivos/funções envolvidos:** `DynamicInteraction/package_integration.py`, `DynamicInteraction/game/project.godot` (atualizar `config/version` e `config/description` apenas ao definir nova versão), `CHECKPOINT.md`, `TECHNICAL_DEBT.md`, raiz (`Dih.blend11.blend`, `.uid` soltos).
- **Pré-requisitos:** Fases 0 a 7 concluídas e todas as suítes headless + capturas PC aprovadas.
- **Implementação esperada:**
  1. Limpar árvore (sem `.godot`, `__pycache__`, `*.uid` soltos, sondas temporárias ou `desktop.ini`), decidir arquivamento de `Dih.blend11.blend`.
  2. Gerar ZIP a partir de commit limpo via `DynamicInteraction/package_integration.py` (sem `--dirty`, sem tocar nas tags/ZIPs intocáveis `v1.4.9`..`v1.4.10`).
  3. Validar ZIP extraído com `--import --quit` (conferindo `queda_labio_mm -15.8` e `verts_boca 435`) e subida de `res://gameplay/main.tscn`.
  4. Registrar commit, tamanho, SHA-256 e URL de release em [CHECKPOINT.md](CHECKPOINT.md) em commit textual separado (para não alterar o hash do ZIP).
- **Riscos de regressão:** arquivo faltando no `git archive` (ex.: novo shader/recurso fora de `DynamicInteraction/game`), caminho case-sensitive no Android, queda de FPS no S25 por `clearcoat`/partículas/roupa.
- **Critérios objetivos de aceitação:** pacote validado em extração limpa + **aprovação explícita do usuário no Samsung Galaxy S25** cobrindo postura (`rear`, `chair`, pisos), ancoragem no quadril, os 3 modos (`oral`, `vaginal`, `chest`), `wetness`, ritmo de clímax e estabilidade geral.
- **Testes necessários:** verificação completa de pacote (`package_integration.py` + `--import --quit` + arranque) e bateria completa de regressão antes do corte da tag.
- **Condição para avançar:** aceite registrado no Galaxy S25; defeitos encontrados nessa sessão abrem novo ciclo com baseline medido antes de editar.

- **Condição para avançar:** suítes e workflow de posições verdes e ritmo validado em sessão interativa no PC.
