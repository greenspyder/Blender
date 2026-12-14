# Veredito v3 — conjunto TESTE-3 (T13–T17)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 falso negativo = 0 | NÃO PASSA | 4/5 detectados; FN: ['T17_multiplo:massa@braco_E'] |
| C2 falso positivo = 0 | PASSA | FP = 0 (limpos: [0, 0]) |
| C3 ordenação | NÃO PASSA | obtida ['vinco', 'farpa'], oráculo ['vinco', 'farpa', 'massa'], esperada ['vinco', 'farpa', 'massa'] |
| C4 alinhamento | PASSA | pior: trans 0.034 px, escala 0.017 %, rot 0.003° |
| C5 tipo ≥ 80 % | PASSA | 4/5 = 80 % |
| C6 direção | NÃO PASSA | [('T16_menor_peitoD', True), ('T17_multiplo', False)] |
| margem caso limpo (max e_w ≤ 0,02) | OK | max e_w limpo = 0.0175 |

**Veredito: NÃO PASSA** (pela letra; todos os critérios precisam passar)

Taxas: FN = 1/5; FP = 0 discrepâncias espúrias em 5 casos (2 limpos).
