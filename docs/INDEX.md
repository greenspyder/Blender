# Índice da documentação ROSE

Estado: vigente (2026-12-22, atualizado sobre a ponta `273851c4`; criado sobre `8130701a`).
Um fato, um dono: este índice só diz onde cada assunto mora e o que
ainda vale. Comece por [`../AGENTS.md`](../AGENTS.md).

Convenção daqui pra frente: documento novo nasce com data, ponta e
estado (vigente/histórico/superado por X) no cabeçalho; relatório de
rodada ganha uma linha aqui na mesma rodada.

## Vigentes (donos por assunto)

| Documento | Dono de | Estado |
|---|---|---|
| [`../AGENTS.md`](../AGENTS.md) | Porta de entrada, regras duras resumidas | Vigente 2026-12-21 |
| [`phase-2-2/GUIA_IA_CODIGO.md`](phase-2-2/GUIA_IA_CODIGO.md) | Onde mora o código, medidas, armadilhas, verificação, fila de refatoração | Vigente 2026-12-21 |
| [`../ARCHITECTURE.md`](../ARCHITECTURE.md) | Quem chama quem no Menu V2, onde fica o parâmetro | Topo vigente; «Legado V1» marcado não conferido |
| [`phase-2-2/CRITERIO_MALHA_VS_REMENDO.md`](phase-2-2/CRITERIO_MALHA_VS_REMENDO.md) | Decisão malha × remendo e sondas | Vigente |
| [`phase-2-2/APRENDIZADO_CASCA_VELHA.md`](phase-2-2/APRENDIZADO_CASCA_VELHA.md) | Provar a casca limpa antes de corretivo | Vigente |
| [`../VALIDATION.md`](../VALIDATION.md) | Princípios de prova (baseline, medir o que aparece, verde ≠ S25) | Vigente |
| [`RODAR_E_TESTAR.md`](RODAR_E_TESTAR.md) | Receita executável: binário, import, comando SceneTree, runner sem palco, seis mínimos | Vigente 2026-12-22 |
| [`FOLHA.md`](FOLHA.md) | Receita da folha: montagem referência/base/atual, referências, checklist de leitura | Vigente 2026-12-22 |
| [`BAKE_MALHA.md`](BAKE_MALHA.md) | Bake da malha fonte: onde mora, env `HF_*`, lacuna de reprodução, prova por md5 | Vigente 2026-12-22 |
| [`ESTADO.md`](ESTADO.md) | Ponta/foco, medidas que não regridem, decisões pendentes, residuais | Vigente 2026-12-22 |
| [`FISICA_CONTATO.md`](FISICA_CONTATO.md) | Física de contato runtime: canais, quem alimenta/lê, regras | Vigente 2026-12-22 |
| [`ARMADILHAS.md`](ARMADILHAS.md) | Causas provadas: sintoma → causa → sonda (não redescobrir) | Vigente 2026-12-22 |
| [`phase-2-2/fisica-0.0.5/`](phase-2-2/fisica-0.0.5/) | Relatórios por rodada `RELATORIO_005*.md`, `RELATORIO_RAIO_X_PECA_2026-12-22.md` + sintonia local | Cronologia; o mais recente manda no estado da frente |
| [`phase-2-2/malha-limpa/malha34/`](phase-2-2/malha-limpa/malha34/) | Bake do rosto (`bake_rosto_glb.py`, etapa final `fix_face_source_005hf.py`) | Vigente; ver correção abaixo |
| [`phase-2-2/reference_frames/`](phase-2-2/reference_frames/) | Referências blow e prints Blender da Hibana | Vigente; ver correção abaixo |
| Cabeçalhos de `pose_stage_core.gd` e `contact_physics.gd` | Contrato do palco e da física de contato | Vigentes (código como doc) |

Correção registrada (2026-12-21): uma auditoria feita em checkout
sparse afirmou que bake e referências não estavam na árvore. Estão:
`malha34/bake_rosto_glb.py`, `malha34/fix_face_source_005hf.py` e
`reference_frames/{blow_novas,blender_hibana}/` existem na ponta —
o sparse-checkout é que não os materializa. Antes de declarar um
caminho ausente, confira `git ls-tree -r HEAD <caminho>`.

## Históricos (preservados, não são instrução vigente)

| Documento | Era | Nota |
|---|---|---|
| [`HISTORICO.md`](HISTORICO.md) | 1.4.10/BUBUROSTO | `AGENTS.md` antigo verbatim |
| `../CHECKPOINT.md` (cauda Menu V2), `../GUIDELINE.md`, `../ROADMAP.md`, `../NEXT_STEPS*.md`, `../next_steps_2.md`, `../TECHNICAL_DEBT.md` | 1.4.10 → transição | Mistura de eras; confira data/ponta antes de usar |
| `../VALIDATION_1_4_10_PHASE_*.md` (×5), `../HIBANA_HANDOFF.md`, `../BURNICE_HANDOFF.md` | 1.4.10 | Comando de teste antigo vive aqui; receita vigente é fila abaixo |
| `phase-2-2/repo-audit.md`, `phase-2-2/lista-consolidada-gaps-0.1.md` | Branch/ponta antigas | Não tratar como estado atual |
| `../DynamicInteraction/` (`GUIA_1_*`, `CHECKPOINT_1_3_*`, `LEIA_PRIMEIRO`, README 1.3.x) | 1.3.x | Histórico dentro do `res://`; só `diagnostics/` e `tools/menu_v2_verification.md` são da era Hibana |

## Fila de documentação (um commit só-de-docs por item)

1. ~~`AGENTS.md` porta + este índice~~ — feito 2026-12-21.
2. ~~`docs/RODAR_E_TESTAR.md`~~ — feito 2026-12-22 (sobre `b15cc25c`).
3. ~~`docs/FOLHA.md`~~ — feito 2026-12-22, sobre `fda54382`.
4. ~~`docs/BAKE_MALHA.md`~~ — feito 2026-12-22, sobre `fda54382`.
5. ~~`docs/ESTADO.md`~~ — feito 2026-12-22, sobre `fda54382`.
6. ~~`docs/FISICA_CONTATO.md`~~ — feito 2026-12-22, sobre `fda54382`.
7. ~~`docs/ARMADILHAS.md` + etiquetas de histórico nos docs antigos~~ — feito 2026-12-22, sobre `fda54382`. Fila de docs fechada.

Critério de pronto de cada um: uma IA sem memória externa executa a
receita só com o documento. Se precisar perguntar, o documento falhou.
