# Blow loop 3d505d7f — choker continuo, saboneteira visivel, risco do selo

Base `3d505d7f`, ref `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg`.
Folha: `~/workspace/scratch/blow-loop-3d505d7f-2026-12-17/folha_ref_base_final.jpg`
(ref | base funda | final funda | base rasa | final rasa, zoom rosto/peito).

## Diagnostico
- Choker `body_006 clothes.007` lia em fragmentos pretos no topo do
  peito; na ref e banda preta continua ao redor do pescoco.
- Outline da clavicula em y -52 mm / z 172 mm no frame do tronco:
  flutuava sob o peito (arco longo sobre os peitos), saboneteira
  invisivel. Lugar certo: chest +34 mm, z 108->88 mm.
- Risco pontudo marrom junto ao selo na funda: teto de deslocamento
  25 mm + difusao 12 iteracoes da cavidade.

## Variantes (Godot real, zoom lido)
- A choker raios 41/37 + saboneteira y+42/z58: choker dentro do
  pescoco, saboneteira dois tracinhos (rejeitada).
- B raios 58/52, z88: choker arco atras da mandibula (rejeitada).
- C centro +20 mm frente, arco curto z108: saboneteira visivel,
  frente do choker escondida (rejeitada).
- D raios 56/56, centro spine.005->.006 0,08 + 35 mm frente:
  choker continuo cruzando o pescoco (ficou).
- E teto 18 mm + difusao 8: riscos da bochecha reduzem (ficou).
- F exclusao da face seal_r+12 mm, bulge falloff 110->130 mm:
  bochecha mais lisa, sem regressao (final).

## Mudancas
- `pose_stage_core.gd`: fita eliptica preta (56x56 mm, altura 14 mm)
  no eixo do pescoco so na blow_grossa, fragmentos do body_006
  escondidos nesta pose; arco da saboneteira reposicionado.
- `pose_stage.gd`: teto da cavidade 25->18 mm, difusao 12->8,
  exclusao da face 4->12 mm, falloff do bulge 110->130 mm.

## Medidas/testes
- Funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus
  (iguais a base). 0 SCRIPT ERROR nos renders.
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract.
- Sem prova no S25; 0.1 aberto. Residual: aba pontuda pequena do
  labio junto a saliva na funda; saboneteira le arco desenhado,
  nao cova sombreada.
