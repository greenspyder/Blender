# Critérios e regras de decisão — declarados ANTES de qualquer execução

Escrito em 2026-12-13, antes de qualquer execução (nenhuma execução aconteceu até a entrega: não há Godot neste ambiente).
Os mesmos números estão em `src/criteria.gd`; o runner lê **apenas** de lá. Mudar um limiar depois de ver resultados invalida o veredito daquele critério.

## Protocolo
- 3 sessões, cada uma com **60 s contínuos de simulação desde t = 0**, sem reset no meio. Nada de trials curtos.
  - **A**: mão esquerda + esfera S (r 35 mm) | mão direita + esfera M (r 50 mm), resolução `mobile`
  - **B**: mão esquerda + esfera L (r 65 mm) | mão direita + cápsula (r 35 mm, meia-altura 50 mm, eixo X), resolução `mobile`
  - **C**: igual à A, resolução `high` (comparação de custo e qualidade)
- Cada mão faz 8 ciclos de 7,4 s após 0,5 s de assentamento: aproximar → fechar → segurar → mover (subir 120 mm, levar 150 mm, descer) → pousar → soltar → recuperar.
- Matriz por ciclo: força alvo por dedo ∈ {1,0 N, 2,5 N} × velocidade de transporte ∈ {lenta 0,2 m/s média, rápida 0,6 m/s média}. Cada combinação aparece 2× por mão e sessão.
- Física: 60 Hz, 4 subpassos, 1 iteração por subpasso (XPBD "small steps"). Densidade 300 kg/m³. μs 0,9 e μk 0,7 entre mão e massa.
- Desenho do jiggle: f = 7 Hz, ζ = 0,15.

## Regra de veredito (pela letra)
- Um critério só **PASSA** se passar em **todos** os ciclos de **todas** as sessões em que se aplica. Uma falha basta para dar FALHA.
- Um ciclo em que a métrica não pôde ser medida (por exemplo, menos de 2 cruzamentos por zero no jiggle) conta como **FALHA**, não é descartado.
- Sem execução, o veredito é **NÃO EXECUTADO**. Não é inferido de raciocínio.

## Limiares

| # | Critério | Métrica | Limiar |
|---|---|---|---|
| 1a | Fechamento: contato | dígitos em contato ao fim do FECHAR | ≥ 4 de 5 (polegar + 3 dedos) |
| 1b | Fechamento: sem interpenetração | penetração residual máxima (eixo do falange × malha triangular), FECHAR+SEGURAR | ≤ 0,5 mm |
| 1c | Fechamento: para na superfície | pico de força filtrada / força alvo, FECHAR+SEGURAR | ≤ 1,5 |
| 2a | Aperto: força por dedo | mediana de \|F−F_alvo\|/F_alvo nos dígitos em contato, últimos 0,3 s do SEGURAR | ≤ 0,25 |
| 2b | Aperto: volume | \|V/V0 − 1\| máximo durante SEGURAR | ≤ 2 % |
| 2c | Aperto: bojo | deslocamento máximo para fora, fora da zona de contato / indentação média | ≥ 0,15 e ≥ 0,3 mm |
| 2d | Aperto: sem cratera | 1 − média(indentação no 2-anel)/indentação do vértice mais fundo, por dígito com indentação ≥ 1 mm | ≤ 0,65 |
| 3a | Mover: escorregamento | deslocamento máximo do centro de massa no referencial da mão (MOVER+POUSAR) | ≤ 10 mm |
| 3b | Mover: levantou | subida do centro de massa / subida da mão | ≥ 0,9 |
| 3c | Mover: sem estiramento irreal | deformação de aresta máxima | ≤ 0,35 |
| 3d | Mover: sem estiramento irreal | fração de arestas com deformação > 0,20, em qualquer frame | ≤ 1 % |
| 3e | Mover: penetração | penetração residual máxima durante MOVER+POUSAR | ≤ 0,5 mm |
| 4a | Recuperar: frequência | f medida por cruzamentos por zero da indentação média | 4–11 Hz |
| 4b | Recuperar: amortecimento | ζ pelo decremento logarítmico | 0,05–0,35 |
| 4c | Recuperar: assentamento | tempo até \|s\| < 10 % de s0 em definitivo | ≤ 1,0 s |
| 4d | Recuperar: sem pop | deslocamento máximo de partícula por frame / (δmax·ω_design·dt) | ≤ 1,5 |
| 5a | Volume na corrida toda | \|V/V0 − 1\| máximo nos 60 s | ≤ 3 % |
| 5b | Custo CPU (desktop) | p95 de ms/frame de `GraspWorld.step` (2 mãos + 2 massas) | ≤ 1,0 ms |
| 5c | Custo celular (estimado) | p95 desktop × 4,0 (fator **declarado como premissa**, não medido) | ≤ 4,0 ms |

O custo das métricas (medição de penetração e análise) é cronometrado à parte e **não** entra em 5b.
O 5c é uma estimativa e é reportado como tal. O teto real só se mede num aparelho.

---

# Adendo da rodada 2 — escrito em 2026-12-13, antes de qualquer execução da rodada 2

**Limiares inalterados.** `src/criteria.gd` não foi tocado. Os objetivos da rodada 2 (volume ≤ 3 % ao segurar, retenção 100 %) já estão cobertos, e de forma mais estrita, pelos critérios 2b (≤ 2 %) e 3b (levantou ≥ 0,9 em todos os ciclos).

**Uma mudança de procedimento de medida, declarada aqui (o limiar continua o mesmo):**
- **Penetração (1b, 3e):** passa a ser `r − distância com sinal do eixo da cápsula à malha`. O sinal vem da feição globalmente mais próxima e da pseudonormal ponderada por ângulo (Bærentzen-Aanæs 2005).
- **Por que mudar:** a métrica r1 ignorava eixos fundos (atrás da face com distância ≥ r), então só dava uma cota inferior. A métrica nova é igual ou mais estrita.
- **Nada some:** a métrica r1 continua sendo calculada e reportada (`*_r1metric_mm` no CSV).

**Presets:** `r1` reproduz a rodada 1 exatamente; `r2` liga todas as correções. O veredito oficial da rodada 2 é o das sessões A, B e C com `r2`, 60 s contínuos cada.

**Transparência sobre 3c:** o preset r2 tem limite de estiramento (Provot) em 0,30, abaixo do limiar de 0,35. O 3c tende a passar em parte por construção. A variante `r2-sem-strain_limit` da ablação mostra o comportamento sem esse teto, e o README vai reportar as duas.

## Previsões da ablação (pré-registradas, para serem confirmadas ou refutadas)
- P1. `r1` reproduz a falha: penetração mediana ≥ 10 mm, overshoot > 1,5, volume ao segurar > 3 % e retenção < 100 %.
- P2. `r1+contact_sign` sozinha derruba a penetração e estabiliza volume e strain, mas **não** resolve a retenção (o polegar continua sem oposição).
- P3. `r1+thumb` sozinha **não** basta: a penetração e a explosão continuam.
- P4. `r2-sem-contact_sign` volta a falhar em penetração, volume e strain.
- P5. `r2-sem-thumb` volta a falhar em escorregamento e retenção.
- P6. Previsão: `max_corr_frac`, `vol_max_dx`, `strain_limit`, `force_est`, `adaptive_substeps` e `inside_backoff` são redes de segurança, não causas. Se `r2-sem-X` continuar passando, X fica registrado como não necessário.
