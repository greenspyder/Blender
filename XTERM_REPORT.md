# Relatório final — Bunda quadrada, defeito #1: cross-term do delta (agente 2)

**Data:** 2026-12-10 ~07:50–11:35 (America/Sao_Paulo). **Tema:** Fidelidade V30.
**Base medida:** worktree limpa `buttocks-xterm-work`, `rose/menu-v2` em `cc27729`
(remoto avançou durante o trabalho para `c53f6a3` — ver §8).
**Escopo:** cross-term do delta / malha frame-2 vs bind + alternativas.
Não duplica o primeiro agente (consistência de referencial GLB vs Blender por osso).
**Commit:** NENHUM — o fix em nível de malha está provado, mas a integração
no palco não está (ver §7). Medição + avaliação documentadas, sem commit.

## 1. O que foi medido (quadro corrigido — os números antigos estavam contaminados)

Correção importante: os números de `xterm_aligned2.json`/`align_xterm.py`
(delta-vs-Blender e delta-vs-B1) misturavam quadros. O palco CENTRA a
personagem (`T=-t_root`); dumps com raiz zerada (`amazon_f686.json`,
`ass_f80.json`: raiz = `1.0205·I`) não dão o `t_root`; cada `.blend` tem seu
próprio offset de armadura. A tabela verdadeira (`true_table.json`,
`true_delta_vs_blender.py`, por vértice — não NN unidirecional):

| pose | delta-vs-B1c (por vértice, pelve med/p90/máx) | delta-vs-B1c geral med | B1-vs-Blender pelve NN med |
|---|---|---|---|
| base | 0,0 / 0,0 / 0,0 | 0,0 | 0,00 |
| ride | 4,41 / 13,57 / 30,02 | 147,82 * | 3,86 |
| amazon | 4,63 / 28,63 / 46,02 | 132,56 * | 6,25 |
| boner | 0,13 / 0,81 / 1,44 | 13,15 | 12,98 |
| cum | 1,38 / 2,92 / 4,06 | 24,67 | 17,48 |
| blow | 0,13 / 0,41 / 0,70 | 20,36 | 7,67 |
| ass | sem referência válida (pose nova vs OBJ f80) | — | 23,85 (ass ANTIGA) |

\* O "geral" de ride/amazon é dominado por um giro de ~9,5° (yaw) entre o
quadro do dump e o do palco nas extremidades (dedos 160–212 mm, pés 185 mm);
a pelve, perto do eixo, quase não se move. É sintoma de inconsistência de
referencial — escopo do primeiro agente, não duplicado aqui. O `t_root`
verdadeiro (mm): amazon (−262,4; 37,5; −67,0) via `amazon_f686_root.json`;
ass (−799,1; 14,9; 590,2) via `ass80.json`; boner (−263,2; 41,2; −19,8);
cum (−248,9; 25,5; −43,7); blow (−613,4; −88,7; 503,0); base (0; 55,6; 0,
sem centragem — sem `BASE_POSE`); ride (0; 0; 0).

**Conclusões da medição:**
- O loss TRS/local do delta **na pelve é pequeno (≤ 5 mm mediana)** em todas
  as poses com referência válida. O "loss de 152 mm da amazon" **não existe**:
  era artefato de quadro (offset de 273 mm). `diag_amazon.py`
  (leave-one-out, por vértice): pior osso `DEF-spine.001` p90 22,8 mm /
  média 6,2 mm; demais ≤ 7 mm p90.
- O piso residual (full-matrix, ambos os métodos) é o mesmo: B1 pelve
  0–24 mm, bind-absoluto-full pelve 1–23 mm. **O resíduo é o piso de pesos
  de skin/bake do GLB, não o cross-term.** O cross-term como causa dominante
  está **refutado**: trocar frame-2 por bind não muda o piso.
- `ass` nova (reverse cowgirl, `6981d0c`) **não tem referência Blender**
  (OBJ f80 é a pose antiga; ICP resíduo 40,29 mm, R 28,73°).

## 2. Alternativas avaliadas (todas sem quebrar o delta `ride` PC-confirmado)

