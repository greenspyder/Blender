# 0.0.5 — poses do 0.1 para a física do motor

Ordem de Lucas (2026-12-18): antes de qualquer alteração, considerar
se é papel da física do motor ou se é pose. Parecer a referência
adaptando pro nosso 3D, não copiar o 2D literal. Boca no blow não
lia aberta; olho grande/visível/semicerrado, franja sem cobrir.

## Sistema

`ui/menu_v2/contact_physics.gd`: canais mola-amortecedor
(semi-implicit Euler, passo fixo 240 Hz com acumulador, limites
anatômicos projetados — restrição geométrica estilo PBD/Jakobsen).
Alvos derivados do contato medido: profundidade, diâmetro local,
lateral, velocidade assinada, lubrificação, fricção, controles do
jogador por lado, velocidade do corpo. Pose continua alvo autorado;
contato decide abertura, selo, massa, lag e reação.

Canais: boca aberta, bochecha, língua, saliva, pálpebra (teto
0,72 — olho nunca apaga), nádega L/R (partem lateral pelo
diâmetro + controle, nunca afundam), seio L/R (aperto deliberado;
titjob sem aperto inicial forçado), cabelo/roupa (lag contra a
velocidade do corpo), apoio, mão-massa (agarre), fluido
(gravidade), reação (magnitude comprimento+grossura, não tempo).

Já existiam e seguem: parede vaginal/garganta por contato
(`canal_wall.gd`, garganta/canal esticando), ereção por
atrito+lubrificação (`erection_model.gd`), peça em linha reta com
limite/resistência e entrada desalinhada bloqueada (desliza sobre
a pele até a entrada), híbrido de apoio (`hybrid_controller.gd`).

## Aplicação nesta rodada

- Mandíbula/lábios/língua/bochecha do blow dirigidos pelos canais
  físicos, não pela fase autorada; massas labiais superior/inferior
  e cavidade oral escura seguindo a haste real (abertura lendo no
  perfil 3D, sem fio rosa solto do anel sozinho).
- Pálpebra semicerrada pela reação física; olho maior e franja sem
  cobrir na forma da malha (bake).
- Nádega/seio/abertura: rolamento, giro, escala e morph dirigidos
  pelos valores físicos (mola de contato), controles por lado.
- Saliva/fluido/ereção/reação alimentados pelo mesmo estado.

## Fontes

- Position Based Dynamics (Müller et al.): restrição geométrica
  projetada, estável sem passo minúsculo —
  https://www.mysimulator.uk/content/articles/pbd-cloth.html
- Verlet + constraint relaxation (Jakobsen) p/ cabelo/roupa —
  https://www.mysimulator.uk/content/articles/cloth-simulation.html
- Semi-implicit Euler + acumulador de passo fixo (Fiedler) —
  https://graphics.taosengine.com/30_physics.html

## Resultado lido na folha (Godot real, retrato 720x1280)

- Olho maior/visível/semicerrado, franja sem cobrir e sem buraco de
  escalpo (bake EYE_X1.85/EYE_Y1.65, FRINGE_DROP-0.035, NOTCH0.016,
  A=0.13; reimport necessário — cache .godot segurava GLB velho).
- Câmera blow retrato orbita 3/4 e recua: cabeça inteira, boca no
  quadro, patch fora do rodapé.
- Variantes rejeitadas: massas labiais/cavidade (oval rosa na
  bochecha, cogumelo, pétala branca, fenda escura) — abertura lê na
  mandíbula/lábios/bochecha físicos, sem geometria solta.
- Residual honesto: fio rosa do selo ainda lê mais que lábio aberto
  no perfil; profundidade blow 139,9/61,5 mm, lateral 3,2/3,4 mm
  (base 142,0/63,4, lateral 0,0/0,2) — entrada move com a abertura
  física, compensação de mira é a próxima frente. Ride 92,4/9,4.
- Testes: contact_physics (novo) + blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract PASS.

## 0.0.5b — compensacao de mira, labio em massa, olho

- Compensacao de mira: snapshot do centro dos labios antes da
  fisica mandibula/labios, delta depois translada peca+masculino
  (sem girar, base x pelve constante, teto 20 mm). Medidas
  recuperadas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6 graus (base 5fcb3c83: 139,9/61,5, lateral 3,2/3,4).
  Ride 92,5/9,4 inalterada.
- Labio palido em massa: tubo do selo superior/inferior mais
  cheio (0,085+0,195) e cor palida (0,95/0,73/0,69), bochecha
  acompanha mais (follow -24/-56 mm, bulge 20 mm pelo canal
  fisico). Pads labiais testados de novo (largos e curtos):
  discos rosa soltos acima/abaixo da haste — rejeitados, massa
  vem do tubo seguindo o contato, nao de geometria solta.
- Olho grande/visivel: bake EYE_X2.05/EYE_Y1.90, franja
  DROP-0.048/NOTCH0.022 sem cobrir; defaults reproduzem o GLB
  por md5. Bake tinha erro de sintaxe (comentario dentro do
  array do olho) — corrigido preservando a semantica (defaults
  reproduziam o GLB anterior por md5 antes da mudanca).
- Variantes renderizadas/lidas no Godot real (funda+rasa):
  A mira (medidas voltam), B pads largos (disco/cogumelo,
  rejeitada), C pads curtos (discos soltos, rejeitada),
  D tubo em massa + bochecha (ganho), E olho/franja (ganho),
  F final D+E com formula do tubo corrigida.
- Testes PASS: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: boca le aberta no selo com crescente labial
  mais cheio, mas ainda fino no perfil; olho maior/visivel no
  frontal, fenda no perfil do blow sob a franja domo; sistemas
  de fisica seguem fila sistema a sistema (saliva/fluido/
  cabelo/roupa/apoio/mao-massa com canais parciais).

## 0.0.5c — sistemas saliva/fluido/cabelo/roupa/apoio/mao-massa, olho/franja

- Lucas: olho nao aparecia (fenda sob franja domo). Causa: layer
  traseira da franja alta (LAYER_HM 3,75) + borda cobrindo meio
  olho + palpebra fisica fechando ate 0,72. Bake: EYE 2,20/2,20,
  FRINGE_DROP -0,062, NOTCH 0,028, FRINGE_H 0,062, LAYER_HM 2,6
  (domo baixo, borda acima do olho, sem buraco de escalpo).
  Variante B (LAYER 1,8/H 0,055) expos escalpo/testa em blocos —
  rejeitada, cuidado com o feio. A (so olho/borda) ganho parcial.
- Palpebra fisica: alvo 0,16+estimulo*0,34, teto 0,50 —
  semicerrado sem virar fenda; olho grande/visivel e regra.
- Saliva/fluido: canal fisico saliva dirige molhado/alpha do fio,
  canal fluido (gravidade) dirige queda da gota e fio do queixo —
  nao mais so lubrificacao/fase autorada.
- Cabelo/roupa: lag secundario dos canais hair/cloth aplicado na
  cabeca (teto pequeno, contra velocidade do corpo); apoio segue
  hibrido + canal support; mao-massa: dedos dele fecham pela
  pressao fisica (hand_mass) sobre o curl autorado.
- Boca: tubo do selo superior/inferior mais em massa
  (0,095+0,235) — crescente mais cheio no perfil, ainda fino:
  residual nomeado, proxima rota massa labial seguindo bochecha.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Diff final x base >10: funda 24.388,
  rasa 29.384, frontal 2.274 px.

## 0.0.5d — massa labial seguindo a bochecha, olho na fonte

