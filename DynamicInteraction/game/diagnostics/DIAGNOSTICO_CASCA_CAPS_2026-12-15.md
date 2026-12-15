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

