# Corpo Redondo — Re-medição no HEAD novo (agente medida 3)

**Frente:** "Corpo Redondo" (bunda quadrada / proporções / jiggle) — tema geral "Fidelidade V30".
**Data:** 2026-12-10. **Agente:** medida 3 (reposição imediata do medida 2, loop sem parar).
**Repo:** `greenspyder/Blender`, branch `rose/menu-v2`.
**HEAD medido:** `fd09626` (remoto no início da sessão). **O remoto avançou durante a sessão para `2f65863`** ("Deepen Hibana buttock crease to 1.28 ratio") — NÃO medido aqui; fica para o próximo agente do loop (§8 item 1).
**Nenhum arquivo do jogo foi alterado por este agente** — só medição, renders e relatório. Método idêntico ao do medida 2 (mesmos scripts, adaptados para `measure3-out/`; `measure_whole_mesh.py` do 4/7 reutilizado sem alteração).

## 0. Resumo executivo

1. **Correção do coordenador VERIFICADA por `ls-tree`:** o GLB no HEAD `fd09626` é o blob `cfbc7fc9…`, **9.561.492 bytes, md5 de arquivo `7e310157…`** — idêntico ao do `6ecaed0` (GLB v6). O `547fe40b…`/8.673.672 bytes do relatório do medida 2 era o GLB pré-`c1e5cd9` (cópia local desatualizada na worktree dele). Não houve reversão nem reescrita do remoto: `fd09626` é cherry-pick do commit de medição sobre o `6ecaed0` (fast-forward). `source_md5` confirmado após `--import --quit` forçado: `7e310157…`, `.scn` 4.481.738 bytes.
2. **Tabela por pose no HEAD novo (§3):** a v6 é um pequeno alargamento sobre o `2fd5d1d` — quadril 472,4 → **477,5 mm (+5,1)**, nádega 167,0 → **170,4 mm (+3,3)**, fenda Z base 35,6 → **36,8 (+1,2)**. **P-1 região parado: 0,354 → 0,357** (+0,003). Plateau **0,133 — NÃO melhora com a v6**. P-3/P-4, P-5–P-9, cabelo, cintura, ombros: idênticos a 4 casas decimais. A mudança v6 é só pelve/coxa (754 verts >1 mm, máx. 8,4 mm — e o máximo está na **frente-baixa da coxa**, não na nádega; ver §2).
3. **Alvos consolidados (§7 do medida 2) NÃO mudam com a v6:** P-1 segue **+68 mm por nádega** (170 → 239 mm, +40%); plateau segue 0,133 (alvo ~0,07); P-3/P-4 juntos seguem pedindo −12 mm na borda externa de cada seio.
4. **Rasgo central — NÃO REPRODUZIDO pela 4ª vez (§6):** 36 renders estáticos + 59 closes em movimento apertados (0,5 m + superclose 0,32 m, FOV 30–35, 8 fases, ride/amazon/cum, roupa OFF e ON — um render, `cum_motion3_f06_close_on`, foi perdido por um SIGSEGV do Godot no fim da passada) + 16 closes corrigidos da `cum` + 4 diagnósticos de direção da `cum` + arestas/triangulação **com o morph aplicado** (novidade desta rodada — o medida 2 não incluía o morph na análise numérica). Nenhum render mostra o rasgo. O morph **não** empurra vértices através da linha média (0 cruzamentos) e **não** é a causa do que o Lucas viu no `2fd5d1d` (o morph `ae412ab` é posterior ao `2fd5d1d`). O que o morph faz: estica as arestas que cruzam a linha média no fundo da fenda — na `cum` (peso 1,0), de 39,2 → **53,1 mm** (§6.4). O vértice **v12309** (dominante `DEF-spine`, na linha média, fundo da fenda) com leque para a bochecha esquerda é o suspeito numérico mais preciso que existe — e é **pré-existente** (os mesmos 53,1 mm no `2fd5d1d`, 45,9 mm já no `12a75ce`).
5. **Correção ao relatório do medida 2 (§6.5):** as normais do GLB **não** concordam com as geométricas a 0,01° pelo meu método (média ponderada por área, espaço local): mediana **0,33°**, p90 1,76°, máx. 167,6° — **idêntico nos dois GLBs** (115 verts >30°, 28 >90°, mesmos IDs). Os 28 >90° são todos no **peito** (frente), nenhum na banda da nádega (máx. 56,8°, 10 verts na dobra nádega/coxa, simétricos). A v6 não mudou nenhuma normal; normais seguem descartadas como causa do rasgo. O número 0,01° do medida 2 não se reproduz — deixo registrado o método e os números para o próximo agente não herdar o valor errado.
6. **Vestido e patches da pelve (§6.6):** vestido tem arestas longas por construção (máx. 47,4 mm em repouso, 61 triângulos cruzando x=0 com z<−20) — malha grossa, pré-existente, sem novidade na v6; o morph do vestido chega a 37,0 mm (maior que o da pele, 31,4 mm). Patches da pelve (`hibana_pelvis_*.glb`, sem skinning): aresta máx. 9–17 mm — descartados.