- Pesquisa: contato facial como corpo macio com restricao de
  contato/volume (IPC/Projective Dynamics, Li et al.
  https://arxiv.org/pdf/2312.02999; tecido macio com preservacao
  de volume, Sheen et al.
  https://elrnv.com/projects/volume-preserving-simulation-of-soft-tissue-with-skin/).
  Aplicado no nosso canal fisico: massa deslocada pelo contato
  aparece ao redor do selo (bochecha), nao some nem vira fio.
- Olho na fonte: EYE 2,20/2,20 lia cacos horizontais sob a
  franja (Lucas: cade o olho). Bake EYE 1,60/1,50, franja
  DROP -0,048/NOTCH 0,020/H 0,066/LAYER 3,0: olho limpo,
  grande/visivel/semicerrado no frontal e no perfil do blow,
  franja sem cobrir. Variante B (1,85/1,75) fragmentou de novo
  — rejeitada. Defaults reproduzem o GLB por md5 4f9023b2.
- Labio em massa seguindo a bochecha (contato runtime): tubo do
  selo 0,115+0,260, secao axial 1,00, tilt 0,26, centro
  0,83/0,87 rumo a bochecha, cor palida; bochecha bulge 23 mm
  e follow -28/-60 mm pelo canal fisico. Variante C forte
  (tubo 0,130+0,300) virou oval rosa — moderada pra D.
- Titjob: camera mais frontal (-0,55/1,62/2,35) bloqueada pelo
  encosto — rejeitada e revertida; oclusao segue residual.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Diff final x base >10: funda 20.072,
  rasa 24.204, base 3.657, titjob 13.459 px.
- Testes PASS: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: boca le aberta com crescente labial mais
  cheio, ainda fino no perfil; olho planar na malha; titjob
  massa dele fecha a direita; sistemas seguem fila.

## 0.0.5e — labio perfil, olho menos planar, titjob massa direita, reacao

- Labio no perfil (contato runtime): secao axial do tubo do selo
  mais cheia (axial 1,00->1,18, costas 0,35->0,45, tubo
  0,120+0,270). Variante A forte (0,125+0,285, axial 1,30) lia
  bolha rosa — moderada. Boca le aberta com crescente mais cheio
  nas duas fases, ainda fino no perfil (residual).
- Olho menos planar na fonte: EYE_CURVE 0,014->0,030 (bulge
  esferico maior) + franja DROP -0,048->-0,054 sem cobrir; olho
  grande/visivel/semicerrado no frontal, perfil e titjob.
  Defaults do bake reproduzem o GLB por md5 973859f2.
- Titjob massa direita: camera lateral (-1,15/1,80/1,95, mira
  1,05/-0,18) — ela maior, rosto/seios/peca legiveis, massa dele
  cortada na borda direita. Variante C frontal/alta
  (-0,65/1,90/2,20) encosto dominava a direita — rejeitada.
- Sistema: canal reaction (magnitude comprimento+grossura, nao
  tempo) estava calculado e nao aplicado; agora sobrancelha sobe
  e cabeca arqueia pelo canal fisico, teto pequeno, rosto
  intacto. Support segue hibrido; fila sistema a sistema segue.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Diff final x base >10: funda 11.439,
  rasa 11.330, base 2.519, titjob 330.197 (camera), ride 3.701.
- Testes PASS: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: labio ainda crescente fino no perfil; olho
  desenho na malha (curva maior, nao olho 3D); titjob tronco/
  coxa dele ainda fecham o centro a direita; franja domo alto;
  blush localizado; mancha da coxa na opening.

## 0.0.5f — apoio/fluido/mao-massa aplicados, labio perfil, olho, titjob

- Fisica x pose (Lucas): apoio era canal calculado e nao aplicado
  (input fixo 1.0). Agora support por pose (cadeira 0.9, chao 1.0)
  e assentamento aplicado: spine.001/.002 sag pela mola do canal
  + carga da velocidade do corpo, fora do blow (mira compensada).
  Mao-massa: alem dos dedos fechando, a massa do seio denta sob a
  pressao fisica (escala achata e espalha, volume desloca).
  Fluido: gravidade do canal estica o fio de saliva alem da queda
  da gota/fio do queixo ja aplicados.
- Camera blow retrato: boca caia na borda esquerda com topo vazio.
  Mira y-0.075/x+0.05, fov 39 — boca dentro do quadro nas duas
  fases. Variante A forte (y-0.17/x-0.16/fov42) expos patch
  vermelho e cortou a boca — rejeitada, cuidado com o feio.
- Labio no perfil: balao rosa na bochecha (tubo 0.120+0.270,
  avanco -0.46) -> tubo 0.105+0.230, axial 1.05, avanco -0.34,
  cor mais palida. Crescente menor, ainda fino (residual).
- Olho na fonte: EYE 1.50/1.42, CURVE 0.022, franja DROP -0.060
  NOTCH 0.016 sem cobrir; defaults reproduzem GLB md5 dbaab170.
- Titjob: camera (-1.30/1.72/1.78, mira -0.05/1.08/-0.24) — ela
  maior, olho/seios legiveis, mesa menor; perna dele segue na
  diagonal central (residual).
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,4-92,5/9,4. Testes PASS: contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: olho ainda cacos sob a franja no perfil do
  blow; labio crescente fino; titjob perna dele no centro; ride
  ele sem rosto/braco legivel; franja domo; mancha coxa opening.

## 0.0.5g — olho menor equilibrado, camada da franja, labio, perna titjob

- Lucas: olho grande demais, reduzir com equilibrio visivel
  semicerrado adaptando a ref pro 3D. Causa dos cacos no perfil:
  a folha traseira da franja (LAYER_DROP 0,016, borda y~1,666)
  ficava abaixo da borda da franja (y~1,742) cruzando olho/testa.
- Variantes Godot real: A camada sobe forte (-0,040) expos
  triangulo preto na testa e olho enorme — rejeitada; B olho
  1,28/1,18 + camada -0,020 ainda grande; C 1,15/1,05 +
  camada -0,010 equilibrado; D final 1,05/0,98 + camada -0,006
  + franja DROP -0,040 NOTCH 0,012 — olho menor, visivel
  semicerrado no perfil/frontal/titjob, triangulo quase coberto.
  Defaults reproduzem GLB md5 3ac67649.
- Labio: formula do tubo estava comentada no meio da linha
  (tubo uniforme 0,335 ate nas comissuras = crescente rosa).
  Restaurada: massa em cima/baixo (0,085+0,210*|sa|^1,5),
  comissura fina seguindo a bochecha, contato runtime.
- Titjob: perna dele yaw 0,52->0,62, coxa desce (L -0,06/R 0,30),
  canela ajustada, pe no banco — sai um pouco do centro.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4.
- Residual honesto: olho desenho planar na malha, cacos nos
  cantos externos no frontal; labio ainda crescente fino no
  perfil; titjob tronco/perna dele ainda no centro a direita;
  franja domo; mancha coxa opening; sistemas seguem fila.

## 0.0.5h — olho equilibrado na fonte, jiggle de seio fisico

- Lucas: olho grande demais. Medido: amendoa 62 mm de largura,
  centro em +-72 mm, bulge EYE_CURVE 22 mm — oval branco saliente
  pra fora do rosto. Variantes Godot real: A menor+bulge menor
  (ainda oval); B amendoa 38 mm (EYE 0,62/0,92), centro +-55 mm
  (EYE_IN 0,017), iris 0,82 (socket palido exposto); C/D socket
  pequeno (arco preto); sonda sem cilio/sobrancelha/sombra: arco
  preto persiste = buraco da pele do rosto; E cilio fino
  (LASH_Y 0,45) nao era a causa; F socket tom de pele pequeno;
  G final socket cobre o buraco em tom de pele (SOCK 0,78/1,05,
  IN 0,010, cor 0,94/0,74/0,62) + olho B — olho menor, visivel
  semicerrado no perfil/frontal/titjob, oval saliente e arco
  preto quase fora. H socket com fade expos o buraco — rejeitada.
  Defaults do bake reproduzem o GLB por md5 e61ddc54.
- Fisica sistema restante: canal breast_jiggle subamortecido
  (k90/c6) com alvo pela velocidade do corpo, aplicado na escala
  do seio com volume conservado (y sobe, x/z compensam). Pose
  segue alvo; balanco e do motor.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Testes PASS: contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: olho desenho planar na malha, socket oval
  em tom de pele ainda legivel no frontal; labio crescente fino
  no perfil; titjob tronco/perna dele no centro a direita;
  franja domo; mancha coxa opening; sistemas seguem fila.

## 0.0.5i — labio em massa, titjob perna, jiggle de nadega fisico

- Fisica x pose: labio e contato runtime (tubo do selo segue a
  haste/bochecha), titjob e encenacao (alvo), balanco da nadega
  e do motor. Variantes Godot real: A labio tubo
  0,100+0,260*|sa|^1,5, secao axial 1,25 — crescente mais cheio
  nas duas fases sem virar bolha/fio, ganho modesto; B socket
  menor+claro (SOCK 0,72/0,98 cor 0,97/0,82/0,70) expos oval
  palido no frontal — rejeitada; C socket maior+claro
  (0,85/1,12) oval palido pior — rejeitada, socket da 0.0.5h
  fica; D final A + titjob perna dele yaw 0,72/coxa
  -0,10/0,36/canela -0,18/-0,50 (pe no banco, centro direito
  abre um pouco) + canal buttock_jiggle subamortecido (k70/c5,
  alvo pela velocidade do corpo) aplicado na escala da nadega
  com volume conservado.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Diff final x base >10: funda 1.730,
  rasa 806, titjob 42.729, ride 4.000 px. Testes PASS:
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: labio ainda crescente fino no perfil;
  olho desenho planar, socket oval em tom de pele no frontal;
  titjob tronco/perna dele ainda no centro a direita; franja
  domo; mancha coxa opening; sistemas seguem fila.

## 0.0.5j — labio em massa moderado, titjob perna, cabelo fisico

- Fisica x pose: labio e contato runtime seguindo haste/bochecha;
  titjob e encenacao (alvo); balanco do cabelo e do motor.
  Variantes Godot real: A labio forte (tubo 0,095+0,290, axial
  1,45) lia bolha rosa na funda — moderada pra A2 (0,100+0,275,
  axial 1,35), crescente mais cheio nas duas fases sem bolha/fio;
  B olho na fonte (EYE_Y 1,00, LASH_Y 0,38, SOCK_Y 1,10) quase
  nao mudou e o socket oval apareceu mais no frontal — rejeitada,
  olho equilibrado da 0.0.5h fica (Lucas: grande demais antes);
  C final A2 + titjob perna dele yaw 0,85/coxa R 0,44/canela
  R -0,56 (pe no banco, centro direito abre um pouco) + canal
  hair subamortecido (k35/c3) com lag aplicado maior (0,032) —
  cabelo balanca e assenta pela velocidade do corpo.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4. Testes PASS: contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: labio ainda crescente fino no perfil; olho
  desenho planar, socket oval em tom de pele no frontal; titjob
  tronco/perna dele ainda no centro a direita; franja domo;
  mancha coxa opening; sistemas seguem fila.

## 0.0.5k — labio menos bolha, olho menor, titjob perna, roupa fisica

- Fisica x pose: labio e contato runtime seguindo haste/bochecha;
  olho e forma da fonte; titjob e encenacao (alvo); balanco da
  roupa e do motor. Variantes Godot real: A labio tubo
  0,095+0,260, secao axial 1,28, borda interna mais palida —
  crescente menos bolha nas duas fases, ganho modesto; B olho na
  fonte EYE_Y 0,86/LASH_Y 0,32/SOCK_Y 0,98 (Lucas: grande
  demais) — olho menor, visivel semicerrado no perfil/frontal/
  titjob, sem caco novo; C final A+B + titjob perna dele yaw
  0,98/coxa R 0,52/canela R -0,62 (pe no banco, centro direito
  abre um pouco) + canal cloth subamortecido (k40/c4) aplicado
  na cintura/saia contra a velocidade do corpo. Defaults do
  bake reproduzem o GLB por md5 ac371d5a.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,4/9,4. Diff final x base >10: funda 2.202,
  rasa 1.178, base 385, titjob 40.152, ride 4.269 px. Testes
  PASS: contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: labio ainda crescente fino no perfil; olho
  desenho planar, caco preto no canto externo e socket oval em
  tom de pele no frontal; titjob tronco/perna dele ainda no
  centro a direita; franja domo; mancha coxa opening; sistemas
  seguem fila.

## 0.0.5l — caco do olho, labio perfil, titjob centro, coxa fisica

- Fisica x pose: labio/coxa sao contato/motor runtime; olho e
  forma da fonte; titjob e encenacao (alvo). Pesquisa: olho
  anime pede cilio superior curvo/grosso afinando, inferior
  fino/quebrado e iris sob a palpebra, sem caixa fechada
  (gootaku.com/blog/how-to-draw-anime-eyes); tecido macio
  conserva volume ao redor do contato
  (arxiv.org/pdf/2109.01170); encenacao de dois corpos pede
  zonas/silhuetas distintas e limite de oclusao
  (bouncingballacademy.net/resources/staging.html).
  Variantes Godot real: A labio perfil tubo
  0,082+0,235*|sa|^1,7, centro 0,98/0,90, avanco -0,27,
  secao axial 1,12, borda interna mais palida — menos bolha,
  ganho modesto, selo aberto mantido; B olho fonte
  EYE 0,58/0,82, EYE_IN 0,020, LASH_Y 0,20, SOCK 0,72/0,92
  (Lucas: grande demais) — menor, visivel semicerrado, caco
  externo reduzido mas residual; C socket maior/palido
  (0,88/1,08, cor 0,96/0,78/0,66) expos oval palido no
  frontal e nao matou o caco — rejeitada; D titjob camera
  lateral (-1,45/1,78/1,62, mira -0,08/1,08/-0,20) — canela
  dele sai p/ a borda, centro/seio/peca leem melhor, sem
  aperto inicial; E canal thigh_jiggle subamortecido
  (k55/c5, alvo pela velocidade do corpo) aplicado na coxa
  com volume conservado e comprimento/apoio intactos.
  Defaults do bake reproduzem o GLB por md5 fa2f7ccf.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0, dobra
  6 graus; ride 92,5/9,4.
- Residual honesto: labio ainda oval/crescente rosa no perfil
  com fio de saliva; olho desenho planar, caco preto no canto
  externo e socket oval em tom de pele no frontal; titjob
  tronco/cadeira dele ainda fecham a direita; franja domo;
  mancha coxa opening; sistemas seguem fila.

## 0.0.5m — sondas caco/saliva/labio, titjob perto

- Fisica x pose: labio/saliva sao contato runtime; olho/socket
  e forma da fonte; titjob e encenacao (alvo). Sondas Godot
  real: caco preto do canto externo persiste sem face_lash e
  sem face_low/face_lid, cresce sem socket/brow_fill (discos
  pretos no frontal) — e borda do buraco da pele, socket cobre.
  Sem LipRing o oval rosa some; sem Saliva o fio persiste
  (lingua/fluido). Variantes: A socket forte SOCK_X0,88/
  IN-0,004 expos discos palidos no frontal — rejeitada;
  B socket moderado 0,80/0,004 cor 0,95/0,77/0,65 — caco
  menor no perfil, oval moderado no frontal; C labio tubo
  0,075+0,205 axial1,00 + saliva fio/queixo curtos e alpha
  menor — oval menor, fio sem icicle, selo aberto mantido;
  D titjob camera perto (-1,30/1,70/1,45, mira
  -0,05/1,05/-0,18) — ela maior, cadeira sai do centro.
  Defaults do bake reproduzem o GLB (md5 no relatorio da
  rodada em scratch).
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6 graus; ride 92,5/9,4.
- Residual honesto: caco menor mas presente, socket oval no
  frontal, labio ainda crescente/oval rosa no perfil, fio de
  saliva presente, titjob cadeira/massa dele a direita,
  franja domo, mancha coxa opening; sistemas seguem fila.

## 0.0.5n — buraco pele/socket, olho menor, labio/saliva, titjob

- Fisica x pose: labio/saliva/lingua sao contato runtime
  seguindo haste/bochecha; olho/socket e forma da fonte;
  titjob e encenacao (alvo). Variantes Godot real: A socket
  largo/chato SOCK 0,84/0,88 IN 0,008 cor pele — cobre a
  borda do buraco sem oval forte, ganho modesto; B A + olho
  menor EYE 0,54/0,78 LASH 0,16 (Lucas: grande demais) —
  visivel semicerrado, caco menor; C socket com fade expos
  buraco escuro em discos no frontal/perfil — rejeitada,
  cuidado com o feio; D final B + labio tubo
  0,068+0,185 axial 0,92, saliva fio/queixo curtos e alpha
  menor, lingua menor/recolhida — oval rosa menor, fio sem
  icicle, selo aberto mantido; titjob camera perto
  (-1,22/1,66/1,38, mira -0,02/1,04/-0,16) ela maior,
  cadeira na borda. Defaults do bake reproduzem o GLB por
  md5 d8ece2be.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6 graus; ride 92,5/9,4. Diff final x base >10:
  funda 1.346, rasa 1.440, base 510, titjob 301.795 px.
  Testes PASS: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: caco preto menor mas presente no canto
  externo, socket oval moderado no frontal, labio ainda
  crescente/oval rosa no perfil, fio de saliva presente,
  titjob cadeira/massa dele a direita, franja domo, mancha
  coxa opening; sistemas seguem fila.

## 0.0.5o — olho menor, caco/socket, labio/saliva, titjob

- Fisica x pose: labio/saliva sao contato runtime seguindo
  haste/bochecha; olho/socket e forma da fonte; titjob e
  encenacao (alvo). Variantes Godot real: A socket alto
  SOCK 0,80/1,02 IN 0,010 — caco quase igual, insuficiente;
  B socket largo SOCK 0,90/0,96 IN 0,012 — oval frontal
  menor; C B + olho menor EYE 0,50/0,72 LASH 0,12 (Lucas:
  grande demais) + labio tubo 0,062+0,172 axial 0,88,
  saliva fio/queixo curtos e alpha menor — oval rosa menor,
  fio sem icicle, selo aberto mantido; D final C + titjob
  camera (-1,18/1,64/1,34, mira -0,01/1,05/-0,15) ela maior
  sem cortar a cabeca (perto demais cortava, revertido).
  Defaults do bake reproduzem o GLB por md5 793e2105.
- Medidas: funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6 graus; ride 92,5/9,4. Diff final x base >10:
  funda 2.467, rasa 1.525, base 620, titjob 183.944 px.
  Testes PASS: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: caco preto menor mas presente no canto
  externo, socket oval moderado no frontal, labio ainda
  crescente/oval rosa no perfil, fio de saliva presente,
  titjob cadeira/massa dele a direita, franja domo,
  mancha coxa opening; sistemas seguem fila.

## 0.0.5p — formulas labio/saliva restauradas, socket menor
- Achado: comentario no meio da linha anulava de novo a formula
  do tubo do selo (uniforme 0,234 = oval rosa), o *sb da secao
  axial, o multiplicador fisico do alpha da saliva e o termo
  de gravidade do fio. Restaurados de verdade, comentarios em
  linha propria: tubo 0,055+0,160*|sa|^1,7 (massa cima/baixo,
  comissura fina seguindo a bochecha, contato runtime).
- Variantes Godot real: A socket SOCK_X0,94/IN0,004 oval largo
  no frontal e caco igual — rejeitada. B formulas restauradas:
  oval menor, fio de saliva sem icicle na funda. C B + socket
  SOCK_Y0,88 + camera titjob perto cortou o topo da cabeca —
  camera revertida. Final B + SOCK_Y0,88 (defaults do bake
  reproduzem GLB md5 fecaa212).
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra
  6; ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual: caco preto presente, socket oval moderado, labio
  ainda crescente rosa no perfil, titjob massa dele a direita,
  franja domo, mancha coxa opening.

## 0.0.5q — caco/olho, labio/saliva por gravidade, titjob

- Fisica x pose: labio/saliva sao contato runtime; olho/socket
  e forma da fonte; titjob e encenacao (alvo autorado, sem
  aperto inicial). Pesquisa: olho assenta em socket com
  palpebras envolvendo o globo e iris parcialmente sob a
  palpebra superior (https://reformsculpt.com/blog/how-to-sculpt-eyes);
  saliva e filamento viscoelastico que afina, forma contas e
  rompe ao esticar (https://news.mit.edu/2010/physics-saliva-0811);
  dois corpos pedem zonas/silhuetas distintas, espaco negativo
  e limite de oclusao (https://bouncingballacademy.net/resources/staging.html).
- Variantes Godot real: A olho/socket EYE0,56/0,78 IN0,022
  LASH0,16 SOCK0,84/0,82 IN0,016 cor0,93/0,72/0,60 — socket
  oval menos saliente no frontal, olho visivel semicerrado no
  perfil/frontal/titjob, sem voltar ao tamanho que Lucas
  julgou grande demais. B saliva: fio/gota/fio do queixo
  presos ao labio inferior e orientados pela gravidade do
  mundo, afinando ao esticar/romper, alpha/emissao menores;
  leitura quase igual sozinha. Sondas: gancho branco do blow
  persiste sem Saliva e sem TongueTip, some sem LipRing — era
  o anel. C labio: tubo 0,050+0,142, centro avanca menos,
  tilt 0,18, cores menos brancas — gancho menor, selo aberto
  mantido. D final C + material do labio rugoso/sem especular
  branco + titjob camera (-1,30/1,72/1,48, mira
  -0,03/1,10/-0,16) cabeca mais inteira e zonas separadas.
  Defaults do bake reproduzem o GLB final por md5.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra
  6; ride 92,5/9,4. Testes PASS: contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: caco preto ainda presente no canto externo
  do olho no perfil, socket oval moderado no frontal, labio
  ainda crescente rosa com fio no perfil, titjob braco dela e
  massa/cadeira dele ainda fecham a direita, franja domo,
  mancha coxa opening; sistemas seguem fila sistema a sistema.

## 0.0.5r — olho asset CC0 direto, labio/saliva, titjob braco

- Lucas: olho ainda nao bom, baixar mesh so do olho semelhante a
  ref e usar direto. Pesquisa de licenca: Sketchfab CC-BY exige
  credito e download com conta; Mint CC0 mas olho low-poly
  turquesa/realista e cabeca anime sem olhos; MakeHuman core
  assets CC0 (https://static.makehumancommunity.org/about/license.html),
  header CC0 no proprio .obj. Baixado so o olho:
  makehuman/data/eyes/low-poly/low-poly.obj (96 verts, camada
  unica) em malha34/eye_cc0/ com licenca junto.
- Adaptacao 3D (nao copiar 2D): globo achatado em amendoa
  36x22x14mm em +-55mm, textura anime pintada no mesmo layout UV
  do asset (iris marrom grande, esclera rosada da ref, sombra de
  palpebra semicerrado, brilhos), primitiva skinned no head.002
  pelo bake; olho/iris/pupila desenhados saem, socket/cilio
  assados seguem cobrindo a borda do buraco da pele.
- Variantes Godot real: A olho/socket desenhado menor (ganho
  modesto, caco igual); B labio contato comissura fina/tilt menor
  (gancho menor, selo aberto); C titjob camera (-1,38/1,76/1,40)
  espaco negativo braco/tronco (silhueta/espaco negativo:
  https://sarahclaritystudios.com/chapter-4-pose-readability-and-tangents/);
  D asset high-poly = oval branco sem iris (cornea na frente,
  UV no circulo branco da textura) rejeitada; E low-poly + flip
  V OBJ->glTF = iris marrom visivel frontal/perfil/titjob,
  socket oval some no frontal, sem voltar ao tamanho grande
  demais. F final = E, defaults do bake reproduzem GLB md5
  3ed6a3e5.
- Fisica x pose: labio/saliva contato runtime; olho e forma da
  fonte (asset na malha); titjob encenacao-alvo sem aperto
  inicial; sistemas seguem fila sistema a sistema.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: caco preto no canto externo segue (cilio/
  borda socket), olho globo low-poly facetado de perto, labio
  ainda crescente rosa no perfil com fio, titjob braco dela
  cruzando seios e massa dele a direita, franja domo, mancha
  coxa opening. Sem prova no S25; 0.1/0.0.5 abertos.

## 0.0.5s — olho da Hibana de volta, asset rejeitado por Lucas

- Lucas: olho asset mais feio; usar o mesmo olho castanho da
  Hibana adaptado/melhorado e integrado. Pesquisa: palpebra
  envolve o globo, iris parcialmente sob a palpebra superior,
  canto externo sem pole/pinca (https://reformsculpt.com/blog/how-to-sculpt-eyes);
  olho anime achatado evita olhar vesgo de esfera
  (https://blenderartists.org/t/its-manga-thyme-eye-setup/420312/10).
- Variantes Godot real: A asset subdividido/menor (MH_EYE_SUBDIV=2,
  33x19x12mm, cilio sem asa) — silhueta lisa mas segue redondo
  arregalado, rejeitada pelo julgamento de Lucas. B olho Hibana
  EYE0.60/0.84 — quase fechado no perfil. C olho Hibana
  EYE0.58/1.15 IN0.020 iris1.00, cilio LASH_X0.78/Y0.08, sombra
  palpebra LID_Y0.55/UP0.004, socket SOCK0.84/0.90 — castanho
  semicerrado visivel frontal/titjob, iris no perfil, sem
  arregalar. D final C (defaults do bake, MH_EYE=0; asset CC0
  fica experimental) + labio contato comissura fina/tilt0.10 +
  titjob camera (-1.46/1.72/1.32) braco dela abre do peito.
  Textura extraida do asset removida do jogo.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho ainda desenho planar na malha, fenda e
  caco preto no canto externo no perfil do blow; labio crescente
  rosa no perfil com fio; titjob braco dela ainda cruza os seios
  e massa dele a direita; franja domo; mancha coxa opening.
  Sem prova no S25; 0.1/0.0.5 abertos.

## 0.0.5t — olho castanho da Hibana no perfil, caco menor

- Lucas: olho asset mais feio; usar o olho castanho da Hibana
  adaptado/melhorado. Fisica x pose: olho e forma da fonte;
  labio/saliva contato runtime; titjob encenacao-alvo sem aperto.
- Variantes Godot real: A sombra palpebra sobe (LID_Y0.40/UP0.010,
  iris1.12, EYE_Y1.05) — quase igual no perfil. B A + cilio sem asa
  LASH_X0.55 + EYE_X0.64 — caco igual (nao era cilio). Sonda sem
  sobrancelha (SKIP=face_brow) — caco persiste: borda do buraco da
  pele. C B + socket SOCK0.88/1.00 IN0.012 cobrindo a borda —
  caco menor, iris castanha visivel na rasa, frontal sem arregalar
  nem voltar ao grande demais. D final C (defaults do bake
  reproduzem GLB por md5 91547005) + labio contato comissura mais
  fina (-0.075) e tilt0.06 + titjob camera lateral
  (-1.52/1.72/1.26) braco dela abre do peito.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho ainda desenho planar na malha, fenda na
  funda e caco preto menor no canto externo; labio crescente rosa
  no perfil com fio; titjob braco dela ainda cruza os seios e
  massa dele a direita; franja domo; mancha coxa opening.
  Sem prova no S25; 0.1/0.0.5 abertos.

## 0.0.5u — fenda da funda abre, caco coberto pelo socket

- Lucas: olho da Hibana castanho adaptado/melhorado, asset nao.
  Fisica x pose: olho/socket forma da fonte; labio/saliva contato
  runtime; titjob encenacao-alvo sem aperto inicial.
- Variantes Godot real: A olho EYE_Y1.25 LID_Y0.30/UP0.016 iris1.20
  — iris castanha visivel na funda (fenda abre) e na rasa, sem
  arregalar frontal. B A + socket SOCK_X0.98/IN0.006 cobrindo a
  borda do buraco da pele — caco triangular do canto externo some,
  fica linha fina de cilio. C final B (defaults do bake reproduzem
  GLB por md5 08f63066) + labio contato tubo 0.048+0.130 comissura
  -0.085 + titjob camera lateral (-1.58/1.74/1.20).
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho ainda desenho planar na malha; labio
  crescente rosa no perfil com fio; titjob braco dela ainda cruza
  os seios e massa dele a direita; franja domo; mancha coxa
  opening. Sem prova no S25; 0.1/0.0.5 abertos.

## 0.0.5v — bege dos lados do olho casa com a pele

- Lucas: olho flutuando de perto na animacao, bege dos lados
  descolado do rosto. Era o socket em tom bege claro sobre a pele.
- Variantes Godot real: A socket claro (0.98/0.84/0.74, SOCK_X0.92)
  — oval palido mais visivel, rejeitada. B socket rosado de sombra
  da pele (0.92/0.70/0.60, SOCK_X0.95) + EYE_CURVE0.004 menos bulge
  — bege dos lados some no blush/pele, iris castanha visivel
  funda/rasa/frontal, olho menos flutuante. C final B, defaults do
  bake reproduzem GLB por md5 a5d59fa2.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho ainda desenho planar na malha, socket
  oval moderado de perto; labio crescente rosa no perfil; titjob
  braco cruza seios; franja domo; mancha coxa opening. Sem prova
  no S25; 0.1/0.0.5 abertos.

## 0.0.5w — oval do socket menor, perfil da bunda redondo
- Lucas: desenho oval do olho ainda visivel, tirar oval socket
  integrar rosto; bunda frente/tras perfeita preservar, ajustar so
  lado/perfil.
- Variantes Godot real: A socket fade (SOCK_FADE, 0.88/0.90) expos
  buraco escuro frontal/perfil, rejeitada. B socket estreito
  (SOCK 0.85/0.82, cor 0.94/0.74/0.64) oval menor, iris castanha
  visivel. C/D campo buttock_flexion mais forte quase nao moveu:
  modulo esta LIMPA-OFF no palco, nao e a rota. E teto idem.
  F/G bojo posterior na fonte (BUTT_PROFILE 0.025/0.045, so z,
  x intocado): perfil ass/ride mais redondo, frente base e tras
  opening preservadas; G domo demais atras. H final B +
  BUTT_PROFILE 0.035 default bake (md5 953283a0) + labio contato
  tubo 0.052+0.136 comissura fina + titjob camera lateral
  (-1.64/1.76/1.14) braco abre.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5x — perfil da bunda na flexao, oval menor
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo; desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior redistribuido na fonte
  (BUTT_Y 0.95/SY 0.17/AX 0.10/SX 0.06, mesmo maximo 0.035, so z)
  quase nao moveu sozinho. B A + escala posterior do osso DEF-ass
  x1.10 so nas poses de flexao (ride/ass/amazon; base/opening
  intactos, frente/tras preservados) perfil ride/titjob mais
  cheio/redondo. C final B + socket estreito (SOCK 0.80/0.78
  IN 0.010 cor 0.93/0.71/0.62) oval menor frontal, labio contato
  tubo 0.048+0.128 comissura fina, titjob camera lateral
  (-1.72/1.80/1.06) braco abre. Defaults bake = final, md5
  7b795f34 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5y — perfil bunda flexao incl titjob, oval menor
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo; desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior redistribuido arco suave
  (BUTT_PROFILE 0.030/Y0.93/SY0.22/AX0.09/SX0.075, so z, x
  intocado) quase nao moveu sozinho. B A + escala posterior
  DEF-ass x1.14 nas poses de flexao ride/ass/amazon/titjob
  (titjob estava fora; base/opening intactos, frente/tras
  preservados) perfil titjob/ride mais cheio/redondo. C final B +
  socket estreito/rosado (SOCK 0.72/0.70 IN0.014 cor
  0.94/0.68/0.60) oval menor frontal, labio contato tubo
  0.045+0.120 comissura fina, titjob camera lateral
  (-1.80/1.84/0.98). Defaults bake = final.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5z — arco do perfil ride/titjob, oval menor, jiggle restaurado
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo (ride); desenho oval do olho ainda visivel.
- Achado: comentario no meio da linha engolia a multiplicacao do
  buttock_jiggle (fisica calculada e nao aplicada) — restaurada.
- Variantes Godot real: A bojo posterior mais alto/largo na fonte
  (BUTT_PROFILE 0.034/Y0.98/SY0.26, so z) + escala DEF-ass flexao
  1.14->1.10 (bico baixo vira arco, frente base intacta diff 86px).
  B A + socket estreito/rosado (SOCK 0.66/0.64 IN0.016 cor
  0.94/0.66/0.58) oval menor frontal + labio contato tubo
  0.042+0.112 comissura fina. C final B + titjob camera lateral
  (-1.88/1.88/0.90) perfil dela redondo. Defaults bake = final,
  md5 691a3b67 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5aa — arco perfil ride/titjob, oval menor, labio contato
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo (ride); desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior so z mais alto/estreito
  na fonte (BUTT_PROFILE 0.040/Y1.02/SY0.20/AX0.10/SX0.065;
  x intocado, frente base diff 363px) arco do perfil titjob/
  ride mais redondo sem bico. B A + socket estreito/rosado
  (SOCK 0.60/0.58 IN0.020 cor 0.93/0.64/0.56) oval menor
  frontal, iris castanha visivel. C final B + labio contato
  tubo 0.038+0.118 massa baixo/comissura fina (selo aberto
  mantido) + titjob camera lateral (-1.94/1.84/0.84).
  Defaults bake = final, md5 13578935 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5ab — arco perfil ride/titjob, oval menor, labio contato
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo (ride); desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior so z mais largo/liso na
  fonte (BUTT_PROFILE 0.044/Y0.99/SY0.26/SX0.070; x intocado,
  frente base diff 175px) arco titjob/ride mais redondo sem bico.
  B A + socket estreito/rosado (SOCK 0.54/0.52 IN0.024 cor
  0.92/0.62/0.54) oval menor frontal, iris castanha visivel.
  C final B + labio contato tubo 0.034+0.112 massa baixo/
  comissura fina (selo aberto mantido) + titjob camera lateral
  (-2.00/1.80/0.78). Defaults bake = final, md5 8d6b7453
  reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5ac — arco perfil ride/titjob, oval menor, labio contato
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo (ride); desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior so z mais largo/liso na
  fonte (BUTT_PROFILE 0.048/Y1.00/SY0.30/SX0.075; x intocado,
  frente base diff 294px) quase igual sozinho. B A + flexao
  DEF-ass 1.10->1.04 nas poses flexionadas (jiggle fisico segue
  multiplicando; bico baixo do perfil titjob/ride vira arco) +
  socket estreito/rosado (SOCK 0.48/0.46 IN0.028 cor
  0.91/0.60/0.52) oval menor frontal, iris castanha visivel.
  C final B + labio contato tubo 0.030+0.108 massa baixo/
  comissura fina (selo aberto mantido) + titjob camera lateral
  (-2.06/1.78/0.74). Defaults bake = final, md5 5217509b
  reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5ad — arco perfil ride/titjob, oval menor, labio contato
- Lucas: bunda frente/tras perfeita preservar, lado/perfil nao
  redondo (ride); desenho oval do olho ainda visivel.
- Variantes Godot real: A bojo posterior so z centrado mais
  baixo na fonte (BUTT_PROFILE 0.052/Y0.96/SY0.24/SX0.080;
  x intocado, frente base diff 205px) arco titjob/ride mais
  redondo, bico baixo. B A + socket estreito/rosado
  (SOCK 0.42/0.40 IN0.032 cor 0.90/0.58/0.50) oval menor
  frontal, iris castanha visivel. C final B + labio contato
  tubo 0.026+0.104 massa baixo/comissura fina (selo aberto
  mantido) + titjob camera lateral (-2.12/1.76/0.70).
  Defaults bake = final, md5 6443dd1f reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: oval socket menor mas presente de perto, olho
  desenho planar; perfil ride ainda achatado sob a massa dele;
  labio crescente rosa; titjob braco cruza seios; franja domo;
  mancha coxa opening. Sem prova S25; 0.1/0.0.5 abertos.

## 0.0.5ae — arco perfil bunda, labio comissura, titjob lateral
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica. Sonda olho (p/ Claude): sem face_low o
  caco preto do blow persiste = cilio (face_lash), nao low.
- Variantes Godot real: A bojo posterior so z mais largo/liso
  (BUTT_PROFILE 0.048/Y0.99/SY0.30/SX0.085; x intocado, frente
  base diff 163px) arco titjob/ride mais redondo. B forte/baixo
  (0.060/Y0.92/SY0.20) bico baixo pior, rejeitada. C final A +
  labio contato comissura fina positiva (tubo 0.022+0.100 massa
  baixo -0.016 comissura; antes -0.100 invertia o tubo) selo
  aberto mantido + titjob camera lateral (-2.18/1.74/0.66).
  Defaults bake = final, md5 42f59ea9 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho/caco cilio (frente do
  Claude), oval socket menor presente; perfil ride ainda
  achatado sob massa dele; labio crescente rosa; titjob braco
  cruza seios; franja domo; mancha coxa opening. Sem S25.

## 0.0.5af — arco perfil bunda, labio comissura, titjob lateral
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica.
- Variantes Godot real: A bojo posterior so z mais largo/liso
  (BUTT_PROFILE 0.052/Y1.00/SY0.34/SX0.090; x intocado, frente
  base diff 263px) arco titjob/ride mais cheio/liso. C final A +
  labio contato comissura fina positiva (tubo 0.020+0.096 massa
  baixo +0.020 comissura -0.012; runtime, nao forma congelada)
  selo aberto mantido + titjob camera lateral (-2.24/1.72/0.62).
  Defaults bake = final, md5 b61a9d71 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4-92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho (frente do Claude),
  oval socket menor presente; perfil ride ainda achatado sob
  massa dele; labio crescente rosa; titjob braco cruza seios;
  franja domo; mancha coxa opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ag — arco perfil bunda, labio comissura, titjob lateral
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica.
- Variantes Godot real: A bojo posterior so z mais largo/liso
  (BUTT_PROFILE 0.056/Y1.02/SY0.40/SX0.095; x intocado, frente
  base diff 363px) arco titjob/ride mais cheio/redondo. C final
  A + labio contato comissura fina positiva (tubo 0.018+0.092
  massa baixo +0.022 comissura -0.010; runtime, nao forma
  congelada) selo aberto mantido + titjob camera lateral
  (-2.30/1.70/0.58). Defaults bake = final, md5 f9b89e60
  reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho (frente do Claude),
  oval socket menor presente; perfil ride ainda achatado sob
  massa dele; labio crescente rosa; titjob braco cruza seios;
  franja domo; mancha coxa opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ah — arco perfil bunda, flexao sem esticar, labio, titjob
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica.
- Variantes Godot real: A bojo posterior so z mais alto/largo
  (BUTT_PROFILE 0.060/Y1.04/SY0.46/SX0.10; x intocado, frente
  base diff 311px) quase igual sozinho. C final A + escala
  vertical de flexao DEF-ass 1.04->1.00 (jiggle fisico segue
  multiplicando; bico baixo do perfil titjob/ride mais suave,
  arco mais redondo) + labio contato tubo 0.016+0.088
  comissura fina (runtime) + titjob camera lateral
  (-2.34/1.69/0.56). Defaults bake = final, md5 303bc017
  reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho (frente do Claude),
  oval socket presente; perfil ride ainda achatado sob massa
  dele; labio crescente rosa; titjob braco cruza seios;
  franja domo; mancha coxa opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ai — arco perfil bunda menos pontudo, labio, titjob
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica.
- Variantes Godot real: A bojo posterior so z menor/largo/liso
  (BUTT_PROFILE 0.048/Y1.00/SY0.52/SX0.11; x intocado, frente
  base diff 186px) bico do perfil titjob/ride menos pontudo,
  arco mais redondo. C final A + labio contato tubo
  0.014+0.082 massa baixo/comissura -0.014 (runtime, nao forma
  congelada) selo aberto mantido + titjob camera
  lateral-frontal (-2.20/1.74/0.78) braco/seios/perfil.
  Defaults bake = final, md5 198e6c94 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho (frente do Claude),
  oval socket presente; perfil ride ainda achatado sob massa
  dele; labio crescente rosa; titjob braco cruza seios;
  franja domo; mancha coxa opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5aj — arco perfil bunda liso, labio, titjob
- Lucas: enquanto Claude ajusta olho, outras frentes: bunda
  frente/tras perfeita preservar, lado/perfil nao redondo;
  labio/titjob/fisica. Olho intocado (frente do Claude).
- Variantes Godot real: A bojo posterior so z menor/largo/liso
  (BUTT_PROFILE 0.040/Y0.98/SY0.60/SX0.13; x intocado, frente
  base diff 182px) quase igual sozinho, bico e da flexao.
  C final A + labio contato tubo 0.012+0.076 massa baixo
  +0.022 comissura -0.016 (runtime, nao forma congelada)
  selo aberto mantido + titjob camera lateral-frontal
  (-2.12/1.76/0.88). Defaults bake = final, md5 c3b61e50
  reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4-92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow estranho (frente do Claude),
  oval socket presente; perfil ride/titjob ainda bico baixo
  da flexao; labio crescente rosa; titjob braco cruza seios;
  franja domo; mancha coxa opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ak/al — olho tecnica sandbox, bunda perfil, labio, titjob
- Lucas: prova generica do Claude (anime_eye_proof, sem produto)
  portada manualmente: superficie do olho curva com o rosto
  (EYE_WRAP 0.006 + EYE_CURVE 0.007; plano = caco no perfil),
  socket fechado em cor de sombra/cilio nunca pele
  (SOCK 0.46/0.44 cor 0.68/0.42/0.38; A forte 0.55/0.32/0.30
  escureceu demais, moderada p/ B final). Olho castanho da
  Hibana mantido, sem bege oval descolado.
- Bunda perfil: bojo posterior so z menor/largo/liso
  (BUTT_PROFILE 0.034/Y0.94/SY0.72/SX0.16, x intocado frente/
  tras preservadas) + recolhe posterior flexao 0.97 so
  ride/ass/amazon/titjob (base/opening intactos; B quase nao
  moveu titjob, bico e da flexao da pose).
- Labio contato tubo 0.010+0.070 massa baixo +0.020
  comissura -0.018 (runtime); titjob camera lateral-frontal
  (-2.04/1.78/0.98). Defaults bake = final, md5 241c3ced.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa
  preta do cilio/caco menor), socket oval presente de perto;
  perfil ride/titjob bico baixo da flexao; labio crescente
  rosa; titjob braco cruza seios; franja domo; mancha coxa
  opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5am — olho socket fechado sombra, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; bunda flexao. Sondas: asa preta do perfil persiste
  sem cilio, sem todas as primitivas do olho e sem socket/brow —
  e o buraco da pele do rosto. Socket fechado maior em cor de
  sombra rosada (nunca bege pele) cobrindo atras do olho
  (SOCK 0.75/0.62 cor 0.78/0.54/0.48 Z0.004; D avance forte
  0.012 lia mancha rosa, rejeitada), superficie curva/rasa
  (EYE_WRAP/CURVE 0.010, EYE_Z 0.004), cilio flick limpo
  (LASH_X 0.40). Asa menor, iris castanha visivel, frontal sem
  oval bege. Stencil franja nao aplicado (lineart aceita).
- Bunda: recolhe posterior flexao 0.97->0.94 so
  ride/ass/amazon/titjob (base/opening intactos, frente/tras
  preservadas; G bojo novo mexia opening, revertido).
- Labio contato tubo 0.008+0.064 comissura fina (runtime).
  Defaults bake = final, md5 32dd3430 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa do
  buraco menor, nao fora), socket sombra presente de perto;
  perfil ride/titjob bico baixo da flexao; labio crescente rosa;
  titjob braco cruza seios; franja domo; mancha coxa opening.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5an — olho socket parede sombra, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; buraco da pele/asa/socket sombra; bunda flexao; labio.
  Sondas sem face_lid e sem face_lash: asa preta do perfil
  persiste = buraco da pele, nao palpebra/cilio desenhados.
- Variantes Godot real: A socket disco frontal grande
  (SOCK0.90/0.72) oval marrom e olho apagado, rejeitada; B
  moderado (0.80/0.66) oval/asa seguem; C parede atras
  (0.88/0.70 Z-0.006) oval segue; D final parede fechada atras
  da superficie curva em sombra rosada (SOCK0.68/0.38 IN0.024
  Z-0.004 cor0.74/0.50/0.45, EYE_Z0.005 WRAP/CURVE0.010
  LASH_X0.34) oval frontal menor, iris castanha visivel, sem
  bege descolado. E/F deslocar socket (SOCK_DY/WRAP novos,
  default off) expunha mais o buraco, rejeitadas.
- Bunda: recolhe posterior flexao 0.94->0.91 so
  ride/ass/amazon/titjob; opening diff 0, frente/tras
  preservadas. Labio contato tubo 0.006+0.058 comissura fina
  (runtime). Defaults bake = final, md5 2ec84a8b reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,4-92,5/9,4. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa do
  buraco menor, nao fora), socket sombra presente de perto;
  perfil ride/titjob bico baixo da flexao; labio crescente rosa;
  titjob braco cruza seios; franja domo; mancha coxa opening.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ao — olho parede socket curva sombra, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; buraco da pele/asa/socket parede; bunda flexao; labio.
  Sonda sem face_brow_fill/face_lid_shadow: asa preta do perfil
  persiste = buraco da pele, nao brow/lid desenhados. A lid fino
  quase igual (71px funda). B parede socket curva maior em sombra
  marrom (SOCK0.85/0.55 Z0.002 WRAP0.030 cor0.62/0.38/0.34) asa
  preta vira sombra marrom; C forte (0.95/0.62 WRAP0.040) menor
  ainda; D final intermediario SOCK0.90/0.58 Z0.003 WRAP0.035
  cor0.66/0.41/0.37 EYE_Z0.007 WRAP0.012 — asa menor/marrom,
  iris castanha visivel funda/rasa/frontal, sem bege oval.
- Bunda: recolhe posterior flexao 0.91->0.89 so
  ride/ass/amazon/titjob (base/opening intactos, frente/tras
  preservadas). Labio contato tubo 0.005+0.052 comissura fina
  (runtime). Defaults bake = final, md5 c6c14d7f reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride fase varia entre renders (92,4/9,4 base). PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa do
  buraco menor/marrom, nao fora), socket sombra presente de
  perto; perfil ride/titjob bico baixo da flexao; labio crescente
  rosa; titjob braco cruza seios; franja domo; mancha coxa
  opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ap — olho parede socket sombra rosada/iris, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; asa do buraco/socket sombra; bunda flexao; labio.
  Variantes Godot real: A parede socket rosada/clara
  (SOCK0.95/0.62 WRAP0.040 cor0.76/0.50/0.45) asa rosada menor;
  B A + iris/olho maiores (IRIS1.35 EYE_Y1.35) iris castanha
  frontal mais visivel, semicerrado sem apagar; C parede forte
  (1.00/0.66 WRAP0.045 cor0.70/0.45/0.40 IRIS1.30) quase igual
  a B no perfil. D final = B + bunda recolhe posterior flexao
  0.89->0.87 so ride/ass/amazon/titjob (base/opening intactos,
  frente/tras preservadas) + labio contato tubo 0.004+0.048
  comissura fina (runtime, nao forma congelada). Defaults bake
  = final, md5 e107b651 reproduz GLB da variante B.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride fase varia (67,8/12,6 t0 neste render). PASS
  contact_physics, blow_grossa_xray (FAILURES 0),
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa
  rosada menor, nao fora), socket sombra presente de perto;
  perfil ride/titjob bico baixo da flexao; labio crescente rosa;
  titjob braco cruza seios; franja domo; mancha coxa opening.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5aq — olho asa rosada menor/clara, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; asa rosada socket; bunda flexao; labio. Variantes
  Godot real: A parede socket menor/clara (SOCK0.88/0.56
  WRAP0.050 cor0.80/0.56/0.50) asa rosada mais clara/menor;
  B A + cilio menor (LASH_X0.26) + EYE_WRAP0.016 asa menor,
  iris castanha visivel funda/rasa/frontal, sem bege oval.
  C final = B + bunda recolhe posterior flexao 0.87->0.85 so
  ride/ass/amazon/titjob (base/opening intactos, opening diff 0,
  frente/tras preservadas) + labio contato tubo 0.003+0.044
  comissura fina (runtime, nao forma congelada). Defaults bake
  = final, md5 954b52bd reproduz GLB da variante B.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride fase varia (67,8/12,6 t0 neste render). Diff final x base
  >10: funda 2275, rasa 2931, base 1181, titjob 1430, ride 3636,
  opening 0. PASS contact_physics, blow_grossa_xray (FAILURES 0),
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa
  rosada menor/clara, nao fora), socket sombra presente de
  perto; perfil ride/titjob bico baixo da flexao; labio crescente
  rosa; titjob braco cruza seios; franja domo; mancha coxa
  opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ar — olho asa rosada menor/clara, bunda flexao, labio
- Lucas: tecnica generica do Claude (anime_eye_proof) na Hibana
  castanha; asa rosada socket; bunda flexao; labio. Variantes
  Godot real: A parede socket menor/clara (SOCK0.80/0.50
  WRAP0.060 cor0.84/0.60/0.54) asa rosada mais clara/menor;
  B A + cilio menor (LASH_X0.20) + EYE_WRAP0.020 asa menor,
  iris castanha visivel funda/rasa/frontal, sem bege oval.
  C final = B + bunda recolhe posterior flexao 0.85->0.83 so
  ride/ass/amazon/titjob (base/opening intactos, frente/tras
  preservadas) + labio contato tubo 0.002+0.040 comissura fina
  (runtime, nao forma congelada). Defaults bake = final, md5
  fd6ebcd0 reproduz GLB da variante B.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride fase varia (67,8/12,6 t0 neste render). Diff final x base
  >10: funda 1496, rasa 1420, base 531, titjob 962, ride 1912,
  opening 832 (fase). PASS contact_physics, blow_grossa_xray
  (FAILURES 0), internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa
  rosada menor/clara, nao fora), socket sombra presente de
  perto; perfil ride/titjob bico baixo da flexao; labio crescente
  rosa; titjob braco cruza seios; franja domo; mancha coxa
  opening. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5as — corretivo flexao sandbox, olho pacote, labio
- Lucas: prova generica do Claude (soft_mass_profile_proof)
  portada manualmente + olho dele adaptado castanho pacote
  completo na Hibana. Tecnica: corretivo de flexao com delta
  so em profundidade, X travado (frente/tras preservadas por
  construcao); escala do osso DEF-ass de flexao (alargava X)
  sai, fica so jiggle fisico. Variantes Godot real: A
  BUTT_PROFILE 0.034->0.048 (so z) + bjig flexao 1.0 — perfil
  titjob mais redondo, frente preservada; B A + olho pacote
  (SOCK0.74/0.46 WRAP0.070 EYE_WRAP0.024 LASH_X0.16) asa
  rosada menor, iris castanha visivel frontal/perfil. C final
  = B + labio contato tubo 0.001+0.036 comissura fina
  (runtime). Defaults bake = final, md5 846c9451 reproduz GLB.
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6;
  ride 92,5/9,4 (base t0 fase diferente). Diff final x base
  >10: funda 2137, rasa 1855, base 1009, titjob 6182, ride
  fase, opening 6457 (fase/bojo z). PASS contact_physics,
  blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: olho blow ainda estranho no perfil (asa
  rosada menor, nao fora), socket sombra de perto; perfil
  ride/titjob bico baixo da flexao menor; labio crescente rosa;
  titjob braco cruza seios; franja domo; mancha coxa opening.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5at — olho do personagem do sandbox castanho, bunda corretivo, labio
- Lucas: usar os olhos da personagem do Claude (foi pra isso que
  enviou), nao so a tecnica solta. Primitivas eye/socket/lash/brow
  de head_good.gltf extraidas p/ eye_claude/eye_prims.npz e
  adaptadas castanhas na Hibana pelo bake (CLAUDE_EYE default on;
  desenho/socket/cilio/brow assados saem). Iris marrom/rosada por
  vertice pela formula do shader dele; semicerrado SY0.52.
  Variantes Godot real: A SX1.13/SY0.79 arregalado/branco; B
  0.95/0.62 menor; C cores socket/cilio marrom-rosado, esclera
  rosada, iris maior; D cilio fino sem asa grossa; E socket
  parede clara/menor (SOCK_SY0.75) final; F olho p/ frente quase
  igual. Sonda sem cilio/brow: asa preta persiste (lineart de
  profundidade/borda do buraco, nao cilio) — residual nomeado.
- Bunda corretivos flexao: BUTT_PROFILE 0.048->0.052 so z (X
  travado, frente/tras preservadas). Labio contato tubo
  0.001+0.032 comissura fina (runtime).
- Medidas: funda 142,0/rasa 63,5 mm, lateral 0,0/0,0, dobra 6.
  Residual honesto: olho dele le maior/arregalado no frontal vs
  base semicerrada, asa preta de lineart no perfil segue; bico
  flexao menor; labio crescente rosa. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5au — olho do personagem do sandbox semicerrado, asa/oval preto resolvido
- Sondas: asa preta persistia sem cilio/brow/socket largo/chato/flush, sem cabelo da cabeca e sem malhas de cabelo; sem skin.face o olho ficava limpo; sondas vermelhas provaram que o oval nao era skin.face/socket/superficie do olho — era o buraco da pele sem parede atras (o socket do sandbox e so um anel).
- Correcao na fonte: disco fill claro atras do olho (CEYE_FILL_RX0.026/RY0.019), olho SY0.44 SZ0.25 Z0.148, cilio 0.68/0.34, brow 0.45; rosto/skin.face unshaded sem textura antiga; lineart outline 0 sobre o tom do socket.
- Bunda corretivo BUTT_PROFILE0.056 so z (frente/tras preservadas), labio tubo 0.001+0.028 contato runtime.
- Medidas: blow funda 142,0/rasa 63,5 mm lateral 0,0 dobra 6; ride 92,4/9,4. Testes contact_physics, blow_grossa_xray FAILURES 0, internal_anatomy, male_body_toggle, pose_registry_contract PASS. Folha scratch fisica005au folha_005au.jpg lida no Godot real; residual rosto palido/chato, franja domo, bico de flexao menor.

## 0.0.5av — olho Claude semicerrado, tom/volume rosto sem oval, franja/bunda/labio
- Base au 4a3e2896 lida na folha: asa resolvida, mas rosto
  palido/chato (skin.face unshaded 0.98/0.84/0.76 + fill claro
  lia oval branco no frontal), blush mancha rosa no nariz,
  brow triangulo preto no perfil, franja domo.
- Variantes Godot real: A pele do rosto sombreada per-pixel
  estourou branco no blow — rejeitada, cuidado com o feio.
  B tom mais fundo unshaded (0.95/0.77/0.69) + fill no tom da
  pele + olho SY0.50 + blush macio + franja H0.060/LAYER3.3 +
  bunda BUTT_PROFILE0.060 so z: oval branco some, iris castanha
  visivel funda/rasa/frontal semicerrada. C final B + brow
  marrom menor (SX0.72/SY0.34, cor so no vertice) + blush
  A0.18/X1.55 + olho SY0.52 + labio contato tubo0.001+0.024
  comissura fina (runtime, nao forma congelada).
- Defaults bake = final, reproduzem GLB md5 375cff24.
  Medidas funda 142,0/rasa 63,5 mm lateral 0,0 dobra 6;
  ride 92,5/9,4. Diff final x base >10: funda 46891, rasa
  49539, base 14313, titjob 12872, ride 9255, opening 3481.
  PASS contact_physics, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: rosto ainda chato (volume nao voltou sem
  estourar), triangulo preto brow/cabelo no perfil, franja
  domo alto, bico flexao titjob/ride, labio crescente rosa.
  Folha scratch fisica005av folha_005av.jpg + zoomC.jpg.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ax — bunda de lado prioridade: arco de perfil, frente/tras preservadas; olho sem triangulo
- Lucas: bunda de lado ainda ruim, prioridade; preservar frente/tras (perfeitas), perfil redondo.
- Diagnostico medido no GLB (skin.001, |x|0,06-0,12): extensao posterior plato y0,90-1,00 (-201/-209/-202mm) com penhascos y0,85->0,90 (+54mm) e y1,05->1,10 (-42mm) = bico/cone no perfil base e titjob, dobra diagonal. O bojo estatico BUTT_PROFILE sozinho nao fecha arco; campo de flexao buttock_flexion segue LIMPA-OFF.
- Corretivo na fonte (bake): BUTT_SHOULDER0.040 sy0.065 enche ombros (dobra inferior y0,84 + transicao sacral y1,08), pico BUTT_PROFILE 0.064->0.049. So z, x intocado: silhueta frente/tras preservada por construcao e identica na folha. Variantes Godot real: E (0.052/0.030) arco melhor; F (0.046/0.045) redondo mas cheio; G (0.058) bico volta, rejeitada; F2 final (0.049/0.040/0.065) arco continuo base/titjob, ride mais redonda embaixo.
- Olho (frente anterior incorporada): fill CEYE_FILL_RX0.034/RY0.036 fecha o buraco da pele — triangulo preto do perfil e brow-buraco frontal somem sem oval; sondas provaram que nao era lineart/cilio/brow/cabelo. Olho Claude semicerrado SX1.12 SY0.60, cilio 0.45/0.22, franja NOTCH0.006/TIP0.003 lisa, blush0.14.
- Defaults bake = final, reproduzem GLB md5 e3182cb8. Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6; ride 92,5/9,4. PASS contact_physics, blow_grossa_xray FAILURES 0, internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: dobra inferior ainda com rugas diagonais na coxa, leve prateleira sob a coroa no perfil base, ride em flexao ainda massa blob (skinning), rosto chato, franja domo. Folha scratch bunda005ax folha_final_bunda.jpg (frente/tras/perfil/titjob base x final) + folha_EFG.jpg. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ay — bunda de lado: blob/prateleira da ride suavizados, frente/tras preservadas
- Lucas: bunda de lado ainda ruim. Base 2080afac (ax): ride flexao le blob/prateleira horizontal, titjob arco com prateleira no topo e bico embaixo, ass massa unica.
- Variantes Godot real: A campo buttock_flexion metade (crown/bridge/toparc) quase nao move ride/titjob (diff 82/7px; modulo LIMPA-OFF) — revertida. B ombro forte BUTT_SHOULDER0.055 sy0.09 perfil0.042: titjob bico/prateleira pior, opening maos afundam — rejeitada, cuidado com o feio. C suave BUTT_PROFILE0.040 SHOULDER0.028 sy0.09: titjob arco menor/liso sem prateleira, ride blob menor, opening preservada — ganho modesto. D suave demais 0.034/0.020 sy0.11: opening achata, titjob pontuda — rejeitada. E final = C + labio contato tubo0.001+0.020 comissura fina (runtime). So z, x travado: frente/tras preservadas por construcao; olho Claude semicerrado mantido.
- Defaults bake = final, reproduzem GLB md5 c962f5e6. Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6; ride 92,4/9,4. Diff final x base >10: funda 1007, rasa 713, base 382, opening 7294, titjob 2475, ride 4698, ass 8054. PASS contact_physics, blow_grossa_xray FAILURES 0, internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: ride em flexao ainda blob/prateleira (skinning da flexao, nao dose do corretivo), dobra inferior com rugas, rosto chato, franja domo, labio crescente rosa. Folha scratch fisica005ay folha_005ay.jpg. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5az — bunda de lado ride: corretivo de flexao do sandbox ligado, X travado
- Lucas: bunda de lado ainda ruim (ride blob). Dose estatica do
  bojo saturou (ax/ay); rota do sandbox soft_mass_profile_proof:
  corretivo dirigido pelo angulo de flexao, delta so em
  profundidade, X travado (frente/tras preservadas), helper na
  banda de transicao coluna x coxa (4wt(1-wt), onde o LBS
  colapsa) + arco sacral + coroa.
- buttock_flexion.gd religado so ride/ass/amazon/titjob
  (base/opening/blow intactos, opening diff 0); sulco/lateral/
  AO zerados (X travado); BRIDGE0.050 TOPARC0.040 CROWN0.020
  MAX0.065; swing 12-45 graus, titjob piso 0.65 (ajoelhada,
  swing 19 subestima). Variantes Godot real: A campo ride/ass
  peso1 arco ass mais redondo, titjob peso0; B gate+faixa
  titjob 0.12 quase igual; C piso titjob arco mais cheio;
  D final forte arco titjob mais liso/redondo, ass topo
  redondo, ride quadril mais cheio (bunda segue atras da
  cadeira/massa dele). Labio tubo0.001+0.016.
- Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6;
  ride 92,4/9,4. Diff final x base >10: titjob 10550 ride
  27018 ass 32505 opening 0. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract. Folha scratch fisica005az cmpD.jpg
  + zoomCD.jpg.
- Residual honesto: bico inferior do perfil titjob segue,
  ride bunda oclusa pela cadeira/massa dele, olho Claude
  semicerrado mantido, labio crescente rosa, franja domo.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ba — HyperDeep boca antecipatoria + bunda bico inferior + olho refeito
- Lucas: HyperDeep como referencia tecnica do blow (controle/boca
  antecipatoria/contato fisico, adaptar 3D); refazer nadegas/olhos
  autorizado se ajudar, preservar frente/tras perfeitas.
- Boca antecipatoria (contact_physics): avanco medido prepara
  mouth_open (+0,45 do termo), bochecha (+0,25), lingua (+0,30) e
  saliva (+0,15) antes do contato fundo; retirada segue sugando.
  Selo/bochecha/lingua/saliva/garganta seguem canais de contato
  runtime, nao forma congelada. Teste novo PASS.
- Bunda lado bico inferior: LOWARC0.055 arco inferior y0,86 so -z,
  X travado, coroa 0,020->0,012; so ride/ass/amazon/titjob,
  opening diff 0, frente/tras preservadas. Camera ride alta
  (1,48/1,04/-0,94) e moderada (1,36/0,97/-0,84) rejeitadas:
  par menor e bunda segue oclusa pela cadeira/massa dele.
- Olho Claude refeito semicerrado CEYE SX1.05 SY0.52 (bake
  defaults = final, GLB md5 ef02384a); labio tubo0.001+0.013.
- Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6;
  ride 92,4/9,4. Diff final x base >10: funda 1214 rasa 1317
  base 479 opening 0 titjob 1032 ride 2230 ass 15019.
  PASS contact_physics (antecipatoria), blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: bico inferior menor/cheio, nao fora; ride
  bunda oclusa pela cadeira/massa dele; labio crescente rosa;
  franja domo. Folha scratch fisica005ba folha_005ba.jpg.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bb — HyperDeep fisica+visual blow + bunda lado + olho refeito
- Lucas: HyperDeep na questao fisica e visual do blow; refazer
  nadegas/olhos autorizado se ajudar, frente/tras perfeitas.
- Selo cheio palido abracando a haste (tubo 0.004+0.030 massa
  baixo, comissura fina, tilt 0.18 p/ camera), bochecha/succao
  pelo canal cheek fisico (nao so fase), lingua encaixada sob a
  haste sem oval rosa solto; saliva/garganta/antecipatoria seguem
  canais de contato runtime (ba). Variantes Godot real: A selo
  quase igual sozinho (contato ocluso pela haste no perfil);
  B camera frontal-lateral quase igual, revertida; C bochecha/
  lingua/bunda ganho modesto; D olho ganho.
- Bunda lado: LOWARC 0.055->0.072 so-z, X travado, opening
  diff 0, frente/tras preservadas; titjob quase igual (296px).
- Olho Claude refeito CEYE SX1.12 SY0.62: maior, visivel,
  semicerrado sem arregalar; defaults bake reproduzem GLB
  md5 979418fc.
- Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6;
  ride 92,5/9,4. Diff final x base >10: funda 1117 rasa 2071
  base 499 opening 0 titjob 296 ride 1464 ass 1613. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract. Folha scratch
  fisica005bb folha_005bb.jpg.
- Residual honesto: boca ainda oclusa pela haste no perfil,
  massa marrom sob a mandibula na funda, bico inferior titjob
  segue, franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bc — HyperDeep fisica+visual blow, bunda lado, olho refeito
- Lucas: HyperDeep na questao fisica e visual do blow; refazer
  nadegas/olhos autorizado se ajudar, frente/tras perfeitas.
- Sonda sem LipRing identica a base: selo estava dentro da secao
  da haste, invisivel no perfil. Selo cheio palido visivel:
  anel clamp 0.040-0.054 (fora da secao), centro p/ camera
  0.016, tilt 0.30, tubo 0.006+0.042 massa baixo/comissura
  fina; bochecha bulge 0.027 cap 0.048 pelo canal cheek;
  lingua menor sem oval rosa solto; saliva fio legivel sem
  icicle. Camera retrato orbita frontal-lateral eye.x -0.34
  (HyperDeep visual: selo/boca na frente da haste).
- Variantes Godot real: A selo lingua/saliva aparecem, massa
  marrom igual; B pin da bochecha na parede do tubo virou aba
  pontuda — rejeitada, cuidado com o feio; C camera ganho
  modesto; D final C + bunda/olho.
- Bunda lado: LOWARC 0.072->0.085 so-z, X travado, opening
  diff 0, frente/tras preservadas; titjob arco inferior mais
  cheio. Olho Claude refeito CEYE SX1.08 SY0.58 semicerrado
  sem arregalar; defaults bake reproduzem GLB md5 8290c65c.
- Medidas blow funda 142,0/rasa 63,5mm lateral 0,0 dobra 6;
  ride 92,5/9,4. Diff final x base >10: funda/rasa camera
  move o quadro, base 425 opening 0 titjob 216 ride 4427.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract. Folha scratch
  fisica005bc folha_005bc.jpg + zoom_cmpC.jpg.
- Residual honesto: massa marrom da haste sob a mandibula na
  funda segue (haste oclui mandibula no perfil), selo ainda
  fio palido, bico inferior titjob segue, franja domo.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bd — HyperDeep mandibula antecipatoria, massa marrom sondada, bunda LOWARC

- Sondas Godot real: massa marrom sob a mandibula na funda
  persiste sem lingua, sem saliva, sem LipRing e sem corpo
  dele (body_008); some sem a peca = peca inserida aparecendo
  sob a mandibula no perfil, nao remendo. Fio palido persiste
  sem saliva = lineart/selo, nao icicle.
- Fisica (nao pose): mandibula nasce antecipada no alvo de
  contato (antes nascia fechada e atrasava delta -40 mrad
  contra o contato; agora delta +24 mrad abrindo), clamp sem
  fechar contra o contato; labio inferior desce 0,020 e
  superior sobe 0,010 com a abertura fisica; bochecha bulge
  0,030 descendo (upv 0,55) e follow -0,034/-0,066 cobrindo
  a mandibula; selo massa baixo tubo +0,034, centro p/ camera
  0,020; lingua encaixada menor/recuada; saliva fio/ponte
  finos alpha menor, sem fio solto.
- Variantes rejeitadas (cuidado com o feio): camera eye.x
  -0,46 (cabeca menor, massa igual); dobra 3/4,5/5,25 graus
  (massa marrom menor, mas shard no rosto/nariz e medida de
  dobra regride de 6 — mantida 6); bake olho CEYE SX1.12
  SY0.60 com argumento A errado encolheu a cabeca — revertido
  na hora, GLB restaurado md5 8290c65c, olho atual mantido
  semicerrado castanho sem oval/asa.
- Bunda lado: LOWARC 0,085->0,098 so-z, X travado, opening
  diff 0, frente/tras preservadas; titjob/ride arco inferior
  mais cheio no perfil.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda 5294
  rasa 6422 base 39 opening 0 titjob 124 ride 2969 ass 584
  amazon 118. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
  Folha scratch fisica005bd folha_005bd.jpg + zoom_folha_005bd.jpg.
- Residual honesto: massa marrom da peca sob a mandibula segue
  menor na leitura mas presente; selo ainda fio palido no
  perfil; bico inferior titjob segue; franja domo. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5be — HyperDeep bochecha massa na funda, selo cheio, bunda LOWARC

- Diagnostico: bulge da bochecha era multiplicado pelo canal
  cheek (alto na rasa/succao, baixo na funda) — a massa
  deslocada sumia justamente na funda, onde a massa marrom
  da peca aparece sob a mandibula. Agora piso 0,55 na funda
  (lerp 0,55-1,0 pelo canal fisico), bulge 0,030->0,036
  descendo upv 0,75, follow -0,040/-0,072, campo alcanca
  mandibula/pescoco (distancia 0,145->0,190, along <0,14).
- Selo cheio no perfil: tubo 0,008+0,052 massa cima/baixo,
  +0,044 embaixo, comissura fina; pad labio inferior maior
  descendo p/ mandibula (pad_h x2,0, eixo 0,040). Contato
  runtime, nao forma congelada; boca abre pelo contato.
- Variantes Godot real: A bochecha descendo quase igual;
  B selo cheio quase igual (selo atras da haste na camera);
  C alcance maior quase igual; D mandibula ganho 0,14 shard
  boca/nariz — rejeitada, cuidado com o feio; F final massa
  na funda. Olho Claude semicerrado castanho mantido.
- Bunda lado: LOWARC 0,098->0,112 so-z, X travado, opening
  diff 0, frente/tras preservadas.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,4/9,4. Diff final x base >10: funda 6062
  rasa 3257 base 7 opening 0 titjob 137 ride 2147 ass 518.
  PASS contact_physics, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
  Folha scratch fisica005be folha_005be.jpg + zoom_cmpF.jpg.
- Residual honesto: massa marrom sob a mandibula segue —
  e pescoco (outro material, fora da cavidade face.003);
  proxima frente estender cavidade ao material do pescoco
  ou selo com massa cheia visivel de lado. Bico inferior
  titjob segue; franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bf — HyperDeep cavidade pescoco sondada, selo cheio de lado, bunda LOWARC

- Cavidade estendida ao material do pescoco (skin.001 como
  face.003): A alcance mandibula quase igual no zoom;
  B alcance ponta funda (distancia 0,260, along 0,17) —
  ombros/peito serrilhados no blow, massa marrom igual,
  rejeitada, cuidado com o feio; C bochecha descendo mais
  (bulge 0,046, upv 1,05, fall 0,240) — shards pretos
  franja/orelha, rejeitada. Rota cavidade->pescoco nao
  cobre a massa: ela e a peca na juncao mandibula/pescoco,
  fora do campo sem deformar ombro/peito. Revertido.
- Selo cheio de lado: tubo 0,012+0,052, massa inferior
  +0,058, comissura fina, contato runtime seguindo
  haste/bochecha; boca abre pelo contato medido.
- Bunda lado: LOWARC 0,112->0,126 so-z, X travado,
  opening diff 0, frente/tras preservadas; arco inferior
  titjob/ride mais cheio. Olho Claude semicerrado mantido.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda 622
  rasa 487 base 84 opening 0 titjob 151 ride 728.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract.
  Folha scratch fisica005bf folha_005bf.jpg + zoom.
- Residual honesto: massa marrom sob a mandibula segue
  (juncao, cavidade no pescoco deformou ombro/peito);
  selo ainda fio palido no perfil; bico inferior titjob
  segue; franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bg — HyperDeep selo fio perfil, bunda teto, franja/olho

- Selo fio no perfil: comentario inline anulava o termo de
  comissura (-0.040*ca^3) da formula do tubo — restaurado de
  verdade, tubo massa cima/baixo comissura fina (max 0.004),
  labio/inner mais rosa p/ abertura ler no contato runtime.
  A so selo quase igual no zoom (selo atras da haste nessa
  camera); ganho vem do conjunto.
- Bunda bico: MAX_DISP 0.065 saturava LOWARC 0.126/BRIDGE —
  doses recentes quase nao moviam. Teto 0.085: arco inferior
  titjob/ride/ass mais cheio, so-z X travado, opening diff 0,
  frente/tras preservadas.
- Franja domo mais chata/baixa (FLAT 0.046->0.058, H
  0.060->0.054) sem buraco de escalpo; olho Claude refeito
  CEYE SX1.12 SY0.64 semicerrado castanho visivel, sem
  oval/asa. Defaults do bake reproduzem GLB md5 5e9809ad.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda 5565
  rasa 6091 base 543 opening 0 titjob 3841 ride 6401 ass
  8728. PASS contact_physics, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
  Folha scratch fisica005bg folha_005bg.jpg + zoom.
- Residual honesto: selo ainda fio palido atras da haste no
  perfil, massa marrom sob mandibula segue, bico inferior
  titjob menor/mais cheio nao fora, franja domo alto menor.
  Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bh — HyperDeep selo atras da haste, abertura ler

- Diagnostico: tubo do selo ~3,5 mm (unidade 0.07 x raio
  50 mm) e centro lerp 0.83 p/ lip_c dentro da bochecha —
  anel oculto atras da haste/bochecha no perfil, so fio rosa
  embaixo. A tubo massa cheia (0.022+0.105/0.095, comissura
  -0.075) + cam 0.034 quase igual; B centro no contato
  (lerp 0.68/0.74) + cam_radial 0.055: arco labial rosa
  visivel na bochecha funda/rasa, abertura le no perfil.
  C pads labiais alongados lado camera viraram ovos brancos
  — rejeitados, cuidado com o feio, pads voltam ocultos.
  Contato runtime, boca abre pelo contato medido.
- D final = B + franja FLAT 0.058->0.064 H 0.054->0.050
  (domo mais chato sem escalpo), olho Claude CEYE SY
  0.64->0.60 semicerrado castanho sem oval/asa, bunda
  LOWARC 0.126->0.140 MAX_DISP 0.085->0.095 so-z X travado
  frente/tras preservadas. Defaults bake reproduzem GLB
  md5 c28e89f7 (A=0.13).
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda
  5399 rasa 6570 base 377 opening 937 (cabelo) titjob
  2500 ride 5851 ass 11603. PASS contact_physics,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract. Folha scratch
  fisica005bh folha_005bh.jpg + zoom.
- Residual honesto: arco labial le na bochecha mas boca
  ainda nao abre com massa cima/baixo separada pela haste;
  massa marrom sob mandibula segue; bico inferior titjob
  menor nao fora; franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bi — rosto quebrado, bege frente do olho, boca grudada

- Lucas: blow destruida, rosto quebrado, olhos saindo fora,
  bege na frente do olho, boca grudada na personagem.
  Diagnostico por variantes no Godot real: o oval bege/laranja
  frontal era o disco fill atras do olho multiplicado duas
  vezes (material x cor de vertice, bege ao quadrado) somado
  ao patch do socket; sem fill o buraco preto volta enorme
  (B), socket em sombra vira disco laranja (G/H/I/J).
- Final L: fill material pele uma vez (0.97/0.81/0.72) com
  vertice branco, socket e brow fora (brow era shard preto no
  perfil), olho do Claude assentado castanho semicerrado sem
  bege/asa/oval frontal e perfil. Selo colado no contato
  (lerp 0.68/0.74 -> 0.45/0.52, cam 0.055 -> 0.035), contato
  runtime, boca abre pelo contato medido.
- Rejeitadas cuidado com o feio: A olho baixo/menor + brow
  shard, C olho alto, D pads labiais ovos rosa, E/F olho
  branco arregalado. Defaults do bake reproduzem GLB md5
  0f4cdc21 (A=0.13).
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda 1638
  rasa 2342 base 122 opening 937 titjob 12 ride 393.
  PASS contact_physics, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
  Folha scratch fisica005bi folha_005bi.jpg + zoom.
- Residual honesto: nariz/bochecha ainda shard no perfil,
  massa marrom sob mandibula segue, selo ainda fio, franja
  domo, bico inferior titjob. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bj — blow imediatamente, boca grudada, olhos assentados

- Lucas autorizou be3ff0e7: blow destruida, rosto quebrado,
  olhos saindo fora, bege frente do olho, boca desgrudada.
  Sonda A sem nariz desenhado (SKIP=face_nose) identica a
  base: shard nariz/bochecha nao era desenho, era o campo
  da bochecha deslocando o rosto inteiro (bulge 36 mm,
  follow -40/-72 mm, alcance 190 mm do lip_c).
- Final: campo so bochecha/mandibula abaixo do plano da
  boca (rel.upv < 0,015), bulge 0,022, follow
  -0,018/-0,034, fall 0,110, taper 0,015 — shard some,
  rosto intacto, dois olhos castanhos visiveis funda/rasa.
  Selo colado no plano dos labios (lerp lip_c 0,62/0,68,
  cam 0,018) e abertura fisica mouth_open escala o selo;
  contato runtime, boca abre pelo contato medido.
  Olho assentado no bake CEYE Z0,143 SZ0,28 SX1,06
  SY0,56 fill 0,030/0,031 cilio SX0,34, sem bege/oval.
- Rejeitada cuidado com o feio: C pads labiais ovos rosa
  desgrudados. Defaults do bake reproduzem GLB md5
  c233d7af (A=0,13).
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0/0,0
  dobra 6; ride 92,5/9,4. Diff final x base >10: funda
  11338 rasa 10548 base 834 opening 0 titjob 548 ride
  555 ass 1930 amazon 1789. PASS contact_physics,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract. Folha scratch
  fisica005bj folha_005bj.jpg + zoom.
- Residual honesto: massa marrom sob mandibula segue,
  selo ainda arco fino atras da haste, cilio shard preto,
  franja domo, bico inferior titjob. Sem S25; 0.1/0.0.5
  abertos, mais fisica nas outras poses rumo ao 0.1.

## 0.0.5bk — rosto: risco era buraco da sobrancelha; barriga fisica

- Lucas: boca flutuante espera Claude; ajustar outros
  achados do rosto + mais fisica nas poses rumo ao 0.1.
  Boca nao mexida nesta rodada.
- Sondas: risco preto sobre o olho persistiu sem cilio
  (bake e hide), sem malhas de cabelo, sem lineart realtime
  (afinou), sem camada da franja (abriu escalpo); sumiu sem
  skin.face.003/004. Causa: buraco da sobrancelha na pele
  mostrando cabelo atras — nao era cilio shard.
- Final C: fill RX0.034/RY0.040 fecha o buraco, franja mais
  baixa/chata DROP-0.028 H0.046 FLAT0.070, blush macio
  A0.11 X1.70, olho assentado Z0.140 SZ0.24 cilio
  0.20/0.12. Risco fora funda/rasa, frontal sem oval/bege,
  iris castanha visivel. A tubo labial quase igual e B
  franja/blush sem ganho claro nao entraram sozinhas.
- Fisica outras poses: canal belly_jiggle subamortecido
  pela velocidade do corpo, aplicado DEF-spine.001 fora do
  blow, volume conserva; teste novo PASS.
- Plano fonte Blender limpa do rosto pos-Claude em
  PLANO_ROSTO_FONTE_LIMPA.md.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0 dobra
  6; ride 92,4/9,4. Defaults do bake reproduzem GLB md5
  c7f947a8. PASS contact_physics, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract. Folha scratch fisica005bk
  folha_005bk.jpg + zoom.
- Residual honesto: boca flutuante/desgrudada segue
  esperando Claude, massa marrom sob mandibula, franja
  domo, rosto chato. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bl — prova de cabeca portada; franja chata; braco fisico

- Lucas: prova generica de cabeca (boca grudada labios pele
  mandibula bochecha, olhos assentados) portar manualmente;
  fonte limpa depois; Venice/DeepSeek/MCP a partir dela com
  prompt mostrado antes de enviar (nao enviado nesta rodada).
- Tecnica da prova: labios parte da pele (fenda + bolsa oral),
  superior no cranio, inferior na mandibula, cantos 50/50,
  bochecha segue pela banda de peso ate a dobradica, corretivo
  de abertura, interior com cartao escuro; olho recuado atras
  da superficie, palpebra casca esferica sem bege. Numeros da
  prova: separacao labial 0/0,067/0,133, bochecha 0,84x,
  protrusao olho negativa, bege 0.
- Porte aqui: fitas labiais chatas ancoradas viraram ovos
  rosa no nariz/queixo e o cartao escuro nao leu (variante C
  rejeitada, cuidado com o feio). Entrou selo colado no plano
  labial (lerp lip_c 0,70/0,76, cam 0,010) dirigido pelo
  contato fisico; boca grudada de verdade pede fenda/bolsa na
  fonte limpa do rosto (plano pos-prova).
- Franja domo mais baixa/chata DROP-0,031 H0,043 FLAT0,076
  LAYER_HM3,6 sem buraco de escalpo, olho visivel; variante A
  forte expos crescente palido de escalpo, rejeitada.
- Fisica outras poses: canal arm_jiggle subamortecido pela
  velocidade do corpo, aplicado DEF-upper_arm volume conserva;
  teste novo PASS.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0 dobra 6;
  ride 92,5/9,4. Defaults do bake reproduzem GLB md5 c1c93063.
  PASS contact_physics, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
  Folha scratch fisica005bl folha_005bl.jpg + zoom.
- Residual honesto: boca ainda flutuante/desgrudada no perfil
  (fenda/bolsa na fonte limpa e a rota), massa marrom sob
  mandibula, franja domo menor, rosto chato. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5bm — opening abre no meio; franja reta; panturrilha fisica

- Lucas: opening vagina nao abre no meio, lugar errado;
  melhorar nos mesmos ate o teto antes do DeepSeek; fonte
  limpa fenda/bolsa boca grudada segue rota pos-prova.
- Diagnostico: entrada 80 mm abaixo do meio das bandas
  (oy0.080), interior palido lavado, labios separavam so
  7 mm — badge pequeno fora do sulco, nao lia aberta.
- Final C/D: centro sobe p/ sulco oy0.062, escala 0.80,
  interior escuro maior (0.62/0.34/0.36, rx0.0075),
  fenda escura rx0.0022, labios separam 20 mm pelo
  opening, interior alarga 1.60x, fenda 2.6x. Folha/zoom
  tras: entrada le aberta no meio entre as maos. B
  (oy0.055 esc0.85 interior palido) maior mas badge,
  nao entrou sozinha.
- Rosto/franja: NOTCH0.002 TIP0.001 borda reta sem onda,
  cilio menor 0.12/0.08 (lagrima preta rasa persiste —
  nao era cilio, residual). Defaults do bake reproduzem
  GLB md5 74c1ca49.
- Fisica outras poses: canal calf_jiggle subamortecido
  pela velocidade do corpo, aplicado DEF-shin volume
  conserva; teste novo PASS.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0
  dobra 6; ride 92,4/9,4. PASS contact_physics
  FAILURES 0, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract. Folha scratch fisica005bm
  folha_005bm.jpg + zoom boca + zoom opening.
- Residual honesto: entrada ainda procedural/badge no
  zoom maximo, maos palidas, mancha coxa; boca
  flutuante segue (fenda/bolsa fonte limpa), massa
  marrom mandibula, lagrima olho rasa, franja domo
  menor. Sem S25; 0.1/0.0.5 abertos. Venice/DeepSeek/
  MCP aguardando aprovacao do Lucas (prompt mostrado).

## 0.0.5bn — vagina lugar exato; selo colado; antebraco fisico

- Lucas: vagina ainda lugar exato errado; teto local antes do
  DeepSeek; prompt DeepSeek (quando mandar, ainda nao) inclui
  fisica de insercao boca/garganta, jiggle e formato redondo
  natural — acrescimo salvo no arquivo do prompt.
- Medida folha/zoom tras: entrada bm oy0.062 lia alta na dobra
  das bandas, anus ponto solto acima. A oy0.084 oz0.108
  anus_y0.046: centro abaixo da dobra, entre coxas, abre no
  meio entre as maos. B oy0.096 tilt0.30 escondia atras da
  dobra, rejeitada.
- Boca fonte limpa: pads/bolsa visiveis viraram ovos rosa
  nariz/queixo de novo (C), rejeitados; selo colado no plano
  labial lerp0.78/0.84 cam0.004, contato runtime. Fenda/bolsa
  na pele segue rota da fonte limpa/DeepSeek.
- Fisica outras poses: canal forearm_jiggle subamortecido pela
  velocidade do corpo, aplicado DEF-forearm volume conserva;
  teste novo PASS.
- Medidas blow funda 142,0/rasa 63,5 mm lateral 0,0 dobra 6;
  ride 92,4/9,4. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract. Folha scratch
  fisica005bn folha_005bn.jpg + zoom boca/opening.
- Residual honesto: entrada procedural/badge zoom maximo,
  anus ponto pequeno, maos palidas, mancha coxa; boca
  flutuante segue (fenda/bolsa fonte limpa), massa marrom
  mandibula, lagrima olho rasa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos. DeepSeek/MCP ainda nao enviado.

## 0.0.5bo — teto local: opening/ânus, lágrima olho, ombro físico

- Lucas: vagina ainda não exatamente no lugar; melhorar nós
  mesmos até o teto antes do DeepSeek (ainda não enviado).
- Opening variante A: centro oy0.084->0.078 (entre sulco e
  dobra), ânus centro tom pele, crescente/anel mais finos e
  pálidos — menos alvo no zoom, entrada aberta no meio.
  Quase igual na folha inteira, ganho no zoom.
- Lágrima preta sob o olho na rasa: sondas sem cílio e sem
  outline persiste; bake cílio menor (B), olho SY0.48/Y1.662
  (C) quase igual, olho recuado Z0.136 (D) shard pior —
  rejeitadas, GLB restaurado md5 74c1ca49. Residual nomeado:
  polo inferior escuro da primitiva do olho, fonte limpa.
- Boca flutuante segue esperando fenda/bolsa na fonte limpa
  (técnica da prova de cabeça), sem remendo novo.
- Mais física: canal shoulder_jiggle subamortecido pela
  velocidade do corpo, aplicado DEF-shoulder volume conserva;
  teste novo PASS.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0,
  dobra 6°; ride 92,5/9,4. PASS contact_physics,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: entrada badge zoom máximo, mãos pálidas/
  garra, mancha coxa, lágrima olho, boca flutuante, massa
  marrom mandíbula, franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bp — opening massa abrindo; maos menos garra; pescoco fisico

- Lucas: opening nao abre igual a referencia; teto local antes
  do DeepSeek (ainda nao enviado).
- Variante A: labios separam 20->30mm pelo opening, interior
  1,60->2,20x, fenda 2,6->3,4x, maos partem lateral com a
  banda (alvo +20mm no amt) — entrada le aberta no meio,
  interior escuro maior entre as maos.
- B final = A + wrap dos dedos mais medial (0,084->0,070,
  dedos agrupados na banda, menos garra) + anus centro pele
  mais fundo sem ponto branco. Diff opening 40.517 px.
- Boca flutuante segue esperando fenda/bolsa na fonte limpa
  (prova de cabeca) / DeepSeek — sem remendo novo.
- Mais fisica: canal neck_jiggle subamortecido pela
  velocidade do corpo, aplicado DEF-spine.005 volume
  conserva; teste novo PASS.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0,
  dobra 6; ride 92,5/9,4. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: entrada badge zoom maximo, maos palidas,
  mancha coxa, boca flutuante, massa marrom mandibula,
  lagrima olho, franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bq — blow foco: clipping/fio/boca; opening maos; quadril fisico

- Lucas: foco blow primeiro (clipping peca fora da mandibula,
  fio vermelho entre olhos, boca descolada), vagina depois.
  DeepSeek/MCP pronto, aguardando ordem (nao enviado).
- Sondas fio vermelho: persiste sem outline, sem LipRing, sem
  SuckMark, sem face_nose/face_nose_tip (bake SKIP) e sem blush
  (bake SKIP) — nao e brow/lineart/nariz desenhado; e crease da
  pele do rosto no perfil. Campo da bochecha limitado abaixo do
  plano da boca (rel.upv < -0.005), bulge 0.022->0.028 descendo
  (upv 1.0), follow -0.024/-0.042 cobrindo a mandibula; selo
  colado no plano labial (lerp 0.86/0.90, cam 0.002), contato
  runtime. Variante C bochecha forte (bulge 0.040/fall 0.145/
  follow -0.055) quase igual — campo saturado, revertida.
- Opening: maos partem com a banda (alvo +26mm no amt), wrap
  medial 0.062 dedos agrupados, lineart palida/fina e interior
  menos saturado — menos badge, entrada aberta no meio.
- Mais fisica: canal hip_jiggle subamortecido pela velocidade
  do corpo, aplicado DEF-spine volume conserva; teste PASS.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0,
  dobra 6; ride 92,5/9,4. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: fio vermelho e massa marrom sob a
  mandibula seguem (campo bochecha saturado; fenda/bolsa na
  fonte limpa / DeepSeek e a rota), boca ainda arco fino,
  entrada badge zoom maximo, maos palidas, mancha coxa,
  franja domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5br — fonte limpa boca: bolsa oral, clipping, fio

- Lucas: fazer fonte limpa rosto nos (fenda/bolsa boca grudada,
  massa marrom, fio vermelho, olhos assentados); vagina fisica
  depois. DeepSeek aguardando ordem, nao enviado.
- Variantes Godot real: A/B compressao inserida 0.15/0.35 quase
  iguais sozinhas; C pads+bag ovos rosa nariz/queixo rejeitada;
  D pads pequenos ainda ovos; E bolsa oral escura + compressao
  inserida 0.20 (garganta comprime a haste inserida, contato
  runtime) massa marrom menor e interior da boca le no perfil;
  F sem Blush2 na fonte (bake) quase igual; G final campo da
  bochecha so abaixo de rel.upv<-0.035 — massa marrom sob a
  mandibula menor na funda, boca com interior escuro grudado
  no contato. Pads seguem invisiveis (ovos). Defaults do bake
  reproduzem GLB md5 8a37c116.
- Sondas fio vermelho: persiste sem outline/lineart, LipRing,
  SuckMark, TongueTip, Saliva, face_nose (bake SKIP), blush
  inteiro (bake SKIP) e Blush2 fora — crease da pele do nariz
  no perfil, residual nomeado, nao remendo novo.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6. PASS contact_physics FAILURES 0, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom menor mas presente, fio
  vermelho do nariz segue, boca ainda sem massa labial
  cima/baixo separada (pads viram ovo), lagrima olho rasa,
  franja domo, entrada badge zoom maximo. Sem S25;
  0.1/0.0.5 abertos. Proxima: vagina fisica colada no sulco
  abrindo igual referencia, ou fenda/bolsa na pele da fonte.

## 0.0.5bs — vagina fisica sulco; boca bolsa/compressao

- Lucas: vagina colada no sulco abrindo igual referencia
  (bandas/maos, fisica); boca fenda na pele fonte limpa,
  massa marrom e fio seguem nomeados. DeepSeek nao enviado.
- Opening fisica: _opening_amt vem dos canais buttock_l/r
  (min, mola-amortecedor contato/controle); labios separam
  42mm/amt, interior 1+3,00x, fenda 1+4,40x, escala 0,92,
  centro oy0,072/oz0,112 colado no sulco entre bandas;
  maos partem com a banda (alvo +40mm no amt). Na folha de
  tras a entrada le aberta no meio, interior escuro maior
  entre as maos, maos na coroa das bandas.
- Boca: compressao inserida 0,20->0,42 (garganta comprime
  a haste inserida, contato runtime) e bolsa oral moderada
  (0,44/0,58) — variante A bolsa grande virou oval escuro
  na bochecha na rasa, moderada mantida. Massa marrom sob
  a mandibula quase igual; fenda/bolsa na pele da fonte
  segue rota nomeada, sem remendo novo.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,5/9,4. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: entrada badge zoom maximo, anus ponto,
  maos palidas, mancha coxa; boca arco fino, massa marrom
  e fio vermelho do nariz seguem, franja domo. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5bt — lagrima olho polo inferior; analise DeepSeek blow

- Lucas: ajustar lagrima preta olho polo inferior na fonte;
  DeepSeek blow mais bonito/detalhado — analisar estado atual
  contra refs blow_novas antes do prompt, preparar analise
  detalhada, nao enviar ainda. Vagina fisica (0.0.5bs) mantida.
- Sondas: lagrima persiste sem cilio (socket sem cilio), sem
  outline, e com fade da iris sozinho — geometria/cor do polo
  inferior da primitiva do olho do sandbox.
- Fonte (bake): iris sobe CEYE_IRIS_T0 0,0015->0,0035,
  CEYE_IRIS_RY 0,0120->0,0100, fade polo inferior p/ esclera
  rosada (LOWER_FADE/CLIP 0,000) e chao geometrico
  CEYE_Y_FLOOR -0,0035. Variantes: A iris/fade quase igual,
  E chao encurta, F final lagrima some (ponta minima sob a
  iris), olho castanho semicerrado visivel sem bege/oval.
  Defaults reproduzem GLB md5 0b74eb09.
- Analise DeepSeek preparada, nao enviada:
  workspace/proactivity/analise-deepseek-blow-2026-12-18.md
  (ref d9988248/5edcd3fc x jogo: boca desgrudada, massa
  marrom/clipping, fio vermelho nariz, rosto chato, franja
  domo, blush localizado; fisica ja aplicada e medidas).
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,5/9,4. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: boca flutuante/massa marrom/fio seguem
  (fonte limpa/DeepSeek), entrada badge zoom maximo, franja
  domo. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bu — blow franja/blush/bochecha; opening menos badge

- Lucas: continuar blow aqui fonte limpa fenda boca massa
  marrom fio franja blush; vagina badge/maos fisica;
  DeepSeek analise pronta aguardando ordem, nao enviado.
- Variantes Godot real: A opening interior/fenda fundos +
  labio massa quase igual sozinha; B bochecha bulge0.032
  com termo de succao restaurado (comentario inline anulava
  -0.010*cheek_suction) + follow -0.030/-0.050 quase igual;
  C final franja DROP-0.034 FLAT0.082 + blush A0.14 X1.85
  no bake — domo mais chato/baixa sem escalpo, olho visivel.
  Defaults reproduzem GLB md5 09773ff7.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,5/9,4.
- Residual honesto: massa marrom sob mandibula e fio vermelho
  nariz seguem (fenda/bolsa na pele da fonte / DeepSeek),
  boca arco fino, entrada badge zoom maximo, maos palidas,
  mancha coxa, franja domo menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bv — blow franja venda; compressao inferior fisica

- Lucas: continuar blow aqui fonte limpa fenda boca massa
  marrom fio; vagina fisica; DeepSeek analise pronta
  aguardando ordem, nao enviado.
- Causa achada na folha final da bu: comentarios inline no
  bake anulavam formulas da franja/blush (bottom/y constantes,
  BLUSH_Y fora) — franja virou venda preta sobre os olhos e
  escalpo aberto no blow/base, apesar do zoom da variante.
  Comentarios movidos p/ linhas proprias; formulas restauradas
  com DROP-0.034 FLAT0.082 BLUSH_X1.85/Y1.25. Defaults
  reproduzem GLB md5 fcca4289.
- Variantes Godot real: A formulas restauradas — franja volta
  a cobrir a testa sem cobrir olhos, escalpo fechado, olho
  castanho visivel funda/rasa/frontal; B garganta comprime
  mais a metade inferior inserida (+0.18*lower^2, contato
  runtime) massa marrom sob mandibula menor; C +0.30 quase
  igual a B, moderado B mantido p/ nao achatar a peca.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,4-92,5/9,4. Diff final x base >10:
  funda 33.573, rasa 38.282, base 14.655 px; opening igual.
  PASS contact_physics FAILURES 0, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom menor mas presente, fio
  vermelho do nariz segue, boca ainda arco fino sem massa
  labial cima/baixo separada (fenda/bolsa na pele da fonte /
  DeepSeek), entrada badge zoom maximo, maos palidas, mancha
  coxa, franja domo menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bw — blow bolsa recuada; opening menos badge; hand jiggle

- Lucas: continuar blow fenda pele fonte massa marrom fio;
  vagina badge/maos fisica; DeepSeek aguardando ordem, nao
  enviado.
- Variantes Godot real: A bolsa oral menor/recuada p/ lip_c
  (0.36/0.46, lerp 0.35, cam 0.08) — oval escuro descolado
  some funda/rasa; B monte claro (0.99/0.86/0.76) borda
  branca badge pior, rejeitada; C monte 0.94/0.75/0.65 +
  interior/labio macios — borda badge menor; D wrap maos
  medial 0.050 — dedos agrupam na banda, menos garra.
- Mais fisica: canal hand_jiggle subamortecido pela
  velocidade do corpo, DEF-hand volume conserva; teste novo.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,4-92,5/9,4. Diff final x base >10:
  funda 387, rasa 635, opening 10.588, base 56 px.
  PASS contact_physics FAILURES 0, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob mandibula e fio
  vermelho nariz seguem (fenda/bolsa na pele da fonte /
  DeepSeek), boca arco fino sem massa labial separada,
  entrada badge zoom maximo, maos palidas, mancha coxa,
  franja domo menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5by — garganta raio-X ponta nao sai pela nuca

- Lucas: maxima penetracao na garganta; leitura Xray da
  ponta da peca. Base 0cc0adc5 funda 142,0 mm: tubo rosa da
  garganta seguia reto e a cauda roxa saia alem da nuca.
- Variantes Godot real raio-X funda: A cauda eixo 0,12 /
  queda 2,20 — ponta desce, ainda aba roxa atras da
  mandibula; B final eixo 0,02 / queda 3,20 / afina p/
  0,006 — cauda curva p/ baixo pelo pescoco, sem saida
  horizontal pela nuca. Contato runtime, nao forma congelada.
- Medidas: blow funda 142,0 / rasa 63,5 mm, lateral 0,0/0,0,
  dobra 6; ride 92,5/9,4. Normal quase igual (canal fora do
  raio-X invisivel): funda 13, rasa 70, opening 0 px.
  PASS contact_physics FAILURES 0, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob mandibula e fio
  vermelho nariz seguem (fenda/bolsa na pele da fonte /
  DeepSeek), boca arco fino sem massa labial separada,
  entrada badge zoom maximo, maos palidas, mancha coxa,
  franja domo menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5bz — garganta alarga, penetracao quase tudo, massa marrom menor

- Lucas: massa marrom voltou; penetracao quase tudo igual a
  referencia; garganta alargar com a peca entrando, fisica de
  contato por diametro/profundidade, limite anatomico.
- Medida base ad325649: funda 142,0 mm, rasa 63,5 mm,
  lateral 0,0/0,0, dobra 6; teto garganta 150 mm. Haste
  visivel fora da boca segue longa no quadro (pelve dele fora
  do enquadramento), mas a profundidade ja estava perto do
  teto; nao passar do limite anatomico.
- Variantes Godot real: A compressao inserida 0,42->0,50,
  metade inferior 0,18->0,26, garganta widen 5,0->9,0 mm e
  oval y 0,62/0,72->0,68/0,80 — X-ray tubo rosa mais largo
  ao diametro, normal quase igual. B bochecha bulge
  0,032->0,040, follow -0,030/-0,050->-0,040/-0,065, campo
  ate rel.upv<-0,015 — quase igual sozinha. C bolsa oral
  maior p/ camera virou oval escuro descolado, rejeitada.
  D profundidade maxima 0,145->0,148: funda 144,9 mm,
  rasa 64,0 mm, dentro do teto 150. E eixo de contato
  caxis.y fixo 0,02 (era clamp -0,08..0,02): massa marrom
  sob a mandibula menor/clara, pixels marrons no crop da
  bochecha 7.631->5.894 (-23%). F eixo 0,05 parecido, topo
  mais perto do nariz, moderado E mantido.
- Final A+B+D+E, contato runtime, nao forma congelada.
  Folha/zoom X-ray em scratch fisica005bz-2026-12-18.
- Medidas: blow funda 144,9 / rasa 64,0 mm, lateral
  0,0/0,0, dobra 6; ride 92,5/9,4. PASS contact_physics
  FAILURES 0, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom menor mas presente, fio
  vermelho do nariz segue, boca arco fino sem massa labial
  cima/baixo separada (fenda/bolsa na pele da fonte /
  DeepSeek aguardando ordem), entrada badge zoom maximo,
  maos palidas, mancha coxa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5ca — garganta alarga por fisica, peca oral um pouco menor

- Lucas: garganta nao parecia alargar com a peca entrando
  (fisica); penetracao total possivel diminuindo um pouco
  diametro/comprimento da peca; rosto intacto.
- Novo canal throat_widen em contact_physics.gd: alvo por
  profundidade+diametro do contato, mola 240 Hz, recolhe
  saindo; pose_stage aplica widen 0,8+11,5 mm x canal no
  tubo da garganta. Teste novo PASS (funda >0,9, rasa <0,5).
- Peca oral: diametro x0,94, comprimento 0,90->0,84, teto
  de profundidade 148->150 mm (limite anatomico). Selo
  massa labial mais cheia; opening interior/fenda macios.
- Variantes Godot real: A canal garganta — X-ray banda rosa
  mais larga/alta na funda; B selo quase igual sozinho;
  C peca menor — haste mais fina, arco do selo visivel,
  massa marrom menor, funda 146,8 mm no_limite; D opening
  macio. Final A+B+C+D, contato runtime.
- Medidas: blow funda 146,8 / rasa 64,4 mm, lateral
  0,0/0,0, dobra 6; ride 92,5/9,4. PASS contact_physics
  FAILURES 0, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom menor mas presente, fio
  vermelho do nariz segue, boca arco fino sem massa labial
  cima/baixo separada (fenda/bolsa na pele da fonte /
  DeepSeek aguardando ordem), entrada badge zoom maximo,
  maos palidas, mancha coxa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5cb — penetracao total possivel, garganta alarga mais

- Lucas: ajustar ate a penetracao total possivel, diminuindo
  um pouco diametro/comprimento se necessario; garganta
  alargando com a peca entrando por fisica.
- Peca oral diametro 0,94->0,90, comprimento 0,84->0,80;
  profundidade alvo 150->152 mm com engajamento pow 1,18;
  widen da garganta 11,5->14,0 mm x canal fisico
  throat_widen. Opening interior/fenda mais macios.
- Variantes Godot real: A total — haste mais fina, massa
  marrom menor, funda 149,0 mm no_limite, X-ray banda rosa
  mais larga; B opening menos badge. Final A+B.
- Medidas: blow funda 149,0 / rasa 68,1 mm, lateral
  0,0/0,0, dobra 6; ride 92,5/9,4. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract, FAILURES 0.
- Residual honesto: massa marrom menor mas presente, fio
  vermelho do nariz, boca arco fino sem massa labial
  cima/baixo separada (fenda/bolsa na pele da fonte /
  DeepSeek aguardando ordem), entrada badge zoom maximo,
  maos palidas, mancha coxa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5cc — penetracao total no limite, garganta alarga mais

- Lucas: ajustar ate a penetracao total possivel, diminuindo
  um pouco diametro/comprimento se necessario; garganta
  alargando com a peca entrando por fisica; massa marrom e
  fio seguem nomeados.
- Variantes Godot real: A total forte (profundidade alvo
  155 mm, diametro 0,86, comprimento 0,76, widen 17 mm) —
  funda 151,8 mm alem_do_limite, rejeitada pelo limite
  anatomico; B total no limite (153 mm pow 1,22, diametro
  0,87, comprimento 0,77, widen 16 mm x canal fisico
  throat_widen) — funda 149,9 mm no_limite; C opening
  interior/fenda mais macios, menos badge. Final B+C,
  contato runtime, nao forma congelada.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 6; ride 92,5/9,4. Diff final x base >10:
  funda 6.293, rasa 9.569, opening 3.359, base 146 px.
  PASS contact_physics FAILURES 0, blow_grossa_xray
  FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob a mandibula e fio
  vermelho do nariz seguem (fenda/bolsa na pele da fonte /
  DeepSeek aguardando ordem), boca arco fino sem massa
  labial cima/baixo separada, entrada badge zoom maximo,
  maos palidas, mancha coxa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5cd — garganta curva baixo, mandibula recua, opening abre

- Lucas: garganta curvar para baixo antes do pescoco, nao
  para a nuca; mandibula frente estranha recuar; opening
  abrir no meio colada no sulco; massa marrom/fio nomeados.
  Fisica de contato runtime, nao forma congelada.
- Variantes Godot real: A opening interior/fenda/labio mais
  fundos — entrada le aberta no meio entre as maos; B A +
  pele opening menos palida e normal da dobra mais suave —
  quase igual, mancha da coxa nao moveu; C bochecha cobre
  mais a mandibula — quase igual no blow, rejeitada como
  frente estranha; D dobra inserida 6->9 graus comecando
  antes (20-55 mm) e cheek_follow menor — mandibula frente
  recua, selo rosa mais legivel, X-ray banda desce um pouco;
  E D + centro do tubo desce 30 mm entre 65-140 mm e cauda
  sem avanco no eixo — X-ray banda rosa curva para baixo
  antes do pescoco, cauda roxa desce pelo pescoco sem faixa
  horizontal ate a nuca. Final A+B+E. Erro de parse de
  comentario inline comendo continuacao foi pego no render
  e corrigido, comentario fora da linha da formula.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 9; ride 92,5/9,4. PASS contact_physics
  FAILURES 0, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob a mandibula menor mas
  presente e fio vermelho do nariz seguem (fenda/bolsa na
  pele da fonte / DeepSeek aguardando ordem de Lucas),
  boca arco fino sem massa labial cima/baixo separada,
  entrada badge zoom maximo, maos palidas/fragmentadas,
  mancha coxa, franja domo menor. Sem S25; 0.1/0.0.5
  abertos.

## 0.0.5ce — garganta curva baixo, queixo recua, labios projetam

- Lucas: garganta nao sair pela nuca, curvar para baixo
  antes do pescoco; mandibula/queixo frente estranho, so a
  boca avancar, queixo recuar e labios projetar. Fisica de
  contato runtime, nao forma congelada. DeepSeek aguardando
  ordem, nao enviado.
- Variantes Godot real: A centro do tubo desce 55 mm entre
  45-120 mm e cauda idem — X-ray banda rosa curva para
  baixo antes do pescoco, sem faixa horizontal ate a nuca,
  normal igual; B dobra inserida 9->12 graus e cheek_follow
  menor — arco labial inferior mais legivel, massa marrom
  menor; C opening lineart/fenda mais macias — menos badge
  no zoom; D cheek_follow menor ainda, selo projeta mais e
  centro sobe — arco sai do queixo, so labios avancam,
  quase igual sozinha. Final A+B+C+D.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 12; ride 92,5/9,4. PASS contact_physics
  FAILURES 0, blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob a mandibula menor mas
  presente e fio vermelho do nariz seguem (fenda/bolsa na
  pele da fonte / DeepSeek aguardando ordem), boca arco
  fino sem massa labial cima/baixo separada, entrada badge
  zoom maximo, maos palidas, mancha coxa, franja domo
  menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5cf — queixo sem avanco, so labios puxam na retirada

- Lucas: queixo indo la pra frente estranho, era so a boca
  dar uma avancada; tirar avanco do queixo, labios puxados
  pela peca na retirada/succao (fisica de contato runtime).
  DeepSeek aguardando ordem, nao enviado.
- Causa: CHIN_DOWN 43 mm na direcao com componente frontal
  0,598 empurrava o queixo ~26 mm pra frente, somado ao
  delta fisico da mandibula e ao cheek_follow negativo.
- Variantes Godot real: A gate do campo da bochecha abaixo
  da boca (chin_gate) + selo projeta mais — quase igual;
  B delta da mandibula menor e cheek_follow perto de zero
  — quase igual; C CHIN_DOWN 43->30 mm e direcao quase so
  pra baixo — queixo recua um pouco; D final CHIN_DOWN
  22 mm direcao (0; 0,995; 0,100), cheek_follow positivo
  (bochecha/queixo recuam, succao ainda puxa), selo projeta
  -0,028/-0,044 — arco labial rosa avancado na funda/rasa,
  queixo sem o avanco, massa marrom menor. Diff funda
  2.427 / rasa 1.931 px.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 12; ride 92,5/9,4. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: massa marrom sob a mandibula e fio
  vermelho do nariz seguem (fenda/bolsa na pele da fonte /
  DeepSeek aguardando ordem), boca arco fino sem massa
  labial cima/baixo separada, entrada badge zoom maximo,
  maos palidas, mancha coxa, franja domo menor. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5cg — sem avanco do queixo/labios, peca puxa por fisica

- Lucas: queixo avancando tudo avancando horrivel; tirar o
  avanco do queixo e dos labios e resolver com fisica, a
  peca puxando eles. DeepSeek aguardando ordem, nao enviado.
- Novo canal fisico `lip_pull` (-1..1, mola 240 Hz): alvo
  pelo contato medido (engajamento x velocidade assinada x
  atrito x lubrificacao). Retirada puxa labios/bochecha/
  selo/pads/lingua pra fora, avanco recolhe, parado fica
  no plano da boca — sem projecao estatica autorada.
  Selo -28/-44 mm estatico virou -4 mm base + arrasto;
  cheek_follow virou funcao do arrasto; vertices skin.lips
  recebem deslocamento axial do arrasto.
- Sondas: aba rosa persistiu sem LipPad e sem LipRing — era
  a malha dos labios deslocada pelos ossos autorados
  (LIP_BOT 62 + extra fisico 20 mm). Drive autorado caiu
  pra bot 34/top 16 mm, rim x0,55, extra fisico 8/4 mm,
  CHIN_DOWN 12 mm direcao pura pra baixo (zero avanco).
- Variantes Godot real: A canal+sem projecao quase igual;
  B drive labial/queixo menor — aba rosa menor, interior
  escuro legivel funda/rasa, queixo menos descolado;
  C final B + opening interior/fenda mais estreitos e
  macios, monte funde no corpo — badge menor no zoom.
  Diff >10: funda 22.435 / rasa 17.087 / opening 3.101 px.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 12; ride 92,5/9,4. PASS contact_physics
  (teste novo do arrasto), blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: massa marrom sob a mandibula menor mas
  presente, fio vermelho do nariz segue, boca ainda arco
  fino sem massa labial cima/baixo separada (fenda/bolsa
  na pele da fonte / DeepSeek aguardando ordem), entrada
  badge zoom maximo, maos palidas, mancha coxa, franja
  domo menor, tronco diagonal. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ch — bochechuda frente menor, garganta entorta peca

- Lucas: reduzir bochechuda da frente (bulge/follow da
  bochecha), labios puxados pela fisica; garganta entortar
  a peca inserida curvando pra baixo na penetracao inteira.
  DeepSeek detalhado preparado, aguardando ordem, nao enviado.
- Bochecha: CHEEK_OUT 48->18 mm, JAW_OUT 25->10 mm, bulge
  40->18, succao 10->7, cheek_follow 10-26*pull -> 4-10*pull;
  arrasto skin.lips 10->14*pull, selo retirada 20->26*pull.
  Tronco menos diagonal: TORSO_YAW 0,46->0,34, spine.003
  0,42->0,32; novo canal trunk_jiggle aplicado DEF-spine.002.
- Novo canal fisico throat_bend (mola 240 Hz, alvo por
  profundidade+diametro do contato): garganta entorta a
  peca inserida pra baixo (16 deg teto, piso por profundidade
  inserida), tubo da garganta desce 55->70 mm antes do
  pescoco, cauda sem sair pela nuca. Fora/saindo reta.
- Opening: interior/fenda mais claros e estreitos abrindo
  (2,20->1,70 / 3,2->2,4), dobra normal 0,10->0,04.
- Variantes Godot real A-J lidas: A tronco frontal; B/C
  bochecha estreita; D badge menor; E trunk jiggle; F-I
  dobra sondada (lingua rosa exposta em I rejeitada);
  J final dobra funda 10,4 / rasa 4,6, boca fechada na
  glande rasa, X-ray tubo curva baixo. Folha+zoom+xray lidos.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 10,4/4,6; ride 92,5/9,4. PASS
  contact_physics (trunk_jiggle+throat_bend novos),
  blow_grossa_xray FAILURES 0, internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Residual honesto: massa marrom sob mandibula menor mas
  presente, fio vermelho nariz segue, boca arco fino sem
  massa labial cima/baixo separada (fenda/bolsa na pele da
  fonte), entrada badge zoom maximo, maos palidas, mancha
  coxa segue, franja domo menor. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5ci — titjob/ride/amazon sem duplicar DeepSeek, peitos jiggle

- Lucas: DeepSeek rodando no blow/opening, nao duplicar;
  melhorar outras frentes (titjob/ride/amazon, fisica,
  variantes/folha/zoom) e peitos igual ref no blow por
  leitura/camera/luz/jiggle, forma H16 estacionada.
- Variantes Godot real: A ride braco dele 1,26->0,92,
  amazon curl relaxado 1,55/1,75/1,45, titjob retrato
  pull 0,76->0,84, blow pull 1,10, breast_jiggle aplicado
  0,035->0,050, novo canal foot_jiggle (mola 240 Hz,
  velocidade do corpo, DEF-foot volume conservado).
  Leitura A: titjob/ride ganham pouco; amazon mao ficou
  esqueletica (rejeitada); blow recuado expoe patch no
  rodape (rejeitado, tambem evita conflito DeepSeek).
  B final: ride braco 0,85 (mao na cadeira legivel, massa
  menor), amazon curl 2,05/2,20/1,95 (dedos menos
  espalmados, garra residual), titjob pull 0,88 (par e
  mao dela inteiros, peitos sem dominar), blow camera
  intacta e peitos so jiggle fisico mais presente.
  Um comentario inline anulou o else do ternario do braco
  na primeira A (parse error pego no render, corrigido
  pra linha propria antes de valer).
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral
  0,0/0,0, dobra 10,4/4,6; ride 92,4-92,5/9,4, t25
  115,0/7,4 no limite; amazon 68,6/99,4. Diff final x
  base >10: titjob 317.081, ride 32.040, amazon 14.623,
  blow 109 px. PASS contact_physics FAILURES 0 (teste
  novo foot_jiggle), blow_grossa_xray FAILURES 0,
  internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: titjob perfil prateleira/bico da
  nadega e peca pouco legivel; ride ele massa reclinada
  sem rosto/braco legivel e rosto dela quebrado pelo
  cabelo; amazon garra/apontando e ele fundido seguem;
  blow peitos forma H16 intacta, leitura segue com
  DeepSeek. Sem S25; 0.1/0.0.5 abertos.

## 0.0.5cj — peitos/nadegas sem duplicar DeepSeek

- Lucas: DeepSeek dono de blow/opening; melhorar outras frentes
  (titjob/ride/amazon), peitos igual ref do blow por leitura/fisica e
  nadegas redondas de perfil preservando frente/tras.
- Variantes Godot real A-F lidas em folha/zoom: A camera titjob
  frontal demais (perna dele domina, patch aparece) rejeitada; B
  titjob 3/4 moderado + ride par/rosto; C areola/curva/brilho dos
  peitos; D perna dele titjob e braco ride menos massa, amazon curl
  distal; E arco nadega largo; F final arco inferior mais suave/largo
  (LOWARC 0,140->0,070, centro y0,86->0,94, sigma y0,09->0,16/x0,06->
  0,09, BRIDGE/TOPARC/MAX_DISP menores), so profundidade/X travado e
  so ride/ass/amazon/titjob — base/opening/blow fora do campo.
- Peitos: forma H16 intacta; areola/bico mais legiveis
  (NIPPLE_ALBEDO_SCALE 1,05/0,82/0,90), curva inferior mais presente
  na superficie, brilho de volume fora da blow e breast_jiggle gira
  o osso (0,055 rad x canal) alem de escalar com volume conservado.
- Titjob camera 3/4 moderada (rosto/peitos/peca mais legiveis sem a
  perna dele dominar como na A); ride camera par/rosto; amazon maos
  com dobra mais distal (1,35/2,45/2,30), menos garra/apontando.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0, dobra
  10,4/4,6; ride 92,4-92,5/9,4 e t25 115,0/7,4 no limite; amazon
  68,6/99,4. Diff final x base >10: base frente 1.248 (so leitura
  peitos, silhueta preservada), titjob 320.164, ride 239.037,
  amazon 13.499, blow 2.577 px. PASS contact_physics FAILURES 0,
  blow_grossa_xray FAILURES 0, internal_anatomy, male_body_toggle,
  pose_registry_contract.
- Residual honesto: titjob bico inferior da nadega e perna dele a
  direita seguem; ride rosto quebrado pelo cabelo e ele massa
  reclinada; amazon garra/apontando e ele fundido seguem; peitos
  areola ainda ponto rosa no zoom, nao disco largo da ref. Sem S25;
  0.1/0.0.5 abertos.

## 0.0.5ck — peitos, nadegas redondas, amazon (DeepSeek dono blow/opening)

- Variantes renderizadas/lidas no Godot real: A arco inferior da nadega mais largo/cheio (`LOWARC 0,085`, centro y0,92 sigma 0,18, `BRIDGE/TOPARC 0,040`, teto 0,080; so profundidade, X travado, frente/tras preservadas) — perfil titjob fecha em arco mais cheio sem bico; B final A + areola/bico mais legiveis (`NIPPLE_ALBEDO_SCALE 1,10/0,74/0,84`, forma H16 intacta), `breast_jiggle` fisico gira/escala mais (0,070/0,050, volume conservado), amazon curl agrupado (1,55/2,30/2,10) dedos menos espalmados/garra.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0, dobra 10,4/4,6; ride 92,5/9,4, t25 115,0/7,4; amazon 68,6/99,4. PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: titjob prateleira/bico menor mas presente e peca pouco legivel; ride ele massa reclinada sem rosto/braco legivel, rosto dela quebrado pelo cabelo; amazon garra/apontando e ele fundido seguem; blow/opening com DeepSeek, nao duplicados. Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cl — peitos, nadegas, ride/amazon (DeepSeek dono blow/opening)
- Variantes Godot real: A arco inferior nadega mais cheio/largo
  (LOWARC 0,085->0,100, centro y0,90 sigma 0,20, teto 0,090; so
  profundidade/X travado) quase igual na folha, arco mais cheio no
  zoom titjob; B areola/bico mais legiveis (NIPPLE 1,16/0,66/0,78,
  H16 intacta) + amazon curl agrupado (1,75/2,45/2,25) dedos menos
  espalmados; C final B + braco/mao dele no ride menos finos/garra
  (upper 0,78->0,84, mao 0,55->0,70).
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0, dobra
  10,4/4,6; ride 92,5/9,4, t25 115,0/7,4; amazon 68,6/99,4. Diff
  final x base >10: ride 10.056, amazon 10.871, titjob 696, base 0,
  blow 122/115 px. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual honesto: titjob bico/prateleira menor mas presente, peca
  pouco legivel; ride ele massa reclinada, rosto dela quebrado pelo
  cabelo; amazon garra/apontando e ele fundido seguem; areola ponto
  rosa no zoom. Blow/opening com DeepSeek, nao duplicados.

## 0.0.5cm — peitos, nadegas, titjob/ride/amazon (DeepSeek dono blow/opening)
- Variantes Godot real: A arco inferior nadega mais cheio/baixo
  (LOWARC 0,100->0,115, centro y0,88 sigma 0,22, teto 0,100; so
  profundidade/X travado, frente/tras preservadas) + areola/bico
  mais legiveis (NIPPLE 1,22/0,58/0,72, H16 intacta) + amazon curl
  agrupado (1,95/2,55/2,35) — quase igual sozinha, dose saturada;
  B camera titjob retrato mais perto (pull 0,88->0,82, par maior,
  peitos/braco legiveis, cabeca inteira) + braco/mao dele no ride
  menos massa (0,84->0,76 / 0,70->0,62) + breast_jiggle fisico
  gira/escala mais (0,085/0,058, volume conservado); C final B +
  camera amazon retrato mais longe (pull 0,76->0,82, par inteiro,
  garra menos dominante) + perna dele na titjob menos massa
  (thin 0,60->0,54).
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0, dobra
  10,4/4,6; ride 92,5/9,4, t25 115,0/7,4; amazon 68,6/99,4. Diff
  final x base >10: titjob 243.827, amazon 152.091, ride 10.598,
  base 38, blow 76/26 px. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract
  (FAILURES 0).
- Residual honesto: titjob bico/prateleira da nadega e peca pouco
  legivel seguem; ride ele massa reclinada, rosto dela quebrado
  pelo cabelo; amazon garra/apontando e ele fundido seguem; areola
  ponto rosa no zoom, nao disco da referencia. Blow/opening com
  DeepSeek, nao duplicados. Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cn — areola disco na fonte, amazon (DeepSeek dono blow/opening)
- Variantes Godot real: A tint areola mais largo (AREOLA_R 0,105) quase
  igual (diff base 47 px, tint nao le); B tint/gradiente fortes so
  saturaram a gota rosa, nao virou disco; C prim do bico escalada na
  fonte (NIP_SX 1,70/SY 1,45) disco maior mas lascas rosa laterais
  fora da superficie do seio, rejeitada; D final escala moderada
  (NIP_SX 1,40/SY 1,28, AREOLA_R 0,110 RX1,35/RY1,05, gradiente
  NIP_GR 0,090 borda palida) — areola le disco mais largo/redondo na
  base frontal e no zoom, sem lascas, forma H16 do seio intacta;
  defaults do bake reproduzem o GLB por md5 cc472442.
- E final D + amazon curl agrupado (2,15/2,65/2,45) dedos menos
  espalmados/apontando. Blow/opening nao duplicados (DeepSeek dono);
  blow so mudou a areola da fonte.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0, dobra
  10,4/4,6; ride 92,4-92,5/9,4, t25 115,0/7,4; amazon 68,6/99,4.
  Diff final x base >10: base 1.476, titjob 202, blow 2.483/2.497 px.
- Residual honesto: areola disco ainda gota larga no zoom maximo, nao
  disco perfeito da referencia; titjob bico/prateleira da nadega e
  peca pouco legivel; ride ele massa reclinada, rosto dela quebrado
  pelo cabelo; amazon garra/apontando e ele fundido seguem.
  Diferenca ref x jogo ainda reconhecivel.

## 0.0.5co — nadega titjob quadrada de perfil arredondada (Lucas)
- Diagnostico na folha: prateleira plana no topo sacral, face
  vertical atras, bico na dobra — clamp duro MAX_DISP somando
  gaussianas virava plato quadrado no corretivo de flexao.
- Variantes Godot real: A clamp suave tanh + toparc centro
  1,16->1,10 sigma 0,10->0,15 + lowarc 0,88->0,84 sigma
  0,22->0,17 — atras arredonda, prateleira/bico seguem; B final
  A + janela em arco sin^0,65 (y 0,72-1,24) no deslocamento +
  dobra recolhendo +z 0,030 — prateleira some, perfil fecha em
  arco; C dobra mais forte 0,055 centro 0,78 sigma 0,09 — bico
  menor. So profundidade, X travado, so ride/ass/amazon/titjob:
  base frontal diff 0 px, frente/tras preservadas.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6; ride 92,5/9,4, t25 115,0/7,4; amazon 68,6/99,4.
  Diff final x base >10: titjob 5.538, ride 18.541, amazon
  9.351, base 0 px. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract
  (FAILURES 0).
- Residual honesto: bico menor mas presente na dobra titjob;
  peca pouco legivel; ride ele massa reclinada, rosto dela
  quebrado pelo cabelo; amazon garra/apontando e ele fundido
  seguem. Blow/opening com DeepSeek, nao duplicados.
  Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cp — nadega titjob menos quadrada, arco de perfil (Lucas)
- Variantes Godot real: A janela em arco sin^1,10 (y 0,70-1,26)
  + tuck da dobra 0,075 centro 0,76 sigma 0,11 — quase igual;
  B arco do topo mais forte/largo (TOPARC 0,080 centro 1,08
  sigma 0,18), helper BRIDGE 0,055, LOWARC 0,115->0,070 —
  prateleira do topo some, perfil fecha em arco mais cheio sem
  bico; C final B na dose forte, sem exagero. So profundidade,
  X travado, so flexao (ride/ass/amazon/titjob): base frontal
  diff 9 px, frente/tras preservadas. Blow/opening com
  DeepSeek, nao duplicados.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6; ride 92,4-92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4. Diff final x base >10: titjob 1.266, ride
  4.438, amazon 5.696, base 9 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: bico menor mas presente na dobra titjob e
  peca pouco legivel; ride ele massa reclinada, rosto dela
  quebrado pelo cabelo; amazon garra/apontando e ele fundido
  seguem. Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cq — nadega titjob quadrada de perfil, arco redondo (Lucas)
- Variantes Godot real: A TOPARC 0,080->0,040 (prateleira do
  topo era dose forte do arco sacral), LOWARC 0,070->0,100,
  janela sin^0,80 — topo fecha redondo sem degrau; B BRIDGE
  0,055->0,040, lowarc centro 0,88 sigma 0,20, tuck 0,095 —
  quase igual; C final LOWARC 0,085, tuck 0,120 centro 0,74
  sigma 0,13 — bico inferior mais macio, perfil em arco.
  So profundidade, X travado, so flexao: base frontal diff
  6 px, frente/tras preservadas. Blow/opening com DeepSeek,
  nao duplicados.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6; ride 92,4-92,5/9,4, t25 115,0/7,4;
  amazon 68,6/99,4. Diff final x base >10: titjob 616, ride
  4.903, amazon 843, base 6 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: diagonal/prateleira menor mas presente na
  dobra titjob e peca pouco legivel; ride ele massa reclinada,
  rosto dela quebrado pelo cabelo; amazon garra/apontando e
  ele fundido seguem. Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cr — nadega titjob quadrada: vertical do corretivo (Lucas)
- Variantes Godot real: A tuck 0,120->0,070 + janela sin^1,15
  quase igual; B TOPARC 0,040->0,075 largo quase igual (campo
  saturado no teto tanh, dose em z nao move silhueta); C
  componente vertical do corretivo (topo sacral desce, dobra
  sobe, X travado) move o perfil; D vertical forte pinca a
  cintura, rejeitada; E final moderado (-0,070 toparc /
  +0,060 tuck) — topo menos quadrado, arco desce suave no
  zoom titjob, ride/amazon acompanham. Base frontal diff
  24 px, frente/tras preservadas. Blow/opening com DeepSeek,
  nao duplicados.
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6; ride 92,4-92,5/9,4, t25 115,0/7,4;
  amazon 68,6/99,4. Diff final x base >10: titjob 4.396,
  ride 15.914, amazon 7.017, base 24 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: bico inferior da dobra titjob e peca
  pouco legivel seguem; ride ele massa reclinada, rosto dela
  quebrado pelo cabelo; amazon garra/apontando e ele fundido
  seguem. Diferenca ref x jogo ainda reconhecivel.

## 0.0.5cs — verificacao DeepSeek (a4a0840a): REJEITADO visual, revertido
- DeepSeek empilhou sem conflito sobre fc7eb7e4 (6ae94c0d,
  68166b25, a4a0840a). Verificado no Godot real local, mesma
  camera/fases da base: medidas preservadas (funda 149,9 /
  rasa 67,2 mm, lateral 0,0/0,0, dobra 10,4/4,6) e testes
  minimos PASS, mas a folha regrediu feio: aba rosa gigante
  na frente do rosto/olho no blow funda+rasa, olho borrado,
  e na opening as maos dela sumiram com a entrada virando
  fendinha sem abertura pelas bandas. Metrica sem ganho
  visual nao conta; cuidado com o feio.
- Revertidos os 3 commits visuais; mantido so
  docs/phase-2-2/MCP_SETUP.md (MCPs blender/godot-ai
  instalados/testados standalone, sem carregar na sessao CLI).
  Folhas de verificacao em scratch verifica-deepseek-2026-12-18
  (folha_blow_deepseek, folha_opening_deepseek, zoom).
- Custo/yield: rodada externa nao rendeu ganho visual sobre
  a base local; proxima externa so com alvo cirurgico menor.
- Cadeia local apos reversao: blush A0,28/A0,42 quase igual
  (alpha nao le no perfil, rejeitado); olho Claude na fonte
  CEYE_SX 1,06->1,18 SY 0,56->0,62 le maior semicerrado sem
  bege/asa (SX1,30 exagerado, rejeitado). Defaults do bake
  reproduzem GLB md5 ad1e3a67. Medidas funda 149,9 / rasa
  67,2 lateral 0,0 dobra 10,4/4,6; opening diff 0 (maos de
  volta). PASS testes minimos. Residual: boca arco fino,
  massa marrom/fio nariz, blush nao le, entrada badge zoom,
  maos palidas, mancha coxa, franja domo menor.

## 0.0.5ct — opening entrada legivel (DeepSeek rejeitado, cadeia local)
- Variantes Godot real: A maos partem com a banda (alvo x 0.140+0.058amt, wrap 0.068) + interior/fenda fundos + oz 0.118 — entrada le aberta no meio entre as maos, fenda escura legivel. B pads labiais cheios no blow quase igual, revertida.
- Medidas: funda 149.9mm rasa 67.2mm lateral 0.0 dobra 10.4/4.6. Testes minimos PASS.
- Residual: boca arco fino/massa marrom/fio nariz (fenda pele fonte), maos palidas, mancha coxa, badge zoom maximo.

## 0.0.5cu — blush vivo na fonte (centros mortos pelo fade)
- Causa: centros do blush assimetricos (x0,142/-0,079) fora da
  bochecha; fade de borda |x|<0,064 matava quase tudo — alpha
  maior nao lia (sonda cs). Bake recentra +-0,048, sobe
  +0,018, z0,152 curva0,07, X1,3/Y0,95 A0,15 edge0,088.
  A forte (A0,22/CX0,052) tingia cabelo/mandibula, rejeitada;
  B moderado le rosa largo frontal e no perfil blow funda/rasa
  sem tingir cabelo. Defaults reproduzem GLB md5 12103b0b.
- Medidas: funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual: boca arco fino/massa marrom/fio nariz (fenda pele
  fonte), maos palidas, mancha coxa, badge zoom maximo,
  franja domo menor, rosto chato. Diferenca ref x jogo segue
  reconhecivel.

## 0.0.5cv — titjob/ride/amazon par inteiro, nadega arco, jiggle fisico
- Blow/opening nao duplicados (DeepSeek/MCP no browser e dono).
  Variantes Godot real: A camera retrato titjob pull 0,96,
  amazon 0,92, ride 0,90 — ride aproximou demais; B titjob
  1,02/amazon 0,98/ride 1,12 — par inteiro; C B + mira titjob
  centrando par/peca e topo vazio menor — ele/peca saem da
  borda direita; D amazon curl menor 1,35/1,75/1,55 virou
  apontando/esqueletico, rejeitada; E final C + corretivo
  vertical da nadega moderado (toparc -0,082, tuck y 0,078,
  tuck z 0,088; so flexao, X travado, base diff 0) e jiggle
  fisico aplicado mais presente (nadega 0,028->0,040, seio
  gira 0,085->0,105 e escala 0,058->0,070, volume conservado,
  forma H16 intacta). Folha/zoom em scratch
  fisica005cv-2026-12-18 (folha_005cv, zoom_005cv).
- Medidas: blow funda 149,9 / rasa 67,2 mm, lateral 0,0/0,0,
  dobra 10,4/4,6; ride 92,4-92,5/9,4, t25 115,0/7,4 no
  limite; amazon 68,6/99,4. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob ele emaciado/fundido e peca pouco
  legivel; ride ele massa reclinada e rosto dela quebrado pelo
  cabelo; amazon garra/apontando e ele fundido seguem; areola
  ainda gota no zoom. Diferenca ref x jogo reconhecivel.

## 0.0.5cw — ele menos emaciado titjob/ride/amazon
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  Godot real: A braco/mao/tronco/perna dele mais espessos
  (titjob 1,00/0,72, ride 0,88/0,72, tronco 0,86, perna 0,66)
  encheu pouco, antebraco seguia palito fora da escala;
  B antebraco entra na escala + tronco 0,90/perna 0,74 —
  perna/tronco/braco dele mais cheios sem fechar a janela
  dela (rosto/peitos/peca legiveis); C final B + antebraco
  amazon moderado 1,05. Erro de indentacao meu na C pego
  no render (parse error) e corrigido antes de valer.
  Folha/zoom em scratch fisica005cw-2026-12-18.
- Medidas: ride 92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4; base diff 17 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob ele ainda fundido e peca pouco
  legivel; ride ele massa reclinada, rosto dela quebrado
  pelo cabelo; amazon garra/apontando e ele fundido seguem.
  Diferenca ref x jogo reconhecivel.

## 0.0.5cx — maos dela amazon/titjob, perna dele, jiggle nadega gira
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  Godot real: A polegar dela entra no curl da amazon (estava
  fora do _curl_fingers; garra espalmada) + curl dela titjob
  0,85/1,05/0,85 — maos amazon menos espalmadas no zoom,
  titjob quase igual; B camera ride orbita frontal (eye.z
  -0,28) par menor/rosto ainda quebrado pelo cabelo,
  rejeitada, perna dele titjob 0,74->0,88 menos palito
  mantida; C final A+B(perna) + buttock_jiggle fisico gira a
  banda (0,060 rad x canal) e escala 0,040->0,052, volume
  conservado. Folha/zoom em scratch fisica005cx-2026-12-18.
- Medidas: ride 92,4-92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4, t25 67,7/62,3; base diff 20 px. Diff
  final x base >10: titjob 16.551, amazon 2.746, ride 1.514.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: amazon garra/apontando menor mas presente
  e ele fundido; titjob ele fundido e peca pouco legivel;
  ride ele massa reclinada, rosto dela quebrado pelo cabelo.
  Diferenca ref x jogo reconhecivel.

## 0.0.5cy — ele cheio titjob/ride/amazon, mao dela titjob, coxa fisica
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  Godot real: A ele mais cheio (braco titjob 1,12/ride 1,00,
  antebraco amazon 1,15, mao 0,85/0,88, tronco/perna titjob
  0,90/0,88->1,00/1,00) — tronco/perna/braco dele leem corpo
  sem fechar a janela dela (rosto/peitos/peca legiveis);
  B curl dela amazon menor 1,55/2,05/1,85 + polegar 0,55
  virou esqueletico/apontando, rejeitada, cuidado com o feio
  (erro de parse meu por comentario inline antes do fecha-
  parenteses pego no render e corrigido); C final A + curl
  dela titjob 1,15/1,35/1,15 (mao em concha) + thigh_jiggle
  fisico 0,018->0,032 volume conservado. Folha/zoom em
  scratch fisica005cy-2026-12-18 (folha_005cy, zoom_005cy).
- Medidas: ride 92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4, t25 67,7/62,3; base diff 38 px. Diff
  final x base >10: titjob 37.286, ride 10.493, amazon 2.839.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: titjob ele ainda fundido e peca pouco
  legivel; ride ele massa reclinada, rosto dela quebrado
  pelo cabelo; amazon garra/apontando e ele fundido seguem.
  Diferenca ref x jogo reconhecivel.

## 0.0.5cz — enquadramento retrato titjob/ride/amazon
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  Godot real: A pull titjob 1,02->0,94, amazon 1,04->1,14,
  ride 1,12->1,20, mira titjob +x/-y menor, amazon/ride
  +0,02 y — par maior titjob, ride/amazon mais inteiros;
  B final pull titjob 0,90, amazon 1,22, ride 1,26 — titjob
  fecha sem vazio lateral, ride cabelo/cadeira inteiros,
  amazon pe dele entra no quadro. Folha/zoom em scratch
  fisica005cz-2026-12-18 (folha_005cz, zoom_005cz).
- Medidas: ride 92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4, t25 67,7/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob ele fundido e peca pouco legivel,
  bico inferior da nadega; ride ele massa reclinada, rosto
  dela quebrado pelo cabelo; amazon garra/apontando e ele
  fundido seguem. Diferenca ref x jogo reconhecivel.

## 0.0.5da — perna dele menos palito + amazon mais perto
- Blow/opening nao duplicados (DeepSeek/MCP dono, prompt
  preparado). Variantes Godot real: A perna dele mais cheia
  (titjob thigh/shin 1,18; ride/amazon 1,15, escala
  perpendicular, comprimento/pelve/peca intactos) — perna
  menos palito titjob/amazon, ride quase igual; B amazon
  pull 1,22->1,10 + mira y +0,10 par maior mas pe dele
  cortava na borda; C final pull 1,16, mira y +0,06 — par
  amazon maior, topo vazio menor. Folha/zoom em scratch
  fisica005da-2026-12-18 (folha_005da, zoom_folha_005da).
- Medidas: ride 92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4, t25 67,7/62,3; base diff 1 px.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: titjob ele fundido, peca pouco legivel
  e bico inferior da nadega; ride ele massa reclinada,
  rosto dela quebrado pelo cabelo; amazon garra/apontando
  e ele fundido seguem. Diferenca ref x jogo reconhecivel.

## 0.0.5db — par maior titjob/ride/amazon, dedos amazon agrupados
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes lidas no Godot real: A camera amazon pull 1,16->1,04 look.y+0,10, ride 1,26->1,18 look.y+0,06 (par maior, topo vazio menor); B curl dela amazon 2,15/2,65/2,45->2,35/2,85/2,60 polegar 0,9->1,1 (dedos mais agrupados no zoom, ganho modesto); C final titjob pull 0,90->0,86 mira centrada (par/peitos maiores sem cortar cabeca).
- Medidas: ride 92,4-92,5/9,4, t25 115,0/7,4 no limite; amazon 68,6/99,4, t25 67,7/62,3. PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual: titjob ele fundido, peca pouco legivel, bico inferior da nadega; ride ele massa reclinada, rosto dela quebrado pelo cabelo; amazon garra/apontando menor mas presente, ele fundido. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dc — separacao do par titjob/amazon, par maior ride/amazon, pulso em concha
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes lidas no Godot real: A BODY_SEP amazon (-0,003,-0,039,-0,051)->(-0,020,-0,050,-0,070) e titjob (0,14,0,0,11)->(0,17,0,0,13), peca fica na mira (frac 0) — peca titjob mais visivel entre os seios, amazon menos fundida; B camera ride pull 1,18->1,10 look.y+0,08, amazon 1,04->0,98 look.y+0,12 — par maior, topo vazio menor; C final B + pulso dela em concha amazon 0,55/titjob 0,30 e jiggle fisico seio 0,105->0,120 / nadega 0,060->0,070 rad x canal (volume conservado). Folha/zoom em scratch fisica005dc-2026-12-18.
- Medidas: ride 92,5/9,4, t25 115,0/7,4 no limite; amazon 68,6/99,4, t25 67,7/62,3; base diff 4 px. PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual: titjob ele fundido a direita e bico inferior da nadega; ride ele massa reclinada, rosto dela quebrado pelo cabelo; amazon garra/apontando menor mas presente, ele fundido, perna dele cortada a direita. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dd — titjob/ride/amazon (DeepSeek/MCP dono de blow/opening, sem duplicar)
- Variantes Godot real: A curl dela amazon relaxado 1,55/1,85/1,65 virou apontando/espalmado, rejeitada; B curl intermediario 2,05/2,45/2,25 dedos agrupados menos gaiola; C final B + camera retrato titjob pull 0,86->0,82 e ride pull 1,10->1,02 mira y +0,14 (par/rosto maiores, sem cortar cabelo/cadeira).
- Medidas: ride 92,4-92,5/9,4 t25 115,0/7,4 no limite; amazon 68,6/99,4 t25 67,7/62,3; base diff 37 px. Testes PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract.
- Residual: amazon garra menor mas presente e ele fundido; ride rosto quebrado pelo cabelo e ele massa reclinada; titjob ele fundido, peca pouco legivel.

## 0.0.5de — amazon/ride retrato mais perto, titjob separacao maior
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes no Godot real: A amazon pull 0,98->0,90 mira y 0,12->0,06, ride pull 1,02->0,96 mira y 0,14->0,10, titjob BODY_SEP (0,17,0,0,13)->(0,20,0,0,16) — par maior amazon/ride sem cortar perna/cadeira, ele mais separado na titjob. B amazon pull 0,86 cortou a perna dele e corretivo de cabelo ride x1,6 nao moveu o rosto — rejeitada, final A.
- Medidas: ride 92,5/9,4 t25 115,0/7,4 no limite; amazon 68,6/99,4 t25 67,7/62,3. PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual: amazon garra menor presente e ele fundido; ride rosto quebrado pelo cabelo e ele massa reclinada; titjob ele fundido e peca pouco legivel.

## 0.0.5df — titjob camera 3/4 frontal, ride lateral, pulso amazon/titjob
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes no Godot real: A pulso em concha amazon 0,55->0,85/titjob 0,30->0,45 e polegar amazon 1,1->0,8 — quase igual sozinha, rota do pulso saturada; B camera titjob eye (-1,85,1,74,1,22)->(-1,55,1,68,1,45) e ride eye (1,38,0,96,-0,68)->(1,45,0,98,-0,42) — titjob peitos/areola e haste mais legiveis, ride perfil mais limpo; C final titjob eye (-1,35,1,66,1,55) — duas areolas, haste central entre os seios e rosto 3/4 legiveis, sem cadeira dominar.
- Medidas: ride 92,5/9,4 t25 115,0/7,4 no limite; amazon 68,6/99,4 t25 67,7/62,3; base diff 55 px. PASS contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle, pose_registry_contract (FAILURES 0). Folha/zoom em scratch fisica005df-2026-12-18.
- Residual: amazon garra menor presente e ele fundido; ride rosto quebrado pelo cabelo e ele massa reclinada; titjob ele fundido a direita. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dg — titjob janela do par, amazon dedos agrupados
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  lidas no Godot real: A BODY_SEP titjob (0,20,0,0,16)->
  (0,23,0,0,19), peca fica na mira — corpo dele recua p/
  direita/fundo, haste/janela entre os seios mais legiveis
  sem desconexao visivel; B camera amazon perfil
  (2,10,1,02,0,55) garra mais visivel/perna dele dominando,
  rejeitada; C camera ride alta/lateral (1,58,1,08,-0,55)
  par menor/massa dele dominante, rejeitada; D aducao dos
  dedos amazon sinal inicial espalhou/cruzou no zoom,
  rejeitada; E final A + aducao inversa
  (index/middle/ring/pinky +0,20/+0,07/-0,07/-0,20, lado
  espelhado) — dedos da mao inferior agrupados sem aumentar
  curl/gaiola. Folha/zoom em scratch fisica005dg-2026-12-18.
- Medidas: ride 92,4-92,5/9,4 t25 115,0/7,4 no limite;
  amazon 68,6/99,4 t25 67,7/62,3; base diff 31 px. Diff
  final x base >10: titjob 96.371, amazon 7.779/10.387,
  ride 77/4.509 px (fase). PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual: amazon garra superior menor mas presente e ele
  fundido; ride rosto quebrado pelo cabelo e ele massa
  reclinada; titjob ele fundido a direita. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dh — titjob janela, amazon dedos, jiggle fisico
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  lidas no Godot real: A BODY_SEP titjob (0,23,0,0,19)->
  (0,26,0,0,22), peca na mira — corpo dele mais a
  direita/fundo, janela entre os seios um pouco mais limpa;
  B aducao amazon mais forte (index/middle/ring/pinky
  +0,32/+0,10/-0,10/-0,32) + segunda falange a meia dose —
  dedos da mao inferior mais agrupados no zoom sem gaiola;
  C camera ride frontal (1,30,1,02,0,10) cabeca cortada e
  mesa dominando, rejeitada; D final A+B + jiggle fisico
  mais presente (seio gira 0,120->0,140 rad x canal,
  nadega escala 0,052->0,060, volume conservado, forma
  H16/frente-tras intactas) — quase igual no still, ganho
  dinamico. Folha/zoom em scratch fisica005dh-2026-12-18.
- Medidas: ride 92,5/9,4 t25 115,0/7,4 no limite;
  amazon 68,6/99,4 t25 67,7/62,3; base diff 0 px. Diff
  final x base >10: titjob 63.483, amazon 5.500/4.818,
  ride 1.399/502 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual: amazon garra superior menor mas presente e ele
  fundido; ride rosto quebrado pelo cabelo e ele massa
  reclinada; titjob ele fundido a direita e peca pouco
  legivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5di — maos agrupadas, janela titjob, ride lateral, jiggle
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  lidas no Godot real: A aducao dos dedos entra na titjob a
  meia dose e amazon ganha o terceiro segmento — quase igual
  sozinha; B mao dela x0,84 em amazon/titjob — garra/fragmento
  um pouco menores no zoom; C BODY_SEP titjob
  (0,26,0,0,22)->(0,29,0,0,25), peca na mira, e camera ride
  eye (1,45,0,98,-0,42)->(1,52,0,98,-0,24), look
  (-0,02,0,60,0,04)->(0,00,0,62,0,04) — ele menos fundido a
  direita na titjob, par ride mais separado em perfil sem
  cortar cabelo/cadeira; D final C + jiggle fisico mais
  presente (nadega gira 0,070->0,085/escala 0,060->0,070,
  seio gira 0,140->0,160/escala 0,070->0,080, coxa
  0,032->0,040, volume conservado, forma H16/frente-tras
  intactas) — ganho dinamico, still quase igual. Folha/zoom
  em scratch fisica005di-2026-12-18.
- Medidas: ride 92,4-92,5/9,4, t25 115,0/7,4 no limite;
  amazon 68,6/99,4, t25 67,7/62,3; base diff 7 px. Diff
  final x base >10: titjob 41.132, ride 259.988/264.801
  (camera), amazon 2.009/5.661 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual: amazon garra superior menor mas presente e ele
  fundido; ride rosto quebrado pelo cabelo e ele massa
  reclinada; titjob ele fundido a direita e peca pouco
  legivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dj — amazon bracos descem pro apoio, maos longe do rosto
- Blow/opening nao duplicados (DeepSeek/MCP dono). Achado de
  metodo: o render de folha desligava o _process e nao chamava
  _apply_player_controls, entao controles/jiggle nao apareciam
  na folha; script corrigido p/ ordem real do jogo
  (drive -> player_controls -> canal) e base re-renderizada
  igual. Variantes lidas no Godot real: A bracos na aparencia
  (drive sobrescreve, quase igual); B eixo RIGHT +0,40/+0,20
  no drive sem player_controls (quase igual); C eixo BACK
  +0,50/+0,30 com player_controls — mao gaiola triangular,
  rejeitada; D RIGHT +0,40/+0,20 — maos sobem pro rosto,
  rejeitada; E RIGHT -0,40/-0,20 — bracos descem, maos longe
  do rosto; F -0,55/-0,30 encosta demais nele; G final
  -0,48/-0,25 em _apply_player_controls (upper_arm/forearm,
  so amazon): maos descem em direcao ao apoio ao lado do
  corpo da fonte amazon, rosto limpa, garra superior some da
  frente da face. Folha/zoom em scratch fisica005dj-2026-12-18.
- Medidas (render com player_controls): ride 92,6/9,0, t25
  114,9/6,9 no limite; amazon 68,2/99,4, t25 67,5/62,3;
  base diff 13 px, titjob 1 px. Diff final x base >10:
  amazon 46.457/55.615 px. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual: amazon mao afastada ainda gaiola baixa e ele
  fundido; ride rosto quebrado pelo cabelo e ele massa
  reclinada; titjob ele fundido a direita e peca pouco
  legivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dk — amazon apoio, titjob janela, ride retrato
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes
  lidas no Godot real: A bracos amazon -0,48/-0,25 ->
  -0,52/-0,28, maos um pouco mais baixas no apoio, quase
  igual sozinha; B A + BODY_SEP titjob (0,29,0,0,25) ->
  (0,32,0,0,28), peca na mira, corpo/mesa dele recuam e
  ele le menos fundido a direita; C B + camera ride
  retrato pull 0,96->0,92, par maior sem cortar
  cabelo/cadeira; D final C + pulso amazon em concha
  0,85->0,65 e mao x0,80, mao afastada menor/mais plana
  no zoom. Nenhuma variante feia entrou. Folha/zoom em
  scratch fisica005dk-2026-12-18.
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite;
  amazon 68,2/99,4, t25 67,5/62,3; base diff 26 px.
  Diff final x base >10: ride 161.185/159.513 (camera),
  titjob 23.268, amazon 17.265/16.809 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual: amazon mao proxima ainda fragmentada/garra
  baixa e ele fundido; ride rosto quebrado pelo cabelo e
  ele massa reclinada; titjob ele fundido a direita e
  peca pouco legivel. Sem prova S25, 0.1/0.0.5 abertos.


## 0.0.5dl — apoio amazon fisico, mao titjob relaxada, braco ride
- Blow/opening nao duplicados (DeepSeek/MCP dono; rebase sobre
  91a7aca4 sem conflito). Variantes lidas no Godot real: A apoio
  amazon assimetrico L forte afundou a mao proxima na coxa,
  rejeitada; B assimetria inversa (L -0,44/-0,22, R -0,62/-0,34)
  baixou a garra distante sem afundar a proxima; C titjob curl
  forte 1,45/1,70/1,45 fragmentou/apontou, rejeitada; D titjob
  relaxada 0,85/1,00/0,85, aducao 0,40, pulso 0,30, mao 0,88 —
  dedos agrupados e leitura mais limpa; E ride braco dele 1,08 e
  mao 0,92, menos palito sem virar massa; F final B+D+E + settle
  fisico do apoio amazon por support/arm_jiggle. Folha/zoom em
  scratch fisica005dl-2026-12-18 (folha_005dl, zoom_005dl).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite; amazon
  68,1-68,2/99,4, t25 67,5-67,6/62,3; base diff 23 px. Diff final x base
  >10: titjob 2.324, ride 18.753/14.891, amazon
  18.353/19.566 px. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract
  (FAILURES 0).
- Residual honesto: amazon mao proxima ainda fragmentada/garra
  baixa e ele fundido; ride rosto quebrado pelo cabelo e ele
  massa reclinada; titjob ele fundido a direita e peca pouco
  legivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dm — bracos titjob descem, camera ride 3/4, amazon recua
- Blow/opening nao duplicados (DeepSeek/MCP dono). Variantes lidas
  no Godot real: A braco distante amazon -0,72/-0,42 quase igual,
  rota saturada, revertida; B bracos titjob -0,38/-0,20 com settle
  support — maos saem do rosto (prece) pros seios/peca, glande e
  haste legiveis entre os seios, rosto limpo; C camera ride eye
  (1,46,0,98,-0,02) — par centrado, ele separado a direita, menos
  corte a esquerda; D final B+C + BODY_SEP amazon
  (-0,030,-0,050,-0,090), peca na mira. Folha/zoom em scratch
  fisica005dm-2026-12-18 (folha_005dm, zoom_005dm).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract
  (FAILURES 0).
- Residual honesto: amazon garra distante e ele fundido; ride rosto
  ainda escondido pelo cabelo e ele massa reclinada; titjob mao
  direita fragmentada e ele fundido a direita. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dn — titjob bracos assimetricos em concha, ride pan cabeca
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A titjob
  assimetria L-0.48/R-0.30 — mao distante solta do seio pendurada,
  rejeitada (cuidado com o feio); B inversa L-0.30/R-0.48 +
  antebraco L-0.14/R-0.26 — maos em concha sob os seios, duas
  areolas visiveis, glande/haste legiveis; C camera ride longe
  (1.60,1.02,0.10) par menor e cabeca ainda cortada, rejeitada;
  D pan eye (1.52,1.00,0.02) look (-0.10,0.64,0.04) — perfil do
  rosto/orelha mais no quadro; E antebraco amazon R-0.48 quase
  igual, revertida. Final B+D. Folha/zooms em scratch
  fisica005dn-2026-12-18 (folha_005dn, zoom_005dn,
  zoom_titjob_AB, zoom_ride_CD, zoom_amazon_E).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite; amazon
  68,1-68,2/99,4, t25 67,5-67,6/62,3; base diff 5 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: amazon garra distante perto do rosto e ele
  fundido; ride rosto ainda quebrado pelo cabelo/cortado a
  esquerda e ele massa reclinada; titjob mao distante fragmentada
  na borda e ele fundido a direita. Sem prova S25, 0.1/0.0.5
  abertos.

## 0.0.5do — ride cabeca no quadro, amazon garra baixa/par maior, titjob mao no quadro
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A camera ride
  eye (1.66,1.06,0.14) look (-0.18,0.68,0.04) — cabeca inteira no
  quadro, par um pouco menor; B braco distante amazon R-0.78/
  antebraco R-0.46 — garra longe do rosto, apoio settle fisico
  support/arm_jiggle mantido; C camera titjob eye
  (-1.45,1.70,1.65) look (0.02,1.05,-0.09) — mao distante no
  quadro sem fragmentar na borda, areolas/haste legiveis; D final
  A+B+C + camera amazon eye (1.80,0.95,0.78) — par maior sem
  cortar perna. Nenhuma variante feia entrou. Folha/zoom em
  scratch fisica005do-2026-12-18 (folha_005do, zoom_005do).
  Nota: quota de disco estourou no meio; limpei PNGs de variantes
  antigas e cache .godot/imported, reimportei e rerodei ate PASS.
- Medidas: ride 92,6/9,0-9,1, t25 114,9-115,0/7,0-7,1 no limite;
  amazon 68,1-68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: amazon ele fundido e garra baixa presente;
  ride rosto ainda quebrado pelo cabelo e ele massa reclinada;
  titjob ele fundido a direita/mesa dominante. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dp (2026-12-18 noite, sobre 9b9fd795)
- A pele dele mais escura (scale 0,40/0,26/0,20 -> 0,31/0,20/0,155;
  sombra 0,34/0,28/0,24): coxa/braco dele separam mais dela na
  amazon/ride sem virar massa preta.
- B cabeca dela na ride vira p/ camera (spine.005 UP +0,38 em
  _apply_player_controls): rosto limpa das barras de cabelo,
  olho e rabo de cavalo legiveis; ganho claro na folha.
- C pulso dela na amazon (hand RIGHT -0,50): mao achata na coxa,
  menos garra apontando.
- D camera titjob eye (-1,55,1,68,1,58) look (-0,04,1,03,-0,09):
  par um pouco mais centrado, mesa ainda presente a direita.
- Medidas: ride 92,6/9,0 t25 114,9/7,0 no limite; amazon
  68,2/99,4 t25 67,5-67,6/62,3. Blow/opening nao tocados
  (DeepSeek/MCP dono, aguardando palavra da ponta).
- Residual honesto: amazon ele fundido e garra baixa menor;
  ride ele massa reclinada; titjob ele fundido a direita/mesa
  dominante. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dq (2026-12-18 noite, sobre adc7adb3)
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A cabeca ride
  UP 0,38->0,52 + RIGHT -0,06 (dois olhos fora das barras no zoom)
  e pulso amazon assimetrico L-0,68/R-0,36 com settle fisico
  support (mao proxima mais plana); B separacao/reclina dele —
  BODY_SEP amazon forte (-0,045,-0,055,-0,105) soltava o apoio da
  mao, moderado no final p/ (-0,035,-0,052,-0,095), peca na mira;
  tronco titjob reclina 1,10/lean -0,76 e ride recline 1,25;
  C mobiliario recua (cadeira titjob mais escura/estreita, tampo
  ride menos placa amarela) — ganho claro, par manda no quadro;
  D final A+B moderado+C + settle fisico support mais presente nos
  bracos/antebracos titjob e mao amazon proxima 0,76. Nenhuma
  variante feia entrou. Folha/zoom em scratch
  fisica005dq-2026-12-18 (folha_005dq, zoom_005dq).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,5/62,3; base diff 12 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: amazon garra baixa menor mas presente e ele
  fundido; ride ele massa reclinada sem rosto/braco legivel;
  titjob ele fundido a direita e peca pouco legivel. Sem prova
  S25, 0.1/0.0.5 abertos.

## 0.0.5dr — mobiliario recua, mao amazon plana, apoio fisico dele
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A tampo/
  monitor ride mais estreitos, escuros e recuados, plataforma/
  apoio titjob menores e braco dele amazon 1,26/1,15 -> 1,16/1,08
  — mesa deixa de dominar a ride, bracos dela aparecem e par manda
  no quadro; B bracos titjob mais baixos apontaram a mao e foram
  rejeitados (cuidado com o feio), mao amazon relaxada demais
  espalmou; C final A + cabeca ride UP 0,52 -> 0,58, mao amazon
  moderada (curl 2,00/2,38/2,05, polegar 0,65, aducao 0,35) e
  fisica dele por base absoluta: tronco assenta pelo canal
  support/velocidade do corpo e coxa/canela oscilam pelos canais
  thigh/calf_jiggle sem acumular, pelve/peca intactas. Folha/zoom
  em scratch fisica005dr-2026-12-18 (folha_005dr, zoom_005dr,
  cmpA/B/C, zoom_AB).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,5/62,3; base diff 0 px. Diff final x base
  >10: titjob 37.032, ride 85.499/85.724, amazon 11.147/16.952 px.
  PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0 onde o
  teste imprime contador).
