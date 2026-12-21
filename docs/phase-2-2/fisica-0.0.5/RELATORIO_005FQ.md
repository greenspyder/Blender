# 0.0.5fq — rosto: locks, bochecha, boca, amazon

Sobre `22d11af7` autorizada. Foco total no rosto, melhorar independente
da referência. Skills `rose_visual_validation` e
`rose_external_agent_rounds` relidas (externo não usado, cadeia local
custo zero). Auditoria + prompt genérico do mecanismo de aproximação sem
folga entregues à parte (sandbox, grep de nomes proibidos = 0): o buraco
é sensor de proximidade/tempo-até-contato e alvo em mm com vão
realimentado, não boca nem selo.

## Variantes lidas no Godot real

- A boca frontal menos dentes/carranca (`MOUTH_REST_SY=0.30`,
  `SX=0.78`, `UP_SY=1.42`) — frontal mais calma, sutil.
- B A + bochecha baixa (`CHEEK_VOL=0.038`, `Y=1.575`, `XM=0.45`,
  `JAW_TAPER=0.14`) — bochecha mais cheia sem apertar o olho (centro
  baixo foge do beco fm/fp), olho visível na retirada.
- C B + locks forte (`MINT_LOCKS=0.70`, stagger 0,075, out 0,016,
  `SIDE_WAVE=0.26`) — pontas separadas mas desfiadas no frontal:
  moderado no final, cuidado com o feio.
- Final moderado nos defaults do bake: `MOUTH_REST_SY=0.32 SX=0.79
  UP_SY=1.45`, `CHEEK_VOL=0.037 Y=1.578 XM=0.42`, `JAW_TAPER=0.13`,
  `MINT_LOCKS=0.66` stagger 0,07 out 0,014 `SIDE_WAVE=0.23`. Defaults
  repetidos do bake unificados (env mascarava divergência entre
  ocorrências); rebake A0.22 reproduz o GLB por md5 `36dc7395`.

## Medidas/testes

Blow funda **150,9 mm** `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,0–9,1, t25 114,9–115,0/7,0–7,1 no
limite; amazon 68,1–68,2/99,4, t25 67,5–67,6/62,3 (ruído de fase
±0,1). PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon) sem
quebra nova.

## Residual honesto

Rosto ainda falta muito — massa lateral/traseira ainda placa (separada
nas pontas), mechas fitas curtas, bochecha plana longa, boca frontal
ainda pequena, língua rosa menor na retirada, amazon rosto distorcido
e ele blob. Diferença ref×jogo ainda reconhecível.
