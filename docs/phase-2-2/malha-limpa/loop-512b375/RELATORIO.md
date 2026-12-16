# Loop sobre 512b375 — anel, lingua, bochecha, pernas (blow_grossa)

Regra do Lucas mantida: nao deformar o rosto para inserir. So
geometria do anel/lingua, cor do labio, banda de pinagem do labio,
osso de bochecha/mandibula e camera do palco.

## Diagnostico na folha de 512b375 (referencia d9988248 em cima)

- O toro de 43 mm ficava dentro da superficie da haste (58-63 mm
  no setor medido): so a borda frontal aparecia, como linha
  vermelha na frente de um punho labial palido em forma de manga.
- A lingua geometrica lia aba/gota rosa abaixo do punho.
- Bochecha cheia so no pico (frac): nas fases rasas o perfil
  ficava plano contra a referencia.
- Pernas/massa dele a esquerda dominavam o palco.

## Variantes renderizadas e lidas (Godot real, sem roupa, sem UI)

- A: anel 55 mm, punho rosado, lingua recolhida, camera perto.
  Melhorou o corte das pernas; anel ainda linha.
- B: anel 63 mm e camera mais perto. Rejeitada: cabeca cortada,
  anel/lingua ainda gota.
- C: anel 68 mm, punho curto, blush. Rejeitada: argola/gota
  vermelha e rosto avermelhado.
- D: anel 57 mm ovalado. Rejeitada: palco perto demais, linha
  vertical longa.
- E/F (integrada): anel ovalado 53-55 mm (largura maior que
  altura, tubo mais grosso embaixo/comissuras), encostado no plano
  dos labios; punho labial curto (banda along <= 35 mm) e mais
  rosado; lingua menor, mais alta e so espiando sob a haste na
  fase rasa; bochecha 28 mm/lado com base de volume no ciclo
  inteiro (0,65 + 0,35*frac), so por osso; camera cortando mais
  as pernas dele a esquerda sem cortar a cabeca.

## Medidas

- 32 renders finais ON/OFF, 0 SCRIPT ERROR; folha referencia x
  antes x depois lida inteira antes da entrega.
- Anel raio 53,0-55,4 mm; haste 58,1-63,0 mm no setor medido.
- Canal garganta sem regressao nas 4 fases: profundidade
  18,9/22,7/23,5/17,7 mm e lateral 10,1/14,5/21,0/7,1 mm,
  iguais ao antes (diferenca < 0,001 mm).
- Lingua: ponta a 1,9-13,8 mm do labio nas fases medidas.

## Testes

PASS: blow_grossa_xray_test 14/14, v4_contact_limit_test,
internal_anatomy_test, teste_controles_02, male_body_toggle_test.
erection_model_test segue com as 2 falhas pre-existentes da blow
dura desde o quadro (d6b9831); nao afrouxado.

## Residuais honestos

Melhorou, nao fechou: em perfil o anel ainda le arco frontal
sobre punho palido, nao anel fechado inteiro como a referencia;
lingua ainda le aba pequena; bochecha menos cheia que d9988248;
massa/pernas dele a esquerda ainda estranhas no ON (OFF resolve
a leitura). Sem prova no S25; 0.1 segue aberto.