- Residual honesto: amazon garra baixa menor mas presente e ele
  fundido; ride ele massa reclinada sem rosto/braco legivel;
  titjob ele fundido a direita e peca pouco legivel. Sem prova
  S25, 0.1/0.0.5 abertos.

## 0.0.5ds — tronco dele menos massa, camera titjob na peca
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A tronco/
  ombro dele 0,88 amazon/0,93 ride (escala perpendicular, pelve/
  peca intactas) + camera titjob orbita p/ peca/maos — blob do
  tronco amazon menor, rosto/areolas/peca titjob mais legiveis,
  mas massa dele a direita cresceu; B tronco 0,80/0,88 + camera
  intermediaria — blob amazon claramente menor, ride menos
  massa, titjob frontal sem mesa dominar; C final B + cadeira
  titjob mais escura e massa do tronco dele assentando pelo
  canal support (volume conservado, base absoluta). Folha/zoom
  em scratch fisica005ds-2026-12-18 (folha_005ds, zoom_005ds,
  cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde o teste imprime
  contador, 0 SCRIPT ERROR).
- Residual honesto: amazon garra baixa menor mas presente e ele
  ainda fundido; ride ele massa reclinada sem rosto/braco
  legivel; titjob ele fundido a direita. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dt — pulso dela em concha, tronco dele ride menor, camera titjob perto
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A pulso
  titjob -0,35 cobriu uma areola (rejeitada) + pulso amazon
  -0,80/-0,50 mao mais plana + tronco dele ride 0,88->0,82 blob
  menor; B camera ride mais frontal mobiliario dominou e par
  encolheu (rejeitada, cuidado com o feio), separacao amazon
  forte quase igual; C final pulso titjob -0,15 em concha sob os
  seios (areolas visiveis, settle support), separacao amazon
  moderada (-0,040,-0,052,-0,102) peca na mira, settle fisico
  support dos bracos titjob mais presente e camera titjob um
  pouco mais perto (par maior sem cortar). Folha/zoom em scratch
  fisica005dt-2026-12-19 (folha_005dt, zoom_005dt, cmpA/B).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,5/62,3; base diff 9 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0, 0
  SCRIPT ERROR).
