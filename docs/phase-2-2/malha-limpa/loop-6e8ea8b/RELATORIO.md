# Loop 6e8ea8b — casca superior/inferior, sulco, anus, mao

Residual pos-6e8ea8b: prateleira plana em cima, sulco fenda escura
desconectada do anus, face inferior plano diagonal, anus diamante,
maos palma p/ cima dedos retos sobre a prateleira, polegar
pendurado lateral em garra (punho ±193/1065/-112, polegar
±194/955/-184).

## Diagnostico
- A fenda escura do sulco era o topo do canal vaginal vazando
  pela casca (prim5 y 0,957-1,127), nao AO: recolher o topo do
  canal no morph apagou a fenda.
- Delta de morph sem mascara amassava os dedos (verts da mao em
  repouso moram na regiao do quadril): mascara por peso de
  DEF-hand/DEF-f_/DEF-thumb/forearm/upper_arm.
- Rotacao do punho com sinal trocado jogava dedos p/ fora e
  polegar p/ cima (x 286 mm); sinal certo: polegar ±153/953/-116.

## Mudancas
- `editar_morph_opening_v4.py`: geometria da casca — cantos do
  topo recolhem dentro/baixo, cintura afunila, canal do sulco
  estreito continuo ate o anus com paredes partindo, domo
  inferior por banda, dobra central sobe, sino inferior pinca e
  canto externo sobe. 35% na base (toda pose), 65% no morph.
  Delta max prim0 44/24/20 mm. Anus base oval larga/achatada,
  anel protrude, centro recua e clareia. Canal topo recolhe
  55 mm p/ dentro no morph.
- `pose_stage.gd` `_seat_opening_hands`: alvo mais medial/baixo
  (±189/972/-142 aberto) + rotacao do punho no mundo (dedos p/
  baixo enrolando a coroa, palma contra a banda), escalando com
  opening_amount.
- `hibana_opening.gd`: curl pelo amount cheio (0,85/1,00/0,75) +
  adducao por dedo (sem leque).
- `buttock_sulco.gd` opening: AO do sulco mais suave/estreito e
  continuo ate o anus, normal da parede menos girada.

## Verificacao
Prints nossos Godot real antes/depois mesma camera (palco +
zoom tras, fechada/aberta), folha lida: fenda do canal sumiu,
maos agarrando as coroas com dedos p/ baixo no zoom, fundo
curvo sem diagonal reta. Testes PASS: blow_grossa_xray 14/14,
v4_contact_limit, internal_anatomy, teste_controles_02,
male_body_toggle 9/9; 0 SCRIPT ERROR. Sem S25; 0.1 aberto.

## Residual honesto
Melhorou, nao fechou: topo ainda prateleira com degrau lateral,
sulco agora quase invisivel (sem linha conectando ao anus),
anus ainda diamante escuro pequeno, patch coracao, mao distante
em garra no palco 3/4. Proximo: sombreamento do sulco por
normal/geometria sem canal vazando e remodelar mound.
