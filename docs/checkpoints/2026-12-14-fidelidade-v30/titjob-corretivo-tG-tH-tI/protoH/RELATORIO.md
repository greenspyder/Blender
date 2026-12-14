# Titjob protótipo H — mãos cupando lateral-inferior, cap/bico legível, coxa menor, volume a/b/b2/c (2026-12-14)
Scratch novo `~/workspace/scratch/titjob-protoH-2026-12-14/` sobre o G, sem
commit/push/integração, `proj-hibana`/protegidos intocados. Base G conferida:
`RELATORIO_G_ref.md` sha256 `5599a39c348d632e072695b0150db4dee627229308e37f1140810f14e0c7e49c`,
folha V30 `63f3e1e6152afca81868548de404f64a0a7577698efae8bcda6309ccdea62ca9`,
vistas `e6395e679e9261cf9c55f470d6927f478ad4d8c9bcffc5520d254d6092fc093d`,
variantes `5c83aaac4055e111c0fa8a3e254c7f2bd029dbd6ed9b03e6951b46acf0ffc5ac`.
Hide normativo somente `dress_001*` + `panties_001*` (11 malhas), nunca
`body_010*`; casaco/mangas `body_*` continuam visíveis no sem-roupa (declarado,
defeito D2 conhecido). Godot 4.7.2 Xvfb/`opengl3`, 1 instância minha por vez
neste projeto após espera declarada (fila com 8–10 Godot alheios; nenhum
processo alheio morto, sem `pkill`).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
vídeo ou declarar sem equivalente direto; print isolado não basta; portão
`max_local`; Lucas/PC/S25 portão final. Scratch não é 0.1.
Equivalência V30 f080 = PARCIAL declarada (como F/G): mesmo close de torso;
vídeo tem mangas, peitos enormes com bico rosa definido e peça rosa grande
abaixo dos peitos; jogo sem roupa com casaco residual, peitos menores, peça
escura entre os peitos. Volume H é PROVISÓRIO em 4 variantes (a/b/b2/c), sem
decisão do Lucas. Mãos no rig são as dela, ligadas ao braço/manga (pele clara);
mãos dele POV flutuantes/escuras não existem nesta cena — aperto deliberado
segue com as mãos dela cupando os peitos e a peça no meio (declarado).

## O que mudou no H (só cópias scratch)
- Grip `proj/dicts/depoisH6c.json` sha256
  `bbc4c75784a92b9bde0e45f8b0e14f1711643932bc3c0589b10e4388bdd66d54`: sobre
  `depoisG11` — `hand_rot=(0,8,0)`, `thumb_rot=(0,18,0)` (oposição: ponta do
  polegar sai do centro p/ lateral-inferior), `trans=(0.004,-0.003,-0.003)`,
  `spread=-6`; lado R assimétrico `spread=-8`, `hand_rot=(8,0,8)`,
  `trans=(0,0.010,0.004)` (mão R era a agrupada/mais baixa). Busca em grade
  (`grid_h1` eixos, `grid_h2` 341 candidatos, `grid_h3` 347 com anti-fuga,
  `grid_h4` 248 + candidatos H6a–d) com penalidade de horizontalidade de
  polegar E dedos, pontas separadas, oclusão frontal, clip e contato com o
  peito. Rejeitados no olhar/número: H1 (dedos R horizontais agrupados),
  fuga p/ fora no `grid_h2` (contato 0, polegar x 0,14–0,17).
- Cap/bico: textura desenhada `skin_areola_H.png` sha256
  `7be6e1a872f3383481a88ec06a233059a8e4615740f72e41a3ec20ad80e85cc9`
  (1024², pele plana + aréola r21 mm com anel de borda, bico r9,5 mm com rim
  escuro e highlight, feather ~1,5 mm) no material `skin.001_H_areola`,
  `COLOR_0` branco (não multiplica), sampler CLAMP `33071` — a 1ª versão
  (r26, wrap repeat) repetia a aréola nas coxas (UV u>1) e lia alvo chapado;
  corrigida em `patch_texture_h.py`. Relevo `protoH_cap`: aréola +4,5 mm,
  bico +8 mm, sulco −2,2 mm na base do bico, borda +1,2 mm (sobre o cap C1
  do G). UV do bico medido: `(0.0585,0.7157)` e `(0.9415,0.7157)`,
  1u≈1000 mm, 1v≈668 mm.
