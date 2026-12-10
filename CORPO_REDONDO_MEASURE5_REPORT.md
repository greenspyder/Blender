# Corpo Redondo — Medição 5 (re-baseada no HEAD atual `02c600b`)

**Agente:** medição 5 (sucessor do medida 4, `11f1ee20` / `1ff8f88`)
**Data:** 2026-12-10 (sessão ~13:00–19:10, horário de Brasília)
**Branch do relatório:** `corpo-redondo-measure5-delivered`
**HEADs medidos (cada número carrega o seu HEAD — sem misturar bases):**

| HEAD | O que foi medido nele | Worktree |
|---|---|---|
| `951a489` | corpo dela (tabela completa old-only), morph, rasgo/piso, renders estáticos, closes ancorados | `scratch/corpo-redondo-measure5/` |
| `0ba86ec` | V-VAL-24 (diag + sweep + renders) | `scratch/corpo-redondo-measure5-vval24/` (removido depois, ver §11) |
| `02c600b` | **verificação independente do Corpo Redondo v8** (tabela completa, gates, GLB-BYTE, V-VAL-24, renders) | `scratch/corpo-redondo-measure5-v8/` (branch `corpo-redondo-measure5-v8`) |

**Remoto confirmado no fim:** `02c600b06f9de3cda192762d93d8ef059361a132` (`git ls-remote origin rose/menu-v2`).
Cadeia desde `951a489`: `e2f9ff1` (corpo masculino) → `0ba86ec` (dedos do masculino) →
`193a3d6` (esconde a cabeça do masculino) → `c1e3c85` (engajamento do `blow`) →
`42da3f8` (V-VAL-15: peça da `amazon` em 150,4 mm) → `02c600b` (Corpo Redondo v8, só `hibana.glb`).

**Adendo (2026-12-10 ~19:00, durante a escrita):** o remoto andou de novo para **`9089c57`**
(engajamento em `ass` e `cum` — mirar no anchor vaginal, cortar overshoot). Sem veredito de
validação independente nele até aqui. Ele **não invalida** os números deste relatório: toca o
engajamento de `ass`/`cum` (não medido aqui), não o GLB dela, as poses dela, nem a `ride`
(V-VAL-24). A tabela do corpo e o V-VAL-24 continuam válidos para o `02c600b`.

**Relatório do v8 lido:** `scratch/corpo-redondo-v8/CORPO_REDONDO_V8_REPORT.md`.
**Regra seguida:** nunca afrouxar teste/critério para obter PASS; nenhum arquivo do jogo alterado;
só medição/renders/relatório. Nenhuma validação no Android (headless não é aprovação; S25 é o portão).

## 1. Veredito em uma página

1. **V8 CONFIRMADO, número por número, com instrumento próprio.** P-1 região base **0,361/0,362 → 0,523**
   (alvo 0,50 **atingido**); nádega 174,1 → **252,5 mm**; razão traseira **1,360/1,395** (alvo ~1,5
   **não** atingido); quadril 482,8 inalterado; plateau 0,200 → 0,188; fendaZ 36,6 → 28,0.
   Tabela por pose reproduzida a 0,001 (ver §7).
2. **GLB-BYTE RESOLVIDO no `02c600b`.** `buffers[0].byteLength` = 11.687.796 = extensão máxima dos
   bufferViews = chunk BIN real. O GLB do `951a489` era inválido pela spec glTF (9.303.140 < 11.687.796).
3. **O rest do GLB bind v3 continua INCONSISTENTE no `02c600b`** (`rest_skin_identity_med` = **116,06 mm**,
   igual ao `951a489`). As métricas de `analyze_rest` sobre o GLB novo são artefatos (P-1 0,500,
   quadril 522,3, rearmost_z −281,6). A tabela válida usa a **base posada como referência** (mesma
   saída do v8, §6.1).
4. **V-VAL-24 REGREDIU e a regressão persiste no `02c600b`.** Na `ride`, a ponta real da peça está
   **81–148 mm** da pele dela em todas as fases (era 5,9–23,9 mm no `f93589d`); ângulo glande–canal
   79–93° (era 3–11°). Números **bit-idênticos** entre `0ba86ec` e `02c600b` — o v8 não tocou o
   engajamento (campo zero na linha média). A rota de fix por translação ao longo do canal está
   **morta** neste HEAD (nenhum f reduz a distância). Ver §5.
5. **V-VAL-25b persiste no `02c600b`.** O vão está fechado (piso 504 tris, 0/504 na banda em todas as
   poses; pixel central `base_rearclose_off` 0,5%), mas a fita pálida facetada em chevron continua
   proeminente no close de 0,9 m — inalterada pelo v8, como o relatório dele afirma.
