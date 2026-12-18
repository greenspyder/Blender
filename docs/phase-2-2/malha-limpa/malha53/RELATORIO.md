# malha53 — franja borda sobe/olho visível, olho maior, mecha fina, blush rosa

Base `090f88b0` (malha52), ponta conferida por `ls-remote`. Base reproduzida
por md5 (`0e509367...`) antes de mexer. Prints guardados pro pacote final
(ordem de Lucas); folha interna em scratch `malha53-2026-12-18/`.

## Leitura da folha malha52 (quadro inteiro)
Ref `d9988248`: franja reta baixa fina, olho semicerrado visível, blush rosa
largo bochecha+nariz, mecha lateral fina até a mandíbula, choker grosso,
peitos grandes no quadro. Jogo: franja domo cobrindo o olho (fenda), mecha
lâmina grossa até o peito, blush mancha pálida, olho quase apagado.
Olho visível é regra — borda da franja era o defeito maior.

## Pesquisa
M-bangs: clumps pontudos com gaps acima de cada olho mantêm expressão
visível; pontas dos clumps acima do olho, mechas laterais longas emolduram
(cv.cm/en/reference/m-bangs). Franja em ribbons/clumps, não fios; cobrir o
olho apaga a emoção (rockyhollowlakehouse.com/draw-anime-hair-step-step).

## Variantes (Godot real, funda+rasa, mesma câmera)
- A franja TIP 0,027→0,018, NOTCH 0,007→0,012, FRINGE_H 0,128→0,122,
  LAYER_HM 1,36→1,42: borda sobe, olho aparece, sem buraco de escalpo.
- B olho EYE_Y 1,10→1,30, IRIS_S 1,12→1,20, EYE_CURVE 0,014→0,018:
  olho maior semicerrado visível.
- C mecha LOCK_HALFW 0,062→0,050, LOCK_LEN 0,186→0,170, TAPER 0,52→0,45:
  mecha fina/curta como a ref, orelha sem fenda nova.
- D blush BLUSH_A 0,22→0,32, POW 0,45→0,60: rosa largo como a ref.
- E combo A+B+C+D: ganho claro, nenhuma variante feia/engraçada.
- F final E + runtime: TORSO_YAW 0,40→0,42, ORG-spine.003 0,36→0,38,
  comissura -0,070→-0,076, centro anel 0,80→0,78 (espinho menor).
  Contato segue runtime (critério malha×remendo), sem remendo novo.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas.
Diff final×base >10: 73.906 px funda / 74.523 px rasa / 59.262 px paisagem.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. Defaults do bake = malha53; GLB sem envs md5
`fd6fb789...`.

## Residual honesto
Franja ainda domo alto vs ref (borda subiu, topo não), mecha fina ainda
ponta única, olho desenho planar na malha, blush rosa ainda localizado,
bico/aréola pequenos na paisagem, tronco diagonal leve, espinho rosa menor
no contato (runtime), câmera fecha no rosto vs ref (peitos fora).
Diferença ref×jogo ainda reconhecível — cadeia segue. Sem prova no S25,
0.1 aberto.
