# Perfil ride/boner + furos (Lucas 2026-12-16 00:21/00:23)
Diagnostico: recuo grande no meio achatava a coroa e deixava massa
baixa como prateleira/disco no perfil. Losango preto na coxa em
todas as poses era artefato da lineart de profundidade (sem lineart
a casca esta fechada; difusao de pesos nao mudou o pixel, revertida).
Correcao: arco convexo cintura->coroa->dobra em ride/boner, dobra
coxa/nadega expandida em todas as poses, depth_threshold da
lineart 0.01->0.04 e persistencia 0.2/0.6->0.45/0.75.
Residual: perfil ainda le massa horizontal da posicao flexionada
mantida; fenda escura pequena na dobra ride/blow/amazon.
