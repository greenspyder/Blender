# Frente A corpo Hibana — scratch sobre 007fe92 (2026-12-15 22:28)

Sem commit/push, masculino não tocado. GLB antes extraído do objeto local
`007fe92` (`retomada-integracao-2026-12-15/repo`), sha256
`8a7332c5…` (= `suave60.glb` da frente nádega-facetas, conferido).
Entrega: `hibana_frente_a_v3.glb` sha256 `bea743cc…`, mesmo tamanho
(11.295.604 B). Reproduzir:
`python3 editar_corpo.py <antes_007fe92.glb> hibana_frente_a_v3.glb 35 120 0.35 0.010`
Render: `./render.sh hibana_frente_a_v3.glb final <8 poses> jogo,forma,vestida`
(harness malha-limpa, corretivos velhos desligados, GLB da wt restaurado
`4cb1194b…` ao fim). Folhas: `python3 folha.py`.

## Diagnóstico medido (antes)
- prim1 (casca torso): zmin posterior salta −0,120 (y1,10) → −0,060
  (y1,14) — degrau onde mora o rolo da cintura em flexão.
- Saltos de peso L1 nas arestas posteriores quadril/cintura incluindo
  `DEF-ass` (fora do conjunto da difusão antiga da dobra): prim0 629
  arestas >0,3 (máx 1,36); prim1 267 (máx 1,18).

## Variantes (lidas em folha zpost jogo+forma, Blender ao lado)
- **v1** (Taubin 80 + peso 60 + patch dose 1,0): prim1 colapsou
  (p95 12,6 mm) e patch virou mancha escura visível de trás em
  base/amazon. Descartada.
- **v2** (Taubin 35, prim1 ×0,45, peso 120, dose 0,35): mancha do
  patch persistiu — causa era copiar peso/posição gêmea para a prim
  do patch + pesos mediais, não a dose. Descartada.
- **v3** (= v2 + proteção medial nos pesos, patch/umbigo prims
  intocados, campo lombar +10 mm gaussiano y1,13 posterior): mancha
  sumiu, sem regressão visível nas 8 poses. **Entregue.**

Método v3: Taubin mascarado y0,80–1,24 posterior (x só 35% do
deslocamento — largura preservada), difusão de pesos incluindo
`DEF-ass`/`spine.002` na faixa (massa do conjunto preservada por
vértice), difusão de normais, dose extra patch/umbigo ≤0,66 mm sobre
o relevo autorado, roupa acompanha geometria+pesos. H16 deslocamento
0,00 mm; rosto/cabelo intocados.

## Diff medido (medicao.txt)
- Saltos peso >0,3: prim0 629→221, prim1 267→109; máx 1,36→0,84 /
  1,18→0,85.
- Larguras inalteradas (quadril 0,454; cintura prim1 y1,18 0,265 —
  aa270fe preservada). Profundidade posterior bandas −0,133→−0,132;
  lombar y1,14 −0,103→−0,094 (prim0).
- Deslocamento prim0 máx 10,7 mm (p99 6,3, campo lombar); prim1 máx
  19,6 mm em poucos vértices da casca esparsa (p99 10,2).

## Leitura das folhas finais (sem roupa de verdade; blow/boner/cum/
titjob SEM print Blender, declarado nas folhas)
- base/titjob: bandas contínuas, sulco presente, linha da dobra
  menos reta e cunha central menor que o antes; umbigo legível no
  zfrontal, patch discreto sem cratera.
- ride: rolo da cintura reduzido na luz forma, vinco do domo menor;
  pontinha lateral ainda presente, menor. Patch não julgável no
  zpost (câmera), discreto no zfrontal.
- amazon: rolo ainda legível (menor), bandas boas, patch discreto.
- boner: domo/prateleira posada segue sendo o defeito mais forte —
  difusão de peso/geometria rest não fecha a silhueta em flexão.
- ass: prateleira sob a massa segue; sem piora.
- blow/cum: câmera zpost não enquadra a pelve (pré-existente);
  posterior/perfil sem regressão.
- Vestida: sem clipping novo vs antes (manchas de pele no vestido
  ride/boner já existiam).

Honesto: ganho visível é modesto (base/ride forma), não fecha
rolo/domo/prateleira. Próxima alavanca provável: corretivo posado
(pose-space) ou redistribuição ass↔thigh por pose — fora desta
frente scratch rest. 0.1 aberto, S25 não provado, julgamento de
Lucas nas folhas `folha_final_*.png`.

Nota de disco: quota do workspace estourou ao criar o scratch;
liberados 244 MB apagando caches `.godot` regeneráveis de
`prova-v1-hibana-2026-12-15/wt` e `retomada-silhueta-base-2026-12-15/repo`.
