# 0.0.5fw — topologia/proporção fonte head_002 (sobre 28997f8d)

Lucas: diminuir tamanho não basta, melhorar a malha; abrir Blender e
corrigir pontos do head_002. Classificação: malha fonte (silhueta/
topologia), contato segue física runtime.

## Variantes lidas no Godot real (funda/retirada/frontal, mesma câmera)
- A FACE_STRUCT=1.3 (loops zigomático/oco/nasolabial/filtro/mandíbula
  mais fortes): quase igual à base.
- B socket CEYE_SOCK_SX0.95/SY0.75 + lash 0.68/0.52 + brow SY0.30:
  olho assenta melhor, lash lê no frontal.
- C LIP_SY1.85 + nariz SX1.45/Z0.019 + MOUTH_CORNER_DN0.003: canto
  baixo virou carranca no frontal — rejeitado (cuidado com o feio).
- D MINT_FRINGE_SEG0.022 + SY0.69/Y1.790: borda da franja mais
  recortada por lock, sem escalpo branco.

## Final nos defaults do bake
FACE_STRUCT1.1; CEYE_SOCK_SX0.92/SY0.72, LASH 0.65/0.50, BROW_SY0.28;
MINT_FRINGE_SEG0.019 SY0.70 Y1.788; LIP_SY1.75; NOSE_SX1.50 Z0.018.
Rebake A0.22 reproduz o GLB por md5 265ba4b3.

## Blender headless (script valida_head)
Importa sem erro: 14 objetos; head.002 25568 verts, x ±0.108,
y -0.177..0.036, z 1.369..1.772; export GLB de conferência OK.
Edição manual no GLB não é durável (bake regenera) — forma entra
nos defaults/topologia do bake.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0 t25 114,9/7,0; amazon 68,2/99,4 t25
67,6/62,3. PASS: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact. Outras poses sem quebra nova.

## Residual honesto
Rosto ainda feio: olhos afastados/pequenos sob franja reta pesada,
marca de nariz, boca frontal fenda com dentes, bochecha plana
longa, massa lateral/traseira placa, língua rosa menor na
retirada, amazon distorcido/ele blob. Ganho desta rodada é sutil
(socket/lash/franja recortada), não fecha o rosto. Próxima frente:
proporção olho/franja e boca na fonte, não dose. Sem prova no
S25, 0.1/0.0.5 abertos.
