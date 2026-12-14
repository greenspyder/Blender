# Titjob protótipo U — densidade patch bico/aréola + vale (2026-12-14)
Scratch `~/workspace/scratch/titjob-protoU-2026-12-14/` sobre o T, sem
commit/push/integração/decidir udose/vdose/bdose/npdose/thdose/ndose/
sdose/rdose/mãos/qdose/thighslim/groinread/grointopo/grip/volume/D2
(checkpoint commitável p/ o pai; commits pequenos frequentes
autorizados pelo Lucas, não comitei sozinha), protegidos/proj-hibana
intocados. Base T conferida: `RELATORIO_T.md` sha256
`d8f9471fa6aa4d83541e02f143b9503273ddd690bf4d45c1dd5b21216a5a2a17`,
folha `folha_v30_S_T.png`
`cb8511a3c79cca97ab8e3d1e14283b2a2f05532eb8941fa81f9b232a6fb80794`,
`base_cage_T20.glb` (= `proj/cage_T20.glb` do T, movido p/ fora do
proj p/ o import não reimportar a base)
`d8ffe5e75639526f017b03959ad9531125f5489696bd7dc1eb4c0a52a0dbeee6`,
mãos Q10 `4325ec61c8100f9a68e1107827c4089b0a278cd936a9d551c03540f4bb2ae66c`.
Hide normativo somente nós `dress_001*` + `panties_001*` (hidden 11
conferido nos probes U, applied 931, `body_010*` visível), nunca
`body_010*`; casaco/mangas `body_*` continuam visíveis no sem-roupa
(residual declarado). DIAG separado: tag `UDIAG`/`folha_DIAG_U.png`
esconde também `body_010*` (hidden 21), rotulado DIAG, nunca normativo.
Godot 4.7.2 Xvfb/`opengl3`, 1 instância minha por vez neste projeto
(guard por `/proc` exe+cwd em `run_u.sh`; nenhum processo alheio morto,
sem `pkill`). Import: 2× OOM (exit 137) no proj cheio com muitas
frentes importando ao mesmo tempo; resolvido com import headless em
`import_proj/` mínimo (só os 3 GLBs, exit 0) e cópia de
`.godot/imported/`+`.import` p/ `proj/` — textura sem s3tc nesse
import (rosto lê igual, hash difere do T, declarado abaixo). 8 tags ×
8 vistas = 64 renders novos 720×960, todos exit 0/script_err 0
(Uud0vd0, U10b2, Uud06, Uud14, Uvd0, Uvd06, Uvd14, UDIAG), mais os do
T copiados como "antes".
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Equivalência V30 f080 = PARCIAL declarada (como F–T): mesmo close de
torso; vídeo tem mangas, peitos enormes com aréola rosa grande e bico
lateral-baixo desenhado na borda, peça rosa grande abaixo dos peitos;
jogo sem roupa com casaco residual, peito grande do T preservado, bico
lateral-baixo com mound/sulco leves sobre o blob, peça escura entre os
peitos com vale menos fundo. Perfil/chestprof = SEM equivalente direto
no V30 (declarado nas folhas). Versão segue 0.0.10 rumo 0.1, não 0.2;
scratch não é 0.1. udose/vdose PROVISÓRIOS (variantes renderizadas,
sem decisão do Lucas); bdose1/npdose1/thdose1 do T mantidos só como
base candidata, sem decidir bdose/npdose/thdose/ndose/sdose/rdose/
mãos/qdose/thigh/groin/grip/volume/D2. Forma estática apertada mantida
(não despremer; repouso/gravidade é física 0.2). Pele dele NÃO
clareada. Peça intocada. Pose larga intocada.

## O que mudou no U (só cópias scratch)
- Densidade do patch (o teto do T): `body.011` subdividido por split
  conforme de arestas (padrões 1/2/3 arestas, sem cracks), 3 níveis
  graduados por distância ao bico no posed T (raios 68/52/38 mm).
  Atributos (pos/normal/UV/cor) e os 48 morphs interpolados no ponto
  médio; joints/weights fundidos top-4 renormalizados. 10.636→12.154
  verts, 20.980→24.016 tris. No bico: 1→21/22 verts a <10 mm,
  2→96/87 a <20 mm; aresta mediana perto do bico ~30→4,0/5,0 mm.
  Sem udose/vdose a forma é a do T (interpolação linear; posed GLB ×
  interpolado: mediana 0, p99 0,84 mm, máx 6,1 mm em verts de braço
  dela perto do underside — declarado). Compactação do GLB: accessors/
  bufferViews órfãos acumulados das gerações removidos (47→23 MB;
  a base T já carregava órfãos).
