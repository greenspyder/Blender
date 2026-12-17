# Vagina no lugar (Lucas 2026-12-17)

Lucas julgou: apos as mudancas da nadega, a vagina saiu do lugar.

## Diagnostico (medido + folha lida)

- Patch no GLB: y 0,835-0,985 (faixa de 150 mm). Faixa posterior
  y0,86-0,92 projetava zmin -0,110/-0,119 contra pele do centro
  -0,061/-0,071 (~48 mm atras), pendendo entre as coxas.
- Na base de costas: anus no sulco, vao, e os pedacos rosa da vagina
  bem abaixo entre as coxas. No palco da opening: blob rosa na coxa.
- Na opening, escala DEF-ass 0,64 encolhia o patch (peso ass ~0,64)
  para fora do sulco; na aberta ele sumia atras das maos.

## Correcao

- `editar_patch_lugar.py` (strength 1.0, reproduz o GLB byte a byte
  da base `1759b24`): faixa do patch comprime para cima (anus fixo
  y0,985, ponta baixa 0,835 -> 0,890), posterior recolhe +42 mm
  ponderado, frente recolhe -30 mm ponderado. Canal/pele intocados,
  delta do morph recalculado do aberto.
- `hibana_opening.gd`: DEF-ass 0,64/0,85/0,64 -> 0,76/0,90/0,76.

## Variantes renderizadas e lidas

- A/B/C (recolher sem comprimir): quase nada mudou, descartadas.
- D 0,7 / E 1,0 / F 1,3 (comprimir): E fecha o vao anus->vagina na
  base sem espremer; F comprime demais.
- G (E + metade do peso ass -> spine): opening igual a E, descartada.
- H (E + DEF-ass 0,76): patch aparece no centro do vao na aberta,
  lados seguem redondos, perfil sem regressao. Ficou H.

## Verificacao

- Folha ref b1/81 x antes/depois mesma camera/luz, sem roupa, lida
  inteira: depois com patch no centro, blob do palco sumiu, lados
  redondos, maos iguais, perfil igual.
- Canal (intocado; medidas da mira nova R3): ride profundidade
  111 mm/lateral 24, amazon 66/72, ass 84/35, boner 56/26 (t=0,5).
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray (FAILURES 0), male_body_toggle, v4_contact_limit.
  0 SCRIPT ERROR nos renders.

## Residual honesto

- Na opening aberta o patch ainda le pequeno atras das maos (maos
  cobrem o sulco); anus escuro/prominente na base; frente baixa ainda
  mostra a faixa do patch. Nao e fechamento de bunda/vagina/anus.
- Sem prova no S25; 0.1 segue aberto.
