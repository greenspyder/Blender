# Veredito v4 — DEV-4 (ajuste; não é veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | PASSA | 10/10 visíveis detectados; FN: [] |
| C2 FP = 0 | PASSA | FP = 0; detalhe: [] |
| C4 alinhamento | PASSA | pior: 0.014 px, 0.003 %, 0.000° |
| C5 tipo ≥ 80 % (visíveis) | PASSA | 10/10; errados: [] |
| C6 direção (visíveis) | PASSA | [('D3_menor_peitoE', True), ('D4_desloca_nadegaD', True), ('D8_desloca_peitoD_fora', True), ('D9_multiplo_antigoT12', True), ('D10_menor_coxaD', True)] |
| C8 secundários falsos restantes = 0 | PASSA | antes da supressão: 1; restantes: 0 [] |
| margem caso limpo (≤ 0,02) | OK | 0.0173 |

Visibilidade (oráculo, pico e_w): D2_vinco40_barriga:vinco@barriga=0.1687 (visivel, detectado); D3_menor_peitoE:massa@peito_E=0.2272 (visivel, detectado); D4_desloca_nadegaD:desloca@nadega_D=0.5439 (visivel, detectado); D5_farpa8_coxaE:farpa@coxa_E=0.2869 (visivel, detectado); D6_dobra6_bracoD:dobra@braco_D=0.3331 (visivel, detectado); D7_vinco15_barriga:vinco@barriga=0.1517 (visivel, detectado); D8_desloca_peitoD_fora:desloca@peito_D=0.3426 (visivel, detectado); D9_multiplo_antigoT12:desloca@coxa_E=0.3682 (visivel, detectado); D9_multiplo_antigoT12:vinco@braco_D=0.1531 (visivel, detectado); D9_multiplo_antigoT12:farpa@peito_E=0.0475 (zona_de_limiar, não detectado); D10_menor_coxaD:massa@coxa_D=0.2662 (visivel, detectado)

Suprimidos que eram defeito próprio: []

**Veredito: PASSA** (pela letra)
