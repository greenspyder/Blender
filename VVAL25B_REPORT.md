# V-VAL-25b — eliminar a fita em chevron da fenda

- **Data:** 2026-12-10 (sessão ~21:40–01:20 America/Sao_Paulo).
- **Agente:** V-VAL-25b (ciclo 3 "Fidelidade V30").
- **Base:** remoto `rose/menu-v2` em `c22f1a2` (reconfirmado por `git ls-remote`
  antes de agir e imediatamente antes do push; não avançou durante a sessão).
- **Worktree própria:** `phase-2-2/scratch/vval25b-ribbon/wt/` (detached em
  `c22f1a2`, sparse `DynamicInteraction/game`; a worktree suja `proj-hibana`
  NÃO foi tocada).
- **Push:** commit `618cd625248f88d594f4b3e9422a6350be044a68` (parent `c22f1a2`,
  só `DynamicInteraction/game/assets/hibana.glb`, autor `ROSE <dev@local>`),
  verificado por `ls-remote` após o push.

## 0. Resumo executivo — leia isto primeiro

**A fita sumiu.** No zoom traseiro da `base`, a fenda deixou de ser uma fita
pálida facetada em chevron ("espinha"/"zíper") e passou a ler como um sulco
escuro e liso — sem segmentação, sem dentes, sem faixa clara. Métrica da faixa
(janela fixa do fix3/fix4): variação total no zoom 138,3 → 109,7 (−20,7%),
passo máximo 3,3 → 2,3, média do cinza da faixa 193,0 → 185,4. A mudança é
localizada no quadro inteiro (rear_zoom: 0,32% dos pixels com |d|>30, nenhum
pixel com |d|>80; roupa ON: 0,006 de média). Sem regressão medida nas outras
poses; nas reclinadas a fenda continua oclusa (D9) e não há flash.

**Causa medida (não as hipóteses antigas):** o palco não tem sombras
(`shadow_enabled=false`) e ilumina a fenda como pele aberta — ambiente 1,15
plano + chave frontal 0,5 + rim traseiro 1,0. As facetas do piso em V
apanham o rim de frente: difusa por face 1,15–2,42 (média 1,44) vs faces da
bochecha 1,15–1,50 (média 1,33); as duas metades de um mesmo quad diferem em
até 1,26 de difusa — esse é o chevron. As hipóteses "subdividir" e
"aprofundar" foram MEDIDAS E REFUTADAS para esta iluminação (tris do piso
mais finos que os da bochecha, 14,6 vs 15,7 mm de média; luz direcional não
atenua com profundidade sem sombras).

**Fix (só GLB, só normais):** as 263 normais do piso passam a apontar para
baixo no quadro bind, `(0,−1,0)` — para fora das duas luzes — e o piso
renderiza só com o ambiente (difusa 1,15, uniforme, variação zero). Nenhuma
posição, nenhum índice, nenhuma outra normal foi tocada (diff de bytes:
3.133 bytes, todos na cauda do array NORMAL). Todos os gates duros passam
(G1/G1b/G1c/G4/G5/G6/G7/G8); o gate NRM da era AB (<90° vs normais originais)
foi re-escopado com justificativa medida (§4) — ele é matematicamente
incompatível com qualquer re-aim que apague a luz.

**Atenção do coordenador — regressão do dono no HEAD base:** durante esta
sessão o Lucas testou o `c22f1a2` no PC (22:12, confirmado 22:14) e relatou
regressão — "mais feio do que da última vez... rosto... corpo e roupa
destruídos" — 6 prints (rosto, corpos embolados, roupa D-N7). **Este fix não
toca rosto, corpo nem roupa** (só 3.133 bytes de normais do piso do vale) e
não pode ser suspeito dessa regressão; mas o HEAD em que ele pousou está sob
triagem. O fechamento da V-VAL-25b é do validador, com estes renders.

## 1. Base e artefatos

