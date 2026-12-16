# Opening: ela abre a propria bunda (Lucas 2026-12-16)

Refs: videos b1dbcb3e (1,17s fechada) e 81209057 (2,50s mao abrindo,
4,33s interior aberto close): anus pequeno acima, vagina abaixo com
labios/fenda/interior detalhado quando abre.

Mecanismo: morph target `opening` no hibana.glb (body.011, casca+patch,
editar.py nesta pasta). Fechado (0) = fechado de 74ee32f com interior/
sulco repintados p/ abrir com detalhe; aberto (1) = bandas afastam
LATERALMENTE (tanh suave, sem crater), labios afastam, interior rosado
com centro escuro e dobras, anus abre leve acima da vagina.
Pose selecionavel `opening` (tilt traseiro em pe, maos dela nas bandas,
ciclo 4s fechada->abre->segura->fecha) em poses/hibana_opening.gd;
palco dirige o morph via opening_amount(t) em sincronia com sample(t).
Correcao necessaria: buttock_boner_forma nao copiava blend_shape_mode
(morph RELATIVE virava absoluto e explodia a malha ao abrir).

Folha: ~/workspace/scratch/opening-2026-12-16/folha_opening.png
(video cima, jogo baixo fechado/aberto zoom + ampla). Residual: anus
ainda le coracaozinho no zoom maximo; sulco abre mais no zoom que na
ampla; interior oval rosado, dobras finas da ref 81 so sugeridas.