- Residual honesto: amazon garra baixa menor mas presente e ele
  fundido; ride ele massa reclinada sem rosto/braco legivel;
  titjob ele fundido a direita e maos dela fragmentadas no
  zoom. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5du — cabeca dela amazon p/ camera, titjob frontal, blob dele menor
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A tronco
  dele ride 0,82->0,77/amazon 0,80->0,74 (blob menor, cabeca
  amazon mais legivel) + reclina/lean titjob 1,18/-0,84 quase
  igual; B cabeca dela amazon vira p/ camera (UP 0,40, como
  ride) olho fora das barras de cabelo + camera titjob orbita
  frontal (-1,30/1,66/1,62) duas areolas/peca central, mesa
  recua, ganho claro; C final UP 0,50 com settle fisico support
  no pescoco amazon + camera titjob (-1,24/1,66/1,66) par
  frontal sem cortar. Nenhuma variante feia entrou. Folha/zoom
  em scratch fisica005du-2026-12-19 (folha_005du, zoom_005du,
  cmpA/B).
- Medidas: ride 92,6-92,7/9,0, t25 114,9/7,0 no limite;
  amazon 68,1/99,4, t25 67,5-67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0, 0 SCRIPT ERROR).
- Residual honesto: amazon garra baixa menor mas presente e ele
  fundido; ride ele massa reclinada sem rosto/braco legivel;
  titjob ele fundido a direita e maos dela fragmentadas no
  zoom. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dv — par maior no retrato, palma assenta, blob dele menor
