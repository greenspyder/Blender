# Corpo Redondo — Re-medição no HEAD novo + piso de vale (agente medida 4)

**Frente:** "Corpo Redondo" (bunda quadrada / proporções / jiggle) — tema geral "Fidelidade V30".
**Data:** 2026-12-10. **Agente:** medida 4 (reposição imediata do medida 3, loop sem parar).
**Repo:** `greenspyder/Blender`, branch `rose/menu-v2`.
**HEAD inicial da sessão:** `29fe74f` (confirmado por `ls-remote` no início).
**O remoto avançou 2× durante a sessão:** `29fe74f` → `45a29b9` (V-VAL-11: pelve dele
levantada em `boner`/`cum` + `db5e6e8` ritmo do `blow`) → **`f93589d`** ("Close central
buttock cleft with valley floor in GLB", só `hibana.glb`). **A medição final é sobre o
`f93589d`** (rebase por hash, §1). A medição intermediária sobre o `29fe74f` (GLB v7)
está preservada no commit `4a82bb9` e em `measure4-out-v7-29fe74f/`.
**Nenhum arquivo do jogo foi alterado por este agente** — só medição, renders e relatório.
Método idêntico ao do medida 3 (mesmos scripts, sufixo `4`; `measure_whole_mesh.py` do
4/7 reutilizado sem alteração).

## 0. Resumo executivo

1. **Cherry-pick do `0b305da` (medida 3) aplicado limpo** sobre o HEAD novo (`959145f`
   após o rebase para `f93589d`; era `488538f` sobre o `29fe74f`). Push da branch só
   após a re-validação desta sessão (§9).
2. **GLB v7 medido pela 1ª vez (HEAD `29fe74f`, blob `4cc050f2`, md5 `df9ea748…`):**
   quadril 477,5 → **481,3 mm (+3,8)**; nádega 170,4 → **172,9 mm (+2,5)**;
   **P-1 região 0,357 → 0,359 (+0,002)**; plateau **0,133 — inalterado**; fenda Y/Z
   40,8/36,8 inalterados; P-3/P-4, cabelo, cintura, ombros idênticos. A v7 é de novo
   um alargamento de quadril/coxa — o deslocamento máx. (10,1 mm) está na
   **frente-baixa da coxa**, não na fenda.
3. **Razão bochecha/coxa da v7 CONFIRMADA com instrumento próprio: 1,233 → 1,295**
   (equador 247,6→249,5; coxa 200,8→192,6; rear-only 1,245→1,291) — os 4 números
   reproduzem o relatório da v7 a 0,1 mm. Alvo 1,28 atingido. **Ressalva (§3.1):**
   a tabela da v7 afirma "P-1 0,50/0,50 ✓" — esse é o P-1 **silhueta** (0,5000 na
   minha tabela também), não o P-1 **região** (0,359). O alvo §7 (+68 mm/nádega)
   NÃO foi atingido pela v7.
4. **Piso de vale (`f93589d`, blob `08942eee`, md5 `f8b6d53c…`, 11.632.392 bytes)
   — TODOS OS GATES CONFIRMADOS com instrumento próprio (§5):** raio x=0 y 0,68–0,96
   HIT 29/29 (z −50,8→−40,6, idêntico ao relatório do piso); raio x=±15 HIT 13/13;
   verts antigos 0,0000 mm; 263 verts / 504 tris novos, aresta máx. 33,8 mm;
   equador/razão/traseira/frente idênticos; `byteLength` == extensão máx. 11.373.036.
   Pixel central: `base_rearclose_off` 11,0% → **0,4%** fundo. Olhado: fenda fechada
   no enquadramento normal; no close de 0,9 m o piso mostra a textura facetada /
   "dentinhos" que o relatório do piso já ressalvava (§5) — confirmo com meus olhos.
5. **O corpo dela NÃO mudou com o piso (controle old-only, §4):** ossos bit-idênticos
   (delta 0,000000) e malha antiga bit-idêntica em todas as poses. Os deltas que o
   run com-piso mostra (quadril da `boner` +5,6 mm; fendaZ da `cum` 62,8→60,4;
   coxa +23,6/+27,0 mm no repouso) são **artefatos dos 263 verts do piso entrando
   nas máscaras/alinhamento das métricas**, não mudança do corpo — documentado em §4.
6. **V-VAL-24 CONFIRMADO independentemente no `f93589d` (§7):** meshtip→pele por fase
   bit-idêntico ao agente do fix (ph 0,00: 17,5 mm +13,4 FORA; ph 0,25: 5,9 mm −3,3
   DENTRO; ph 0,50: 23,9 mm +7,3 FORA; ph 0,75: 6,1 mm −1,5 DENTRO). O piso não
   mudou nenhuma medida de contato da `ride`.
7. **Rasgo central (V-VAL-25), 5ª tentativa (§6):** o rasgo **não existe mais para
   reproduzir** — o piso o fecha (raio + pixel + renders). A rota nova (ancorar no
   vértice da fenda) foi tentada: o rastreamento do vértice funciona, mas a
   **direção de vista do quadro da pelve falha na `cum`** (os 2 closes mostram a
   frente dela, como no medida 3). Correção de identidade: o vértice rastreado é o
   **v359** (dupla v359/v360), não o v12309 — e o morph MOVE o v12309 em 12,1 mm
   (correção ao medida 3, §6.3). Deixo a direção mesh-normal calculada para o
   próximo agente (§6.4).
8. **Custo da sessão:** carga média 24–55 (cerca de 20 agentes no mesmo VM de
   1,5 CPU) — cada render Godot levou ~2–6 min. O passe estático do `f93589d`
   ficou em 26/36 (base/ass/amazon/boner completos; ride 5/8; cum 1/4; blow 0/4
   seguem com os renders do `29fe74f`, §8). Um restart do serviço matou o 1º
   passe (0 renders, recuperado).

## 1. Método e linhagem

Scripts (nesta worktree, sufixo `4`): `dump_pose_bones4.gd`, `skin_from_godot_dump4.py`,
`render_measure4.gd`, `render_v12309_anchor4.gd` (novo: close ancorado no vértice),
`vval24_diag4.gd` (cópia sem alteração do `vval24_diag.gd` do agente do fix),
`measure_tear4.py` (v6→v7), `measure_tear_floor.py` (novo: piso por pose),
`audit_floor4.py` (novo: raio próprio Möller–Trumbore + gates do piso),
`check_pixel4.py` (novo: pixel central antes/depois).

1. **HEADs:** `ls-remote` no início: `29fe74f`. Durante a sessão: `45a29b9`
   (`db5e6e8` + `9860657`/`45a29b9`, só `hibana_blow/boner/cum.gd` — sem GLB) e
   `f93589d` (só `hibana.glb`). `git fetch origin rose/menu-v2` só atualiza o
   `FETCH_HEAD` (armadilha registrada pelo agente do piso) — o rebase foi por hash.
2. **Cherry-pick `0b305da`** → `488538f` sobre `29fe74f`, limpo (só arquivos novos
   na raiz do repo). Após o rebase para `f93589d`: `959145f`.
3. **Medição `29fe74f` commitada** (`f7b5846`, depois `4a82bb9` no rebase) antes do
   rebase — para o rebase exigir árvore limpa (nunca `git stash`: compartilhado
   entre worktrees).
4. **Rebase** para `f93589d` com `GIT_COMMITTER_*` no env (sem ele, fatal — lição
   do agente do piso). Limpo (meus commits só tocam arquivos de medição).
5. **Import forçado:** `.godot/` copiado da worktree do medida 3; `.scn`/`.md5` do
   `hibana.glb` apagados + `--headless --import --quit`. **Incidente:** a 1ª
   tentativa do re-import produziu um log de 33 linhas sem scan (nada importado);
   a 2ª tentativa funcionou. `source_md5="f8b6d53c63178579b8ee67650203c3f9"`,
   `.scn` 4.490.709 bytes. (O `--import` do Godot trava no shutdown com leaks —
   o `.scn`+`.md5` é a prova, não o exit code.)
6. **Dump no Godot** (`dump_pose_bones4.gd`): rest + 7 poses, 2× (29fe74f e f93589d).
7. **LBS em Python** (`skin_from_godot_dump4.py`): mesma cadeia do medida 3.
   **V1 passa nos dois HEADs: mediana 0,0001 mm** (p90 0,0002, máx. 0,0003).
8. **Controle old-only:** as malhas do `f93589d` re-medidas com só os 27.161 verts
   antigos + repouso v7 como referência — prova que o corpo não mudou (§4).
9. **Renders** sob Xvfb: `render_measure4.gd` (36 estáticos; 26 frescos no
   `f93589d`, §8) + `render_v12309_anchor4.gd` (2 closes da `cum`, §6.2) +
   `vval24_diag4.gd` (diag por fase da `ride`, §7).

**Validações (todas passam):**
- **V1** — LBS com as globais de repouso do Godot reproduz o `skinned_rest` Python:
  mediana **0,0001 mm** (29fe74f e f93589d).
- **V2** — landmarks da ride no palco: pelve **0,428 m**; mãos **0,5247/0,4650 m**
  (revert `2288025`: 0,428 m ✓, +0,53/+0,47 m ✓). Idênticos nos dois HEADs.
- **V3** — a base no `29fe74f` reproduz o repouso do GLB v7 (P-1 0,359; fenda Z
  36,8; P-3r 0,951; P-4r 1,132); a base no `f93589d` reproduz o repouso do GLB
  com piso nos mesmos números (old-only).
- **Topologia:** v6/v7 têm os **mesmos 51.956 triângulos, índices idênticos**; o piso
  acrescenta 263 verts / 504 tris no fim (índices antigos idênticos).

## 2. O que mudou do `fd09626` (v6) para o `29fe74f` (v7) — repouso

A cadeia entre os dois GLBs é só o `2f65863` ("Deepen Hibana buttock crease to
1.28 ratio"). Verificação do blob por `ls-tree`: `fd09626` = `cfbc7fc9…` (md5
`7e310157…`); `29fe74f` = `4cc050f2…` (md5 `df9ea748…`).

| Medida (repouso) | v6 (fd09626) | v7 (29fe74f) | Δ |
|---|---|---|---|
| Quadril (banda da pelve) | 477,5 | **481,3** | **+3,8 (+0,8%)** |
| Nádega traseira L / R | 170,4 / 170,4 | **172,9 / 172,9** | **+2,5 (+1,5%)** |
| **P-1 região** | **0,357** | **0,359** | **+0,002 (≈0)** |
| P-2 (centros 183,3 → 183,9 mm) | 0,384 | 0,382 | −0,002 |
| Fenda Y / Z | 40,8 / 36,8 | 40,8 / 36,8 | 0,0 / 0,0 |
| Plateau | 0,133 | **0,133** | 0,000 |
| Redondeza XY | 0,756 | 0,751 | −0,005 |
| Traseiro máximo | −68,0 | −68,0 | 0,0 |
| Coxa L / R (largura) | 245,3 / 245,3 | 247,2 / 247,2 | +1,9 |
| Cintura / ombros / P-3 / P-4 / P-5–P-9 / cabelo | 156,0 / 383,6 / 1,077 / 1,152 / … | idênticos | 0,000 |
| Cintura/quadril | 0,327 | 0,324 | −0,003 |
| Quadril/ombros | 1,245 | 1,255 | +0,010 |

Mapa do deslocamento v7 vs v6 (malha de repouso): **576 verts >1 mm, 118 >5 mm,
2 >10 mm, máx. 10,1 mm, mediana 0,000**. Os 8 maiores estão todos em
**(x≈±123–187, y≈−272…−294, z≈+28…+127) mm** — frente-baixa da coxa, simétricos
(o mesmo lugar do deslocamento v6). A v7 é a v6 + o mesmo tipo de mudança: alarga
a banda e mexe na coxa frontal; a fenda não se move (deslocamento 0,00 mm na
faixa |x|<20 mm — confirmado pelo relatório da v7 e por este mapa). O ganho de
P-1 continua não acontecendo: o quadril cresceu junto (+3,8 mm).

## 3. Por pose no HEAD `29fe74f` (GLB v7) — tabela nova, mesmo método

`P1L/P1R` por pose seguem contaminados pelo espalhamento das pernas — os sinais
firmes por pose são **fenda Z** e **P-3 robusto**. `ass` = `ride` espelhada de novo.

| Pose | Quadril pose | P1L / P1R* | P-2* | Fenda Z | Fenda Y | Red. XY | Plateau | **P-3 rob** | P-4 rob | Pelve y |
|---|---|---|---|---|---|---|---|---|---|---|
| base | 481,3 | 0,359 / 0,359 | 0,382 | **36,8** | 40,8 | 0,751 | 0,133 | **0,951** | 1,132 | 1,014 |
| **ride** | 675,2 | 0,646 / 0,561 | 0,758 | **16,2** | 26,3 | 0,559 | 0,034 | **0,932** | 1,151 | 0,428 |
| ass | 675,2 | 0,646 / 0,561 | 0,758 | **16,2** | 26,3 | 0,559 | 0,034 | **0,932** | 1,151 | 0,428 |
| amazon | 807,3 | 0,703 / 0,528 | 0,688 | **22,5** | 8,4 | 0,597 | 0,077 | **0,898** | 1,245 | 0,480 |
| boner | 760,8 | 0,660 / 0,594 | 0,757 | **10,9** | −1,9 | 0,496 | 0,034 | **0,922** | 1,223 | 0,469 |
| cum | 856,0 | 0,707 / 0,434 | 0,621 | **62,8** | 43,2 | 0,616 | 0,042 | **0,838** | 0,950 | 0,228 |
| blow | 788,3 | 0,717 / 0,545 | 0,664 | **43,5** | 7,3 | 0,640 | 0,077 | **0,877** | 1,185 | 0,370 |

\* contaminado pelo espalhamento das pernas — não é P-1/P-2 intrínseco.

Δ vs v6 (tabela do medida 3 §3): quadril pose −1,0…+4,1 mm (cum +4,1; blow +3,1;
base +3,8); fenda Z: base/ride/ass/amazon/boner/blow 0,0; **cum +2,5 (60,3→62,8)**;
fenda Y, plateau, redondeza XY, P-3r/P-4r, pelve_y: idênticos a ±0,01 em todas as
poses. A v7 não muda nenhuma pose além do alargamento de quadril/coxa — exceto o
+2,5 mm de fenda Z na `cum`, que é ruído de vértice de topo no perfil (mesma
ressalva do medida 3 para a `boner`).

### 3.1 Razão bochecha/coxa da v7 — reprodução independente (instrumento próprio)

Definição do agente da v7: equador = x_max/lado na banda y 0,85–0,90 m; coxa =
x_max/lado na banda y 0,70–0,75 m; razão = equador/coxa. Medido aqui do zero
(`analyze_rest` + bandas, sem reutilizar os números dele):

| | v6 | v7 | relatório v7 |
|---|---|---|---|
| Equador (x_max/lado) | 247,6 | **249,5** | 249,5 ✓ |
| Coxa (x_max/lado) | 200,8 | **192,6** | 192,6 ✓ |
| **Razão bochecha/coxa** | 1,233 | **1,295** | 1,295 ✓ |
| Razão traseira (só z<−10 mm) | 1,245 | **1,291** | 1,291 ✓ |

**Alvo 1,28 alcançado — confirmado independentemente, número por número.**
**Ressalva de leitura:** a tabela da v7 traz a linha "P-1 (cada nádega/quadril,
`base`) 0,50/0,50 ✓ alvo §2.5.10". Esse 0,50 é o P-1 **silhueta**
(`P1_silhouette_L/R = 0,5000` na minha tabela também — é 0,50 por construção da
métrica de silhueta). O P-1 **região** — o da tabela §5 de alvos, nádega/quadril
medido na pele — é **0,359** na v7. A v7 NÃO atingiu o alvo de P-1 região; o
próximo agente não deve herdar o 0,50 como se fosse o P-1 região.