## 1. Método — o mesmo do medida 2, com o morph incluído

Scripts (nesta worktree, sufixo `3`): `dump_pose_bones3.gd`, `skin_from_godot_dump3.py`, `render_measure3.gd`, `render_motion_check3.gd` (novo: closes apertados), `measure_tear3.py` (novo: morph + vestido + patches). `measure_whole_mesh.py` do 4/7 reutilizado sem alteração.

1. **Import forçado antes de tudo:** `godot --headless --import --quit` no `DynamicInteraction/game`; `source_md5="7e310157…"`, `.scn` 4.481.738 bytes, GLB em disco md5 `7e310157…`, 9.561.492 bytes. (A primeira importação da sessão foi interrompida por um restart do serviço; refeita e confirmada.)
2. **Dump no Godot** (`dump_pose_bones3.gd`, `--headless`): mesmas 8 saídas (`rest` + 7 poses). Saída: `measure3-out/bones/*.json`.
3. **LBS em Python** (`skin_from_godot_dump3.py`): mesma cadeia do medida 2. **V1 passa de novo: mediana 0,0001 mm** (p90 0,0002, máx. 0,0003). Quadro Godot = GLB, número por número (resíduo de translação mediano 0,0001 mm).
4. **Medição** com `analyze_pose`/`analyze_rest` do 4/7 sobre `measure3-out/meshes_head_*.npz` (chave `V_cn`).
5. **Renders** sob Xvfb (sem `--headless`, que trava render em SubViewport): `render_measure3.gd` (36 estáticos, câmeras no quadro da pelve, roupa ON/OFF) + `render_motion_check3.gd` (59 closes em movimento: 0,5 m/FOV 35 + superclose 0,32 m/FOV 30, 8 fases do ciclo 0,6 Hz, ride/amazon/cum, OFF e ON — 1 perdido por SIGSEGV do Godot) + `render_motion_cum_fix.gd` (16 closes da `cum` com direção fixa — framing falhou, §6.2.1) + `render_cum_diag.gd` (4 diagnósticos motion-OFF da `cum`).
6. **Rasgo** (`measure_tear3.py`): GLB `2fd5d1d` extraído do git (`git show 2fd5d1d:…hibana.glb` → `measure3-out/glb_2fd5d1d.bin`, md5 `e5073300…`, **não commitado**); topologia comparada diretamente; arestas por pose com e sem morph (port fiel de `buttock_roundness.gd`, pesos por pose: base 0,5; amazon 0,5; boner 0,25; cum 1,0; blow 0,5; ride/ass 0); normais; vestido; patches.

**Validações (todas passam):**
- **V1** — LBS com as globais de repouso do Godot reproduz o `skinned_rest` Python: mediana **0,0001 mm**.
- **V2** — landmarks da ride no palco: pelve **0,4277 m** (revert `2288025`: 0,428 m ✓); mãos **0,5247 / 0,4650 m** (revert: +0,53/+0,47 m ✓). Idênticos aos do medida 2 — a ride não mudou.
- **V3** — a base no HEAD reproduz o repouso do GLB v6 (P-1 0,357; fenda Z 36,8; P-3r 0,951; P-4r 1,132).
- **Topologia:** os dois GLBs têm **os mesmos 51.956 triângulos da pele, índices idênticos** — a v6 só moveu vértices.

## 2. O que mudou do `2fd5d1d` para o GLB v6 (repouso)

A cadeia de commits entre os dois GLBs é `2fd5d1d` → `4a489f0` ("Deepen Hibana buttock crease in GLB") → … → `6ecaed0` (= GLB v6). A v6 é o `2fd5d1d` + o aprofundamento da fenda do `4a489f0`.

