# Loop 1f06437 — blow retrato/perna/mecha/franja/tronco/tubo (ref 5e)

Critério do Lucas: nada sobe se a folha não estiver visivelmente
melhor que a base. Base lida em retrato 720x1280: perna dele
diagonal dominando o quadro, corpo dela diagonal inteiro com o
patch visível, faixa de testa exposta sob a franja, mecha em
massa pontuda sobre a mandíbula, tubo magenta sob a mandíbula
no perfil. Referência 5e: ele cortado à esquerda, ela da
cintura para cima, franja reta baixa, mecha até a mandíbula.

## Variantes renderizadas e lidas antes de editar
- Câmera frontal caía dentro da perna dele (massa marrom cheia);
  lado alto ganhou. Pull de retrato 2,05 revelava o corpo
  inteiro; recuo curto compõe cabeça/peitos/cintura.
- Tronco STRAIGHTEN_PITCH -0,34 empurrou a cabeça para a borda
  direita (rejeitado); -0,29 manteve a cabeça no quadro com os
  peitos mais frontais.
- Franja: a folha hair.front.004 tem borda em y=1,63 e topo em
  1,848 (medido no GLB); descer a folha inteira abria a faixa
  de testa. Agora a borda estica 44 mm para baixo e o topo fica.

## Mudanças (só blow_grossa, rosto intacto)
- Câmera de lado alto eye (-0,32, 1,09, -0,94), look
  (0,43, 0,87, -0,45); retrato com recuo curto (pull até 1,28)
  e fov 45, paisagem fov 50. Perna dele vira massa cortada à
  esquerda e a haste entra horizontal, como na ref 5e.
- Tronco mais ereto: STRAIGHTEN_PITCH -0,25 -> -0,29.
- Franja esticada sem faixa de testa; mecha lateral mais para
  fora/atrás (x ±138 mm, z -195 mm) e ponta terminando mais
  alta (1,59), menos pontuda sobre a mandíbula.
- Cortina de trás mais estreita/curta (bob), sem rabode fino.
- Tubo da garganta mais fino no raio-X: oval topo 0,32, fundo
  0,36, lateral 0,60 do raio local.

## Medidas (Godot real, 9 fases, sem regressão)
Funda t=0,410: profundidade 57,4 mm (teto 60), lateral 0,0 mm,
dobra inserida 11,0 graus; rasa t=0,750: 38,9 mm, lateral
0,2 mm, dobra 0,1 grau (reta ao sair).

## Testes
PASS: blow_grossa_xray_test (FAILURES 0), internal_anatomy_test,
v4_contact_limit_test, teste_controles_02, male_body_toggle_test.
0 SCRIPT ERROR nos renders.

## Residual honesto
Melhorou contra a base, não fechou contra a ref 5e: mecha ainda
lê massa preta pontuda sobre a mandíbula, tronco ainda diagonal
com patch na borda inferior do retrato, boca pequena em pontos
rosa na fase funda e tubo ainda cunha magenta sob a mandíbula
no perfil. Sem prova no S25; 0.1 segue aberto.
