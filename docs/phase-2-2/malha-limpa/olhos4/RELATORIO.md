# Olhos rodada 4 (local, sem GLM, 2026-12-17)

Base `30331aff` (GLM aprovado), refs blow_novas d9988248/5edcd3fc.
Residuais atacados: cacos escuros no canto externo do olho,
remendinho palido oval no olho esquerdo na funda, sobrancelha quase
invisivel sob a franja, borda da franja serrilhada.

## Sondas (Godot real, zoom rosto funda/rasa)

- Esconder `RostoRemendo_low`: o oval palido some e o disco da testa
  limpa — a calota low era grande demais e vazava da silhueta.
- Esconder `RostoRemendo_brow`: triangulo preto volta (buraco da
  pele) — calota brow fica, so menor.
- Esconder `RostoCilios` e `head_002`: cacos do canto externo e o
  entalhe preto sob a franja persistem — sao pontas de mecha da
  `hair_front_004`, nao cilio desenhado nem olho da malha.

## Variantes renderizadas/lidas

- A calotas maiores/recuadas + sobrancelha grossa: calota vaza pela
  franja (lasca palida no cabelo), oval mais nitido. Rejeitada.
- B low minima + cilio curto/fino + sobrancelha a frente + franja
  6 mm mais baixa: oval some, sobrancelha aparece, mas a franja
  ganha espigao preto central. Franja revertida.
- C = B sem baixar a franja: ganho claro (oval quase some,
  sobrancelhas visiveis, disco da testa fraco).
- D recolher pontas laterais da mecha: caco direito reduz, mas
  expoe cunha cinza e degrau na franja. Rejeitada.
- E plato da franja mais largo + borda suavizada p/ reta + tom da
  calota casado: borda endireita, tom novo destaca o disco.
  Tom revertido.
- F final = E sem o tom novo + calotas brow/up menores + low
  minima (ang 0,06): oval some, sobrancelha desenhada visivel dos
  dois lados (largura 3,4 mm, 7 mm mais a frente), borda da
  franja mais reta, disco da testa fraco/menor.

## Medidas/testes

- Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
  graus (iguais a base). Pixels escuros caixa olho direito funda
  16.283 -> 15.652; testa 11.305 -> 11.186.
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract; 0 SCRIPT ERROR.

## Residual honesto

- Cacos escuros no canto externo direito e entalhe preto sob a
  franja a esquerda continuam (pontas de mecha da fonte GLB;
  recolher expoe cunha cinza). Cunha cinza/marrom no canto do
  olho na rasa continua.
- Disco fraco da calota ainda le na testa em zoom maximo.
- Sem prova no S25; 0.1 aberto. Renders em
  scratch/olhos4-2026-12-17 (base, candA-F, sondas, folha).
