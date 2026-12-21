# 0.0.5fr — sensor de aproximação da boca + rosto/locks

Sobre `e1d0343b` autorizada e confirmada por Lucas mesmo com o aviso
de segurança. Foco total no rosto; mecanismo da auditoria fq
implementado localmente (externo não usado, cadeia local custo zero;
skills `rose_visual_validation` e `rose_external_agent_rounds` relidas).

## Sensor (física runtime, não pose)

- Distância com sinal até o plano da boca (positivo antes, negativo
  inserido) e lateral da ponta vs eixo medidos no palco; velocidade
  de fechamento suavizada. Lateral da ponta funda é dobra da
  garganta, não desalinhamento: gating usa a lateral só antes do
  contato.
- Antecipação por proximidade + tempo-até-contato: parado a 2 cm abre
  só um pouco, lento abre tarde/perto, rápido abre antes; fora do
  eixo abre parcial e além de 45 mm bloqueia (não sela no vazio).
  Inserido, antecipação volta a ser o avanço medido.
- Histerese abrir/fechar (alcance 45 mm fechada, 70 mm já aberta).
- Alvo em mm: diâmetro no plano da boca menos compressão do selo
  (3 mm), clamp anatômico 105 mm, normalizado p/ canal/morph;
  diagnóstico `mouth_sensor_state()` (abertura mm, prox, ttc,
  distância, fechamento, vão).
- Vão realimentado com teto ±0,06 e só engajado: folga fecha um
  pouco, pressão abre um pouco. Métrica atual loga vão p10 −32 mm
  (origem fora do eixo infla o raio máximo por setor da haste):
  inválida, gated fora da faixa −10..20 mm, não alimenta alvo.
  Corrigir a métrica é a próxima frente do selo.
- Testes novos em `contact_physics_test.gd` cobrem os cinco pontos
  acima (parado/rápido/lento/fora-do-eixo/bloqueio/histerese/mm/
  vão/vão inválido).

## Variantes lidas no Godot real

- A só sensor — folha idêntica à base, sem regressão.
- B locks (`MINT_LOCKS=0.70` stagger 0,08 out 0,016
  `SIDE_WAVE=0.26 SY=0.72`) — mechas frontais mais curtas, pontas
  separadas; moderado no final.
- C bochecha/boca (`CHEEK_VOL=0.040 Y=1.570 XM=0.38 JAW=0.14`,
  boca `SX=0.82 REST=0.34 UP=1.48`) — boca frontal mais larga,
  bochecha cheia, olho livre; moderado no final.
- Final B+C moderado nos defaults do bake: locks
  0,68/0,075/0,015 `SIDE_WAVE=0.25 SY=0.73`, bochecha
  `VOL=0.039 Y=1.573 XM=0.40 JAW=0.135`, boca
  `SX=0.81 REST=0.33 UP=1.47`; rebake A0.22 reproduz o GLB por
  md5 `3dcd6455`.

## Medidas/testes

Blow funda **150,9 mm** `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
68,2/99,4, t25 67,6/62,3. PASS FAILURES 0: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`. Outras poses
(base/ride/titjob/amazon) sem quebra nova. Sem prova no S25,
0.1/0.0.5 abertos.

## Residual honesto

Rosto ainda falta muito — massa lateral/traseira ainda placa
(separada nas pontas), mechas fitas curtas, bochecha plana longa,
boca frontal ainda pequena, língua rosa menor na retirada, amazon
rosto distorcido e ele blob. Métrica de vão do selo inválida
(−32 mm) segue sem corrigir; feedback gated até ela medir certo.
Diferença ref×jogo ainda reconhecível — cadeia segue.