6. **A bunda é visivelmente mais larga e redonda na `base`, mas a silhueta tem quina.** O ponto mais
   largo de cada bochecha lê como ângulo/saliência (não arco liso) e o vinco sub-glúteo ficou mais
   marcado — o v8 já ressalva isso; no render de 2,4 m a quina lê mais forte que "leve".
7. **P-1 silhueta = 0,5000/0,5000 nos dois HEADs** (simetria por construção, não medida de tamanho).
   O P-1 que importa é o **região**: 0,362 (`951a489`) → 0,523 (`02c600b`).
8. **Cintura e ombros inalterados pelo v8** (151,8 / 395,0 mm nos dois HEADs, mesmo instrumento,
   base posada old-only). Peito (P-3r) idêntico por pose nos dois HEADs.

## 2. O GLB bind v3 (`951a489`) — auditoria

Instrumento próprio (`audit_diag5.py`, `audit_rest5.py`): comparação direta dos GLBs `f93589d` × `951a489`.

| Gate | `f93589d` | `951a489` | Veredito |
|---|---|---|---|
| verts / tris | 27.424 / 52.460 | 27.424 / 52.460 | iguais |
| índices dos triângulos | — | bit-idênticos | iguais |
| ossos (nomes) | 938 | 938, mesmos nomes | iguais |
| posições de repouso dos ossos | — | diff máx **0,000 mm** | bit-idênticas |
| **G6 `buffers[0].byteLength`** | 11.373.036 (válido) | **9.303.140 < 11.687.796** (extensão máx. dos bufferViews) | **FAIL — arquivo inválido pela spec glTF** (o loader do Godot lê mesmo assim) |
| POSITION (mesmo índice) | — | med 75,0 / p90 122,0 / máx 146,2 mm; 27.424/27.424 verts > 1 mm | **o bind pose mudou** (não é reordenação: teste de vizinho mais próximo med 32,8 mm, 100% > 1 mm) |
| bbox | x ±586, y 50,3–1527,6, z −133,6–176,8 | x ±615,7, y −1–1562, z −123,3–227,7 | mudou |
| **rest skinado vs POSITION cru** (`rest_skin_identity_med`) | 0,0004 mm | **116,06 mm** | **FAIL — o rest skinado não é o rest do GLB** |
| verts do piso | 263 (índices ≥ 27161) | 263 (mesmos índices) | preservados |

Consequência: `analyze_rest` no GLB novo devolve **métricas-artefato** — P-1 região 0,500,
fenda Y 2,4 mm, plateau 0,625, quadril 482,7→522,3, P3r 0,743, P4r 1,274. **Esses números NÃO são
o corpo.** Os gates de raio no quadro local (G1/G2) também não transferem (G1 no `951a489`:
MISS 8/29 em y 680–750). A evidência válida do piso é: pixel + renders + 504 tris + leque (§4).

## 3. As poses absolutas NÃO reproduzem as poses antigas (`951a489`)

Dump do Godot (`dump_pose_bones5.gd`, rest + 7 poses, 927 ossos) + decomposição por Kabsch
nos ossos DEF (resíduo após remover o melhor transformo rígido):

| Pose | resíduo Kabsch (mediana) | rotação | leitura |
|---|---|---|---|
| base | 0,3 mm | 0,02° | **idêntica a menos de −56 mm em Y** (translação pura) |
| blow | 10,6 mm | — | próxima |
| boner | 12,9 mm | — | próxima |
| ride / ass | 15,3 mm | 3,04° | diferente (pelve 44,5; coxa/canela 53,7 mm) |
| cum | 74,4 mm | 6,33° | muito diferente |
| amazon | 95,0 mm | 10,22° | muito diferente (máx 256,3 mm) |

Mecanismo (diff dos arquivos de pose `951a489` vs `f93589d`): **novo `DEF-pelvis.L/R` = rotação
identidade + posição zero + escala unitária em TODAS as 7 poses** (o antigo tinha rotação real
≈ (0,20, 0,90, 0,27, −0,28)); **novo `DEF-spine` escala X = 1,65–1,95** (antigo 1,09–1,28);
`DEF-thigh.L` locais fortemente diferentes (na `ride`, pos Z −154 mm vs antigo, componentes de
rotação com sinal trocado). A `base` antiga não tinha entradas de ossos dela (`base_pose_bones` 0);
a nova aplica 228 ossos. Alturas de pelve no palco: base 0,959 (era 1,014), ride 0,449 (era 0,428);
amazon/boner/cum/blow idênticas ao medida 4 (0,480/0,469/0,228/0,370).

## 4. Tabela completa por pose — `951a489` (old-only, controle válido)

