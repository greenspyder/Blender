# Titjob protótipo P — recuperação pós-restart, oclusão dos dedos dele e domo menos prateleira (2026-12-14)
Scratch `~/workspace/scratch/titjob-protoP-2026-12-14/` sobre o O, sem
commit/push/integração/decidir volume, protegidos intocados (malha
masculina só lida). Auditoria do parcial anterior (errored por restart
drain, não era entrega): `build_p.log`/`cage_P20.glb` e renders
P2/P3/P4/P5/P6/P9/P10 completos em disco; `renderP8b2.log` morreu no
meio (probe sem nenhum render P8/P7) — refeitos nesta recuperação como
P28bb (thigh b), P28b/P28c (volume b/c) com a mão principal nova.
Base O conferida: `RELATORIO_O.md`
`86ef4e00d9bfbc1c41d1e7ae03a718d4fc6ba7449cf0a69a5c871e3698947f17`,
`RELATORIO_N_ref.md`
`df417ec64cf4c552d42f66eab67832f95dae35467dd7e83c3982677d2f2ec470`,
`proj/cage_O20.glb`
`507a3a0d2f362d2608456c5a0aef6c036e02387b8c51ad1e83502234a5d62123`,
`proj/hands_pov.glb` (O)
`c400b6a44b2baa5b40e759799062c626f192cd7ecbcb2d8d7442e39201c10316`,
folha V30 O `folha_v30_H_I_J_K_L_M_N_O.png`
`43cd02bbc90bdaccedc00d374c3983997dad6368bf525a6e1513dbfbd962d2b5`.
Hide normativo somente nós `dress_001*` + `panties_001*` (hidden 11
conferido no probe P28b2, `body_010*` visível), nunca `body_010*`;
casaco/mangas `body_*` continuam visíveis no sem-roupa (residual
declarado). Godot 4.7.2 Xvfb/`opengl3`, 1 instância minha por vez
neste projeto (guard por `/proc`+exe em `run_p2.sh`/`run_p3.sh`;
nenhum processo alheio morto, sem `pkill`). GLBs novos reimportados
antes de renderizar (import exit 0, `renderP_import2.log`).
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Equivalência V30 f080 = PARCIAL declarada (como F–O): mesmo close de
torso; vídeo tem mangas, peitos enormes com aréola rosa grande
definida, bico lateral-baixo e peça rosa grande abaixo dos peitos;
jogo sem roupa com casaco residual, peitos menores fundidos no topo,
peça escura entre os peitos. Versão segue 0.0.10; scratch não é 0.1.
Volume segue PROVISÓRIO em b/b2/c renderizadas e cap r20 mantido, sem
decisão do Lucas. Forma estática apertada mantida (não despremer;
repouso/gravidade é física 0.2). Pele dele NÃO clareada (regra: escuro,
sem clarear) — o ataque é oclusão, não iluminação/material.

## O que mudou no P (só cópias scratch)
- Malha `proj/cage_P20.glb` sha256
  `fe86ed5c0a0bba2a9a9b17f1e4354f20418917562bd0085b85de37bb2edc03f1`
  (cap r20, sobre `cage_O20`, split UV e `protoO_thumbtuck`
  preservados; render usa P no lugar de indent3/underbulge O):
  `protoP_indent4` canal lateral-inferior mais fundo/largo/baixo
  (patch ±0,098/0,650/0,180, profundidade autorada 17 mm, disp posed
  máx 8,2 mm, 323 verts >2 mm) + bulge frontal-medial 5 mm;
  `protoP_underbulge2` bojo medial+inferior (+9 mm radial, −7 mm y,
  arco: borda inferior medial desce, lateral sobe leve; disp máx
  10,4 mm, 373 verts >2 mm, guarda do bico); `protoP_medialchannel`
  vale medial (parede recua em z, disp máx 1,9 mm). Combo dose1:
  deslocamento máx 10,4 mm, 555 verts >2 mm, 257 >4 mm.
- REJEITADO visualmente (parcial anterior): família cup
  (`palm_normal` +y, palma por baixo) — `hands_pov_P.glb` (P14)
  `d470efbddba3aa188ed324fca9bb698c516eec84e379c751e4f4b5efa152d1b3`
  e `hands_pov_altP2.glb` (P12) zeram os nós laterais (0/0) mas o
  polegar dele vira ESPIGA vertical ao lado do domo e os dedos leem
  cotos retangulares mediais (P3b2/P10b2 olhados) — regressão vs O
  apesar do número. `hands_pov_P26.glb` (cup + thumb_curl 2,20,
  thumb_lift −20 mm)
  `c3809790fe1b2d4c8534ff091073e16f2a582145a2f9306c0e812af06f734f14`
  também rejeitada: polegar vira gancho e contato malha cai a 37/4.
  `hands_pov_altP.glb` (família baixa/atrás) idem: polegar-garra
  medial para baixo (P9b2).
