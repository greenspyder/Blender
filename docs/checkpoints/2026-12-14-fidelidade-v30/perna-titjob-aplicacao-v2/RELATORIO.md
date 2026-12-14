# RELATORIO — perna titjob aplicação v2 / P4 (2026-12-14)

Estado: **scratch, não integrado, sem commit/push/fetch/clone, sem dose
presumida.** Nasceu pelo checkpoint kit v3 (gerador identidade-origem,
`--validar . --estrito` ok, plan/run; etapas 01–04 executadas, manuais
05/06 por este relatório — checkpoint.json/DONE nunca editados à mão).
Base verificada pinada em out/fontes.json: aplicação P0–P2 RELATORIO
`e6b920409a4671626647fd303a5140a0c35f32e480485dbc827b528eb9978638`,
folha `0c6e3aa7bbabf08f026bac0081015a04574f147d8e4243d0f1d9e472360c78c5`
(olhada), GLB `92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b`,
MANIFESTO `4ae9216f6f4685d3f3cff15363eb7235f6bd22e8760b9add430474bf63149782`
(17/17 conferido aqui). Prioridade paralela pior (virilha 4,654/p99
1,878) **não empilhada**. P3 eixo/costura em curso em
`perna-titjob-v2-2026-12-14` (sem RELATORIO no disco ao fechar esta
frente) — coordenar por hash antes de fundir. H16 perfeito estacionado,
bico pré-tL e vestido preservados (disp peito 0,0 mm).

Cláusula: “Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.”
Hide só `dress_001*`+`panties_001*` (probe hidden_n=11), nunca
`body_010*` normativo; nenhum DIAG nesta entrega.

## Sonda (onde morava o p99)
Máscara normativa = dominante original V20 (a mesma da aplicação; com
dominante novo o p99 leria 1,645 — não usado). Arestas da perna >1,65:
163, concentradas na coxa alta/virilha (y rest 0,90–1,00); joelho p99
1,388/max 2,043, canela p99 1,451/max 2,043 seguravam o percentil.
Ou seja: AUX-knee sozinho não resolve a cauda da coxa, mas fecha o
portão da perna pela melhora real joelho/canela — declarado abaixo.

## O que foi aplicado (build.py sobre o GLB P0+P1+P2)
- **P4 AUX-knee alargado**: transferência autorada de peso coxa/canela
  → AUX-knee.L/R, perfil peak 0,35 em y rest 0,55–0,78 com fade suave
  (receita pedia 0,60–0,72; faixa estendida medida), top-4 só na
  máscara (828 verts). Sem suavização de pesos.
- **Rótula**: morph novo `protoPerna_rotula`, bulge frontal 6 mm
  gaussiano (σ 45 mm) nos centros patelares rest medidos; render
  rotula=1 e rotula=0 para dose do Lucas.
- **Corretivo de coxa único autorado**: morph novo `protoPerna_legfix`
  (corrective-smooth posado bakado, máscara coxa alta fora da linha
  média |x| 0,025–0,21, y 0,82–1,04, cap 8 mm, fairing do delta) em
  **dose 0**, com variante legdose=1 renderizada. Na ref-original
  melhora (perna max 3,035→2,871, virilha max 2,579→2,479, p99
  1,648→1,646); na ref-gate (que inclui o morph no denominador)
  piora (p99 1,658, max 3,307) porque o corretivo contrai a aresta
  também no rest — as duas métricas em out/metricas.json, decisão do
  Lucas.
- Descartados medidos: AUX-hip alargado DIAG (virilha max 4,64, perna
  p99 2,089); AUX-knee peak 0,45 (p99 1,665, top-4/canela pioram);
  peak 0,30 e cap 0,15 (p99 1,6503, não fecha); legfix ingênuo com
  centro da virilha (max 3,79+); P0 re-blend (p99 1,670–1,737).

## Números (max_local p99/max, stack0; out/metricas.json)
| variante | virilha | perna | coxa | joelho | canela |
|---|---|---|---|---|---|
| base P0+P1+P2 | 2,146/2,579 | 1,656/3,035 | 1,931/3,035 | 1,388/2,043 | 1,451/2,043 |
| **P4 rotula1 legfix0 (gate)** | **2,146/2,579** | **1,648/3,035** | 1,931/3,035 | **1,302/1,422** | 1,451/1,535 |
| P4 idem ref-original | 2,146/2,579 | 1,648/3,035 | 1,931/3,035 | 1,302/1,423 | 1,451/1,535 |
| P4+legfix1 ref-original | 2,127/2,479 | 1,646/2,871 | 1,915/2,871 | 1,302/1,423 | 1,451/1,535 |
| P4 stack0,5 / stack1 | 2,164/5,893 · 2,161/2,889 | 1,666 · 1,701 | — | 1,300/1,424 · 1,295/1,420 | — |

