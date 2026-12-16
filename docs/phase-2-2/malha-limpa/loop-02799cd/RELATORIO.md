# Loop sobre 02799cd (2026-12-16)

Frentes: anel labial + lingua como geometria, patch da opening,
amazon pose/maos, postura da blow_grossa (Lucas: cabeca menos
inclinada p/ baixo, corpo um pouco mais baixo, mais reta).
Prints nossos no Godot real, folha antes/final lida inteira
(scratch/loop-02799cd-2026-12-16/, 56 renders, 0 SCRIPT ERROR).

## Blow_grossa
- Anel labial procedural (toro unitario escalado) + ponta de lingua
  (elipsoide) criados no palco e posicionados a cada quadro no
  quadro do selo (_update_lip_ring apos _blow_flush): centro entre
  origem do selo e centro dos labios, raio = min(haste, 48 mm)
  + 4 mm (teto 52 mm; a 1a tentativa com raio de setor 71-82 mm
  lia fita/disco vermelho sob o queixo e foi descartada), tubo
  0,11 do raio. Lingua sob a haste, ponta junto ao anel.
- Leitura honesta: no perfil o anel le arco vermelho sob a haste
  (mais espesso/legivel que a linha de antes), ainda NAO anel
  fechado visivel de frente; lingua pequena, some atras da haste
  no pico. Nao fecha o item da referencia d9988248.
- Postura: EXTRA_PITCH_HEAD -0,22 -> -0,30, NECK -0,12 -> -0,15,
  tronco endireita -0,04 rad em spine.001-.003, pelve desce
  50 mm (DEF-spine local -Z = -Y mundo, medido: pelvis y
  0,438 -> 0,388; cabeca y -34 mm, olho ~igual, labio +4 mm em
  t=0,25). Variante forte (-0,38/-0,07) cobriu o rosto com a
  perna dele e foi revertida p/ este meio-termo.
- Garganta sem regressao: profundidade 55/87/88/59 mm, lateral
  ~0 nas 4 fases (antes 55/88/88/59).

## Opening
- Puxada mais forte (OPEN_PULL), curl dos dedos positivo
  0,42/0,58/0,42 (negativo cruzava os dedos em trelica),
  opening_amount teto 0,88, interior do patch escurecido
  (skin.patch.interior x(0,85,0,42,0,52), patch.mesh.anatomica
  x(0,90,0,58,0,68) so nesta pose).
- Leitura: maos nas laterais com dedos curvados (antes palmas
  planas no centro), interior rosa escuro (antes buracos palidos).
  Residual: patch ainda le coracao/gravata no zoom maximo -
  geometria do morph, nao cor; maos nao leem puxando massa.

## Amazon
- Camera do palco mais perto (fator 0,78): par legivel, cabeca
  fora do quadro no topo em t=0,5 (residual).
- Maos dele miradas por IK nos quadris dela a cada quadro
  (DEF-ass lateral +110 mm, +50 mm, -80 mm atras): pulso final
  (0,205,0,582,-0,063)/(-0,241,0,600,-0,102). Canal sem regressao:
  profundidade 54 mm, lateral 13 mm em t=0,5.
- Residual: ele continua torcido/fundido atras dela com corpo ON,
  perna vertical na frente; OFF resolve a leitura.

## Testes
blow_grossa_xray_test, internal_anatomy_test, teste_controles_02,
male_body_toggle_test: PASS (linhas conferidas). 0 SCRIPT ERROR
nos 56 renders finais. 0.1 segue aberto, sem prova S25.
