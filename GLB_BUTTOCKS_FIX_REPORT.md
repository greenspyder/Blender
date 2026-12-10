# Fix das nádegas quadradas no nível do GLB/exportação — RELATÓRIO FINAL

**Data:** 2026-12-09 ~21:50 (America/Sao_Paulo)
**Agente:** fix GLB/exportação das nádegas quadradas (ordem do Lucas, 2026-12-09 18:19)
**HEAD base:** `a3091d1` (`rose/menu-v2`); pose `ass` commit `6a7042d`; GLB `hibana.glb` (bake frame 2 `e800a7d`, escalas `d5d072f`)
**Resultado: NENHUM COMMIT.** Não existe caminho no nível do GLB/exportação que restaure as nádegas redondas sem quebrar o bake de forma do frame 2 ou as poses delta. A premissa da tarefa (pesos inflados por truncamento) foi **refutada definitivamente**. A causa é a aproximação do próprio método delta. Detalhes abaixo.

## 1. O que foi provado (não re-medir)

### 1.1 Pesos do GLB = pesos do `.blend` — truncamento REFUTADO
- Comparação correta: GLB vs **`hibana_base.blend`** (fonte do GLB), não vs `hibana_ass.blend`.
- Incluindo o grupo-lixo `'1'` (peso 0,1–0,2 em 98% dos vértices, não é osso — o exporter o descarta; o Blender o ignora na normalização): a comparação anterior ("pelve 1,00 vs 0,90") era artefato de comparar máximos por grupo entre arquivos diferentes incluindo o grupo-lixo.
- Comparação correta (só ossos, normalizado por vértice): razão GLB/Blender por osso **p50 = 1,000**, média 0,962, p90 1,009. Peso ósseo perdido além do top-4: média **0,002**, p50 0,000. Na pelve: perdido médio 0,007; só 3,6% dos vértices perdem >5%.
- **Efeito real dos pesos (experimento refeito com renormalização — ver §1.3): mediana 0,00 mm, p90 0,003 mm, máximo 0,5 mm.** Os pesos não mudam nada.

### 1.2 Shear (matrizes globais completas) NÃO conserta a pelve
- Variante B (matrizes globais exatas do Blender, `G = M_pose × inv(M_bake) × G_rest`): globais dos ossos exatos (mediana 0,033 mm, máx 0,037 mm — verificado). NN geral vs Blender melhora 13,48 → **7,68 mm**.
- **Pelve: A (locais) mediana 22,72 mm / p90 52,59 / máx 81,7; B (full) mediana 22,86 / p90 52,56 / máx 81,3 — idêntica.** O shear não explica o aumento da pelve.
- Ossos exatos nos dois caminhos (DEF-spine, DEF-spine.001, DEF-pelvis.L/R, DEF-thigh.L/R: erro 0,0 mm). A pelve no Godot continua **461,0 / 264,8 / 335,7 mm** (X/Y/Z) vs Blender **431,0 / 225,9 / 279,6 mm** (**+30 / +39 / +56 mm**), redondeza 0,69 vs 0,76.
- Piores vértices: nádega traseira (Z −0,49..−0,54), erro NN 75–82 mm, influenciados SÓ por ossos com globais exatas (DEF-pelvis.L/R ~0,32, DEF-spine ~0,31–0,46, DEF-thigh.L/R ~0,04–0,08). Paradoxo aparente que se resolve em §2.

### 1.3 O experimento C/D anterior estava com bug — refeito e corrigido
- O teste C/D original pegou o top-4 dos pesos full **sem renormalizar** (somavam ~0,885 nos vértices com >4 influências) → a malha encolhia ~11,5% em direção à origem. A "melhora" da pelve em C/D (profZ 308 vs 336, redondeza 0,73 vs 0,69) era **artefato do encolhimento**, não efeito dos pesos.
- Refeito com renormalização (C' = locais + pesos full renormalizados; D' = full + pesos full renormalizados): **C' é idêntico a A** (pelve 461,0/264,8/335,7) e **D' é idêntico a B** (464,0/261,9/332,4). Efeito real dos pesos: **0,0 mm mediana, 0,5 mm máximo**.

