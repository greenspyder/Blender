# Olhos22 — bochecha segue o selo (2026-12-17)

Base `5d3b6157` (olhos21). Lucas: sem bochecha acompanhando,
boca solta — prioridade bochecha segue selo, cheia/sucção,
contato com a peça (refs blow_novas d9988248).

## Causa
Deformação da bochecha existia mas era invisível: normal
autorada pura (sem sombreamento do bulge) e teto de
deslocamento de 18 mm; blush/marca ancorados no osso, parados
enquanto o anel se movia — boca lia solta da bochecha.

## Variantes (Godot real, zoom boca funda+rasa)
- A forte (bulge 22 mm, segue -28 mm, normal recalculada
  35%): bochecha enrugada/facetada — rejeitada (feia).
- B suave (bulge 18 mm cheia na funda, -7 mm afunda na
  sucção, segue -22 mm na retirada, teto face 30 mm, normal
  misturada 15%): sombreamento leve sem ruga. Ficou.
- C blush e marca de sucção ancorados entre bochecha e selo
  (lerp p/ ring_c com rasa/sucção): massa rosa acompanha a
  boca. Ficou.
- D puxão mais forte (blush 28% rasa, marca 42%): bochecha
  puxa p/ o selo na retirada, cheia na funda. Final.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; 0 SCRIPT ERROR. PASS: `blow_grossa_xray`
(FAILURES 0), `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual
Bochecha ainda massa com gradiente (forma segue pouco na
silhueta), arco só do lado da câmera, franja domo, mecha
massa, língua ponta desenhada.