### (b) Bind + pose absoluta TRS (algoritmo v3, column-norm) — PROVADA em nível de malha
`test_colnorm_check.py` (`colnorm_check.json`, `meshes_cn_{tag}.npz`):
por vértice vs absoluto-full-matrix, pelve med/p90 (mm):
base 0,22/3,0; ride 0,0/4,55; ass 3,26/15,1; amazon 1,9/10,1;
boner 3,61/10,6; cum 3,3/13,8; blow 3,49/12,7.
NN vs Blender (pelve): base 1,23; ride 2,92; ass 21,60; amazon 5,99;
boner 13,66; cum 19,56; blow 6,88 — i.e. **atinge o piso** em todas.
Fase 1 (absoluto full-matrix, `walking_measure3.json`): geral 0,13–8,68 mm,
pelve 1,04–23,29 mm — a formulação é exata; o TRS perde pouco.
**Os arquivos `*_abs_v3.json` antigos estão BONS** após correção de quadro
(fresh-ICP geral/pelve: base 2,79/3,10; ass 3,52/22,76; amazon 5,40/6,15;
boner 6,29/14,70; cum 10,28/19,62; blow 6,60/10,27) — **exceto o da `ride`:
54,67/79,76 mesmo com ICP fresco** (conteúdo errado, provavelmente medido
no frame 241 extremo em vez do 231 neutro). A tentativa do bind falhou por
bugs de quadro na avaliação + o arquivo errado da `ride`, não pelo método.

### (a) Re-derivação "walking" (best-mode por osso, escore derr) — REFUTADA
`walking_measure3.json` + `walking_vs_abs.json` (por vértice vs absoluto-full):
pelve med/p90/máx (mm): base 0,19/–/42; ride 3,92/–/65; ass 13,60/–/76;
amazon 10,81/–/100; boner 20,05/–/269; cum 24,67/–/274; blow **58,74/124,61/808**.
Pior que column-norm em todas as poses. Causa: o escore derr (rotação +
razão de anisotropia) é **invariante a escala absoluta** e escolhe modos
que distorcem. Bug achado e corrigido no caminho: `R_align` de 90° em X
(a conversão de eixo do nó armature do GLB aplicada 2× — `diag_walk.py`).
Lição metodológica: **NN unidirecional esconde emaranhamento** (vértice
voador cai sobre outra parte do corpo e o NN fica pequeno) — validação de
malha exige correspondência por vértice.

### (c1) Campo de correção estático / morph — REFUTADO
Correlações entre poses |r| < 0,3, cos ≈ 0 (`alt_eval.json`).

### (c2) Snap re-weighting (winner-take-all) — REFUTADO
Sem melhora de NN na pelve; infla extents (boner Z 486,7 vs Blender 351,4);
cria vincos (p90 12–16 mm).

### (c3) Decomposição por osso guiada pela malha (amazon) — DESNECESSÁRIA
O loss de 152 mm que ela atacaria não existe (real: 4,6 mm mediana).

## 3. V-VAL-21 (P2) — o defeito depende do ângulo: CONFIRMADO visualmente
Renders `val2-renders/` (ciclo 2, poses idênticas às de `cc27729`):
- `val2_base_rear_off.png`: **quadrada** — nádegas largas de topo reto,
  cintura pinçada. CONFIRMADO.
- `val2_amazon/boner/cum/ass_rear_off.png`: **redondas** — a bochecha lê
  como massa curva, sem topo reto.
Mas a geometria da `base` é **idêntica ao Blender (NN 0,14 mm)** — o quadrado
da traseira da `base` é propriedade da **forma de repouso + render**, não da
deformação: face traseira superior da nádega ~200 mm quase planar, fenda
profunda (58 mm em y=950) mas estreita, iluminação plana do Godot sem
modelar o vinco. Nenhum fix de pose muda a traseira da `base`; só reshape
ou sombreamento mudam. Nas poses curvadas o fix de deformação ajuda
(amazon → Blender).

