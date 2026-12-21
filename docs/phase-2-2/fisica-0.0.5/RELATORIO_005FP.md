# 0.0.5fp — rosto: locks, bochecha, boca, amazon

Sobre `af644184` autorizada. Foco total no rosto, melhorar independente
da referência. Skills `rose_visual_validation` e
`rose_external_agent_rounds` relidas (externo não usado, cadeia local
custo zero).

## Variantes lidas no Godot real

- A locks separados forte (`MINT_LOCKS=0.65`, stagger 0,07, out 0,014,
  `MINT_SY=0.73`) — mechas frontais mais curtas, pontas separadas.
  Moderado no final.
- B bochecha/mandíbula (`JAW_TAPER=0.13`, `CHEEK_VOL=0.036`,
  `CHEEK_Y=1.592`, `CHEEK_XM=0.30`) — apertou o olho até fenda no
  perfil: **rejeitada, cuidado com o feio**. Só o taper entrou.
- C boca frontal/língua (`MOUTH_SX=0.82`, `REST_SY=0.40`,
  `UP_SY=1.52`, `TONGUE_S=0.52`, cor dessaturada) — boca frontal mais
  larga sem carranca, pontinho rosa da retirada menor. Moderado.
- Final: `MINT_LOCKS=0.62`, stagger 0,065, out 0,013, `MINT_SY=0.74`,
  `MOUTH_SX=0.81`, `REST_SY=0.39`, `UP_SY=1.50`, `TONGUE_S=0.55`,
  cor `0,68/0,44/0,44`, `JAW_TAPER=0.12`. Defaults do bake
  atualizados; rebake A0.22 reproduz o GLB por md5 `1b62a196`.

## Medidas/testes

Blow funda **150,9 mm** `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
68,2/99,4, t25 67,6/62,3. PASS FAILURES 0: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`. Outras poses
(base/ride/titjob/amazon) sem quebra nova.

## Residual honesto

Rosto ainda falta muito — massa lateral/traseira ainda placa
(separada nas pontas), mechas fitas curtas, bochecha plana longa,
boca frontal ainda pequena, língua rosa menor na retirada, amazon
rosto distorcido e ele blob. Diferença ref×jogo ainda reconhecível.