Referência: repouso `f93589d`; verts do piso (≥ 27161) excluídos; `oldonly_full5.py` /
`oldonly_morph5.py`. P-1 = região (nádega/quadril do repouso, 482,8 mm). O P-1 silhueta da base
posada é 0,5000/0,5000 (simetria por construção — ver §6.2).

| Pose | Quadril | P1L | P1R | Plateau | Fenda Y | Fenda Z | P3r | P4r | pelvis_align_med |
|---|---|---|---|---|---|---|---|---|---|
| base | 482,8 | 0,362 | 0,362 | 0,200 | 42,0 | 36,5 | 0,967 | 1,388 | 1,5 |
| ride | 781,9 | 0,772 | 0,663 | 0,036 | 14,0 | 7,0 | 0,958 | 1,439 | 17,2 |
| ass | 781,9 | 0,772 | 0,663 | 0,036 | 14,0 | 7,0 | 0,958 | 1,439 | 17,2 |
| amazon | 963,8 | 0,863 | 0,639 | 0,074 | −2,4 | 18,8 | 0,889 | 1,090 | 38,0 |
| boner | 897,7 | 0,803 | 0,711 | 0,034 | 3,8 | 3,6 | 0,944 | 1,528 | 17,1 |
| cum | 970,0 | 0,828 | 0,486 | 0,040 | 28,5 | 52,8 | 0,843 | 1,302 | 37,4 |
| blow | 939,3 | 0,840 | 0,661 | 0,037 | 3,3 | 35,3 | 0,865 | 1,223 | 26,9 |

Unidades: mm, exceto P-1/P-3/P-4/plateau (adimensionais). Comparação com o medida 4 (`f93589d`,
old-only): quadril da `ride` 675,2 → 781,9 (+106,7); `amazon` 807,3 → 963,8; `boner` 760,8 → 897,7;
`cum` 855,9 → 970,0; `blow` 788,3 → 939,3 — **o quadril por pose cresceu porque as pernas
abrem mais nas poses absolutas** (não é o corpo: a base é 482,8 nos dois). P-1 região base
0,359 → 0,362 (+0,003, ruído). **O alvo de +68 mm/nádega NÃO foi atingido no `951a489`.**

A tabela do `ride_current_measure.json` (referência = rest do GLB novo) está **contaminada** e não
deve ser citada como corpo: base P1 0,619, fendaZ −37,8; ride P1 1,187/1,289, fendaZ 89,4;
cum P1 1,445/1,405, fendaZ −161,1; `pelvis_align_med` 74,5–103,9 mm. Causa: referência de
repouso quebrada (§2) + verts do piso no bloco do Kabsch. O LBS em si é autoconsistente
(V1: Godot-vs-Python med 0,0001 mm).

### Morph (ButtockRoundness) no `951a489`
Deslocamento máx **41,8 mm** (era 31,4); 2.565 verts > 0 (era 2.645), 1.284 > 5 mm (era 1.572);
**v359 off 5,96 mm** (era 10,67); **v12309 off 6,86 mm** (era 12,07) — **o morph age ~45% menos
no centro da fenda**. Piso: máx 12,06 mm, 144/263 verts > 0. Topo deslocado: v14363/v7578
(±140, 1100, 0,2) mm. O palco deslocou 7.717 verts (era 8.509).

### Rasgo / piso (`951a489`)
- Tris do piso preservados: **504**, triangulação idêntica ao `f93589d`. **0/504 tris do piso na
  banda das nádegas em todas as poses.**
- Leque do v12309 confirmado idêntico: **[2796, 2802, 7512, 12292, 20792, 23137]**; máx por pose:
  base 16,5; ride/ass 94,2; amazon 63,3; boner 88,3; cum 56,2; blow 63,9 (sempre v12309–v12292 —
  estiramento da abertura das pernas, não rasgo).
- Máx aresta na banda: base 31,3; ride 37,8; amazon 62,4 (MORPH 67,2); boner 39,6;
  **cum 102,3** (MORPH 102,3; cruzando a linha média máx 38,8 mm — estiramento da coxa externa
  em x≈−235, z≈−259, não a fenda); blow 60,2.
- Pixel central (faixa 45–55% × 15–85%, cor de fundo (17,17,22)): `base_rearclose_off` **0,4% →
  0,5%** (o piso segura; centro (223,173,144) → (255,220,183)); `base_rear_off` 14,5% → 15,6%;
  `ride_rear_off` 46,4% → 43,3%.

## 5. V-VAL-24 — re-medição (`0ba86ec`) e confirmação (`02c600b`)

### Diag por fase (ponta real = flanco, v382; `vval24_diag5.gd`, `ride`)