- Coxa/virilha: morph `protoH_thigh2` sobre `protoG_thigh` — encolhe a seção
  ao redor do eixo do fêmur extra 16% proximal → 6% joelho, abre a medial
  6 mm, sulco inguinal −4 mm, suavizado no grafo. Sem rasgar (ver max_local).
- Volume: variantes a/b/c do G mantidas + refinada `protoH_breast_b2`
  (= média dos targets b/c, vol ~1,68) p/ o Lucas decidir entre b e c.
- Cage H `proj/cage.glb` sha256
  `427eee267a57992e62b39f3d84a1ad1cb38a48130f9ea5ebcd83b109199d3b47`
  (targets novos `protoH_cap`, `protoH_thigh2`, `protoH_breast_b2`).

## Medições (LBS sem AUX, mesmo método G×H; `metrics_h.py`)
- Dedos×peça H6c: dentro da elipse e<1,0: **0/920** (e<0,85: 0, deep 0);
  distância mínima 7,9 mm (G 3,1), p10 23,2 mm; contato peça (0,8–9 mm) **3**
  (G 34 — mãos cupam o peito, não a peça; declarado), contato peito
  (elipsoide) 167 (G 210), dentro do elipsoide 262 (G 292), oclusão frontal
  **25** (G 113).
- Polegares: ponta L x 0,046 → **0,080**, y 0,663 → 0,643; ponta R x −0,062 →
  **−0,093**, y 0,605 → 0,595 — fora do centro, laterais e baixas; segmento
  horizontal curto do centro sumiu no render. Pontas dos dedos: faixa em y
  L 46,3 → **60,2 mm**, R 27,5 → **61,0 mm** (separadas dos dois lados).
- Peito: frente z a 0,245 / b 0,252 / b2 0,255 / c 0,259; folga peito×peça
  mín a 1,2 / b 1,4 / **b2 0,3** / c 1,2 mm (b2 quase encosta — declarado).
- max_local: global **6,571** nas 4 variantes (G b 6,192 — custo do
  `protoH_cap`, declarado; p99 torso a 3,076 / b 3,109 / b2 3,127 / c 3,151);
  perna **4,935** (G 4,797 — custo do `protoH_thigh2`, declarado).
- Coxa: raio p95 da seção t=0,25: 121 → **110 mm**; t=0,5: 115 → **105 mm**
  (dois lados iguais) — ~9% menor, sem rasgar.
- Rosto: `renders/H7b_face.png` byte-idêntico ao `renders_G_ref/G11b_face.png`
  (sha256 `967239f53aaba95cc73bb641b681cceea4d3f3cd1e29530a02307a5bc96dd8f7`).
  Probe H7b: applied 931, hidden 11, driver 0,500/0,299/0,699 + protoD
  1,0/1,0 + protoE_wrap 1,0 + protoF_breast 0,0 + protoG_breast_b 1,0 +
  protoG_thigh 1,0 + protoH_cap 1,0 + protoH_thigh2 1,0 + protoH_breast_b2 0,0.
- Custo: +3 morph targets em `body.011` (10525 verts), +1 textura 1024²;
  renders 720×960, 7 vistas × 4 variantes (a/b/b2/c), ~2–2,5 min/run sob carga.

