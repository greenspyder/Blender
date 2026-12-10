# Ativar os ossos DEF-ass.L/R como suporte de skinning (agente de reposicao, "Corpo Redondo")

- **Data:** 2026-12-10 ~09:15–09:25 (America/Sao_Paulo). **Tema:** Fidelidade V30.
- **Base:** branch `rose/menu-v2`, HEAD remoto reconfirmado `12a75ce`
  (`git ls-remote` — a tarefa citava `12a75ce` e ele continua a ponta da
  branch; o HEAD `64d547e` do `ls-remote` e de outra branch).
  Worktree limpa `phase-2-2/scratch/corpo-redondo-assbones/`, detached `12a75ce`.
- **Veredito geral: ROTA REFUTADA — NENHUM COMMIT.** Dar peso real a
  `DEF-ass.L/R` **piora** o erro de deformacao da pelve contra a referencia
  full-matrix do Blender em todas as poses e em todas as massas testadas —
  e nem o teto teorico (LSQ sem restricao nenhuma, com as colunas ass)
  remove a cauda da amazon. Os ossos `DEF-ass` sao ossos de controle/jiggle
  herdando o pitch da coluna, nao ossos de skinning: a transformacao deles
  nao acompanha a ndega. A rota de pesos esta agora esgotada em todas as
  variantes testadas (snap, pesos do Blender, ajuste por minimos quadrados,
  ativar os ossos proprios).

## 0. Notas de base (o que nao existe / o que mudou desde a tarefa)

- **`BUTTOCKS_FIX_REPORT.md` (agente 1) nao existe em disco** — procurado em
  toda `~/workspace/rose-1.4.10` (so existe a citacao a ele nos relatorios
  dos agentes 2 e 3). As conclusoes do agente 1 foram usadas via os resumos
  em `XTERM_REPORT.md` §1/§8 e `WEIGHTS_FIX_REPORT.md` §7.
- `12a75ce` difere de `c1e5cd9` **so em `hibana_ride.gd`** (14 linhas, fix do
  engajamento da `ride`). Verificado por SHA: GLB `hibana.glb` identico e
  as 4 poses `amazon/boner/cum/blow` identicas — todos os numeros dos
  agentes 2–3 continuam validos no HEAD atual, e a baseline abaixo os
  reproduz exatamente.
- Integracao bind+absoluto em andamento em `scratch/bindabs/` (arquivos
  `*_abs_new.json`, `compute_delta_pose.py`, `kabsch_check.py`) — rota
  distinta, nao duplicada nem tocada. A worktree `scratch/bindabs-work/`
  esta parada em `c1e5cd9`.
- O `git worktree add` desta tarefa levou ~6,5 min (checkout lento); um
  `git status` rodado no meio do checkout mostrou o estado transitorio
  (tudo `D` + `??`). Apos a conclusao: worktree limpa, so os 2 arquivos
  de scratch abaixo como untracked. Nada foi corrompido.

## 1. Fato de base confirmado

`DEF-ass.L/R` existem nos joints do GLB (927 ossos) e tem entradas
`BASE_POSE` nas 7 poses, mas **peso zero em todos os 27.161 vertices**.
Origens no bind: `L (0,0962; 1,0522; 0,0013)`, `R (-0,0962; 1,0522; 0,0013)`,
pai `DEF-spine` (mesmo pai de `DEF-pelvis.L/R`). Rotacao local de repouso
140,5° — osso com roll grande, como os demais DEF. Escalas no `BASE_POSE`
atual: 0,79–0,93 (amazon/cum ~0,79; blow ~0,85; ass/boner/ride ~0,93) —
**o "0,59 que encolheria 41%" do relatorio GLB §3c era da pose `ass`
antiga (6a7042d) e nao vale mais**; as escalas singulares do delta `D`
medido sao 0,99–1,06. A refutacao abaixo nao depende de escala: depende
de rotacao.

## 2. Teste 1 — probe: o osso ass acompanha a ndega? NAO

`P_b` = vertice movido so pelo osso `b`; `|P_b - V_stage|` na pelve
(1.076 verts), mediana/p90 mm:

