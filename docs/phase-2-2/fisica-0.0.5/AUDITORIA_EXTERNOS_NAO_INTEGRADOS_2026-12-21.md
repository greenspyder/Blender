# Auditoria externos não integrados — 2026-12-21

Regra de Lucas: ganho externo pago integra mesmo interno; regressão visual continua fora.

| Branch/commit | Estado | Decisão |
|---|---|---|
| `rose/blow-grossa-005il` `5849c47b` (OpenCode/Kimi) | ponta de `rose/menu-v2` | integrado (abertura interna +12,2%) |
| `glm-olhos-test` `30331aff` | ancestral de `rose/menu-v2` | já integrado |
| `rose/kimi-blow-opening-sheet` `aa263c31` | código rejeitado integral (unshaded/flap); sulco opening já salvo em `a899e38e`; docs/folhas/medidas já na ponta | código fora por regressão provada |
| `rose/kimi-blow-opening-sheet` `08967cbb` | análise boca só docs | **recuperado neste commit** |
| `kimi-malha-test` `cbca49a7` | GLB/código de 2026-12-18 superados pelo bake/rosto atual | relatório+script **recuperados**; GLB/código fora (regressão) |
| `kimi-malha-test` `19f6af9c` | WIP olho não validado, pré-olho assado | fora por regressão; branch preservada |
| DeepSeek `6ccaecb1`/`e642e3f1` | revertido `2124480f`, registro na ponta | fora por regressão provada |

Nenhum outro commit externo de 2026-12-17..21 fora de `rose/menu-v2`.
