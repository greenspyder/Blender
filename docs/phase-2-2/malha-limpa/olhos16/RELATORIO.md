# Olhos rodada 16 (2026-12-17)

Base `64977492` (olhos15), refs blow_novas d9988248/5edcd3fc.
Lucas: olho nao esta legal, prioridade olho bonito e visivel
(iris, cilio, palpebra), cuidado com variante feia/engracada.
Local, sem GLM/Kimi.

## Variantes renderizadas e lidas (Godot real, zoom rosto)
- A olho maior (amendoa 46 mm, abertura 15,8 mm) + cilio afilado
  com flick externo: olho aparece, flick um pouco afiado.
- B iris/cilio grossos demais: banda preta cobre a iris, olho
  sonolento/quase fechado -- rejeitada.
- C equilibrio: amendoa 45 mm, abertura 15,0 mm, iris 22 mm com
  anel limbico 24 mm, cilio afilado moderado, flick 3,2 mm.
- D final: perfil de palpebra superior cheio/convexo e inferior
  mais plano (antes parabola/crescente), mesmo C. Rebase sobre
  olhos15 mantendo franja baixa, blush suave, nariz e sobrancelha
  da rodada 15.

## Medidas (mesma camera, caixa do olho principal)
- Pixels castanhos de iris: funda 824 -> 1122 (+36%),
  rasa 295 -> 335 (+14%) contra a base olhos15.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral
  0,0/0,2 mm, dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: olho ainda desenho planar, flick externo um
pouco afiado, franja domo liso e mecha massa unica preta da
rodada 15 continuam. Sem prova no Galaxy S25; 0.1 aberto.
