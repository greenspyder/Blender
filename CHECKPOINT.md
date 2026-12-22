> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · checkpoint

Publicado não é aprovado. A 1.4.10 está na release e ainda não foi aceita no Galaxy S25.

Estado aqui. Direção de produto em [GUIDELINE.md](GUIDELINE.md). Sistemas em [ARCHITECTURE.md](ARCHITECTURE.md). Como medir em [VALIDATION.md](VALIDATION.md). O que não repetir em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md). Próximos passos da branch em [NEXT_STEPS.md](NEXT_STEPS.md). Entrada do agente em [AGENTS.md](AGENTS.md).

## Publicado agora

| | |
|---|---|
| Versão | 1.4.10 |
| Branch | `rose/final-cloth-contact-integration-1.4.10` |
| Commit | `dc66ecb` |
| Integração do contato | `f9f05b9`, sobre a documentação `fc8f76d` e o jogo da 1.4.9.3 `b0f218c` |
| Pacote | [ROSE_1_4_10_Final_Cloth_Contact.zip](https://github.com/greenspyder/Blender/releases/download/v1.4.10/ROSE_1_4_10_Final_Cloth_Contact.zip) |
| Tamanho | 41.100.221 bytes |
| SHA-256 | `2cfc7e997fb5e2e45126420f090cc6bcf108bdc7d32f996a0ca3163913775212` |
| Capturas e medições | [ROSE_1_4_10_Capturas_e_medicoes.zip](https://github.com/greenspyder/Blender/releases/download/v1.4.10/ROSE_1_4_10_Capturas_e_medicoes.zip), 8.731.865 bytes, SHA-256 `03fbd9b7f267b47218be7b942089dc8a9fdcb8c3191ce41e81635d53794e5c37` |
| Release | [v1.4.10](https://github.com/greenspyder/Blender/releases/tag/v1.4.10) |
| Motor | Godot 4.7.2, `res://gameplay/main.tscn`, BUBUROSTO |

O ZIP tem 265 arquivos e `project.godot` na raiz. Extração, importação e arranque foram conferidos nesta edição, nos dois perfis. Não substitui `v1.4.9`, `v1.4.9.1`, `v1.4.9.2` nem `v1.4.9.3`.

## O que entrou

Contato varrido da blusa e da calça soltas, calibrado por peça, em cima da árvore postural da 1.4.9.3. O Active Body continua o único motor do corpo. Nenhum arquivo do solver têxtil tinha mudado entre `7c42147` e `fc8f76d`. A sonda nova mede a pele desenhada e exige quadro livre na sustentação e na soltura da calça.

Na 1.4.9.3 a sonda observacional fechou sem falha de teste e ainda assim marcou 425/4000 amostras acima de 5 mm e 32/32 quadros no gesto rápido. A sonda detalhada, na mesma cena, falhava sustentação e liberação. Com a integração: 0/7 e 0/11 quadros penetrados nessas duas fases. A blusa ainda corta na queda.

Godot 4.7.2, BUBUROSTO, mesma cena, gesto de tela, relógio de física. Cada par é 1.4.9.3 → 1.4.10. A sonda compara a malha desenhada com triângulos da pele a cada oito ticks.

| Gesto | Amostras >5 mm | Quadros >5 mm /32 | Pico (mm) | Nós >5 mm | Série máxima | Deformação média | Razão P99 | Maior passo (mm) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| lento | 61 → 37 | 23 → 19 | 24,99 → 18,34 | 153 → 155 | 21 → 18 | 2,16% → 2,06% | 1,140 → 1,104 | 40,91 → 40,41 |
| rápido | 425 → 156 | 32 → 10 | 56,34 → 52,62 | 568 → 206 | 32 → 10 | 4,30% → 2,20% | 1,268 → 1,278 | 50,27 → 69,99 |
| queda | 315 → 266 | 32 → 32 | 31,19 → 25,49 | 198 → 238 | 32 → 32 | 2,52% → 2,42% | 1,215 → 1,205 | 48,15 → 51,21 |

Linux, 720 ticks por edição, tempos em ms.

| Métrica | 1.4.9.3 | 1.4.10 |
|---|---:|---:|
| Tick médio | 11,17 | 10,83 |
| Tick P95 | 25,45 | 27,46 |
| Tick P99 | 27,17 | 29,46 |
| Tecido P95 | 23,78 | 25,86 |
| Contato P95 | 17,30 | 19,91 |

Regressões locais registradas no commit de publicação: reprodução da falha antiga passou na candidata, integridade do tecido e contato de corpo inteiro com o piso passaram, catálogo 20/20, remoção nos dois perfis, Cloth Gameplay com zero falhas. O ensaio de catálogo acerta a parte exposta do botão porque outro controle cobre o centro em retrato.

Capturas em GL Compatibility, personagem vestida. No arraste rápido, o quadro 056 da base mostra a coxa através da calça. Na candidata a calça cobre essa região nesse quadro e se separa das pernas no 144. A restauração mostra a peça vestida de novo. Logs: [run 46973649867](https://github.com/greenspyder/Blender/actions/runs/46973649867). Sequências: [run 46974621839](https://github.com/greenspyder/Blender/actions/runs/46974621839).

## O que não foi aprovado

Não há execução no Galaxy S25. O tick e o contato medidos são do runner Linux. A calça ainda atravessa no arraste rápido, pico acima de 50 mm, e o maior passo subiu para 69,99 mm. Na queda da blusa, os 32 quadros amostrados ainda têm alguma penetração.

A postura e a câmera da 1.4.9.3 não foram revalidadas aqui. Continuam abertas: cadeira, superfície e de bruços sem prova de aparelho, de bruços sem quadril no ar, em pé inclinada parecida com a frontal aproximada, falha conhecida de `adult_position_test` na câmera traseira. Números e limites: [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md). O relato da 1.4.9.3 está em `fc8f76d`.

## Pacotes intocáveis

| Release | Arquivo | Bytes | SHA-256 | Commit |
|---|---|---|---|---|
| v1.4.9 | vitalidade, mesmo nome de arquivo da 1.4.9.1 | 41.079.979 | `1c6b39b7fc3a3172285243851f2e0c583f18986fecf2d861b71e68b37053db49` | `7c42147` |
| v1.4.9.1 | `ROSE_1_4_9_Character_Quality.zip` | 41.088.856 | `4ab19d40cd6409732890d72554a67f3a1f707e46743030954c6520cfca715c97` | `c466d39` |
| v1.4.9.2 | `ROSE_1_4_9_2_Stability_Hotfix.zip` | 41.091.880 | `8bad54e4b6405862c7f749caddc68f8f7308719b826dd62b5e538287983cfe2d` | `afb4f41` |
| v1.4.9.3 | `ROSE_1_4_9_3_Postural_Experience.zip` | 41.094.889 | `1674b7aeeee1af2e7dca2d3e603d2c9e7730a7fda0c05ec0541011e64e93f2a9` | `d848ab9` |
| v1.4.10 | `ROSE_1_4_10_Final_Cloth_Contact.zip` | 41.100.221 | `2cfc7e997fb5e2e45126420f090cc6bcf108bdc7d32f996a0ca3163913775212` | `dc66ecb` |

A `v1.4.9.2` chegou a apontar para `361eeab`. Esse ZIP foi trocado pelo de `afb4f41`. Não republicar o antigo.

## Próxima etapa

O usuário no Galaxy S25, com o ZIP da 1.4.10. Sem antecipar o defeito que ele encontrar. O contato residual da calça e da queda da blusa continua medido e não resolvido.

## Branch de trabalho · `rose/piece-initial-entry-1.4.10`

Alteração incremental sobre `rose/final-cloth-contact-integration-1.4.10` (`91d837b`), sem pacote/release e sem execução no Galaxy S25.

### Implementado e já commitado (`f95452e`..`cf6af50`)

- **Estado inicial e inserção dinâmica (`f95452e`):** peça nasce fora do volume alvo (`gap` 0,055 m na `oral`; `push` 0,075–0,090 m nas demais posições de estação), alinhada ao alvo, com inserção por arraste manual (`ATTACHED`/`DETACHED`/`PRESENTED`) ou automática (`_oral_feeding`, `_auto_insertion`); `_real_contact` trava satisfação fora da cavidade e na transição.
- **Geometria inicial `dih.glb` e trava ocular (`3d21b9a`):** `adult_interaction.gd` passou a usar `assets/dih.glb` (`DefaultPieceScene`, exportado de `Dih.blend11.blend`), `_mouth_point` calculado entre lábios superior/inferior e `_oral_box_ok` bloqueando nariz/olhos.

### Implementado nesta etapa (sem reexecução completa de testes nem validação no S25)

1. **Referencial anatômico físico (`core.skin` vs `sk` numérico) em `adult_interaction.gd` e `sex_positions.gd`:**
   - Adicionado `_phys_sk()` (retorna `core.skin` quando disponível, com fallback para `sk` em stubs) e `_model_basis()` (corrige o referencial horizontal da BUBUROSTO a partir do osso físico da pelve).
   - Atualizados `_bind_mouth()`, `_build_cum()`, `_cum_step()`, `_bone_frame()`, `_bone_point()`, `_lean()`, `_oral_track()`, `_auto_head()`, `_oral_jaw()`, `_breathing()`, `_position_pose()`, `_position_look()`, `_presentation_hands()`, `_open_thighs()`, `_lean_chest()`, `_pose_scale()`, `_compose_scale()` e `configure()` para ler/aplicar transformações visuais sobre `core.skin` (mantendo `sk` intacto no motor numérico de `lab.gd`).
   - `sex_positions.gd` passou a usar `_model_basis()` e as âncoras físicas para direção de câmera (`front`, `prone`, `oral`, `rear` e demais estações), além de ajustar `height` de `oral` (`0.10`), `rear` (`0.10`), `chair` (`0.10`), `low_front` (`0.02`), `prone` (`-0.06`) e `stand_lean` (`0.04`).

2. **Âncoras por personagem (`BUBUROSTO_ANCHORS` vs `ANCHORS` legado) em `adult_interaction.gd`:**
   - Adicionado `BUBUROSTO_ANCHORS` (`vaginal: (0, 0.315, -0.010)`, `breast_l/r: (±0.060, -0.006, 0.130)`, `glute_l/r: (±0.112, 0.145, 0.173)`) selecionado via `_is_buburosto()` e `_anchor_local()`, preservando `ANCHORS` para Rosé legada.
   - `_zone()` atualizado para medir `depth` ao longo do eixo anatômico real de entrada por personagem (`-head.z` na oral, `-pelvis.y` na vaginal da BUBUROSTO, `-chest.z` nos seios da BUBUROSTO, e `+bone.z` na Rosé).

3. **Geometria `assets/dih.glb` reexportada de `Dih.blend11.blend`:**
   - Aplicado `Subdivision` nível 2 com `use_smooth = True`, bake de `dih_albedo` (1024×1024) e `dih_roughness` (512×512) em `BakeUV` não sobreposto (`DihSkin`), rotação para Godot (`+Y` dorsal, `-Z` ponta) com pivô na base (`z_blend = -3.6`) e **escala uniforme** `s = 0.0076` (19.842 vértices / 6.614 triângulos, AABB `[-0.0309, -0.0456, -0.1461]` a `[0.0337, 0.0202, 0.0229]`, sem achatamento ou esticamento desigual). Reimportado no Godot 4.7.2 (`--import --quit`).
   - Ajustados em `adult_interaction.gd`: `TIP_LENGTH = 0.146`, `TIP_RISE = 0.10`, `REST_OFFSET = (0, -0.048, -0.52)`, `REST_POSED = (0, -0.15, -0.16)`, sensores em `z = -0.065, -0.135`.

4. **Integração e correções de entrada/enquadramento em `adult_interaction.gd`:**
   - `_place_attached` alinha a peça diretamente ao vão bucal em `oral` e `low_front` sem desvio artificial, e em posições vaginais da BUBUROSTO combina o eixo pélvico físico (`-pelvis.y`) com a direção horizontal; `INSERT_PAST = 0.068`, `target_past = 0.052` na oral, `ORAL_UP/DOWN/SIDE_LIMIT` calibrados (`0.034/0.034/0.038`), ganho de arraste manual ajustado (`0.22`/`90.0`) para entrada e recuo completos, e `present("oral")` reposiciona a câmera livre em frente à boca física antes de posicionar a peça.

### Pendente / sem validação após esta implementação

- **Não reexecutados após as alterações finais:** suíte de testes headless (`piece_initial_entry_test.gd`, `adult_present_test.gd`, `adult_gameplay_test.gd`, `adult_position_test.gd`, `adult_underdesk_test.gd`, `adult_oral_climax_test.gd`, `presentation_position_test.gd`, `stability_hotfix_test.gd`, `stability_observation_test.gd`, `vitality_test.gd`, `postural_fidelity_test.gd`) e verificação visual por capturas no Godot 4.7.2.
- **Não validado no Android (Samsung Galaxy S25)** e sem pacote ZIP gerado.
- Árvore mantém `Dih.blend11.blend` (não versionado) e `*.uid` soltos gerados pelo Godot; não incluídos no commit.
- Plano detalhado de retomada em [NEXT_STEPS.md](NEXT_STEPS.md), detalhamento de realismo em [next_steps_2.md](next_steps_2.md) e estratégia mestre por fases em [NEXT_STEPS_3.md](NEXT_STEPS_3.md).

## Fase 0 medida em `9c4a1db`

O bloco "não reexecutados" acima é o estado anterior a esta medição. Não foi reescrito.

Em `9c4a1db`, Godot 4.7.2, sem mudar código de jogo: 6 PASS, 5 FAIL, 0 BLOCKED. FAIL: `piece_initial_entry_test` (18), `adult_present_test` (8), `adult_position_test` (4), `adult_oral_climax_test` (3), `postural_fidelity_test` (9). A asserção antiga da câmera traseira não falhou; o quadro de `rear` continua ruim. Capturas `gl_compatibility` em `validation_1_4_10_phase_0/captures/reference_clean_userdata/`. Sem Galaxy S25. Relatório: [VALIDATION_1_4_10_PHASE_0.md](VALIDATION_1_4_10_PHASE_0.md). A Fase 1 não começou.

## Fase 1 medida sobre `cc4c690`

O parágrafo anterior fica como estava. Esta fase alterou referenciais, não a postura.

Sobre `cc4c690`: `observation.rest()` lê `core.skin`; a vagina da BUBUROSTO foi para o osso `vag`; o elipsoide de `hip_contact.begin()` ficou o da Rosé, medido; `rear` usa `rear_horizontal()`. 11 testes de novo: 5 PASS, 6 FAIL, 0 BLOCKED. `adult_gameplay_test` passou a falhar (1): o toque no seio esquerdo acerta `breast_r` porque o corpo livre não é mais puxado para `sk`. Relatório: [VALIDATION_1_4_10_PHASE_1.md](VALIDATION_1_4_10_PHASE_1.md). Capturas novas em `validation_1_4_10_phase_1/captures/`. Sem Galaxy S25. A Fase 2 não começou.

## Fase 2 medida sobre `9549e4a`

O parágrafo anterior fica como estava. Esta fase não devolveu `rest()` para `sk`.

Sobre `9549e4a`: a dobradiça da canela ficou no próprio X (−4°…+116°), sem o yaw de 90°. A mola desce com `support_scale` (6,5 / 4,5) e, no chão, não cai abaixo de 0,82. O banco usa o meio dos glúteos e `rear_horizontal()`, não `sk.z`. `rear` segurou os dois pés por 720 quadros, estado 1. As seis apresentações entram apoiadas; `postural_fidelity_test` foi de 8 para 4 falhas, todas de altura. `stability_hotfix_test` continuou em 0 (pelve livre da BUBUROSTO 0,018 m). Pioraram `stability_observation_test` (16), `presentation_position_test` (1) e `piece_initial_entry_test` (24). A cadeira física para ~0,71 m com a referência em 0,484 m. Sem capturas novas. Sem Galaxy S25. Relatório: [VALIDATION_1_4_10_PHASE_2.md](VALIDATION_1_4_10_PHASE_2.md). A Fase 3 não começou.

## Fase 2.1 medida sobre `e2b3f90`

O parágrafo anterior fica como estava. A Fase 2 não foi reaberta do zero.

Sobre `e2b3f90`: a dobradiça do Godot Physics gira no Z do nó, não no X. O yaw de 90° voltou para levar esse Z a +X, medido num par de corpos e no repouso dos dois esqueletos. A janela voltou ao sinal negado. O banco fica escondido enquanto a pelve está acima de `seat_top + 0,36`, senão empurra o corpo para o joelho reto. `stability_observation_test` foi de 16 para 2. `presentation_position_test` voltou a 0. `stability_hotfix_test` continuou em 0 (pelve livre da BUBUROSTO 0,020 m). `postural_fidelity_test` piorou de 4 para 11; as seis entradas diretas seguem apoiadas. `piece_initial_entry_test` foi de 24 para 20. `adult_present_test` piorou de 3 para 4. Sem capturas. Sem Galaxy S25. Relatório: [VALIDATION_1_4_10_PHASE_2_1.md](VALIDATION_1_4_10_PHASE_2_1.md). A Fase 3 não começou.

## Fase 2.1.1 medida sobre `877e0ce`

O parágrafo anterior fica como estava. O yaw de 90° e o hotfix de 0,020 m não foram desfeitos.

Sobre `877e0ce`: o banco sai mesmo se a coxa o tocou com a pelve alta. De costas o pitch foi para −8°. No chão, 0,22 do teto segue o eixo livre e o tronco amortece a 0,85. `postural_fidelity_test` foi de 11 para 6. A cadeira vinda do peito ou de bruços senta; a superfície vinda de pé não para mais em 0,35 m. Na BUBUROSTO, peito→cadeira ficou em 0,702 m com coxa no banco e em pé→superfície em 0,153 m. O olhar livre continua em 2 (0,145 m e 0,138 m). A pelve livre continua em 0,020 m. `piece_initial_entry_test` foi de 20 para 24. Sem capturas. Sem Galaxy S25. Relatório: [VALIDATION_1_4_10_PHASE_2_1_1.md](VALIDATION_1_4_10_PHASE_2_1_1.md). A Fase 3 não começou.

## Fase 2.2 — R1: Surface depreciada (decisão D5)

Branch `rose/buburosto-phase-2-2-refinement`, a partir de `5802b16a`. Decisão de produto (2026-12-04, D5): o botão da Surface aparece **desabilitado** no menu, marcado como "depreciada" — não omitido. O registro, o código, as configurações e a documentação histórica da Surface estão preservados para uma possível retomada; a base 7 ("Deitada") sobrevive, independente da posição.

Commits: `797efa2` (flag `"deprecated":true`, `is_deprecated()`, `list_playable()`, guarda em `select()`), `c4a6f91` (guardas em `select_position`, restauração de save e `save_preferences()`), `994ef63` (botão desabilitado no menu), `d87499d` (surface removida de 4 suítes), `078c421` (teste novo `surface_deprecation_test.gd`), `db79894` (teste independente do save restaurado), `a7c107d` (reset para livre antes da medição de seguimento do `stability_hotfix_test`).

Verificação headless, Godot 4.7.2, duas corridas por suíte: import exit 0, boot da cena principal por 300 quadros exit 0. `surface_deprecation_test` 0/0 (HOME limpo e HOME com save `chair`). `stability_hotfix_test` 0/0 após o reset (o teste original no baseline `5802b16a` também dá 0/0). Entrada 24/24, igual ao baseline, com a mesma lista nominal. `adult_gameplay_test` 1, `adult_position_test` 1 e `adult_oral_climax_test` 1, iguais ao baseline. `adult_present_test` oscilou 4/0 (flaky; a 2.1.1 já registrava 4) e `stability_observation_test` 0/14 (flaky; a 2.1.1 já registrava 2). `postural_fidelity_test` 8/6 com 5 poses, contra 7 com 6 poses no baseline: sem a surface, a visita direta de prone vem logo após chair (pelve 0,466 m) em vez de após a surface deitada (0,106 m) — a suíte mede outra sequência, sem nenhuma mudança de física no produto. Nenhuma regressão de produto confirmada atribuível à R1. Sem capturas. Sem Galaxy S25. A Fase 3 não começou. Pendente: D1–D4 (prone, contato, low front, oral).

## Fase 2.2 — R2: prone de bruços com apoio nos joelhos + suíte da BUBUROSTO (decisão D1)

Branch `rose/buburosto-phase-2-2-refinement`, a partir de `5802b16a`. Decisão de produto (2026-12-04, D1): ela se apoia nos próprios joelhos — joelhos na superfície, coxas sustentando a altura da pelve, tronco para a frente e horizontal, peito apoiado, pernas dobradas a partir dos joelhos, braços para a frente, rosto de lado; nenhum apoio externo. V4 confirma D1 (quadril elevado acima do peito com o peito apoiado só é possível com as coxas em ângulo até os joelhos na cama; canelas estendem para trás a partir dos joelhos).

Causa raiz (medida, não intuída): a referência de "prone" estava de costas na BUBUROSTO. O giro de deitado `Rx(−90°)` foi autorado para a Rosé (frente −Z no esqueleto); na BUBUROSTO a frente é +Z, então o mesmo giro a deitava de costas, cabeça para trás — a origem do corpo "enrolado" do P0. A base 7 ("Deitada") media como bruços de verdade (barriga para baixo), o que sugere rótulo/orientação trocados; fora do escopo da R2, só registrado.

Commits: `67e7ad2` (C3: flip do prone para barriga para baixo em rigs frente=+Z, referência de escora de joelhos — quadril −86°, joelho 108°, lombar +26°, peito +29°, braços 120° — só na BUBUROSTO; Rosé idêntica a antes; assistente de joelho de chão com gate na orientação do tronco; joelhos contam como apoio), `5494378` (C4: semeadura da memória de perna no chão — a memória nunca nascia sem manipulação; alvo de pé no chão por IK tentado em 3 variantes e revertido, medido: o `solve_leg` foi feito para pelve ereta e com a pelve a ~90° vira de forma assimétrica ou estica o joelho a 4°), `e832a02` (C5: suíte nova `buburosto_postural_fidelity_test.gd`).

Medições na BUBUROSTO (físico, headless): prone direta pelve 0,453–0,474 m, tronco −0,25 a −0,39, peito 0,36–0,40 m, joelho 102–112°, os dois pés no chão nas três janelas (direta, chest_close→prone, low_front→prone); contra a baseline (direta pelve ~0,19 m, corpo enrolado; transições pelve 0,466–0,468 m). A suíte nova passa 0/0 em duas corridas, com faixas medidas na BUBUROSTO (prone pelve 0,38–0,52 m — não 0,04–0,22 m da Rosé — e `chest_up < −0,40`); contra o comportamento antigo (`e5d7cdd`) ela reprova com 8 falhas, todas no prone. Limitações: joelhos pairam a ~0,10 m sem carregar peso (pelve a Rx~75°, não Rx90°); referência de joelho em ~73–84° (não 108°); pé no chão por IK revertido — a ancoragem de cadeia fechada é trabalho futuro. Verificação headless, Godot 4.7.2: import exit 0, boot 300 quadros exit 0; suíte nova 0/0 (2 corridas); `stability_hotfix_test` 0/0, `presentation_position_test` 0/0, `surface_deprecation_test` 0/0; `postural_fidelity_test` (Rosé) 8/8 — mesma contagem da R1 (8/6), com a distribuição mudada (a direta de prone agora passa a 0,178 m; as repetições falham — o prone da Rosé é biestável, assenta a 0,18 ou 0,45 m conforme a entrada); entrada da peça 21/21, contra 24 no baseline e na R1 — as 3 falhas orais do `5802b16a` sumiram, e 1 falha nova apareceu (`ação cíclica aceita na cadeira`, nas duas corridas, ausente na R1) para investigar. Sem capturas. Sem Galaxy S25. A Fase 3 não começou. Pendente: R3 (rear, transições chão→em pé, câmera≠pose), R4 (low front, oral, alinhamento do rear), R5 (contato); D2–D4 decididas (D2: correção na peça, remover o puxar-o-corpo; D3: sistema compartilhado de contato + CCD/subpassos; D4: oral).


## Fase 2.2 — R3: rear, transições chão→em pé, câmera≠pose (2026-12-04)

Branch `rose/buburosto-phase-2-2-refinement`, HEAD `2def9ec`, 6 commits acima de `3f6f607` (fim da R2). Escopo (decisão de Lucas): só o específico da ROSE — mecanismo de ajoelhar/levantar, contato com CCD e modelo de carga ficam fora (sandbox S2, não portar ainda).

Commits: `79ea699` (C1: corte do grip da pelve em rear, peso 0,12 → 0, D2 — a correção age na peça, o puxão do corpo sai), `376249b` (C2: guarda de origem na Recovery para saídas do chão, `stop_recovery` nunca restaura prior 4, saída de estado 4 assentado; suspensão do grip na transição — revertida na C6), `4aa852f` (C3: desacoplo dos guards `_viewing_free()` do estado attached nas estações — revertido na C5), `dc26593` (C4: limpeza de `floor_pose`/`chair_from_floor` ao re-selecionar a cadeira e histerese no esconder/repor do assento — ambas revertidas), `7eec4ae` (C5: reversão do desacoplo da C3), `2def9ec` (C6: reversão da quebra do latch de chão, da histerese, da suspensão do grip e da projeção horizontal do eixo de coxa).

Medições (headless, Godot 4.7.2, sondas próprias em `phase-2-2/r3-logs/`): rear adulto-on pelve assentada 0,646–0,648 m → **0,812–0,819 m** (adulto-off 0,940 m); a excursão lenta de ~0,10 m persiste idêntica — o grip era o hold-down estático, não o motor da excursão (ciclo-limite intrínseco, §5). Prone→stand_lean `pelve_up` 0,747 (estado 4 travado, Recovery reiniciando em f=77) → **0,987**, `peito_up` 0,993, pés 0,023/0,023 m, restarts 0; outras origens 0,974–0,998, todas estado 1. Câmera: soltar o olho em rear não sobe mais a pelve (0,818 → 0,818 → 0,817; antes 0,656 → 0,785 → 0,820) — corrigido na fonte pela C1. Ação cíclica aceita na cadeira (Rosé, V5 isolada): recusada ("Nenhum pé ou assento sustenta o corpo.", pés=0, assento=false, pelve 0,826) → **aceita** (pés=2); BUBUROSTO aceita nas duas, pós-flex depth 0,0417, sat 3,47. Oscilação lenta: candidato do deadband de joelho **refutado** pela sonda (`flex_error` nunca dispara onde a oscilação é medida) — não tocada por palpite. Arraste manual: sinal **invertido** medido (arrastar PARA DENTRO tira o tip, PARA FORA insere; declive depth×advance ≈ −0,96) — não alterado na R3; correção de modelo na R4 (C9).

Bisseção C6 (a corrida C1–C4 deu 47 falhas): a histerese do assento quebrou a observação (a pelve chega a 0,78 subindo e nunca faz o assento aparecer) e a quebra do latch quebrou o hotfix (cabeça 0,196) e a BUBUROSTO (chair após prone dy 0,160); o desacoplo do grip foi inocentado (a corrida C5 deu os mesmos 47). Regressão final 13 suítes × 2, logs byte-idênticos por suíte, import 0, boot 0: **40 falhas/corrida** (baseline R2: 39) — entrada 24, present 4, gameplay 1, position 2, underdesk 0, oral_climax 1, presentation 0, hotfix 0, observation 2, vitality 0, postural 6, surface 0, buburosto 0. Trade-off medido: o corte do grip de rear quebra o toque manual em oral (entrada 21 → 24; a câmera oral passa a olhar para cima, `lens_up` 0,594 > `HIDE_UP` 0,52, o pivot esconde e `_penis_hit` falha) — provado por restauração (peso R2 ×0,12 → entrada 21, lista idêntica à da R2); o auto oral segue funcionando (depth 0,046, sat 8,45). Correção na R4 (C9). Limites abertos: driver da oscilação lenta; Rosé pós-flex na cadeira (modelo de estação); V1 prone→chair não completa em 100 q (gap do mecanismo de ajoelhar/levantar); soltar o olho fora de rear ainda desliga o grip (falta um *hold* com alvo fixo). Sem capturas. Sem Galaxy S25. A Fase 3 não começou. Pendente: R4 (low front, oral, alinhamento do rear — inclui o toque oral e o modelo de arraste), R5 (contato com CCD).

## Porte S2 → ROSE — P1 (carga por perna) e P2 (quadril) (2026-12-05)

Branch `rose/buburosto-phase-2-2-refinement`, sobre a R3 (`66a614c`). Commits: `95513c9` (P1: rampa de carga no chão) e `0917ab1` (P1-fix: correção do call-site do feedforward e joelho de chão a 1x). Docs em `phase-2-2/PORT_IMPLEMENTATION.md` e `PORT_PROBE_RESULTS.md`; logs em `phase-2-2/port-logs/`.

P1 (fica): a carga passa para as pernas só com o corpo assentado e deitado — a rampa (`floor_load_ramp`) desliga o `weight_assist` (força vertical na pelve) após 0,15 s de quietude da pelve, e zera no ato ao sair da pose de chão; o joelho de chão carrega coxa + metade da pelve (projetado no eixo da dobradiça, gate canela ≤ 0,10 m, torque assentado 0,6–5,6 N.m); o assistente 0,22 da R2 fica como hold de ângulo. Medições (BUBUROSTO, headless): prone direto pelve 0,455 → **0,411 m**, canela-fundo 0,018/0,021 → **−0,000/0,003 m**, joelho-art 0,047/0,051 → **0,026/0,033 m**; chest_close→prone 0,414 m, low_front→prone 0,409 m (joelho 105,0°/93,5°, sem esticar). Suíte BUBUROSTO 0/0.

Achado principal: `_gravity_compensation()` estava dentro do laço `for role in bodies:` de `drive()` — o feedforward era aplicado **16x por quadro** (a telemetria mostra uma chamada, a física recebia 16x). Isso invalida as primeiras medições da P1: o ramo ereto "travando o passeio" (observação 2 → 18, postural 6 → 28) e o joelho "esticando a −3°" eram o artefato. Re-medido a 1x: o joelho de chão funciona; o ramo ereto (tronco/quadris) ainda regressa (+5/corrida: postural 6 → 10, buburosto 0 → 2, present 4 → 5; ganhos entrada 24 → 23, position 2 → 1) e fica desligado. A perna ereta (joelho/tornozelo com pé no chão) fica desligada (o agachamento do sandbox também não se sustenta; o pé da ROSE não tem a inércia ×10 do sandbox).

P2 (não fica — implementada, medida e removida): XCoM geométrico corrigido pela linha de base da pose, tilt PI KP 1,5 / KI 2,0 teto 0,25 rad, quadril acima de 0,04 m até 0,6 rad, tornozelo COP-limitado. Rear piorou — deriva líquida (0,0042, 0,0025) → (0,0322, −0,0817), amp_x 0,0263 → 0,1186, amp_z 0,0721 → 0,1372; observação idêntica (ciclos 7/8: 0,145/0,138). Motivos medidos: o erro XCoM tem offset estático ~0,05 m que depende da pose; a referência do rear tem ciclo próprio (a ação adulta move a pelve ~0,10 m), então nenhuma trava de "pose assentada" segura e o controle desliga na excursão; o arrasto da observação é a referência seguindo o jogador (COM acompanha o COM-alvo, |errT| ~0,005 com desp 0,2 m) — não há erro XCoM para corrigir. P3 (ajoelhar) não portado, por decisão. Regressão final 13 suítes × 2, logs byte-idênticos por suíte, import 0, boot 0: **40 falhas/corrida** (igual à R3) — entrada 24, present 4, gameplay 1, position 2, underdesk 0, oral_climax 1, presentation 0, hotfix 0, observation 2, vitality 0, postural 6, surface 0, buburosto 0. Sem capturas. Sem Galaxy S25. A Fase 3 não começou. Pendente: R4 (low front, oral, alinhamento do rear), R5 (contato com CCD); driver da oscilação lenta do rear segue aberto; ciclos 7–8 da observação seguem abertos (mecanismo: referência segue o jogador).

## Fase 2.2 · R4 (low front, oral e rear) medida sobre `b6e68bd`

A R4 é correção de apresentação, alimentação oral, arraste e eixo vaginal, não postura nem contato.

Sobre `b6e68bd`, branch `rose/buburosto-phase-2-2-refinement`, 8 commits acima de `9f32536` (R3 + porte S2), Godot 4.7.2 headless: `_presenting()` passa a distinguir peça apresentada de posição com pose (C6, `1c19ed5` — low_front `oral_feed` 0 → 0,0950, depth 0,0478); arraste OUT na oral limpa o `manual_override` e retoma a autonomia (C7, `84e905f` + `f856f80` — feed 0 → 0,095, depth −0,033 → +0,045, `oral_climax` 2 → 0); eixo vaginal alinhado ao `−pelvis.basis.z` na Rosé e toque oral após rear com pivô escondido (C9, `a8d9e2b` — nascer-dentro rear +0,0755 → −0,0863; arraste OUT chair/rear −0,984/−0,986 → +0,998/+1,001); `aim` zerado na troca de posição e eixo de arraste fixado no agarrar (`1d0fb95` — lat low_front 0,083 → 0,013; salto ao agarrar 0,0703 → 0,0064 m; entrada 3 → 0); reações ociosas contidas nas poses (`72482d2` — boca chair 0,230 → 0,024, estabilidade 5 → 0) e puxão de maxilar suavizado para gape-only (`b6e68bd` — estabilidade 0, buburosto 2 → 1, postural 8 → 5). Import exit 0, boot 300q exit 0. Regressão 13 suítes × 2, **12 falhas/corrida contra 40 da R3/porte** (entry 0, present 1, gameplay 1, position 2, observation 2, postural Rosé 5, buburosto 1). Verificação independente: [phase-2-2/r4-logs/verify/VERIFICATION_R4.md](phase-2-2/r4-logs/verify/VERIFICATION_R4.md) — SUMMARY.tsv idêntico ao do implementador, 26/26 logs byte-idênticos, sondas-chave re-rodadas e confirmadas. Falhas restantes: present "contato de seios na apresentação"; gameplay "toque alcança o seio esquerdo"; position "tip abaixo dos olhos" e "base presa no quadril"; observation ciclos 7–8; postural 5 de prone após chair/low_front; buburosto "chair apoia depois de prone". Ficou para a R5: oscilação lenta e sensibilidade de fase do assentamento (prone/low_front 3–5 cm mais baixos desde a C6, causa não isolada), arraste IN congelado no estado assentado, R4-S8 (peça no clímax — retrai monotonicamente; congelar é decisão de produto), flex rear→cadeira→flex a 100 q recusado, V1 prone→chair incompleto (gap do ajoelhar). Sem capturas novas. Sem Galaxy S25. Relatórios: [phase-2-2/r4-logs/R4_IMPLEMENTATION.md](phase-2-2/r4-logs/R4_IMPLEMENTATION.md) e [phase-2-2/r4-logs/R4_PROBE_RESULTS.md](phase-2-2/r4-logs/R4_PROBE_RESULTS.md). A R5 veio a seguir (contato físico compartilhado + CCD).

## Fase 2.2 · R5 (contato físico compartilhado + CCD) medida sobre `49f2175`

Sobre `49f2175`, branch `rose/buburosto-phase-2-2-refinement`, Godot 4.7.2 headless: consulta compartilhada de contato (`gameplay/contact_query.gd`, regiões da BUBUROSTO medidas na malha, portais oral/vaginal, cavidade ao longo do approach), resolvedor da peça com varredura em subpassos ≤10 mm + clamp de 25 mm/tick + empurrão da haste (só na estação e só em alvo com cavidade; solta e no peito só o clamp), remoção do grip de fechamento de contato (D2), dent por morphs de região (cap 21 mm, 25 mm/s entrada / 7 mm/s saída) e suíte permanente `tests/piece_contact_test.gd` (14ª suíte). Import exit 0, boot 300q exit 0. Regressão 14 suítes × 2, logs byte-idênticos em 13/14 (a suíte nova difere só nas linhas de custo em µs de parede): **16 falhas/corrida contra 12 da R4** (entry 2, present 1, gameplay 1, position 2, observation 2, postural Rosé 6, buburosto 2, peça-contato 0). Gates G1–G6 passam (penetração da haste vs consulta 0,0 mm; passo máx 25,1 mm; custo 126–149 µs/tick; prone em regime pelve amp 31,4 mm). **G7 falha**: o dent muda a física por mm na BUBUROSTO (11/13 suítes byte-idênticas entre C3 sem dent e C4 com dent; a postural da BUBUROSTO difere) — o envelope lê a pele morfada (`surface_picker.vertex` com `displayed=true`, refit a cada 1/18 s), então os morphs do dent alimentam o contato têxtil. Regressões medidas: entry +2 (custo da D2 — a boca não alinha mais sem o puxão, inserção oral manual 10 mm mais rasa), postural Rosé +1 (o resolvedor desloca checks marginais), buburosto +1 (o contato no peito, agora correto, muda o assentamento via satisfação). Prone: a estação mira ~58° fora da âncora vaginal (defeito pré-existente de posicionamento; o resolvedor contém a penetração em 0,0 mm). Sem capturas novas. Sem Galaxy S25. Verificação independente por segundo agente: [phase-2-2/r5-logs/verify/VERIFICATION_R5.md](phase-2-2/r5-logs/verify/VERIFICATION_R5.md) (SUMMARY_VERIFY.tsv byte-idêntico ao SUMMARY.tsv; 26/28 logs byte-idênticos). Relatórios: [phase-2-2/r5-logs/R5_IMPLEMENTATION.md](phase-2-2/r5-logs/R5_IMPLEMENTATION.md) e [phase-2-2/r5-logs/R5_PROBE_RESULTS.md](phase-2-2/r5-logs/R5_PROBE_RESULTS.md). A R6 parte 1 veio a seguir (prone re-aim, `_lean`, D2, N3, N2, G7).

## Fase 2.2 · R6 parte 1 (prone re-aim, `_lean`, D2, N3, N2, G7) medida sobre `edfd5e7`

Sobre `edfd5e7`, branch `rose/buburosto-phase-2-2-refinement`, Godot 4.7.2 headless: re-mira da estação de prone (peso do `inward` 0,45 → 0,90 só em prone + supressão do empurrão da haste enquanto `entering`; ângulo 35,6° → 5,4°, lateral 31,9 → 5,2 mm); bissecção do `_lean` (diagnóstico: em rear ele estabiliza — sem ele a deriva da pelve vai 40 → 107 mm; em oral o excesso de deriva precisa dos três puxões juntos; nenhum corte); D2 restaurada sem puxão (o eixo do arraste usava `touch_start` resíduo — 22,8° de erro — e o fallback passou a usar a base da peça; entry 2 → 0); variante `chair_lean` de `chair` (N3: encosto estático, trava de deriva da pelve, rampa de inclinação — parcial: tronco 31,6–34,5°, spec 0±10° não atingida por limite de junta); corte para close frontal em rear (N2: ciclo de 20 s, 4 s de close a partir de 9 s, só câmera — `view_free` e `station_eye` intactos); G7 separado por construção (b: o refit do envelope usa pesos só da pose, sem o dent — volumes idênticos a 0,0000 mm com o dent ligado/desligado). Import exit 0, boot 300q exit 0. Regressão 14 suítes × 2: **14/16 falhas/corrida contra 16 da R5** (run1 14, run2 16 — a diferença é só o G6 custo, ruído de carga; excluindo-o, 12/corrida: entry 0, present 1, gameplay 1, position 2, observation 2, postural Rosé 4, buburosto 0, hotfix 2). Custo medido do item 1: `stability_hotfix_test` 0 → 2 (seguimento 0,079/0,100 → 0,137/0,173; bissecção por commit e sonda sem prone confirmam a visita a prone como elo; limites não afrouxados). Contagens de teste atualizadas para a posição nova (`presentation_position_test` 9 → 10, `surface_deprecation_test` 9 → 10/8 → 9/9 → 10 — critérios inalterados). Sem capturas novas. Sem Galaxy S25. Relatórios: [phase-2-2/r6-logs/R6_IMPLEMENTATION.md](phase-2-2/r6-logs/R6_IMPLEMENTATION.md), [phase-2-2/r6-logs/R6_PROBE_RESULTS.md](phase-2-2/r6-logs/R6_PROBE_RESULTS.md) e [phase-2-2/r6-logs/REGRESSION_R6.md](phase-2-2/r6-logs/REGRESSION_R6.md). Fica para a R6 parte 2: re-mirar rear/chair/stand_lean, N3 até a spec (limite de junta ou outra geometria), o mecanismo do custo do hotfix, G6 custo (margem fina, ruído de carga), transição prone→chair (V1, espera o Claude) e mão ativa (N5, espera o Claude).

## Fase 2.2 · R6 parte 2 (re-mira rear/chair/stand_lean, N3, mecanismo do hotfix, trava de plantio, G6 quieto) medida sobre `ee14240`

Sobre `ee14240`, branch `rose/buburosto-phase-2-2-refinement`, Godot 4.7.2 headless: re-mira de rear/chair/stand_lean no eixo da cavidade (peso do `inward` 0,90 por estação, com portão `_is_buburosto()` — a Rosé fica byte-idêntica à linha de base; rear 49,1° → 6,3°, chair 42,0° → 5,5°, stand_lean 45,0° → 6,1°, lateral 37,9/42,7/39,0 → 5,5/6,2/7,3 mm; sem custo de entry); N3 `chair_lean` com trava de deriva da pelve fortalecida e splay de quadril ±12° (joelhos agora ambos na borda traseira, simétricos; tronco 38,9° — **spec 0±10° declarada inalcançável sem mudar o limite de inclinação da pelve de 28° para ~58°**, decisão do Lucas pendente); mecanismo do custo do hotfix isolado (a causa é o peso 0,90, não a supressão do empurrão — variante A = HEAD 0,143/0,181, variante B = R5 0,079/0,100; o seguimento oscila e o endpoint amostra a fase — passa/falha é sorte de fase; sem fix no escopo); porte da trava de plantio do pé do sandbox S2d como âncora de pé na camada de pose/IK (sensor de N novo em `segment.gd`, limiares todos re-medidos na BUBUROSTO, interruptor `ROSE_FOOT_LOCK` default desligado — **com ela ligada há 2 regressões na BUBUROSTO, incluindo penetração de 85,8 mm na pelvis na prone assentada**; não resolve a subida); G6 re-medido quieto (119,8–137,7 µs, 0 falhas; carregado 2 falhas/corrida, posições mudando, física idêntica — ruído de carga confirmado). Import exit 0, boot 300q exit 0. Regressão 14 suítes × 2: **12 falhas/corrida nas 2 corridas, idêntico ao baseline da parte 1** (entry 0, present 1, gameplay 1, position 2, hotfix 2, observation 2, postural Rosé 4, resto 0; nenhuma falha nova, nenhuma sumida). Sem capturas novas. Sem Galaxy S25. Relatórios: [phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md](phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md), [phase-2-2/r6-logs/REGRESSION_R6_PART2.md](phase-2-2/r6-logs/REGRESSION_R6_PART2.md), [phase-2-2/r6-logs/R6P2_FOOTLOCK_MAPPING.md](phase-2-2/r6-logs/R6P2_FOOTLOCK_MAPPING.md), [phase-2-2/r6-logs/R6P2_3_HOTFIX_MECHANISM.md](phase-2-2/r6-logs/R6P2_3_HOTFIX_MECHANISM.md), [phase-2-2/r6-logs/R6P2_2_N3_IMPLEMENTATION.md](phase-2-2/r6-logs/R6P2_2_N3_IMPLEMENTATION.md) e [phase-2-2/r6-logs/R6P2_FOOTLOCK_REPORT.md](phase-2-2/r6-logs/R6P2_FOOTLOCK_REPORT.md). Fica para a R6 parte 3: decisão da N3 (aceitar o parcial ou autorizar a mudança de limite de junta); driver da elevação em `chest_close` e a pergunta do gate por endpoint do hotfix; isolação do mecanismo da penetração de 85,8 mm da trava na prone; transição prone→chair (V1, espera o Claude) e mão ativa (N5, espera o Claude).

## Menu V2 · blow_grossa, sintonia local R4–R11 (2026-12-22)

`d72fa7dc` reduz a massa inferior do `LipRing` (`0,135 → 0,065`) e está integrado em `rose/menu-v2`. Em Godot 4.7.2/GL Compatibility, a projeção inferior recua 1,92 mm na funda e 1,82 mm na retirada; MAE radial médio 19,921 → 19,390 mm, profundidade e lateral inalteradas, rosto neutro com 0 pixels alterados. Seis testes pertinentes passaram e o contato foi revalidado após a integração. Detalhes: [R4](phase-2-2/fisica-0.0.5/RELATORIO_SINTONIA_LOCAL_R4.md). Abertura +5%, azimute `X −0,06` e hold de sucção `0,45` foram medidos e revertidos em R5–R7, sem ganho visual; evidências em [R5–R7](phase-2-2/fisica-0.0.5/RELATORIO_SINTONIA_LOCAL_R5_R7.md). Sem pacote/release e sem execução no Galaxy S25.

R8 (`centro inferior 0,90 → 0,84`) encurtou o arco, mas piorou MAE e penetração; foi revertida. R9 mudou só o azimute de paisagem `X 0,00 → +0,04`: boca projetada 98,12 → 103,82 px na funda e 99,53 → 107,54 px na retirada, com profundidade, lateral, MAE e rosto neutro preservados. Seis testes passaram antes da integração. Evidências: [R8–R9](phase-2-2/fisica-0.0.5/RELATORIO_SINTONIA_LOCAL_R8_R9.md). A câmera de retrato e o Galaxy S25 não foram revalidados.

R10 aproximou o tom do lábio da pele, mas só mudou 121/96 pixels sem ganho visual claro; foi revertida. R11 continuou a massa inferior R4 (`0,065 → 0`): projeção inferior média −29,236 → −27,534 mm, MAE médio 19,391 → 18,910 mm, penetração máxima média 27,933 → 26,749 mm, com profundidade, lateral e rosto neutro preservados. Seis testes passaram antes da integração. Evidências: [R10–R11](phase-2-2/fisica-0.0.5/RELATORIO_SINTONIA_LOCAL_R10_R11.md). Sem pacote/release e sem prova no Galaxy S25.
