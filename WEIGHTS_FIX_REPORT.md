# Fix da bunda quadrada — ajuste analítico de pesos de skinning (agente 3/7, "Corpo Redondo")

- **Data:** 2026-12-10 ~09:00–09:30 (America/Sao_Paulo). **Tema:** Fidelidade V30.
- **Base:** branch `rose/menu-v2`, HEAD remoto reconfirmado `c1e5cd9` (`git ls-remote`
  + worktree limpa `phase-2-2/scratch/corpo-redondo-weights/`, detached `c1e5cd9`, 0 pendências).
- **Veredito geral: ROTA REFUTADA — NENHUM COMMIT.** O ajuste analítico de pesos por
  vértice (mínimos quadrados, mesmo suporte de ossos, soma 1, ≥ 0) **não melhora** o
  erro de deformação da pelve contra a referência full-matrix do Blender — nem
  in-sample, nem leave-one-pose-out, nem com pesos sem restrição nenhuma
  (negativos permitidos, soma livre). O erro vive no cross-term (malha frame-2 vs
  bind), que nenhum vetor de pesos consegue expressar. Os pesos estão esgotados
  como rota de fix — somando-se ao snap (agente 2) e à troca pelos pesos do
  Blender (relatório GLB). O defeito visível continua sendo propriedade da fonte
  + cross-term, não dos pesos.

## 1. O que foi feito (cadeia validada antes do fit)

Parse FRESH do `hibana.glb` de `c1e5cd9` (nada reutilizado do npz `c4b946f` sem
checar): 27.161 verts, 927 ossos, malha `Plane.017`. Verificações:

| Checagem | Resultado |
|---|---|
| `pos0` c1e5cd9 vs c4b946f na pelve (máscara DEF-pelvis.L/R w>0,25) | **0 verts mudados, desvio máx 0,000 mm** — o patch de seios do `c1e5cd9` (y 1,24–1,42) não toca a pelve; os 1.113 verts mudados são só peito (máx 67,8 mm) |
| `V_stage` (BASE_POSE commitada → LBS) vs `meshes_<pose>.npz` `V_delta` | med/p90 **0,00/0,00 mm** (máx 70–99 mm = só os verts de peito do reshape) |
| Baseline pelve vs B1c, por vértice | **Reproduz o agente 2 exatamente:** amazon 4,6/28,6; boner 0,14/0,83; cum 1,38/2,9; blow 0,15/0,43 (med/p90 mm) |
| Métricas V-VAL-21 (quadro da coluna) baseline | **Reproduzem o agente 1 exatamente:** amazon stage round_xy 0,670, plateau 0,10, cleft 103,1 mm; boner 0,786/0,20/72,1; cum 0,668/0,15/45,6; blow 0,637/0,10/20,2 |

Região do fit: **1.076 verts** (DEF-pelvis.L/R w>0,25). Suporte por vértice: os
mesmos ossos de sempre (pelvis.L/R ~0,49; spine.001 ~0,21; thigh.L/R ~0,28;
spine ~0,14; spine.002 ~0,06), máx 4 influências, pesos somam 1. `DEF-ass.L/R`
continuam com peso zero (não tocados — dar peso a eles divergiria do Blender,
relatório GLB §3c). `ride` fora do treino (BASE_POSE mudou no revert `2288025`;
referência Blender pós-revert incerta); `base` fora (repouso: pesos não fazem nada).

## 2. O fit (NNLS por vértice, 4 poses × 3 coords = 12 equações, ≤4 incógnitas)

Alvo: `V_B1c` (construção full-matrix validada, `M_pose·inv(M_bake)·G_rest`,
com `Tc=-t_root`). Regularização para `w0` varrida em λ ∈ {0, 1e2, 1e3, 1e4, 1e5}.

### Leave-one-pose-out (o teste que decide) — erro por vértice na pelve, med/p90 mm

| λ | retida: amazon | retida: boner | retida: cum | retida: blow | p90 médio |
|---|---|---|---|---|---|
| base | 4,6 / 28,6 | 0,14 / 0,83 | 1,38 / 2,90 | 0,15 / 0,43 | **8,19** |
| 0 | 4,7 / 28,28 | 0,76 / 2,86 | 2,05 / 9,33 | 0,70 / 4,75 | 11,30 |
| 1e2 | 4,7 / 28,25 | 0,72 / 2,77 | 1,85 / 8,75 | 0,67 / 4,17 | 10,99 |
| 1e3 | 4,69 / 28,32 | 0,64 / 2,57 | 1,82 / 7,53 | 0,62 / 2,77 | 10,30 |
| 1e4 | 4,65 / 28,55 | 0,41 / 1,86 | 1,65 / 5,24 | 0,38 / 1,89 | 9,39 |
| 1e5 | 4,61 / 28,62 | 0,21 / 0,91 | 1,36 / 3,03 | 0,20 / 0,77 | 8,33 |

