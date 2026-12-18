# Olhos33 - rosto largo: mecha cobre orelha, blush estreito (2026-12-17)

Base `a4ced398` (olhos32). Lucas: rosto muito largo; nao parar
enquanto a diferenca ref x jogo for irreconhecivel; cuidado feio.

## Variantes (Godot real, zoom rosto funda+rasa)
- A taper 0.075/cap 0.062: silhueta igual, caco cinza na
  bochecha. Rejeitada.
- B mecha p/ dentro/frente + franja estreita: orelha maior
  exposta, espinho preto. Rejeitada.
- C pull p/ boca 0.038: caco, silhueta igual. Rejeitada.
- D campo estendido 0.200/fall 0.190: mancha cinza grande,
  silhueta igual. Deslocamento nao estreita a silhueta.
- E mecha por fora/frente + domo baixo + blush estreito:
  orelha sombreada, mas lamina preta a esquerda.
- Final: E sem domo baixo/franja estreita, avanco da mecha
  so no lado da orelha (oposto vira lamina). Orelha coberta/
  sombreada pela mecha descendo, blush 56->47 mm estreito,
  rosto le menos largo sem caco/espinho.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
0 SCRIPT ERROR no render final.

## Residual
Rosto ainda largo no zoom maximo (mandibula/bochecha massa
palida; deslocamento so mancha), franja domo liso, mecha
massa unica, olho desenho planar, arco so lado camera.
Diferenca ref x jogo ainda reconhecivel. Sem S25; 0.1 aberto.
