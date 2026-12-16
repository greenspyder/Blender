# Frente homem — mãos, clipping, peça (2026-12-16)

Ponta de partida `331c7a8`. Integrado no palco (`pose_stage.gd`), malha dela intocada.

## O que a folha mostrou

`folha_perfil_antes_depois.png`: perfil antes × depois, ela sem roupa, ele e a peça no palco real. Sem print Blender do homem (os 56 PNGs são só ela). A lista consolidada está em `docs/phase-2-2/lista-consolidada-gaps-0.1.md` desde `f280e47`. As folhas ref×jogo estão em `reference_frames/folhas_poses/` desde `2eff778`. Não há comparador numérico ref×jogo; a montagem segue o `folha.py` do harness. O V30 é POV: não há close da mão dele para pôr em cima.

- ride: as mãos saíram de baixo da nádega (y 0,42 / 0,41) para o lado das coxas dele (y 0,26 / 0,24). A pelve dela está em y 0,50. Pelve dele imóvel (peça não foi solta). Os pés seguem em y −0,065.
- titjob: mãos desceram de y 1,33 (peito dela) para y 1,24, na direção dos joelhos, sem aperto inicial. Pés no apoio da cadeira (y 0,48).
- ass / amazon / boner / cum: lugar das mãos não mudou. Dedos ainda leem longos.

## Travado, com medida

- Dedos em fio: uma variante (curl 0,42/0,55/0,40 rad e escala Y 0,45) não tirou a leitura de garra na ass e na ride. Não empilhei a segunda. Suspeito: a malha do dedo não acompanha a escala do osso.
- Pés da amazon: osso do pé em y 0,109 (11 cm acima da origem). CCD de perna mirando y 0,02 levou os pés a y −0,24 (atravessou). Revertido. Apoio da amazon continua 109 mm fora.
- Peça: o mecanismo único de mira não foi alterado. A sonda que pegava o osso mais alto não é a glande (titjob deu y 3,34). Não há número válido de lateral da ponta nesta rodada.
- Superfície amostrada (700×900 verts, não é interseção exata), mínimo antes: ride 50, amazon 22, ass 31, boner 31, cum 43, titjob 19 mm. Não declara zero clipping.

## Aprendizado

Mão dele se corrige por IK de braço com a pelve imóvel. IK de perna no mesmo CCD, sem pólo, empurra o pé para o lado errado — não repetir sem pólo medido. Encurtar o dedo pela escala do osso não muda a imagem se o peso não está nesse osso.

Sem prova no S25. 0.1 segue para o julgamento do Lucas.

## Rodada 830b03a — dedos na causa

Osso de cada dedo sentado no volume que ele pesa (`body.008`), bind refeito. Deslocamento 93–186 mm. Erro de repouso 0,0002 mm (`osso_global * bind * vértice`). O dict ainda grava a translação velha; `_snap_finger_to_rest` reaplica a origem nova depois do dict, senão o giro explode.

Com o osso no volume, giro local X de 1,2 rad move a ponta do indicador 69 mm e fecha a mão. Y move 20 mm (torção). Z abre os dedos. No palco, agarrar (ass/amazon/boner/cum) usa X 1,05/1,15/0,95 rad. Escala de encurtar o dedo foi retirada: agora ela amassaria o volume certo.

Folha `folha_maos_antes_depois.png` não serve de prova: a câmera mirava o osso, não a malha, e a mão não ocupava o quadro.

## Folha de zoom da mão — `folha_maos_zoom.png`

A câmera mira o volume dos dedos (não o osso) e vem de fora do corpo. A barra amarela tem 10 cm. Sem close do V30 (ele é POV). O ciclo da pose apagava o giro antes do quadro; o teste reaplica o curl com o processo parado. No jogo o curl continua no `_ready`, antes desse ciclo — se o ciclo regravar o dedo, a mão abre de novo. Isso fica anotado.