| Fase | `f93589d` (medida 4) | `0ba86ec` | `02c600b` |
|---|---|---|---|
| ph 0,00 | 17,5 mm, +13,4 **FORA** | **147,9 mm, −107,4 DENTRO** | **147,9 mm, −107,4 DENTRO** |
| ph 0,25 | 5,9 mm, −3,3 DENTRO | **111,6 mm, −96,7 DENTRO** | **111,6 mm, −96,7 DENTRO** |
| ph 0,50 | 23,9 mm, +7,3 **FORA** | **81,0 mm, −76,9 DENTRO** | **81,0 mm, −76,9 DENTRO** |
| ph 0,75 | 6,1 mm, −1,5 DENTRO | **112,7 mm, −98,2 DENTRO** | **112,7 mm, −98,2 DENTRO** |

Ângulos: glande–canal **93,1 / 86,2 / 79,4 / 86,2°** (era 3,2 / 3,8 / 10,6 / 3,8°);
eixo–canal 157,8 / 151,2 / 144,5 / 151,2°; eixo–glande 65,7° constante.

**O sinal "DENTRO" a 81–148 mm é sem sentido físico** (o ponto de pele mais próximo é um vértice
distante da nádega/costas; a ponta está no espaço livre, não dentro do corpo). O que o número diz:
**a peça está 81–148 mm longe da pele dela — desengajada em todas as fases.**

Causa medida (a peça é **bit-idêntica** entre `f93589d` e `0ba86ec`: mesma ponta v382
(−0,014769, 0,445027, 0,013019), mesmo `DEF-Bone.001` (0,04511, 0,37476, 0,01052), mesmo eixo
(0,426564, 0,904311, 0,016287), mesma glande): **ela se moveu**. Pelve dela ph 0,00:
(−0,0085, 0,4780, +0,0067) → (−0,0087, 0,5006, −0,0532) (+22,6 mm Y, −59,9 mm Z); a âncora
vaginal (DEF-spine × VAG_LOCAL) foi de (0,0353, 0,4320, 0,0051) para (0,0360, 0,5434, −0,0600)
(+111 mm Y, −65 mm Z) — **a âncora passou de abaixo da pelve para acima dela**, e a direção do
canal virou ~90° (Y +0,724 → −0,687). Raiz: a rotação do `DEF-spine` nas poses absolutas (§3).

### Sweep — ápice vs flanco (`vval24_residuo_sweep5.gd`, `0ba86ec`)
- **Flanco (v382, ponta real):** 147,9 / 111,6 / 81,0 / 112,7 mm (diag, f=0).
- **ÁPICE** (98,2 mm de Bone.001 ao longo da glande): ~231 / ~190 / ~148 / ~191 mm (extrapolado
  f=0; medido em f=0,10: 225,8 / 184,4 / 142,2 / 184,7) — **mais longe que o flanco**.
- **MEIO:** ~224 / ~185 / ~148 / ~191 mm. Nenhum f em [0,10, 0,45] reduz a distância do flanco —
  o mínimo é no menor f em todas as fases e a distância **cresce** com f (ph 0,00: 236,8 → 287,9).
  **A rota de fix por translação ao longo do canal está morta neste HEAD** (no `29fe74f` ela era
  viável porque o canal apontava para a peça; agora aponta para longe).
- Direção f25 medida vs alvo `29fe74f`: **68,45°** de diferença.

### Renders do resíduo (`0ba86ec`, 12 closes ph0/ph0.5 ON/OFF × side/rear/low34)
Os closes de quadro da pelve **não enquadram a peça** (fora do quadro) — o controle ON/OFF é
inconclusivo neles. A evidência visual é o `ride_rearclose_off` (0,9 m): a peça rosa aparece
abaixo dela, angulada para longe, com vão visível até a pelve — coerente com os 81–148 mm.

**Nota de escopo:** o V-VAL-24 foi reclassificado como NÃO-VISÍVEL/bloqueado para FIX (rota
esgotada até o canal pousar). Esta medição não é um fix: é a constatação de que o resíduo
mudou de natureza — de 6–24 mm para 81–148 mm — por deslocamento da pose dela, e que persiste
idêntico no HEAD atual.

## 6. A referência correta — e por que o rest do GLB não serve

### 6.1 Base posada como referência (método do v8, reproduzido com instrumento próprio)
Como o rest skinado do GLB bind v3 está quebrado (§2), a referência usada para o `02c600b` é a
**figura da `base` posada** (dump do Godot + npz): quadro da pelve a partir dos ossos da base
(mesma fórmula de `analyze_rest`), região das nádegas derivada geometricamente nela, quadril
denominador pela mesma chamada de `analyze_pose` (482,8 mm — a chamada de `analyze_rest` dá
486,1 por artefato de binning; o denominador de P-1 do v8/m4 é 482,8). Script:
`posedbase_ref8.py`. Frente checada com os seios (sinal +1,0 nos dois HEADs).

