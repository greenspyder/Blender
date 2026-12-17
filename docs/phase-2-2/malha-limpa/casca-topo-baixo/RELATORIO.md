# Casca topo/baixo + maos sem garra (2026-12-16, sobre 5cddde0)

Lucas: melhorar a partir da base boa, sem empilhar campo.
Residual de 5cddde0: topo plano, plano diagonal embaixo, maos
em garra. Uma deformacao simples na geometria
(`editar_casca_topo_baixo.py`, forca 1,0), pele+roupa+panties,
patch/canal/centro baixo intocados, morph opening carrega:
profundidade posterior sobe suave p/ cintura e desce pendendo
p/ dobra, cantos externos topo/baixo recolhem.

Medido no GLB (zmin posterior): topo y1,10 -120->-139 mm,
y1,14 -92->-115; baixo y0,82 -112->-135, y0,78 -65->-102.
5.243 vertices movidos, max 25,6 mm.

Maos (garra): pontas abertas mediam x 220-242 mm, fora da
banda (213 mm) e atras da superficie. Alvo do
`_seat_opening_hands` mais medial/frente/baixo e aducao dos
dedos ao agarrar (`hibana_opening.gd`): pontas abertas
x 192-203 mm pousando na coroa externa, leque indicador-
mindinho 22->11 mm. Fechada: maos sobre as bandas.

Folha ref b1/81 x antes/depois (zoom tras aberta/fechada,
perfil, palco, sem roupa, mesma camera) lida inteira: perfil
topo mais redondo e fundo pendendo, maos nas bandas sem garra
espalhada. Base/ride/amazon renderizadas sem regressao
visivel. Residual honesto: topo ainda largo/prateleira de
tras, baixo ainda asa curta na fechada, mao distante do palco
ainda garra leve — melhorou, nao fechou contra b1/81. Proximo
passo segue casca na fonte com pipeline, nao campo.

Testes PASS: blow_grossa_xray 14/14, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle 9/9.
0 SCRIPT ERROR nos renders. Sem prova no S25; 0.1 aberto.
