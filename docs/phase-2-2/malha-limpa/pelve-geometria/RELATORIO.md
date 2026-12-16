# Pelve geometria — mound, face inferior, vagina, anus, bunda, maos

Lucas insatisfeito com vagina/anus/bunda (pos c1e99a6). Refs b1/81.

## Diagnostico medido
- Morph opening deslocava casca ~100 mm/lado (62 mm no teto 0,62):
  bandas explodiam, face inferior plano reto, patch rosca/coracao.
- Saia do mound ±48 mm; canal COLOR_0 1,11/0,96 lia dente branco.
- Maos: punho (±157, 1074, -129) topo/lateral, polegar z=-235
  flutuando atras das bandas, dedos planos.

## Mudancas
- `editar_morph_opening_v3.py`: reescreve delta do morph (casca,
  patch, canal) — parede interna parte max ~48 mm no pico do campo,
  silhueta ~10 mm, domo inferior por banda desce/protrude, labios
  partem ~7,5 mm com fenda aprofundando 13 mm, anus parte ~3 mm;
  saia do mound ±48->±36 mm; canal escuro 0,52/0,27/0,29.
  Amount da pose 0,62->1,0 (abertura desenhada); pull/curl do sample
  mantidos na escala antiga.
- `pose_stage.gd`: IK CCD nas maos DELA (`_seat_opening_hands`),
  punho mirando coroa externa de cada banda e partindo com ela
  (punho aberto ±193, 1065, -112); `_aim_bone` generalizado.
- `hibana_opening.gd`: curl de agarre dobrado, camera 3/4 como ref 81.
- `buttock_sulco.gd` (so opening): campo extra suavizado ~40%
  (esfera/cortes/normais/AO) — menos ponta/prateleira, sulco
  conectando ao anus sem fenda preta longa.

## Verificacao
Prints nossos Godot real antes/depois + zoom tras, folha lida:
patch rosca -> folha vertical estreita, bunda pontuda -> bandas
redondas, mao proxima agarrando a coroa. Testes PASS:
blow_grossa_xray 14/14, v4_contact_limit, internal_anatomy,
teste_controles_02, male_body_toggle 9/9; 0 SCRIPT ERROR.
Sem prova no S25; 0.1 segue aberto.

## Residual honesto
Melhorou, nao fechou: de tras ainda prateleira plana em cima e
sulco em fenda escura desconectada do anus; anus le coracao/
triangulo pequeno; mao distante flutua no palco 3/4 e dedos ainda
espalhados no zoom; face inferior ainda plano diagonal. Proximo:
geometria da casca superior/inferior e rotacao da mao, nao campo.