| Medida (repouso) | 2fd5d1d | fd09626 (v6) | Δ |
|---|---|---|---|
| Quadril (banda da pelve) | 472,4 | **477,5** | **+5,1 (+1,1%)** |
| Nádega traseira L / R | 167,0 / 167,0 | **170,4 / 170,4** | **+3,3 (+2,0%)** |
| **P-1 região** | **0,354** | **0,357** | **+0,003 (≈0)** |
| P-2 (centros 181,9 → 183,3 mm) | 0,385 | 0,384 | −0,001 |
| Fenda Y / Z | 40,8 / 35,6 | 40,8 / **36,8** | 0,0 / +1,2 |
| Plateau | 0,133 | **0,133** | 0,000 |
| Redondeza XY | 0,762 | 0,756 | −0,006 |
| Traseiro máximo | −66,8 | −68,0 | −1,2 (mais protrusão) |
| Coxa L / R (largura) | 242,7 / 242,7 | 245,3 / 245,3 | +2,6 |
| Cintura / ombros / P-3 / P-4 / P-5–P-9 / cabelo | 156,0 / 383,6 / 1,077 / 1,152 / … | idênticos | 0,000 |
| Cintura/quadril | 0,330 | 0,327 | −0,003 |
| Quadril/ombros | 1,231 | 1,245 | +0,014 |

Mapa do deslocamento v6 vs `2fd5d1d` (malha de repouso): **754 verts >1 mm, 86 >5 mm, 0 >10 mm, máx. 8,4 mm, mediana 0,000**. Os 8 maiores deslocamentos estão todos em **(x≈±110–132, y≈−273…−294, z≈+11…+27) mm** — frente-baixa da coxa, simétricos. Ou seja: o `4a489f0` mexeu sobretudo na coxa frontal-baixa e um pouco na nádega (+3,3 mm/bochecha); a fenda aprofundou 1,2 mm em Z e 0 em Y. O ganho de P-1 continua não acontecendo: o quadril cresceu junto (+5,1 mm). A lição do medida 2 se repete — alargar a banda não move o P-1.

## 3. Por pose no HEAD `fd09626` (tabela nova, mesmo método)

`P1L/P1R` por pose seguem contaminados pelo espalhamento das pernas (§1 do medida 2) — os sinais firmes por pose são **fenda Z** e **P-3 robusto**. `ass` = `ride` espelhada de novo (métricas idênticas; ver §4).

| Pose | Quadril pose | P1L / P1R* | P-2* | Fenda Z | Fenda Y | Red. XY | Plateau | **P-3 rob** | P-4 rob | Pelve y |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 477,5 | 0,357 / 0,357 | 0,384 | **36,8** | 40,8 | 0,756 | 0,133 | **0,951** | 1,132 | 1,014 |
| **ride** | 675,0 | 0,650 / 0,566 | 0,758 | **16,2** | 26,3 | 0,559 | 0,034 | **0,932** | 1,151 | 0,428 |
| ass | 675,0 | 0,650 / 0,566 | 0,758 | **16,2** | 26,3 | 0,559 | 0,034 | **0,932** | 1,151 | 0,428 |
| amazon | 807,7 | 0,705 / 0,528 | 0,688 | **22,5** | 8,4 | 0,597 | 0,077 | **0,898** | 1,245 | 0,480 |
| boner | 761,8 | 0,663 / 0,599 | 0,757 | **10,9** | −1,9 | 0,496 | 0,034 | **0,922** | 1,223 | 0,469 |
| cum | 851,9 | 0,709 / 0,435 | 0,621 | **60,3** | 43,2 | 0,616 | 0,042 | **0,838** | 0,950 | 0,228 |
| blow | 785,3 | 0,719 / 0,546 | 0,664 | **43,5** | 7,3 | 0,640 | 0,077 | **0,877** | 1,185 | 0,370 |

\* contaminado pelo espalhamento das pernas — não é P-1/P-2 intrínseco.

Δ vs `2fd5d1d` (mesma tabela do medida 2 §3/§5): quadril pose +2,2…+7,4 mm em todas as poses (o quadril de repouso cresceu 5,1 mm); fenda Z: base +1,2; ride/ass 0,0; amazon +0,7; boner 0,0; cum +1,4; blow +1,3. Fenda Y: ride/ass +2,6; as demais 0,0 — **exceto a `boner`, 6,9 → −1,9 mm**: o dip do topo no centro some (o perfil do topo passa a ter uma leve protuberância central em vez de vale — a fenda lê como preenchida no topo na `boner` sob esta métrica; variação de 8,8 mm num perfil sensível ao vértice de topo, registrar sem sobre-interpretar). Plateau e redondeza XY por pose: idênticos ao `2fd5d1d` a ±0,01 (amazon 0,077; cum 0,042; blow 0,077 — os 0,125/0,043/0,080 do §3 do medida 2 eram os valores do `12a75ce`, não do `2fd5d1d`). P-3r/P-4r **idênticos** em todas as poses; pelve_y idêntica em todas as poses. A v6 não muda nenhuma pose além do alargamento de quadril/coxa.

