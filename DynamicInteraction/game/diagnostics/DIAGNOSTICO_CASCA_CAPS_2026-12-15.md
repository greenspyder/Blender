# Diagnóstico — caps na casca, pose base (2026-12-15)

Estado: só diagnóstico. Nada entrou na pose. A base do jogo não foi
editada. Não há folha: a traseira ainda não mostra duas massas
separadas em luz normal.

A câmera é o −Z da pelve (`DEF-spine`), a mesma do julgamento
anterior. Luz igual (ambiente 0,85, key 1,05 vindo de cima da
câmera, sem sombra). Sem roupa.

## O que a casca aceita

O corretivo, na prova, só mexe em vértices da `body_011` cuja normal
skinada encara esse posterior, na caixa de repouso da nádega. O
delta volta ao repouso pela inversa do skinning misturado. Não houve
slerp de `DEF-thigh`.

Uma normal de dois caps (esfera 12,5 cm, centros em ±7 cm no quadro
da pelve) sobrevive ao skinning. Shader sem luz, cor = normal de
mundo, desenha dois hemisférios com um degrau de Nx no meio
(esquerda sobe de ~−0,2 para ~+0,5, o meio cai para ~−0,8, a direita
sobe de novo). Isso é a casca que o render vê, não o casco interno.

## O que a luz faz com esses caps

Na mesma vista, com a pele:

- A coroa esquerda sai do bordo (o pico de luminância anda para
  dentro). A direita continua no bordo iluminado.
- A banda de cima, onde o key acerta, segue quase contínua: notch
  ~22 entre os dois lados (ombros ~231, meio ~210). Os caps não
  cortam essa faixa.
- O vale mais baixo continua em ~133, o mesmo número da base sem
  corretivo. Não é sulco novo. Escurecer o meio com a componente Y
  da normal só aprofundou a banda do meio (169 → 133) e não abriu
  a de cima.
- A silhueta traseira não muda (170 px no diff, largura por linha
  ±2 px). Deslocar só em Z não parte o contorno: o contorno é X/Y
  na projeção.

Corrente aditiva de 36 mm no meio, e puxar a coroa para a esfera,
ou não desenharam dois picos ou apagaram o relevo que o hull já
tinha (banda média 31 mm → 25 mm). Foram deixadas fora.

## Lateral e faixa de cima — medido, não integrado

O cap foi alongado até o topo da casca. No meio dessa faixa a normal
perdeu o Y (não aponta para o key) e ganhou um pouco de X. Junto,
deslocamento no plano da câmera: 18 mm para fora em cada coroa, mais
14 mm no topo, o meio de baixo sobe 18 mm. Só a casca. 1123 verts,
máximo 29 mm. Fora dela, nada.

- O contorno de baixo alarga: +22 a +58 px na faixa inferior da
  nádega. O de cima quase não (+3 a +8 px). Abrir em X não parte o
  topo.
- A faixa de cima piorou. A linha que tinha notch 80 (vale 143) foi
  a vale 210, notch 21. A normal "fora do key" continua com Nz
  dominante, de frente para a câmera. Sob este key isso é mais claro
  que a superfície original, e a faixa fecha.
- O vale do meio continua em 133, herdado. Empurrar Nx até escurecer
  essa linha seria o vinco de novo.

Não há folha. Não entrou na pose.

## Sulco de forma — medido, não integrado

O sulco foi forma, não normal pintada. Cosseno na casca, normal
recalculada da malha deformada (a normal geométrica saía invertida;
foi alinhada à normal skinada). Só a casca. Fora dela, nada.

Duas provas, mesma câmera e mesma luz:

- Fundo: 26 mm no centro, meia-largura 58 mm, a borda de cima desce
  até 32 mm. Relevo da faixa de cima 26 → 43 mm. Normal do fundo a
  68° do posterior, Ny −0,50. A linha de cima que tinha notch 80
  (vale 143) foi a notch 77 (vale 153). Não abriu.
