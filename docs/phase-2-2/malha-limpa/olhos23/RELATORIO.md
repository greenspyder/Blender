# Olhos23 — silhueta da bochecha segue a boca (2026-12-17)

Base `aba97859` (olhos22). Lucas: sem bochecha acompanhando,
boca solta — prioridade silhueta segue a boca, franja domo,
mecha massa, cuidado com feio/engraçado.

## Causa
O bulge existia (disp até 30 mm no mundo, medido por sonda)
mas não lia na silhueta: exclusão `r < seal_r+12 mm` matava
quase toda a bochecha com a haste grossa, a difusão de 14
iterações achatava o resto, o campo parava a 110 mm dos
lábios (antes da mandíbula) e a direção radial vai p/ a
câmera, não p/ a silhueta. Normal 15% = volume invisível.

## Variantes (Godot real, zoom rosto funda+rasa)
- A pin do disp + bulge 26 mm: quase nada mudou (579/959 px).
- B campo 145 mm, exclusão 3 mm, queda pela distância aos
  lábios: mandíbula começa a encher (1.185/3.091 px).
- C follow -18/-38 mm (bochecha vem p/ a boca também na
  funda) + normal 30%: contorno da bochecha sombreia.
- D massa desce por baixo da haste (-upv 0,55): fecha o vão
  anel-mandíbula, silhueta mais cheia nas duas fases. Final.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; diff final×base 1.424 px funda / 3.415 px rasa;
0 SCRIPT ERROR. PASS: `blow_grossa_xray` (FAILURES 0),
`internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual
Arco labial ainda só do lado da câmera e pendurado abaixo
do queixo, franja domo liso com ponto/buraco no topo, mecha
massa única com espinho atrás da orelha, olho planar.
