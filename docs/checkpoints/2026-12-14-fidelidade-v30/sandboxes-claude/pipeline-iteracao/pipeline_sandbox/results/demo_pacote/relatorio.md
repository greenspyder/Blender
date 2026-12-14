# Pacote demo-0001

Olhe primeiro onde o comparador apontou (ordem: severidade).

| # | par | disc. | tipo | severidade | pico | diâm. px | bbox |
|---|-----|-------|------|------------|------|----------|------|
| 1 | depois/tres_quartos | D1 | silhueta expansao | media (0.90) | 0.103 | 62 | [108, 135, 127, 197] |
| 2 | depois/frente | D1 | volume_interno  | media (0.72) | 0.092 | 53 | [112, 144, 127, 197] |
| 3 | antes/frente | D1 | silhueta expansao | media (0.42) | 0.126 | 6 | [160, 90, 166, 96] |
| 4 | depois/frente | D2 | volume_interno  | baixa (0.14) | 0.056 | 6 | [110, 133, 116, 138] |
| 5 | antes/tres_quartos | D1 | silhueta expansao | baixa (0.11) | 0.055 | 5 | [149, 93, 154, 97] |

**Sem equivalente direto na referência (não comparados):** antes/costas, depois/costas

## Regressões entre variantes
- frente: {"novas_em_depois": ["D1", "D2"], "resolvidas_desde_antes": ["D1"]}
- tres_quartos: {"novas_em_depois": ["D1"], "resolvidas_desde_antes": ["D1"]}
- lado: {"novas_em_depois": [], "resolvidas_desde_antes": []}
