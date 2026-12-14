# Skin Weights Sandbox (Godot 4.7.2) — rodadas 1 e 2

Sandbox genérico e executável: geometria procedural (tubos por parte do corpo), esqueleto
humanoide de 17 ossos, LBS em CPU idêntico ao do Godot, **nenhum asset externo**.
Mede por região (`abdomen`, `peito`, `coxa`, `canela`, `pe`, `braco`, `antebraco`) e
por pose extrema (`ajoelhado`, `braco_atras`, `peito_fechado`, `torcao_antebraco`).

## Estado de execução (declaração explícita)

- **Godot NÃO foi executado** em nenhuma das duas rodadas: não há binário do Godot neste
  ambiente. Nenhum número deste README vem do Godot.
- **Réplicas Python executadas**: `tools/ref_python/sandbox_ref.py` (rodada 1) e
  `tools/ref_python/sandbox_r2.py` (rodada 2). Mesma matemática do GDScript, função por função.
  Números indicativos; o veredito oficial exige o Godot (inclusive o C6 de 60 s).
- Pré-registro: `CRITERIOS.md` (rodada 1, `fc617a0a…`) e `CRITERIOS_R2.md` (rodada 2,
  `1e37e530…`, gravado em `results/PREREG_R2_SHA256.txt` antes da primeira execução da
  rodada 2). Nenhum limiar foi alterado depois de rodar.

## Como rodar (comando exato)

```bash
unzip skin_weights_sandbox_patch.zip -d ~/sandboxes
cd ~/sandboxes/skin_weights_sandbox
godot --headless --path .                    # rodada 2 (padrão) + corrida contínua de 60 s
godot --headless --path . -- --rodada=1      # rodada 1, se quiser reproduzir
python3 tools/compare_r2.py                  # compara Godot × réplica (rodada 2)
```

Saídas da rodada 2: `results/godot/godot_r2_results.json`, `results/godot/resumo_godot_r2.md`,
`results/godot/c6_ticks_r2.csv` (3600 linhas, desde o tick 0). Outro diretório:
`-- --results=/abs/dir`. A réplica: `python3 tools/ref_python/sandbox_r2.py`
(≈ 30 s; saída `results/python_ref/python_ref_r2_results.json`).

# Rodada 2 — diagnóstico com contexto e costuras côncavas

## Como outras ferramentas fazem (pesquisa que definiu o desenho)

| Tema | Referência | Como entrou |
|---|---|---|
| Osso "mais próximo" ingênuo erra com braço pendurado | Maya documenta que, com os braços pendurados, os ossos do antebraço ficam perto do quadril e passam a influenciar indevidamente; *Closest in Hierarchy* existe para evitar, por exemplo, a coxa direita influenciando a esquerda [14] | linha de base `euclidiano` |
| Visibilidade / contenção no volume | Pinocchio (bone heat): o osso só aquece o vértice se o menor segmento vértice→osso estiver contido no volume do personagem; ossos empatados dividem a contribuição [15] | variante `visibilidade` |
| Distância geodésica volumétrica | Geodesic Voxel Binding (Dionne & de Lasa 2013; Maya): distância geodésica em voxels, desenhada para malhas não estanques e com vários componentes; exige ossos dentro do volume [16][17] | justificou trocar distância euclidiana por geodésica na **transferência** (consistência geodésica na superfície-fonte) |
| Pose de captura | Houdini liga por proximidade usando uma *capture pose* separável da pose de repouso; BBW/biharmonic em tetraedros é o padrão de qualidade [18][19]; trabalhos de skinning automático preferem pose com braços afastados do tronco [20] | variante `pose_ref` (braços 80°, coxas 20°) |
| Transferência robusta e axila/virilha | Abdrashitov et al. 2023: casamento por distância + normal, inpainting dos demais, suavização opcional nos não casados, que ajuda em axilas e virilha [3] | `robusta_consistente` = consistência geodésica + teste robusto + inpainting |

