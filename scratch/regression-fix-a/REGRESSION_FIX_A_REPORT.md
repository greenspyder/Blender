# Fix A — relatório de finalização da regressão (rosto destruído)

- **Produto:** ROSE 1.4.10, Godot 4.7.2, repo `greenspyder/Blender`, branch `rose/menu-v2`
- **Worktree:** `scratch/regression-bisect/worktrees/c22f1a2`, HEAD `1c32d4f`
  (`Place titjob piece between breasts with glans above nipple line`)
- **Âmbito:** regressão vs `2fd5d1d` (último estado bom confirmado por Lucas no PC/S25)
- **Agente anterior:** `cfc050bc` (2026-12-11 ~05:15 UTC — conversão v2, renders, probe `rest_new`)
- **Este agente (finalização):** controle `rest_old`, re-medição da boca pós-fix,
  re-verificação da conversão, relatório e commit HELD (sem push)
- **Data:** 2026-12-11, ~05:15–05:30 UTC (prazo da noite ~07:00)

## 1. Veredito em uma frase

**A conversão dos dicts de pose (v2) é numericamente exata, mas não restaura nada
visível: a quebra do rosto está no GLB novo (bind v3), não nos dicts.**
Nenhum fix de dict pode restaurar o rosto. O reparo do GLB virou o bloqueador
de tudo o que depende de rosto/boca no palco — incluindo a entrega §9.

## 2. O achado decisivo: o rosto nasce quebrado no GLB novo

Probe de repouso (`probe_rest_face.gd`): instancia o GLB, **não aplica nenhuma
pose, nenhum dict, nenhum stage** — só luz, ambiente e câmera a 0,60 m na
frente da cabeça, apontada pelo eixo cabeça→lábios.

| Probe | GLB | Cabeça (DEF-spine.006) | Resultado |
|---|---|---|---|
| `rest_new.png` | novo (bind v3, `1c32d4f`) | `(0.000112, 1.616072, 0.016598)` | **Rosto destruído em repouso**: máscara larga e achatada, olhos em fendas brancas, cabelo em barras roxas, sem o cabelo lilás fluindo |
| `rest_old.png` | velho (`2fd5d1d`, 9.561.492 bytes, sha256 `3b593bb8…`) | `(0.000112, 1.616072, 0.016598)` | **Rosto intacto em repouso**: olhos azuis com cílios, cabelo branco/lilás fluindo, forma normal da face |

Mesma sonda, mesma câmera (a cabeça está no mesmo global nos dois GLBs),
mesmo esqueleto (927 ossos), zero pose aplicada. A única variável é o GLB.
**Controle confirmado por este agente, com as duas imagens vistas:**

- `renders/rest_old.png` (85.786 bytes) — rosto intacto.
- `renders/rest_new.png` (127.937 bytes) — rosto destruído.

Detalhe do controle (este agente): a primeira sonda do agente anterior travou
com `rest_old.log` vazio (PID 30350, morta por ele). Desta vez, com pré-import
(`--import`) antes, a sonda rodou limpa em ~3 s, saída 0. O `--import` em si
abortou com SIGSEGV (saída 134) **depois** de já ter escrito o `.scn` do GLB
velho (4.482.129 bytes) e o `.import` — o crash foi no fim do import
(caminho de import/shutdown), não na importação do `hibana_2fd.glb`.
A cópia `assets/hibana_2fd.glb` + `.import` + texturas `hibana_2fd_emit_*`
ficam **não versionadas** na worktree (controle reproduzível; sha256 da cópia
== blob `2fd5d1d`, verificado).

Medidas de apoio (agente anterior, não re-medidas aqui):

- IBM do GLB velho == `inv(rest-global)` até 2,6e-05 (consistente);
  IBM do GLB novo diverge até **2,39** (em `DEF-breast.L`).
- Malha `Plane.017`: re-medição deste agente por contagem de accessor
  `POSITION` somada sobre as primitivas: **27.575 → 27.838 vértices (+263)**;
  o agente anterior mediu 27.161 → 27.424 pelo mesmo delta **+263**
  (absolutos divergem pelo método de contagem; o delta coincide).
  Totais: 133.812 → 136.420 vértices (+2.608); malhas 10 → 11; nós 938 → 939.
  GLB novo: 12.395.444 bytes (vs 9.561.492 do velho).
- Suspeito nº 1 segue sendo o transporte do reshape ao rest no bind v3
  (ver `BREASTS_SQUEEZE_REPORT.md` §2: `buffers[0].byteLength` inválido
  no GLB do bind — o loader do Godot lê mesmo assim).

Consequência: **o rosto continua destruído nos renders pós-fix**
(`fix2_base_face.png`, `fix2_blow_face.png`, `fix3_base_face.png`),
mesmo com os ossos nos globais exatos. O `fix3_base_face.png` é
**byte-idêntico** ao `fix2_base_face.png` — a teoria da escala inflada
estava errada para a base (resíduo 1e-07).

## 3. Fix A v2 — conversão por global: numericamente EXATA