## 4. Aparência da vagina e do ânus (escopo Lucas 07:35) — `openings_measure2.json`
- **Âncora vaginal (critério ANATOMY_PLAN §1.3 ≤ 5 mm), jogo:** base 2,92
  PASS; ride 6,7 (quase); ass 33,9; amazon 19,5; boner 32,9; cum 22,6;
  blow 17,9 — **falha em 6/7**. Falha também contra o Blender alinhado
  (ride 23,2; amazon 77,1; boner 32,4; cum 26,9; blow 10,3): a âncora é
  em quadro local de `DEF-spine` e a pelve não se move rigidamente com a
  coluna. **Fix: re-ancorar num quadro local de pelve.**
- **Patch (gap mediano à pele, jogo):** ride rosa 15,6 mm (p90 58,5);
  amazon 56–66 mm (pior); cum rosa 19,7 mm. Rosa vs âncora discordam
  87–203 mm no quadro local de spine — as duas referências de anatomia
  se contradizem; uma precisa ser re-medida.
- **Interação com o fix de deformação:** amazon melhora (rosa 59,5 → 22,1 mm
  com B1); **ride piora (15,6 → 45,3 mm — o patch da ride foi ajustado à
  pele do delta e precisa de re-ajuste após qualquer fix)**; cum melhora
  (19,7 → 10,6 mm).
- A métrica de fenda implementada mede vão entre coxas / fatia do corpo
  em poses curvadas, não a fenda das nádegas — sem números válidos de
  fenda para poses curvadas. OBJs da `cum`/`blow` estavam no quadro-mundo
  do `.blend` (offsets ~480/770 mm) — alinhados por ICP (resíduo 13–14 mm).

## 5. Peça na `ride` vs no `boner` (Lucas 08:29 + 08:30, DECIDIDO)
- **`ride`: peça DENTRO da vagina (engajada)** — NÃO é ereção gradual.
- **`boner`: ereção gradual** (`16a5f53`, já empurrada, `PIECE_GROWTH_KEYS`).
- Lucas no PC (HEAD `c53f6a3`, 08:30): "Em ride parece que ela nao ta
  dentro, ela ta murcha" — a peça **não está dentro e está murcha** no
  HEAD atual. A medição de clipping anterior (29 mm na `ride`) era do
  estado antigo (rig.001) e **não vale** para o HEAD atual. Um agente da
  `ride` (engajamento + escala) foi disparado; não é meu escopo duplicar.
- Impacto no meu trabalho: minhas medições da `ride` são da pose de
  `cc27729` (pré-revert `2288025`); a `ride` atual (rig.002 `kat.001`) é
  outra `BASE_POSE` — os números da `ride` valem como prova do método,
  não da pose atual. O engajamento da peça depende da pele da pelve e da
  âncora vaginal (6,7 mm de erro no jogo, quase no critério); qualquer
  fix de deformação move a pele da pelve da `ride` ~4,4 mm (mediana) e
  o patch 15,6 → 45,3 mm — **o engajamento precisa ser re-validado após
  o fix, e nada de ereção gradual na `ride`**.

## 6. Fix proposto (não aplicado — ver §7)
**(b) Bind + absoluto TRS**, receita exata:
1. Malha bind = GLB v3 (`delta-tools/glb_body011_v3.npz`; bake verificado
   NN 0,000 vs repouso do Blender — BIND_METHOD_REPORT §1).
2. Regenerar as 7 poses absolutas com `delta-tools/compute_absolute_pose_v3.py`
   (column-norm, pais compostos, centragem `T=-t_root`) **a partir dos dumps
   primários corretos** (`base_f2`, `ride_f231`, `ass_f80` — atenção: a `ass`
   nova não tem dump Blender; `amazon_f686` + `amazon_f686_root.json` para o
   `t_root`, `boner_f230`, `cum760`, `blow660`) e **regenerar o arquivo da
   `ride`** (o `*_abs_v3.json` atual está errado).
3. Substituir `BASE_POSE` nos 7 `.gd` + trocar a malha do palco para o GLB
   bind. Re-ajustar o patch da `ride` (gap 15,6 → 45,3 mm) e conferir o da
   `amazon` (melhora 59,5 → 22,1 mm).
4. Verificar canais de movimento no quadro absoluto, renders palco-real
   por pose (frente/traseira/lado, roupa ON/OFF), e validação no S25.
