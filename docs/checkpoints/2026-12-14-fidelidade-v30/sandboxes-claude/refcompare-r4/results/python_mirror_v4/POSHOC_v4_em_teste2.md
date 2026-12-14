# Veredito v4 em teste2 (PÓS-HOC, regra de visibilidade v4; não vale como veredito)

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | PASSA | 5/5 visíveis detectados; FN: [] |
| C2 FP = 0 | PASSA | FP = 0; detalhe: [] |
| C3 ordenação (visíveis) | PASSA | obtida ['desloca', 'vinco'], oráculo ['desloca', 'vinco'] |
| C4 alinhamento | PASSA | pior: 0.042 px, 0.030 %, 0.002° |
| C5 tipo ≥ 80 % (visíveis) | PASSA | 5/5; errados: [] |
| C6 direção (visíveis) | PASSA | [('T11_maior_barriga', True), ('T12_multiplo', True)] |
| C8 secundários falsos restantes = 0 | PASSA | antes da supressão: 0; restantes: 0 [] |
| margem caso limpo (≤ 0,02) | OK | 0.0140 |

Visibilidade (oráculo, pico e_w): T9_farpa4_cabeca_sobre_cabelo:farpa@cabeca=0.1455 (visivel, detectado); T10_farpa6_antebracoD:farpa@braco_D=0.2025 (visivel, detectado); T11_maior_barriga:massa+@barriga=0.4864 (visivel, detectado); T12_multiplo:desloca@coxa_E=0.3682 (visivel, detectado); T12_multiplo:vinco@braco_D=0.1531 (visivel, detectado); T12_multiplo:farpa@peito_E=0.0475 (zona_de_limiar, não detectado)

Suprimidos que eram defeito próprio: []

**Veredito: PASSA** (pela letra)