Método (`convert_fix.py`): `D_new = G_new(pai)^-1 * G_old`, pai-primeiro,
com compensação pelo global recomposto real + fit TRS alternado.
Fonte do "velho": dicts de `2fd5d1d` (6 poses) e, para a `base`, o rest do
GLB velho aplicado aos 228 ossos do dict quebrado de `1c32d4f`.

**Re-verificação independente por este agente**
(`verify_convert.py`, re-rodado 2026-12-11 05:18 UTC, log
`logs/verify_convert_final.log` — o `/tmp/hibana_2fd.glb` que ele esperava
tinha expirado do tmpfs e foi recriado de `git show 2fd5d1d`, sha256 conferido):

| Pose | Ossos | Erro máx. posição | Mediana | Ossos > 1 mm |
|---|---|---|---|---|
| blow | 177 | **0,00 mm** | 0,001 mm | 0 |
| cum | 177 | **0,00 mm** | 0,001 mm | 0 |
| ride | 177 | **0,00 mm** | 0,001 mm | 0 |
| ass | 178 | **0,00 mm** | 0,001 mm | 0 |
| boner | 177 | **0,00 mm** | 0,001 mm | 0 |
| amazon | 177 | **0,00 mm** | 0,001 mm | 0 |
| base | 228 | **0,00 mm** | 0,001 mm | 0 |

Antes da conversão, a mão do `cum` estava a **164 mm** do lugar.
Rotações residuais só em ossos-folha pequenos (ex.: `DEF-f_pinky.03.L`
52° no `cum`, `DEF-f_index.03.L` 52°, pés do `blow` ~31–35°,
`DEF-brow.B.R.003` 38° no `ride` segundo o agente anterior) — posição
0,00 mm em todos; a rotação residual é o preço do fit TRS e fica
restrita a folhas.

Bug de escrita encontrado e corrigido pelo agente anterior: `fmt_dict`
duplicava o prefixo `const BASE_POSE :=` (triplicou após 2 runs →
parse error nos 6 arquivos); arquivos restaurados de `1c32d4f`,
conversão refeita. Estado atual verificado por este agente: **prefixo
único nos 7 arquivos** (`grep -c "const BASE_POSE :="` = 1 em cada).

## 4. Antes / depois no palco (renders Godot, não Blender)

### 4.1 Base — pelve e cabeça voltam aos valores 2fd

| | Pelve dela (y) | Cabeça dela (y) |
|---|---|---|
| Pré-fix (`1c32d4f`, `pre_base_face.png`) | 0,959 | 1,560 (log: `head=(0.000111, 1.560387, …)`) |
| Pós-fix v2 (`fix2_base_face.png`, `fix3_base_face.png`) | **1,014449** | **1,616072** |
| Referência 2fd | 1,014449 | 1,616072 |

Os valores pós-fix são **exatos** aos de referência — e o controle
`rest_old` confirma independentemente `head y = 1,616072` no GLB velho
em repouso. O esqueleto está certo; a malha é que não acompanha.

### 4.2 Blow — boca: o gap melhora em número, continua congelado

Medido nos vértices dos lábios (`fixa_render.gd`, modo `mouth`, f630 e f642):

| | `lip_gap` f630 | `lip_gap` f642 | Ponta da peça → centro dos lábios |
|---|---|---|---|
| Pré-fix (`pre_run1.log`) | **411,6 mm** | **411,6 mm** | 940,9 mm |
| Pós-fix v2 (`fix2_blow_mouth.log`, re-rodado por este agente) | **357,7 mm** | **357,7 mm** | 743,5 mm |

Leitura honesta: o número caiu (411,6 → 357,7 mm) porque os ossos dos
lábios agora estão no global certo, **mas continua congelado** (centroides
topo/base idênticos em f630 e f642) e continua ~36 cm — a boca não anima.
A peça continua longe da boca (743,5 mm; não entra). Isso é coerente com
o §2: os **ossos** estão exatos, mas os **vértices** são deformados pelo
GLB quebrado (pesos/IBM), então qualquer medida por vértice continua
errada. `fix2_blow_mouth_f642_front.png` (visto por este agente) mostra
a região da boca irreconhecível — não é um close de boca, é massa
deformada. A correção da boca depende do reparo do GLB, não de dict.

### 4.3 Titjob — só leitura, não tocado

`pre_titjob_face.png` / `pre_titjob_main.png` mostram a mesma quebra de
rosto. O `hibana_titjob.gd` **não foi convertido**: o arquivo nem existia
em `2fd5d1d` (adicionado entre `2fd5d1d` e `1c32d4f`), então não há dict
2fd de onde converter — o dict dele foi autorado já na era do bind novo.
Fora do escopo da v2; fica pendente do reparo do GLB.

### 4.4 Fix v1 — refutado empiricamente

Restore verbatim dos dicts `2fd5d1d`: T-pose + rosto destruído
(re-parent do bind v3). Não é caminho.

## 5. Renders (todos em `renders/`)