## 4. O piso (`f93589d`) não muda o corpo dela — controle old-only

Atenção: medir o `f93589d` com as mesmas métricas dá deltas que PARECEM mudança
do corpo — e não são. O piso acrescenta 263 verts perto da linha média cujos
ossos dominantes incluem pelve/coxa; eles entram nas máscaras e no alinhamento
de Kabsch das métricas. Prova por controle (malha do piso com só os 27.161 verts
antigos + repouso v7 como referência):

| Pose | Quadril (com piso) | Quadril (old-only) | v7 (29fe74f) | Fenda Z (com piso) | Fenda Z (old-only) |
|---|---|---|---|---|---|
| base | 481,3 | 481,3 | 481,3 | 36,8 | 36,8 |
| ride | 675,2 | 675,2 | 675,2 | 16,3 | 16,2 |
| ass | 675,2 | 675,2 | 675,2 | 16,3 | 16,2 |
| amazon | 807,3 | 807,3 | 807,3 | 22,8 | 22,5 |
| boner | **766,4** | 760,8 | 760,8 | 11,0 | 10,9 |
| cum | 855,9 | 856,0 | 856,0 | **60,4** | 62,8 |
| blow | 788,3 | 788,3 | 788,3 | 43,8 | 43,5 |

- **Ossos bit-idênticos:** o dump do Godot no `f93589d` vs `29fe74f` difere em
  **0,000000** (rot+trans) em todas as poses — a BASE_POSE dela não foi tocada
  (o V-VAL-11 só mexeu no masculino e na peça, como os commits declaram).