## 4. A `ass` segue sendo a `ride` espelhada

Ride e ass têm as mesmas métricas em todos os campos (quadril 675,0; fenda Z 16,2; P-3r 0,932; pelve 0,428 m; mãos +0,52/+0,47 m). Validar uma valida a outra — nada novo aqui.

## 5. Alvos consolidados (§7 do medida 2) — conferência na v6

| Item | Atual (v6) | Alvo | Delta | Veredito |
|---|---|---|---|---|
| P-1 região (cada nádega / quadril) | 0,357 (170,4 mm) | 0,50 (238,7 mm) | **+68 mm (+40%)** | **Inalterado** (era +69 mm no `2fd5d1d`) |
| P-2 (centros / quadril) | 0,384 (183,3 mm) | 0,50 | +55 mm | Inalterado |
| Fenda Y | 40,8 mm | ~60–65 mm | +20–24 mm | Inalterado |
| Fenda Z | 36,8 mm | mais profunda | — | +1,2 mm na direção certa, insuficiente |
| Plateau | 0,133 | ~0,07 | −0,06 | **Não melhora com a v6** |
| P-3 AABB / P-4 AABB | 1,077 / 1,152 | 1,00 / 1,24–1,54 | −12 mm borda externa de cada seio | Inalterado |
| P-5/P-8/P-9 (jaqueta) | 0,474 / 0,682 / 0,381 | 0,48 / 0,65 / 0,32 | no alvo | Não mexer |
| P-6 cabelo | 0,853 | ~1,45 | +70% | Confirmar com o dono se o alvo V5 se aplica à Hibana |

Nenhum alvo muda. O crescimento continua tendo que ser **todo lateral na pele traseira** (a v6 prova de novo: +3,3 mm de bochecha com +5,1 mm de quadril = P-1 parado).

## 6. Verificação visual + rasgo central no HEAD novo

### 6.1 O que vi (36 estáticos, HEAD `fd09626`, verdadeiro — todos os md5 diferem dos do `2fd5d1d`)

- `base_rear_off` / `base_rearclose_off`: nádegas mais largas/redondas que no `12a75ce`, topo ainda razoavelmente reto (plateau 0,133), fenda contínua, **sem rasgo**. O defeito V-VAL-21 segue confirmado no repouso (forma), o rasgo não aparece.
- `ride_rear_off` / `ride_rearclose_off`: redondas e cheias; peça rosa abaixo dela entre as pernas dele (engajamento não julgado aqui — agente da ride/clipping).
- `ass_rear_off`: espelho da ride, sem rasgo. `amazon_rear_off`: redonda, enquadramento oblíquo (quadro da pelve). `boner_rear_off` / `cum_rear_off` / `blow_rear_off`: redondas, sem rasgo. Roupa ON/OFF funciona em todas as poses.
- `base_front_off`: vão dos seios fechado (Fase B), seios largos de topo algo plano (P-4 1,15).

### 6.2 Closes em movimento apertados (59 + 16 + 4 renders, ride/amazon/cum)

`render_motion_check3.gd`: 0,5 m/FOV 35 + superclose 0,32 m/FOV 30, 8 fases do ciclo 0,6 Hz, roupa OFF (16 por pose) + ON (4 por pose). **Nenhum render mostra o rasgo.** Ressalvas de enquadramento, registradas com honestidade:

- Na `ride` a fenda fica pequena no quadro (ela debruçada para a frente; a fenda aponta para baixo-trás e fica parcialmente oclusa pelo tronco/cabelo e pelas pernas dele) — o close é mais apertado que o do medida 2 (0,5 m vs 0,9 m), mas a fenda em si ocupa ~5% do quadro na ride. Em nenhuma fase (f00–f07) aparece triângulo esticado atravessando a fenda.
- Na `amazon` os closes enquadram a fenda de verdade (nádegas preenchem o quadro, fenda contínua no centro, f00–f07) — **sem rasgo**; com roupa ON o vestido cobre as nádegas inteiras, contínuo.
- Na `cum` as duas tentativas de close em movimento **não enquadram a fenda** (ver §6.2.1). A cobertura visual da `cum` é o estático 2,4 m (`cum_rear_off`: redonda, sem rasgo) + o diagnóstico motion-OFF (§6.2.1).
- A última passada perdeu 1 render (`cum_motion3_f06_close_on`): o Godot abortou com SIGSEGV (signal 11) no fim da sessão, após 59 renders válidos (err=0). Não é falha do script — é crash do engine; o render faltante é 1 de 4 fases ON da `cum` e não muda o veredito.

