# Tolerâncias de paridade (pré-registradas antes de rodar)

Fonte numérica: `parity/tolerances.json`. Hash em `parity/PRE_RUN_HASHES.txt`.

- **Configuração:** C_F2_v3, onde a divergência já aparece. Passo fixo de 60 Hz com 4 subpassos. Mesma pose inicial e mesmo cenário. Não há aleatoriedade, então não há semente.
- **Rastro:** 0–6 s (360 ticks), cobrindo a primeira transição (5–5,5 s). Por tick, para cada partícula: posição, velocidade, correção de contato (vetor), índice do colisor que empurrou e profundidade antes do empurrão.
- **Tolerância por passo:** posição de 1e-5 m (cerca de 80 ULP de float32 a 1,6 m) e velocidade de 1e-3 m/s. Divergência macroscópica: 1e-3 m.
- **Tolerância das métricas finais (absoluta):**

| métrica | tolerância |
|---|---|
| penetração | 0,1 mm |
| dobra | 2° |
| farpa | 2° |
| settle | 0,05 s |
| overshoot | 0,05 |
| jitter | 0,01 mm |
| fração do tempo com olhos cobertos | 0,5 p.p. |
| olhos cobertos com a mecha assentada | 0 |
| franja | 2 mm |
| invariância entre taxas | 0,1 mm |
| balanço | 5 % (relativa) |

- **Escada de isolamento:**
  - L0: voo livre, sem contato e sem guarda.
  - L1–L4: um colisor por vez (cabeça, pescoço, tronco, ombros).
  - L5: todos os colisores, sem contato inelástico.
  - L6: referência completa.
- **Veredito pela letra:** paridade = todas as métricas dentro da tolerância. A atribuição é ao degrau mais baixo que perde a paridade.
- **Experimento proxy:** a réplica em double contra a réplica em float32 (emulando o `real_t` do Godot) testa só a hipótese de precisão. O veredito réplica × engine exige os rastros do Godot.