### 1.4 Nível de subdivisão REFUTADO
- Referência L1 (só a primeira Subdivision, igual ao GLB, 26.391 vértices) vs referência L2 (105.371 vértices): superfície difere **mediana 0,25 mm, p90 0,72, máx 4,3**. A vs L1 (pelve 22,85 mm) = A vs L2 (22,72 mm). Tessellation não é a causa.

### 1.5 Mesh de repouso idêntica na pelve — REFUTADO
- GLB rest vs mesh avaliada do `hibana_base.blend` frame 2: **mediana 0,032 mm** (geral e pelve).
- Frame 2 do `hibana_ass.blend` vs frame 2 do `hibana_base.blend`: **mediana 0,000 mm, p90 0,000**; na pelve **máx 0,0 mm**. (As diferenças estão no peito, Y 0,90–0,96, máx 47 mm — irrelevante para a pelve.)

## 2. A causa real: a aproximação do método delta (erro de cross-term)

O skinning no Godot deforma a malha do **frame 2 (poseada)**, não a malha de repouso (bind):

- `v_G = Σ_b w_b (D_b) v_frame2`, com `D_b = M_pose_b × inv(M_bake_b)`.
- `v_frame2 = Σ_c w_c (M_bake_c × IBM_c) v_rest`.
- Logo `v_G = Σ_b Σ_c w_b w_c (M_pose_b × inv(M_bake_b) × M_bake_c × IBM_c) v_rest`.
- Isso só é igual ao Blender (`v_80 = Σ_b w_b (M_pose_b × IBM_b) v_rest`) se **`M_bake_c = M_bake_b` para todos os ossos que influenciam o vértice** — isto é, se a pose do frame 2 for a mesma para todos eles (relativo ao repouso).
- **A pose do frame 2 NÃO é o repouso na cintura/pelve — ela deforma a cintura em ~90 mm:**
  - Cintura (z=1,18) na malha bind (cage, espelhada, com escala): **~272 mm** (corroborado pelo GLB pré-bake: 280,2 mm — o "defeito" que o bake `e800a7d` corrigiu ERA a forma bind).
  - Cintura no frame 2 avaliado: **179,2 mm** (verificação do bake) / ~183 mm (re-medição por fatiamento).
  - Ou seja: a forma correta da personagem (cintura 179 mm) **só existe como deformação da pose do frame 2** — o artista esculpiu o corpo posando o rig. A malha bind (272 mm) é um blockout, não a personagem.
- Consequência: nos vértices da pelve/nádegas (influenciados por pelve.L/R + coluna + coxas, cujas matrizes de frame 2 diferem entre si), o cross-term é grande — **erro mediano 23 mm, máx 81 mm, +56 mm em Z**. É por isso que o erro se concentra na pelve e que nem matrizes exatas (B) o corrigem: **B usa as mesmas matrizes exatas mas a mesma malha poseada como base — o erro está na formulação, não nos dados de entrada.**
- O "quadrado" é a manifestação visual desse deslocamento não-uniforme (a nádega é empurrada ~56 mm para trás com faces planas/arestas vivas), não um problema separado de tesselação ou normal.

## 3. Por que cada caminho candidato falha

| Caminho | Veredicto |
|---|---|
| (a) Re-exportar o GLB preservando os pesos | **Inútil.** Os pesos já batem com o `.blend` (p50 1,000); o efeito real dos pesos é ≤0,5 mm. Re-exportar não muda a pelve. |
| (b) Editar o GLB cirurgicamente (reescrever pesos) | **Inútil.** Mesmo que (a): trocar os pesos muda a malha em no máximo 0,5 mm. |
| (c) Dar peso aos `DEF-ass.L/R` | **Errado.** No `.blend` os grupos estão vazios e o Blender **também não usa** `DEF-ass` na deformação de referência — dar peso a eles faria o Godot divergir do Blender, não convergir. Além disso o `BASE_POSE` tem escala 0,59 em `DEF-ass`, que passaria a encolher as nádegas em 41%. Seria inventar skinning. |
| Re-exportar com a malha bind + pose absoluta | **Quebra a forma.** A malha bind tem cintura 272 mm (o defeito pré-bake). E invalidaria todas as poses delta (os 7 arquivos `BASE_POSE` são deltas sobre a malha do frame 2). |
| Correção estática da malha (estreitar a pelve no GLB) | **Troca um erro por outro.** O erro do delta depende da pose; uma correção estática ajudaria a `ass` e prejudicaria as outras poses, além de quebrar o match do bake frame 2. Não é fix, é hack. |
| Bakear a pose do frame 2 nos ossos de repouso do GLB | **Não ajuda.** O cross-term `inv(M_bake_b) × M_bake_c` permanece — a condição `M_bake_c = M_bake_b` não muda. |
| Aplicar matrizes globais com shear no palco | **Não conserta a pelve** (B = A na pelve, §1.2). Melhora o geral (13,48 → 7,68 mm) mas não o defeito reportado. E é mudança de palco, fora do escopo desta tarefa. |

