# 0.0.5ie — telemetria abertura x diametro (blow_grossa)

Base `0fc14c63`. Sonda de telemetria no Godot real, t=0,50..1,50
passo 0,05: profundidade, diametro p50 no plano labial, alvo
(diametro-3), mouth_open, pads, cavidade.

## Causa provada
- Diametro real no plano: 46,6 mm retirada / 51,2 mm funda.
- Fisica recebia `PIECE_SHAFT_RADIUS=0,048` como raio (era o
  diametro): alvo de abertura 93 mm, `mouth_open` ~0,89 quase
  constante no ciclo inteiro — abertura saturada, nao seguia a peca.
- `ring_r` do selo travado em clamp fixo 40 mm; pads 62,7/70,7 mm
  contra alvo 43,6/48,2 mm.

## Correcao
- Raio p50 medido no plano labial (`_mouth_shaft_r_m`, suavizado)
  alimenta `shaft_r_m` na garganta.
- `MOUTH_APERTURE_MAX_MM` 105 -> 60 (teto anatomico real; 105
  saturava o canal). Teste atualizado p/ raio medido 25,6 mm e
  alvo 48,2 mm — correcao de telemetria, criterio igual.
- `ring_r = clamp(raio_medido*1,38, 30, 40)`: selo segue o
  diametro medido.

## Variantes (folha lida)
- A so fisica medida: quase igual visual, canal dessaturado
  (mouth 0,72-0,87 seguindo diametro/profundidade).
- B A+ring 1,38: selo da retirada mais justo, pontinha rosa some.
  Pads 49,8 retirada / 62,2 funda; cavidade 61,1/76,5.
- C ring 1,50: pontinha rosa volta na retirada — rejeitada.

## Medidas/testes
Funda 150,9 mm, retirada 45,9 mm (inalteradas). PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.

## Residual
Ganho claro mas sutil: bico ainda le no perfil funda, fundo
pequeno, placa lateral, bochecha plana longa, 29,8 mm fora.
Diferenca ref x jogo segue reconhecivel. Sem prova no S25;
0.1/0.0.5 abertos.
