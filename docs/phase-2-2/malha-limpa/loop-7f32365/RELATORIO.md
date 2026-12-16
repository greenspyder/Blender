# Loop 7f32365 — prateleira, sulco, anus, patch, maos

Residual pos-7f32365 lido na folha: prateleira plana larga em
cima, sulco quase invisivel sem linha ate o anus, anus losango
escuro, patch coracao, maos em garra flutuando nas laterais.
Referencias b1/81: duas esferas separadas pelo sulco continuo,
patch em folha vertical, maos puxando a massa.

## Diagnostico medido

- **Causa raiz do sulco lavado:** o importador do Godot descarta
  `COLOR_0` das superficies `skin.001` (sonda no palco:
  `verts=24927 cols=0`). O AO do `buttock_sulco.gd` multiplicava
  um array vazio e nunca chegava a pele. Pixel do centro do
  sulco no zoom traseiro: antes RGB 255/216/183, igual a coroa.
- Patch rosa aberto media 39,6 x 95,8 mm (anus 22,9 mm de
  largura) — lobos largos lendo coracao.
- Punho aberto em ±181/1065/-114 mm, polegar ±153/953/-116 mm:
  mao alta e lateral, fora da coroa.

## Mudancas

- `buttock_sulco.gd`: recria `COLOR_0` branco nas superficies
  `skin.001` sem cor (o albedo multiplica, so a fenda escurece);
  AO do sulco estreito (sigma 10 mm) ligando coroas ao anus;
  paredes partem mais lateral; cantos superiores recolhem e
  descem mais (prateleira arredonda). Variante com AO forte
  (sigma 14 mm, 0,50) leu cratera e foi reduzida olhando o print.
- `editar_patch_opening_v5.py`: patch estreitado por altura na
  base e no aberto (rosa 39,6 -> 31,3 mm, anus 22,9 -> 17,7 mm,
  topo 39,2 -> 29,6 mm), anus achatado/rosado, normais do patch
  giradas p/ tras/cima, topo do canal recolhido 45 mm p/ dentro.
- Maos: alvo do punho mais medial/baixo/tras
  (±170/977/-162 mm mirado; medido ±166/1069/-131 mm), curl
  intermediario 0,75/0,90/0,68 e leque menor — dedos descem
  sobre a coroa sem virar palma aberta (variante curl fraco
  rejeitada no print).

## Verificacao

Prints nossos no Godot real antes/depois mesma camera (palco +
zoom tras, fechada/aberta), folha lida antes de entregar.
Centro do sulco no zoom: RGB 255/216/183 -> 202/156/132 contra
coroa 255/215/182 — linha do sulco legivel ligando as coroas
ao anus, patch em folha vertical estreita, dedos sobre as
coroas. Testes PASS: blow_grossa_xray 14/14, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle 9/9;
0 SCRIPT ERROR nos renders. Quota de disco estourou no meio:
limpei caches `.godot` regeneraveis de frentes ja empurradas.
Sem prova no S25; 0.1 segue aberto.

## Residual honesto

Melhorou, nao fechou: topo ainda prateleira larga com canto
quadrado, losango escuro acima do anus segue (fundo do sulco/
canal, recolhimento nao mudou o pixel), patch ainda le dois
lobos no zoom maximo, polegar pendura lateral e a mao distante
segue em garra no palco 3/4. Proximo: geometria do topo da
casca (cintura x coroa) e rotacao do polegar.
