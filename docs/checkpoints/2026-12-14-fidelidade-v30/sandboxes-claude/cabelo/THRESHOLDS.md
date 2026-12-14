# Limiares e regras de decisão (escritos ANTES de rodar)

Fonte numérica: `config/thresholds.json` (version 1). Este arquivo define o que cada número significa.
Nada aqui pode ser alterado depois de ver resultados; uma mudança vira `version 2`, com justificativa no README, e os vereditos da v1 continuam publicados.

## Cenário (config/scenario.json) — 60 s contínuos desde t = 0
Sem aquecimento nem reinício: a medição começa no primeiro tick.
UP 0–5 s → ALL4 (de quatro) 5–5,5 → hold → UP 12–12,5 → CROUCH 18–18,5 → UP 24–24,5 → HEADDOWN 30–30,5 → UP 36–36,5 →
balanço de cabeça (yaw ±25°, 1,5 Hz) 42–48 → ALL4 48–48,5 → UP 54–54,5 → fim 60 s.
Transições com smoothstep de 0,5 s. Física fixa de 60 Hz com 4 subpassos (240 Hz). A renderização é testada a 30, 60 e 120 Hz.

**Janelas de hold**: do fim de uma transição até o início da próxima (ou até o início do balanço). A primeira vai de 0 a 5 s.
**Janela assentada**: os últimos 2,0 s de cada hold.

## Critérios (todos obrigatórios, em todas as taxas de render)
| # | Métrica | Definição | Limiar |
|---|---|---|---|
| C0 | Explosão | NaN, ou qualquer partícula a mais de 1,0 m do centro da cabeça, em qualquer tick | nenhuma |
| C1 | Penetração | max(0, R + r_vis − dist) sobre partículas k≥1 e pontos médios dos segmentos k≥2, contra todos os colisores (esfera da cabeça, pescoço, tronco/costas, ombros), r_vis = 4 mm, em **todo** tick dos 60 s | ≤ 3,0 mm |
| C2a | Ângulo de dobra | ângulo entre segmentos consecutivos (k−1, k), em todo tick dos 60 s | ≤ 60° |
| C2b | Ângulo de farpa | nas mechas longas: ângulo entre o segmento terminal e a vertical (−Y do mundo), só quando o segmento está livre (as duas pontas a mais de 13 mm da superfície de qualquer colisor), nas janelas assentadas | ≤ 35° |
| C3 | Settle | depois do fim de cada transição (e a partir de t = 0): tempo até a velocidade de **todas** as pontas, no espaço da cabeça, ficar < 0,05 m/s por 0,25 s seguidos | ≤ 1,5 s |
| C4 | Overshoot | para cada transição cujos 0,2 s anteriores estão num hold (5, 12, 18, 24, 30, 36 e 54 s; a de 48 s é excluída porque sai do balanço): ponta no espaço da cabeça, s(t) = ((p − p_ini)·u)/D, com u e D tirados de p_fim − p_ini. p_ini é a média dos 0,2 s antes da transição; p_fim é a média dos últimos 0,5 s do hold. Só entram mechas com D ≥ 2 cm. Overshoot = max s − 1 | ≤ 0,25 |
| C5a | Jitter | RMS de \|Δponta\| por tick de 1/60 s (normalizado pelo dt da linha) no último 1,0 s de cada hold | ≤ 0,1 mm |
| C5b | Invariância ao render | pontas assentadas (média dos últimos 0,5 s de cada hold), comparadas entre 30, 60 e 120 Hz | ≤ 1,0 mm |
| C6a | Rosto coberto (assentado) | amostras (partículas k≥1 e pontos médios) dentro da caixa dos olhos (espaço da cabeça: x ±0,065, y −0,025…0,020, z 0,08…0,17 m), nas janelas assentadas | 0 |
| C6b | Rosto coberto (total) | fração de linhas com ≥ 1 amostra na caixa dos olhos, nos 60 s inteiros | ≤ 5 % |
| C6c | Franja não congelada | maior extensão (diagonal da caixa envolvente) da ponta de uma mecha de franja, no espaço da cabeça, durante o balanço (43–48 s) | ≥ 10 mm |
| C7 | CPU (só Godot) | tempo de `tick()` por tick de física com ~31 mechas: média e p99 | média ≤ 1,0 ms; p99 ≤ 2,0 ms |

## Regras de decisão
1. Uma configuração **PASSA** se cumprir C0–C6 em 30, 60 e 120 Hz e, no Godot, também C7. Uma única falha reprova. Não há arredondamento a favor.
2. **Recomendação**: entre as que passam, a de menor CPU média no Godot. Em caso de empate (diferença < 10 %), vence a de maior C6c. Antes de existir medição de Godot, a recomendação fica **provisória**, baseada só na porta de referência e decidida pela soma das margens normalizadas; isso é declarado como provisório.
3. Se nenhuma passar: o veredito é "nenhuma passa". A mais próxima é a que tem menos critérios reprovados e, no empate, a menor violação normalizada. Ela é reportada como "mais próxima", não como aprovada.
4. **Controles** (`*_process`: solver dentro de `_process` com dt de render) não concorrem à recomendação. Servem para medir a armadilha do passo variável.
5. **Teto de mechas**: no Godot, nos níveis de escala 1/2/4/8, é o maior número de mechas com CPU média ≤ 1,0 ms por tick, interpolado linearmente entre os pontos medidos (sem extrapolar).
6. Números da porta de referência (C, fora do Godot) **não** valem como veredito do Godot. O veredito Godot só existe depois de rodar `tools/run_all.sh` com Godot 4.7.2.
7. Configurações (`config/configs.json`) também ficam fixas antes de rodar. Um retune depois de ver resultados vira uma nova iteração nomeada (`*_v2`), e os resultados v1 ficam publicados ao lado.
