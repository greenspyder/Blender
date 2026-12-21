# 0.0.5fo — rosto: conjunto da boca sobe na fonte (2026-12-20)

Sobre `05230253` (0.0.5fn autorizada por Lucas). Foco total no
rosto, melhorar independente da referência. Integrado, sem prova
no S25, 0.1/0.0.5 abertos.

## Diagnóstico

- Orto da fn: boca 13 mm baixa vs tabela (1/3 nariz→queixo),
  terço inferior longo = bochecha plana longa é proporção.
- A variante C da fn (só `LIP_CY=1.590`) descolou porque a escala
  do lábio é em torno do centro: subir o centro sem transladar os
  vértices move o lábio pra baixo (−0,65×lift) e a bolsa pra cima.
  Reposicionar exige transladar o conjunto inteiro.

## O que entrou (fonte/bake)

- `MOUTH_LIFT=0.010` com `LIP_CY=1.5905`: pele ao redor da boca
  sobe por gaussiana frontal (SX 50 mm, SY 40 mm), lábios, dentes,
  língua e bolsa antiga transladam o mesmo lift, bolsa nova usa o
  centro levantado. Runtime deriva `lip_c` dos lábios, a mira do
  contato acompanha sozinha; queixo nunca avança, contato segue
  runtime.
- Locks um passo mais separados (`MINT_LOCKS=0.55`,
  stagger 0,055, out 0,011), boca frontal um pouco mais larga e
  menos aberta em repouso (`MOUTH_SX=0.78`, `REST_SY=0.36`, sem
  carranca), centro da bochecha acompanha a boca (`CHEEK_Y=1.585`).
- Defaults do bake atualizados; rebake A0.22 reproduz o GLB por
  md5 `38d84e00`.

## Variantes lidas no Godot real

- A lift 0,008: sutil, sem descolar.
- B lift 0,013 (tabela cheia): boca sobe sem descolar nem sorriso,
  terço inferior encurta — moderado no final.
- C lift 0,010 + locks 0,55: pontas mais separadas.
- D C + boca frontal SX0.78/REST_SY0.36: mais legível, sem
  carranca.
- E D + CHEEK_Y1.585: bochecha acompanha, olho livre. Final.
- Outras poses (base/ride/titjob/amazon) sem quebra nova.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`.

## Residual honesto

Rosto ainda falta muito: massa lateral/traseira ainda placa
(separada nas pontas), mechas fitas curtas, bochecha plana longa
(menor com a boca no lugar), boca frontal ainda pequena, língua
rosa menor na retirada, amazon rosto distorcido e ele blob.
Diferença ref×jogo ainda reconhecível.