### 6.2 P-1 silhueta vs região (não confundir)
- **Silhueta** (banda ±15 mm na altura do quadril, (0−xl)/tot): **0,5000/0,5000 na base posada
  dos dois HEADs** (xl −243,0/xr 243,0 no `951a489`; −243,5/243,5 no `02c600b`) — 0,50 por
  simetria, por construção da métrica. Não mede tamanho de nádega.
- **Região** (largura da nádega/quadril, na pele): 0,362 (`951a489`) → **0,523** (`02c600b`).

## 7. Verificação independente do Corpo Redondo v8 (`02c600b`)

GLB: md5 `5f73a065e83aaca53669217e5a907608`, 11.872.588 bytes, só esse arquivo no commit.
Diff próprio v8 × `951a489` (POSITION, pele): **274 verts movidos > 0,01 mm, 208 > 1 mm,
máx 76,5 mm** (v7906/v14691: (±237,5, 972, −80,8) — o vértice citado no relatório do v8);
**piso exatamente 0,0 mm** (263 verts); **v359 e v12309 bit-idênticos**. Topo: v7906 +48,2 mm em x.
**GLB-BYTE: `byteLength` 11.687.796 = extensão máx. dos bufferViews = chunk BIN real — RESOLVIDO.**

### 7.1 Tabela por pose (`02c600b`, base posada como referência, old-only)

| Pose | Quadril | P1L | P1R | Plateau | Fenda Y | Fenda Z | P3r | P4r | pelvis_align_med |
|---|---|---|---|---|---|---|---|---|---|
| base | 482,8 | **0,523** | **0,523** | 0,188 | 24,9 | 28,0 | 0,967 | 1,415 | 0,0 |
| ride | 789,7 | 0,838 | 0,652 | 0,037 | 15,9 | 7,1 | 0,958 | 1,456 | 16,3 |
| ass | 789,7 | 0,838 | 0,652 | 0,037 | 15,9 | 7,1 | 0,958 | 1,456 | 16,3 |
| amazon | 988,8 | 1,028 | 0,795 | 0,074 | −27,2 | 15,9 | 0,889 | 1,090 | 37,2 |
| boner | 901,6 | 0,893 | 0,738 | 0,036 | 2,8 | 3,7 | 0,944 | 1,538 | 16,3 |
| cum | 989,0 | 0,988 | 0,587 | 0,040 | 15,2 | 56,6 | 0,843 | 1,302 | 37,3 |
| blow | 997,4 | 0,988 | 0,800 | 0,069 | −6,1 | 34,7 | 0,866 | 1,228 | 26,8 |

**Conferência com o relatório do v8 (tabela §6): idêntico a 0,001 em P-1, quadril, plateau e
fendaZ em todas as poses.** Base: nádega L/R **252,5/252,5 mm** (v8: 252,5); razão bochecha/coxa
**1,360 / traseira 1,395** (eq 265,1 / coxa 195,0; eq_r 265,1 / coxa_r 190,1 — idêntico ao v8).
**Razão 1,360/1,395 vs ~1,5 do f_077: alvo NÃO atingido** (falta profundidade/cheio traseiro, não
largura — como o v8 conclui).

### 7.2 Delta `951a489` → `02c600b` (P-1 região)
base 0,362 → 0,523 (+0,161); ride 0,772/0,663 → 0,838/0,652; ass idem; amazon 0,863/0,639 →
1,028/0,795; boner 0,803/0,711 → 0,893/0,738; cum 0,828/0,486 → 0,988/0,587; blow 0,840/0,661 →
0,988/0,800. **P-1 sobe em todas as poses no lado L; no lado R sobe em todas exceto ride/ass
(−0,011, ruído)** — igual ao v8. P-3r idêntico por pose nos dois HEADs (peito intocado).
Cintura/ombros (base posada old-only, mesma receita de `analyze_rest`): **151,8 / 395,0 mm nos
dois HEADs** (cintura/quadril 0,314) — inalterados. (O "119,3 mm" de cintura do relatório do v8
usa outra definição/quadro; o delta 0,0 mm é o que importa aqui.)

### 7.3 Rasgo / piso (`02c600b`)
- Floor tris: **504**, 0/504 na banda em todas as poses. Leque do v12309 **idêntico** ao `951a489`
  (16,5 / 94,2 / 63,3 / 88,3 / 56,2 / 63,9) — o centro da fenda não foi tocado (gate zero para
  |x| < 80 mm).