- **Old-only bit-idêntico ao v7** (a 0,1 mm) em quadril, P1L/P1R, P-3r, P-4r e
  pelve_y em todas as poses. O corpo dela é o mesmo; só o piso foi acrescentado.
- Os deltas com-piso são artefatos, com mecanismo identificado: (a) quadril da
  `boner` +5,6 mm — os verts do piso entram no bloco da pelve do Kabsch e
  arrastam o quadro (`pelvis_align_med` 17,94→18,67 mm na `boner`; 17,70→18,44 na
  `ride`); (b) fenda Z da `cum` 62,8→60,4 — o piso É pele agora, e a métrica de
  profundidade lê o fundo do vale (mais raso) em vez do vazio; (c) repouso:
  coxa L/R +23,6/+27,0 mm e `pelvis_bone_region_R` +2,7 mm — os verts do piso
  (dominantes coxa/pelve) estendem o AABB em x no quadro da pelve (o quadro
  mistura o z −51..+9,8 mm deles no x). **A partir daqui, as métricas de região
  precisam excluir os 263 verts do piso (índices ≥ 27161) ou o baseline muda sem
  o corpo mudar.** P-1 região, plateau, quadril, fenda Y/Z, P-3/P-4, cabelo,
  cintura e ombros no repouso: **idênticos** com-piso e old-only.