- **Pré-fix:** `pre_base_face.png`, `pre_blow_face.png`,
  `pre_blow_mouth_f630_front/side.png`, `pre_blow_mouth_f642_front/side.png`,
  `pre_amazon_face.png`, `pre_ass_face.png`, `pre_boner_face.png`,
  `pre_cum_face.png`, `pre_ride_face.png`, `pre_titjob_face.png`,
  `pre_titjob_main.png`
- **Pós-fix v2:** `fix2_base_face.png`, `fix2_blow_face.png`,
  `fix2_blow_mouth_f630_front/side.png`, `fix2_blow_mouth_f642_front/side.png`
  (estes 4 últimos gerados por este agente), `fix3_base_face.png`
  (byte-idêntico ao fix2)
- **Probes de repouso (prova do §2):** `rest_new.png` (GLB novo, quebrado),
  `rest_old.png` (GLB velho, intacto — controle deste agente)
- **Não existe** `renders/2fd_base_face.png` neste diretório (citado no
  handoff como referência — não localizado em `scratch/`; o controle
  `rest_old.png` cumpre esse papel e foi visto por este agente)

Logs: `logs/pre_run1.log`, `logs/fix2_base_face.log`,
`logs/fix2_blow_face.log`, `logs/fix2_blow_mouth.log`,
`logs/fix3_base_face.log`, `logs/rest_new.log`, `logs/rest_old.log`,
`logs/rest_old_import.log`, `logs/verify_convert_final.log`.

## 6. Fork: o que isto destrava e o que continua bloqueado

**Progresso real (não descartar):** os 7 dicts convertidos reproduzem os
globais 2fd com erro 0,00 mm no bind novo. Quando o GLB for reparado
(IBM/pesos/rest consistentes), estes dicts devem aplicar-se sem retrabalho
— é só re-renderizar e conferir. O trabalho de conversão não precisa ser
refeito.

**Bloqueado pelo GLB:** a entrega §9 (16 itens lado a lado) **não pode
mostrar rostos corrigidos** até o GLB ser reparado — qualquer comparação
antes/depois de rosto hoje mostraria a mesma máscara destruída nos dois
lados. O mesmo vale para boca (`lip_gap`), titjob e qualquer validação
por vértice no rosto/peito.

**Próximo passo (fora deste agente):** reparar o GLB do bind v3 —
re-exportar/reparar rest + IBM + pesos (suspeito: transporte do reshape
ao rest; ver `BREASTS_SQUEEZE_REPORT.md` §2) — e então re-renderizar
`fix2_*` vs o GLB reparado. Portão do dono: validação independente com
renders (close do rosto nas 7 poses vs HEAD anterior) antes do próximo
push do mesmo tipo.

## 7. Pendências registradas (não feitas — bloqueadas pelo GLB)

- **Re-derivar os 7 JSONs de corretivo de cabelo + o corretivo de nádega
  da `amazon`**: NÃO feito de propósito. Estão em
  `json_backup/` (desabilitados no palco, **não commitados** — as
  deleções aparecem como `D` no `git status` da worktree e ficam fora
  deste commit). Re-derivar contra malha quebrada não faz sentido;
  pendente do reparo do GLB.
- **`hibana_titjob.gd`**: sem conversão v2 (sem fonte 2fd — ver §4.3).
- **Validação no Galaxy S25 / no PC do Lucas**: nenhuma. Tudo aqui é
  headless + Xvfb no sandbox. O portão do dono exige validação
  independente com renders antes de qualquer push.

## 8. Commit HELD (sem push)

Conversão dos dicts commitada **sem push** (validação independente
primeiro, pelo portão do dono). Dois repositórios distintos estavam
envolvidos — o relatório vive no repo `phase-2-2` e os dicts na worktree
do bisect — por isso são **dois commits HELD**, cada um só com os
arquivos da tarefa:

1. **Worktree do bisect** (`scratch/regression-bisect/worktrees/c22f1a2`,
   HEAD `1c32d4f`): só os 7 `DynamicInteraction/game/poses/hibana_*.gd`
   (`amazon`, `ass`, `base`, `blow`, `boner`, `cum`, `ride`;
   +1.542 / −1.835 linhas). Autor `ROSE <dev@local>`, mensagem em inglês
   imperativo. Hash: **`6b52741aef1ee6894944ced65480f5173c255e69`**
   (`Convert Hibana pose dicts to new bind v3 by global transform`).
2. **Repo `phase-2-2`** (`~/workspace/rose-1.4.10/phase-2-2`):
   só este relatório (`scratch/regression-fix-a/REGRESSION_FIX_A_REPORT.md`).
   Hash: **`b3577a68d072d729bae8287066c00139d11439b5`**
   (`Add Fix A regression report: dict conversion exact, face breakage in GLB`).

Fora dos commits, de propósito: deleções dos JSONs de corretivo
(pendentes do GLB), deleções de `blender-models/*.blend` (estado
pré-existente da worktree, fora do Fix A), `.godot/`, `*.uid`,
`assets/hibana_2fd.glb` + `.import` + texturas `hibana_2fd_emit_*`
(controle não versionado), `__pycache__`, sondas e logs.

Nenhum processo Godot/sonda restante ao fim deste agente; o lock de
"um processo Godot por vez" está livre.
