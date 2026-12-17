# Loop 5059ee8 — diagonal topologia, fio, mãos, ânus (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`5059ee8`. Folha lida inteira antes do push.

## Variantes renderizadas e descartadas
- A (contato 0,34 + curl/giro novos): mancha escura na coroa e
  garra maior no palco — revertida.
- C (laplaciano na casca GLB, teto 8 mm): costuras brancas
  verticais nas coxas/palco — GLB restaurado e reimportado.

## Mudanças (só o que ganhou na folha)
1. `buttock_sulco.gd` (opening): envelope radial da face
   inferior mais largo/suave (sigma x/y 0,095/0,085→0,11/0,11,
   fades z/y mais largos), radial 0,55→0,65, dobra AO
   sigma 0,052→0,065 e k 0,22→0,16 — diagonal vira gradiente
   de dobra, sem quina reta no zoom/palco.
2. `pose_stage.gd` (opening): patch/interior/canal mais
   pálidos/rosa (patch 0,96/0,78/0,82→1,04/0,90/0,92;
   interior 0,92/0,66/0,72→1,00/0,78/0,82; canal
   0,72/0,42/0,48→0,82/0,55/0,60) — menos blob vermelho
   escuro no palco, mais perto de b1/81.
3. `hibana_opening.gd`: adução dos dedos maior
   (-0,60/0,40/0,72→-0,80/0,55/0,95) — pontas abertas
   x150–162 mm agrupadas, menos leque/garra no palco.

## Verificação
- Folha ref × antes/depois lida: diagonal mais suave, patch
  mais pálido no palco, dedos agrupados; fechada/perfil sem
  regressão. Base/ride/amazon/ass/boner sem roupa: sem
  regressão nova (pair quebrado pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass
  42/9,6; boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray (FAILURES 0), male_body_toggle,
  v4_contact_limit. 0 SCRIPT ERROR nos renders.

## Residual honesto
Diagonal ainda lê no zoom (dobra da casca/morph, precisa
fonte Blender, não campo); fio preto segue abaixo do patch;
mãos ainda pálidas contra b1/81 e garra leve no palco;
ânus ainda pequeno/teardrop no palco. Não é fechamento de
bunda/vagina/ânus, sem prova no S25, 0.1 aberto.
