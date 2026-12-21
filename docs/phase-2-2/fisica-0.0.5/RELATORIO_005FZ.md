# 0.0.5fz olhos/franja/bochecha/boca/placa (sobre ed5e5489 autorizada)

Variantes lidas no Godot real (funda/retirada/frontal, mesma camera):
- A olho CEYE_SY1.06 iris0.0098/0.0106 fill0.022/0.014 lash0.70/0.55: olho menos fenda, iris le no frontal/retirada.
- B franja MINT_Y1.800 SY0.66 SEG0.028 + bochecha VOL0.044 Y1.564 XM0.30 + boca REST0.17 SX0.76 UP1.14: franja sobe, bochecha cheia, boca fenda menos dentes, mas expoe orelha palida.
- C locks 0.78/stagger0.095/out0.021 SIDE_WAVE0.32: pontas separam, placa segue placa.

Final moderado A+B+C nos defaults do bake (rebake A0.22 reproduz GLB md5 f1964077):
olho CEYE_SY1.03 iris0.0095/0.0102 fill0.023/0.015 lash0.68/0.52;
franja MINT_Y1.797 SY0.67 FRINGE_SEG0.026; bochecha VOL0.043 Y1.566 XM0.32;
boca REST0.18 SX0.77 UP1.16; locks0.76/stagger0.09/out0.019 SIDE_WAVE0.30.
Blender 4.0.2 headless importa o GLB sem erro (14 objetos, head.002 25568 verts), export OK.

Medidas: blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4; retirada 45,9 mm;
ride 92,6/9,1 t25 114,9/7,0 no limite; amazon 68,2/99,4 t25 67,6/62,3.
Testes PASS: contact_physics, blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. Outras poses sem quebra nova.

Residual: rosto ainda feio - olhos estranhos sob franja reta pesada, bochecha plana
longa, boca frontal fenda pequena com dentes, massa lateral/traseira placa, orelha
palida na retirada, lingua rosa menor, amazon distorcido/ele blob. Sem prova no
S25, 0.1/0.0.5 abertos.