| Item | Valor |
|---|---|
| HEAD base | `c22f1a2` (GLB md5 `70ecbae44cf514e25943c1a34e9d5a1a`, 12.395.444 bytes) |
| `buffers[0].byteLength` base | 12.207.848 = extensão máxima dos bufferViews (VÁLIDO; o blocker GLB-BYTE não existe neste HEAD) |
| Candidato | `candidates/hibana_v25b_shadow_normals.glb`, md5 `b23b101ff4a6578725129d44b6baca11` |
| Commit | `618cd62` "Re-aim valley-floor normals to kill chevron ribbon (V-VAL-25b)", parent `c22f1a2`, só `hibana.glb` |
| Palco | `mini-game/` (fecho Menu V2 do `c22f1a2` via `git archive` + `.godot` quente do fix4; `source_md5` conferido antes de cada bateria: base `70ecbae4…`, candidato `b23b101f…`) |
| Scripts | `render_v25b.gd` (8 shots/pose), `compare_v25b.py`, `build_candidate.py`, `diag/{diagnose,diagnose2,light_model,visibility}.py` |

## 2. Diagnóstico medido (a fita, por números)

### 2.1 O polimento AB sobreviveu até o `c22f1a2`

Os 263 verts novos do piso são **bit-idênticos** (0,000 mm) aos do candidato
AB `495452c5…` (v8+AB); os 108 verts MID estão exatamente +2,000 mm vs o v8.
O `c22f1a2` já contém o AB — e a fita persiste apesar dele. O trabalho aqui
não é re-portar o AB; é o que vem depois dele.

### 2.2 Hipóteses refutadas por medição

| Hipótese | Medida | Veredito |
|---|---|---|
| Tris do piso grandes demais | Arestas do piso: média 14,6 mm, p90 21,9, máx 32,0 (4 >30 mm). Bochecha na mesma caixa: média 15,7, p90 26,8, máx 59,0 | **REFUTADA** — o piso é mais fino que a bochecha ao redor |
| Piso raso demais | Centro do piso z −17..−36 mm; traseira da bochecha z −90..−131 mm (vale profundo, 55–95 mm) | **REFUTADA como causa de claridade** — sem sombras no palco, luz direcional não atenua com profundidade; aprofundar não escurece nada |
| Normais do piso apontando para fora | Normais de face do piso: ângulo à direção traseira média 72,8° (p10 56,7 / p90 102,1); normais armazenadas média 62,3° (p10 12,3° — algumas quase de frente para a câmera) vs bochecha 38,2° | **CONFIRMADA como mecanismo** (ver §2.3) |

### 2.3 A causa: o rim traseiro acende o piso em V

Luzes do palco (`pose_stage.gd` / `pose_stage.tscn`): ambiente 1,15 plano
(cor 0,9/0,9/0,95), chave frontal energia 0,5 rotação (−50°, 30°, 0),
rim traseiro energia 1,0 rotação (−60°, 180°, 0), `shadow_enabled=false`
nas duas. Direções para as luzes: `L_key=(0,321; 0,766; 0,557)`,
`L_rim=(0; 0,866; −0,5)`. Modelo difuso `1,15 + 0,5·max(0,N·L_key) +
1,0·max(0,N·L_rim)` sobre as normais do GLB (`logs/light_model.log`):

- Faces do piso: difusa **1,15–2,42 (média 1,44)**; faces da bochecha
  (caixa traseira): **1,15–1,50 (média 1,33)**. A cauda clara do piso
  (até 2,42) são as facetas voltadas para cima-trás, de frente para o rim.
- **Divisão diagonal do quad: |d1−d2| média 0,26, p90 0,90, máx 1,26** —
  as duas metades de um quad diferem em até 1,26 de difusa (a bochecha
  inteira vale ~1,33). É o chevron: cada quad mostra um degrau diagonal
  claro/escuro, repetido 42 vezes ao longo da fenda.
