# Saia v6 — corretivo posado de cintura nas prims `hip_ride` delta-zero (scratch, sem commit/integração, dose NÃO decidida)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Versão 0.0.10 rumo 0.1 (não 0.2). Baixa prioridade de render (Lucas priorizou
perna/braços/mãos/rosto; vestido ok em julgamento tL, sem mexer sem defeito
medido — o defeito medido é a fenda de cintura abaixo). Base v5b
(`3a06daa83bfa0e7e24ed69a81c9d987077b111d58c312f115e8c9df103275969`, relatório
v5 `38ebd912…`, folha complemento `88def3bd…`, manifesto v5 201/201 conferidos
na etapa 01_fontes). Sem ponte bind/membrana, nenhuma geometria nova, corpo e
meshes não-dress intocados. Hide sem-roupa somente `dress_001*+panties_001*`
(probe: 11 ocultas); `body_010*` oculto só no DIAG rotulado. Checkpoint desde
o nascimento (decisão Lucas 2026-12-14 12:51): a VM reiniciou 2× durante a
frente e a retomada foi por `plan .`+`run .` conferindo hashes, sem recomeçar.

## Diagnóstico (02_diag, offline)
Pares de fronteira da cintura: vértices de borda bind <8 mm, y 0,85–1,25,
componentes distintas da união `dress.001*` (1028 pares; centro frontal 490).
No v5b ride: med 7,5 / p90 14,0 / máx 132,4 mm, 64 pares >20 mm. Os piores
são comp8 da prim principal × fragmentos `hip_ass_x_hip_ride` (med 38,5 mm) e
`torso_x_hip_ass_x_hip_ride` (med 37,8, p90 51,0) — prims que **têm** target
`corr_hip_flex_ride` mas com **delta zero** (idem `hip_ride`,
`torso_x_hip_ride` e prims 1/2 da `dress.001`): só a prim principal recebeu o
corretivo v5b, os fragmentos da cintura ficaram para trás no ride/boner.
Centro frontal quase não abre (med 7,7, p90 10,9) — o buraco central visível
não é (só) abertura frontal entre painéis.

## Variantes (03_build, dose NÃO decidida)
- **v6a corretivo de cintura:** D posado no ride fecha 245 pares de fronteira
  da cintura de volta à distância bind (Dirichlet na difusão, cap 50 mm),
  autorado só nas prims com target ride (fragmentos delta-zero + cintura da
  prim principal com fade y0,90–0,98 preservando o corretivo baixo v5b);
  `delta_bind = inv(blend skin ride)·D` somado ao delta v5b. Driver
  ride/boner=1, amazon/base=0.
- **v6b dose menor de combo, só comparação:** pesos 0,15 comp7/8/9/11
  (v5a era 0,30 e dobrava painel) + mesmo corretivo re-autorado.

## Métricas posadas (união dress, pares de cintura)
| pose | var | cintura med/p90 (mm) | >20mm | centro frontal med/p90 | >20 | fenda baixa med/p90 | hem frontal y |
|---|---|---|---|---|---|---|---|
| ride | v5b | 7,5 / 14,0 | 64 | 7,7 / 10,9 | 5 | 9,6 / 15,3 | 0,161 |
| ride | v6a | 6,7 / 10,9 | 23 | 6,8 / 9,8 | 2 | 9,4 / 13,8 | 0,161 |
| ride | v6b | 6,7 / 10,9 | 25 | 6,8 / 9,8 | 2 | 9,9 / 14,5 | 0,179 |
| boner | v5b | 7,6 / 14,7 | 63 | 7,7 / 10,9 | 4 | 10,0 / 15,5 | 0,203 |
| boner | v6a | 6,9 / 11,7 | 22 | 6,8 / 9,9 | 1 | 9,5 / 13,8 | 0,203 |
| amazon | v5b=v6a | 8,5 / 14,1 | 53 | 8,9 / 12,9 | 4 | 17,1 / 33,2 | 0,069 |
| base | v5b=v6a | 7,1 / 10,4 | 7 | 7,1 / 10,4 | 0 | 11,0 / 18,2 | 0,613 |

