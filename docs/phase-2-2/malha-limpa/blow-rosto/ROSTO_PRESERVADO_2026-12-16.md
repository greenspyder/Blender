# Blow: rosto preservado, profundidade menor (2026-12-16)

Lucas: a peca e muito grande; nao alterar o rosto, so inserir.
Alargar a garganta em sentido anatomico; se nao der para entrar,
nao deu — limite de profundidade com engasgo e retracao.

## O que destruiu em 064a970
- Anel labial v2 (tubo variavel comissura/eversao, raio 54-60 mm,
  30 mm fora da boca) virou argola rosa pendurada sob o queixo.
- Ponta de lingua elipsoide grande virou colher rosa flutuando.
- Laplaciano de bochecha (14 iter) manchou/bufou a face.
- Cavidade em meia deformava face/boca/dentes para caber a haste.

## Correcao
- Laplaciano de bochecha removido.
- Anel: tubo fino uniforme 0,085, raio 47-52 mm, 12 mm fora.
- Lingua geometrica menor e recolhida sob a haste.
- Cavidade so labio/lingua; face (skin.face.003) nao pinada na
  blow_grossa; interior mouth/teeth escondido so nesta pose
  (vazava placa pela bochecha/nuca com o rosto preservado).
- Labios sem multiplicador de abertura; pressao da lingua metade.
- Garganta (canal.garganta) continua alargando por dentro no pin
  (raio da haste + 10 mm), sentido anatomico, sem tocar o rosto.
- Profundidade: mira 55 -> 32 mm; teto de engasgo 105 -> 60 mm,
  retracao automatica de 25 mm alem do teto (_update_gag).

## Medido (prints nossos, Godot real, 32 quadros, 0 SCRIPT ERROR)
- Profundidade garganta: 55/88/89/59 mm -> 32/35/35/36 mm no
  ciclo renderizado; teste mede 60 mm no teto de engasgo.
- Lateral ~0 mm nas fases.
- Folha antes/depois lida: argola e colher sumiram, mancha da
  bochecha sumiu, olho/rosto integros; cunha rosa na bochecha e
  mecha de cabelo pre-existente, nao deformacao nova.
- Testes: blow_grossa_xray_test 14/14, internal_anatomy_test PASS,
  teste_controles_02 20/20, male_body_toggle_test 9/9.
- Sem prova no S25; 0.1 segue para julgamento do Lucas.