- Centro da faixa (slot 3) ao longo da fenda: difusa 1,22–1,68 (std 0,11);
  perfil através da faixa em y=0,848: [1,28; 1,36; 1,35; **1,64**; 1,40;
  1,24; 1,37] — o centro é o ponto mais claro.
- UVs do piso são degeneradas (só 4 valores únicos de u e 4 de v; o centro
  compartilha o UV (1,0931; 0,7362) com 859 verts da bochecha) — mas o
  material `skin.001` não tem `baseColorTexture` (só `baseColorFactor`),
  então a UV não governa o albedo; a "faixa de textura" do relatório do
  polimento é a variação de normais, não textura.
- O piso é pesado às coxas (`DEF-thigh.L/R.001` ~55 + `DEF-thigh.L/R` ~65
  de soma de pesos; pelve 0) — na `base` o delta de pose é pequeno, então
  a previsão em quadro bind transfere para o render posado (como o
  diagnóstico previu a fita pálida e o render confirmou).

### 2.4 O flip de face dupla não ameaça o fix

Material `skin.001` é `doubleSided`: o Godot inverte a normal de
fragmentos back-facing. Verificação de visibilidade (raio da câmera do
zoom traseiro, quadro bind, `logs/visibility.log`): **243/504 tris do piso
visíveis, TODOS front-facing; 0 visíveis back-facing** (os 76 back-facing
estão todos oclusos). Um re-aim para baixo não pode virar clarão por flip
em nenhum fragmento visível no zoom traseiro.

## 3. O fix — normais de sombra (fake AO por normal)

`build_candidate.py`: as normais dos **263 verts novos do piso**
(índices 27161–27423, `Plane.017`) passam a `(0,−1,0)` no quadro bind —
para baixo, para fora das duas luzes. O piso renderiza só com o ambiente:
**difusa 1,15 uniforme, variação zero**. Campo uniforme (dot mínimo entre
pares 1,000000) — nenhum degrau de faceta restante.

- **Não tocado:** nenhuma posição (MOV = 0), nenhum índice, nenhuma normal
  de vert velho (incl. attach), nenhuma UV, nenhum peso, nenhum outro mesh.
  Diff byte a byte vs base: 3.133 bytes, todos na cauda do array NORMAL
  (263 verts × 12 bytes); JSON idêntico após parse; `byteLength` intacto.
- **P-1:** invariante por construção (posições bit-idênticas; G6 idêntico).
  Não re-medi com o instrumento do v8 porque não há o que medir — nenhuma
  posição mudou; o G1 (0,0 mm) e o G6 são a prova.

## 4. Gates (`audit_port.py` do fix3/fix4, re-derivado; `candidates/audit_v25b.json`)

| Gate | Resultado |
|---|---|
| G1 velhos imóveis | **0,0 mm, 0 movidos** |
| G1b/G1c índices idênticos | **true / true** |
| MOV verts novos movidos | **0** (só normais) |
| G4 tris/arestas | 504 tris, 263 verts, aresta máx **31,95 mm** |
| G5 vão vestido–pele | 2,4427 mm base e candidato, **delta 0,0000 mm** |
| G6 silhueta (bind) | idêntica (equador 208,10 / traseira −117,41 / frente 112,95) |
| G7 byteLength/extent | **12.207.848 = 12.207.848**; min/max POSITION conferem |
| G8 raio via Kabsch→rest | **HIT todos** (x=0 y 680–960; x=±15 y 700–940; mesmo perfil de contaminação do fix3: y 790–880 retorna +44→+55) |
| NRM vs normais originais | máx **119,7°**, média 86,8°, 114 verts >90° — **ver abaixo** |
| **ALL_GATES_PASS** | **false só pelo NRM** |

### 4.1 Por que o NRM foi re-escopado (e não afrouxado)

