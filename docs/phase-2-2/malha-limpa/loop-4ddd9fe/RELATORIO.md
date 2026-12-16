# Loop 4ddd9fe — glande/anel/lingua/blush/saliva/agarre + veias + auditoria (2026-12-16)

Referencias: d9988248 frame a frame (27 quadros: labios selando e
deslizando, lingua sob a haste na fase rasa, bochecha cheia com
blush forte, saliva brilhando/escorrendo, glande engajada sem
extremo, ritmo ~1,0-1,2 Hz), V30/amplected (peca com veias
longitudinais em relevo, glande lisa mais rosada que a haste),
folhas_poses V30 x jogo das 8 poses.

## O que mudou
- Glande mauve: escala oral (0,55/0,38/0,42) -> (0,66/0,42/0,27),
  tom quente perto da haste; segmento mauve sumiu no zoom.
- Peca com detalhe: textura baked piece_shaft/tip_albedo+normal
  (veias longitudinais com ramos em relevo, UV U=comprimento
  corr -0,98; glande quase lisa), roughness/specular de pele
  molhada. Geracao em GDScript por pixel foi descartada por
  performance (>3 min); assets versionados.
- Anel: tubo fino nas laterais e grosso embaixo/cima, raio
  49-53 mm (antes 56-62, arco inferior pendia abaixo do queixo),
  projecao so na retirada -15 mm / mergulho +3 mm (regra Lucas).
- Lingua geometrica achatada/larga/alta, cor profunda, menos
  avancada: aba menor sob a haste.
- Blush/saliva: alpha/tamanho/emissao maiores e cull_disabled
  (base side/up/axis tem determinante negativo). Ainda discretos
  no palco — residual nomeado abaixo.
- Agarre sem garra: curl de palco dele 1,05/1,15/0,95 ->
  0,55/0,65/0,50 em ass/amazon/boner/cum/blow/blow_grossa; o
  fechamento do controle compoe ao agarrar.

## Medidas/testes
32 renders blow ON/OFF + 6 agarre, Godot real, 0 SCRIPT ERROR,
folha ref x antes/depois fases lida antes de entregar
(scratch loop-4ddd9fe-2026-12-16). Canal sem regressao:
profundidade 18,9/22,7/23,5/17,7 mm, lateral 10,1/14,5/21,0/7,1.
Testes PASS: blow_grossa_xray, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle.

## Auditoria — gaps ocultos por pose (prioridade)
Blow: anel ainda le arco lateral + loop inferior sob o queixo
em perfil (nao anel fechado como d9988248); blush/saliva quase
invisiveis no palco; bochecha menos cheia que a ref; mao dele
em garra atras da haste (OFF); tronco diagonal e pernas dele a
esquerda dominam; glande ainda le banda distinta da haste.
Base: pernas finas, quadril sino, patch frontal. Ride: homem
fundido sob ela, peca invisivel ON. Amazon: homem torcido,
patch fechado na vista posterior. Ass: perfil sem equivalente,
bracos dele esticados no agarre. Boner: engajamento/erecao
ilegiveis na posterior. Cum: fluido/frontal nao leem (vista de
costas). Titjob: vista de costas, maos/seios/peca ilegiveis no
palco; rosto perto dele; circulo preto na barriga sem causa.
Opening: maos nao leem puxando a massa com forca.
Sem prova no S25; 0.1 segue aberto.
