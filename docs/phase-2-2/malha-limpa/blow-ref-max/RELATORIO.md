# Blow grossa x referencia d9988248 — encenacao reautorada

Data: 2026-12-16. Base: `6324e7c`. Sem prova no S25; 0.1 aberto.
Pedido do Lucas: semelhanca maxima com o video, peitos mais
virados p/ camera, ela ereta, ele cortado a esquerda, anel,
bochecha cheia, lingua. Prints ref (cima) x jogo (baixo) lidos
antes/depois em scratch `blow-ref-max-2026-12-16/folha_antes.jpg`
e `folha_final.jpg`.

## O que mudou
- Camera do palco espelhada p/ o lado -X e fechada
  (olho -0,42/1,00/-0,82, alvo 0,44/0,87/-0,46): composicao da
  referencia — ele cortado a esquerda, haste horizontal entrando
  da esquerda, ela a direita de frente 3/4.
- Tronco gira p/ camera: TORSO_YAW 0,17 rad/vertebra
  (DEF-spine.001-.003) com contra-giro de pescoco/cabeca (rosto
  volta 0,18 rad p/ camera no .006); ORG-spine.003 gira 0,69 rad
  porque peitos/ombros/bracos pendem do ORG, nao da cadeia DEF
  (medido: DEF-breast imovel so com o giro DEF). Peitos agora
  encaram a camera no palco.
- Ela mais ereta e baixa: STRAIGHTEN_PITCH -0,085 -> -0,16,
  BODY_LOWER 50 -> 90 mm, pelve 40 mm p/ frente (pos local +Y),
  pitch extra de cabeca/pescoco quase zerado (o tronco reto ja
  levanta o rosto; -0,22 antigo jogava a cabeca p/ tras).
- Ele cortado a esquerda: giro rigido de -60 graus em Y do corpo
  dele sobre a base da peca em `_apply_pair_transforms` (so
  blow_grossa). Sem giro as pernas abertas em X cruzavam o rosto
  dela na camera frontal; com giro a coxa direita vira massa na
  borda esquerda e a esquerda some atras dela. Pelve/base
  intactas (pivo na base), maos re-assentam por IK no mundo.
- Bochecha cheia: CHEEK_OUT 27 -> 40 mm, JAW_OUT 18 -> 26 mm e
  bulge suave na cavidade (face perto da boca empurrada p/ fora
  ate 14 mm com queda quadratica; 32 mm derretia o rosto,
  revertido). Anel labial com mais volume (tubo 0,13 -> 0,17,
  raio 55-62 mm, cor mais clara) e lingua maior/avancada sob a
  haste: no zoom 3/4 o anel le fechado ao redor da haste e a
  ponta da lingua aparece por baixo, como na referencia.

## Medidas (Godot real, 4 fases, corpo ON e OFF)
- Garganta sem regressao: profundidade 55/85/84/59 mm, lateral
  ~0 nas 4 fases (antes 55/88/89/59).
- Anel raio 57-62 mm sobre haste p50 39-49 mm; selo pinado
  (n_pin ~12,6 mil com o bulge da bochecha).
- Renders finais 24 PNG, 0 SCRIPT ERROR.

## Leitura honesta
Composicao e peitos p/ camera fecharam a maior distancia da
referencia. Segue distante: tronco ainda diagonal p/ baixo a
direita com a mesa no quadro (a referencia corta na cintura),
bochecha ainda nao le cheia/clara como a do video, rosto
parcialmente atras da haste nas fases rasas e anel rosa mais
saturado que o labio da referencia. Proxima frente: cintura/
apoio dela ereta ajoelhada sem mesa no enquadramento e material
da bochecha.

## Testes
blow_grossa_xray_test PASS (FAILURES 0), internal_anatomy_test
PASS (blow 88 mm, lateral 0), teste_controles_02 0 falhas,
male_body_toggle_test PASS.
