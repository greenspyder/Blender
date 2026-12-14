# Veredito v4 em teste (PÓS-HOC, regra de visibilidade v4; não vale como veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | PASSA | 9/9 visíveis detectados; FN: [] |
| C2 FP = 0 | PASSA | FP = 0; detalhe: [] |
| C3 ordenação (visíveis) | PASSA | obtida ['massa', 'vinco', 'farpa'], oráculo ['massa', 'vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: 0.096 px, 0.017 %, 0.001° |
| C5 tipo ≥ 80 % (visíveis) | PASSA | 9/9; errados: [] |
| C6 direção (visíveis) | PASSA | [('T3_menor_coxaD', True), ('T4_desloca_peitoD_fora', True), ('T7_multiplo', True)] |
| C8 secundários falsos restantes = 0 | NÃO PASSA | antes da supressão: 2; restantes: 1 [('T7_multiplo', 'cabelo/sombreamento')] |
| margem caso limpo (≤ 0,02) | OK | 0.0175 |

Visibilidade (oráculo, pico e_w): T1_vinco15_peitoD:vinco@peito_D=0.1533 (visivel, detectado); T2_vinco120_coxaD:vinco@coxa_D=0.1659 (visivel, detectado); T3_menor_coxaD:massa@coxa_D=0.2662 (visivel, detectado); T4_desloca_peitoD_fora:desloca@peito_D=0.3426 (visivel, detectado); T5_farpa6_bracoE:farpa@braco_E=0.2093 (visivel, detectado); T6_dobra5_coxaE:dobra@coxa_E=0.2149 (visivel, detectado); T7_multiplo:massa@nadega_E=0.3961 (visivel, detectado); T7_multiplo:vinco@barriga=0.1552 (visivel, detectado); T7_multiplo:farpa@cabeca=0.1567 (visivel, detectado)

Suprimidos que eram defeito próprio: []

**Veredito: NÃO PASSA** (pela letra)