- Máx aresta na banda: base **62,5 mm** (v8: 62,5 — era 31,3); ride/ass 63,7 (era 37,8);
  amazon 96,3 (MORPH 104,8); boner 56,1; **cum 102,3 — idêntico ao velho** (estiramento
  pré-existente da abertura das pernas); blow 94,9 (MORPH 95,4). Os maiores ficam na borda
  externa do equador (ex.: (312, −91, −81)), longe da fenda. Base: **0 arestas cruzando a linha
  média** (fenda íntegra); ride 15 (máx 21,4), amazon 48 (47,6), boner 15 (21,3), blow 35 (45,4)
  — estiramento das pernas, não rasgo.
- Pixel central: `base_rearclose_off` **0,5%** (fundo); `base_rear_off` 15,6%; `ride_rear_off`
  43,3%; `cum_rear_off` 43,3% — o piso segura no HEAD atual.
- Vão vestido–pele (≥ 5,0 mm no v8): **não re-medido aqui** (meu instrumento cobre só a pele);
  número do v8 mantido como dele, sem confirmação independente.
- **Rest continua inconsistente no `02c600b`**: `rest_skin_identity_med` = **116,06 mm** (igual ao
  `951a489`); a tabela de `analyze_rest` sobre o GLB v8 é artefato do mesmo jeito (P-1 0,500,
  quadril 522,3, rearmost_z −281,6). O rebuild do v8 corrigiu o byteLength, não o rest.

### 7.4 V-VAL-24 no `02c600b`
Diag bit-idêntico ao `0ba86ec` (§5): 147,9 / 111,6 / 81,0 / 112,7 mm; glande–canal 93,1 / 86,2 /
79,4 / 86,2°. Esperado: o campo F6 é zero na linha média e os ossos da peça/pelve não mudaram.

### 7.5 Renders (`02c600b`, Godot — a prova que o Lucas exige)
Frescos: base 8/8, ride 8/8, blow 4/4, cum 4/4 (`measure5-out/renders/` na worktree v8).
- **`base_rear_off` (2,4 m): a bunda é visivelmente mais larga e redonda** — dois globos grandes
  que ultrapassam bem as coxas, na direção do f_077. **Mas a silhueta tem quina**: o ponto mais
  largo de cada bochecha lê como ângulo/saliência (borda inferior-externa quase em asa), não
  arco liso; o vinco sub-glúteo ficou mais marcado. O v8 ressalva a quina como "leve"; no render
  ela lê mais forte que leve. É o próximo refinamento (alargar o bump em y_p, suavizar a queda),
  não um bloqueio — a barra de visibilidade foi cumprida.
- **`base_rearclose_off` (0,9 m): fenda fechada como linha limpa; a fita pálida facetada em
  chevron (V-VAL-25b) está proeminente no centro da fenda**, correndo por todo o comprimento
  visível — lê como espinha/zíper. **Inalterada pelo v8** (o relatório dele diz o mesmo).
- **`ride_rearclose_off` (0,9 m): fenda fechada; a peça aparece abaixo dela, rosa, angulada para
  longe, com vão visível até a pelve** — a prova visual do V-VAL-24 (§5).
- `blow_front_off`: o enquadramento de frente (quadro da pelve) não enquadra a boca — **o
  engajamento do `blow` (`c1e3c85`) NÃO foi confirmado visualmente aqui** (ver §9).
- `cum_front_off`: a peça não é legível neste enquadramento.

## 8. Renders (`951a489`) — completos
Frescos: base 8/8, ride 8/8, blow 4/4, cum 4/4 (`measure5-out/renders/` na worktree medida 5).
Olhados: fenda fechada no enquadramento normal em todas as poses; o piso em chevron aparece no
close de 0,9 m da `base` (V-VAL-25b, igual ao validador). A `ride` nova vs a do medida 4: mesma
pose reconhecível, mas pernas mais abertas, tronco mais inclinado à frente, braços/cabeça
diferentes, cabelo fluindo na horizontal na vista lateral.
- Incidente: na primeira passada de blow/cum/ride, os 2 shots OFF da `blow` foram pulados em
  silêncio (sem erro no log); o retry isolado produziu os 4/4. Flake sem causa identificada,
  resolvido por retry — registrado, não investigado.
- Closes ancorados em v359 (mesh-normal): **método FALHOU nos dois HEADs** — 10 renders por HEAD,
  todos em branco/pele plana. Diagnóstico: a câmera a 0,35 m ao longo da normal do piso acaba
  pressionada contra a coxa/nádega próxima (o ray-cast prévio já avisava: 5 tris atravessados na
  `ride`, 1 na `cum`); a normal precisava da base do `global_transform` do esqueleto (corrigido
  na 2ª tentativa — e mesmo assim o enquadramento é ocluso). A `cum` é corpo congelado por
  desenho (a âncora não se move entre fases — verificado no código); a `ride` move ~30 mm.
  O close útil continua sendo o `rearclose` de 0,9 m do quadro da pelve. Os renders em branco
  ficam como registro do método falho, não como evidência.

