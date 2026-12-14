# Titjob protótipo I — mãos dele POV escuras cupando lateral, mãos dela na haste, cap gradiente, coxa menor, volume a/b/b2/c (2026-12-14)
Scratch novo `~/workspace/scratch/titjob-protoI-2026-12-14/` sobre o H, sem
commit/push/integração, `proj-hibana`/protegidos intocados (a malha masculina
foi só lida). Base H conferida: `RELATORIO.md` sha256
`8928f8d61554a06f80aa5bf2bdf48c7b9d3705a06accd1d08b3d048e19425306`, folha V30
`2943bdf5a9de1237c4f767ebf936aab536da341059583cfbc503c6c76b5402a9`, vistas
`1f3e550edbee8444b18a38811b5a65cf6d6c5bc845538eb62eedb391391e3bba`, variantes
`1de8e874aa7cfbafbdd4045c2fb599814e501c1eb8dec9cbd0a4de3e53b46903`, manifesto
`a3ed74a4d6eb84212cc1a530add57eed5c4b56de31fe0136a1c69dd041a5a1ce` (hash do
`MANIFESTO.sha256` do H, conferido na cópia como `MANIFESTO_H_ref.sha256`).
Hide normativo somente nós `dress_001*` + `panties_001*` (malhas
`dress.001*`/`panties.001*`, 11 malhas), nunca `body.010*`/`body_010*`;
casaco/mangas `body_*` continuam visíveis no sem-roupa (declarado, defeito
conhecido). Godot 4.7.2 Xvfb/`opengl3`, 1 instância minha por vez neste
projeto (conferido em `/proc`; nenhum processo alheio morto, sem `pkill`).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Equivalência V30 f080 = PARCIAL declarada (como F/G/H): mesmo close de torso;
vídeo tem mangas, peitos enormes com bico rosa definido e peça rosa grande
abaixo dos peitos; jogo sem roupa com casaco residual, peitos menores, peça
escura entre os peitos. Versão segue 0.0.10; scratch não é 0.1. Volume I é
PROVISÓRIO em 4 variantes (a/b/b2/c), sem decisão do Lucas — ele julga
variante, grip dela, cupping dele e cap sem presumir aprovação.

## O que mudou no I (só cópias scratch)
- Mãos dele POV (`build_hands_i.py`, `proj/hands_pov.glb` sha256
  `f53ebeaf4d4f186b3b451e26ff78832a2b40317e985a5a3bf7a77fc7e384b459`): mão +
  stub de antebraço extraídos da malha masculina existente do projeto
  (geometria real dele, não mão procedural nova), grip fechado por rotação
  dos dedos ao redor das bases (curl 1,15, polegar oposição 0,55), material
  escuro `skin_dele_escura`, posicionadas cupando a lateral-inferior dos
  peitos (palma ±0,132/0,672/0,236, dedos p/ cima/trás/medial) com
  antebraços vindos da câmera (POV flutuante, correto p/ o parceiro).
  12.441 verts / 18.704 tris. Iterações rejeitadas no olhar: I1 (palma atrás
  demais, só pontas apareciam) e I5 (palma chapada, dedos retos).
- Squeeze deliberado (`protoI_squeeze` em `build_i.py`): indentação lateral
  11 mm onde a palma dele cuppa + lift 5 mm, volume deslocado incha
  medial/frontal +6,5 mm e fecha o cleavage −4 mm (preservação de volume,
  não murchar), dobra inferior sobe 4 mm.
- Mãos dela na haste (`proj/dicts/depoisI1.json` sha256
  `cab81012449253eced9338b39e3bd11aae4b405dde4dadbd036c4b5b7add18ed`): sobre
  `depoisH6c` — `fore_rot=(-6,0,0)`, `hand_rot=(-10,0,16)`, `fc=0,9` (busca
  em grade `search_i.py`, 576 candidatos + eixos; alternativa `depoisI2`
  renderizada p/ comparação). A mão dela continua a própria, ligada ao
  braço/manga, nunca flutuante.
