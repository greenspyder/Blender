# Olhos19 — selo boca/peça + cabelo/sobrancelha (2026-12-17)

Base `19932041` (olhos18). Lucas: peça entrando? melhorar muito
contato boca/peça (selo, lábios, bochecha, língua, saliva);
franja domo, mecha massa, sobrancelha invisível, cunha no canto
do olho; cuidado com o feio.

## Variantes (Godot real, zoom rosto+boca funda+rasa)

- A bases orbitais menores + sobrancelha deslocada: sobrancelha
  quase sumiu, cunha igual — rejeitada/revertida.
- B cabelo: pontas de mecha largas na borda da franja, faixas
  largas suaves (sem sulco/nervura), mecha lateral com fenda de
  separação e frente cobrindo mais a têmpora — ganho pequeno limpo.
- C boca: lábio mais cheio/rosado, língua maior, saliva/ponte
  legíveis, bochecha cheia/acompanhando mais — língua/saliva
  melhoraram, anel ainda invisível.
- D tubo do lábio bem mais grosso: ainda invisível. Sonda sem
  `LipRing`: só 502 px (funda) / 966 px (rasa) — anel atrás da
  peça/bochecha.
- E anel no centro da haste, p/ frente e lado da câmera: arco
  labial apareceu, rosa demais + ponto de língua na funda.
- F lábio pálido/afino: arco pálido selando a haste nas duas
  fases, língua sob a haste na rasa, fio de saliva legível.
- G final: língua recolhe na funda; sobrancelha sem depth-test
  (visível sob a franja dos dois lados, sem arco solto).

## Medidas/testes

Pixels pálidos de lábio/língua na caixa da boca: funda
1.779→2.879, rasa 1.605→3.156. Anel raio 44,1 mm, projeção
rasa -28,1 mm; compressão do selo 5,3 mm na rasa.
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. PASS: `blow_grossa_xray` (FAILURES 0),
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`.
Sem prova no S25, 0.1 aberto.

## Residual

Franja ainda domo liso, mecha ainda massa (separada), cunha
pálida pequena no canto externo, olho desenho planar, ponto
rosa pequeno de língua na funda, arco labial só do lado da
câmera (não anel fechado legível inteiro).