- Lição durável: um acréscimo de geometria perto da linha média contamina
  métricas de máscara; o controle old-only passa a ser obrigatório a cada GLB
  que some verts.

## 5. Gates do piso — confirmação independente (`audit_floor4.py`)

Instrumento próprio: ray casting Möller–Trumbore vetorizado em numpy sobre a
prim da pele (`Plane.017`/`skin.001`), quadro local do GLB, raio de −Z em
direção a +Z. Não reutiliza o `audit_tear_v7.py` do agente do piso.

| Gate (relatório do piso) | Medido aqui | Veredito |
|---|---|---|
| G1 raio x=0, y 0,68–0,96 HIT 28/28, z −50,8→−40,6 | base MISS 28/29 (só y=960 acerta, −41,3); **piso HIT 29/29, z −50,8→−40,6** | **✓ idêntico** |
| G2 raio x=±15, y 700–940 HIT todos | base MISS 11/13; **piso HIT 13/13** | **✓** |
| G3 verts antigos 0,0000 mm | **máx 0,0000 mm; 0 verts >1 mm e >0,01 mm** | **✓** |
| G4 263 verts / 504 tris novos; aresta máx 33,8 mm | **263 / 504; máx 33,8 mm** (p99 26,2; med 16,8) | **✓** |
| G5 equador 249,5 / coxa 192,6 / razão 1,295 / traseira −115,9 / frente +100,4 | **idênticos, número por número** | **✓** |
| G6 `buffers[0].byteLength` ≥ extensão máx dos bufferViews | **11.373.036 == 11.373.036** | **✓** |
| G7 períneo 0,00 mm | seleção na minha definição (|x|<20, y 0,60–0,70) é **vazia (0 verts)** — não uso esse número; o G3 (0,0000 mm em TODOS os verts antigos) já implica o períneo | **✓ por inclusão** |
| Piso (verts novos) | x ±32,0; y 676–955; z −50,9…+9,8 mm | — |