- Mais largo e mais raso: 15 mm, meia-largura 86 mm, 467 verts. A
  faixa acima da casca (notch ~46, vale ~168) não se move. A primeira
  linha que é casca cai no 133 herdado.

A faixa que continua uma banda só está acima da casca. No limite da
casca o sulco só encontra o rasgo escuro que já existia. Descer além
disso corta a lombar, fora da casca. Não há folha.

## Transição com a lombar — medido, não integrado

A região subiu. A caixa foi de `rest.y` 1,16 para 1,38. A casca passa
a ir até y local 0,26 (antes 0,09). O sulco nasce em 0,24 e só fica
cheio em 0,08, cosseno com queda nas bordas. 269 verts acima da casca
velha, 140 de um lado e 129 do outro. Fora desse meio, nada.

- 22 mm, nascendo em 0,16: a faixa de cima não abre (y220, notch 56 →
  48). A primeira linha que muda (y260) cai no 133, e só de um lado
  da imagem — o fill lateral acende a parede oposta. É o rasgo, não
  duas massas.
- 16 mm, nascendo em 0,24: os dois lados entram, e a faixa não se
  mexe (mad ~3). O notch de cima até cai (y180, 43 → 31): o fundo
  raso continua de frente para o key e acende.

Profundidade que a luz vê vira o 133. Profundidade que não é o 133
não parte a faixa. Não há folha.

## AO e duas cascas — medido, não integrado

AO autorado, só cor de vértice, geometria intacta. Piso 0,70 na faixa
de cima, some antes da fenda de baixo. 464 verts, 133 e 122 de cada
lado. A fenda de baixo não se move (y330, mad 0,1).

A faixa de cima se mexe: notch ~45 vai a ~84, vale 162 vai a 120, num
degradê largo (~200 px), não num risco. 120 é mais escuro que o 133
que já foi reprovado como rasgo. Não é cratera preta, e também não é
leitura de duas massas. Não há folha.

Duas cascas sobrepostas no lugar do AO: 652 verts novos, 1118 tris, a
faixa interna original removida, a borda compartilhada, o meio de cada
lóbulo passa do centro e enfia por baixo do outro. A faixa de cima
fecha em vez de abrir — y230, notch 63 vai a 23, o vale sobe de 154
para 170. O lóbulo encara o key. Não há folha.

## Malha fonte — medido, não exportado

`body.011` na `hibana_base.blend`, frame 2. A gaiola tem 3299 verts,
espelho, subsurf e um smooth de fator 0,5. O posterior é −Y. A fenda
já existe na nádega. A faixa de cima, na pose, é quase plana: relevo
5 mm em z 1,12 e 1 mm em z 1,20.

86 verts da gaiola que caem nessa faixa foram esculpidos, no máximo
27 mm, com queda até a lombar e sem cavar a fenda que já é funda. Depois
do subsurf e do smooth, o relevo em z 1,12 vai de 5 mm para 25 mm, e
em z 1,20 de 1 mm para 11 mm. Em z 1,24 sobra 3 mm.

O still do posterior (Cycles, luz de cima da câmera) continua uma massa
só no topo das nádegas. A fenda para antes da faixa de cima. Não houve
bake nem export. Não há folha.

## Folha da base — forma, oclusão e paredes juntas

A bancada usava key 1,05 apontado na câmera posterior e ambiente 0,85.
O palco do jogo é outro: key 0,5 de frente (`-50°, 30°`), rim 1,0
atrás e de cima (`-60°, 180°`), ambiente 1,15. A folha nova usa essa luz.

[folha_base_posterior.png](folha_base_posterior.png). Esquerda, a base
nessa luz. Direita, os três juntos no casco denso: sulco de 26 mm,
oclusão 0,86 no sulco, normal das paredes tirada do key e do rim.

Leitura: o centro do topo deixou de clarear (y160, vale 221 vai a 182).
Não é cratera. O que resta: o notch fica em ~40, o vale em ~175. É um
escurecimento macio no meio da faixa, não duas massas separadas. A fenda
sobe mais do que na folha anterior e ainda não parte o topo.






