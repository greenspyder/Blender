# 0.0.5fv — franja/bochecha/boca/placa + topologia fonte + glTF Blender

Base autorizada `3657a573`. Integrado, sem prova no S25, 0.1/0.0.5 abertos.

## Variantes lidas no Godot real
- A franja `MINT_SY0.70 Y1.786`: franja sobe, cabelo encurta, sem escalpo branco.
- B bochecha/boca `VOL0.042 Y1.568 XM0.34 REST0.18 SX0.76 UP1.15`: boca frontal fenda, menos dentes.
- C locks `0.74/0.085/0.018 SIDE_WAVE0.28`: pontas separam, placa segue.
- D socket `CEYE_SOCKET=1`: parede de socket fechada estava fora da lista de primitivas; olho assenta com sombra.
- E `FACE_STRUCT=1`: loops de forma nos vértices (zigomático, oco, nasolabial, filtro, mandíbula).
- F `MINT_FRINGE_SEG=0.018`: borda da franja recortada por lock.
- G areola `R0.045 A0.55 TG0.78 TB0.82`: compensa leitura correta do COLOR_0.

## Final nos defaults do bake
`MINT_SY0.71 Y1.785`, bochecha `VOL0.041 Y1.570 XM0.36`, boca
`REST0.19 SX0.77 UP1.18`, locks `0.72/0.08/0.017 SIDE_WAVE0.27`,
`CEYE_SOCKET1`, `FACE_STRUCT0.8`, `MINT_FRINGE_SEG0.014`, areola acima.
Rebake A0.22 reproduz GLB md5 `e67a9c3a`.

## glTF válido p/ Blender (falha do Lucas)
Causa provada: COLOR_0 da pele declarado VEC4 mas empacotado VEC3
(buffer menor que o accessor; 2 accessors) — Godot tolerava, Blender
falhava. Mesh sem primitivas (cabelo antigo esvaziado) quebrava o
importador do Blender (UnboundLocalError prim). Bake agora normaliza
COLOR_0 p/ VEC3, remove mesh vazio dos nós e valida todos os
accessors (assert). Blender 4.0.2 importa: 17 objetos, sem erro.
Leitura correta do COLOR_0 expôs disco rosa da areola (R0.110/A0.95
diluído pelo stride errado) — compensado na variante G.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0–9,1, t25 114,9/7,0; amazon 68,2/99,4, t25
67,6/62,3. PASS: contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract, blow_opening_contact.
Outras poses sem quebra nova.

## Residual honesto
Rosto ainda feio: franja reta pesada (recortada, mas pesada), bochecha
plana longa, boca frontal fenda pequena, massa lateral/traseira placa,
língua rosa menor na retirada, amazon distorcido/ele blob. Diminuir
tamanho saturou; próxima frente é topologia/proporção da fonte
(loops socket/boca/nariz/bochecha/franja), não dose.