| pose | pelvis.L/R | spine | thigh.L | ass.L | ass.R |
|---|---|---|---|---|---|
| amazon | 15,7/72,0 | 15,8/71,7 | 148,2/251,3 | **180,9/288,2** | **138,8/227,4** |
| boner | 19,0/111,2 | 19,1/111,3 | 191,1/313,6 | **217,4/346,5** | **221,0/356,9** |
| cum | 16,1/86,6 | 18,7/85,7 | 162,6/247,7 | **200,6/317,2** | **130,0/264,4** |
| blow | 15,8/67,7 | 15,8/67,7 | 171,6/243,6 | **155,0/215,6** | **124,0/224,4** |

Um osso de skinning bom (pelve/coluna) preve a posicao final a ~16–19 mm
(mediana); o ass erra 124–221 mm — na mesma faixa ruim da coxa, que
gira a perna longe da pelve. A rotacao do delta `D = G_stage . IBM` do ass
(88–153°) nao e diagnostica por si: pelve/coluna tambem rodam 90–124°
(herdam o pitch do tronco nas poses curvadas). O diagnostico e a
distancia: o ass nao carrega a ndega.

Alinhamento do residual `r = V_B1c - V_stage` com a direcao ass
`d = P_ass - V_stage`: cos mediano −0,50…+0,48 (ruido, troca de sinal por
pose/lado); peso otimo escalar `w_opt` −0,015…+0,002 (≈ 0 ou negativo);
residuo apos `w_opt`: amazon p90 28,6→27,98 (com peso **negativo**),
demais poses sem mudanca. Nao ha alavanca nem na direcao.

## 3. Teste 2 — teto: LSQ irrestrito COM colunas ass (in-sample, 4 poses)

Menor erro que QUALQUER vetor de pesos consegue (negativos permitidos,
soma livre), erro RMS por vertice na pelve, med/p90 mm:

| pose | base | teto sem ass (agente 3) | teto COM ass |
|---|---|---|---|
| amazon | 4,6 / 28,6 | 3,95 / 24,21 | **3,07 / 22,91** |
| boner | 0,14 / 0,83 | 0,97 / 4,19 | 1,04 / **5,33** (piora) |
| cum | 1,38 / 2,90 | 1,66 / 4,24 | 1,81 / **4,63** (piora) |
| blow | 0,15 / 0,43 | 0,88 / 3,91 | 1,01 / 3,81 |

A amazon ganha 5% no p90 (24,21→22,91) ao custo de degradar `boner`/`cum`;
a cauda da amazon (180 verts >20 mm) fica em p90 34,07→33,37 mm — nao
some. O proprio otimo irrestrito quase nao usa os ass: `|w_ass|` somado
por vertice med 0,021, p90 0,068, max 0,269; so 53/1.076 verts com
`|w_ass|>0,1`. O residuo esta fora do span de TODAS as transformacoes de
osso, incluindo as do ass.

## 4. Teste 3 — autorado: pesos por geometria (a hipotese da tarefa)

`w_ass = alpha . exp(-d²/2σ²)`, σ=80 mm, lado por sinal de x no bind,
massa tomada proporcional dos demais pesos, soma 1, 4 slots preservados
(substitui a menor influencia). Erro da pelve vs B1c, med/p90 mm:

| alpha | amazon | boner | cum | blow |
|---|---|---|---|---|
| base | 4,6 / 28,6 | 0,14 / 0,83 | 1,38 / 2,90 | 0,15 / 0,43 |
| 0,1 | 5,93 / 29,34 | 3,18 / 6,47 | 3,07 / 6,10 | 2,19 / 5,13 |
| 0,2 | 8,69 / 29,30 | 7,83 / 15,30 | 6,76 / 11,96 | 5,80 / 11,56 |
| 0,3 | 12,45 / 33,18 | 12,92 / 23,70 | 10,25 / 18,30 | 9,36 / 17,53 |
| 0,5 | 20,51 / 43,98 | 23,72 / 41,11 | 17,42 / 30,80 | 17,22 / 28,87 |

