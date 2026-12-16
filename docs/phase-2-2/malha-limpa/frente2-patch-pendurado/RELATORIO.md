# Frente 2: patch pendurado nas poses flexionadas (noite 2026-12-16)

Render fresco 8 poses sem roupa em 79a6499 (posterior, zoom posterior,
perfil). Maior defeito: patch anatomico pendurado como pingente vermelho
no vao entre as coxas em ride/boner/amazon/titjob (diamante/coracao na
boner), destacado das bandas; na base estava no lugar.

Causa medida no GLB: casca da parte inferior da pelve pesada nas coxas
(DEF-thigh), patch 96% DEF-ass. Na flexao/abducao casca e patch se
separam. A correcao anterior (labios-fechados, coxa->ass) parou os
labios de abrirem seguindo as coxas, mas criou o descolamento.

Correcao (editar.py nesta pasta): encontrar no meio.
- Patch: 35% do peso DEF-ass.L/R -> DEF-thigh mesmo lado.
- Casca faixa central inferior (|x|<4cm, y .80-.98, z -.05..09, 235
  verts): ate 60% do peso das coxas -> DEF-ass mesmo lado, falloff lateral.
- Labios juntos: x visivel do patch *0.6 (fenda fina fechada, ref b1).
- Interior escuro suavizado p/ rosa-pele (618 verts); anus discreto.

Resultado lido nos renders: pingente some nas 4 poses flexionadas, patch
recolhido fechado no fundo do sulco; perfil sem ponta vermelha em
ride/boner; base/amazon/titjob/cum/ass sem regressao visivel; cor
uniforme, sem brancos/furos novos nas 8 poses.

Tentativa refutada: sombra pintada do sulco via COLOR_0 da casca nao
muda pixel nenhum no jogo (shader ignora vertex color da prim0; diff 0).
Sulco geometrico ja e profundo (centro z~-0.00 vs banda z~-0.158 em
y=.96); leitura fraca na base/amazon/titjob e luz chapada, nao geometria.

Folha: ~/workspace/scratch/frente2-nadegas-2026-12-16/folha_frente2_patch.png
(ref cima, jogo antes/depois baixo). Renders: render_antes/render_v1 na
mesma pasta (8 poses x 3 vistas).

Residuais: bandas ainda fundidas em sino base/amazon/titjob e duas
bolhas baixas ride/boner (corretivos por pose, frente propria); sulco
fraco na luz do jogo; anus ainda le coracaozinho no zoom maximo da
opening; interior do opening suavizou junto (re-detalhar se Lucas
julgar fraco); blow/cum sem vista julgavel nesta camera posterior.
