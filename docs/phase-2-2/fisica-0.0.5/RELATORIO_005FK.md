# 0.0.5fk — rosto mechas/manto/bochecha/boca/amazon

Base `06fe8686` autorizada por Lucas. Foco total no rosto, melhorar
independente da referência. Skills `rose_visual_validation` e
`rose_external_agent_rounds` relidas (externo não usado, cadeia local).

## Variantes lidas no Godot real

- A `MINT_SX0.92 SY0.72` — orelha pálida grande exposta: **rejeitada**.
- B `MINT_SY0.70 SZ0.66 BACK_FLAT0.65` — mechas frontais mais curtas,
  menos fita no peito/amazon. Moderado no final.
- C B moderado + `JAW_TAPER0.14 CHEEK_VOL0.036 CHIN_SHORT0.24` —
  quase igual: bochecha/queixo dose saturada, não entrou.
- D C + boca maior + olho maior/baixo — olho virou fenda: **rejeitada,
  cuidado com o feio**. Boca maior separada entrou na E.
- E B + clumps nas costas (`MINT_CLUMP`, silhueta com comprimentos
  desencontrados, não sulco) + boca `SX0.72 REST_SY0.38 UP_SY1.50` —
  mechas curtas apontadas, boca frontal mais legível, amazon menos fita.

## Final (defaults do bake, rebake A0.22 md5 `0e23aae9`)

`MINT_SY0.76 SZ0.72 BACK_FLAT0.5 CLUMP0.04`,
`MOUTH_SX0.71 REST_SY0.37 UP_SY1.48`.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses sem quebra nova.

## Residual honesto

Rosto ainda falta muito: massa lateral/traseira do cabelo ainda placa
(clump só mexe na borda inferior), mechas ainda fitas curtas, bochecha
plana longa, boca frontal ainda pequena, língua rosa na retirada,
amazon rosto distorcido e ele blob. Diferença ref×jogo reconhecível.
Sem prova no S25; 0.1/0.0.5 abertos.
