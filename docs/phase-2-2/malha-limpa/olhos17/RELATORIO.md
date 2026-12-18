# Olhos17 — cílio estava embaixo do olho (2026-12-17)

Base `2c95e23e` (olhos16). Lucas: olho não estava legal, flick afiado,
cuidado com o feio, só ganho claro.

## Causa raiz

A âncora do rosto inverte o y na tela: `+y` local é baixo. O desenho
tratava `+up` como pálpebra superior, então o cílio grosso caía **embaixo**
da íris e a linha fina em cima — olho de cabeça para baixo na leitura.

## Variantes (Godot real, zoom rosto funda+rasa)

- A flick mais longo/fino sem corrigir o lado: quase nada mudou, olho
  menos definido — rejeitada como final.
- B lados corrigidos (abertura maior e cílio no `-y`, sombra de pálpebra
  acima, luz da íris embaixo, flick 7,5 mm afiado com ponta fina):
  ganho claro, cílio em cima como a ref `d9988248`.
- C refino de B: abertura superior 9,8→8,4 mm, cílio mais fino,
  íris maior/subida — ficou.
- D franja pontas mais fundas + fio mais contrastado: neutro na folha,
  revertido (só entra ganho claro).

## Medidas/testes

Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual

Franja domo liso, mecha massa única, espinho atrás da orelha, olho
desenho planar, sobrancelha direita quase invisível sob a franja.