Detalhe G1 (piso, z do 1º hit em mm): y680 −50,8; y700 −50,0; y750 −48,1; y800
−46,3; y850 −44,4; y900 −42,5; y950 −40,6; y960 −41,3 (= o fecho natural, igual
na base). Detalhe G2: em x=±15 o raio no piso varia −60,1…−9,8 — o extremo
−60,1 é a parede da bochecha em y baixo, não o piso; o gate do agente do piso
("HIT em todos") confirma-se de qualquer forma.

**Pixel central (instrumento próprio, `check_pixel4.py`):** faixa central
(colunas 45–55%, linhas 15–85%), fração de pixels EXATAMENTE da cor do fundo
(17,17,22), antes (`29fe74f`, renders extraídos do commit `4a82bb9`) → depois
(`f93589d`):

| Render | Antes | Depois | Pixel central |
|---|---|---|---|
| `base_rearclose_off` (0,9 m) | 11,0% | **0,4%** | pele (223,173,144) → pele |
| `base_rear_off` (2,4 m) | 16,2% | **14,5%** | pele → pele |
| `base_rear_on` / `base_rearclose_on` | 7,8% / 0,0% | 7,8% / 0,0% | branco (vestido) |
| `ride_rear_off` (2,4 m) | 46,4% | 46,4% | — |

O resíduo de 14,5% no `base_rear_off` é o vão legítimo ENTRE AS COXAS abaixo da
fenda (o mesmo resíduo que o agente do piso mediu: 14,6% no close baixo), não
fenda. O `ride_rear_off` não muda (2,4 m, o piso não é visível na faixa — o
fundo ali é o vão entre as pernas). `cum_rear_off` NÃO foi re-renderizado no
`f93589d` neste passe (ficou o arquivo do `29fe74f`) — excluído da tabela, não
é evidência.

**Olhado (meus olhos, renders do `f93589d`):** `base_rear_off` (2,4 m) — fenda
como linha limpa de pele, sem cunha preta; nádegas redondas (1,28).
`base_rearclose_off` (0,9 m) — o piso aparece como faixa vertical de pele
contínua no centro da fenda, **com as bordas facetadas / "dentinhos"**
visíveis — confirmo a ressalva do relatório do piso (§5): invisível no
enquadramento normal, visível no close extremo. É acabamento, não o defeito P1.

## 6. Rasgo central (V-VAL-25), 5ª tentativa

### 6.1 O rasgo não existe mais para reproduzir

Somando: raio (G1/G2) + pixel (§5) + renders estáticos + arestas com piso
(§6.4) + leque do v12309 idêntico (§6.4). **O defeito que o Lucas viu no
`2fd5d1d` está fechado pelo piso no `f93589d`.** Não há mais buraco para a 5ª
tentativa reproduzir — a tentativa virou verificação de fechamento, e o
fechamento verifica-se por 3 instrumentos independentes.

### 6.2 A rota ancorada no vértice — o que funcionou e o que falhou

`render_v12309_anchor4.gd`: câmera ancorada na posição skinada ao vivo do
vértice do fundo da fenda (0,35 m, FOV 30; + variante por baixo-trás 0,30 m /
−0,28 m, FOV 35), 8 fases do ciclo 0,6 Hz, roupa OFF/ON, `cum` e `ride`.
**O rastreamento funciona:** o vértice foi localizado nas superfícies de
`body_011` (surf 0, idx 659) e a âncora imprime por fase
(`cum f00 anchor=(0.303893, 0.212102, 0.055474)`, pelve `(0.305834, 0.22804,
0.030995)`). **A direção falha na `cum`:** os 2 closes obtidos (f00 rear e
f00 lowrear) mostram a **frente** dela (rosto, seios) — o mesmo modo de falha
do medida 3. A direção de vista veio do quadro da pelve (`fwd` do
`_pelvis_frame`); na `cum` esse `fwd` não aponta para trás do corpo
(`frente: (-0.852, 0.166, -0.497)` no palco — a câmera cai do lado da frente).
O passe foi interrompido após 2/20 closes da `cum` (carga 55, ~6 min/render —
§8); a `ride` não chegou a rodar.

### 6.3 Correções de identidade — o vértice rastreado NÃO é o v12309

Verificação em Python (posições morpadas com o `morph_offsets` do medida 3):
o vértice Godot encontrado (local morpado (−0,004437, 0,999834, −0,056774),
pesos pelvis.L 0,30 / spine 0,28 / pelvis.R 0,26 / thigh.L 0,16) é o **GLB
v359 (dupla v359/v360 — vértices duplicados, mesma posição e pesos), com
distância 0,00 mm** após o morph peso 1,0. O v12309 morpado (peso 1,0) está em
(4,8, 1000,0, −66,8) — 9,0 mm do v359. O v359 fica na parede esquerda da
fenda, 9 mm do fundo — para um close de 0,35 m a diferença de enquadramento
é desprezível, e os 2 renders valem como prova de enquadramento do fundo da
fenda; mas a identidade correta é **v359**, não v12309.

