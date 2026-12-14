# Veredito v2 aplicado a TESTE (PÓS-HOC, não vale como veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 falso negativo = 0 | PASSA | 9/9 detectados; FN: [] |
| C2 falso positivo = 0 | PASSA | FP = 0 (limpos: [0, 0, 0]) |
| C3 ordenação | PASSA | obtida ['massa', 'vinco', 'farpa'], oráculo ['massa', 'vinco', 'farpa'], esperada ['massa', 'vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: trans 0.096 px, escala 0.017 %, rot 0.001° |
| C5 tipo ≥ 80 % | PASSA | 9/9 = 100 % |
| C6 direção | PASSA | [('T3_menor_coxaD', True), ('T4_desloca_peitoD_fora', True), ('T7_multiplo', True)] |
| C7 vinco 15 px | PASSA | [True] |
| margem caso limpo (max e_w ≤ 0,02) | OK | max e_w limpo = 0.0175 |

**Veredito: PASSA** (pela letra; todos os critérios precisam passar)

Taxas: FN = 0/9; FP = 0 discrepâncias espúrias em 10 casos (3 limpos).