Leitura: **nenhum λ melhora o LOO.** O melhor λ (1e5, o mais regularizado — i.e.
o mais próximo dos pesos originais) ainda fica **pior que a base** (p90 médio
8,33 vs 8,19). Sem regularização o fit **piora** as poses retidas (boner p90
0,83→2,86; cum 2,90→9,33; blow 0,43→4,75): os pesos ajustados numa pose
sobrecarregam as outras — overfitting ao loss TRS da pose de treino. A amazon,
única pose com cauda real, **não melhora em nenhum λ** (p90 28,6→28,3 no melhor caso).

### In-sample (4 poses, λ=1e5) — med/p90 mm

| Pose | Base | Fit | Δp90 |
|---|---|---|---|
| amazon | 4,6 / 28,6 | 4,54 / 28,13 | −0,5 mm (−1,6%) |
| boner | 0,14 / 0,83 | 0,20 / 0,87 | +0,04 mm (piora) |
| cum | 1,38 / 2,90 | 1,32 / 2,88 | −0,02 mm |
| blow | 0,15 / 0,43 | 0,19 / 0,73 | +0,30 mm (piora) |

Desvio de pesos do fit: med 0,001, p90 0,008, máx 0,022 — **o ótimo fica
colado nos pesos originais**. Deslocamento causado nos verts da pelve: med
0,05–0,07 mm, p90 ≤1,1 mm, máx 3,7 mm — abaixo da visibilidade de render.
Redondeza (quadro da coluna) antes→depois: amazon round_xy 0,670→0,670,
round_xz 0,816→0,816, plateau 0,10→0,10, cleft 103,1→102,1 mm; boner/cum/blow
idênticos a 3 casas. Vinco (mudança): med/p90 **0,0/0,0 mm** em todas as poses.
Extents: mudanças ≤1,2 mm.

## 3. Teto teórico — LSQ sem restrição nenhuma (pesos negativos, soma livre)

Para excluir a hipótese "a regularização/restrições mataram o fit": LSQ
irrestrito por vértice nas 4 poses (o menor erro que QUALQUER vetor de pesos
consegue, físico ou não):

| Pose | Base med/p90 | Teto LSQ med/p90 |
|---|---|---|
| amazon | 4,6 / 28,6 | 3,95 / **24,21** |
| boner | 0,14 / 0,83 | 0,97 / 4,19 (piora) |
| cum | 1,38 / 2,90 | 1,66 / 4,24 (piora) |
| blow | 0,15 / 0,43 | 0,88 / 3,91 (piora) |

O teto da amazon é p90 24,2 mm (só −15% da cauda) **ao custo de degradar as
três poses quase-exatas**. 180/1.076 verts da amazon têm erro >20 mm (mediana
30,4 mm); o spread entre os pontos candidatos por osso nesses verts é grande
(med 116,9 mm) — há alavanca, mas o alvo está fora do span: 12 equações
conflitantes para ≤4 incógnitas, e a correção exigida pela amazon contradiz a
exigida pelas outras poses. **O erro é um campo de deslocamento fixo
(frame-2 vs bind), não um problema de distribuição de pesos.**

## 4. Piso B1-vs-Blender verdadeiro — não mensurável por vértice com os OBJs atuais

Tentativa de medir o piso por vértice via mapeamento por índice (GLB→OBJ por
NN no frame base, med 1,07 mm): **falhou por alinhamento**. Os `V_blender` dos
`meshes_*.npz` estão no quadro-mundo do `.blend`; o ICP para o quadro do jogo
deixa resíduo 9–24 mm e rotações de até 9,5° (amazon: t=(−154,6; 30,0; 28,7) mm,
R=9,51°, resíduo 23,81 mm; blow: t=(595,4; 55,2; −486,7) mm, R=1,46°), o que
contamina qualquer medida por vértice (med 47–133 mm — lixo de quadro, não
piso). Vale o piso NN publicado pelo agente 2 (pelve: ride 3,86; amazon 6,25;
boner 12,98; cum 17,48; blow 7,67 mm). O veredito desta rota não depende dele:
o fit já falha contra o alvo limpo (B1).

## 5. Armadilhas encontradas (para os outros agentes)

- **`buttocks-xterm-scratch/dumps/` ≠ `delta-tools/` para amazon/cum/blow.**
  Os dumps em `dumps/` (927 chaves, raiz rotacionada) são outra exportação; os
  primários corretos são `delta-tools/amazon_f686.json`, `cum760.json`,
  `blow660.json` (+ `amazon_f686_root.json` para o `t_root`) e
  `dumps/boner_f230.json` (boner). Usar os errados desloca o B1c em 273–2.040 mm.
- **`meshes_amazon.npz` `V_full_B1` não tem a centragem `Tc`** — difere do B1c
  correto por 273,4 mm uniformes (= |t_root| da amazon). `V_delta` está certo.
