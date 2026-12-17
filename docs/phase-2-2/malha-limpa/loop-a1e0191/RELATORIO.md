# Loop a1e0191 — diagonal fonte, fio, mãos, ânus (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`a1e0191`. Folha lida inteira antes do push.

## Diagnóstico por isolamento
- Diagonal persiste com dose 0 do `buttock_sulco`, sem a
  normal radial da face inferior e sem AO da dobra: é quina
  geométrica dome × plano inferior da casca/morph, não campo.
- Superfície é `body_011` prim 0 (`skin.001`); roupa/casaco/
  calcinha ocultos não mudam um pixel.
- Fonte Blender `hibana_base.blend`: `body.011` gaiola limpa
  3299 verts, sem shape keys; diagonal nasce na casca densa/
  morph `opening` do GLB, não numa prateleira da gaiola.

## Variantes renderizadas e descartadas
- A/B amortecer empurrão posterior do morph (0,35/0,60):
  0,16–0,34% dos pixels, diagonal igual — revertidas.
- C/D normais suaves recalculadas (k 0,8/1,0): dobra até
  mais marcada — revertidas.
- E/F laplaciano mascarado teto 6/12 mm: leitura igual —
  revertidas.
- G/H arquear linha da dobra na geometria: asas laterais —
  revertidas.

## Mudanças (só o que ganhou na folha)
1. `buttock_sulco.gd` (opening): envelope radial da face
   inferior mais largo (sigma 0,11→0,14), radial 0,65→0,85,
   dobra sigma 0,065→0,090 e AO da dobra 0,16→0,07 —
   diagonal vira gradiente mais suave no zoom/palco.
2. Mãos (`pose_stage.gd` + `hibana_opening.gd`): alvo mais
   medial/baixo/frente, giro/curl/adução menores — pontas
   abertas x150–162→140–143 mm, y 956–976→953–963 mm,
   dedos agrupados descendo a coroa, menos garra.
3. Ânus no GLB (`editar_anus_legivel.py`, reproduz byte a
   byte): escala x1,22/y1,12 base+morph, centro menos
   escuro; aberto 16,3×31,8 mm, anel mais legível.

## Verificação
- Folha ref × antes/depois lida: diagonal mais suave,
  dedos agrupados mais baixos; fechada/perfil sem regressão.
  Base/ride/amazon/ass/boner sem roupa: sem regressão nova
  (pair quebrado pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass
  42/9,6; boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray (FAILURES 0), male_body_toggle,
  v4_contact_limit. 0 SCRIPT ERROR nos renders.

## Residual honesto
Diagonal ainda lê no zoom/palco (quina da casca/morph;
precisa retopologia/autoria na fonte, não campo); fio preto
segue abaixo do patch (vão/lineart entre coxas); mãos ainda
pálidas contra b1/81 e garra leve no palco; ânus ainda
pequeno no palco. Não é fechamento de bunda/vagina/ânus,
sem prova no S25, 0.1 aberto.
