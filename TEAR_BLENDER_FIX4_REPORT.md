# Tear-blender-fix4 — 3ª iteração: port do polimento AB para o bind v8 (`02c600b`)

- **Data:** 2026-12-10 (sessão ~21:25– America/Sao_Paulo).
- **Agente:** tear-blender-fix4 (sucessor do fix3, 3ª iteração do polimento do piso V-VAL-25b).
- **Base:** `02c600b06f9de3cda192762d93d8ef059361a132` — Corpo Redondo v8, remoto `rose/menu-v2` (reconfirmado por `git ls-remote` no início da sessão; HEAD local da worktree `proj-hibana` é `f483e6f`, suja — **não tocada**).
- **Nenhum commit/push ainda nesta sessão.** Artefatos + scripts + renders + este relatório em `scratch/tear-blender-fix4/`.

## 0. Resumo executivo

1. **O candidato AB do fix3 NÃO foi empurrado como estava** — ele foi construído sobre o GLB do `0ba86ec` e empurrá-lo reverteria o v8. O polimento foi **re-aplicado do zero sobre o GLB v8**, re-derivando os parâmetros sobre a malha v8 (não copiando vértices do candidato antigo).
2. **O port v8+AB está construído e com todos os gates PASS (RC=0, re-derivação independente):** `hibana_polish_AB_02c600b.glb`, md5 `495452c512d4237fb42e1be2094ac859`. Kabsch re-derivado idêntico ao fix3 (resíduo mean 4,58 mm; direção (−0,0; 0,0925; 0,9957)); 108 verts +2,000 mm; suavização new-only máx 63,2° vs originais, 0 >90°; G5-delta 0,0000 mm; G6 silhueta idêntica; G7 byteLength = extent = 11.687.796 (o v8 **já** corrigia o byteLength — não houve artefato byteLength-only desta vez).
3. **P-1 região reproduzido com o instrumento do v8: base 0,523 (L/R) antes E depois** — o JSON de medida do candidato é byte-idêntico ao da base v8 nas 7 poses. O polimento não toca o P-1 (verts do piso são excluídos da métrica por construção; G1 = 0,0 mm nos verts velhos).
4. **Veredito visual: o AB ATENUA a fita no v8, sem regressão — mesmo veredito do fix3.** No close traseiro da `base`, a faixa fica mais lisa (métrica −11,5% no zoom, −10,6% no mid, −4,5% no off; passos >4: 1 → 0 no zoom), sobretudo no terço inferior; mas a fita pálida facetada continua legível, sobretudo no terço superior — **V-VAL-25b continua aberta** (o fechamento é do validador, com renders). Ride/ass: delta 0,0% (fenda oclusa, D9) e P-1 0,523 intacto. **O candidato está pronto para push como fix parcial.**
5. **Push: GLB → `rose/menu-v2`, commit `2ca41c925b3565028a96f0e8d201c4d2eeacd309` (parent `9089c57`, só o `hibana.glb`); relatório → `rose/phase-2-2-docs` (este arquivo, parent `fd5ad03`, só o `.md`).** O remoto avançou `02c600b` → `9089c57` durante a sessão; o `9089c57` só toca `hibana_ass.gd`/`hibana_cum.gd` (engajamento) e o blob do GLB é idêntico ao do `02c600b` — o candidato continua válido. Renders feitos no fecho `02c600b` (a pose `ass` do `9089c57` não foi re-renderizada: o polimento não interage com o engajamento da peça e a fenda está oclusa nessa pose).

## 1. Artefatos (em `scratch/tear-blender-fix4/candidates/`)

| Artefato | md5 | O que é |
|---|---|---|
| `hibana_v8_02c600b.glb` | `5f73a065e83aaca53669217e5a907608` | GLB do `02c600b` extraído por `git show` (base BEFORE) |
| `hibana_polish_AB_02c600b.glb` | `495452c512d4237fb42e1be2094ac859` | Port AB sobre o v8 (A: recess +2 mm; B: suavização corrigida) |
| `port_AB_manifest.json` / `bytelength_manifest.json` | — | Parâmetros e números da construção |
| `audit_AB_02c600b.json` | — | Gates (RC=0) |