#### 6.2.1 A `cum` em movimento não se deixa enquadrar por câmera ancorada na pelve

Primeira tentativa (`render_motion_check3.gd`, quadro recalculado por fase): as 16 closes mostram a **frente** dela (rosto, seios, peça) — o quadro gira com o movimento. Segunda tentativa (`render_motion_cum_fix.gd`, direção traseira fixada no quadro com motion OFF, seguindo só a posição da pelve): as 16 closes mostram a frente de novo, já na fase f00 (12 frames de movimento). Diagnóstico (`render_cum_diag.gd`, motion OFF, 4 direções): o quadro motion-OFF **está** certo — `cum_diag_minusfwd_close` (0,5 m) é uma parede de pele da nádega/coxa com a linha da fenda visível na diagonal, sem rasgo; `cum_diag_lowrear_close` (câmera por baixo-trás) mostra as nádegas por baixo com a fenda contínua no centro, sem rasgo; `cum_diag_plusfwd_close` mostra a frente + o corpo dele; `cum_diag_top_close` é inútil (câmera dentro do tronco/cabelo). Conclusão: **o movimento de clímax gira a pelve o bastante para que nenhuma direção fixa ancorada nela permaneça traseira** — a câmera de close em movimento na `cum` precisaria seguir a fenda por outro ancoramento (p. ex. a posição do vértice v12309 na malha), não pelo quadro da pelve. A cobertura da `cum` em movimento é, portanto, **numérica** (§6.3/§6.4, quadro por Kabsch, invariante a rotação) + estático + diagnóstico motion-OFF — e nenhuma delas mostra rasgo.

### 6.3 Arestas/triangulação com e sem morph (pele `Plane.017`, 51.956 tris)

Topologia idêntica entre os GLBs. Resumo por pose (banda da nádega, y ±120 mm, z<−20 mm; "cruz." = arestas cruzando a linha média na banda):

| Pose | HEAD | LBS máx. | LBS >30 mm | MORPH (peso) máx. | MORPH cruz. máx. |
|---|---|---|---|---|---|
| base | 2fd5d1d / v6 | 29,8 / 30,4 | 0 / 4 | 29,5 / 30,1 (0,5) | 0 / 0 |
| ride | 2fd5d1d / v6 | 41,2 / 41,8 | 13 / 15 | — (peso 0) | — |
| amazon | 2fd5d1d / v6 | 48,0 / 51,0 | 138 / 145 | 51,7 / 52,4 (0,5) | 50,5 / 50,5 |
| boner | 2fd5d1d / v6 | 34,0 / 36,0 | 9 / 13 | 35,9 / 36,3 (0,25) | 26,1 / 26,1 |
| cum | 2fd5d1d / v6 | 52,1 / 52,3 | 416 / 454 | 53,1 / 53,1 (1,0) | **53,1 / 53,1** |
| blow | 2fd5d1d / v6 | 49,5 / 50,3 | 149 / 153 | 49,7 / 50,5 (0,5) | 42,8 / 42,8 |

- **Repouso:** 0 arestas >30 mm no `2fd5d1d`; 4 na v6 (máx. 30,4 mm, ponto médio x≈±91, y≈−76, z≈−60 — borda externa da bochecha, não central).
- **As arestas longas pré-existem:** ride 41,2 mm (borda externa da coxa, x≈−223) já no `12a75ce`; amazon 45,9 mm no alto da fenda (x≈+15, y≈−13, z≈−29) já no `12a75ce`; cum 52,1 mm já no `2fd5d1d`. A v6 acrescenta no máximo +0,6–3,0 mm sobre arestas que já existiam — **nenhuma aresta longa nova**.
- **Triângulos atravessando x=0 com z<−20 mm:** base 46, ride 71, amazon 51, boner 72, cum 51, blow 93 — **os mesmos números nos dois HEADs** (a topologia é idêntica e as posições mudaram <8 mm). Não há rasgo de triangulação novo.