## Veredito visual (olhado: frontal, quarter, perfil, close grip, f080, rosto, virilha)
MELHOROU, sem fechar: (1) mãos — segmento horizontal central sumiu; dedos
separados/diagonais dos dois lados, polegares laterais/baixos atrás da linha
dos peitos; mas as palmas ainda ficam embaixo dos peitos, não cupam a lateral
de verdade (cupping lateral-inferior parcial), e a mão esquerda ainda lê
solta abaixo do peito. (2) Cap/bico — legível no frontal e no grip, com borda
desenhada; não é mais mancha difusa nem alvo chapado do F, mas ainda lê
adesivo rosa (saturação/borda duras demais vs V30) e o relevo só aparece
leve no perfil. (3) Coxas — ~9% menores e sulco de virilha legível, mas
continuam dominando o frontal (pose + proporção da malha). (4) Volume —
a/b/b2/c na folha p/ o Lucas; b2 é o meio-termo novo. NÃO está igual ao V30:
peitos menores, peça escura/estreita vs rosa grande do vídeo, casaco/mangas
presentes no sem-roupa normativo, mãos dela em vez das dele.
Folhas: `folha_v30_F_G_H.png`
`2943bdf5a9de1237c4f767ebf936aab536da341059583cfbc503c6c76b5402a9`,
`folha_F_G_H_vistas.png`
`1f3e550edbee8444b18a38811b5a65cf6d6c5bc845538eb62eedb391391e3bba`,
`folha_variantes_volume_H.png`
`1de8e874aa7cfbafbdd4045c2fb599814e501c1eb8dec9cbd0a4de3e53b46903`.
Manifesto integral em `MANIFESTO.sha256`.

## Pesquisa (citada)
- Mão: polegar ~90° fora do plano, oposição = flexão+adução+rotação no
  selar; palma com mounds tenar/hipotenar e oco central (cupping não é
  paddle plano); dedos em arco de nós — base do `thumb_rot` eixo y +
  separação diferencial: https://reformsculpt.com/blog/how-to-sculpt-hands
- Pose de dedos: curl/spread/thumb tuck como controles separados e grasp
  fechando sobre o objeto com colisão — base da busca com penalidades
  separadas: https://docs.blazeanimation.com/autopose/fingers/
- Cinemática de mão: dedos como cadeias de 3 elos em planos abduzidos,
  polegar em selar de 2 ângulos com roll acoplado (oposição real):
  https://robocn.dev/docs/hand-kinematics
- Godot 4: `COLOR` de vértice e `ALBEDO`/textura se multiplicam no material
  espacial — por isso `COLOR_0` branco + textura desenhada (cor por vértice
  sozinha era a mancha difusa do G):
  https://calculator-toolbox.com/apps/learn/shaders/godot-shaders/

## Aprendizado
1. Textura desenhada com borda resolve o bico onde cor por vértice não
   resolve (malha grossa), mas UV u>1 com wrap repeat carimba a aréola nas
   coxas — sampler CLAMP é obrigatório nesta malha; e r26/saturação alta
   volta a ler alvo: r21 + anel fino é o ponto atual, ainda adesivo.
2. `hand_rot` eixo y (+8°) é o eixo do cupping (gira os dedos p/ a lateral e
   derruba a oclusão 113→25); eixo z agrupa. Mão R assimétrica (subir
   10 mm + spread extra) destrava o lado agrupado sem fugir do peito.
3. Score sem anti-fuga faz a mão fugir do peito (contato 0); contato com
   elipsoide do peito + teto de |x| das pontas mantém o cupping honesto.
4. Corretivo de coxa empilhado (G+H) tira ~9% do raio sem rasgar
   (max_local perna 4,935), mas proporção frontal continua da pose/malha —
   definitivo é reconstrução.

## Próximo passo único
Lucas julgar nas folhas: variante de volume (a/b/b2/c), grip H6c e cap/bico;
se aprovar, integrar como corretivos da pose titjob (`protoH_cap` +
`protoH_thigh2` + variante escolhida + `depoisH6c` + textura, peso 0 fora da
pose). Mãos dele POV, cupping lateral real, coxas e bico definitivos ficam
p/ a reconstrução da malha. Lucas/PC/S25 = portão final. Nada anunciado
como pronto, sem commit/push/integração.