Portões: **perna p99 1,648 ≤1,65 ✓** (gate e ref-original; margem
0,002, declarada — não é folga), virilha max 2,579 <3 ✓, nenhuma
aresta da perna >6 ✓ (max 3,035), peito disp 0 ✓. Disp vs base:
perna p95 6,6 mm, máscara AUX p95 26,5 mm, máx 37,3 mm atrás do joelho
(y rest 0,54–0,60, canela) — no perfil lê massa recolhida, sem rasgo.
Largura da perna inalterada 1,163 m (pose é P3). Dose da pilha
continua do Lucas: stack0 recomendado (stack0,5 max 5,893).

## Print (Godot real, reimport conferido por mtime, 1 Godot/projeto)
36 renders (B_base/B_p4/B_p4rot0/B_p4leg × 9 vistas), 0 SCRIPT ERROR,
guard /proc exe+cwd, janela aguardada sob contenção (~10 Godots).
Folhas V30 lado a lado + perfil/groin/zoom: **V30 f080 sem equivalente
direto de perna inteira** (close de peito), declarado na folha.
Julgamento olhado em out/julgamento.md: joelho mais definido/redondo,
perfil sem quebra, virilha e rosto idênticos; continuam pose
larga/sapo, canela fina/pés virados, centro da virilha fundido, linha
rosa na coxa, braços atrás do tronco. Círculo preto da barriga não
aparece nestes prints — frente própria, não declarar resolvido.

## Decisão do Lucas / limites
1. Dose rótula (0 vs 1; diferença sutil no print) e dose legfix
   (0 vs 1; ganho numérico ref-original, custo na ref-gate).
2. Dose da pilha legstack (recomendo 0) segue aberta da aplicação.
3. Cauda da coxa alta (p99 1,931/max 3,035) não foi resolvida por P4;
   fechar de vez pede corretivo/topologia de coxa-virilha ou a fusão
   com P3 — não mais suavização. Margem do p99 é 0,002: qualquer
   fusão (P3) precisa re-medir antes de declarar portão fechado.
4. Métrica Python usa pose AUX do dict depoisO1; no Godot o
   aux_driver recalcula o AUX — print confere visualmente, número é
   do harness. Lucas/PC/S25 é o portão final.

## Aprendizado durável
O p99 da perna morava no joelho/canela, não onde as arestas piores
estão (coxa alta): percentil e cauda são defeitos diferentes e pedem
frentes diferentes. Helper AUX tem dose ótima estreita (peak 0,35
fecha, 0,45 reabre pelo top-4) e AUX-hip não é intercambiável com
AUX-knee (transform longe demais da coxa posada). Corretivo que contrai
é penalizado pela ref-gate que o inclui no denominador — reportar
sempre gate + ref-original.

## Hashes integrais (saídas; manifesto confere)
```
8d972aa7e6955973c8c84b2380aad5419da64edb9a1b509f70f4d9d031feb9f8  BRIEF.json
1cfcbdfc78d17d67b244b4f931408ca4396610b042f8cbbca00b7ce17f4fd463  front.json
a6ba38cd8ecc5ffd5a9fcc28c6ba744e9dac3513a9b34f1c8b1d8ed9d311bdd2  REFERENCIAS.md
125aa54e5e4279b1ce03ab1ca48a8125a9771b87e429207aae2f35de315bf99e  build.py
adcf640d03fdb833936d6a2530f12f9c88415207e3160c736a290fe8eb3e6905  run_godot.sh
2b54df5274c93881fc93a1a17ea73b906946eabc3e494614516aeadc705866c4  make_sheets.py
85f3f28cb5fbb8216d807908f2f4929d296de9f6b68e264ae5cde1d983581ccf  scripts/passo_fontes.py
5562b2572fbc5ed0ac7b91441ff05573fbb812090931dc5896704af9dee80621  out/fontes.json
8839409f8e04807cc3ec0e2d7d050e741faee49efb43d305aa9022be1fbba439  out/metricas.json
2c1e35a565ae15df378000ba893c4c91d84103878113dbb20473d5412b3d19cf  out/julgamento.md
02add5e887729149a85982cf71c7f36b650a2f4adb3468d91831a40f56fceda7  proj/cage_perna_p4.glb
6793fcd894b5b8dede4884d65905c309ae07fb658c9b6949912d03bcc28a23a4  sheets/folha_v30_perna_p4.png
c03da90d364d3ce9b173e5923a8bb13dee8738bbdb17e76d0a7603fb1188ea5a  sheets/folha_perfil_joelho_p4.png
32c3ab1e07d4ed7d4bd360a8567185d76d7e5efe322fb50a33172cf7dc44035f  sheets/folha_zoom_pernas_p4.png
775cf06fce0d83c43d98e99b1843c0913d72aed6e8fd6c674470225a11f113ee  renders/B_p4_front.png
da2c0c9c3615f078a63e4cc94c56a421afe72293bcccf35743f0b8673b3de120  renders/B_p4_groin.png
```
RELATORIO.md/MANIFESTO.sha256: hash no manifesto (`sha256sum -c`).
Plano final do checkpoint no relato ao pai.
