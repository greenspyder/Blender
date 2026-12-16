# Malha fonte limpa Hibana v0 — folha base + 8 poses (2026-12-15 noite)

Base `rose/menu-v2=ce3b786` (remoto confirmado ls-remote). Scratch apenas,
nenhum commit ainda: a v0 é forma fonte pura, sem H16/rosto texturizado/
hair_back — commitar como GLB do jogo agora regrediria seios/rosto/cabelo.
Commit pequeno só quando a camada seguinte (H16+rosto+cabelo) fechar na folha.

## O que foi feito
- Export determinístico da fonte `hibana_base.blend` (sha `7ae57bdd…` intacta):
  `export/export_limpo.py` → `export/hibana_limpa.glb` 8.896.256 B,
  sha256 `65dcf9e8287e6d86d6880f2a606246b200791c5c5a0ee6c841bfe08e486cb93e`
  (2 execuções, mesmo sha). Sem COLOR_0, sem corretivos, sem patch H16,
  pesos da fonte top-4 renormalizados, 927 juntas mesma ordem/nomes/globais
  do GLB atual (diff 0,0), escala [1,1,1] 927/927.
- Achado: forma autorada por objeto — corpo/roupa em REST, cabeça/cabelo na
  pose frame 2 (escala head ≈1,9 + Lattice). Reproduzido exatamente.
- Bake textura inviável (ShaderToRGB/Eevee, UV degenerada) → cor plana
  medida do nó RGB, idêntica ao baseColorFactor atual em 18/23 materiais.
- Harness `harness/render.sh`: worktree sparse ce3b786, troca GLB só na wt,
  5 chamadas de corretivo desligadas (grep prova: nenhum aplicou), cola
  ORG=DEF mantida, sem roupa de verdade, jogo+forma.

## Folhas lidas (quadro inteiro)
- `harness/folha_limpa_base_blender-jogo-forma.png` — Blender Eevee | limpa
  jogo | limpa forma, posterior/perfil/três-quartos/frontal/zpost.
- `folha_limpa_zpost8_jogo.png`, `folha_limpa_posterior8_jogo.png` — 8 poses.
- Controle: `harness/folha_controle-ce3b786-semcorretivo_...png` (atual sem
  corretivo = saia derretida continua; logo a saia era a casca velha).

## Leitura honesta
**A saia derretida sumiu na base/amazon/titjob/ass.** Base posterior: duas
massas lisas, sulco raso, sem cunha clara, sem fundo quadrado, sem painel
de coxa; perfil nádega redonda projetada; três-quartos contínua. É a forma
da fonte, muito mais perto da coluna Blender que o ce3b786.

Defeitos nomeados, sem dourar:
- Nádega limpa é **menor/mais magra** que a silhueta Blender/V30 (quadril e
  coxa estreitos, cintura com faixa horizontal de sombreamento) — forma
  fonte pura ainda não é "bem redondinha igual às referências"; volume é
  camada seguinte medida, não corretivo derretendo.
- `ride`/`boner` em flexão: massa abre em babado lateral pontudo (dobra
  nádega×coxa sem reparo de pesos da dobra) — próximo defeito nº 1.
- Seios pequenos/achatados (sem H16, por desenho da v0), bico cor da fonte.
- Rosto sem textura emit (olhos ciano planos, sem íris/blush), cabelo atrás
  ausente (`hair.back.001` não existe na fonte base), calcinha ausente,
  morphs de roupa ausentes.
- `blow` posterior cabelo cobre; `cum` touca de cabelo; braços finos.
- Blender base f2 braços abertos/câmera não equivalente; V30 sem
  equivalente direto nestas câmeras (declarado).

## Próxima camada (nesta ordem, folha por camada)
1. H16 seios (forma julgada perfeita) + rosto emit + hair_back — re-derivar
   medido sobre a limpa.
2. Reparo pesos da dobra (script fechar_buracos reaplicado) p/ babado
   ride/boner.
3. Volume quadril/nádega medido contra Blender/V30 se Lucas julgar magra.
Só então commit pequeno do GLB + desligar corretivos velhos no jogo, render
antes do push. S25 não provado; 0.1 aberto, julgamento de Lucas na folha.

## v2 (camada1 + dobra) — renderizada e lida
- camada1/hibana_limpa_v1.glb sha 1efeb596…: H16 patch julgado assentado na
  limpa (borda máx 0,07mm), rosto emit UV transplantada por canto (diff 0,0),
  hair_back reconstruído espelhado pesos rígidos spine.006. 34/34 checks.
- dobra/reparar_dobra.py sobre v1 → hibana_limpa_v2.glb sha 4cb1194b…:
  só JOINTS/WEIGHTS (degraus >0,12 na dobra 588→40, p95 0,413→0,119).
- Folhas: folha_v2_base_small.png (Blender|atual ce3b786|v2 jogo|v2 forma),
  folha_v2_zpost8_jogo.png, folha_v2_frontal8_jogo.png. Sem script error,
  corretivos OFF provado.
- Leitura: seios H16 de volta (perfil/frontal), rosto com olhos, cabelo
  atrás lê cabelo; base/amazon/titjob/ass nádega lisa redonda sem saia.
  Babado ride/boner PERSISTE apesar do reparo (numérica melhorou, imagem
  não fechou — suspeito borda máscara/sulco, não mais difusão). Nádega
  ainda menor que Blender/V30; faixa cintura; blow cabelo cobre posterior.
- Commit do GLB no jogo aguardando julgamento de Lucas nesta folha v2
  (troca + desligar 5 corretivos em pose_stage.gd, diff já provado na wt).