Scripts (adaptados do fix3; receita idêntica, caminhos/base v8):
- `port_polish_AB_v8.py` — construção do artefato AB (sem o bloco byteLength-only: o v8 já declara 11.687.796).
- `audit_port.py` — cópia do fix3, gates re-derivados de forma independente.
- `compare_cleft.py` — cópia do fix3, métrica da faixa + lado a lado.
- `inspect_v8.py` — inspeção do GLB v8 vs `0ba86ec` (estrutura do piso, deltas, P-1 banda).
- `run_renders.sh` — bateria de renders BEFORE/AFTER (base/ride/ass, skip_motion).

## 2. O GLB v8 — o que mudou vs `0ba86ec` (inspeção própria)

| Medida | v8 (`02c600b`) | `0ba86ec` |
|---|---|---|
| md5 / bytes | `5f73a065…` / 11.872.588 | `135748ee…` / 11.872.208 |
| verts / tris | 27.424 / 52.460 | 27.424 / 52.460 (iguais) |
| `buffers[0].byteLength` declarado | **11.687.796 = extent (JÁ corrigido)** | 9.303.140 (blocker GLB-BYTE) |
| piso: tris novos | flipped=True (mesma regra do fix3) | flipped=True |
| piso: attach == design | True (38) | True |
| piso: delta dos verts novos v8 vs `0ba86ec` | **0,00 mm (mean e máx)** — o v8 não tocou o piso | — |
| verts velhos: delta v8 vs `0ba86ec` | mean 0,23 mm, p99 0,01 mm, **máx 76,45 mm** (o alargamento das nádegas) | — |
| G6 banda (bind, y 850–900): \|x\|máx | 208,6 mm | 208,6 mm |

Consequência: o piso é bit-idêntico entre as duas bases, então os parâmetros re-derivados do port (Kabsch, direção, ângulos de suavização) reproduzem os do fix3 número por número — o que é **confirmação**, não cópia: cada número foi re-derivado da malha v8 pelo script.

## 3. O port AB sobre o v8 + gates

Construção (`port_polish_AB_v8.py`): mapping por índice (43 estações, 263 verts novos, 504 tris novos, 38 attach — verificado no rest `f93589d`: erro y/x/z 0,0000 mm; no bind v8: flipped=True, attach==design); Kabsch bind→rest nos 301 verts re-derivado (resíduo mean 4,58 / p90 17,89 / máx 22,74 mm; direção (−0,0; 0,0925; 0,9957), diff máx 0,0000 vs a receita); 108 verts MID (slots 0,1,2,4,5,6) +2,000 mm ao longo da direção re-derivada; normais recalculadas dos tris **reais do arquivo** (`idx[-504:]`, winding flip) e suavização 3-tap new-only.

Gates (`audit_port.py`, RC=0 — re-derivação independente):

| Gate | v8+AB |
|---|---|
| G1 velhos imóveis | **0,0 mm, 0 movidos** |
| G1b/G1c índices idênticos | true / true |
| MOV verts novos movidos | **108, +2,000 mm, cos direção mín 0,99999999** |
| G4 tris/arestas | 504 tris, aresta máx 31,95 mm |
| G5 vão vestido–pele | 1,4805 mm (delta vs base v8: **0,0000 mm**) |
| G6 silhueta (bind) | idêntica (equador 208,58 / traseira −90,30 / frente 112,95) |
| G7 byteLength/extent | 11.687.796 = 11.687.796; min/max POSITION conferem |
| G8 raio via Kabsch→rest | HIT todos (x=0 y 680–960; x=±15 y 700–940) |
| NRM vs originais | máx 63,2°, mean 11,3°, 22 verts >25°, **0 >90°** |
| **ALL_GATES_PASS** | **true** |

G8 tem o mesmo perfil de contaminação do fix3 (y 790–880 retorna +44→+55; extremos y 680–780: −48→−44; y 890–920: −41) — HIT/MISS é o gate, e ele passa.

### 3.1 P-1 antes/depois (instrumento do v8)

