# Franja reta baixa, mecha, tronco/cintura, blush, saliva, iris castanha clara (2026-12-16)

Pedido do Lucas sobre a referencia d9988248, so na `blow_grossa`
(base/H16 e outras poses intactas), sobre `698a181`.

## O que mudou
- Franja (`_shape_blow_hair_front`): plato reto — a folha inteira
  da hair_front_004 desce 48 mm e avanca 12 mm com peso cheio em
  |x| < 85 mm (antes peso no centro lia arco alto, testa exposta).
  Borda perto dos olhos sem tocar. Variante 1 (queda no topo)
  renderizada e rejeitada: arco continuava alto.
- Mecha lateral: massa baixa comprime p/ terminar na
  mandibula/pescoco (y repouso >= ~1,50 m), afasta p/ x +-95 mm
  emoldurando o rosto, recua so 40 mm (antes descia ao peito e
  cobria a bochecha).
- Iris castanha clara: material `eyes.002` com textura nova
  `hibana_eyes_castanho_claro.png` (recolorida por matiz da
  original: teal 91,162,178 -> castanho claro 199,130,78, brilho
  quente), so nesta pose; base segue azul.
- Blush: bochechas 48x27 -> 56x36 mm, cor mais palida, alpha
  0,50 -> 0,38, centro mais baixo e p/ dentro; ponte do nariz
  34x20 -> 42x26 mm. Le continuo bochecha-ponte-bochecha.
- Saliva: alpha fio 0,54 -> 0,62, brilho 0,26 -> 0,30, faixas de
  brilho mais largas, fios mais grossos; segue vaivem/lubrificacao.
- Tronco/cintura: STRAIGHTEN_PITCH -0,16 -> -0,19 e camera do
  palco recuada (olho 0,10/0,97/-0,98, alvo 0,52/0,76/-0,46):
  cintura visivel abaixo dos peitos como na referencia.

## Medidas (Godot real, sem roupa, folha lida antes de entregar)
- Canal sem regressao: t25 profundidade 46,3 mm/lateral 0,2 mm,
  t75 30,9/0,5 mm, iguais ao antes.
- hair_front_004 repouso: y min 1,434 -> 1,505 m (ponta sobe da
  altura do peito p/ mandibula/pescoco), topo 1,829 -> 1,781 m.
- Base H16 intacta: DEF-breast L (0,09064, 1,462057, -0,039049).
- 0 SCRIPT ERROR nos renders.

## Testes
PASS blow_grossa_xray_test 14/14, v4_contact_limit_test,
internal_anatomy_test, teste_controles_02, male_body_toggle_test.
erection_model_test mantem as 2 falhas pre-existentes (blow nasce
dura, teste espera murcho -> duro), nao afrouxado.

## Residual honesto
Melhorou, nao fechou: franja le diagonal, nao reta como a
referencia, com triangulo de testa exposto de um lado e brilho
branco no topo; massa lateral/cortina ainda desce ao peito de um
lado; blush ainda mancha com blob escuro na borda da bochecha;
saliva discreta no palco e ovals brancos no zoom; tronco ainda
diagonal com mesa no quadro e perna dele dominando a esquerda
com corpo ON (OFF resolve). Sem prova no S25; 0.1 segue aberto.
Folha: scratch/franja-iris-2026-12-16/folha_ref_antes_depois.jpg