- Blow/opening nao duplicados (DeepSeek/MCP dono, aguardando
  palavra da ponta). Variantes lidas no Godot real: A staging dele
  (tronco ride/amazon 0,74/0,70, reclina ride 1,38, maos ride
  laterais/baixas fora da banda, tronco/maos titjob recuam) —
  quase igual sozinha, blob um pouco menor; B curl/adducao/pulso
  dela relaxados fragmentaram/espalharam os dedos no zoom —
  rejeitada, cuidado com o feio, parametros de mao restaurados;
  C final A + cabeca ride UP 0,64/amazon 0,56 com settle support,
  palma dela gira no eixo BACK e assenta pelo canal support
  (titjob sob o seio, amazon no apoio), settle fisico dele mais
  presente e pull retrato titjob 0,78/amazon 0,86/ride 0,88 —
  par maior, areolas/peca titjob e olhos ride/amazon mais
  legiveis, mao amazon proxima mais plana no zoom. Folha/zoom em
  scratch fisica005dv-2026-12-19 (folha_005dv, zoom_005dv,
  cmpA/B/C, zoom_AB).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite nas
  variantes A/B e 115,0/7,4 no internal_anatomy (captura C t25
  imprimiu 93,5/7,5, fase instavel ja registrada); amazon
  68,2/99,4, t25 67,5-67,6/62,3; base diff 4 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0 onde o
  teste imprime contador, 0 SCRIPT ERROR).