Escolha de implementação: **não** foi feito voxel geodésico completo (custo alto em GDScript
para 17 ossos × ~400 mil voxels). A geodésica entrou onde resolve a costura: Dijkstra limitado
nas arestas da malha-fonte. A visibilidade entrou no diagnóstico. Correção de meio gradiente
(`_mg`) é derivação própria, não vem de ferramenta: interpolação linear e média de expansões de
Taylor erram com sinais opostos em campos quadráticos; a média das duas é exata até 2ª ordem.

## Medições (réplica Python, indicativas)

### D — diagnóstico (F1–F4 injetados; precisão / falsos positivos em pesos corretos)

| Variante | loA precisão | loA FP verdade | hiA precisão | hiA FP verdade | recall F1–F4 |
|---|---|---|---|---|---|
| euclidiano (rodada 1) | 0.533 | 84 | 0.527 | 522 | hiA F1 = 0.939 |
| pose_ref | 0.727 | 36 | 0.744 | 200 | hiA F1 = 0.927 |
| **visibilidade** | **0.750** | **32** | 0.705 | 248 | **1.00 em todos** |

A visibilidade elimina a classe "braço pendurado perto do tronco" (−62% de FP em loA) sem
perder recall. Os FP que sobram são de **outras classes** (`results/python_ref/r2_analise_fp.txt`):

| Classe residual | loA | hiA | Causa |
|---|---|---|---|
| 2 saltos através de osso curto | 20 | 108 | baixo abdômen: osso visível mais próximo é a cabeça da coxa; coxa→pelve→coluna = 2 saltos (pelve tem 10 cm) |
| regra de distância (2.5×, +0.10 m) | 8 | 70 | topo do peito: clavícula é a referência e o peito fica "longe" |
| visibilidade bloqueada | 4 | 70 | tornozelo: tubo do pé (não soldado) sobreposto bloqueia a visão da canela; artefato do sandbox |

### T — transferência (pior caso entre os 3 casos)

| Método | pior deformação (cm) | **costura virilha-tronco (cm)** | pior erro de peso médio | condições que falham |
|---|---|---|---|---|
| projecao | 6.68 | 2.73 | 0.0364 | várias |
| robusta | 2.73 | 2.73 | 0.0244 | várias |
| projecao_regiao (rótulos) | 0.76 | 0.70 | 0.0214 | baixa→alta: c1, c4 |
| projecao_regiao_mg (rótulos) | 0.60 | 0.54 | 0.0182 | baixa→alta: c4 |
| consistente | 1.59 | 0.70 | 0.0214 | baixa→alta: c1, c2 (canela 1.6), c4 |
| robusta_consistente | 0.76 | 0.70 | 0.0214 | baixa→alta: c1, c4 |
| **robusta_consistente_mg** | **0.60** | **0.54** | **0.0182** | baixa→alta: **só c4** |

- Costura: alta→baixa caiu de 2.55 cm para **0.045 cm** (A) e 0.084 cm (B); baixa→alta 0.54 cm.
  A consistência reprojetou 28 (A), 56 (B) e 134 (baixa→alta) vértices.
- Baixa→alta: o meio gradiente leva o erro de peso médio de 0.0214 para **0.0182** (pior região:
  peito), sem afrouxar o limite de 0.02.
- `consistente` sem o passo robusto erra 1.6 cm na canela em baixa→alta; o teste de normal +
  inpainting ainda é necessário.
- A única falha restante (c4) é do **detector**, não da transferência: os 26 vértices extras
  marcados (274 contra 248 na verdade) são todos baixo abdômen com peso de coluna passando de
  0.10, a mesma classe "2 saltos através de osso curto" que já gera FP nos pesos corretos.

### R — regressão
Limites `max3_min0.01` e twist `T2_linear` reproduzidos: **PASSA**.

## Veredito pela letra (réplica; o oficial exige o Godot)