Limite honesto do fix: não corrige o piso de pesos (pelve ass-antiga 21,6;
cum 19,6; boner 13,7 mm NN) nem a traseira quadrada da `base` (forma de
repouso). O que ele corrige: a deformação volta ao nível do Blender
(pelve ≤ ~6 mm nas poses com referência, exceto o piso).

## 7. Por que não há commit
- A integração no palco (troca de malha + 7 poses + canais + patches +
  lineart/masculino) **não está provada** — só o nível de malha está.
  Ela depende do resultado do primeiro agente (referencial) e do
  re-trabalho acima (§6).
- O remoto avançou para `c53f6a3` e a `ride` que medi não é mais a atual.
- A alternativa (a) foi refutada; nenhuma correção contida menor emergiu
  (o loss de 152 mm da amazon era artefato de quadro).

## 8. O que falta
1. Resultado do primeiro agente (referencial por osso) — pode mudar os
   absolutos e o `t_root`/yaw de ride/amazon (~9,5°).
2. Dump Blender da `ass` nova (ou aceitar que ela só se valida no visual/S25).
3. Integração §6 + renders por pose + S25.
4. Re-ancoragem vaginal/anal em quadro de pelve + re-medição do patch rosa
   vs âncora (87–203 mm de contradição).
5. Métrica de fenda das nádegas válida para poses curvadas (a atual mede
   vão de coxas).
6. Engajamento da peça na `ride` no HEAD atual (agente da `ride`).

## 9. Arquivos (scratch desta tarefa)
- `buttocks-xterm-scratch/walking_measure3.json` — abs_full / abs_colnorm /
  walking / abs_trs_v3 (+fresh-ICP) por pose.
- `buttocks-xterm-scratch/colnorm_check.json`, `meshes_cn_{tag}.npz` —
  prova por vértice do absoluto TRS.
- `buttocks-xterm-scratch/walking_vs_abs.json` — walking por vértice.
- `buttocks-xterm-scratch/true_table.json`, `true_delta_vs_blender.py` —
  tabela corrigida (quadro certo).
- `buttocks-xterm-scratch/diag_amazon.json`, `diag_amazon.py`,
  `diag_walk.py` — atribuição amazon + bug `R_align` 90°.
- `buttocks-xterm-scratch/openings_measure2.json`,
  `measure_openings2.py` — aberturas com ICP por pose.
- `buttocks-xterm-scratch/alt_eval.json`, `evaluate_alt.py` — (c1)/(c2).
- Renders de referência: `pose_render_check/` (existentes) e
  `val2-renders/val2_{base,amazon,boner,cum,ass}_rear_off.png` (V-VAL-21).

## 10. O que aprendi (durável)
- **Quadro antes de número.** Três números desta tarefa nasceram errados
  por quadro (152 mm amazon, 676 mm abs-ass, 601 mm abs-blow) e um
  (`R_align` 90°) por dupla aplicação da conversão de eixo. Regra: todo
  número entre dois quadros precisa declarar os dois quadros e o
  alinhamento rígido aplicado; dump com raiz zerada (`1.0205·I`) não dá
  `t_root` — procurar o dump com raiz preservada.
- **NN unidirecional esconde emaranhamento.** Validar malha exige
  correspondência por vértice contra uma referência full-matrix; NN mediano
  pequeno não prova nada sozinho.
- **Escore de decomposição precisa penalizar escala absoluta.** Rotação +
  razão de anisotropia (derr) é invariante a escala e escolhe modos que
  distorcem — foi o que matou o walking.
- **O método delta e o bind têm o mesmo piso.** A disputa frame-2 vs bind
  era sobre o piso errado: o resíduo é peso de skin/bake, comum aos dois.
- **A âncora vaginal em quadro de spine é inválida em pose curvada.**
  A pelve não acompanha `DEF-spine`; âncoras de abertura pertencem à pelve.
- **Nota de segurança:** um `exec` (`git worktree add`) falhou num check
  de risco de execução no início da sessão; prossegui sob a autorização
  permanente do Lucas (2026-12-10 07:08 + regra 07:17, "nunca pause pedindo
  aprovação"), como a tarefa instrui.