`parse_glb.py` + `measure_v8_m4.py` (instrumento P-1 **região**, piso excluído, poses do `02c600b`) rodados sobre o GLB v8 e sobre o candidato v8+AB — resultados em `p1/`:

- **Base: P-1 região 0,523 (L) / 0,523 (R) antes E depois** (nádega 252,5 mm; quadril 482,8 mm) — reproduz o número do relatório v8 (0,523) exatamente.
- **`diff measure_v8_base.json measure_v8AB_base.json`: vazio — os dois JSONs são idênticos nas 7 poses** (P-1, plateau, fendaZ, P-3/P-4 por pose). Esperado por construção: o P-1 exclui os verts do piso (índices ≥ 27161) e o G1 prova que nenhum vert velho se moveu (0,0 mm); o polimento só move verts do piso e só muda normais deles.

## 4. Renders — veredito visual sobre D1 (V-VAL-25b)

Palco: mini-projeto em `tear-blender-fix4/mini-game/` (fecho **todo do `02c600b`** via `git archive` + `--strip-components=2`, `.godot` quente copiado de `corpo-redondo-val4b`; o `character_profile.gd` do fecho já tem o fallback ORG — a lição do fix3 §5 já está satisfeita por construção). Script `rear_render_fix4.gd` (mesmo enquadramento do validador/fix3: `rear_zoom` 0,8 m atrás da pelve; `rear_mid` 1,5 m; `rear_off` 2,6 m). BEFORE = GLB v8 (`source_md5 5f73a065…` conferido após `--headless --import`, RC=0); AFTER = `hibana_polish_AB_02c600b.glb` (`source_md5 495452c5…` conferido após re-import, RC=0). Pelve antes/depois idêntica nas 3 poses (base `(0,0; 0,959; −0,056)`, ride `(0,008; 0,449; −0,050)`, ass `(0,008; 0,449; 0,072)`).

- **BEFORE `base` zoom reproduz o D1 no v8** (mesma fita pálida facetada em chevron do `rv_base_rear_zoom.png`, agora sobre as nádegas alargadas do v8 — visivelmente mais largas/redondas que o quadro do fix3). As nádegas leem redondas.
- **AFTER `base` zoom — a fita atenua, mas NÃO some.** Lado a lado (`renders/sbs_AB_base_rear_zoom.png`, crop 3× `renders/crop3_AB_base_zoom.png`): os dentes do chevron ficam menos profundos, a faixa lê mais lisa e próxima da pele, sobretudo no terço inferior; o terço superior mantém vincos visíveis e a faixa continua legível como faixa. Não é a linha fina escura + pele lisa do V30 (ato 4 t=77).
- Métrica da faixa (janela fixa x 455–505, y 240–480; o delta é a comparação):

| Shot (`base`) | BEFORE variação total | AFTER | delta | passos >4 |
|---|---|---|---|---|
| rear_zoom (0,8 m) | 156,2 | 138,3 | **−11,5%** | 1 → 0 |
| rear_mid (1,5 m) | 241,7 | 216,1 | **−10,6%** | 7 → 6 |
| rear_off (2,6 m) | 460,8 | 440,2 | **−4,5%** | 38 → 38 |

