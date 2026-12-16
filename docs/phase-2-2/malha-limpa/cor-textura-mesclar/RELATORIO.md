# Cor/textura mescladas: nadegas x costas x corpo (2026-12-16)

Lucas: diferenca visivel entre malha da bunda e outras partes; lados mais
claros que o meio; igualar textura/material/normais/COLOR_0 sem fronteira.

Diagnostico: material ja era o mesmo (skin.001, sem textura) e COLOR_0 ~1,
mas o material ignorava COLOR_0 (vertex_color_use_as_albedo desligado) e a
linha horizontal no meio da nadega era o degrau do ramp de luz sobre a
transicao de normais (ny -0,44 em y0,90 -> 0 em y1,00 -> +0,25 em y1,10),
com lados estourando na luz de contorno em ride/boner.

Correcao (editar.py sobre o GLB de 4295eeb):
- difusao de normais em grafo soldado costas-cintura-nadega-coxa
  (60 iter, mascara posterior/lateral, sulco e patch preservados,
  normais zeradas pre-existentes intactas);
- COLOR_0 prim0: escurece topo (y0,94-1,22) e lados (|x|>0,085) gradual;
- COLOR_0 novo na prim1 do tronco (nao tinha), mesma formula;
- pose_stage: vertex_color_use_as_albedo + especular 0,12/roughness 0,92
  na skin.001 (mesma leitura de pele no corpo inteiro).

Verificacao: folha padrao video cima/jogo baixo lida; base posterior linha
suavizada e tons mesclados, perfil continuo; 8 poses renderizadas,
0 SCRIPT ERROR. Residual: highlight branco lateral em ride/boner (luz de
contorno sobre a massa flexionada) reduzido, nao zerado. Sem prova no S25.