- Residual honesto: amazon garra distante menor mas presente e
  ele fundido; ride ele massa reclinada sem rosto/braco legivel;
  titjob ele fundido a direita e maos dela fragmentadas no zoom.
  Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5dw — verificacao DeepSeek 91a7aca4: regressao visual revertida
- Lucas autorizou inspecionar 91a7aca4. Render Muse no Godot
  real, sem UI e sem roupa, mesma camera/fases: base d091377a,
  ponta 9904410e (DeepSeek 826e55d2/246ebaec + frentes locais)
  e revertido local. Folha/zoom em scratch
  deepseek-verify-91a7aca4-2026-12-19
  (folha_verificacao, zoom_verificacao).
- Leitura: DeepSeek regrediu o blow — peca cruzando
  bochecha/nariz, boca fechada em fenda sob a haste, retirada
  sem boca aberta/lingua/selo e fio de saliva solto; opening
  virou fenda-badge estreita, sem ganho claro sobre a base.
  Testes da ponta passavam, mas metrica/teste sem ganho visual
  nao conta. Revertidos 246ebaec e 826e55d2; documentacao e
  folhas do DeepSeek mantidas como registro, frentes locais
  titjob/ride/amazon preservadas.
- Medidas blow: base/revertido funda 150,9 mm lateral 0,0
  dobra 10,4 graus, retirada 45,0/0,0; DeepSeek funda
  118,5 mm lateral 46,4, retirada 0,0/46,3 desalinhado.
  PASS pos-reversao: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract
  (FAILURES 0 onde o teste imprime contador).
