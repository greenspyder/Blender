# Veredito v3 — DEV (ajuste; não é veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 falso negativo = 0 | PASSA | 6/6 detectados; FN: [] |
| C2 falso positivo = 0 | PASSA | FP = 0 (limpos: [0]) |
| C4 alinhamento | PASSA | pior: trans 0.014 px, escala 0.003 %, rot 0.000° |
| C5 tipo ≥ 80 % | PASSA | 6/6 = 100 % |
| C6 direção | PASSA | [('D3_menor_peitoE', True), ('D4_desloca_nadegaD', True)] |
| C7 vinco 15 px | PASSA | [True] |
| margem caso limpo (max e_w ≤ 0,02) | OK | max e_w limpo = 0.0173 |

**Veredito: PASSA** (pela letra; todos os critérios precisam passar)

Taxas: FN = 0/6; FP = 0 discrepâncias espúrias em 7 casos (1 limpos).
