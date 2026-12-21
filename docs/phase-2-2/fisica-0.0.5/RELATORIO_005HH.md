# 0.0.5hh — franja/placa por lock, boca sem dentes, selo, orelha

Base `f831edcd` (0.0.5hg). Permissao permanente, sem prova no S25;
0.1/0.0.5 abertos.

## Diagnostico
- VarA (params MINT_FRINGE_*/LOCK_* do bake) quase igual: quem manda no
  cabelo final e a etapa `fix_face_source_005hf.py`, que reconstrói o Mint.
- Separacao nova na fonte do fix, por componente/lock: `MINT_FRINGE_SEP`
  afunila ponta da franja p/ centro do lock, `MINT_FRINGE_ZSEP` escalona z,
  `MINT_LOCK_SEP/ZSEP` separa locks laterais/traseiros, `MINT_LOCK_TONE`
  varia tom por lock (placa le menos lisa).

## Variantes (Godot 4.7.2 real, mesma camera/luz/ciclo)
- A bake-only: quase nada (rejeitada como rota).
- B forte: `FRINGE_SEP0.45 TRIM0.035 LOCK_SEP0.020 TONE0.42 TEETH_Z-0.075
  LIP_SX0.74 CORNER_DN0.005` — dentes somem, orelha escurece, mas boca
  frontal vira carranca.
- C (final): `FRINGE_SEP0.38 ZSEP0.010 TRIM0.032 LOCK_SEP0.016 ZSEP0.015
  TONE0.38 STAGGER0.095 STRIPE0.22 TEETH_Z-0.070 LIP_SX0.78 LINE0.24
  CORNER_DARK0.22 CORNER_DN0.001 REST_SY0.21 EAR_TINT0.86 RIM0.60
  HELIX0.55 LOBE0.40`. Boca frontal sem linha de dentes, neutra; pontas
  da franja apontadas; orelha sombreada.
- Runtime selo: pads mais estreitos e grudados na haste (gap
  0.24/0.32->0.17/0.24 ring_r, largura 1.38/1.40->1.12/1.14), lingua
  menor e menos avancada na retirada.
- Defaults gravados bake+fix; rebake reproduz varC md5 `91281f57`.
- Blender 4.0.2 headless importa sem erro (14 objetos).

## Medidas/testes
- blow funda 150,9mm `no_limite` lat0,0 dobra10,4; retirada 45,9mm.
- ride 92,6/9,1 t25 114,9/7,0 limite; amazon 68,2/99,4 t25 67,6/62,3.
- PASS FAILURES 0, 0 SCRIPT ERROR: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract,
  blow_opening_contact. Base/ride/titjob/amazon lidas sem quebra nova.

## Residuais honestos
- Franja ainda reta em blocos (pontas melhores), massa lateral/traseira
  ainda placa, so com tom por lock.
- Retirada ainda le sorriso abaixo da glande; lingua rosa menor mas presente.
- Boca frontal fenda larga; orelha ainda clara no ride; amazon ele blob.
- Diferenca ref x jogo ainda reconhecivel; cadeia segue.