- Residual honesto: boca ainda arco fino sem massa labial
  cima/baixo separada pela haste, opening badge no zoom,
  maos palidas/fragmentadas e mancha da coxa. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dx — apoio ride, blob dele menor, par maior no retrato
- Variantes lidas no Godot real: A bracos dela abrindo em
  titjob/ride/amazon fragmentou mao titjob e piorou garra
  amazon — rejeitada, cuidado com o feio; B so ride (braco/
  antebraco descem e abrem pro apoio com settle support) +
  tronco dele amazon 0,70->0,66/ride 0,74->0,70 + cadeira
  titjob/tampo ride mais escuros — braco ride separa do
  tronco, mobiliario recua; C final B + pull retrato titjob
  0,78->0,75/amazon 0,86->0,83/ride 0,88->0,85, par maior
  sem cortar cabelo/pe. Folha/zoom em scratch
  fisica005dw-2026-12-19 (folha_005dx, zoom_005dx, cmpA/B/C).
- Medidas: ride 92,6-92,7/9,0, t25 115,0/7,1 no limite;
  amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde o teste imprime
  contador).
- Residual honesto: amazon garra baixa e ele fundido; ride
  ele massa reclinada sem rosto/braco legivel; titjob ele
  fundido a direita e maos dela fragmentadas no zoom. Sem
  prova S25, 0.1/0.0.5 abertos.

## 0.0.5dy — local retoma blow/opening pos-reversao DeepSeek
- DeepSeek/MCP revertido em 0.0.5dw (regressao visual); cadeia
  local retoma blow+opening junto de titjob/ride/amazon.
  Variantes lidas no Godot real: A pads labiais visiveis
  achatados (fita larga/chata tom pele-rosa, gap menor
  abracando a haste, seguidos por mouth_open/lip_pull
  fisicos) — massa cima/baixo separada pela haste le na
  funda/rasa sem ovo rosa nem arco solto; B A + opening
  monte tom da banda (0,94/0,74/0,62), monte menor/chato e
  interior mais estreito — badge branco menor na aberta;
  C final B + maos opening alvo mais lateral na banda
  (dedos fora da entrada) + pull retrato titjob 0,75->0,72/
  amazon 0,83->0,80/ride 0,85->0,82, par maior sem cortar.
  Folha/zoom em scratch fisica005dy-2026-12-19
  (folha_005dy, zoom_005dy, cmpA/B). Nota: comentario inline
  em continuacao de Basis quebrou parse na 1a tentativa da
  variante A; corrigido p/ comentario em linha propria.
- Medidas: blow funda 149,9 mm no_limite dobra 10,4, rasa
  67,2/4,6; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,1/99,4, t25 67,6/62,3; base diff 34 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: boca massa labial ainda fina, fio rosa
  do nariz e massa marrom sob a mandibula seguem; opening
  maos palidas/fragmentadas, mancha da coxa e anus alvo no
  zoom; titjob/ride/amazon ele fundido/massa reclinada.
  Diferenca ref x jogo ainda reconhecivel. Sem prova S25,
  0.1/0.0.5 abertos.

## 0.0.5dz — blob dele menor, mobiliario recua, settle fisico apoio
- Blow/opening nao duplicados (DeepSeek correcao dono). Variantes
  lidas no Godot real: A bracos dela para dentro (BACK) em
  titjob/ride/amazon espalhou/fragmentou a mao titjob e piorou a
  garra amazon — rejeitada, cuidado com o feio; B tronco dele
  ride/amazon 0,70/0,66->0,64/0,60, tronco titjob reclina/lean
  1,24/-0,92->1,32/-1,00, cadeira/plataforma titjob e tampo/
  monitor ride mais estreitos/recuados/escuros + pull retrato
  forte — par maior e mobiliario recua, mas topo do cabelo
  titjob apertado; C final B moderado no pull (titjob 0,72->0,70,
  amazon 0,80->0,78, ride 0,82->0,80) + settle fisico support/
  arm_jiggle mais presente em braco/antebraco/palma dela nas tres
  poses. Folha/zoom em scratch fisica005dz-2026-12-19
  (folha_005dz, zoom_005dz, cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3; base diff 0 px. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0 onde
  imprime contador, 0 SCRIPT ERROR no render final).
- Residual honesto: titjob mao dela fragmentada no zoom e ele
  fundido a direita; ride ele massa reclinada sem rosto/braco
  legivel; amazon garra baixa e ele fundido. Diferenca ref x
  jogo ainda reconhecivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5ea — cabeca inteira no retrato, blob dele menor
- Blow/opening nao duplicados (DeepSeek correcao dono).
  Variantes lidas no Godot real: A pull retrato titjob
  0,70->0,76, amazon 0,78->0,84, ride 0,80->0,84 — cabeca
  inteira nas tres, mas par encolheu; B A + tronco dele
  ride/amazon 0,64/0,60->0,58/0,54 (perpendicular, pelve/
  peca intactas) — blob um pouco menor, quase igual sozinho;
  C final B + pull intermediario titjob 0,73/amazon 0,81/
  ride 0,82 — cabeca inteira sem perder o par grande.
  Folha/zoom em scratch fisica005ea-2026-12-19
  (folha_005ea, zoom_005ea, cmpA/B).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. Testes minimos abaixo.
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem rosto/
  braco legivel; amazon garra baixa, cabeca dele grande no
  primeiro plano e ele fundido. Diferenca ref x jogo ainda
  reconhecivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5eb — cabeca dela amazon corrigida, margem cabelo, settle apoio
