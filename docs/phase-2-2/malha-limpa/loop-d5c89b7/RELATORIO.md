# Loop d5c89b7 — patch opening, blow x referencia d9988248, amazon camera

Data: 2026-12-16. Base: `d5c89b7`. Sem prova no S25; 0.1 aberto.

## Opening: morph do patch (coracao/gravata -> folha vertical)
- Script one-shot `editar_patch_morph.py` (guarda `extras.patchMorphLoop`):
  so os deltas do morph `opening` (patch prim 3 + canal prim 5);
  estado fechado intacto. Forma aberta remapeada estreita/vertical,
  fenda central recuada, relevo de dobras internas/externas; borda
  transparente segue casca/bandas (cola).
- Medido no GLB: regiao rosa aberta 32,4 x 101,2 mm (antes ~68,3 mm
  de largura); largura por faixa y 19-32 mm; anus ~10 mm acima;
  entrada do canal 54,2 mm.
- Leitura visual (folha depois3, zoom reto): interior le folha
  vertical com fenda central e anus discreto acima — nao le mais
  coracao/gravata. Maos ainda nao leem puxando a massa com forca;
  bandas abrem pouco no palco.

## Blow grossa x video d9988248 (frame a frame 0/0,25/0,50/0,75 s)
- Referencia: frontal 3/4, tronco ereto, haste horizontal da
  esquerda, bochecha cheia clara cobrindo a boca, lingua ponta
  vermelha sob a haste em toda fase, palpebras baixas, rubor,
  ritmo 1,0-1,2 Hz, profundidade media sempre engajada.
- Jogo: ritmo 1,10 Hz e profundidade 55/88/89/59 mm (lateral ~0)
  ja dentro da faixa; ajustes desta rodada: camera de palco mais
  fechada em perfil (olho 1,20/0,93/-0,68), tronco mais reto
  (STRAIGHTEN -0,085), cabeca pitch -0,22, bochecha/mandibula
  abrindo mais (27/18 mm), palpebra extra +0,10 rad semicerrada,
  anel labial raio ate 57 mm/tubo 0,145 mais para fora e para
  cima, lingua rasa maior (58x33 mm).
- Leitura honesta: lingua ponta le sob a haste nas fases rasas
  (t0/t0,75); anel ainda le linha/arco vermelho em perfil, nao
  anel fechado; bochecha nao le cheia como a referencia; tronco
  continua diagonal (~25 graus) e a perna dele diagonal domina o
  quadro — a referencia corta ele a esquerda. Camera frontal
  testada expoe o masculino inteiro torcido (pior). Endireitar
  mais (-0,14) derrubou o rosto: revertido. Fundacao nomeada:
  igualar o enquadramento pede re-autorar a encenacao (ela ereta
  ajoelhada/sentada, ele cortado), nao so camera/anel.

## Amazon corpo ON
- Camera afastada (olho 1,740/0,920/0,470, look y 0,520) nas duas
  poses amazon: cabeca/cabelo dentro do quadro em t0/0,25/0,5/0,75
  com corpo ON. Canal sem regressao: profundidade 67/42/55/73 mm,
  lateral 13-15 mm. Residual: ele torcido/fundido atras dela.

## Testes (Godot real)
- blow_grossa_xray_test PASS (FAILURES 0); internal_anatomy_test
  PASS (glande 88 mm, lateral 0); teste_controles_02 0 falhas;
  male_body_toggle_test PASS. Renders depois3: 52 PNG, 0 SCRIPT ERROR.