- Malha `proj/cage_U20.glb` sha256
  `0bf3d2e42c21258fe9a6837e15ffc4cd3bd0c7431323055362833e335f542fff`
  (cap r20, split UV preservado; +2 morph targets em `body.011`,
  deltas posed sobre T bd1 np1 th1, com delta de NORMAL autorado —
  morph com normal zero não sombreia sulco/ombro):
  `protoU_nipdense` bico definido sobre o blob — redistribui a
  protrusão do vértice único: ponta achata −3 mm, ombro do bico sobe
  +5 mm (anel r8 mm), sulco de pescoço recua −3,2 mm (r17 mm), aréola
  levanta +1,6 mm amortecida perto do polegar Q10 (disp máx 3,0 mm,
  323 verts >1 mm — no T eram 4 verts >2 mm no patch inteiro);
  `protoU_valleyfill` custo do vale do T — massa medial volta p/
  centro+frente em volta da peça (aperto), teto anti-peça por vértice
  (|delta| ≤ 70% de (distância à peça −2 mm)), bico/aréola/polegar
  fora da máscara (disp máx 5,2 mm, 113 verts >1 mm). Máscaras por
  rest do peito (posed sozinho pegava braço/dedo dela: 241/354 verts
  contaminados na 1ª versão do vale — corrigido). Doses são
  argumentos do render (`udose=`/`vdose=`), sem decisão.
- Mãos dele inalteradas (Q10), grip dela O1, peça intocada, coxa/pose
  intocadas, peito grande bd1 intocado (proporção preservada, não
  re-autorada).

## Medições (LBS sem AUX, mesmo método T×U; `metrics_u.py`/`metrics_u.txt`)
- Domo grande preservado exato: ud0vd0 (=T denso) e ud1vd1 com mesmo
  bbox (xmax 0,147/−0,145, ymin 0,611, ymax 0,822), frontz
  0,259→0,261 (ud1; ud1,4 0,262 — projeção não virou torpedo),
  aréola centro (±0,082/0,664–0,669) e polegar×aréola xy 35/31 mm
  idênticos ao T em todas as doses (polegar continua fora da aréola).
  Gap peito×peça 1,1 mm em todas as doses (vd1,4 inclusive — teto
  anti-peça segura).
- Vale: na topologia densa o baseline ud0vd0 lê prof y0,68 78 /
  y0,72 82 / y0,76 57 mm (hump amostrado por verts novos; não
  comparar direto com 61/72/57 do T grosso). vd1: med y0,68
  0,171→0,185 e y0,72 0,150→0,163 (+13/14 mm), prof 78→66 e 82→68 mm;
  y0,76 só mexe no vd1,4 (med 0,139→0,147, prof 57→52). vd0,6 ≈ vd1
  no med (teto anti-peça satura — dose acima de ~0,6 rende pouco).
- Bico por anéis (z mediano): ud0 0,254/0,252/0,250/0,247
  (0–6/6–12/12–18/18–26 mm) → ud1 0,255/0,254/0,250/0,247: queda
  ombro→sulco dobra (2→4 mm) sem alongar a ponta. Frente grade Q10
  4.504 (ud0vd0) → 4.465 (ud1vd1) — métrica sensível à densidade
  (T grosso lia 6.796; não comparar entre topologias).
- max_local separado: **coxa isolada** (dict K1, cage_U20, sem
  Q/R/S/T/U) grointopo_a e _b todos global **6,621**, perna **5,184**
  (= K–T, portão intacto; torso p99 3,601 vs 3,213 do T = densidade,
  ver aprendizado). **Combo dict O1 mesma topologia densa**: baseline
  ud0vd0 global 7,416/perna 5,416/torso p99 5,551; ud1vd1 global
  7,510 (+0,094), perna 5,416 (custo 0), torso p99 5,619; ud0,6
  global 7,218; ud1,4 global 8,232 (teto de dose declarado); vdoses
  não mexem no max. Grip O2 idem ud1vd1. Perfil mais forte testado e
  revertido (ombro +6,5/sulco −5,0: torso máx 8,721 — custo alto
  demais p/ ganho incerto).
- UV split preservado: tris não-peito cruzando o spot da aréola **0**,
  aréola 967 tris densas, verts 12.154. Rosto U10b2
  `9eed509995763d0bf76039562ef85389eba3eedbab0a0c25ef76676afa9f64b0`
  lê idêntico ao T no olho; hash difere por compressão de textura do
  import headless mínimo (sem s3tc), não por geometria — declarado.