- Blow/opening nao duplicados (DeepSeek correcao dono; Lucas
  autorizou qualquer execucao DeepSeek/Kimi e cadeia local).
  Variantes lidas no Godot real: A mira retrato titjob
  y -0,01->0,05 e ride 0,10->0,16 — margem do cabelo sem
  encolher o par; B tronco dele ride/amazon 0,58/0,54->
  0,52/0,48 e mao dela titjob/amazon menor — quase igual
  sozinha; C pull titjob/ride 0,73/0,82->0,71/0,80 com
  settle fisico support/arm_jiggle mais presente em braco/
  antebraco/palma — par maior, mas amazon pull 0,79 deixou
  a cabeca dela muito grande no print da direita (Lucas);
  D amazon pull 0,88 e E 0,96 — proporcao da cabeca melhora,
  E com topo vazio; F final E + mira amazon y 0,06->-0,04 —
  cabeca dela em proporcao, par sobe no quadro, pe inteiro,
  sem feio novo. Folha/zoom em scratch fisica005eb-2026-12-19
  (folha_005eb, zoom_005eb, cmpA/B, cmp_amazon_cabeca/F).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,1/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem rosto/
  braco legivel; amazon garra baixa e ele fundido. Diferenca
  ref x jogo ainda reconhecivel. Sem prova S25, 0.1/0.0.5
  abertos.

## 0.0.5ec — mobiliario recua, blob dele menor, maos dela menores
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, autorizou qualquer execucao/commit e cadeia
  local agente atras de agente). Variantes lidas no Godot real:
  A plataforma joelhos titjob 0,48x0,52->0,42x0,46, apoio pes
  menor, mesa ride mais estreita/escura/menos azul e tronco
  dele ride/amazon 0,52/0,48->0,49/0,44 — mobiliario recua,
  blob menor, joelhos seguem apoiados; B curl amazon
  2,00/2,38/2,05->1,85/2,20/1,90 e mao dela amazon
  0,70/0,76->0,66/0,72, titjob 0,82->0,78 — dedos mais
  agrupados no zoom, menos garra/fragmento; C final B + pull
  titjob 0,71->0,73 (margem do cabelo) e settle fisico
  support mais presente (braco titjob 0,080->0,095, apoio dele
  0,024+0,050->0,028+0,058 por velocidade) — ganho dinamico,
  still sem feio novo. Folha/zoom em scratch
  fisica005ec-2026-12-19 (folha_005ec, zoom_005ec, cmpA/B,
  zoomAB_hands).
- Medidas: ride 92,6/9,0, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob ele fundido a direita e maos dela
  fragmentadas no zoom; ride ele massa reclinada sem rosto/
  braco legivel; amazon garra baixa menor mas presente e ele
  fundido. Diferenca ref x jogo ainda reconhecivel. Sem prova
  S25, 0.1/0.0.5 abertos.

## 0.0.5ed — cabeca dela menor na amazon, margem ride, cadeira fina
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A pull retrato amazon
  0,96->1,02 e ride 0,80->0,86 — cabeca dela menor na amazon
  (queixa do Lucas no print da direita), margem ride maior,
  par um pouco menor; B A + tronco dele ride/amazon
  0,49/0,44->0,43/0,38 e pernas da cadeira/plataforma titjob
  0,05->0,035 — blob menor, mobiliario menos placa no primeiro
  plano; C final B moderado no pull (amazon 1,00, ride 0,84)
  + settle fisico dele support 0,028+0,058->0,034+0,064 por
  velocidade — ganho modesto e claro, sem feio novo. Folha/
  zoom em scratch fisica005ed-2026-12-19 (folha_005ed,
  zoom_005ed, cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob ele fundido a direita e maos dela
  fragmentadas no zoom; ride cabeca dela ainda encosta na
  borda esquerda e ele massa reclinada sem rosto/braco
  legivel; amazon garra baixa e ele fundido. Diferenca
  ref x jogo ainda reconhecivel. Sem prova S25, 0.1/0.0.5
  abertos.

## 0.0.5ee — margem ride, amazon sobe, maos dela menores
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A retrato amazon pull
  1,00->0,97 e mira y -0,04->-0,07, ride pull 0,84->0,88 e
  mira x -0,05, titjob pull 0,73->0,75 — cabeca dela ride sai
  da borda esquerda e par amazon sobe sem cabeca gigante, mas
  titjob encolheu; B A + tronco dele ride/amazon
  0,43/0,38->0,39/0,34 e tronco titjob reclina/lean
  1,32/-1,00->1,38/-1,08 — blob menor, quase igual sozinha;
  C final B com titjob pull de volta a 0,73, cabeca ride UP
  0,64->0,70+0,03*support, curl amazon
  1,85/2,20/1,90->1,70/2,05/1,78, titjob
  0,85/1,00/0,85->0,78/0,92/0,78 e mao dela amazon
  0,66/0,72->0,62/0,68, titjob 0,78->0,74 — maos menos
  fragmento/garra no zoom, ganho modesto e claro, sem feio
  novo. Folha/zoom em scratch fisica005ee-2026-12-19
  (folha_005ee, zoom_005ee, cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
  68,1/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob ele fundido a direita e maos dela
  ainda fragmentadas no zoom; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5ef — cabeca dela amazon em proporcao, mao mais plana
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A retrato amazon pull
  0,97->1,02 e mira y -0,07->-0,09, ride pull 0,88->0,86 —
  cabeca dela amazon menor em proporcao e par sobe, ride par
  um pouco maior; B A + tronco dele ride/amazon
  0,39/0,34->0,35/0,30, tronco titjob reclina/lean
  1,38/-1,08->1,44/-1,14, curl amazon
  1,70/2,05/1,78->1,58/1,92/1,66 e mao dela amazon
  0,62/0,68->0,58/0,64, titjob 0,74->0,70 — mao amazon mais
  plana/menos garra no zoom, blob um pouco menor; C final B
  + cabeca amazon UP 0,56->0,62+0,03*support e pulso amazon
  settle support mais presente — rosto 3/4 e palma assentando
  no apoio, ganho modesto e claro, sem feio novo. Folha/zoom
  em scratch fisica005ef-2026-12-19 (folha_005ef, zoom_005ef,
  cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob ele fundido a direita e maos dela
  ainda fragmentadas no zoom; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.


## 0.0.5eg — cabeca inteira titjob, par amazon maior, blob menor
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A camera retrato titjob pull
  0,73->0,78 e mira y +0,05->+0,09, amazon pull 1,02->0,94 e
  mira y -0,09->-0,05, ride pull 0,86->0,90 e mira x
  -0,05->-0,09 — cabeca dela titjob inteira no quadro, par
  amazon maior/centrado, ride com margem esquerda, ganho
  claro; B A + tronco dele ride/amazon 0,35/0,30->0,31/0,27,
  tronco titjob reclina/lean 1,44/-1,14->1,50/-1,20 e curl
  amazon 1,58/1,92/1,66->1,48/1,82/1,56 — blob um pouco
  menor, mao amazon mais plana no zoom; C final B + cabeca
  amazon UP 0,62->0,66+0,04*support e pulso amazon settle
  support mais presente — rosto 3/4 e palma assentando,
  ganho modesto e claro, sem feio novo. Folha/zoom em
  scratch fisica005eg-2026-12-19 (folha_005eg, zoom_005eg,
  cmpA/B).
- Medidas: ride 92,6-92,7/9,0-9,1, t25 114,9/7,0 no limite;
  amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0 onde imprime contador).
- Residual honesto: titjob ele fundido a direita e maos dela
  ainda fragmentadas no zoom; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.


## 0.0.5eh — par maior nas tres, mao mais plana, blob menor
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A curl amazon
  1,48/1,82/1,56->1,38/1,72/1,46, curl titjob
  0,78/0,92/0,78->0,85/1,00/0,85 e tronco dele ride/amazon
  0,31/0,27->0,28/0,24 — quase igual sozinha; B A + camera
  retrato titjob pull 0,78->0,74 mira y +0,09->+0,07, amazon
  pull 0,94->0,90, ride pull 0,90->0,86 mira x -0,09->-0,07
  — par maior nas tres sem cortar cabeca, ganho claro; C
  final B + cabeca amazon UP 0,66->0,70+0,05*support —
  olhos fora das barras de cabelo no zoom, areolas/peca
  titjob legiveis. Folha/zoom em scratch
  fisica005eh-2026-12-19 (folha_005eh, zoom_005eh, cmpA/B).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite;
  amazon 68,1-68,2/99,4, t25 67,5-67,6/62,3. PASS
  contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5ei — cabeca dela em proporcao amazon, rosto ride 3/4
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A amazon pull retrato
  0,90->0,98 mira y -0,05->-0,02, ride cabeca UP 0,70->0,80,
  titjob curl 0,85/1,00/0,85->0,95/1,10/0,95 — cabeca
  amazon um pouco melhor mas par encolheu, topo vazio;
  B A + pull intermediario titjob 0,74->0,72, amazon
  0,98->0,94 mira y -0,08, ride 0,86->0,90 — cabeca dela
  amazon em proporcao sem perder o par, ride margem/rosto
  3/4 olho visivel, titjob par maior, ganho claro; C final
  B + cabeca amazon UP 0,70->0,76 e tronco dele ride/amazon
  0,28/0,24->0,25/0,21 — rosto amazon mais 3/4, blob dele
  menor, sem feio novo. Folha/zoom em scratch
  fisica005ei-2026-12-19 (folha_005ei, zoom_005ei, cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite;
  amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5ej — amazon orbita frontal, rosto ride/amazon 3/4
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A cabeca ride UP 0,80->0,90,
  amazon 0,76->0,88, titjob curl 0,95/1,10/0,95->1,10/1,25/1,10
  — ride um pouco mais frontal, amazon quase igual (giro de
  cabeca saturado); B A + camera amazon orbita frontal
  eye (1,80,0,95,0,78)->(1,55,1,05,1,25) — rosto amazon
  frontal legivel, cabeca em proporcao, par um pouco menor,
  ganho claro; C final B moderado eye (1,65,1,00,1,05) +
  pull retrato amazon 0,94->0,90 — rosto amazon 3/4 dois
  olhos visiveis no zoom, par maior que B, ride rosto mais
  frontal, sem feio novo. Folha/zoom em scratch
  fisica005ej-2026-12-19 (folha_005ej, zoom_005ej, cmpA/B).
- Medidas: ride 92,6/9,0-9,1, t25 114,9/7,0 no limite;
  amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido/blob no primeiro plano. Diferenca ref x jogo
  ainda reconhecivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5ek — amazon/ride rosto frontal, cadeira titjob recua
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Variantes lidas no Godot real: A camera amazon mais
  longe/frontal eye (1,65,1,00,1,05)->(1,50,1,10,1,35),
  pescoco amazon UP 0,88->0,78, pernas cadeira titjob
  0,035->0,026 e material mais escuro — rosto amazon
  frontal, cabeca em proporcao, postes menos dominantes;
  B A + pull retrato amazon 0,90->0,86, titjob 0,72->0,70,
  camera ride orbita frontal eye (1,66,1,06,0,14)->
  (1,58,1,08,0,32) — par maior, rosto ride 3/4 dois olhos,
  seio ride legivel; C final B moderado titjob pull 0,71
  (margem cabeca) e pescoco amazon UP 0,82 com settle
  fisico support — ganho claro sem feio novo. Folha/zoom
  em scratch fisica005ek-2026-12-19 (folha_005ek,
  zoom_005ek, cmpA/B).
- Medidas: ride 92,6-92,7/9,0-9,1, t25 114,9/7,0 no
  limite (captura final fase instavel 93,5 registrada);
  amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido/blob no primeiro plano. Diferenca ref x jogo
  ainda reconhecivel. Sem prova S25, 0.1/0.0.5 abertos.

## 0.0.5el — DeepSeek 2: referencia nos olhos no blow, sulco no opening
- Ponta conferida por `git ls-remote`: `rose/menu-v2` em
  d45f4ce5 na abertura (local era 91a7aca4, rebase feito). Durante
  a rodada a ponta andou para 613953cf (0.0.5dz..ei, blob/maos/
  camera, sem tocar blow/opening): rebase refeito sobre ela,
  alteracao local preservada por stash, e as folhas de base e de
  escolhida foram refeitas nessa ponta. Folha real antes de
  decidir: mesmo palco, sem UI e sem roupa, 4 fases do ciclo,
  camera fixa por pose, recorte 2x no rosto e na entrada.
  Referencia = olhos do Lucas, nao numero.
- Blow, variantes lidas e rejeitadas: A pads como fitas em
  `ring_r*0.44` (tapavam a haste, mascara palida); B pads
  maiores em `ring_r` (bico de pato, labios 90 mm de altura);
  C pads desligados + anel com tubo 0,16/0,28 (mascara
  mauve sobre o rosto na funda); D anel maior 1,18 com
  tubo 0,108 (labio fora da haste, sobra fresta de guelra).
  Escolhida E: anel maior 1,10/1,12 com tubo 0,098/0,122
  (face interna do labio no raio da haste: boca aberta com
  massa em cima e embaixo, sem folha na frente), lingua
  como lamina na face inferior com a ponta no labio
  inferior, saliva reancorada na superficie do labio
  inferior (nao mais fio solto), cavidade menor e mais
  recuada.
- Opening, variantes rejeitadas: A teardrop 25,6 mm com
  fitas minora (virava oval badge e disco palido ao abrir);
  B canal estreito 9,2 mm sem labio (fenda sem borda); C
  labio em mesh unico sem canto de clitoris (sem leitura de
  introito); D escala do canal 2,1 (pontas soltas do
  labio). Escolhida E: canal estreito escuro com gradiente
  profundo->rosa em 4,6 mm, labio em mesh unico rosa->pele
  colado na borda do canal, clitoris e capuz curtos, anus
  em anel de gradiente com centro escuro, legivel no zoom.
- Medidas (canal_state, mesma sonda na base e na escolhida):
  funda 128,0 mm lateral 0,9; t25 91,4/0,4; rasa 45,0/0,2;
  retirada 66,4/0,5. Igual a base nas duas pontas (45,0/0,2 na
  rasa e 128,0/0,9 na funda): nenhuma regressao de eixo.
  `[selo]` da escolhida na funda e na retirada: vao_p10 -38,0
  a -26,0 mm na haste local, anel_p10 5,1 a 16,1 mm,
  fora_eixo 4,5 a 6,7 mm, n_cheek 0 nas quatro fases (a
  haste nao atravessa bochecha nem nariz) e n_pin 883-1832
  (labio na haste). Vao esticado (7,4/-3,4 mm, -3,6/-5,6 mm
  no raw) como antes.
- Aderencia medida no eixo: topo do fio de saliva 4,2-5,9
  mm do labio inferior (vertice) e 2,2-4,7 mm da haste em
  mergulho; lingua 4,2-8,3 mm da haste nas fases de
  retirada. Nada de fio solto.
- PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract (FAILURES 0 onde
  o teste imprime contador), rodados duas vezes: antes e
  depois do rebase final.
- Runner completo (`tests/run_scenetree_no_stage.sh`) andou
  17 suites antes de ser interrompido para liberar o Godot:
  8 PASS, 8 FAIL, 1 TIMEOUT (amostras passam;
  falhas em suites V1 antigas de ragdoll). Sem regressao nas
  suites do palco.
- Residual: mao dela no opening ainda le garra/palida;
  mancha da coxa; sem prova S25; 0.1/0.0.5 abertos.
## 0.0.5el — cabeca dela em proporcao amazon/ride, titjob margem
- Blow/opening nao duplicados (DeepSeek correcao/Kimi dono;
  Lucas dormindo, cadeia local agente atras de agente).
  Lucas julgou cabeca dela muito grande no print da direita
  (amazon frontal oval). Variantes lidas no Godot real:
  A pescoco amazon UP 0,82->0,62 com settle fisico support
  + camera amazon eye (1,50,1,10,1,35)->(1,68,1,04,1,18)
  — rosto 3/4 mais estreito, cabeca em proporcao, olhos
  visiveis; B A + pescoco ride UP 0,90->0,72, camera ride
  (1,70,1,06,0,18), cadeira titjob mais escura/pernas
  0,020 e pull titjob 0,73 — ride perfil estreitou mas
  olho sumiu no cabelo, moderado; C final B com ride UP
  0,82 e camera (1,64,1,07,0,25) — olho ride visivel 3/4,
  titjob margem de cabeca, amazon proporcao. Folha/zoom
  em scratch fisica005el-2026-12-19 (folha_005el,
  zoom_005el, cmpA/B).
- Medidas: ride 92,6/9,1, t25 114,9/7,0 no limite
  (captura B fase instavel 93,5 registrada); amazon
  68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract (FAILURES 0).
- Residual honesto: titjob maos dela fragmentadas no zoom e
  ele fundido a direita; ride ele massa reclinada sem
  rosto/braco legivel; amazon garra baixa menor mas presente
  e ele fundido/blob no primeiro plano; rosto ainda oval
  palido no zoom. Diferenca ref x jogo ainda reconhecivel.
  Sem prova S25, 0.1/0.0.5 abertos.

## Verificacao local da rodada DeepSeek 6ccaecb1/e642e3f1 (ponta 8d5b61c8)

- Folha Godot real base 9a19b61e x ponta 8d5b61c8, mesmas fases/camera, sem UI,
  sem roupa: `~/workspace/scratch/deepseek-verify-8d5b61c8-2026-12-19/`.
- Medidas identicas base/ponta: blow funda 150,9 mm no_limite, lateral 0,0,
  dobra 10,4 graus; rasa/retirada 45,0-45,9 mm. Testes minimos PASS
  (contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract; FAILURES 0 onde imprime contador).
- Leitura visual: regressao. Blow raso perdeu lingua horizontal legivel
  (virou flap fino vertical) e massa labial na funda afinou com fio vermelho
  do nariz mais visivel; opening virou fenda estreita com ponto-alvo acima,
  pior que a entrada oval legivel da base. Maos palidas/garra e mancha da
  coxa sem ganho.
- Decisao: reverter o codigo de 6ccaecb1 mantendo este registro; frente local
  0.0.5el preservada. Kimi segue dono da finalizacao blow/opening sobre a
  base revertida. Sem prova no S25; 0.1/0.0.5 abertos.

## Kimi — blow/opening finalizado sobre 2124480f
- Rebase sobre a ponta confirmada por ls-remote, sem reaplicar a regressão DeepSeek. Folha final referência/base/candidata na mesma câmera: [blow/opening](blow_opening_kimi/folha_final_2124480.png).
- Blow com selo legível sem oclusão escura; bochecha/torus da base após rejeitar fio grosso e gota das variantes. Medidas idênticas à base: funda 120/71,5 mm, rasa 46/74,7, lateral 0,0. Opening remove calcinha/mancha e revela sulco/lábios; sulco 77,3 -> 25,8 mm na nova base, perfil 1,002.
- Seis testes focados PASS/FAILURES 0, incluindo blow_opening_contact atualizado. Sem prova Android/S25. Iterações, MCPs e limites: [relatório Kimi](blow_opening_kimi/README.md).

### Verificacao local do Kimi aa263c31 (2026-12-19)
- Folha propria Godot 4.7.2 real base 2124480f x Kimi aa263c31, mesmas
  fases/camera, sem UI, sem roupa:
  `~/workspace/scratch/kimi-verify-aa263c31-2026-12-19/folha_verificacao_kimi.jpg`.
  Medidas identicas: blow funda 150,9 mm no_limite, lateral 0,0, dobra
  10,4 graus; retirada 45,0 mm. Testes minimos + blow_opening_contact PASS.
- Leitura visual: Kimi integral REJEITADO. Blow fundo ganhou flap rosa
  pendurado sob a haste e retirada perdeu a cavidade escura da boca aberta;
  opening com pele unshaded achatou o corpo, apagou volume das bandas e
  fez as maos sumirem em fantasma; dedos novos leram mais garra.
- Variante D local integrada: so o sulco/labios da opening do Kimi
  (entrada le fenda entre labios em vez de oval escuro/badge) + calcinha
  oculta na opening, sem unshaded, dedos e blow da base intactos.
  Residual: anus alvo no zoom, maos palidas/fragmentadas, mancha da coxa,
  boca arco fino. Sem prova no S25; 0.1/0.0.5 abertos.
- Blow local pos-Kimi: lingua menos disco (mais horizontal sob a glande na
  retirada, recolhida na funda) + pads labiais um pouco mais cheios/gap
  menor; funda segue 150,9 mm. Titjob retrato pull 0,73->0,80: cabelo
  inteiro no quadro sem cobrir areola. Amazon camera longe+FOV e ride
  pull maior renderizadas e rejeitadas (quase igual / par menor).

### 0.0.5en local (2026-12-19, sobre a899e38e)
- Lucas confirmou executar a899e38e mesmo com aviso de seguranca. Worktree
  limpa, captura base repetida (ruido de fase ate ~7k px amazon t25),
  variantes A blow / B opening / C staging lidas no Godot 4.7.2 real,
  folha base/final + zoom em
  `~/workspace/scratch/fisica005en-2026-12-19/folha_005en.jpg`.
- A blow: pads mais finos/largos e tom palido de pele, lingua mais
  estreita/curta com espessura — retirada le menos pa plana. Rota dos
  pads saturada; massa labial cheia cima/baixo segue pedindo fenda/bolsa
  na fonte limpa (rota documentada), nao remendo novo.
- B opening: interior do sulco mais fundo/escuro, anus menor com anel
  fino palido (menos alvo), maos mais laterais/baixas na banda.
- C staging: retrato titjob pull 0,80->0,84 e amazon 0,86->0,90 com mira
  ajustada (cabeca inteira, dela em proporcao), mobiliario ride mais
  escuro. Medidas intactas: blow funda 150,9 mm/lateral 0,0/dobra 10,4;
  ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25
  67,5/62,3. PASS contact_physics, blow_grossa_xray, internal_anatomy,
  male_body_toggle, pose_registry_contract, blow_opening_contact
  (FAILURES 0, 0 SCRIPT ERROR).
- Residual honesto: boca arco fino sem massa labial cheia, fio do nariz,
  massa marrom sob mandibula; opening badge/fenda, mancha da coxa, maos
  palidas/garra; titjob ele fundido/glande-bolha, ride ele massa
  reclinada, amazon garra baixa/blob dele. Sem prova no S25; 0.1 aberto.

### 0.0.5eo local (2026-12-19, sobre 81e5ab4a)
- Lucas autorizou 81e5ab4a e apontou no blow, entre os olhos, um
  "nariz de gato". Sondas no Godot real escondendo LipPad/LipRing/
  Saliva/TongueTip/OralCavity/Outline/SuckMark: o espinho rosa fica em
  todos; sem head_* sobram so as primitivas da boca. Causa: geometria/
  bake do nariz da fonte (ponta rosa + crease) lida no perfil, nao
  remendo nem campo de bochecha. Gate novo no campo (pele acima de
  -28 mm do plano da boca fora da difusao) como protecao; correcao
  definitiva e bake/fonte do nariz, residual nomeado.
- Opening juntando na bunda: sonda sem PatchLineart prova fonte+morph
  com sulco raso e entrada ausente. Sulco procedural alongado
  (half_h 28,5->34 mm, centro +3 mm) continuo ate o anus, labios com
  gradiente largo ate a pele da banda e rosa mais pele, anus sem alvo
  (centro tom da banda, anel quase pele). Variante labio 21 mm virou
  ovo palido e foi moderada p/ 15,5 mm. Folha/zoom/sondas em
  `~/workspace/scratch/fisica005eo-2026-12-19/`.
- Staging: retrato amazon pull 0,90->0,86 e ride 0,90->0,87, par maior
  com cabeca inteira. Medidas intactas: blow funda 150,9 mm/lateral
  0,0/dobra 10,4, retirada 45,0-45,9; ride 92,6/9,0, t25 114,9/7,0 no
  limite; amazon 68,2/99,4, t25 67,6/62,3. PASS contact_physics,
  blow_grossa_xray, internal_anatomy, male_body_toggle,
  pose_registry_contract, blow_opening_contact (0 SCRIPT ERROR).
- Residual honesto: nariz de gato da fonte, boca arco fino, opening
  maos palidas/garra e mancha da coxa, titjob ele fundido, ride ele
  massa reclinada, amazon garra baixa/blob dele. Sem prova no S25.

## 0.0.5eq — ajuste geral do rosto (2026-12-19)

Base `15be6d05` autorizada por Lucas ("rosto ainda bem ruim", boca totalmente
estranha, sinal preto embaixo dos olhos). Variantes lidas no Godot real:
A franja baixa ondulada cobriu o olho (rejeitada); B olho maior
(CEYE SX1.45 SY0.85, cilio 0.50), fill maior 0.040/0.046, franja reta
DROP-0.020, blush A0.18, estreitamento A0.19 — olho visivel semicerrado,
testa menor, mandibula/bochecha mais estreitas; C boca forte virou ovo rosa
destacado (rejeitada, cuidado com o feio); D final boca moderada (pads
0.0048+0.0022, tubo do anel intermediario, cor palida) — massa cima/baixo
mais legivel sem ovo. Bake defaults atualizados, GLB rebakeado (md5 confere
com a variante B). Medidas intactas: funda 150,9 mm no_limite, lateral 0,0,
dobra 10,4; ride 92,6/9,1 t25 114,9/7,0; amazon 68,2/99,4. Testes minimos
PASS. Residual honesto: lagrima preta fina sob o olho segue (causa estrutural
= buraco da pele, rosto do zero na fonte), boca ainda remendo procedural,
lingua em pa, massa marrom sob a mandibula. Prompt generico de sandbox para
a tecnica do rosto auditado fora do repo, grep de nomes do produto = 0.