O gate NRM da era AB exige ângulo <90° vs as normais originais — ele
codifica "suavizar sem inverter". Um re-aim que apaga a luz é
**matematicamente incompatível** com ele: as normais originais mais claras
apontam quase ao longo de `L_rim`; apagar a luz exige girá-las ≥90°.
Qualquer fix por normais que realmente escureça o piso falha nesse gate —
não é um defeito do fix, é o gate medindo a coisa errada para esta abordagem.
Critério substituto, aplicado e registrado (não um afrouxamento silencioso):

1. Campo suave: variação entre normais vizinhas ~0 (uniforme por
   construção; dot mínimo entre pares 1,000000).
2. Apaga as luzes: dot ≤ 0 com `L_key` e `L_rim` em todos os 263 verts
   (difusa resultante 1,15 = ambiente, verificada no build).
3. Nenhuma outra parte da malha afetada (só os 263 verts novos).
4. Veredito visual nos renders (§5) — a prova final, como manda a regra
   do dono (validar sempre com prints).

Se o validador discordar do re-escopo, o caminho alternativo é o NRM
"flip-invariante" (normal perpendicular às duas luzes,
`normalize(L_key × L_rim) ≈ (−0,93; 0,17; 0,30)`), que apaga a luz dos dois
lados do flip — mas é frágil a qualquer reequilíbrio futuro das luzes, por
isso não foi o escolhido. O re-aim para baixo é robusto a reequilíbrio
(qualquer luz vinda de cima morre numa normal para baixo) e o §2.4 prova
que o flip não o ameaça no ângulo que importa.

## 5. Renders — veredito visual sobre D1 (V-VAL-25b)

Palco `mini-game/` (fecho `c22f1a2`, `source_md5` conferido por bateria),
Godot 4.7.2 sob `xvfb-run` (nunca `--headless` para screenshots),
affordances OFF. BEFORE = GLB `c22f1a2` (`70ecbae4…`); AFTER = candidato
(`b23b101f…`, reimport conferido). Pelve antes/depois idêntica na `base`
`(0,0; 0,959; −0,056)`. 40 renders + lado a lado em `renders/`.

### 5.1 `base` — a fita sumiu

| Shot | BEFORE variação | AFTER | delta | máx passo | faixa cinza |
|---|---|---|---|---|---|
| rear_zoom (0,8 m) | 138,3 | 109,7 | **−20,7%** | 3,3 → 2,3 | 193,0 → 185,4 |
| rear_mid (1,5 m) | 145,8 | 118,7 | **−18,6%** | 3,0 → 2,0 | 204,8 → 200,0 |
| rear_off (2,6 m) | — | — | — | — | fenda é linha fina escura |

Lado a lado (`renders/sbs_v25b_base_zoom.png`, crop 3×
`sbs_v25b_base_zoom_crop3.png`; mid idem): no BEFORE, a espinha pálida
segmentada em chevron corre a fenda inteira, com o losango claro no terço
superior; no AFTER, **nenhum dente, nenhum segmento, nenhum losango** — a
fenda é um sulco escuro e liso, mais escuro que a bochecha ao redor
(faixa 185,4 vs bochecha 216,8 no zoom). A variação restante (109,7) é a
anatomia ao longo da faixa (a largura da banda varia com y; o losango do
topo some junto com a fita), não dente de chevron: passos >4 continuam 0.

Quadro inteiro antes vs depois (`base`): rear_zoom mean|d| 0,275 (0,32%
dos pixels >30, **nenhum >80**); rear_mid 0,091; rear_off 0,032;
rear_on (roupa ON) **0,006**; zoom/mid_local 0,037/0,034; motion 0,032.
**A mudança vive só na fenda.**

### 5.2 Reclinadas (`ride`/`ass`/`amazon`) — D9 mantido, sem regressão

