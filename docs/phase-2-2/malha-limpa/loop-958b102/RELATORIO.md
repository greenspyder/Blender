# Loop 958b102 — blow retrato/mecha/tronco/boca/tubo (ref 5e)

Critério do Lucas: nada sobe se a folha não estiver visivelmente
melhor que a base. Base `958b102` lida em retrato 720x1280:
terço superior vazio, testa enorme sem franja, boca em pontos
rosa, mecha em lâmina pontuda sobre a mandíbula, tronco
diagonal com patch visível, tubo cunha magenta no perfil.

## Causas medidas
- Franja: a borda central da `hair.front.004` está em y=1,751
  no GLB (sobrancelha 1,666-1,696) e a janela de stretch antiga
  só aplicava ~18 mm nela. Stretch cheio até 1,72-1,84 desce a
  borda ~60 mm: franja reta baixa como a ref 5e.
- Boca: o topo do anel labial ficava ~28 mm do centro contra
  raio ~55 mm da haste — anel inteiro dentro da seção, só
  pontos rosa apareciam. Fatores levam o lábio à superfície da
  haste; variante maior (arco pálido sobre o nariz) rejeitada.
- Mecha: recuo z de 195 mm + pilha em y=1,59 virava lâmina
  horizontal. Recuo curto, ponta em 1,50, mais para fora.
- Retrato: mira mais baixa e recuo menor — cabeça perto do
  topo, sem o terço vazio. Câmera frontal rejeitada (perna
  dele metade do quadro).
- Tronco STRAIGHTEN_PITCH -0,29 -> -0,32; tubo oval mais fino
  (topo 0,26, fundo 0,30, lateral 0,50 do raio local).

## Medidas (Godot real, sem regressão)
Funda t=0,410: profundidade 57,4 mm (teto 60), lateral 0,0 mm,
dobra inserida 11,8 graus; rasa t=0,750: 38,9 mm, lateral
0,2 mm, dobra 4,2 graus (reta ao sair).

## Testes
PASS: blow_grossa_xray_test (FAILURES 0), internal_anatomy_test,
v4_contact_limit_test, teste_controles_02, male_body_toggle_test.
0 SCRIPT ERROR nos renders.

## Residual honesto
Folha visivelmente melhor que a base no retrato (cabeça no
topo, franja baixa, selo rosa legível, tubo fino), não fechou
contra a ref 5e: tronco ainda diagonal, mecha ainda lâmina
preta sobre a mandíbula, patch visível no retrato, braço em
garra no centro. Sem prova no S25; 0.1 segue aberto.