- Cap gradiente (`skin_areola_I.png` sha256
  `d94ba1919415f97a7d5f7f5beea4ca854181d9cc6033b1ba907af88506366176`,
  `patch_texture_i.py`): sem anel desenhado, feather radial largo
  (aréola r21, bico r9,5), mottling sutil, fade p/ pele nas bordas UV p/ o
  sampler CLAMP `33071` não borrar rosa nas coxas; `COLOR_0` branco mantido.
  I1 do cap leu difuso demais e foi reforçado 2× (declarado).
- Coxa (`protoI_thigh3`): encolhe a seção extra 10% proximal → 4% joelho
  sobre G+H, abre medial 4 mm, sulco inguinal −3 mm, suavizado no grafo.
- Cage I `proj/cage.glb` sha256
  `c6dfb91bb32897014c2f4796976de82af111d2bd03a596e3f2528381793e5dec`
  (targets novos `protoI_squeeze`, `protoI_thigh3`).

## Medições (LBS sem AUX, mesmo método H×I; `metrics_i.py`)
- Dedos dela×peça I1: dentro da elipse e<1,0: **0/920** (deep 0); distância
  mínima 2,0 mm (H 7,9), contato peça (0,8–9 mm) **18** (H 3 — agora ela
  segura a haste), oclusão frontal 44 (H 25, dedos na frente da haste =
  grip, declarado), contato peito 139 (H 167), dentro do elipsoide 152
  (H 262). Alternativa I2: contato 6, oclusão 24, clip 0.
- Mãos dele×peito (elipsoide aprox): contato (e 0,92–1,18) ~980 verts/lado,
  dentro (e<0,8) 307/lado (a indentação do squeeze recua a superfície real;
  o elipsoide superestima penetração — declarado), distância mínima frontal
  ao bico 62 mm (não cobre o bico).
- Peito: frente z a 0,249 / b 0,256 / b2 0,259 / c 0,262; folga peito×peça
  mín a 0,9 / b 0,6 / b2 0,8 / c 0,7 mm.
- max_local: global **6,621** nas 4 variantes (H 6,571 — custo do
  `protoI_squeeze`, declarado; p99 torso a 3,074 / b 3,108 / b2 3,138 /
  c 3,162); perna **5,016** (H 4,935 — custo do `protoI_thigh3`, declarado).
- Coxa: raio p95 da seção t=0,25: 110 → **104 mm**; t=0,5: 105 → **98 mm**
  (dois lados iguais) — ~6% menor sobre o H, sem rasgar.
- Rosto: `renders/I6b2_face.png` byte-idêntico ao `renders/H7b_face.png`
  (sha256 `967239f53aaba95cc73bb641b681cceea4d3f3cd1e29530a02307a5bc96dd8f7`).
  Probe I6b2: applied 931, hidden 11, driver 0,480/0,285/0,666 + protoD
  1,0/1,0 + protoE_wrap 1,0 + protoF_breast 0,0 + protoH_breast_b2 1,0 +
  protoG_thigh 1,0 + protoH_cap 1,0 + protoH_thigh2 1,0 + protoI_squeeze 1,0
  + protoI_thigh3 1,0.
- Custo: +2 morph targets em `body.011`, +1 GLB de mãos (12,4k verts),
  textura 1024² substituída; renders 720×960, 7 vistas × (b2 I1 + b2 I2 +
  a/b/c).

