# Critérios pré-registrados (escritos ANTES de qualquer execução)

Data do registro: 2026-12-13. O hash SHA-256 deste arquivo é gravado em
`results/PREREG_SHA256.txt` antes da primeira execução (Python ou Godot).
Qualquer mudança posterior neste arquivo invalida o pré-registro e deve ser
declarada no README.

## Convenções
- Unidades: metros na geometria, centímetros nos erros reportados.
- "Região" = rótulo por vértice: `abdomen`, `peito`, `coxa`, `canela`, `pe`,
  `braco`, `antebraco` (lados L/R agregados; o pior lado vale).
- Poses extremas (fator α = 1.0): `ajoelhado`, `braco_atras`, `peito_fechado`,
  `torcao_antebraco`. Poses escaladas: α ∈ {0.25, 0.5, 0.75, 1.0}.
- Referência de pesos ("verdade"): função analítica por parte/posição axial
  (largura de blend b = 0.05 m), avaliada no vértice da malha alvo.
- Skinning: LBS (linear blend skinning), igual ao Godot.
- Teto = maior α (ou ângulo) em que TODAS as condições da regra passam.
  Se nenhum valor passa, teto = "nenhum".

## C1 — Transferência de pesos (métodos: vizinho, projecao, projecao_regiao, robusta)
Casos: `alta_baixa_A` (alvo baixa densidade, forma deslocada +0.006 m),
`alta_baixa_B` (alvo baixa densidade, +0.012 m: coxas e braço/tronco quase
encostados, caso estilizado) e `baixa_alta_A` (fonte baixa, alvo alta, +0.006 m).
"Direção alta→baixa" passa só se A e B passam; "baixa→alta" = caso baixa_alta_A.
Direções: alta→baixa e baixa→alta.
Um método PASSA em uma direção se, para TODAS as regiões:
1. erro médio de peso (distância de variação total, ½·Σ|w−w*|) ≤ 0.02;
2. erro máximo de deformação vs. verdade ≤ 1.0 cm em TODAS as 4 poses extremas;
3. diagnóstico (C4) marca 0 vértices.
Recomendação: entre os que passam nas DUAS direções, o de menor erro máximo de
deformação; empate (±0.05 cm) → o que não exige rótulos de região.
Se nenhum passa nas duas direções: recomendação = "nenhum método passa" e
listar o melhor por direção, sem promovê-lo.

## C2 — Suavização (passadas N ∈ {0,1,2,4,8,16,32}, raio k ∈ {1,2} anéis, fator 0.5)
Ponto de partida: "pintura crua" (b = 0.005 m, quase rígida).
Para cada região e pose escalada, a configuração PASSA se:
1. volume: P5 da razão radial (r_posado / r_repouso ao eixo da cadeia) ≥ 0.85;
2. vinco: triângulos invertidos ≤ 0.5% dos triângulos da região;
3. vinco: P1 da razão de comprimento de aresta ≥ 0.30.
Teto por região = maior α que passa nas 4 poses.
Recomendação: a configuração que maximiza o MENOR teto entre regiões;
empate → menor N, depois menor k.

## C3 — Limites de influência (máx. ossos ∈ {1,2,3,4,8}, peso mínimo ∈ {0,0.01,0.02,0.05,0.10})
Base: verdade + "ruído de pintura" determinístico (até 3 ossos extras de 0.02).
Uma configuração PASSA se, em todas as regiões e nas 4 poses extremas,
vs. a base sem limite: erro máximo ≤ 0.5 cm E erro médio ≤ 0.1 cm.
Recomendação: menor máx. ossos que passa; entre esses, maior peso mínimo
que passa. Custo reportado (influências médias/vértice, tempo CPU LBS);
custo não entra no veredito (GPU skinning do Godot usa 4 ou 8 slots fixos).

## C4 — Diagnóstico automático (limiares declarados)
Influência significativa: w ≥ τ_w = 0.10.
Osso "errado/distante" para um vértice se qualquer uma:
- topologia: saltos no grafo do esqueleto entre o osso e o osso mais próximo
  do vértice (distância ao segmento) ≥ 2;
- distância: d_osso > max(2.5·d_min, d_min + 0.10 m).
Vértice "dominado" = o osso marcado é o de maior peso.
PASSA se, nos defeitos injetados (F1 coxa, F2 canela, F3 peito, F4 braço):
recall ≥ 0.95 por defeito, precisão ≥ 0.95 global, e 0 marcações nos pesos
verdade (falsos positivos = 0).

## C5 — Twist/helper bones do antebraço (torção da mão θ)
Configurações: T0_degrau, T0_linear, T1/T2/T3_linear, T2/T3_degrau.
PASSA em θ se: razão radial mínima ao longo do antebraço ≥ 0.85 E
sulco (queda local do raio, janela ±2 cm, relativa ao raio de repouso) ≤ 0.03.
Veredito na pose extrema θ = 150°. Teto = maior θ ∈ {60,90,120,150,180} que passa.
Recomendação: menor número de twist bones que passa em 150°; empate → linear.

## C6 — Corrida contínua de 60 s (somente Godot; desde o tick 0, sem descarte)
3600 ticks de física a 60 Hz, ciclando as 4 poses extremas com interpolação,
configuração recomendada em C3 aplicada aos pesos verdade+ruído.
PASSA se: 3600 ticks executados, 0 NaN/Inf, erro máximo vs. pesos sem limite
≤ 0.5 cm em todos os ticks, e 0 vértices marcados pelo diagnóstico.
Tempo por tick é reportado (informativo, CPU GDScript ≠ GPU).

## Veredito
Pela letra: cada critério é PASSA/FALHA conforme acima, sem ajuste posterior
de limiar. Resultados da réplica Python são indicativos; o veredito oficial
exige a execução Godot (C6 só existe no Godot).
