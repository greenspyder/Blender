# malha88 — boca blow aberta no contato + titjob centro direito

Base `7dff73c3` (malha87) em `rose/menu-v2`. Critério de Lucas: parecer a referência adaptando para o nosso 3D, não copiar o 2D literal — silhueta, camadas e contato legíveis no volume, sem forçar desenho plano sobre a malha.

## Pesquisa

- Staging de dois personagens: silhueta legível, negative space e camadas de profundidade separam os corpos; mover câmera/posição resolve antes de detalhe (https://bouncingballacademy.net/resources/staging.html; https://sarahclaritystudios.com/chapter-4-pose-readability-and-tangents/).
- Franja anime em clumps desiguais com gaps sobre os olhos mantém a expressão; clumps iguais leem pente/coroa (https://cv.cm/en/reference/m-bangs/).

## Variantes renderizadas e lidas no Godot real (retrato 720×1280)

- A câmera titjob órbita frontal/alta `(-0,88/1,74/2,12)`, mira `(0/1,07/-0,22)`: rosto/seios dela mais frontais, haste entre os seios legível, massa dele separada à direita em outra camada — ganho claro.
- B A + braços dele assimétricos (L `-0,44/0,92/0,42`, R `0,52/0,78/0,56`): leitura quase igual a A — rejeitada e revertida, sem ganho claro.
- C A + bake: franja fecha o crescente pálido de escalpo (`FRINGE_H 0,070`, `LAYER_HM 3,75`), olho `EYE_Y 1,34`, blush `EDGE 0,064/CURVE 0,095` — ganho modesto e limpo, olho semicerrado visível.
- D C + amazon curl volta para `2,35/2,50/2,20`: o curl saturado `3,25/3,40/3,10` lia gaiola de dedos fragmentada; recuar deixa a mão 3D menos quebrada. Intermediário `2,80/2,95/2,65` (E) ainda lia gaiola — final é D.

Contato segue runtime, sem remendo novo de forma; titjob sem aperto inicial.

## Boca blow (prioridade de Lucas: aberta e legível)

Diagnóstico: o centro da elipse do selo ficava em 0,74/0,80 do raio — dentro da seção da haste — e o tubo fino sumia atrás dela; a boca não lia aberta. Física de contato em runtime, não forma congelada: lábios selam ao redor da peça, bochecha acompanha, língua pressiona por baixo, garganta segue esticando por contato. Adaptando a referência pro 3D, sem copiar o 2D literal (loops concêntricos ao redor da boca e borda do vermelhão legível: https://wiki.reallusion.com/Content_Dev:CC_Face_Topology_Guide).

- G centro da elipse no raio da haste (0,96/0,98/0,78), tubo cheio, borda interna escura: arco labial aparece, ainda fino.
- H selo projetado 35/50 mm pra fora: fio rosa pendurado/argola — rejeitada.
- I lábios superior/inferior cheios e comissura fina: fio vertical da comissura da frente persistiu.
- J lábios avançam sobre a haste no eixo + plano do selo inclinado 0,45 rad pra câmera: crescente labial ao redor da peça lê nas duas fases, pontas afiadas.
- K J + bochecha acompanha mais (bulge 14 mm funda/-10 mm sucção, follow -28/-48 mm) + língua maior sob a haste.
- L final: inclinação 0,32, avanço axial menor, tubo/cor mais suaves — boca aberta legível funda e rasa, lábios ao redor da peça, língua rosa sob a haste na rasa, rosto intacto (olho excluído do campo).

## Medidas e testes

- Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas.
- Diff final×base >10: titjob 374.265 px (câmera move o quadro), blow funda 10.610 / rasa 12.527, amazon 14.904, ride 1.179, base 191, opening 0.
- Defaults do `bake_rosto_glb.py` = malha88; GLB sem envs reproduz o final por md5 (conferido na rodada).
- Testes mínimos da área mexida registrados na entrega da rodada.

## Residual honesto

Titjob rosto frontal e haste entre os seios legíveis, mas tronco/coxa dele ainda fecham o centro à direita; amazon indicador ainda apontando e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto com crescente pálido pequeno no topo, olho desenho planar na malha, blush localizado, mancha da coxa na opening; boca blow agora lê aberta no selo, mas o arco ainda é crescente fino com pontas — próximo passo é lábio superior/inferior em massa 3D acompanhando a bochecha sem virar fio. Diferença ref×jogo ainda reconhecível — cadeia segue sem parar, próximo agente no centro direito da titjob por rota nova ou olho/franja na fonte. Sem prova no S25, 0.1 aberto. Folha da boca enviada a Lucas nesta rodada; demais prints guardados pro pacote final.