## 9. O que NÃO foi medido (limites honestos)
- **Engajamento do `blow` (`c1e3c85`, peça assentada na boca):** não medido. Meu instrumento de
  engajamento é ancorado no canal vaginal (VAG_LOCAL em DEF-spine); o oral precisa de outro
  instrumento (âncora na boca). O render frontal não enquadra a boca. É frente do agente do
  `blow`, não desta medição.
- **V-VAL-15 (`42da3f8`, peça da `amazon` em 150,4 mm DEF):** não re-medido (a peça é do
  masculino; meu escopo é o corpo dela + V-VAL-24 na `ride`).
- **Vão vestido–pele:** número do v8 (§7.3), sem confirmação independente.
- **V-VAL-26 (seios espremidos):** fora do escopo desta medição (frente própria em voo).
- **Nada validado no S25.** Tudo aqui é headless/PC.

## 10. Vereditos por item

| Item | Veredito |
|---|---|
| P-1 região (`02c600b`) | **PASS** — 0,523 ≥ 0,50 (era 0,362) |
| Razão traseira (`02c600b`) | **NÃO atingido** — 1,360/1,395 vs ~1,5 (falta cheio traseiro em z) |
| GLB-BYTE (`02c600b`) | **RESOLVIDO** — byteLength 11.687.796 = real |
| Rest do GLB bind v3 (`02c600b`) | **FAIL persiste** — identidade 116,06 mm; `analyze_rest` sobre o GLB é artefato |
| Piso do vale (`02c600b`) | **CONFIRMADO** — 504 tris, 0/504 na banda, pixel 0,5%, leque inalterado |
| V-VAL-25b chevron (`02c600b`) | **PERSISTE** — fita pálida facetada proeminente no close |
| V-VAL-24 (`02c600b`) | **REGREDIDO, persiste** — 81–148 mm (era 5,9–23,9 mm); fix por translação morto |
| Quina da F6 (`02c600b`) | **Ressalva visual** — mais larga/redonda, mas ângulo no ponto mais largo + vinco marcado |
| Cintura/ombros/peito (`02c600b`) | **Inalterados** — 151,8/395,0 mm; P-3r idêntico por pose |
| Poses absolutas (`951a489`) | **NÃO reproduzem as antigas** — resíduos Kabsch até 95 mm (amazon), DEF-pelvis identidade, spine ×1,65–1,95 |

## 11. Operação — o que aconteceu nos bastidores

- **Re-base no meio do trabalho** (ordem do coordenador): o remoto andou `951a489` → `02c600b`
  durante a sessão; as medições do corpo foram re-baseadas e cada número carrega o seu HEAD (§1).
  A worktree do V-VAL-24 (`0ba86ec`) foi removida depois do trabalho concluído para aliviar a
  quota (a branch `corpo-redondo-measure5-vval24` está preservada no repo; logs e renders do
  V-VAL-24 vivem na worktree medida 5).
- **Quota de disco (EDQUOT):** o `cp` dos `.import` falhou 3× com "Disk quota exceeded" mesmo com
  48 GB livres no `df` — quota compartilhada com ~25 agentes. Aliviada removendo a worktree do
  V-VAL-24 (245 MB) + o `.godot` da worktree medida 5 (106 MB, regenerável — o trabalho Godot
  nela estava concluído). Depois o Lucas apagou 12 entradas da lixeira (14 GB liberados de fato;
  88 GB usados / 63 GB livres). **Lição: o EDQUOT é transitório e recorrente; esperar e retentar
  funciona, mas liberar o que é regenerável é mais rápido.**
- **Import do GLB v8:** o `--headless --import` completo travou 2× (12+ min, 2–3% CPU, RAM em
  174 MB livres). Solução (a mesma do v8): miniprojeto só com `hibana.glb` + 4 PNGs
  (`/tmp/minproj8`, import em 93 s, `source_md5` confirmado `5f73a065…`) e cópia do `.scn`/`.md5`
  para o `.godot` do projeto cheio (+ backup em `measure5-out/hibana_v8_import/`).
  **Armadilha 1:** `rm -f .godot/imported/hibana.glb.*` NÃO apaga `hibana.glb-<hash>.scn`
  (o nome tem `-`, não `.`) — o import reutilizou o `.scn` velho (`source_md5` 135748ee).
  Apagar pelo nome exato. **Armadilha 2:** o `.scn` do miniprojeto referencia os PNGs pelos UIDs
  do miniprojeto — sem os 4 `.import` dos PNGs no projeto cheio, o load falha
  ("No loader found for resource"). Copiar os `.import` junto. **Armadilha 3:** `/tmp` foi
  limpo no meio da sessão (o miniprojeto do v8 sumiu) — nada em `/tmp` sobrevive; o backup do
  `.scn` vive no workspace.