| Meta / critério | Resultado |
|---|---|
| D (precisão ≥ 0.90 e recall total, loA e hiA) | **FALHA**: nenhuma variante passa. Melhor: visibilidade (0.750 / 0.705, recall total). |
| T (c1–c4 nos 3 casos) | **FALHA**: nenhum método passa. `robusta_consistente_mg` e `projecao_regiao_mg` falham só em c4 (baixa→alta). |
| Meta 2: costura < 1 cm | atingida nas medições (0.045 / 0.084 / 0.54 cm), mas não vira PASSA porque T exige c1–c4 juntas |
| Meta 3: baixa→alta ≤ 0.02 | atingida nas medições (0.0182), mesma ressalva |
| R regressão | **PASSA** |
| C6 60 s | **não executado** (sem Godot) |

## Recomendação e teto honesto (interpretação, não altera o veredito)

1. **Transferência:** `robusta_consistente_mg`. Não exige rótulos de região e cumpre todas as
   condições geométricas (deformação ≤ 0.60 cm, costura ≤ 0.54 cm, peso ≤ 0.0182).
2. **Diagnóstico:** use `visibilidade` para triagem (recall total, metade dos FP). Teto atual:
   precisão ~0.70–0.75, limitada pela regra de "2 saltos" perto de ossos curtos e pela regra
   de distância no ombro. Peso sozinho não é o problema aqui; é a regra.
3. **Acoplamento a corrigir na rodada 3:** c4 usa o detector como juiz da transferência; enquanto
   o detector tiver FP perto de limiares, c4 penaliza mudanças de 0.01 no peso. Sugestões não
   pré-registradas: contar a pelve curta como "articulação" (salto através de osso < 2·d_ref vale
   1); referência por distância geodésica volumétrica (GVB), que também resolve o tornozelo
   sobreposto; regra de distância medida até a cabeça da junta, não ao segmento.
4. **Teto do skinning puro (herdado da rodada 1):** ajoelhado completo não passa com nenhum peso
   (≈ 45° de quadril e 75° de joelho). Exige osso auxiliar ou corretivo.

# Rodada 1

## Estrutura

```
project.godot, main.tscn
src/sk.gd      esqueleto, poses, FK, LBS (CPU), distância a segmento
src/geo.gd     malhas procedurais (alta/baixa densidade, deslocamento de forma), pesos verdade, ruído de pintura
src/grid.gd    grade uniforme com consulta EXATA de ponto mais próximo
src/xfer.gd    transferência: vizinho, projecao, projecao_regiao, robusta (+ inpainting)
src/exp.gd     E1..E5, métricas, diagnóstico
src/main.gd    orquestração (rodada 2 padrão; --rodada=1) + corrida contínua C6 (60 s, desde o tick 0)
src/r2_diag.gd   rodada 2: diagnóstico euclidiano / pose_ref / visibilidade
src/r2_xfer.gd   rodada 2: consistência geodésica, meio gradiente, teste robusto
src/r2_exp.gd    rodada 2: experimentos D, T, R
tools/ref_python/sandbox_r2.py   réplica da rodada 2
tools/compare_r2.py              Godot × Python (rodada 2)
tools/ref_python/sandbox_ref.py   réplica de referência
tools/compare_results.py          Godot × Python
CRITERIOS.md   critérios pré-registrados
```

## Como outras ferramentas fazem (pesquisa que definiu o desenho)

