# Veredito v2 — conjunto TESTE-2 (T8–T12)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 falso negativo = 0 | NÃO PASSA | 5/6 detectados; FN: ['T12_multiplo:farpa@peito_E'] |
| C2 falso positivo = 0 | NÃO PASSA | FP = 4 (limpos: [1]) |
| C3 ordenação | NÃO PASSA | obtida ['desloca', 'vinco'], oráculo ['desloca', 'vinco', 'farpa'], esperada ['desloca', 'vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: trans 0.026 px, escala 0.018 %, rot 0.002° |
| C5 tipo ≥ 80 % | PASSA | 5/6 = 83 % |
| C6 direção | PASSA | [('T11_maior_barriga', True), ('T12_multiplo', True)] |
| margem caso limpo (max e_w ≤ 0,02) | LIMIAR INVÁLIDO | max e_w limpo = 0.5890 |

**Veredito: NÃO PASSA** (pela letra; todos os critérios precisam passar)

Taxas: FN = 1/6; FP = 4 discrepâncias espúrias em 5 casos (1 limpos).