- Mão principal P28 (`explore_p.py` P28_midnorm, `build_hands_o.py`):
  orientação O intermediária — palma ±0,089/**0,652/0,216** (O
  0,660/0,224), `finger_dir` [−0,54,0,42,−0,72],
  `palm_normal` [−0,48,0,08,−0,82], curl 1,14, tip_tuck 40 mm,
  tip_medial 44 mm, distal_e 0,87, thumb_curl 1,60, thumb_lift
  −8 mm, thumb_medial 20 mm (`proj/hands_pov_P28.glb` sha256
  `4fb04c6e1feddee8829f37a5ddb332cbe38592b330186084c86db1b371ed1fb3`).
  Alternativa P23 (escala 0,96, palma 0,654/0,218, curl 1,12)
  renderizada P23b2 (`proj/hands_pov_P23.glb`
  `1952641fc59cdc9658ad82b0ea537020b1f20a0ed4e4766b37cb14742ae86f6b`).
  Doses P21/P22/P24/P25/P27 rejeitadas nos números (nós 467–1027 ou
  dentro 248–355 sem ganho visual esperado; `explore_p4.log`).

## Medições (LBS sem AUX, mesmo método O×P; `metrics_p.py`/`metrics_p.txt`)
- Nós dele (y 0,66–0,76, |x|>0,105, z>0,19): P28 **311/171 verts**
  (O 365/220; P23 362/235; cup P14/P26 0/0 rejeitadas no olho).
  Frente real (verts da mão à frente da superfície do peito, grade
  xy 6 mm): P28 **7.077/11.881** (mão O contra malha P 7.460;
  contra malha O 7.586 — a malha P sozinha já oclui −126, a mão P28
  mais −383). Pontas proxy média y 0,687→**0,681**, z 0,235→**0,228**
  (mais baixas e atrás). Contato malha P <8 mm **418/597** (mão O
  298/442 — sem perder contato, ganha), perto <20 mm 2.817/2.725,
  contato elipsoide 2.292/2.231 (O 2.504/2.474). Preço declarado:
  dentro do elipsoide (e<0,8) **248/253** (O 87/83; P23 106/111 com
  contato malha 179/419) — pontas mais atrás da silhueta ao custo de
  mais interpenetração no elipsoide aproximado. Distância frontal ao
  bico 50/43 mm (O 41/38 — não cobre o bico).
- Arco inferior (ymin do peito por faixa |x|, z>0,14): O
  0,642/0,641/0,644/0,661 → P **0,631/0,632/0,638/0,660** — borda
  medial desce ~10 mm, lateral igual: arco por peito em vez de linha
  reta de prateleira, zmax preservado (0,253/0,267/0,247/0,232).
- max_local separado: **coxa isolada** (dict K1, cage_P20)
  grointopo_a e grointopo_b ambos global **6,621**, perna **5,184**
  (= K–O, portão intacto). **Dict O1 completo**: global 7,218, perna
  **5,204** (= N/O; dose 0,7/1,0/1,3 e O2 idem 7,218/5,204).
- Coxa p95 t=0,25: grointopo_a **92/91 mm**, grointopo_b **90/89 mm**
  (= O); t=0,5: **84/84** e **82/82 mm**.
- Peito/cap r20: frente z b 0,264 / b2 0,267 / c 0,270 (O
  0,263/0,266/0,270); folga peito×peça mín b 1,3 / b2 0,4 / c 0,6 mm.
- UV split preservado: tris não-peito cruzando o spot da aréola
  **0**, aréola 49, verts 10.636. Grip dela = dicts O1/O2 inalterados
  (`depoisO1`
  `368e74b49ce91cbe48c6d73f6dce8fdcec5b526523d36a93d6f0c232828ddebe`,
  `depoisO2`
  `8359db26ee5cb291022a214f999c60e97bc33f0088ad6f6c6584d4d2469ca490`;
  barra do polegar dela segue 15/19 mm do O, sem regressão).
- Rosto: `renders/P28b2_face.png` sha256
  `9eed509995763d0bf76039562ef85389eba3eedbab0a0c25ef76676afa9f64b0`
  (idêntico ao O3b2 — sem defeito novo). Probe P28b2: applied 931,
  hidden 11 (só dress/panties), morphs P indent4+underbulge2+
  medialchannel 1,0, cap r20, volume b2.
- Custo: +3 morph targets em `body.011`, mãos 12.955 verts/19.530
  tris; renders novos 720×960, 7 vistas × (P26b2+P28b2+P23b2+P28bb+
  P28b+P28c+P28O2+P29b2) = 56, somados aos 49 do parcial anterior.

## Veredito visual (olhado: frontal, quarter, perfil, close grip, f080, rosto, virilha, folhas)
MELHOROU pouco, sem fechar, e o parcial cup era regressão:
(1) Dedos dele — na principal P28 as pontas descem p/ o terço
inferior do domo e somem parcialmente atrás da borda inferior
(menos garra alta que o O); ainda leem como dedos escuros ao lado do
domo, NÃO somem atrás como no vídeo, e a ponta do polegar dele lê
como garra pequena sob a palma. A família cup (nós 0) é pior no olho
(espiga/gancho) — número de nós sozinho engana. (2) Domo — borda
inferior medial mais redonda/arcada e vale medial levemente mais
separado (dose 1,3 acentua sem rasgar); ainda lê prateleira fundida
no topo e peitos menores que o V30, bico central vs lateral-baixo do
vídeo. (3) Sem regressão: marquinhas UV seguem sumidas na virilha
(a e b), barra do polegar dela segue sumida, cap r20 mantido, rosto
idêntico ao O, pernas/coxas inalteradas (ainda dominam; grointopo_b
discretamente menos larga). NÃO está igual ao V30: peitos menores,
peça escura/estreita vs rosa grande, casaco/mangas presentes no
sem-roupa normativo, mãos dele visíveis.
Folhas: `folha_v30_O_P.png`
`1295f9f1609e3a8caddc06cc677081ddedc7492e54820b2a9a2273a01e6f8dbe`,
`folha_O_P_vistas.png`
`b8e6afbb29c7e2ba19263798a2224e9335300bdcfc496cbaf130db86eaef6859`,
`folha_maos_P.png`
`c0d73b56643b8e01f68451cc582ee95c06cb5357cd0b5df45c57e7c4d2f7a66e`,
`folha_variantes_volume_P.png`
`4c573d45828cb00ffc50b9d2775de8ecf5f30bb55ca8410c423dfcd8feac6c2b`,
`folha_coxa_dose_P.png`
`3ba9ccad8188415ec1f8d2636996c578c66dc1a2553b681bc1c16bf5e537da24`.
Manifesto integral em `MANIFESTO.sha256` (exceto `proj/.godot/` e
`__pycache__/`, caches regeneráveis).

## Pesquisa (citada, busca nova nesta frente)
- Grip esférico/de potência: dedos flexionados ao redor do objeto com
  polegar em oposição como contrapressão; oposição = abdução + flexão
  + rotação medial na CMC — base de recolher o polegar dele por
  thumb_curl/lift/medial em vez de girar a palma inteira (cup), que
  quebrou a leitura da mão:
  https://fremma.tech/notes/hand-grip e
  https://fremma.tech/notes/functional-anatomy-of-the-hand
- Arcos da mão (transverso distal aprofunda ao fechar, longitudinal
  por raio) moldam a palma ao objeto — a concha vem dos arcos +
  oposição, não de inverter `palm_normal`:
  https://fremma.tech/notes/functional-anatomy-of-the-hand

## Aprendizado
1. Nós laterais = 0 não é vitória: a família cup zera o contador e
   cria espiga/gancho de polegar + cotos mediais — pior que o O no
   olho. Contador de oclusão tem de vir com print olhado.
2. Oclusão real veio de soma pequena: malha P (underbulge2 medial+
   inferior) −126 verts frontais + mão P28 (palma −8 mm y/−8 mm z,
   curl 1,14, thumb recolhido) −383, contato malha subindo
   298/442→418/597, ao preço de dentro-elipsoide 87/83→248/253
   (P23 devolve dentro a 106/111 com menos contato).
3. Arco inferior medial −10 mm quebra a linha de prateleira sem
   mexer zmax/cap/volume; o topo fundido e o tamanho vs V30 seguem
   reconstrução/volume, não dose de corretivo (1,3 não fecha).
4. Portão coxa-isolada intacto (6,621/5,184), coxa p95 e UV split
   preservados; dedos sumindo de verdade seguem reconstrução.

## Próximo passo único
Lucas julgar nas folhas: mão principal P28 vs alt P23 (dentro
248/253 vs 106/111), dose P 1,0 vs 1,3, grointopo_a vs grointopo_b,
grip O1 vs O2 e volume b/b2/c com cap r20; se aprovar, integrar como
corretivos da pose titjob (`protoP_indent4` + `protoP_underbulge2` +
`protoP_medialchannel` + mãos dele POV P28, peso 0 fora da pose,
sobre o pacote O). Família cup descartada. Dedos atrás de verdade,
topo do domo e coxas definitivas ficam p/ a reconstrução da malha.
Lucas/PC/S25 = portão final. Nada anunciado como pronto, sem
commit/push/integração.