### 6.4 O morph (novidade desta rodada) — o que ele faz e o que ele não faz

Repliquei o `ButtockRoundness._morph_mesh` em Python (port fiel; offsets velho-vs-novo diferem no máx. 0,53 mm). Peso 1,0: |off| máx. **31,4 mm**, 2.490 verts movidos.

- **O morph NÃO empurra nenhum vértice através da linha média** (0 cruzamentos de x=0 nos pesos 0,5 e 1,0). O flip de sinal em x=0 não cria rasgo — o termo em X some perto do centro (`outer` ≈ 0).
- **O morph NÃO pode ser a causa do que o Lucas viu no `2fd5d1d`:** o `ae412ab` é posterior ao `2fd5d1d` na cadeia (`2fd5d1d` → `4a489f0` → `c03fbb8` → `4af074f` → `ae412ab` → `6ecaed0` → `fd09626`). Quando ele testou o `2fd5d1d` (10:41), o morph não existia.
- **O que o morph faz:** estica as arestas que cruzam a linha média no fundo da fenda. Na `cum` (peso 1,0): 39,2 → **53,1 mm (+14,0)**; na `amazon` (peso 0,5): 45,9 → 50,5 mm (+4,6). O mecanismo: o vértice **v12309** (dominante `DEF-spine`, na linha média, fundo da fenda, ≈(−4, −48, −22) mm no quadro da pelve) tem influência de morph ≈0 (não é pelve/coxa), enquanto os vizinhos da bochecha (`DEF-pelvis.L`) recebem até +30 mm laterais — os triângulos compartilhados esticam. O leque do v12309 (v12292, v20792, v19076, v19055) é o mesmo nos dois HEADs e já existia no `12a75ce` (45,9 mm). As arestas vão para o lado **e** para baixo (z −22 → −31/−37): seguem a parede do vale, não fazem ponte por cima da fenda — por isso não leem como rasgo nos renders.
- **Conclusão do §6.4:** o morph amplifica uma triangulação grossa pré-existente no fundo da fenda, mas não cria o rasgo. Se um dia o rasgo aparecer, o primeiro lugar a olhar é o leque do v12309 na `cum` com peso 1,0 — e a correção é refinar a triangulação do fundo da fenda (ou limitar o morph ali), não alargar a bochecha.

### 6.5 Normais — correção ao relatório do medida 2

Método: normais armazenadas do GLB vs normais geométricas suaves recalculadas (média dos triângulos ponderada por área), **espaço local da malha** (o mesmo das normais armazenadas).

| | medida 2 (2fd5d1d) | medida 3 (v6) | medida 3 (2fd5d1d) |
|---|---|---|---|
| mediana | 0,00° | **0,33°** | **0,33°** |
| p90 | 0,01° | 1,76° | 1,76° |
| máx. | 5,1° | 167,6° | 167,6° |
| verts >30° / >90° | — | 115 / 28 | 115 / 28 (mesmos IDs) |

Os números 0,00°/0,01°/5,1° do medida 2 **não se reproduzem** com este método — deixo o registro para não herdar o valor. O que importa para o rasgo: **v6 e `2fd5d1d` são idênticos, vértice por vértice**. Os 28 verts >90° são todos no **peito** (y≈256–396, z≈+165–178, frente — `DEF-breast`/`.004`/spine.002); na banda da nádega (z<−20, |y|<120): 10 verts >30°, máx. **56,8°**, todos na dobra nádega/coxa (y≈−101…−107, z≈−22…−36), simétricos L/R. Normais seguem descartadas como causa do rasgo.

### 6.6 Vestido e patches da pelve

- **Vestido** (`Plane.010` prim0, `clothes.033`, 3.839 verts): repouso LBS — aresta máx. **47,4 mm**, 184 arestas >30 mm, 44 cruzando a linha média, 61 triângulos cruzando x=0 com z<−20. É malha grossa por construção (mediana 20,9 mm vs 15,3 mm da pele); com morph (peso 0,5): máx. 47,6 mm. O morph do vestido chega a **37,0 mm** (maior que o da pele, 31,4 mm — a fórmula usa o espaço local do `dress.001`). Nada disso é novo na v6 (o vestido não mudou entre os GLBs — o deslocamento de repouso v6 é só pele/coxa). Nenhum render com roupa ON mostra rasgo no vestido.
- **Patches da pelve** (`hibana_pelvis_amazon/cum/plane.glb`, sem skinning, 1.072–1.472 verts): aresta máx. **9,2–17,0 mm**, 0 arestas >30 mm — descartados como fonte do rasgo (a geometria deles é fina; são posicionados rigidamente pelo loader).

