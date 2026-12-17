# Blow loop 32c0568d — paisagem peitos inteiros, palpebra semicerrada, tronco de frente

Base `32c0568d`, refs `blow_novas` d9988248/5edcd3fc. Folha/renders em
`~/workspace/scratch/blow-loop-32c0568d-2026-12-17/` (base, candA–F, final,
folha_ref_base_final.jpg), lidos no Godot real.

## Variantes
- A palpebra topo -0,09→-0,22 / baixo 0,06→0,10 (ficou: olho mais
  semicerrado como a ref, sem deformar o rosto).
- B palpebra -0,45/0,16 (rejeitada: palpebra funde na franja, olho distorce).
- C camera retrato fov 46 + mira -0,16 e paisagem fov 46 (rejeitada no
  retrato: patch vermelho aparece no rodape; paisagem ganhou peitos inteiros).
- D retrato fov 42/mira -0,12 (rejeitada: patch ainda visivel).
- E retrato volta a base, paisagem fov 40→46 (ficou).
- F E + TORSO_YAW 0,09→0,18 (final: tronco mais de frente, selo intacto).

## Medidas/testes
Funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° (iguais a base).
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. 0 SCRIPT ERROR.

## Residual
Sobrancelha triangular grossa (geometria), risco marrom da dobra da
comissura, perna dele domina a esquerda na paisagem, saboneteira le arco
desenhado. Sem prova no S25; 0.1 aberto.
