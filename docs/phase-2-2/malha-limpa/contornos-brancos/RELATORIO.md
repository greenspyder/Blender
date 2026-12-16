# Contornos brancos restantes ride/boner (Lucas 2026-12-16, pos f9623e0)

Lucas: ainda contornos brancos nas nadegas ride/boner (primeira/segunda
imagem da folha anterior), topo/lateral das bandas em flexao.

Diagnostico (folha_diag): a prim1 (casca do tronco) ainda cobria
topo/lateral das bandas posada (verde nas superficies coloridas); sem
rim o contorno persistia menor; sem prim1 as bandas liam limpas. A
faixa de f9623e0 (y<1.26, blend 0.88) nao bastou e, recolhida so em
posicao, a faixa se separava posada porque os pesos dela (tronco)
diferem dos da prim0 vizinha (coxa/ass).

Correcao sem escurecer a pele (albedo/COLOR_0/ambiente intactos):
- faixa posterior/lateral da prim1 estendida (fade y1.50-1.58),
  recolhida 0.97 para 5 mm sob a prim0 vizinha;
- normais 100% da prim0 vizinha na faixa;
- JOINTS/WEIGHTS copiados da prim0 vizinha onde k>0.3 (2093 verts),
  para a faixa seguir colada por baixo em qualquer pose;
- rim traseiro 0.4 -> 0.15 (topo das bandas em flexao parava de
  clipar creme; modelagem da base preservada na folha).
Frente barriga/peito intocada. Mesmo tamanho de GLB.

Verificacao: folha antes/depois zoom posterior ride/boner/base lida;
contornos brancos laterais/topo eliminados nas duas, pele clara
uniforme, base sem regressao; 8 poses renderizadas, 0 SCRIPT ERROR.
Restam triangulozinhos de faceta no topo da boner (tom de pele, nao
brancos). Sem prova no S25.
