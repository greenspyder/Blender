# Diagnóstico — casca externa e meio-balanço (2026-12-15)

Estado: só diagnóstico. Nada entrou na pose. A base não foi editada.
Não há folha nova: a vista traseira não ganhou divisão legível.

## O que a métrica media, e o que o render desenha

Na flexão (`ride`, `ass`, `amazon`), com a pose aplicada e a malha
sem roupa:

- Casca externa = vértices cuja normal encara o eixo posterior da
  pelve (`-Z` de `DEF-spine`), na faixa das nádegas. É o que a
  câmera rasteriza.
- Casco interno = o resto dessa faixa, normal que não encara o
  posterior. É o que a métrica de profundidade da fenda vinha
  contando.

Pesos médios (Godot 4.7.2, `hibana.glb` desta ponta):

| Pose | Casca | Casco |
|---|---|---|
| base | `DEF-spine` 0,30, `DEF-thigh` L/R 0,21 cada | `DEF-spine.001` 0,20, pelve 0,17 |
| ride | `DEF-thigh.R` 0,32, `DEF-spine` 0,28, `DEF-thigh.L` 0,07 | `DEF-spine.001` 0,28, `DEF-spine.002` 0,19, pelve |
| amazon | `DEF-spine` 0,34, coxas 0,13 | antebraço entra na faixa posada; no repouso do quadril, não |

`DEF-ass.L/R` não pesa a casca (pai `thigh_tweak`, pose com
translação grande, peso ~0 na pele que aparece). Empurrar o casco
interno muda o número e não muda o pixel.

## Meio-balanço na casca — medido, não integrado

Swing da coxa a partir da pose `base` (não do repouso do osso: a
base já não é identidade). `ride`: coxa L 85° de swing / 147° de
delta total; coxa R 67° / 76°.

Na casca que encara o posterior, profundidade da fenda (Z do meio
menos Z da bochecha, no quadro da pelve; positivo = meio menos
posterior que a bochecha):

- `ride` como está: **+15,5 mm** (290 vértices de casca). A fenda
  geométrica existe e é rasa.
- Mesma casca com a rotação da coxa em `slerp(base, atual, 0,5)`:
  **−5,0 mm**. O meio-balanço da coxa **inverte** a fenda. A
  bochecha que a coxa segura atrás volta para a frente.
- A decomposição swing/twist usada no primeiro ensaio não cai no
  meio: o Z da bochecha foi a 0,042, além do Z com a coxa na
  rotação da base (0,039), partindo de −0,007 na `ride`. Não é
  meio-caminho.

Conclusão: o helper de meio-balanço tem que atuar na casca, mas
**não** é a coxa `DEF-thigh` pela metade. Essa metade fecha os
15 mm que a flexão ainda segura. Integrar isso regressa a `ride`.
Não foi ligado em `pose_stage`.

O render não lê esses 15 mm como duas massas. A normal da casca
continua lisa; a luz não desenha o sulco. Escurecer o meio ou
cavá-lo no casco interno já foi reprovado (cratera, círculo). O
corretivo, quando vier, é em cima desta casca — e só depois de um
helper que não apague os 15 mm.

## Câmera

Julgar no `−Z` da pelve mirando a caixa das bochechas no repouso
(`y` 0,78–1,12, `|x|` < 0,22, `z` posterior), mais uma vista
horizontal. Mirar o `DEF-spine` ou achatar o Y do posterior
enquadra as costas ou o flanco, não a nádega.

Nessa câmera a `base` é uma massa só, sem divisão, coração liso.
Critério duro: essa vista não muda. Na `ride` a mesma câmera
continua sem divisão; o meio-balanço da coxa só marcou uma dobra
de um lado. Por isso não há folha.

## Próximo passo (não feito)

Helper que não seja o slerp da `DEF-thigh` na casca — a coxa, na
flexão, é o que ainda segura o volume posterior. O corretivo de
divisão, se vier, desloca só a casca que a câmera vê, com máscara
suave, zero na base, e só vale se a traseira passar a mostrar duas
massas em luz normal, sem cratera e sem círculo.