**Correção ao medida 3:** o morph **MOVE** o v12309 — offset peso 1,0 de
**(+3,47, 0, −11,57) mm = 12,1 mm** (quase todo em −z, mais fundo). A afirmação
"v12309 tem influência de morph ≈0" está errada: o termo B (`back`) do morph
não some perto da linha média — só o termo A (`outer`) some. O v12309 morpado
fica 11,6 mm mais fundo na `cum`.

**Correção ao leque do medida 3:** os vizinhos diretos do v12309 nos
triângulos são **[2796, 2802, 7512, 12292, 20792, 23137]** (6). Os v19076 e
v19055 citados pelo medida 3 **não são vizinhos diretos** (0 triângulos
compartilhados com o leque); o v19076 é um vértice quase-coincidente com o
v12309 (2,8 mm em x, mesma y/z) mas **não conectado a ele** — é um duplicado
próximo, não parte do leque.

### 6.4 Arestas e leque com o piso (por pose, com morph)

`measure_tear_floor.py` — o piso não cria arestas longas novas: banda máx.
(base 30,8; `cum` MORPH 53,1 — idêntico ao v7; >30 mm na `cum` MORPH 577 vs
579 no v7). **Leque do v12309 idêntico ao v7 em todas as poses** (LBS): base
15,3; ride 88,3; ass 88,3; amazon 58,9; boner 83,0; cum 54,6; blow 57,9 mm
(máx. sempre v12309–v12292). O piso não toca o leque. O morph move os verts
novos do piso até 14,4 mm (155/263 com off>0 a peso 1,0) — o piso respira com
o morph, sem rasgar.

Sobre o 88,3 mm da `ride` (novidade desta rodada — o medida 3 não o via): o
filtro de banda dele exigia os 3 vértices do triângulo na banda (y ±120, z<−20);
na `ride` os dois extremos saem da banda (v12309 em (−26,1, −10,4, −7,0);
v12292 em (52,6, −27,9, +29,2) no quadro da pelve) — é o estiramento do
espalhamento das pernas, do fundo da fenda para a frente da coxa. Não faz
ponte por cima da fenda; não lê como rasgo.

### 6.5 Próxima tentativa (para o próximo agente do loop)

A direção tem que vir da **malha**, não do quadro da pelve. Calculei (Python,
a partir do npz posado + tris do piso) a normal média orientada dos 504 tris
do piso no espaço do palco (t0):

| Pose | Normal média do piso (palco, t0) | Âncora v359 (palco, t0) | Câmera sugerida (0,35 m) |
|---|---|---|---|
| cum | (0,701, −0,713, 0,003) | (0,2967, 0,2218, 0,0598) | (0,542, −0,028, 0,061) |
| ride | (0,398, −0,915, −0,065) | (0,0049, 0,3832, 0,0466) | (0,144, 0,063, 0,024) |

**Ressalva:** o raio a partir da âncora ao longo dessa normal acerta pele a
10,9 mm na `cum` (v359) — a direção pode estar parcialmente oclusa pela
parede oposta do vale; na `ride` a partir do v12309 a direção é limpa (sem
hit). **Antes de renderizar, verificar por ray-cast o segmento
câmera→âncora**; e o ideal é calcular a normal ao vivo por fase no GDScript
(skinar os 3 tris do v359 e tirar a normal), não fixar a direção do t0 — o
clímax gira a pelve.

## 7. V-VAL-24 confirmado independentemente no `f93589d`

`vval24_diag4.gd` (o mesmo `vval24_diag.gd` do agente do fix, sem alteração),
`ride`, 4 fases. Meshtip: vi=382, surf=1, `penis_001`, peso `DEF-Bone.001`
1,000 (o mesmo vértice do fix).

| Fase | dist. meshtip→pele | sinal | Fix agent (`29fe74f`) | Veredito |
|---|---|---|---|---|
| ph 0,00 | 17,5 mm | **+13,4 FORA** | 17,5 / +13,4 FORA | **idêntico** |
| ph 0,25 | 5,9 mm | **−3,3 DENTRO** | 5,9 / −3,3 DENTRO | **idêntico** |
| ph 0,50 | 23,9 mm | **+7,3 FORA** | 23,9 / +7,3 FORA | **idêntico** |
| ph 0,75 | 6,1 mm | **−1,5 DENTRO** | 6,1 / −1,5 DENTRO | **idêntico** |

Ângulos glande–canal: 3,2 / 3,8 / 10,6 / 3,8° — idênticos aos do fix. **O piso
não mudou nenhuma medida de contato da `ride`** (a nuvem de pele agora tem
53.769 verts com o piso; o vizinho mais próximo da ponta não muda). O resíduo
em ph 0,0/0,5 permanece exatamente como o fix o deixou (V-VAL-17, não V-VAL-24).

## 8. Verificação visual no HEAD novo — cobertura

