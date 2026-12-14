# Barriga/umbigo v7 — arco vale/cintura + círculo titjob + yE menor/claro (Hibana 0.0.10 rumo 0.1, NÃO é 0.1 nem 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/barriga-umbigo-v7-2026-12-14/`, sem commit/push/integração; protegidos/proj-hibana intocados. Checkpoint commitável, não commitado. Godot 4.7.2 Xvfb, projeto scratch próprio, um Godot neste projeto (`/proc` conferido antes de cada bloco; Godots alheios nunca tocados, sem pkill). 92 PNG novos yD/yE+DIAG (8 poses + extras base/titjob), 0 SCRIPT ERROR. Contenção extrema/OOM da VM: import morto por OOM (exit 137) após importar as texturas e 1ª renderização morta em 50/92; retomada em blocos de jobs (`run_resume.sh`, exit 0 em todos, probe mesclado) até 92/92. Renders xD/xE/antes copiados do v6 (mesmas câmeras) para comparação.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Base lida: RELATORIO v6 + folhas decisão/zoom. Resíduos atacados: (1) vale/cintura ainda côncavos no DIAG; (2) círculo fraco residual no close da titjob; (3) xE lendo maior/mais escuro; (4) ganho corpo-inteiro modesto com casaco cobrindo no normativo. Preservados: pontinho fechado, peito grande/forte H14/H15 (domo 0). yD = herdeira média de xD; yE = herdeira forte de xE com mancha reduzida. Dose yD×yE (herdeiras xD/xE) NÃO decidida; D2 (casaco oculto) NÃO decidida.

## O que mudou (`build_v7.py`, a partir de uB/uC como no v6)

**Arco vale/cintura** — sobre campo v5 + vale v6, roupa junto (ganho normativo sem esconder casaco): frontal pico +4,6 mm×dose em y1,22, +3,5 em y1,20, taper y1,28, z-gate anti-domo, xfac mais largo (borda do casaco move junto); lateral cintura +4,0 mm×dose/lado em y1,20, taper y1,12/y1,27, fade anti-braço e z-gate lateral (1ª tentativa sem ele moveu o domo 0,86 mm — corrigido e rebuildado); domo de barriga suave +0,8 mm y1,06–1,10.
Medido yD: z centro y1,14=100,3 / y1,18=94,3 / y1,20=91,3 / y1,22=85,8 / y1,24=86,5 mm (xD: 100,2/91,9/88,0/81,7/83,2); queda centro y1,14→y1,22 cai 18,5→14,5 mm; meia-largura cintura y1,20 sobe 106,8→110,5 mm, pinça vs y1,14 cai 27,5→24,5 mm. yE análogo (queda 18,8→14,0; pinça 26,6→23,1). Flips base 0.
**Guarda do peito H14/H15:** deslocamento em vértice de domo (y>1,24 e z>105 mm) = **0,0 mm** nas duas variantes; y>1,28 = 0,0 mm; ápice idêntico ao v6 (110,13/1330,33/222,48 mm); morphs do peito intocados; região peito topo35% frontal x×y `max_local` 0,004/0,0045.

**Círculo titjob** — causas atacadas: crista circular do patch (ring 1,2/1,8 mm em r=1,3 → 0,5/0,7 mm, sigma 0,38→0,55), platô de clearance (0,30→0,14 mm, borda 0,01), elipse do patch 84×100→68×84 mm, base exata mais cedo (w_exact 0,35–0,85), laplaciano 24→12 iterações, normais do corpo mais cedo (w_body 0,70–1,55). No zoom titjob o oval **enfraqueceu e encolheu, mas ainda é visível** como disco pálido fraco ao redor do umbigo — resíduo declarado, não eliminado (suspeito restante: platô patch×corpo sob morph corr_torso_titjob).

**yE maior/escuro** — medido no v6 (close belly): xE bbox escuro 41×74 px, 2402 px escuros, lum. mín. 87,7 vs xD 33×59, 1488 px, 113,7. yE: fenda 8,0/15,0→7,2/13,5 mm, vc 0,50→0,42, tint de normal 0,40→0,32, pinch 0,24→0,20, depth 9,5→9,0 mm (forte em campo/profundidade, não em mancha). Medido yE base: bbox 34×62, 1624 px (−32% vs xE), lum. mín. 102,3; titjob 32×57, 1387 px (−34%), 98,7. yD também clareou leve (vc 0,38→0,36, tint 0,28→0,26): 1305 px base. yE continua um pouco maior/escuro que yD (dose forte), sem o exagero do xE.

