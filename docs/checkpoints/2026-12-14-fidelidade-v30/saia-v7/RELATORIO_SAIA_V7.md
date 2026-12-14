# Saia v7 — target ride novo nos fragmentos torso/hip_ass (scratch, sem commit/integração, dose NÃO decidida)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Versão 0.0.10 rumo 0.1 (não 0.2). Baixa prioridade de render (Lucas priorizou
perna/braços/mãos/rosto; vestido ok em julgamento tL, sem mexer sem defeito
medido — o defeito medido é a fenda de cintura abaixo; H16 perfeito, peito
fora). Kit v3 (`gerar_frente_v3.py --validar --estrito` ok, biblioteca única
via `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
plan/run manual, julgamento manual após olhar). Base v6a verificada na
etapa 01_fontes: relatório
`59734144f417477dd770ac14c6c1f555eb9b0e270defe8812ad645b1b630dbb0`, folha
`1eaaf913c32c67333b558b0b326f843edc202ee86f100dcf5db916f54ac64804`, sem-roupa
`6891201fa475e62d9455ce43918e64c8ad00103cb5ad79c246d5a1d4bbf1e5a5`, manifesto
`8e37e95a4ad81b8266fb0c3eae2b5401a6bd8b82acd65979da7fd61df0f5ef01` (140/140),
checkpoint `aef961bb44e2a1e36a7c6767d8c1a3cb1c261dd367f4ec59709c0a1587220b02`,
v6a `e0923ecbe5e05d2bed9ab7c9f24ba47dbfc52259c8e10785136d1122654a5e00`.
Sem ponte/membrana, nenhuma geometria nova, corpo e deltas v6a intocados.
Hide sem-roupa somente `dress_001*+panties_001*` (probe: 11 ocultas);
`body_010*` oculto só no DIAG rotulado. Reimport por mtime (`.import`
apagados + `touch` nos GLBs antes do import).

## Diagnóstico (02_diag, offline, sobre v6a)
Pares de fronteira da cintura (bind <8 mm, y 0,85–1,25, componentes
distintas, união `dress.001*`, 1028 pares): ride med/p90 6,7/10,9 mm,
23 pares >20 mm, máx 100,3 mm; 21 dos 23 envolvem fragmento **sem** target
ride (`dress.001_torso`, `dress.001_hip_ass`, `dress.001_torso_x_hip_ass`).
O pior é centro-trás y≈1,138: gêmeos L/R de pesos `DEF-ass.L/R` se separam
~130 mm no ride e o corretivo v5b/v6a só puxou o lado `dress.001[0]c8`;
o lado torso ficou para trás. `breast_*_x_torso` fora do escopo (y>1,27,
acima da banda).

## Variantes (03_build, dose NÃO decidida)
Target **novo** `corr_hip_flex_ride` (POSITION + NORMAL zero, como os
targets existentes dessas meshes) nas 3 meshes torso/hip_ass; prim
`torso[2]` (y>1,37) delta-zero por completude do `targetNames`. D posado
no ride fecha 265 pares de volta à distância bind (Dirichlet na difusão),
**só os fragmentos novos movem**; máscara some acima da cintura (torso
fade y1,24–1,36; hip_ass/torso_x_hip_ass fade y1,16–1,24) para não tocar
peito/vestido alto. Driver ride/boner=1, amazon/base=0.
- **v7a cap D 50 mm** (D máx torso[0] 50,0/p99 10,4; hip_ass 34,2;
  torso[1] 19,2; torso_x_hip_ass 18,2).
- **v7b cap D 25 mm, só comparação.**

## Métricas posadas (união dress, pares de cintura)
| pose | var | cintura med/p90 (mm) | >20mm | máx | centro frontal med/p90 | >20 | fenda baixa med/p90 | hem frontal y |
|---|---|---|---|---|---|---|---|---|
| ride | v6a | 6,7 / 10,9 | 23 | 100,3 | 6,8 / 9,8 | 2 | 9,4 / 13,8 | 0,161 |
| ride | v7a | 6,1 / 9,8 | 13 | 50,3 | 6,0 / 8,9 | 0 | 9,4 / 13,8 | 0,161 |
| ride | v7b | 6,1 / 9,9 | 11 | 75,3 | 6,0 / 8,9 | 0 | 9,4 / 13,8 | 0,161 |
| boner | v6a | 6,9 / 11,7 | 22 | 94,4 | 6,8 / 9,9 | 1 | 9,5 / 13,8 | 0,203 |
| boner | v7a | 6,3 / 10,5 | 14 | 46,1 | 6,1 / 8,9 | 0 | 9,5 / 13,8 | 0,203 |
| boner | v7b | 6,3 / 10,7 | 13 | 68,4 | 6,1 / 8,9 | 0 | 9,5 / 13,8 | 0,203 |
| amazon | v6a=v7a=v7b | 8,5 / 14,1 | 53 | 69,3 | 8,9 / 12,9 | 4 | 17,1 / 33,2 | 0,069 |
| base | v6a=v7a=v7b | 7,1 / 10,4 | 7 | 23,5 | 7,1 / 10,4 | 0 | 11,0 / 18,2 | 0,613 |

Deslocamento × v6a: amazon/base **0,0 mm exato**; ride máx 50,0 (v7a) /
25,0 (v7b) mm só nos fragmentos novos. Fenda baixa/hem inalterados
(prim principal intocada). Restam >20 mm sobretudo pares sem fragmento
novo e outliers do centro-trás (cap limita).

## Render e portão max_local (04_render/05_folha)
66 renders Godot 4.7.2 (v6a/v7a/v7b × 4 poses; sem roupa front/side, com
saia hip_front/hip_side/hip_back34, DIAG ride), só em janela livre
(guarda load1<8 ×2, nice; load chegou a ~26 sob as frentes prioritárias).
Probe: meshes com blend `corr_hip_flex_ride` 8 (v6a) → **11** (v7a/v7b),
target novo importado e aplicado pelo driver por nome; ride=1,
amazon/base=0.
- Sem roupa v6a×v7a e v6a×v7b: `max_local` **0,0 em 16/16** — corpo intocado.
- Com saia amazon: `max_local` **0,0 exato**; base ≤0,0002 (ruído).
- Ride hip_side 0,451 / hip_back34 0,495; boner 0,552 / 0,568 (cintura
  muda onde o driver manda). v7a×v7b: 19/22 renders byte-idênticos.

## Folhas olhadas (visual, eu olhei — detalhe em out/julgamento.md)
Sem roupa idêntico; amazon/base idênticas; ride/boner sem farpa nova.
**Buraco de pele central persiste** no hip_side/hip_back34 ride/boner nas
3 variantes — no zoom, praticamente igual ao da v6a, apesar da melhora
dos pares. Longe do V30 (f_020/f_025/f_077 sem equivalente direto
declarado; base sem equivalente).

## Veredito
Checkpoint commitável (NÃO commitado/integrado, dose/D2 não decididos):
v7 fecha parte da fenda de cintura medida entre fragmentos torso/hip_ass
(ride >20 mm 23→13 v7a / 11 v7b, máx 100→50/75 mm, centro frontal
>20 mm →0) preservando corpo, base, amazon, hem e fenda baixa exatamente,
sem membrana. **Não fecha o buraco central visível** — a causa dominante
restante é corpo atravessando o painel, não a costura entre fragmentos;
próximo passo sugerido (não feito): atacar corpo atravessando painel sem
ponte feia. Não mostrar como conserto visual. Lucas/PC/S25 portão final.

## Aprendizado
- Target novo em mesh sem ele funciona no driver por nome (probe 8→11
  meshes com o blend), desde que `targetNames` e `targets` de todas as
  prims da mesh fiquem alinhados (prim alta delta-zero incluída).
- Par de fronteira melhorando ≠ buraco visível fechando: a métrica de
  costura saturou como proxy; o buraco central é pele atravessando painel.
  Dose cap 25×50 mm é visualmente indistinguível nestas vistas.

## Hashes integrais
- `out/v7a.glb` `f52aba0fabe6c91d72764244350a22d2082687c42b3d9da63762bcc584be4f37`
- `out/v7b.glb` `c4ba563e22e7ee41ad6bd4e1597d9118ff690ce25a13a3a15adfd45babf25185`
- `folhas/folha_complemento_saia_v6a_v7_v30.png` `cad6385287651bd9780d7bdaf91f16c3542ecb87bf226a566ebb5bd3b5c24540`
- `folhas/folha_semroupa_v6a_v7.png` `e03d2019b48f5fdfe9f179f82f96767e98e2b4b54ecb65aa2991afa3b878f691`
- `folhas/folha_diag_saia_v7_v30.png` `4c5942d8eabb3e01b48c6e7f582026613a0f3cf63a86fb96f3ff769f4030680c`
- `out/julgamento.md` `5fa7899c3e2c6cc3c34b9a8bb99effb7056b68390889cfe4e7c1cf5ae36a85b4`
- `probe_godot.json` `eaf56c96c24853151518cbd069e71ef51c923a51c2e3e27f7b8757c04a328bec`
- Demais arquivos em `MANIFESTO_SHA256.txt`. Entrega inclui `BRIEF.json`,
  `front.json`, `checkpoint.json` e plano final (etapas skip por hash após
  o mark do relatório).