Diferença de pixel antes/depois, mesma câmera: ass 9,6%, amazon 7,1%, boner 11,7%, cum 15,2%, titjob 14,1%, ride 3,6%. Ride é o menor de propósito (giro 0,35 rad, sem aperto). Ass/boner/cum/titjob leem mão fechada contra dedos abertos. Amazon fecha, com a mão ainda sobre a cintura dela.

O sample do ciclo regrava o dict e apagava o giro. `_reapply_male_hands` recoloca o osso e o curl depois do sample, senão a mão abre no quadro seguinte.

## Pé — não fechado

Osso do pé a 45 mm do volume, dedo do pé a 58 mm. Sentei e o repouso fechou em 0,0003 mm, mas na amazon agachada a sola continuou a −32 mm e depois −45 mm com o osso em +9 a +18 mm. O quadro não mostrou os dedos do pé. O GLB do pé não entrou. O plantio antigo só descia e, quando o osso já estava abaixo de zero, desistia.



Pés, clipping exato, lateral da glande e eixo da ass não fecharam nesta gravação.


## Rodada 2eff778 — dedos e pés (2026-12-16)

### Dedos — diagnóstico, não integrado
Controle sem pose no `male.glb`, malha `body.008`:
- Os pesos existem. O conjunto do indicador direito tem 33×34×19 mm, não é a mão inteira.
- O osso `DEF-f_index.01.R` nascia 130 mm abaixo desse conjunto. O bind no repouso fecha (erro 0,0002 mm): a fórmula `osso_global * bind * vértice` reproduz o vértice.
- Giro local X (o que o palco usava) não muda a silhueta: é torção. Giro local Z, com o osso 130 mm fora, abre alavanca e explode a mão.
- Variante 2, nesta data: curl Z ainda aberto. Superado na rodada seguinte: com o osso sentado, o giro que fecha é o X local (ponta anda 69 mm).

### Pés da amazon — integrado
Joelho só, sinal que desce, para em y=0,02, aborta se passar de 0 ou se a pelve mover.
Medido: pé L 104,5 → 15,1 mm, pé R 104,5 → 16,4 mm. Pelve dele no mesmo lugar (194 mm dela). A peça não foi solta.
A folha `folha_amazon_pes.png` não prova sola: não tem chão desenhado e mede o osso. Correção medida depois: com o chão em y=0, a sola da malha (vértices de pé/canela) fica em −130 mm, o osso `DEF-foot` em +15 mm. A sola está ~145 mm abaixo do osso — o mesmo tipo de bind fora do volume dos dedos. O joelho que desce o osso enfia a sola no chão. Não está plantado.

### Não fechado nesta rodada
Interpenetração exata, lateral da glande e o eixo do rosto na ass. A glande não é o osso `DEF-Bone.002` (o palco já mede a glande 56–106 mm além dele). Sem prova no S25.

## Clipping exato — medido, não corrigido

Todos os vértices da pele dele (`body.008`, 32725) contra todos os triângulos da pele dela (`body.011` superfície 0, 24927). Dentro = lado interno da normal, até 8 cm da superfície. Fases t = 0, 0,25, 0,5 e 0,75. A cabeça dela não entrou no teste.

| pose | pior mm | vértices no pico | onde |
|---|---|---|---|
| cum | 73 | 4022 em t=0 | pelve, y 0,43 |
| amazon | 80 | 2862 em t=0 | tronco/quadril |
| ass | 80 | 1715 em t=0 | tronco, y 0,51 |
| titjob | 77 | 3263 em t=0,75 | peito, y 1,28–1,49 |
| boner | 78 | 835 em t=0,75 | quadril |
| ride | 61 | 2873 em t=0,25 | pernas, y 0 |
| blow | 0 | 0 nas quatro fases | corpo fora do tronco dela |

Afastei o nó dele e a peça 5 cm para não soltar a base. `global_position +=` leu de volta o mesmo ponto e a malha não andou. Não integrei. Canal, garganta e a peça não mudaram: a mira em t=0 põe a glande no eixo por construção (lateral 0, profundidade = o alvo autorado, 55–95 mm). Isso não é medida nova da malha da glande.