**Pontinho preservado fechado:** piso de clearance mantido (0,14 mm); gap corpo−patch máx. −0,054 mm (yD) / −0,031 mm (yE), **0 vértices positivos**; zoom base+titjob sem pontinho nas duas.

GLBs: yD sha256 `bfbaf075c9c8f58afc6333153bfe703a612b6da47e7a4b87b18da523a8b3dd55`; yE sha256 `ca3ab0c297c6b6eee76d598a2d78b253ea95830fa9248559f97295e015b2bd5b`. Referência v6: xD `beb5a0926e9fc477a6e919959fe14ccc7f8bd21587e6ea11b13493e458c4d227`, xE `0db2072cc647fe6fc5a7ef1e8e284cb7989b8965917ec7ce01761fde2d88fd37`.

## Hide / probe

Normativo: hide somente `dress_001*`+`panties_001*`, nunca `body_010*` — probe yD/yE 13–14 ocultos/pose nas 8 poses, **0 `body_010`**; DIAG separado e rotulado (`diag_yD/diag_yE`, D2 pendente): 23–24 ocultos, 10 `body_010* (DIAG)` por pose em `probe_godot.json`.

## Folhas (olhadas por mim)

- `sheets/folha_decisao_v7.png` — xD×yD×xE×yE×V30 (base belly/belly34/front/profile, titjob belly/torso/profile, DIAG perfil/bellyside/titjob). V30: base **sem equivalente direto**; titjob f_083 parcial forte (umbigo não visível no frame).
- `sheets/folha_zoom_umbigo_v7.png` — zoom base+titjob xD/yD/xE/yE (círculo titjob enfraquecido mas residual; sem pontinho).
- `sheets/folha_base_titjob_3vistas_v7.png` — base/titjob frontal+perfil+3/4+belly34 yD/yE × V30 (base sem equiv.; titjob f_083 parcial).
- `sheets/folha_frontal_barriga_8poses_v7.png` e `sheets/folha_perfil_barriga_8poses_v7.png` — regressão 8 poses yD/yE × V30 (equivalência declarada por pose; perfil normativo com casaco `body_010` visível).

## `max_local` (gate 0,30; blocos 24×24; detalhe em `max_local.json`)

Mudança localizada intencional não é PASS de fidelidade. xD×yD: front 0,029, profile 0,002, belly 0,190, titjob belly 0,200. xE×yE: front 0,030, profile 0,002, belly 0,240, titjob belly 0,217. DIAG x×y base bellyside 0,231/0,290, DIAG belly 0,244/0,312 (yE levemente acima do gate no close DIAG — arco+mancha no close, declarado), DIAG profile 0,053/0,064. Antes×y belly 0,539/0,547 acima do gate como no v6 (umbigo + silhueta no close; declarado). Ganho corpo-inteiro: frontal normativo x×y 0,029/0,030 é ~4× o w×x do v6 (0,007/0,008) — cintura/casaco movem no frontal sem esconder casaco; **perfil normativo continua ~0,002** (silhueta do perfil é costas/saia do casaco; barriga frontal fica dentro da borda dele — sem D2 não há ganho de perfil normativo, declarado).

## Veredito medido honesto

**Vale/cintura e mancha yE melhoraram de verdade; círculo só enfraqueceu; perfil normativo segue refém do casaco.** Concavidade DIAG caiu ~4 mm na queda do vale e ~3 mm na pinça, arco do perfil DIAG/belly34 lê mais contínuo, sem tocar o domo; yE deixou de ser mancha grande/escura (−32% px escuros) mantendo dose forte; pontinho continua fechado. Mas: (1) círculo/oval pálido residual ainda visível no zoom titjob; (2) cintura DIAG ainda é hourglass côncava, só menos; (3) ganho corpo-inteiro aparece no frontal/belly normativo, não no perfil normativo (0,002); (4) regressão 8 poses sem quebra nova visível atribuível ao v7 (defeitos pré-existentes de pose/cabelo/casaco continuam). Nada integrado; 0.1 não fecha por isto.

Decisão pendente do Lucas (não presumida): dose yD × yE (herdeiras xD/xE) × nenhuma/reautorar na malha reconstruída; D2 (casaco oculto) segue pendente. Lucas/PC/S25 portão final.

Aprendizado: campo lateral de cintura também precisa de z-gate — sem ele empurra a lateral do domo (0,86 mm medidos) mesmo com taper em y; e mancha do umbigo se calibra por px escuros/bbox no close, não no olho — vc+tint+fenda juntos, depth quase não conta para o tamanho da mancha.
