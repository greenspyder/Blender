# 0.0.5hg — fix hf duravel no bake, olho semicerrado, boca frontal, franja/placa/orelha

Base `6ed7a871` (0.0.5hf Helium, GLB md5 `6852a3e8`). Permissao permanente,
sem prova no S25; 0.1/0.0.5 abertos.

## Integracao duravel (o ponto da rodada)
- `fix_face_source_005hf.py` era script solto sobre o GLB: rebake regenerava
  o 0.0.5he (triangulos/bico) e apagava o hf.
- Agora `bake_rosto_glb.py` roda o fix como etapa final (`FACE_FIX=0` desliga,
  sonda he), env isolado `HF_*` (sem prefixo) + `ORIG_GLB=SRC`
  (`hibana.base.glb` local = original do hf, provado: bake+fix com defaults
  antigos reproduziu o GLB hf byte-identico, md5 `6852a3e8`).
- Env do bake nao vaza p/ etapa final (nomes MINT_*/EYE_* colidem).

## Variantes (Godot 4.7.2 real, mesma camera/luz/ciclo)
- A olho: `EYE_SY1.00 SX1.32 BULGE0.0006 LID_COVER0.004` — menos esbugalhado.
- B boca+olho: `MOUTH_SX1.12` sozinho nao estreita a boca frontal (manda
  `skin.lips`); olho `SY0.94 SX1.28` semicerrado le claro.
- C franja/placa/orelha: `MINT_Y1.812 TRIM0.020 STAGGER0.070 STRIPE0.16
  TAPER0.18 SX1.03` — franja desce, locks separam, orelha mais coberta.
- D labio: `LIP_SX0.80 SY1.70 TEETH_Z-0.028` — quase nada.
- E (final): `LIP_SX0.82 SY1.35 TEETH_Z-0.040 MOUTH_SX1.05 REST_SY0.28
  LINE0.38 CORNER0.35 EAR_RIM0.75 HELIX0.70 LOBE0.50 TRAGUS0.40` + B/C.
  Boca frontal mais estreita, dente some do repouso, orelha sombreada le.
- Defaults gravados no bake+fix; rebake reproduz varE por md5 `cf1d3b70`.
- Blender 4.0.2 headless importa sem erro (14 objetos).

## Medidas/testes
- blow funda 150,9mm `no_limite` lat0,0 dobra10,4; retirada 45,9mm.
- ride 92,6/9,1 t25 114,9/7,0 limite; amazon 68,2/99,4 t25 67,6/62,3.
- PASS FAILURES 0, 0 SCRIPT ERROR: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract,
  blow_opening_contact. Base/ride/titjob/amazon lidas sem quebra nova.

## Residuais honestos
- Franja ainda reta em blocos, massa lateral/traseira ainda placa lisa.
- Boca frontal ainda fenda larga com linha de dentes leve; selo na retirada
  le sorriso com lingua rosa menor, nao selo grudado.
- Orelha ainda clara no perfil; amazon/titjob rosto e ele blob seguem.
- Diferenca ref x jogo ainda reconhecivel; cadeia segue.
