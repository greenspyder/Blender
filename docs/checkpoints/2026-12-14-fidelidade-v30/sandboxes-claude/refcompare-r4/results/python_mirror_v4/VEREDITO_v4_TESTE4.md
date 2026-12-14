# Veredito v4 — conjunto TESTE-4 (T18–T28)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | NÃO PASSA | 9/10 visíveis detectados; FN: ['T22_limiar_farpa7_pele:farpa@peito_E'] |
| C2 FP = 0 | PASSA | FP = 0; detalhe: [] |
| C3 ordenação (visíveis) | PASSA | obtida ['desloca', 'vinco', 'farpa'], oráculo ['desloca', 'vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: 0.009 px, 0.009 %, 0.004° |
| C5 tipo ≥ 80 % (visíveis) | PASSA | 9/10; errados: ['T22_limiar_farpa7_pele:None≠farpa'] |
| C6 direção (visíveis) | NÃO PASSA | [('T21_limiar_menor_coxaE', False), ('T23_desloca_peitoE_fora', True), ('T24_desloca_coxaD_baixo', True), ('T25_desloca_bracoD_fora', True), ('T26_menor_peitoE_com_id', True), ('T28_multiplo', True)] |
| C8 secundários falsos restantes = 0 | NÃO PASSA | antes da supressão: 2; restantes: 1 [('T22_limiar_farpa7_pele', 'outros/sombreamento')] |
| margem caso limpo (≤ 0,02) | OK | 0.0170 |

Visibilidade (oráculo, pico e_w): T20_limiar_vinco15_raso:vinco@barriga=0.0455 (zona_de_limiar, detectado); T21_limiar_menor_coxaE:massa@coxa_E=0.0765 (visivel, detectado); T22_limiar_farpa7_pele:farpa@peito_E=0.0564 (visivel, não detectado); T23_desloca_peitoE_fora:desloca@peito_E=0.1643 (visivel, detectado); T24_desloca_coxaD_baixo:desloca@coxa_D=0.4213 (visivel, detectado); T25_desloca_bracoD_fora:desloca@braco_D=0.629 (visivel, detectado); T26_menor_peitoE_com_id:massa@peito_E=0.1485 (visivel, detectado); T27_menor_peitoE_sem_id:massa@peito_E=0.1485 (visivel, detectado); T28_multiplo:desloca@nadega_E=0.54 (visivel, detectado); T28_multiplo:vinco@coxa_D=0.1574 (visivel, detectado); T28_multiplo:farpa@braco_E=0.1715 (visivel, detectado)

Suprimidos que eram defeito próprio: []

**Veredito: NÃO PASSA** (pela letra)
