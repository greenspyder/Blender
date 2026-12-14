# Veredito v3 em TESTE-2 (PÓS-HOC, não vale como veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 falso negativo = 0 | NÃO PASSA | 5/6 detectados; FN: ['T12_multiplo:farpa@peito_E'] |
| C2 falso positivo = 0 | PASSA | FP = 0 (limpos: [0]) |
| C3 ordenação | NÃO PASSA | obtida ['desloca', 'vinco'], oráculo ['desloca', 'vinco', 'farpa'], esperada ['desloca', 'vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: trans 0.042 px, escala 0.030 %, rot 0.002° |
| C5 tipo ≥ 80 % | PASSA | 5/6 = 83 % |
| C6 direção | PASSA | [('T11_maior_barriga', True), ('T12_multiplo', True)] |
| margem caso limpo (max e_w ≤ 0,02) | OK | max e_w limpo = 0.0140 |

**Veredito: NÃO PASSA** (pela letra; todos os critérios precisam passar)

Taxas: FN = 1/6; FP = 0 discrepâncias espúrias em 5 casos (1 limpos).
