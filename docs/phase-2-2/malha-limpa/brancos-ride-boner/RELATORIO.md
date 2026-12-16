# Desenhos brancos ride/boner posterior (Lucas 2026-12-16)

## O que eram
Nao era textura nem lineart: era a franja inferior da prim1 do body_011
(casca do tronco, y0.97-1.54) sobreposta ao topo/lados das nadegas em
flexao (ride/boner), com normais p/ cima/tras. A luz rim traseira
(energia 1.0, rotacao -60/180) + ambiente 1.15 + albedo claro clipavam
p/ branco-creme, e a borda serrilhada da franja desenhava o contorno.
Prova por variantes (zoom posterior, px quase-brancos no recorte):
ride normal 6,14% / sem rim 0,20% / rim 0,45 0,31% / ambiente 0,55
2,18% / sem lineart 6,20%; boner 6,92% / 0,00% / 0,00% / 0,99% / 7,03%.
Superficies coloridas: o branco coincide com a prim1 (verde).
Esconder a prim1 nao serve: ela e o tronco (costas somem).

## Correcao (sem escurecer a pele)
1. editar.py: franja posterior/lateral da prim1 (y0.94-1.24, frente da
   barriga intocada) recolhida p/ 3 mm abaixo da prim0 (shrinkwrap no
   vizinho; 441 verts mask>0,5, desloc p50 9,4 mm) e normais igualadas
   as da prim0 vizinha. Albedo/COLOR_0 intactos, mesmo tamanho.
2. pose_stage.gd: RIM_LIGHT_ENERGY 1.0 -> 0.4 (rim 0,55 ainda deixava
   ride 1,96%/boner 0,83%; rotacoes -25/-35 piores no tronco).

## Resultado (folha antes/depois ride/boner/base zoom posterior)
ride 6,14% -> 0,20%; boner 6,92% -> 0,00%; base 0,00% -> 0,00%.
Pele clara/palida uniforme, sem preto/marrom. 8 poses renderizadas,
0 SCRIPT ERROR. Restam manchas de tom suaves (facetas) no topo das
bandas em flexao e triangulos pequenos no topo da boner — nao brancos.
Sem prova no S25; 0.1 segue aberto.