Renders estáticos `render_measure4.gd` no `f93589d`: **26/36 frescos**
(base 8/8, ass 4/4, amazon 4/4, boner 4/4, ride 5/8, cum 1/4). **Faltam 10:**
ride 3 ON (`front_on`, `rearclose_on`, `side_on`), cum 3
(`front_on`, `rear_off`, `rear_on`), blow 4/4 — seguem com os arquivos do
`29fe74f` (preservados no commit `4a82bb9`). O corpo dela é bit-idêntico entre
os HEADs, então o conteúdo desses 10 não muda por ela; mas a pelve dele em
`boner`/`cum` mudou no `45a29b9` (V-VAL-11) — os renders velhos de `cum` não
mostram o levantamento. Motivo do corte: carga média 24–55 no VM (cerca de 20
agentes), ~2–6 min por render; o passe levou 33 min para 26 renders e eu o
interrompi para priorizar o diag V-VAL-24 e a âncora. **Um restart do serviço
matou o 1º passe do `f93589d` (0 renders) — refeito do zero e recuperado.**

O que vi nos 26 frescos (verdadeiro — todos diferem em md5 dos do `29fe74f`
onde comparável): `base_rear_off`/`rearclose_off` — §5 (fenda fechada, piso
visível com facetas no close). `ride_rear_off` — redonda, sem rasgo; peça rosa
abaixo dela entre as pernas dele. `ass_rear_off` — espelho da ride. `amazon`,
`boner` — redondas, sem rasgo. `boner_rear_off` — pelve dele visivelmente mais
alta (V-VAL-11) sem quebrar o enquadramento. Roupa ON/OFF funciona em todas.

Closes ancorados (`cum`, §6.2): 2 renders (`cum_v12309_f00_rear_off`,
`cum_v12309_f00_lowrear_off`) — ambos mostram a frente dela (direção errada);
guardados como registro da tentativa, não como prova do rasgo.

## 9. Alvos consolidados — conferência na v7 e no piso

| Item | v6 | v7 (29fe74f) | piso (f93589d) | Alvo | Delta |
|---|---|---|---|---|---|
| P-1 região (cada nádega / quadril) | 0,357 (170,4 mm) | 0,359 (172,9 mm) | 0,359 | 0,50 (239 mm) | **+66 mm (+38%)** |
| P-2 (centros / quadril) | 0,384 (183,3 mm) | 0,382 (183,9 mm) | 0,382 | 0,50 | +55 mm |
| Fenda Y | 40,8 mm | 40,8 mm | 40,8 mm | ~60–65 mm | +20–24 mm |
| Fenda Z | 36,8 mm | 36,8 mm | 36,8 mm | mais profunda | — |
| Plateau | 0,133 | 0,133 | 0,133 | ~0,07 | −0,06 |
| P-3 AABB / P-4 AABB | 1,077 / 1,152 | 1,077 / 1,152 | 1,077 / 1,152 | 1,00 / 1,24–1,54 | −12 mm borda externa de cada seio |
| Razão bochecha/coxa | 1,233 | **1,295** | 1,295 | 1,28 | **atingido ✓** |
| P-5/P-8/P-9 (jaqueta) | 0,474 / 0,682 / 0,381 | idênticos | idênticos | 0,48 / 0,65 / 0,32 | no alvo |
| P-6 cabelo | 0,853 | 0,853 | 0,853 | ~1,45 | +70% — confirmar com o dono se o alvo V5 se aplica à Hibana |
| Rasgo central (V-VAL-25) | aberto | aberto | **FECHADO (piso)** | fechado | **✓ headless** |

Nenhum alvo de proporção muda com a v7 nem com o piso — o piso fecha o rasgo
sem mover nenhum deles. O crescimento lateral da nádega continua sendo o
trabalho: +2,5 mm/bochecha na v7 com +3,8 mm de quadril = P-1 parado.

## 10. O que falta

1. **Renders frescos que faltam no `f93589d`:** blow 4/4, cum 3, ride 3 ON (§8) —
   re-rodar `render_measure4.gd` com os argumentos das poses quando a carga baixar.
2. **Rasgo — 5ª tentativa parcial (§6):** refazer o close ancorado com a direção
   mesh-normal (§6.5), com ray-cast do segmento câmera→âncora antes de renderizar;
   a `ride` ainda não foi tentada com âncora. (O defeito em si está fechado pelo
   piso — a tentativa restante é prova visual em movimento, não caça ao defeito.)
3. **Textura do piso em close extremo** (§5) — follow-up do loop (recolher os
   verts laterais intermediários +2 mm em z, ou suavizar as normais ao longo das
   estações; re-renderizar o close baixo).
4. **Validação no S25** — nada aqui é aprovação no aparelho (regra permanente).
   O Lucas avisou que não vai testar ainda (13:04) e que só para quando a
   diferença visível para o V30 for 0 (13:07), com continuidade após o zero
   (13:13) — o loop continua.
5. **P-4 visual** — segue o intervalo [0,78–1,23] (§8.5 do 4/7).
6. **V30 sem números** — P-6/P-7 e cintura seguem sem alvo no vídeo da Hibana.
7. **Espelho `.blend`** — o GLB acumula v5+v6+1,28+piso sem espelho (risco
   registrado pelo agente do piso, §7 item 3 dele).
8. **Métricas de região pós-piso:** excluir os verts do piso (índices ≥ 27161)
   das máscaras/alinhamentos (§4) — senão o baseline deriva sem o corpo mudar.
9. **V-VAL-11 visual** — o levantamento da pelve dele em `boner`/`cum` foi
   medido só nos números do commit dele; os renders frescos de `cum` faltam (§8).

