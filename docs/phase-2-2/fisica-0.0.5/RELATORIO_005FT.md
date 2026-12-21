# 0.0.5ft — olhos gigantes, derretimento, gap raio-X preso na garota

Base 979c13d2 autorizada. Lucas: print do GLB horroroso, olhos
gigantes, reação derretendo a cara; gap do raio-X move junto com a
peça, deveria estar preso na garganta da garota.

## Diagnóstico provado
- Olho: CEYE_SX1.55/SY1.25/íris 0.0105x0.0115/fill 0.034x0.040 —
  disco redondo gigante colado na franja, sem semicerrar.
- Derretimento: campo de contato da face com bulge 18 mm,
  queda até 130 mm da boca, taper 15 mm e teto de deslocamento
  da face em 48 mm — mandíbula/bochecha escorriam no contato.
- Gap raio-X: centro do tubo canal.garganta vinha dos bins da
  linha central da PEÇA (_blow_centerline) — tubo/gap deslizavam
  junto na retirada, soltos do pescoço (folha xray_base).

## Variantes (Godot real)
- A olho SX1.30/SY0.92/íris 0.0088/0.0092: olho miúdo/beady.
- B olho SX1.42/SY1.02/X0.050/íris 0.0095/0.0102/fill
  0.030/0.035 + campo contido (bulge 7.5 mm, queda 75 mm,
  raio seal+95 mm, taper 6 mm, teto face 20 mm): olho menos
  gigante, mandíbula íntegra na funda/retirada. Final.
- C tubo ancorado lip_c (boca dela) + eixo + queda pescoço,
  raio do perfil autorado, stretch só onde inserido
  (s < profundidade): tubo fica na garganta nas duas fases.
- D perfil x0.85: placa rosa mais estreita. Final C+D.

Defaults do bake atualizados; rebake A0.22 md5 174f2757.
Medidas: funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°,
retirada 45,9; ride 92,6/9,1 t25 114,9/7,0; amazon 68,2/99,4.
Testes PASS FAILURES 0: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact. Outras poses sem quebra nova.

Residual honesto: olho ainda redondo/franja reta pesada, nariz
invisível, bochecha plana longa, boca frontal fenda pequena,
tubo raio-X ainda placa rosa larga, massa lateral placa,
amazon distorcido/ele blob. Sem prova S25, 0.1 aberto.