## Veredito visual (olhado: frontal, quarter, perfil, close grip, f080, rosto, virilha)
MELHOROU, sem fechar: (1) mãos dele — agora existem, escuras, POV, cupando
a lateral-inferior com dedos visíveis sobre a lateral do peito e antebraços
vindo da câmera; mas a palma ainda lê chapada/paddle, os polegares somem
embaixo e no quarter/perfil os stubs de antebraço cortam no ar (POV
declarado, mas o corte é visível fora do frontal). (2) Mãos dela — desceram
p/ a haste e a mão da direita da tela envolve a base; a da esquerda ainda
fica espalhada abaixo da peça, não lê grip fechado. (3) Cap — menos adesivo
que o H (sem anel duro, gradiente macio), mas ainda lê mancha rosa vs o
bico definido do V30. (4) Coxas — menores no número e no frontal, mas
continuam dominando (pose + proporção da malha). (5) Squeeze — cleavage e
frente sobem, indentação lateral lê leve atrás dos dedos dele. NÃO está
igual ao V30: peitos menores, peça escura/estreita vs rosa grande do vídeo,
casaco/mangas presentes no sem-roupa normativo.
Folhas: `folha_v30_H_I.png`
`ef45a4c2275fb732ad8ffa1ca89aefb6816f9571c4bea386996d8c132ca3df48`,
`folha_H_I_vistas.png`
`69b859594071c455cd57e75f230aeb36cc75c0b72c43242051c1b92f1af17909`,
`folha_variantes_volume_I.png`
`a52e49271dd16fc99c5b9bc9cf86df85142f5979b54835b1e426ae9d8d8ab4de`.
Manifesto integral em `MANIFESTO.sha256`.

## Pesquisa (citada)
- Cupping: a palma é um conjunto de arcos (transverso proximal fixo, distal
  móvel que aprofunda ao fechar os dedos, longitudinais por raio); tenar e
  hipotenar cupam a palma e o polegar opõe — base do frame palma/dedos e do
  curl progressivo: https://fremma.tech/notes/functional-anatomy-of-the-hand
- Grip: power grip = dedos flexionados ao redor do objeto com polegar de
  contrapressão; oposição combina flexão+abdução+rotação no selar — base do
  grip fechado dele e do contato dela na haste:
  https://fremma.tech/notes/hand-grip
- Squeeze com preservação de volume: compressão achata onde o contato
  pressiona e um anel de volume flui ao redor / infla o resto — base da
  indentação lateral + bulge medial do `protoI_squeeze`:
  http://superhivemarket.com/products/squishyfx?search_id=50752267
- Godot 4 ArrayMesh/materiais de superfície p/ a malha estática das mãos:
  https://docs.godotengine.org/en/4.0/tutorials/3d/procedural_geometry/arraymesh.html

## Aprendizado
1. Mão dele atrás do plano frontal some (I1: só pontas); cupping legível em
   POV pede palma na lateral-inferior VISÍVEL (z frontal), dedos enrolando
   p/ cima/trás e antebraço vindo da câmera — contato real atrás não lê.
2. Cache de import do Godot segura GLB/textura velhos: sem apagar
   `.godot/imported/hands_pov*`+`cage.glb*` e reimportar, o render repete o
   anterior byte a byte (I4 = I1) — conferir sha do render a cada iteração.
3. Gradiente macio demais apaga o bico (I1 do cap); o ponto atual é meio
   caminho entre o adesivo do H e a mancha difusa — Lucas julga na folha.
4. Corretivo de coxa empilhado (G+H+I) tira ~15% do raio original sem
   rasgar (max_local perna 5,016), mas a dominância frontal é da pose/malha
   — definitivo é reconstrução.

## Próximo passo único
Lucas julgar nas folhas: variante de volume (a/b/b2/c), cupping dele, grip
dela (I1 vs I2) e cap; se aprovar, integrar como corretivos da pose titjob
(`protoI_squeeze` + `protoI_thigh3` + variante escolhida + `depoisI1` +
textura + mãos dele POV, peso 0 fora da pose). Palma dele com arco real,
polegares, grip esquerdo dela e coxas definitivas ficam p/ a reconstrução
da malha. Lucas/PC/S25 = portão final. Nada anunciado como pronto, sem
commit/push/integração.
