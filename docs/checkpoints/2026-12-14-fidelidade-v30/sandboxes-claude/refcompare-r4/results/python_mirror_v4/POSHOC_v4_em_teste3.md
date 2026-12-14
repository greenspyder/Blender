# Veredito v4 em teste3 (PÓS-HOC, regra de visibilidade v4; não vale como veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | PASSA | 4/4 visíveis detectados; FN: [] |
| C2 FP = 0 | PASSA | FP = 0; detalhe: [] |
| C3 ordenação (visíveis) | PASSA | obtida ['vinco', 'farpa'], oráculo ['vinco', 'farpa'] |
| C4 alinhamento | PASSA | pior: 0.034 px, 0.017 %, 0.003° |
| C5 tipo ≥ 80 % (visíveis) | PASSA | 4/4; errados: [] |
| C6 direção (visíveis) | PASSA | [('T16_menor_peitoD', True)] |
| C8 secundários falsos restantes = 0 | PASSA | antes da supressão: 0; restantes: 0 [] |
| margem caso limpo (≤ 0,02) | OK | 0.0175 |

Visibilidade (oráculo, pico e_w): T15_vinco30_barriga_corte:vinco@barriga=0.1477 (visivel, detectado); T16_menor_peitoD:massa@peito_D=0.2654 (visivel, detectado); T17_multiplo:farpa@coxa_D=0.2025 (visivel, detectado); T17_multiplo:massa@braco_E=0.0358 (abaixo_do_visivel, não detectado); T17_multiplo:vinco@coxa_E=0.1543 (visivel, detectado)

Suprimidos que eram defeito próprio: []

**Veredito: PASSA** (pela letra)
