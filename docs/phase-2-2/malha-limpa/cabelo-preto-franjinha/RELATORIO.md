# Cabelo preto + franjinha, peitos p/ camera (blow_grossa)

Pedido de Lucas (2026-12-16 20:52-20:57 BRT): cabelo preto com
franjinha igual a referencia d9988248; peitos redondinhos igual a
referencia em forma/projecao/camera sem quebrar a base H16; deixar
ela bem parecida com a referencia (cabelo, franja, peitos, rosto,
blush, boca, postura, camera) com prints referencia x jogo.

Base: boca/blush/saliva rebaseado sobre a ponta 7f32365 (commit
local 17ab223). Folha lida inteira antes de anunciar:
scratch/cabelo-preto-franjinha-2026-12-16/folha_ref_antes_depois.jpg
(referencia em cima; antes/depois palco t25/t75; rosto 3/4 e perfil
OFF; peitos x base H16 frente/perfil). Variantes em folha_variantes,
folha_franja_cam e folha_shape no mesmo scratch.

## Diagnostico

- Antes, na blow_grossa, hair_front_004/005 estavam recolhidas e so
  restava cortina de tras + couro cabeludo lilas: lia calota rosa,
  sem franja nem mechas, longe da referencia (bob preto, franja reta
  sobre os olhos, mechas laterais ate a mandibula).
- O couro cabeludo e head_002 superficie 4, material hair.sam.007:
  recolorir so os nos hair_* deixava faixa lilas no topo (medido).
- Variantes renderizadas e lidas: preto so cortina (calota rosa);
  005 visivel (massa lateral, franja ilegivel); ambas (idem 004,
  mais sujo); franja procedural autorada (lia viseira retangular +
  mecha em espinho, rejeitada); 004 crua preta (franja em arco alto
  + massa em laco na mandibula/ombro e fios sobre bochecha/boca).
- Peitos: forma H16 julgada perfeita por Lucas em 2026-12-14 e
  estacionada. O que faltava era projecao/camera: tronco diagonal,
  peitos mais baixos e mamilos mais pontudos que a referencia,
  massa dele dominando a esquerda.

## Ajuste (so blow_grossa; base/H16 e outras poses intactas)

- Cabelo preto absoluto nos materiais hair.sam.007 (preto azulado
  0.016/0.015/0.026, roughness 0.40, specular 0.74) e hair.sam.009
  sombra (0.035/0.030/0.052, roughness 0.55), cull desligado. Pega
  franja, mechas, cortina e couro cabeludo: sem faixa lilas.
- hair_front_004 volta visivel e moldada em espaco de repouso
  (_shape_blow_hair_front): centro da franja desce 30 mm e avanca
  6 mm; massa lateral baixa (|x| > 70 mm, y < 1,60 m) recolhe p/
  x +-70 mm, desce 60 mm e recua 90 mm no pico do peso. O laco vira
  mecha lateral em ponta junto a mandibula/ombro. hair_front_005
  continua recolhida (lamina sobre a bochecha).
- Peitos p/ camera sem tocar forma: ORG-spine.003 yaw 0.69 -> 0.72
  (peitos/ombros/bracoes pendem do ORG). Variante tronco mais ereto
  (STRAIGHTEN_PITCH -0.21, TORSO_YAW 0.20, ORG 0.76, camera mais
  perto) foi renderizada e rejeitada: cortava os peitos embaixo e
  regredia o canal (profundidade 22,8 -> 18,5 mm, lateral
  14,3 -> 20,5 mm em t=0.25). Camera do palco mantida.
- Blush grande, saliva larga, labios palidos e relevo de veia sem
  cor vem do commit rebaseado 17ab223 sobre 7f32365.

## Medidas (Godot real, sem roupa)

- Garganta sem regressao: t=0.25 profundidade 22,8 mm, lateral
  14,3 mm; t=0.75 profundidade 17,8 mm, lateral 7,3 mm. Identico
  ao antes (cabelo/peito nao mexem mira/canal).
- Base H16 intacta: DEF-breast L (0.09064, 1.462057, -0.039049),
  R (-0.090418, 1.462057, -0.039049), igual ao antes.
- Renders depois3 exit 0, 0 SCRIPT ERROR.

## Testes

PASS: blow_grossa_xray_test 14/14, v4_contact_limit_test,
internal_anatomy_test, teste_controles_02 22/22,
male_body_toggle_test 9/9.
FAIL pre-existente, nao afrouxado: erection_model_test 2 falhas
(blow nasce dura h=1.00, teste espera murcho -> duro).

## Leitura da folha e residuais

Depois: cabelo preto com franja e mecha lateral em ponta
emoldurando o rosto, blush nas bochechas/nariz, boca palida com
saliva legivel, peitos redondos virados p/ camera ocupando a metade
inferior, ele cortado a esquerda, haste horizontal. Muito mais
perto da referencia que a calota lilas de antes.

Residual honesto: franja ainda em arco (referencia e reta e mais
baixa); mecha lateral longa em ponta ate o peito (referencia para
na mandibula/pescoco); tronco ainda diagonal e mesa no quadro
(referencia e ereta, cintura p/ cima); blush ainda mancha sob os
olhos e menor que a referencia; saliva discreta no palco; labio
superior atras da glande na fase funda; perna/massa dele domina a
esquerda com corpo ON (OFF resolve). Sem prova no S25; 0.1 aberto.
