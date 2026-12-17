# Poses outras (amazon/ass/titjob) — cameras do par (2026-12-17)

Base 32c0568d, Godot 4.7.2 real, sem roupa, masculino ON, retrato+paisagem.
Folha em scratch poses-outras-2026-12-17/folha_ref_antes_depois.jpg.

## Diagnostico (sondas escondendo masculino/outline)
- Manchas marrons nas costas/quadril da amazon somem sem o masculino:
  e o corpo dele atravessando ela (maos/membros), nao decal/outline.
  Diamante pequeno na coxa resta sem ele (fragmento patch/malha).
- Ass: camera padrao (0,1,2.4) deixava o par minusculo no quadro;
  lateral da ponta 66,9 mm em t=0,25 (contato), profundidade 92,1 mm.
- Titjob: camera lateral colada cortava cadeira/pernas e ele tampava ela;
  circulo preto na barriga nao apareceu nestas vistas/fases (fluido
  titjob so no evento f148-244); marcas brancas bowtie barriga/joelho.
- Amazon retrato cortava o topo/lado da cabeca dela.

## Variantes renderizadas/lidas
- A titjob camera espelho: igual, rejeitada. B frontal 3/4: cadeira e
  ele dominam, patch aparece, rejeitada.
- C ass male_shift y 0,142->0,062: perna vira toco vertical, rejeitada
  (profundidade/lateral inalteradas: peca ancorada a parte).
- D amazon male_shift baixo/tras: manchas iguais, rejeitada.
- EFG cameras: amazon recuo (cabeca inteira), ass camera propria
  fechada, titjob recuo largo. Refinos: ass z 1,72->2,05->2,30 (H,
  nadega centrada grande, maos dele nas bandas legiveis, ele cortado
  a esquerda), titjob olho -2,5->-2,2 (par+cadeira inteiros).

## Aplicado (so camera, medidas inalteradas)
- amazon CAMERA_EYE (1.740,0.920,0.470)->(1.980,1.000,0.560),
  LOOK y 0,520->0,560. Profundidade 64,4/68,2 mm, lateral 10,7/38,6.
- ass camera_eye/look proprios (0,0.82,2.30)/(0.08,0.60,0).
  Profundidade 92,1/80,1 mm, lateral 66,9/24,2 (iguais a base).
- titjob CAMERA_EYE (-1.75,1.55,0.55)->(-2.20,1.60,0.75),
  LOOK (0,1.18,0.10)->(0,1.00,0).

## Residual honesto
Masculino continua fundido/atravessando (amazon costas, ass dedos na
nadega com marcas pretas, titjob ele sobre ela); translacao pura ja
medida insuficiente (BODY_SEP tri x tri no core). Patch/decals e
circulo preto da titjob nao fechados nesta rodada. Sem prova no S25;
0.1 aberto.
