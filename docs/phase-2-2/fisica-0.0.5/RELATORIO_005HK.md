# 0.0.5hk — fundo da boca restaurado, franja/placa, orelha, bochecha

Base `3b842976` (0.0.5hj), autorizada por Lucas. Sem prova no S25;
0.1/0.0.5 abertos.

## Diagnostico (Lucas: boca sem fundo de novo)
- `MOUTH_DN_PALE=0.65` clareava TODOS os loops inferiores da bolsa,
  inclusive o fundo: arco palido/sorriso, sem profundidade.
- Pads/cavidade runtime estavam `visible=false` desde a 0.0.5fg e o
  gap dos pads (0,12-0,18 do raio) os escondia dentro da peca.
- Fundo e fisica de contato (runtime), nao forma congelada: cavidade
  escura + massa labial seguem `mouth_open`/`lip_pull`; queixo nao avanca.

## Variantes (Godot real, mesma camera/luz/ciclo)
- A/B dose franja/placa/bochecha/orelha: arco menor, fundo nao voltou.
- C/D bolsa: pale so nos loops do rim (fade por loop), `MOUTH_DEPTH`
  1,35/1,70, `MOUTH_BAG_DARK` 0,35/0,55, `DN_OPEN` 0,82/0,92,
  dentes `TEETH_Z=-0.10/-0.13`: fundo escuro voltou, sem dentes.
- E/F/G/H runtime: cavidade+pads visiveis no raio real da haste;
  E fundo oval com bolas brancas, F cavidade no nariz (rejeitada),
  G fundo + arco duplo, H alinhado sob a glande (final).
- Final = C (defaults bake/fix) + H (runtime). Rebake reproduz GLB
  md5 `03d450a6`; Blender 4.0.2 importa sem erro (14 objetos).
- Franja/placa: SEP0.74 TRIM0.055 lock SEP/ZSEP0.052 TONE0.82
  STRIPE0.54; bochecha APPLE0.070 HOLLOW0.044 SHADE0.58 SOFT0.007;
  orelha TINT0.74 SHADE0.28 COVER0.35 (tint maior = mais sombra).

## Medidas/testes
- blow funda 150,9mm `no_limite` lat0,0 dobra10,4; retirada 45,9mm.
- ride 92,6/9,0 t25 114,9/7,0 limite; amazon 68,2/99,4 t25 67,6/62,3.
- PASS FAILURES 0, 0 SCRIPT ERROR: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract,
  blow_opening_contact. Base/ride/titjob/amazon lidas sem quebra nova.

## Residuais honestos
- Fundo da boca legivel na retirada e selo na funda, sem dentes e sem
  sorriso; pads ainda leem pontinhos rosa no zoom, glande ainda acima
  do centro da boca na retirada.
- Franja ainda reta em blocos, massa lateral/traseira ainda placa,
  orelha ride ainda clara/exposta, bochecha plana longa, amazon ele
  blob. Diferenca ref x jogo reconhecivel; cadeia segue.