**Piora monotona em todas as poses e em todos os alphas**, mesmo no
menor (0,1: boner med 0,14→3,18 mm, 23× pior; cum 1,38→3,07; blow
0,15→2,19; amazon med 4,6→5,93, p90 sem melhora). Deslocamento na pelve
(α=0,1: med 2,62 / p90 5,25 / max 14,45 mm; α=0,5: max 77,7 mm) — ordem
de grandeza visivel e destrutiva, nao de correcao. Redondeza V-VAL-21
(amazon, quadro da coluna): `round_xy` 0,670→0,669/0,661/0,655/0,651
(B1c 0,693 — afasta); `plateau` 0,10→0,05 (piora); `cleft` 103,1→109,6/
106,5/101,8/89,2 mm (B1c 84,9 — so se aproxima em α=0,5, com o erro
explodido). Os pesos sao autorados so por geometria (sem ajuste por
pose), logo a avaliacao por pose JA e o teste de generalizacao — nao ha
overfitting a explicar a piora.

## 5. Por que nao ha commit — e por que nao ha renders

- Nenhuma das tres provas mostra melhora em nenhuma pose; a melhor
  variante autorada (α=0,1) ja degrada as tres poses quase-exatas e nao
  move a cauda da amazon. Nao ha nada provado pose a pose para commitar.
- Sem renders: nao ha candidato a renderizar. A regra "renderizar e
  olhar antes de commitar" aplica-se a commits; aqui nao ha commit, e
  o que um render mostraria esta limitado pelos numeros: deslocamento
  de ate 14–78 mm numa regiao cuja metrica de redondeza piora em todas
  as medidas ( §4) — um render so confirmaria uma degradacao ja medida
  em tres testes independentes. (Precedente: agente 3, mesma justificativa.)
- A worktree esta limpa (so os 2 arquivos de scratch, untracked).

## 6. O que falta / proximos passos (fora desta rota)

1. A rota de pesos esta **esgotada em todas as variantes**: snap (agente 2),
   pesos do Blender (relatorio GLB), ajuste por minimos quadrados com o
   suporte atual (agente 3) e ativar `DEF-ass.L/R` (este relatorio).
   **Nao re-tentar outra variante de pesos.**
2. O que resta para o defeito: reshape da forma de repouso (a traseira da
   `base` e 0,65 no Blender tambem — fora do escopo, e reshape) e/ou
   bind+absoluto (agente 2 §6, em andamento em `scratch/bindabs/`).
3. A cauda da amazon (p90 28,6 mm, 180 verts >20 mm) continua sendo o
   unico erro de deformacao com magnitude visivel — e nem o teto com os
   ossos ass a remove (22,9 mm). Se o bind+absoluto nao a resolver, ela
   e piso do metodo delta.
4. Validação no Galaxy S25 continua pendente para tudo (headless nao aprova).

## 7. Artefatos

- `phase-2-2/scratch/corpo-redondo-assbones/assbones_test.py` — os tres
  testes (probe + teto + autorado), base 12a75ce, com assercao de que GLB
  e as 4 poses sao identicas a c1e5cd9.
- `phase-2-2/scratch/corpo-redondo-assbones/assbones_results.json` —
  todos os numeros deste relatorio.
- Este relatorio: `phase-2-2/ASSBONES_FIX_REPORT.md`.

## 8. O que aprendi (duravel)

- **"Osso proprio da regiao" nao implica "osso que carrega a regiao".**
  `DEF-ass` existe no rig, tem pose e tem origem dentro da ndega — e
  mesmo assim o seu `P_b` fica a 124–221 mm da posicao final, porque ele
  e um osso de controle/jiggle que herda o pitch da coluna e gira em
  torno de uma origem que nao e o centro de rotacao da massa. O teste
  barato antes de autorar qualquer peso e `|P_b - V_stage|` com os
  controles bons (pelve/coluna ~16 mm) ao lado: se o candidato esta na
  faixa da coxa, nao ha peso que salve.
- **A rotacao do delta nao diagnostica nada sozinha.** Pelve e coluna
  tambem rodam ~90–124° nas poses curvadas; o que distingue um osso de
  skinning e a distancia do ponto previsto, nao o angulo.
- **O teto irrestrito e o teste que mata a rota em um passo.** Se nem
  pesos negativos e soma livre, com as colunas novas, movem a cauda, nao
  adianta autorar perfis geometricos — eles so podem ficar abaixo do teto.
- **A armadilha do relatorio GLB §3c mudou de numero, nao de conclusao.**
  A escala 0,59 era da pose antiga; hoje e 0,79–0,93 e o delta tem escala
  ~1,0. A refutacao veio pela rotacao/direcao, nao pela escala — conferir
  o numero atual antes de citar a armadilha antiga.
