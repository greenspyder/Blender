# Critérios pré-registrados — RODADA 2 (escritos ANTES de qualquer execução da rodada 2)

Data: 2026-12-13. Hash SHA-256 gravado em `results/PREREG_R2_SHA256.txt` antes da
primeira execução (Python ou Godot) do código da rodada 2. Convenções, regiões, poses
extremas, malhas (hi0, lo0, loA, loB, hiA), pesos verdade (b = 0.05 m) e defeitos
injetados F1–F4 são os da rodada 1 (`CRITERIOS.md`), inalterados.

## D — Diagnóstico com contexto (meta 1)
Regra base inalterada: τ_w = 0.10; osso marcado se saltos(osso, osso_ref) ≥ 2 ou
d_osso > max(2.5·d_ref, d_ref + 0.10 m), onde osso_ref/d_ref = osso "mais próximo"
segundo a variante:
- `euclidiano` — rodada 1 (distância euclidiana em repouso). Linha de base.
- `pose_ref` — distâncias medidas numa pose de referência: upperarm_L/R abduzido 80°
  (eixo Z, espelhado), thigh_L/R abduzido 20° (eixo Z, espelhado); posições dos
  vértices posadas com os PRÓPRIOS pesos em teste; ossos posados.
- `visibilidade` — estilo Pinocchio: osso elegível como referência só se
  (C − v)·n_v < 0 e o segmento de (v − 0.001·n_v) até C (ponto mais próximo no osso)
  não cruza nenhum triângulo da malha. Sem osso elegível → cai no euclidiano.
  d_ref = distância euclidiana ao osso elegível mais próximo.
Uma variante PASSA se, em loA E em hiA: precisão ≥ 0.90 E recall = 1.00 em cada um
de F1, F2, F3, F4. Recomendação: maior precisão mínima (entre loA e hiA) entre as que
passam; empate (±0.01) → `visibilidade`. Se nenhuma passa: "nenhuma".

## T — Transferência em costura côncava e baixa→alta (metas 2 e 3)
Casos: alta_baixa_A, alta_baixa_B, baixa_alta_A (rodada 1).
Métodos: `projecao`, `projecao_regiao`, `robusta` (linhas de base), e os novos
`consistente` e `robusta_consistente`; cada um também na variante `_mg`
(correção de meio gradiente). Parâmetros fixados agora:
- Consistência geodésica: âncora a_i = vértice-fonte de maior baricêntrica do ponto
  casado. Para cada vizinho j no anel-2 do alvo, consistente se
  dist_geodésica_fonte(a_i, a_j) ≤ G_ij = 2·|p_i − p_j| + 2·h_src
  (h_src = aresta média da fonte; geodésica = Dijkstra nas arestas da fonte).
  Inconsistente se 2·(nº consistentes) < nº de vizinhos. Inconsistente → reprojeta só
  em triângulos-fonte cujos 3 vértices estão a geodésica ≤ R das âncoras dos vizinhos
  inconsistentes, R = 2·max|p_i − p_j| + 2·h_src.
- `robusta_consistente`: consistência, depois teste robusto (D = 0.05·diag, 35°) e
  inpainting harmônico dos não casados (como na rodada 1).
- Meio gradiente: gradiente de peso por vértice-fonte por mínimos quadrados no anel-1,
  regularização λ = 1e-3·média|d|²; w(q) = Σ b_k (w_k + ½ g_k·(q − p_k)); recorta < 0 e
  renormaliza.
Um método PASSA se, nos 3 casos:
1. erro de peso médio (½Σ|w − w*|) ≤ 0.02 em todas as regiões;
2. deformação máxima ≤ 1.0 cm em todas as regiões, nas 4 poses extremas;
3. costura virilha-tronco (vértices das partes tronco/perna com |y_repouso − 0.97| ≤ 0.06 m):
   deformação máxima ≤ 1.0 cm nas 4 poses;
4. diagnóstico (variante recomendada em D; se "nenhuma", `visibilidade`) marca na saída
   ≤ o que marca nos pesos verdade do mesmo alvo.
Recomendação: entre os que passam, os que não exigem rótulos de região primeiro; depois
menor pior deformação; empate (±0.05 cm) → o mais simples (sem `_mg`, sem `robusta`).
Se nenhum passa: "nenhum", e listar o melhor por condição sem promovê-lo.

## R — Regressão (meta 4)
E3 (limites) e E5 (twist) com as regras da rodada 1 devem reproduzir:
`max3_min0.01` e `T2_linear`. Caso contrário, regressão FALHA.

## C6 — Corrida contínua de 60 s (só Godot; desde o tick 0, sem descarte)
Como na rodada 1, com a condição de diagnóstico trocada para: marcações (variante de D)
nos pesos limitados ≤ marcações nos pesos verdade da mesma malha.

## Teto
O E2 (suavização) não é reexecutado; o teto da rodada 1 (ajoelhado α ≈ 0.5) é declarado
como herdado. Qualquer critério que falhe é reportado como teto do que a técnica testada
não resolve.

## Veredito
Pela letra, sem ajuste posterior de limiar. A réplica Python é indicativa; o oficial
exige a execução Godot.