### 6.7 Veredito do rasgo — 4ª verificação independente sem reprodução

Somando: medida 2 estático + medida 2 movimento frouxo + medida 3 estático + medida 3 movimento apertado (ride/amazon no ângulo certo; `cum` em movimento inconclusiva por enquadramento, §6.2.1) + arestas com morph + normais + vestido + patches. **O rasgo não reproduz headless em nenhuma delas.** O que foi descartado: triangulação da pele (repouso e poses, com e sem morph), normais desatualizadas (v6 == `2fd5d1d`), vestido, patches da pelve, morph como causa originária. O que fica em aberto: (a) fase/ângulo/zoom específico do ciclo que os closes não acertaram — na `ride` a fenda fica pequena no quadro; um close por baixo-trás (a fenda aponta para baixo na ride) ainda não foi tentado; na `cum` em movimento, um close ancorado no vértice v12309 (não no quadro da pelve) ainda não foi tentado; (b) diferença só do build do PC (o Lucas viu no PC; o headless usa outro caminho de render — o `RealtimeLineart` com outline por profundidade pode marcar a aresta longa do fundo da fenda de um jeito que o headless não marca); (c) o leque do v12309 na `cum` com peso 1,0 como assinatura numérica (53,1 mm) — segue como o alvo de refinamento da triangulação do fundo da fenda. **O ganho de redondeza da v6 continua em suspenso até o rasgo ser visto e corrigido** — mesma conclusão do medida 2, agora com o morph e o vestido checados.

## 7. O que eu medi que o medida 2 não tinha

- GLB v6 verificado por `ls-tree` + md5 + `source_md5` (corrige o erro do relatório anterior).
- Tabela por pose no `fd09626` (§3) e repouso v6 vs `2fd5d1d` (§2), com o mapa de deslocamento (máx. 8,4 mm na coxa frontal-baixa).
- Morph replicado em Python e incluído na análise de arestas (§6.4) — o medida 2 media só LBS.
- Normais re-medidas com método declarado; correção do 0,01° (§6.5).
- Vestido e patches da pelve medidos (§6.6).
- Vértices exatos do leque do fundo da fenda (v12309 e vizinhos) com dominantes de osso (§6.4).

## 8. O que falta

1. **Re-medir no `2f65863`** ("Deepen Hibana buttock crease to 1.28 ratio") — o remoto avançou durante esta sessão; este relatório cobre o `fd09626`. O próximo agente do loop usa o mesmo método (scripts `*3` aqui) e compara contra esta tabela.
2. **Rasgo central — NÃO REPRODUZIDO headless (§6.7).** Falta: close da `cum` em movimento ancorado no vértice v12309 (a câmera ancorada na pelve não funciona lá — o clímax gira a pelve; §6.2.1); close por baixo-trás na `ride`; e, se nada disso reproduzir, pedir ao Lucas o ângulo/fase exatos no PC — ou aceitar que é diferença de build.
3. **Validação no S25** — nada aqui é aprovação no aparelho (regra permanente).
4. **P-4 visual** — segue o intervalo [0,78–1,23] (§8.5 do 4/7).
5. **BUBUROSTO rosto/cabelo (P-5–P-7)** — fora do escopo.
6. **V30 sem números** — P-6/P-7 e cintura seguem sem alvo no vídeo da Hibana.
7. **Os 5 arquivos do 4/7** seguem aguardando commit na worktree dele (outro repo — não tocados aqui).
8. **`.blend` espelho do reshape `2fd5d1d`** — follow-up declarado no commit dele; o GLB v6 está no remoto, o espelho `.blend` (LFS) não.
9. **Engajamento da peça na ride no HEAD novo** — escopo do agente da ride/clipping, não deste; pelve 0,428 m, mãos +0,52/+0,47 m (§1, V2).

## 9. O que aprendi