- **Nota sobre os números idênticos aos do fix3:** a métrica da faixa no v8 reproduz a do fix3 quase ao décimo (zoom 156,2 → 138,3 nos dois; mid 241,7 vs 241,8; off igual). Não é cópia: os renders são arquivos genuinamente diferentes (md5 diferentes; fix3-before vs fix4-before: mean|diff| 4,62, 8,9% dos pixels mudados — o alargamento v8). A explicação é que a janela da faixa (x 455–505) cai dentro da zona de gate-zero do flare v8 (|x| < 80 mm), onde o v8 não mexeu, e o piso é bit-idêntico entre as bases — então o delta do AB é o mesmo delta, medido duas vezes.
- **Quadro inteiro (antes vs depois, por pose):** base zoom mean|diff| 0,147 (1,25% dos pixels), mid 0,051, off 0,020, on 0,000 — o efeito é localizado na faixa. Ride/ass: mean|diff| ≈ 0,000 em todos os shots (alguns pixels isolados ≤167, ruído de AA/outline, 0,01% dos pixels); métrica da faixa delta **0,0%** nos dois (ride zoom 480,4 → 480,4; ass zoom 589,4 → 589,4) — a fenda está oclusa nessas poses (D9). Sem mudança visível em nenhuma outra parte do quadro.
- **Motion não rodado em nenhuma pose** (`skip_motion` nas 3): o motion não julga o polimento do piso (o fix3 também deixou 2 dos 3 motion shots por fazer). Os 4 shots estáticos de cada pose existem antes/depois (24 renders).
- **Veredito D1: AB = melhora medida e visível, mas V-VAL-25b continua aberta.** O port está pronto para push como fix parcial; zerar a fita pede a próxima rodada (hipóteses do validador: subdividir o piso, aprofundar o vale, escurecer o sulco).

## 5. Processo, incidentes e contexto

- **Remoto avançou durante a sessão:** `02c600b` → `9089c57` ("Fix piece engagement in ass and cum", só `hibana_ass.gd` + `hibana_cum.gd`). Verificado: o blob do GLB no `9089c57` é idêntico ao do `02c600b` (`00370449…`) — o candidato não ficou obsoleto e o push foi feito com parent `9089c57` (re-verificado por `ls-remote` imediatamente antes do push; push simples, sem force — um avanço posterior teria rejeitado o push por non-fast-forward).
- **Nenhum check de segurança disparou nesta sessão.** Nenhum incidente de quota/disco (o disco tinha ~50–63 GB livres após a limpeza do Lucas). Contenção alta como sempre (~60 processos Godot concorrentes): cada import levou ~3–4 min e cada pose ~2–3 min; timeouts de 1200 s não foram atingidos.
- **Lição do fix3 §5 já resolvida por construção:** o fecho do mini-game foi extraído inteiro do `02c600b` via `git archive` (nada de template velho); o `character_profile.gd` do `02c600b` já contém o fallback ORG (`556794c`).
- **O que aprendi:** (1) a métrica da faixa é cega ao v8 por construção — a janela cai na zona de gate-zero do flare; reproduzir o número do fix3 ao décimo é evidência de que o instrumento é estável, não de cópia; (2) o P-1 região é invariante ao polimento por construção (piso excluído + G1 0,0 mm) — a medição byte-idêntica nas 7 poses é a confirmação, não a prova; (3) `git archive` + `--strip-components` é o jeito mais barato de fechar um mini-game do HEAD remoto sem worktree (sem checkout de 730 MB, sem tocar na worktree suja do `proj-hibana`).
- **Não foi feito:** re-render da `ass` com a pose do `9089c57` (ver §0 item 5); nova rodada de polimento (subdividir/aprofundar/escurecer — hipóteses, não testadas); validação no S25 (fora do escopo — o veredito de fechar a V-VAL-25b é do validador).

## 6. Arquivos

- Artefatos: `candidates/hibana_v8_02c600b.glb`, `candidates/hibana_polish_AB_02c600b.glb` (+ manifestos e audit em `candidates/`).
- Scripts: `port_polish_AB_v8.py`, `audit_port.py`, `compare_cleft.py`, `inspect_v8.py`, `run_renders.sh`.
- P-1: `p1/glb_rest_v8.json`, `p1/glb_rest_v8AB.json`, `p1/measure_v8_base.json`, `p1/measure_v8AB_base.json`.
- Renders: `renders/` — 12 BEFORE + 12 AFTER + 5 lado a lado (`sbs_AB_base_{rear_zoom,rear_mid,rear_off}.png`, `sbs_AB_ride_rear_zoom.png`, `sbs_AB_ass_rear_zoom.png`) + `crop3_AB_base_zoom.png`.
- Logs: `logs/` (`import_before.log`, `import_after.log`, `render_before_*.log`, `render_after_*.log`).
- Palco: `mini-game/` (fecho Menu V2 do `02c600b`; `rear_render_fix4.gd`).
