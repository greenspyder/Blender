# Loop 57ebb2c — perfil da opening

Base: `57ebb2c`. Lucas julgou o perfil muito desproporcional/estranho.
Critério: perfil visivelmente melhor contra b1/81, sem regredir trás,
mesma câmera/luz, sem roupa.

## Variantes renderizadas e descartadas

- Campo da dobra mais fraco/largo isolado: quase não mudou a prateleira.
- Suavizar delta/normais do morph `opening` na face inferior: criou
  costuras brancas verticais no zoom/palco; descartado e GLB restaurado.
- Mãos mais externas/atrás com curl maior: dedos agruparam atrás, mas o
  perfil virou garra destacada; descartado.
- Escala `DEF-spine`: engrossou cintura, mas deslocou cabeça/olhos;
  removida.

## Variante aceita (folha base × candP4)

- `hibana_opening.gd`: escala local só nesta pose —
  `DEF-ass` (0,90; 0,84; 0,86), massa menos ovo vertical;
  `DEF-thigh` (1,10; 1,0; 1,10), coxa menos fina/S.
  Mão gira menos (0,38 → 0,25) e curl menor
  (0,42/0,55/0,40 → 0,35/0,45/0,32).
- `pose_stage.gd`: alvo das mãos mais medial/baixo/frente
  (x 140 → 132 mm, y 955 → 945 mm, z −105 → −95 mm);
  pontas abertas x 134–137 mm, y 937–950 mm.
- `buttock_sulco.gd`: envelope radial da face inferior mais largo
  (sigma 0,14 → 0,17), gradiente menor (0,85 → 0,55) e AO da dobra
  desligado na opening (0,07 → 0,0): diagonal/prateleira mais suave.
- `hibana.glb`: ânus compensado x1,25/y1,18 (base+morph), porque a
  escala da banda o encolhia; aberto mede 20,4 × 35,5 mm no GLB.

Leitura da folha inteira: perfil com massa mais curta/redonda, coxa
mais cheia e mão mais perto da banda; trás com diagonal mais suave e
ânus legível. Residuais honestos: prateleira ainda existe, mãos abertas
continuam pálidas/fragmentadas no zoom, patch mais estreito, fio preto
sob o patch segue, cintura continua fina.

## Medidas/testes

Canal igual à base: ride 88 mm/lateral 2,5 mm; amazon 55/13,7;
ass 42/9,6; boner 66/25,1.
PASS: `internal_anatomy`, `teste_controles_02`, `blow_grossa_xray`,
`male_body_toggle`, `v4_contact_limit`; 0 `SCRIPT ERROR` nos renders.
Sem prova no Galaxy S25; 0.1 segue aberto.