| Tema | Prática de referência | Como entrou no sandbox |
|---|---|---|
| Transferência | Blender Data Transfer: *Nearest Vertex*, *Nearest Face Interpolated*, *Projected Face Interpolated* [1]. Maya Copy Skin Weights: *Closest point on surface* (padrão) e associação de influências [2] | métodos `vizinho`, `projecao` e `projecao_regiao` (máscara por parte, como grupos de vértices / associação de influência) |
| Transferência robusta | Abdrashitov et al. 2023 (Epic): casa por distância e ângulo de normal, o resto recebe pesos por *inpainting*; padrão D = 0.05 × diagonal da caixa, Θ = 35° [3][4] | método `robusta` com os mesmos padrões; inpainting harmônico (simplificação declarada: Laplaciano de grafo uniforme em vez de cotangente + energia Laplaciana) |
| Suavização | Blender *Smooth Vertex Weights*: fator (0–1) × média dos vizinhos, repetido N iterações [5] | E2: fator 0.5, N ∈ {0..32}, raio k ∈ {1,2} anéis |
| Limites | Blender *Limit Total* (remove os menores até o limite) e *Clean* (remove abaixo do limiar) [6]; UE *EnforceMaxInfluences*/*Prune* e limiar mínimo [7][8]; Godot 4 armazena 4 ou 8 pesos por vértice (`ARRAY_FLAG_USE_8_BONE_WEIGHTS`) [9]; Unity 4 por padrão [10] | E3: máx. ossos {1,2,3,4,8} × peso mínimo {0..0.10}, sempre renormalizado |
| Twist/helper | LBS colapsa em torção ("candy wrapper"); na prática de rigs de jogo a torção cai linearmente do punho ao cotovelo, distribuída por vários twist bones [11][12][13] | E5: 0–3 twist bones, distribuição linear × degrau |
| Diagnóstico | Não há padrão de mercado; ferramentas usam proximidade (*closest joint*) [2] | E4: proximidade ao segmento do osso + saltos no grafo do esqueleto |

Armadilhas que a pesquisa apontou e o sandbox testa: transferência por proximidade pega a
superfície errada onde partes encostam (axila, virilha) [3]; limiar de peso alto demais
corta caudas legítimas [6][7]; uma única articulação com torção grande colapsa em LBS [11].

## Medições (réplica Python, indicativas)

Malhas: alta densidade 8204 vértices; baixa 1468 vértices. Erros de deformação vs. pesos
verdade na pose extrema (cm).

### E1 / C1 — transferência (pior erro de deformação por caso, cm; erro de peso médio máx. por região)

| Método | alta→baixa A | alta→baixa B (encostado) | baixa→alta A | Pior região |
|---|---|---|---|---|
| vizinho | 1.24 / 0.044 | 2.72 / 0.050 | 7.17 / 0.056 | peito, pé, coxa |
| projecao | 2.55 / 0.017 | **6.68** / 0.036 | 2.64 / 0.033 | braço (B), coxa (virilha) |
| projecao_regiao | **0.12** / 0.007 | **0.27** / 0.011 | **0.76** / 0.021 | braço |
| robusta | 2.55 / 0.021 | 2.72 / 0.024 | 2.64 / 0.022 | coxa (virilha) |

- A `robusta` corrige o caso braço↔tronco (braço B: 6.68 → 2.40 cm; peito B: 2.46 → 0.45 cm)
  porque rejeita o ponto cujas normais se opõem. **Não** corrige a costura virilha/tronco
  (2.55 cm): ali as normais concordam e o ponto errado é aceito.
- Diagnóstico nas saídas: 84–92 vértices marcados na malha baixa, 506–546 na alta. São os
  mesmos falsos positivos de E4 (lateral do tronco), não defeitos da transferência.

### E2 / C2 — suavização (pintura crua, b = 0.005 m) — tetos α por região

| Config | abdomen | peito | coxa | canela | pé | braço | antebraço | desvio vs. verdade |
|---|---|---|---|---|---|---|---|---|
| N0 (crua) | 0.5 | 1.0 | 0.25 | 0.75 | 0.5 | 0.25 | 1.0 | 0.059 |
| N1 k1 | 1.0 | 1.0 | 0.25 | 0.75 | 0.75 | 0.25 | 0.5 | 0.026 |
| N2 k1 | 1.0 | 1.0 | 0.5 | 0.75 | 1.0 | 0.25 | 0.25 | 0.036 |
| N4 k1 | 1.0 | 1.0 | 0.5 | 0.75 | 0.75 | 0.25 | 0.25 | 0.063 |
| N8 k1 | 1.0 | 1.0 | 0.25 | 0.5 | 0.75 | 0.25 | 0.25 | 0.105 |
| N32 k1 | 0.75 | 1.0 | 0.25 | 0.0 | 0.25 | 0.0 | 0.25 | 0.229 |
| N4 k2 | 1.0 | 1.0 | 0.25 | 0.5 | 0.75 | 0.25 | 0.25 | 0.126 |
| N32 k2 | 0.5 | 0.75 | 0.0 | 0.0 | 0.25 | 0.0 | 0.0 | 0.323 |
| verdade b=0.05 | 1.0 | 1.0 | 0.5 | 0.5 | 1.0 | 0.25 | 0.25 | — |

Ajoelhado a 100% (P5 da razão radial / % de triângulos invertidos / P1 da razão de aresta):
coxa 0.45 / 4.2% / 0.76 crua → 0.44 / 0% / 0.47 com N4. A suavização remove os vincos
(triângulos invertidos), mas **não** recupera o volume do quadril dobrado. Suavizar demais
(N ≥ 8, ou k = 2) piora volume e torção do antebraço.

### E3 / C3 — limites de influência (base: 2.38 influências/vértice em média, máx. 4)

| Config | passa | influências médias | pior erro (cm) |
|---|---|---|---|
| máx. 2 | não | 1.90 | 1.92 (pé) |
| máx. 3, mín. 0–0.01 | sim | 2.29–2.34 | 0.38 (abdômen) |
| máx. 4, mín. 0.01 | sim | 2.33 | 0.06 |
| qualquer, mín. ≥ 0.02 | não | 1.31–1.33 | 1.92 (pé) |

O peso mínimo pesa mais que o número de ossos: cortar a 0.02 já remove caudas legítimas do
blend tornozelo/pé.

### E4 / C4 — diagnóstico (τ_w = 0.10; topologia ≥ 2 saltos; distância > max(2.5·d_min, d_min + 0.10 m))

- Recall de 1.00 nos 4 defeitos injetados: F1 coxa (coxa R na coxa L), F2 canela (pé na
  canela), F3 peito (braços no centro do peito), F4 braço (peito no braço; 20/20 dominados).
- **Precisão 0.53; 84 falsos positivos em pesos corretos**, todos na lateral do tronco
  (abdomen 40, peito 44): com o braço pendurado, o osso do braço/antebraço fica mais perto
  da lateral do tronco e do quadril do que a coluna, e a regra de proximidade passa a
  considerar a coluna como "osso errado".

### E5 / C5 — twist do antebraço (razão radial mínima / sulco)

| Config | 90° | 150° | 180° | Teto |
|---|---|---|---|---|
| T0 degrau (blend só no punho) | 0.71 / 0.29 | 0.26 / 0.74 | 0.00 / 1.00 | nenhum |
| T0 linear | 0.71 / 0.01 | 0.26 / 0.04 | 0.00 / 0.16 | 60° |
| T1 linear | 0.92 / 0.01 | 0.79 / 0.02 | 0.71 / 0.04 | 120° |
| **T2 linear** | 0.97 / 0.01 | **0.91 / 0.02** | 0.87 / 0.033 | **150°** |
| T3 linear | 0.98 / 0.01 | 0.95 / 0.02 | 0.92 / 0.032 | 150° |
| T2 degrau | 0.97 / 0.03 | 0.91 / 0.09 | 0.87 / 0.13 | 60° |
| T3 degrau | 0.98 / 0.02 | 0.95 / 0.05 | 0.92 / 0.08 | 90° |

Sanidade: LBS explícito numa malha de tubo = fórmula fechada |cos(θ/2)| (0.2588 a 150°).

## Veredito pela letra (réplica Python; o oficial exige o Godot)

| Critério | Resultado |
|---|---|
| C1 transferência | **FALHA**: nenhum método passa. A condição 3 (0 marcados) é impossível enquanto C4 tiver falsos positivos. Condições 1–2: só `projecao_regiao` passa nos dois casos alta→baixa; em baixa→alta falha por 0.0014 no erro de peso médio (0.0214 > 0.02). |
| C2 suavização | Recomendado pela regra: **N0 k1** (menor teto 0.25 em todas as configs ≤ N8; o desempate escolhe o menor N). |
| C3 limites | **máx. 3 ossos, peso mínimo 0.01**. |
| C4 diagnóstico | **FALHA** (precisão 0.53 < 0.95; 84 falsos positivos > 0). |
| C5 twist | **T2 linear** (2 twist bones, distribuição linear); teto 150°. |
| C6 60 s | **Não executado** (sem Godot). |

## Recomendação técnica e tetos

Esta seção é interpretação. Ela não altera os vereditos acima.

1. **Transferência:** use projeção na superfície **restrita por região/máscara**
   (grupos de vértices por parte). Foi o único método abaixo de 1 cm em todos os casos.
   Nunca use vizinho mais próximo de malha esparsa para densa (até 7.2 cm). A robusta é a
   melhor opção sem rótulos onde as superfícies se encaram (axila), mas não resolve costuras
   (virilha, tornozelo).
2. **Limites:** 4 slots (o formato padrão do Godot); a regra mínima é 3. Peso mínimo ≤ 0.01.
   Teto: limiar ≥ 0.02 gera ≈ 1.9 cm no tornozelo/pé. 8 slots não trouxe ganho mensurável aqui.
3. **Suavização:** 1–2 passadas, k = 1, fator 0.5, aplicadas **só onde há vinco**. Mais
   de 4 passadas tira volume e borra a torção. Teto: suavização não leva o
   ajoelhado acima de α ≈ 0.5 (quadril ~45°, joelho ~75°).
4. **Twist:** 2 twist bones no antebraço com pesos lineares (rampas sobrepostas, nunca
   faixas rígidas). Teto 150°; a 180° o sulco passa do limite (0.033 > 0.03). Faixas rígidas
   ("degrau") criam sulco mesmo com o mesmo número de ossos.
5. **Diagnóstico:** a regra detecta os 4 tipos de defeito (recall 1.0), mas não deve rodar
   na pose de bind com os braços junto ao tronco. Sugestão não pré-registrada, a validar:
   medir distâncias numa pose com os braços abertos, ou restringir por máscara de região.
6. **Teto do LBS:** na pose ajoelhada completa, coxa e canela ficam com P5 radial 0.42–0.49
   com qualquer peso testado. Pesos sozinhos não seguram essa pose; é preciso helper bone ou
   corretivo.

### Sintomas relatados → o que o sandbox mostra

| Sintoma | Mecanismo reproduzido |
|---|---|
| canelas/pés torcem para fora ajoelhada | peso do pé subindo na canela (F2) ou transferência na costura do tornozelo (`vizinho`: 1.24 cm no pé) |
| coxa puxada por osso vizinho | coxa oposta na face interna (F1); nas coxas encostadas (B), `vizinho` = 2.72 cm |
| peito colapsa para o centro | pesos de braço no centro do peito (F3); `projecao` no caso B = 2.46 cm no peito |
| braço some atrás do tronco | peso do peito no braço (F4, dominado em 20/20); `projecao` no caso B = 6.68 cm no braço |

## Histórico e limitações declaradas

- Primeira execução da réplica: braço e topo da perna estavam modelados **por dentro do
  tronco** (tubos interpenetrados). Isso é defeito do sandbox, porque malhas reais são
  soldadas. Corrigido (ombro em x = 0.21, tronco de y = 0.97, topo da perna em y = 0.97) e
  executado de novo. Nenhum limiar foi alterado. Os números acima são da segunda execução.
- Partes são tubos abertos não soldados: as costuras virilha/tronco e tornozelo/pé
  exageram casos reais de costura.
- Volume medido por razão radial ao eixo da cadeia (proxy), não por volume fechado.
- LBS em CPU (GDScript) reproduz a fórmula do Godot, mas não o caminho GPU. O tempo por tick em C6 é informativo.
- Godot usa `Vector3` float32 e a réplica float64. Diferenças pequenas são esperadas; use
  `tools/compare_results.py`.

## Fontes

1. Blender Manual — Data Transfer Modifier: https://docs.blender.org/manual/en/4.5/modeling/modifiers/modify/data_transfer.html
2. Autodesk Maya — Copy Skin Weights options: https://help.autodesk.com/cloudhelp/2023/ENU/Maya-CharacterAnimation/files/GUID-23A76179-A77B-4595-823D-59EA028F0298.htm
3. Abdrashitov, Raichstat, Monsen, Hill. *Robust Skin Weights Transfer via Weight Inpainting*, SIGGRAPH Asia 2023 TC: https://www.dgp.toronto.edu/~rinat/projects/RobustSkinWeightsTransfer/ (preprint: …/preprint.pdf)
4. Código de referência: https://github.com/rin-23/RobustSkinWeightsTransferCode
5. Blender Manual — Weight Paint editing (Smooth, Clean): https://docs.blender.org/manual/en/dev/sculpt_paint/weight_paint/editing.html
6. Blender Manual — Clean Up (Clean Vertex Group Weights, Limit Total): https://www.blender.org/manual/en/scene_layout/object/editing/cleanup.html
7. Unreal Engine API — USkinWeightModifier (EnforceMaxInfluences / Prune): https://dev.epicgames.com/documentation/unreal-engine/API/Plugins/SkeletalMeshModifiers/USkinWeightModifier?lang=en-US
8. Unreal Engine — Skeletal Mesh Rendering Paths (influências fixas 4/8, ilimitadas): https://dev.epicgames.com/documentation/en-us/unreal-engine/skeletal-mesh-rendering-paths-in-unreal-engine
9. Godot docs — Mesh (ARRAY_WEIGHTS 4 ou 8; ARRAY_FLAG_USE_8_BONE_WEIGHTS): https://docs.godotengine.org/de/stable/classes/class_mesh.html
10. Unity — BoneWeight (4 pesos, ordem decrescente, soma 1): https://docs.unity3d.com/kr/2019.4/ScriptReference/BoneWeight.html
11. Autodesk Maya — Smooth skinning methods (efeito candy wrapper): https://download.autodesk.com/us/maya/2011help/files/WS1a9193826455f5ff-72a156fc122ce7955e0-7e69.htm
12. Polycount — twist contínuo do punho ao cotovelo; vários twist bones: https://polycount.com/discussion/comment/2562269/
13. *Spring Rigs for Skinning* (MIG 2019) — colapso por torção e perda de volume em LBS: https://www.cs.ucdavis.edu/~neff/papers/mig19-springs.pdf
14. Autodesk Maya — Bind methods for smooth skinning (Closest Distance × Closest in Hierarchy; braço pendurado): https://help.autodesk.com/cloudhelp/2016/ENU/Maya/files/GUID-EEFC3BE1-B386-4664-BD19-8688C58D1618.htm e Bind Skin Options: https://help.autodesk.com/cloudhelp/2017/ENU/Maya/files/GUID-CF2C698A-44BB-4CA0-BCB9-DB36500DA812.htm
15. Baran & Popović, *Automatic Rigging and Animation of 3D Characters* (Pinocchio, SIGGRAPH 2007), seção de bone heat: https://people.csail.mit.edu/ibaran/papers/2007-SIGGRAPH-Pinocchio.pdf
16. Dionne & de Lasa, *Geodesic Voxel Binding for Production Character Meshes* (SCA 2013): https://diglib.eg.org/handle/10.2312/15001
17. Autodesk Maya — Geodesic Voxel binding: https://help.autodesk.com/cloudhelp/2017/ENU/Maya/files/GUID-5EFDB81B-E332-4D6C-B1BB-0B989AD2F2C7.htm
18. SideFX Houdini — Capture weights / capture pose: https://sidefx.com/docs/houdini/character/object_level/captureregions.html
19. SideFX Houdini — KineFX capture (Biharmonic × Proximity): https://sidefx.com/docs/houdini/character/kinefx/capture.html
20. *SkinCells: Sparse Skinning using Voronoi Cells* (pose com braços afastados; comparação com BBW no Houdini): https://arxiv.org/pdf/2506.14714
21. Godot 4.7 — PackedFloat64Array (arrays empacotados passados por referência): https://docs.godotengine.org/en/4.7/classes/class_packedfloat64array.html