Deslocamento v6a × v5b: amazon/base **0,0 mm exato** (todas as prims);
ride/boner só cintura (p90 0,4 mm na união, máx 50/85 mm nos fragmentos).
Restam >20 mm sobretudo pares sem target ride (`hip_ass` ×
`torso_x_hip_ass`, med 33 mm, 1 par) e outliers — fechar exigiria target novo
em meshes torso/hip_ass, decisão fora desta frente.

## Render e portão max_local (04_render/05_folha)
66 renders Godot 4.7.2 (v5b/v6a/v6b × 4 poses; sem roupa front/side, com saia
hip_front/hip_side/hip_back34, DIAG ride), só em janela livre (guarda
load1<8 ×2, nice; import estourou 3× sob contenção das frentes prioritárias
e só passou pós-reinício — registrado em `logs/fila.log`).
- Sem roupa v5b×v6a e v5b×v6b: `max_local` **0,0 em 16/16** — corpo intocado.
- v6a com saia amazon/base: `max_local` **0,0 exato**; ride hip_front 0,353 /
  hip_side 0,501 / hip_back34 0,510 (cintura muda onde o driver manda).
- v6b com saia: saturado 0,839 em ride/boner/amazon — pesos mexem tudo.

## Folhas olhadas (visual, eu olhei — detalhe em out/julgamento.md)
Sem roupa idêntico; v6a amazon/base idêntica à v5b; ride/boner painéis da
cintura mais juntos atrás/lado, sem farpa nova. **Buraco de pele central
persiste** no hip_side ride/boner nas 3 variantes (menor na v6a, não
fechado) e longe do V30 (f_020/f_025/f_077 sem equivalente direto declarado;
base sem equivalente). v6b dobra painel de novo, não melhor.

## Veredito
Checkpoint commitável (NÃO commitado/integrado, dose/D2 não decididos): v6a
fecha a fenda de cintura medida entre fragmentos `hip_ride` (pares >20 mm
−64% no ride) preservando v5b baixo, base, amazon e corpo exatamente, sem
membrana. Não fecha o buraco central visível nem aproxima do V30; próximo
passo sugerido (não feito): target ride nos fragmentos torso/hip_ass ou
atacar corpo atravessando painel. Lucas/PC/S25 portão final.

## Aprendizado
- A saia é um mosaico de fragmentos classificados por região de driver;
  corretivo só na prim principal abre a cintura contra os fragmentos
  delta-zero. Pares de fronteira da união (não só prim principal) são a
  métrica certa para buraco de cintura.
- `pgrep Godot` conta wrappers parados na fila (30 com load 3) — guarda de
  janela livre tem de ser por carga, não por contagem de processos.
- Sem `.import` o render falha (loader GLB ausente): import é etapa que
  morre de fome sob contenção a nice alto; retry + timeout longo + cache
  parcial no disco salvam a retomada pós-reinício.

## Hashes integrais
- `out/v6a.glb` `e0923ecbe5e05d2bed9ab7c9f24ba47dbfc52259c8e10785136d1122654a5e00`
- `out/v6b.glb` `62377b471a03563de90bf4a8d594d45ae02d98d11ea4c1bca355abe82ba5a9d9`
- `folhas/folha_complemento_saia_v5b_v6_v30.png` `1eaaf913c32c67333b558b0b326f843edc202ee86f100dcf5db916f54ac64804`
- `folhas/folha_semroupa_v5b_v6.png` `6891201fa475e62d9455ce43918e64c8ad00103cb5ad79c246d5a1d4bbf1e5a5`
- `folhas/folha_diag_saia_v6_v30.png` `f4017a4fa4fb5e49896248ef3eba38830758ca1d0fc63e73fc0bab654bba56dd`
- Demais arquivos em `MANIFESTO_SHA256.txt`. Entrega inclui `BRIEF.json`,
  `front.json`, `checkpoint.json`, `DONE` e plano final (todas as etapas skip
  por hash após o mark do relatório).