- **Closes ancorados:** 2 tentativas, 20 renders, método falho (§8). A direção mesh-normal estava
  certa; o problema é oclusão (pernas/nádega entre câmera e âncora) — o ray-cast prévio já
  dizia isso. Não insistir numa 3ª tentativa sem mudar a geometria da câmera (distância maior
  ou ângulo lateral).
- **Custos:** dump 82 s; skin ~17 s; tear ~86 s; diag V-VAL-24 ~107 s; sweep ~715 s; renders
  estáticos ~10,5 min (24 shots); closes ancorados ~7,7 min (10 shots). Carga da VM 24–43.

## 12. Arquivos

- Relatório: `scratch/corpo-redondo-measure5/CORPO_REDONDO_MEASURE5_REPORT.md` (este)
- Worktree medida 5 (`951a489`): scripts `*5` (`dump_pose_bones5.gd`, `skin_from_godot_dump5.py`,
  `render_measure5.gd`, `render_v12309_anchor5.gd`, `vval24_diag5.gd`, `vval24_residuo_sweep5.gd`,
  `vval24_residuo_render5.gd`, `measure_tear5.py`, `measure_tear_floor5.py`, `audit_floor5.py`,
  `audit_diag5.py`, `audit_rest5.py`, `oldonly_morph5.py`, `oldonly_full5.py`, `tear_tail5.py`,
  `check_pixel5.py`); logs (`import5.log`, `dump5.log`, `skin5.log`, `audit_floor5.log`,
  `audit_diag5.log`, `audit_rest5.log`, `oldonly_morph5.log`, `oldonly_morph5b.log`,
  `oldonly_full5.log`, `tear_floor5b.log`, `tear_tail5.log`, `render5_ride_base.log`,
  `render5_blow_cum_ride.log`, `render5_blow_retry.log`, `render5_anchor.log`,
  `render5_anchor2.log`, `vval24_diag5.log`, `vval24_sweep5.log`, `vval24_render5.log`);
  `measure5-out/` (bones, npz, `ride_current_measure.json` [contaminado — ver §4],
  `oldonly_full.json`, renders incl. `vval24_ph_*` e `*_v359_*`).
- Worktree v8 (`02c600b`, branch `corpo-redondo-measure5-v8`): mesmos scripts com caminhos
  re-apontados + `posedbase_ref8.py` (novo — referência da base posada); logs (`import8.log`,
  `import8b.log`, `dump8.log`, `skin8.log`, `audit_diag8.log`, `audit_rest8.log`,
  `posedbase8.log`, `tear_floor8.log`, `render8.log`, `render8_anchor.log`,
  `vval24_diag8.log`); `measure5-out/` (bones, npz, `posedbase_full8.json`,
  `hibana_v8_import/` [backup do `.scn`/`.md5`], renders).
- **NÃO commitados:** `measure5-out/glb_*.bin` (extraíveis do git), `.godot`, PNGs `hibana_emit_*`,
  `.import` dos PNGs (gerados pelo import, não estão no git — ver §11 armadilha 2).

## 13. Lições aprendidas (para a próxima medição)

1. **O rest do GLB não é confiável no bind v3.** Antes de qualquer tabela, rode o gate de
   identidade do rest (`rest_skin_identity_med`); se for > 1 mm, a referência tem que ser a
   base posada — e o denominador de P-1 tem que vir da mesma chamada de `analyze_pose`
   (482,8), não da de `analyze_rest` (486,1 por binning).
2. **P-1 tem dois nomes.** Silhueta 0,50 por simetria; região é o alvo. Reportar os dois,
   sempre, com o HEAD de cada um.
3. **A peça não se moveu; ela se moveu.** No V-VAL-24, provar que a peça é bit-idêntica isola
   a causa na pose dela — sem isso, o diagnóstico persegue o objeto errado.
4. **Ápice ≠ ponta.** O ápice geométrico (98,2 mm) está mais longe que a ponta real (flanco,
   5,8 mm mais curta) — medir os dois separadamente, sempre.
5. **Ray-cast antes de renderizar closes.** Se o segmento câmera→âncora cruza pele, o close
   sai em branco — o número já diz isso antes de gastar 8 min de Godot.
6. **`/tmp` some.** Backup de `.scn`/`.md5` no workspace, nunca só em `/tmp`.
7. **`.godot` copiado entre worktrees mente.** Conferir `source_md5` depois do import, sempre;
   o glob `hibana.glb.*` não apaga `hibana.glb-<hash>.*`.
