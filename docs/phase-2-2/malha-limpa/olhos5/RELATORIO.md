# Olhos rodada 5 (local, sem GLM, 2026-12-17)

Base `9c52a073` (olhos4), refs blow_novas d9988248/5edcd3fc.
Residuais atacados: cacos no canto do olho, entalhe preto sob a
franja, cunha marrom na rasa, disco palido da calota na testa.

## Sondas (Godot real, zoom rosto funda/rasa)
- Sem `RostoRemendo_*`: disco some, triangulos pretos sob a franja
  crescem -- calota cobre buraco, mas circular/opaca lia disco.
- Sem `head_002`/`skin.face.003`: cunha some. Sem globo menor,
  cilios, sombra, lineart, SuckMark, face.002/004: cunha igual --
  e dobra da palpebra (geometria/normal), nao decal.
- Achatamento z/normais da faixa do olho em repouso: sem efeito
  (a dobra nasce da rotacao dos ossos lid). Revertido.

## Variantes renderizadas/lidas
- A calotas elipticas largas/baixas (brow ang 0,31 ex1,70 ey0,85;
  up 0,21 ex1,45) com alpha suave na borda: disco da testa some,
  entalhe preto menor. Ficou.
- B globo do olho menor/subido/recuado (0,60/0,27/0,80): cunha
  igual (nao era o globo), iris em fresta mais limpa. Ficou.
- C/D calota low maior atras/a frente da dobra: cunha igual.
  Revertida.
- E achatar dobra em repouso: sem efeito. Revertida.
- F palpebra superior 0,60->0,42 rad, inferior -0,22->-0,14:
  dobra/cunha um pouco menor, olho semicerrado mantido. Ficou.
  Franja lateral mais baixa junto: massa sobre a bochecha.
  Revertida.
- G final = A+B+F.

## Medidas/testes
- Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
  graus (iguais a base). Pixels escuros caixa olho direito:
  funda 15.166 -> 15.065; rasa 17.946 -> 17.757.
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract; 0 SCRIPT ERROR.

## Residual honesto
- Cunha marrom da dobra e cacos no canto externo continuam,
  menores; entalhe preto sob a franja a esquerda continua menor
  (ponta de mecha/buraco na borda da calota); vao palido entre
  franja e mecha lateral continua.
- Sem prova no S25; 0.1 aberto. Renders em
  scratch/olhos5-2026-12-17 (base, candA-G, sondas, folha).