- **`aligned_*.npz` (`V_blender_aligned`) são do pipeline antigo** (quadro
  misturado, pré-correção do agente 2) — não usar como referência alinhada.
- **`V_stage` vs `V_delta` casa a 0,00 mm** — mas só porque os dois usam o mesmo
  quadro do palco; o `V_B1c` precisa do `Tc` explícito para casar com eles.
- O parse do GLB de `c1e5cd9` confirma: **o reshape de seios não tocou a pelve**
  (0 verts, 0,000 mm) — os números de pelve dos agentes 1–2 continuam válidos
  no HEAD atual.

## 6. Por que não há commit — e por que não há renders

- Nenhum λ melhora o LOO; o melhor fit move os verts da pelve em med 0,06 mm
  (máx 3,7 mm) e não muda nenhuma métrica de redondeza a 3 casas. Não há nada
  provado pose a pose para commitar, e um render do fit seria pixel-idêntico ao
  baseline — a ausência de renders é justificada pelos números de deslocamento,
  não omissão. (Regra "renderizar e olhar antes de commitar" aplica-se a
  commits; aqui não há commit.)
- O `fitted_weights.npy` guardado é o fit nulo (λ=1e5) — **não é um fix, não
  aplicar no GLB**. A worktree está limpa (só os 5 arquivos de scratch,
  untracked; nenhum arquivo do repo tocado).

## 7. O que falta / próximos passos (fora desta rota)

1. A rota de pesos está **esgotada**: snap (agente 2), pesos do Blender
   (relatório GLB) e ajuste por mínimos quadrados (este relatório) falharam
   pelos mesmos motivos estruturais. Não re-tentar outra variante de pesos.
2. O que resta para o defeito: reshape da forma de repouso (agente 1 §6.2 —
   a traseira da `base` é 0,65 no Blender também) e/ou bind+absoluto
   (agente 2 §6 — em andamento em `scratch/bindabs-work/`).
3. A cauda da amazon (p90 28,6 mm, 180 verts >20 mm) é o único erro de
   deformação restante com magnitude visível — e nem o teto teórico de pesos
   a remove (24,2 mm). Se o bind+absoluto não a resolver, ela é piso do
   método delta.
4. Validação no Galaxy S25 continua pendente para tudo (headless não aprova).

## 8. Artefatos

- `phase-2-2/scratch/corpo-redondo-weights/fit_weights.py` — parse do GLB
  c1e5cd9, construção palco + B1c, baseline, fit NNLS + LOO + métricas V-VAL-21.
- `phase-2-2/scratch/corpo-redondo-weights/ceiling.py` — teto LSQ irrestrito +
  spread dos candidatos + tentativa de piso (alinhamento falho, §4).
- `phase-2-2/scratch/corpo-redondo-weights/floor.py` — piso B1-vs-Blender com
  ICP refeito (resíduo 9–24 mm — não usar os números como piso).
- `phase-2-2/scratch/corpo-redondo-weights/fit_results.json` — baseline,
  LOO por λ, in-sample, vinco, métricas.
- `phase-2-2/scratch/corpo-redondo-weights/fitted_weights.npy` — fit nulo
  (λ=1e5). **Não aplicar.**
- Este relatório: `phase-2-2/WEIGHTS_FIX_REPORT.md`.

## 9. O que aprendi (durável)

- **O ótimo de pesos já é o peso atual.** Quando o ajuste por mínimos quadrados
  devolve os pesos originais (desvio med 0,001) e o LOO piora em qualquer λ, a
  variável não é a causa — é a assinatura de que o erro está fora do espaço
  que a variável alcança. O teste barato é o teto irrestrito: se nem pesos
  negativos e soma livre movem o erro, nenhuma variante de pesos vai mover.
- **Checagem de quadro antes de número, de novo.** Três armadilhas de quadro
  nesta tarefa (dumps duplicados com 927 vs 924 chaves, `V_full_B1` da amazon
  sem `Tc`, `aligned_*.npz` do pipeline antigo) — cada uma desloca o alvo em
  centenas de mm e fabricaria um "defeito" ou um "fix" falso. A reprodução
  exata dos números publicados (baseline e V-VAL-21) é o teste de sanidade que
  pega isso antes do fit.
- **NN esconde, por-vértice revela — e ICP não salva.** O piso B1-vs-Blender
  por vértice é inatingível com os OBJs atuais porque o alinhamento rígido
  tem resíduo da mesma ordem do sinal. Medida por vértice exige referência no
  mesmo quadro por construção (dumps + fórmula), não por alinhamento posterior.
- **A cauda manda, não a mediana.** A amazon tem mediana 4,6 mm (boa) e p90
  28,6 mm (ruim); o defeito visível vive na cauda. Qualquer rota futura tem
  de reportar p90/máx por pose, não só mediana.
