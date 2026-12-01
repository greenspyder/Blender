# ROSE 1.3.5.1.1 · Colisão do tecido e recuperação do figurino

Base `78216b8edb428088a15db468b9baa21a2bb59183`. Godot 4.7.2, Linux x86-64. A distribuição pode ser importada e jogada. A aprovação integral da colisão e a homologação em Android físico seguem pendentes.

## O que mudou na cena principal

Na 1.3.5.1, as formas de colisão das articulações deixavam lacunas entre a pele e a superfície percebida pelo tecido. A proximidade de um nó do reticulado também podia ocultar um contato presente no interior do painel. Na calça da BUBUROSTO, a derivação da pele transferia pregas internas e uma ilha de geometria para o tecido. A grade de simulação ainda podia usar os mesmos nós nas duas pernas flexionadas.

A nova versão ajusta cápsulas elípticas aos vértices ponderados dos perfis e acompanha a pose apresentada pelo ragdoll a cada passo. Usa a espessura do material, varredura relativa, atrito e amostras baricêntricas distribuídas pelo painel. A grade das pernas conserva costuras entre regiões de autoria. O reforço na entreperna da BUBUROSTO substitui localmente a geometria interna. A projeção de forma e o limite de energia usam o movimento do corpo e o trabalho da pega para conter a aceleração que a correção de penetração podia introduzir.

Na base, tocar no conjunto atual descartava camadas soltas sem vesti-las. O comando de restauração voltava ao padrão inicial. O controlador agora reconcilia todas as peças do conjunto e as camadas individuais. A interface consulta a visibilidade efetiva e o descarte da instância antiga libera a pega. O teste verifica também skin e material restaurados.

## Medições de contato

Dois raios classificam se cada vértice amostrado da roupa está dentro da malha corporal principal já deformada. Uma grade espacial independente do solver identifica a face mais próxima e mede a distância euclidiana. Uma entrada é a passagem de uma mesma amostra de fora para mais de 5 mm dentro, entre dois quadros observados. A primeira observação de cada vértice não conta como transição. O ensaio amostra a cada oito ticks, durante uma trajetória de 260 ticks, com qualidade econômica. Contatos entre amostragens e com partes corporais externas à malha principal ficam fora dessa contagem.

| Personagem | Ensaio | Amostras >5 mm, base → nova | Profundidade máxima, mm | Entradas | Física do tecido, ms/tick |
|---|---|---:|---:|---:|---:|
| Rosé | lento | 13,66% → 3,33% | 134,4 → 92,3 | 343 → 81 | 3,13 → 6,77 |
| Rosé | rápido | 2,20% → 0,76% | 115,3 → 35,0 | 293 → 40 | 3,14 → 7,53 |
| Rosé | queda | 6,37% → 3,00% | 132,8 → 77,3 | 283 → 187 | 3,06 → 6,63 |
| BUBUROSTO | lento | 19,09% → 2,59% | 74,8 → 24,3 | 149 → 17 | 3,26 → 7,09 |
| BUBUROSTO | rápido | 3,85% → 3,62% | 70,0 → 62,1 | 63 → 24 | 2,24 → 9,04 |
| BUBUROSTO | queda | 3,43% → 2,40% | 55,9 → 45,2 | 95 → 27 | 2,51 → 5,65 |

No total, 4245 de 71613 amostras na base e 1377 de 71347 na nova versão ultrapassaram 5 mm. A fração caiu de 5,93% para 1,93%. O agregado é ponderado pelo número de amostras de cada peça. As entradas caíram de 1226 para 376. O CSV inclui extensão máxima das arestas, pior P99 por quadro, partículas, quadros com penetração e custo de atualização da malha. O tempo do controlador aumentou nos seis ensaios. São medições locais em host compartilhado, com passo fixo, independentes do custo da sonda. Não representam FPS do celular.

[Dados por ensaio](medicoes.csv)

## Validação por plataforma

- **Desktop Linux.** A suíte registrou 22 execuções aprovadas, incluindo dez trocas de personagem, o Active Ragdoll, cinco ciclos de suspensão, queda e recuperação por personagem, câmera, materiais, piso e integridade das peças. O ensaio de integridade verificou UVs e índices, retorno do catálogo, descarte do objeto e recuperação de uma falha física injetada. Durante as trajetórias de colisão, ainda houve alongamentos e penetrações pontuais nos dois perfis.
- **Touchscreen emulado no Linux.** Eventos de toque e arraste atravessaram o viewport e os controles do catálogo. Foram 20/20 restaurações por personagem. A cena também passou na regressão de entrada contextual e multitouch. Os vídeos são capturas reais do viewport OpenGL do Godot no Linux, renderizado com Mesa llvmpipe, a 15 quadros por segundo de gravação.
- **Android físico.** Sem aparelho conectado nesta validação. A sensibilidade do toque capacitivo e o custo da física em hardware Android continuam em aberto.

## Evidências e reprodução

[Rosé · vídeo](rose.mp4) · [BUBUROSTO · vídeo](buburosto.mp4) · [Rosé · arraste rápido](rose-arraste-rapido.jpg) · [BUBUROSTO · arraste rápido](buburosto-arraste-rapido.jpg) · [Logs de regressão e sessão](ensaios.txt)

Na raiz do projeto extraído, execute `godot --headless --import`. O ensaio de colisão roda com `godot --headless --fixed-fps 60 -s res://tests/cloth_skin_sweep_test.gd -- buburosto`. Use `rose` para o outro perfil. Para observar a base, passe `base` após o perfil usando o mesmo script com o projeto anterior. Em `tests/wardrobe_recovery_touch_test.gd`, o segundo argumento é a quantidade de ciclos. Em `tools/wardrobe_session.gd`, é a duração em minutos de física. A ferramenta de gravação requer um display e recebe o perfil e a pasta de quadros como argumentos.

A sessão contínua exerceu cinco minutos de física por perfil, com remoção, restauração e ação dos braços a cada minuto. Foram 183.744 s de relógio na Rosé e 166.312 s na BUBUROSTO. Em todas as leituras por minuto, os dois perfis encerraram a operação sem nós órfãos e sem instâncias soltas remanescentes.
