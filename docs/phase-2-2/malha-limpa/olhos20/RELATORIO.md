# Olhos20 — contato boca/peça (2026-12-17)

Base `252db036` (olhos19). Lucas: peça entrando? melhorar muito
o contato boca/peça — anel fechado, lábios, bochecha, língua,
saliva; cuidado com o feio/engraçado.

## Variantes (Godot real, zoom boca funda+rasa)

- A anel bem maior/rosa forte: argola rosa pendurada — rejeitada.
- B suave: arco legível na funda, laço com a língua na rasa.
- C projeção menor: laço persiste (língua fundia no arco).
- D língua menor/separada à frente: língua lê sob a haste.
- E centro do anel sobe: laço solto pior — revertido.
- F anel abraça a glande na rasa (raio -12%): arco inferior
  ainda pendurado.
- G centro segue a boca (0,95): anel some atrás da bochecha.
- H centro 0,86: selo fino demais.
- I/final centro 0,80 + offset câmera restaurado: arco labial
  rosa-pálido selando a haste na funda; na rasa arco + língua
  separada sob a haste + fio de saliva legível, sem laço/blob.

## Medidas/testes

Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. PASS: `blow_grossa_xray` (FAILURES 0),
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`.
Sem prova no S25, 0.1 aberto.

## Residual

Arco só do lado da câmera (anel fechado inteiro não lê), bochecha
ainda massa lisa, língua é ponta desenhada, franja domo/mecha
massa continuam.
