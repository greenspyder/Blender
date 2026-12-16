# Anus/vagina semelhantes as referencias (2026-12-16)

Veredito antes: nao semelhantes. COLOR_0 na casca (espacamento ~9 mm na
regiao) lia como duas manchas rosadas nas coxas internas e dois pontos
vermelhos; sem labios, fenda nem anus legiveis. Amazon/ride cobertos
pelas bandas na vista posterior.

Rota: decal texturizado conformado a casca. Prim3 de body.011 vira decal
(tris da regiao do patch subdivididos 2 niveis, offset 0,8 mm pela
normal, pesos interpolados), textura 512 pintada: labios curtos rosados
fechados, interior estreito levemente aberto, fenda fina central, anus
pequeno rosado acima (ref b1 esquerda fechada levemente aberta; interior
81 como referencia de cor/ordem). COLOR_0 mancha antiga apagada.
alphaMode BLEND some no import do Godot; MASK cutoff 0,30 le.

Resultado: base zoom posterior baixo le fechado discreto, anus acima dos
labios, sem formas geometricas nem crater. Amazon/ride bandas cobrem na
vista posterior (declarado). Interior detalhado de quando abrir segue
frente propria (0.2 abrir).

## Rodada maior/detalhada (Lucas 2026-12-16, sobre 4295eeb)

Lucas: nao suficiente semelhante, lindos na ref e no jogo nao. Decal
anterior pequeno/discreto demais. Textura 512->1024 pintada em
gradientes (monte palido, labios externos carnudos, labios internos,
interior estreito rosa vivo, fenda fina longa, anus em anel rosado
acima), escala ~1,6x (labios ~29mm largura), relevo real nos vertices
do decal por mapa de altura (labios ate +2,2mm, fenda recuada),
roughness 0,9 sem especular. Iteracoes v1-v4 renderizadas e lidas:
brilhos pintados removidos (liam como olhos/coracao), monte na largura
dos labios (sem asas), petalas do anus removidas (liam como chifres).
Resultado: base zoom posterior/baixo labios internos/fenda legiveis;
amazon labios legiveis entre as coxas; anus no fundo do sulco na base
(centro ocluso pelas bandas, anel aparece no tres-quartos) -- abrir/
partir bandas e 0.2. Interior detalhado de quando abrir segue 0.2.