1. **O GLB que se mede é o que o `ls-tree` diz, não o que a worktree diz.** O erro do medida 2 (GLB pré-`c1e5cd9` na worktree dele, tomado pelo do HEAD) se pega em 10 segundos com `ls-tree` + md5 + `source_md5`. Verificar o blob antes de medir, sempre.
2. **O morph vive fora da malha medida.** LBS a partir do dump dos ossos não inclui o `ButtockRoundness` — e ele é justamente o sistema que mais mexe na fenda (até 31 mm, peso 1,0 na `cum`). Medir sem o morph é medir metade do palco. O port em Python é fiel (off velho-vs-novo difere 0,53 mm no máx.) e barato de manter.
3. **O morph não pode ser a causa de um defeito anterior a ele.** Ordem dos commits decide causalidade: `ae412ab` é posterior ao `2fd5d1d`; o rasgo visto no `2fd5d1d` não veio do morph. Checar a ordem antes de culpar um sistema.
4. **Uma aresta longa não é um rasgo; uma aresta longa no lugar certo, sim.** As arestas de 41–53 mm existem desde o `12a75ce` e seguem a parede do vale (vão para o lado e para baixo) — por isso não aparecem nos renders. O que faria um rasgo é uma aresta fazendo ponte por cima da fenda; nenhuma foi encontrada. O leque do v12309 é o único lugar onde a geometria tem a forma certa para virar rasgo — e é onde o próximo close deve mirar.
5. **Um número herdado sem método não vale nada.** O 0,01° de normais do medida 2 não se reproduz; o meu método dá 0,33° nos dois GLBs. O que vale é a comparação entre HEADs com o mesmo método (idêntica), não o valor absoluto.
6. **O remoto anda durante a sessão — de novo.** `fd09626` → `2f65863` no meio do trabalho. Preservar os outputs do HEAD medido e anotar o avanço; o loop continua no próximo HEAD.
7. **Na `ride`, "traseira" não basta — precisa "por baixo".** A fenda aponta para baixo quando ela está sentada debruçada; um close traseiro horizontal vê costas e coxas, não a fenda. O próximo close de movimento na ride tem que vir por baixo-trás.
8. **Na `cum` em movimento, câmera ancorada na pelve não funciona.** O clímax gira a pelve o bastante para que a "traseira" fixada no quadro motion-OFF vire frente em 12 frames — duas tentativas falharam do mesmo jeito. O diagnóstico motion-OFF prova que o quadro está certo parado; o problema é o movimento. Próxima tentativa: ancorar a câmera num vértice da malha (v12309, fundo da fenda), não no quadro da pelve.

## Arquivos (nesta worktree, HEAD `fd09626`)

- `CORPO_REDONDO_MEASURE3_REPORT.md` (este relatório)
- `dump_pose_bones3.gd` — dump das globais dos ossos no palco real (Godot)
- `skin_from_godot_dump3.py` — LBS a partir do dump + medição por pose
- `render_measure3.gd` — renders no palco real, câmeras no quadro da pelve, roupa ON/OFF
- `render_motion_check3.gd` — closes apertados em movimento (0,5 m + superclose 0,32 m, 8 fases, ride/amazon/cum, OFF/ON)
- `render_motion_cum_fix.gd` — closes da `cum` em movimento com direção traseira fixa (framing falhou: §6.2.1 — mantido como registro da tentativa)
- `render_cum_diag.gd` — diagnóstico motion-OFF das 4 direções da `cum`
- `measure_tear3.py` — arestas/triangulação com e sem morph, normais, vestido, patches
- `tear3.log` — saída completa do `measure_tear3.py`
- `measure3-out/ride_current_measure.json` — repouso v6 + tabela por pose no HEAD `fd09626`
- `measure3-out/meshes_head_{base,ride,ass,amazon,boner,cum,blow}.npz` — malhas absolutas no HEAD `fd09626` (chave `V_cn`)
- `measure3-out/bones/{rest,base,ride,ass,amazon,boner,cum,blow}.json` — globais dos ossos no palco (HEAD `fd09626`)
- `measure3-out/renders/*.png` (115) — 36 estáticos + 59 closes em movimento + 16 closes da `cum` (framing falhou, §6.2.1) + 4 diagnósticos da `cum`, HEAD `fd09626` (1 render perdido por SIGSEGV do Godot: `cum_motion3_f06_close_on`)
- `measure3-out/glb_2fd5d1d.bin` — GLB do `2fd5d1d` extraído do git para comparação (**não commitar**: 9,5 MB, já está no histórico)
- GLB medido (fd09626): blob `cfbc7fc9…`, md5 `7e310157a167587ed4fed18085434f34`, 9.561.492 bytes; GLB comparado (2fd5d1d): blob `1ddf3aac…`, md5 `e50733003ff17caf8dce6809c6737a44`, 9.561.492 bytes