## 11. O que aprendi

1. **Um GLB com geometria somada contamina métricas de máscara.** O piso não
   moveu um vértice antigo, e mesmo assim o quadril da `boner` "cresceu" 5,6 mm
   e a coxa 27 mm — os verts novos entraram no Kabsch e nos AABBs. O controle
   old-only (mesmos índices + repouso antigo) é o único número comparável entre
   GLBs com contagens de verts diferentes; sem ele, o baseline deriva.
2. **O P-1 tem dois nomes e um só alvo.** O 0,50 da tabela da v7 é o silhueta;
   o alvo §7 é o região (0,359). Herdar o número errado faz o trabalho parecer
   feito. Conferir sempre qual P-1 a tabela cita.
3. **Achar um vértice no Godot pela posição morpada pega o vizinho, não o alvo.**
   A busca por proximidade achou o v359 (0,00 mm após o morph) e não o v12309
   (9 mm). Verificar a identidade por pesos + posição morpada, não só por
   proximidade — e o morph move o vértice do fundo da fenda em 12 mm (o termo B
   não some na linha média).
4. **Na `cum`, o quadro da pelve não dá direção de vista — nem ancorando no
   vértice.** A posição da âncora estava certa; a direção é que estava errada.
   A direção tem que vir da malha (normal dos tris do piso, ao vivo por fase),
   e o segmento câmera→âncora precisa de ray-cast antes de renderizar.
5. **O remoto anda E se reescreve durante a sessão — de novo, 2×.** Preservar
   os outputs do HEAD medido (commit intermediário antes do rebase) e anotar o
   avanço; rebase por hash com identidade no env; `fetch` só atualiza
   FETCH_HEAD.
6. **Carga é um recurso mensurável.** Com load 24–55, cada render Godot custa
   2–6 min e cada diag ~22 min. Sob essa carga, priorizar os jobs numéricos
   (diag, dump) e cortar passes de render longos — e registrar o corte com
   honestidade em vez de fingir cobertura total.
7. **Um import que não escaneia não é um import.** Log de 33 linhas sem scan =
   nada importado, mesmo com exit 0. Conferir o `.scn`+`.md5` (e o `source_md5`)
   depois de cada import, sempre.

## Arquivos (nesta worktree, HEAD `f93589d`)

- `CORPO_REDONDO_MEASURE4_REPORT.md` (este relatório)
- `dump_pose_bones4.gd` — dump das globais dos ossos no palco real (Godot)
- `skin_from_godot_dump4.py` — LBS a partir do dump + medição por pose
- `render_measure4.gd` — renders no palco real (36 estáticos; 26 frescos no f93589d)
- `render_v12309_anchor4.gd` — closes em movimento ancorados no vértice do fundo da fenda
- `vval24_diag4.gd` — diag meshtip→pele por fase da `ride` (cópia do agente do fix)
- `measure_tear4.py` — arestas/triangulação v6→v7, com e sem morph + leque do v12309
- `measure_tear_floor.py` — arestas/leque com o piso, por pose
- `audit_floor4.py` — raio próprio + gates do piso (G1–G7)
- `check_pixel4.py` — pixel central da fenda antes/depois
- `import4.log` / `import4b.log` / `import4c.log` — imports (v7; piso falho; piso OK)
- `dump4.log` / `dump4b.log` — dumps (29fe74f / f93589d)
- `skin4.log` / `skin4b.log` — medições (29fe74f / f93589d)
- `tear4.log` / `tear_floor.log` / `audit_floor4.log` — análises numéricas
- `render4.log` / `render4b.log` — renders estáticos (29fe74f / f93589d, 26/36)
- `render_v12309_cum.log` — âncora (2 closes da `cum`)
- `vval24_diag4.log` — diag V-VAL-24 no `f93589d`
- `measure4-out/bones/*.json` (8) + `meshes_head_*.npz` (7) + `ride_current_measure.json` — HEAD `f93589d`
- `measure4-out/renders/*.png` (38) — 36 estáticos (26 frescos f93589d + 10 do 29fe74f) + 2 closes ancorados da `cum`
- `measure4-out-v7-29fe74f/` — npz + bones + `ride_current_measure.json` + `renders-before/` (6 renders) do `29fe74f`
- `measure4-out/glb_fd09626.bin` e `measure4-out/glb_29fe74f.bin` — GLBs de comparação extraídos do git (**não commitar**: já estão no histórico)
- GLB medido (f93589d): blob `08942eee…`, md5 `f8b6d53c63178579b8ee67650203c3f9`, 11.632.392 bytes; GLB v7 (29fe74f): blob `4cc050f2…`, md5 `df9ea748b2c349e232b5b69057dc9991`, 9.561.492 bytes; GLB v6 (fd09626): blob `cfbc7fc9…`, md5 `7e310157a167587ed4fed18085434f34`, 9.561.492 bytes

## Commits (branch `corpo-redondo-measure4-delivered`)

- `959145f` — cherry-pick do `0b305da` (medida 3) sobre o `f93589d`
- `4a82bb9` — "Measure Corpo Redondo on HEAD 29fe74f (GLB v7), verify in Godot"
- (este relatório + re-medição `f93589d` — commit final a fazer, §9)
