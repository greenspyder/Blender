# 0.0.5fu — head_002 na fonte: pele enterrava olho/nariz/boca

Base 75fd9084 autorizada. Lucas abriu o asset: problema no
head_002, garganta boa, rosto feio, olhos gigantes.

## Diagnóstico provado (inventário do GLB, mm)
- skin.face.003 (head_002) projeta até z=0,178 em y1,60-1,63.
- Olho z=0,148, nariz z=0,149, boca z=0,150: feições 15-30 mm
  atrás da frente da pele. Nariz enterrado = invisível; olho
  disco colado na franja; boca fenda recessa com dentes.
- Franja Mint frontal termina y1,644-1,656, sobre o topo do
  olho (centro y1,640, topo y1,658): franja reta pesada.
- Escalpo branco no asset isolado: COLOR_0 pintado só lê com
  vertex_color_use_as_albedo do runtime; no jogo o Mint cobre.

## Variantes (Godot real, folha base/final + zoom)
- A olho amendoado SX1.50/SY0.86/íris 0.0082/0.0088: menos
  gigante, miúdo no perfil.
- B A + franja levantada (MINT_Y1.792) + escalpo pintado mais
  alto: expôs escalpo branco nas laterais/topo. Rejeitada,
  cuidado com o feio.
- C olho moderado + FACE_FLAT0.85 cap z0,158 (achata projeção
  da pele p/ o plano das feições, silhueta x/y intacta) +
  nariz SX1.5/SY1.15/Z+0,014 + boca SX0.79/REST0.22: nariz lê
  no perfil/frontal, menos focinho. Ganho claro.
- D flat1.0 cap0,154, nariz Z+0,018, cabelo/escalpo mais
  escuros: similar a C. Final moderado entre C e D.

## Final (defaults do bake, rebake A0.22 md5 748e331b)
FACE_FLAT0.92 cap z0,156; NOSE_SX1.6/SY1.18/Z+0,016; olho
CEYE_SX1.47/SY0.92/íris 0.0086/0.0092/lash 0.59/0.45/fill
0.0315; boca SX0.80/REST0.215/UP1.22/LIP_Z0.0045; Mint cor
0.145/0.11/0.18; escalpo pintado 0.13/0.105/0.165.

Medidas: funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°,
retirada 45,9; ride 92,6/9,0 t25 114,9/7,0; amazon 68,1/99,4
t25 67,6/62,3. Testes PASS FAILURES 0: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. Outras poses
(base/ride/titjob/amazon) lidas sem quebra nova.

Residual honesto: rosto ainda feio — franja reta pesada,
bochecha plana longa, boca frontal fenda com dentes, massa
lateral/traseira placa, língua rosa menor na retirada,
amazon rosto distorcido e ele blob, orelha pálida na ride.
Sem prova no S25, 0.1/0.0.5 abertos.