## Veredito visual (olhado: f080, frontal, quarter, perfil, chestprof, close grip, zoom bico, rosto, DIAG, folhas)
Teto de densidade REMOVIDO e vale melhorou sem perder grande/
projeção/polegar; bico avançou pouco no olho, sem fechar o V30:
(1) Densidade — ud0vd0 lê igual ao T (controle limpo: subdivisão não
mudou a forma), e o patch agora segura perfil de bico (323 verts
>1 mm vs 4 no T). (2) Bico — no zoom/grip o centro rosa ganha mound
leve e sombra de sulco (ud1; ud1,4 um pouco mais), mas ainda lê blob
rosa sem o bico desenhado do vídeo: quem domina é o spot rosa da
textura + luz ambiente plana do harness, não mais a malha. Próxima
alavanca é textura do spot (centro do bico desenhado) e/ou perfil
mais forte aceitando custo de max_local — não dose sozinha. (3) Vale
— paredes mediais leem encostadas na peça (aperto), canal menos
trincheira no grip/f080 (vd1; vd0 volta ao vale do T, vd1,4 quase
igual ao vd1); peça continua escura/estreita vs rosa grande do vídeo.
(4) Sem regressão: peito grande/perfil em arco/polegar fora da aréola
preservados, rosto igual no olho, cap r20, marquinhas UV ausentes.
DIAG sem body_010 confirma domo/vale sem o casaco esconder, mas
braços dela somem (body_010 é braço/casaco) e a pose larga domina o
frontal — só diagnóstico. NÃO está igual ao V30: peitos ainda menores
que o vídeo, bico ainda blob no olho, peça escura, casaco/mangas no
sem-roupa normativo, coxas/pose larga dominam.
Folhas: `folha_v30_T_U.png`
`ffee907a2c6b69cb03ed2c58de5d8b98b031f35d5b0129d2757027a5d17f404c`,
`folha_bico_U.png`
`4682a927f72d597c1b7d4dab04ba7fe17e08df18fa4f0504e0baca4a176c3df4`,
`folha_T_U_vistas.png`
`0a0cfb1cb68a0fe37eb7b4a181a2396b7b7033c5b5eea488cecbe49ce1573f2c`,
`folha_perfil_U.png`
`8990736749eca89e283043c8c74bb4f32a3ebde012786e568cd3c869609396ed`,
`folha_DIAG_U.png`
`ed4372ec867e6c5cb883070962d7eba839ca2e9f2e7d5319c5a7b24630c9da8f`
(cláusula literal em linha única no rodapé de cada folha e no JSON dos
probes). Manifesto integral em `MANIFESTO.sha256` (exceto `.godot/` e
`__pycache__/`, caches regeneráveis).

## Aprendizado
1. Subdivisão conforme graduada resolve o teto do patch sem tocar a
   forma: split de arestas por raio ao bico (68/52/38 mm) + padrões
   1/2/3 arestas, morphs/UV interpolados, joints fundidos top-4 —
   ud0vd0 reproduz o T exato em domo/aréola/gap/polegar.
2. `max_local` p99 e frente-grade NÃO são comparáveis entre
   densidades (arestas internas da subdivisão amostram o stretch
   anisotrópico: torso p99 3,689 grosso → 5,551 denso sem mudar a
   forma). Gate válido = mesma topologia (baseline denso) + coxa
   isolada (global/perna exatos).
3. Morph com delta de normal zero não sombreia: autorar dn posed→rest
   (adjunta de A) é necessário p/ sulco/ombro lerem — e mesmo assim
   spot de textura + luz plana limitam; bico desenhado pede textura.
4. Máscara posed sozinha contamina (braço/dedo dela posados no vale):
   máscara de morph de peito tem de intersectar rest do peito.
5. GLB acumula accessors órfãos a cada geração (47 MB); compactar
   referenciados volta a 23 MB. Import Godot com muitas frentes
   estoura RAM: import headless em projeto mínimo + cópia de
   `.godot/imported` resolve (textura sem s3tc, declarar).

## Próximo passo único
Lucas julgar nas folhas: udose 0,6 vs 1,0 vs 1,4 (bico denso) e
vdose 0 vs 0,6 vs 1,0 vs 1,4 (vale) — e seguem pendentes sem decisão
minha: bdose 0,6/1,0/1,4, npdose 0,6/1,0/1,4, thdose 0/1, ndose
0,6/1,0/1,3, sdose 0/0,6/1,0/1,4, rdose 0,65/1,0/1,3, mãos Q9/Q10/Q11,
qdose 1,0/1,3, thighslim ligado/desligado, groinread ligado/desligado,
grointopo_a/b, grip O1/O2, volume b/b2/c com cap r20 e D2; se aprovar,
integrar a subdivisão do patch + `protoU_nipdense`/`protoU_valleyfill`
como corretivos da pose titjob (peso 0 fora da pose, sobre o pacote
T). Textura do spot com bico desenhado, tamanho definitivo dos
peitos, peça rosa, largura da pose/coxas e casaco ficam p/
reconstrução/outras frentes. Lucas/PC/S25 = portão final. Nada
anunciado como pronto, sem commit/push/integração.