## 4. Próximo passo (decisão do pai / Lucas — fora do escopo desta tarefa)

Não há fix no nível do GLB/exportação. O fix exige **mudança de método**, a decidir:
1. **Skin a partir da malha bind com pose absoluta + correção de forma do frame 2** (ex.: a forma do frame 2 como blend shape / correção de pose-space aplicada sobre a malha bind): daria skinning exato (pose absoluta sobre bind = Blender), preservando a cintura 179 mm. Mas exige: re-export do GLB com a malha bind, recomputar as 7 poses como absolutas (não deltas), e implementar a correção de forma — trabalho grande, e o palco muda.
2. **Correção de pose-space por vértice no palco** (corrigir o cross-term na aplicação da pose): mantém GLB e poses, mas é mudança de `pose_stage.gd` (proibida nesta tarefa).
3. **Aceitar o erro do delta como limitação** e tratar o visual de outra forma (ex.: suavização/ajuste artístico da região) — decisão de produto; o erro é mensurável (pelve +56 mm Z) e visível no print do Lucas.

**Não commitar nenhum GLB novo.** Nenhum caminho testado melhora a pelve sem quebrar o bake de forma ou as poses.

## 5. Arquivos e reprodutibilidade

- Scripts do experimento (em `/tmp`, efêmeros — copiados para `delta-tools/` onde indicado):
  - `/tmp/compare_weights2.py` — comparação GLB vs base (correta, só ossos); escreveu `/tmp/glb_full_weights.json`.
  - `/tmp/test_shear_vs_weights.py` — experimento 4-vias A/B/C/D (C/D com o bug de renormalização; **não reutilizar C/D**).
  - `/tmp/test_renorm_head.py` — **versão corrigida e definitiva** (C'/D' renormalizados, pose lida do `git HEAD` — ver §6). Resultados: A=C', B=D', efeito dos pesos 0,0/0,5 mm.
  - `/tmp/compare_L1_L2.py`, `/tmp/export_deformed_L1.py`, `/tmp/body011_ass80_L1.obj`, `/tmp/body011_ass_f2_L1.obj` — subdivisão L1 vs L2 e frame 2 ass vs base.
  - `/tmp/check_gfull.py` — globais G_full exatos (0,033 mm); listas de influência dos piores vértices.
  - `/tmp/blend_ass_weights.json` (cage ass, 6.533 vértices), `/tmp/blend_base_weights.json` (cage base, 3.299), `/tmp/blend_eval_weights26k.json` (avaliada base, 26.390).
- Medições de cintura bind vs frame 2: cage em `/tmp/blend_base_weights.json`; frame 2 avaliado em `/tmp/blend_eval_pos2_maskoff.json`.

## 6. Atenção: trabalho concorrente no mesmo worktree

Durante esta investigação o agente do masculino nas poses (`9c678250`) estava modificando os mesmos arquivos: `MALE_BASE_POSE` adicionado às 7 poses (~21:45) e `pose_stage.gd` com o loader de lineart (~21:46). **Nenhum arquivo do jogo foi tocado por este agente.** Os experimentos desta investigação usaram a pose **commitada** (`git HEAD`, `6a7042d`) — o script `/tmp/test_shear_vs_weights.py` lê o arquivo do disco e passou a falhar (KeyError `butt.l`) depois que o `MALE_BASE_POSE` entrou no arquivo; o `/tmp/test_renorm_head.py` lê do `git HEAD` e é o resultado válido.
