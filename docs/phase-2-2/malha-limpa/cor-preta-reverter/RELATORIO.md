# Cor preta revertida (Lucas 2026-12-16: "ficou preta")

Causa: c2a9900 escureceu COLOR_0 lados x0,66 e topo x0,82 (minimo 0,54)
com vertex_color_use_as_albedo ligado -> pele preta/marrom, pior no perfil.

Correcao: COLOR_0 prim0 restaurado do GLB pre-c2a9900 (b9b2c17, min 0,98,
mediana 1,0), prim1 = 1,0. Mantidos: difusao de normais costas-cintura-
nadega-coxa e especular baixo (0,12, roughness 0,92) no pose_stage.

Folha antes/depois base/ride/boner posterior+perfil lida: pele clara
palida uniforme corpo inteiro, sem preto/marrom. Highlight lateral leve
em ride/boner segue (luz de contorno), sem escurecer a pele para compensar.
