# Olhos21 — contato boca/peça, bochecha, franja (2026-12-17)

Base `77c66775` (olhos20). Lucas: contato boca/peça precisa
melhorar muito; bochecha massa, franja domo, mecha massa;
cuidado com o feio/engraçado.

## Variantes (Godot real, zoom boca funda+rasa)
- A bochecha: bulge 9→15 mm concentrado (queda 130→95 mm) +
  blush maior/descendo até a boca, alpha 0,48→0,42: bochecha
  perde o liso pálido, gradiente rosa até o selo. Ficou.
- B lábio cheio (tubo +35%) em tom pele-rosa + saliva fina:
  arco menos fio rosa; oval cinza persiste. Ficou parcial.
- C arco bem sobre a haste (offset 17 mm, raio 1,16): argola
  rosa pendurada — rejeitada.
- D meio-termo (offset 12 mm, raio 1,12) + ponte/filme de
  saliva finos: arco labial cheio selando a haste nas duas
  fases, oval cinza de saliva vira fio. Ficou.
- E contraste de mecha/franja: invisível (material escuro
  multiplica a cor do vértice) — revertido; só pontas de
  mecha mais profundas na borda da franja (4,8→7,5 mm).

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; 0 SCRIPT ERROR. PASS: `blow_grossa_xray`
(FAILURES 0), `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual
Arco só do lado da câmera, bochecha ainda massa (gradiente,
não forma), franja domo liso, mecha massa única, língua é
ponta desenhada, orelha cinza em crescente.