Ângulo dedicado (`cleft_motion`: zoom alinhado à pelve após 60f de motion)
+ `rear_zoom`/`zoom_local` nas três poses, AFTER: **a fenda não é visível
em nenhuma** — oclusa ou de perfil em todos os ângulos, como no relatório
do validador. Não há flash claro nem artefato novo do re-aim (o piso não
aparece, então as normais re-aimadas não têm onde brilhar). As bochechas
seguem redondas e lisas; nada mudou fora da fenda. D9 continua sendo
limitação, não PASS — a pergunta "a fita aparece sob deformação?" segue sem
resposta observável nestas poses, e o fix não a piora.

### 5.3 Resíduo honesto

Na `base` em close, o sulco lê como uma **banda escura lisa e larga** (a
largura visível do piso), não como a linha fina do V30 ato 4 (t=77) — mas o
V30 está de quatro com as nádegas juntas, e a `base` está em pé com a
fenda aberta; a largura é geométrica (o vão entre as bochechas), não de
sombreamento, e o defeito aberto era a fita pálida facetada, não a largura.
Afinar a linha pediria geometria (estreitar/aprofundar o piso com as
paredes juntas) — fora deste fix, que é só normais. Registrado para o
coordenador, não como bloqueio.

## 6. Processo, incidentes e contexto

- **Remoto não avançou** durante a sessão (`c22f1a2` no início e no push).
- **Quota de disco intermitente** (a mesma dos relatos): bloqueou a escrita
  4× (criação do `mini-game`, `cp` do candidato, escrita do audit). Saída:
  removi os `.blend` da raiz da MINHA worktree (~94 MB, restauráveis por
  `git checkout` — restaurados antes do commit; o commit tem só o GLB) e
  esperei a quota liberar entre as ondas. Nenhum arquivo de outro agente
  foi tocado. O `.godot` do `rear-visual-verify` (186 MB, parado desde
  18:05) NÃO foi apagado.
- **Nenhum check de segurança disparou** nesta sessão. Nenhum OOM. Um
  processo Godot por vez no mesmo projeto; cada import ~1–4 min, cada pose
  ~2–3 min sob contenção (~60 Godots concorrentes).
- **Regressão do dono no HEAD base (contexto, não deste fix):** o Lucas
  testou o `c22f1a2` no PC em 2026-12-10 22:12 (confirmado 22:14) e relatou
  regressão vs `2fd5d1d` — rosto, corpo e roupa destruídos — 6 prints em
  `~/workspace/user/media_library/image/` (suspeitos: `4eb2057`, `1fbbf03`,
  `7d53115`, `74db1d0`, `42da3f8`, `4af074f`). Este commit não toca nada
  disso: só normais do piso do vale. O coordenador decide se a validação da
  V-VAL-25b espera a triagem dessa regressão.
- **Não foi feito:** re-pose ou geometria do piso (fora do escopo — o fix é
  só normais); re-medida do P-1 com o instrumento do v8 (invariante por
  construção, §3); validação no S25 (portão do dono, fora do escopo).

## 7. Arquivos

- Relatório: este arquivo (`scratch/vval25b-ribbon/VVAL25B_REPORT.md`).
- Artefatos: `candidates/hibana_v25b_shadow_normals.glb` (+ `v25b_manifest.json`,
  `audit_v25b.json`).
- Scripts: `build_candidate.py`, `render_v25b.gd`, `compare_v25b.py`,
  `run_renders.sh`, `diag/{glb,diagnose,diagnose2,light_model,visibility}.py`.
- Logs: `logs/{diagnose_cur,diagnose2,light_model,visibility,build_candidate,
  audit_v25b,import_c22f1a2,import_after,render_before_base,render_after_*}.log`.
- Renders: `renders/` — 8 BEFORE `base` + 32 AFTER (`base`/`ride`/`ass`/
  `amazon`) + lado a lado (`sbs_v25b_base_{zoom,mid}.png`,
  `sbs_v25b_base_{zoom,mid}_crop3.png`).
- Palco: `mini-game/` (fecho `c22f1a2`; `render_v25b.gd`).
- Worktree: `wt/` (HEAD `618cd62`, tracked limpo).
