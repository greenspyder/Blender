# Loop e1ab0e5 — veias/blush/saliva visiveis, labio superior, pernas

Base: e1ab0e5. Referencia: d9988248 (blush grande na bochecha,
boca selada, saliva, lingua por baixo, ele cortado a esquerda).

## Veias so relevo, sem cor (Lucas: nao da pra ver)
Albedo continua branco puro. Normal XY amplificado 1,7x nos PNGs
(renormalizado), normal_scale haste 1,70->2,60 / glande 0,80->1,10.
Roughness com contraste: veia 60-70 (lisa, brilha) contra base 185
(fosca), roughness 0,85/0,70 com textura. Le no palco e no zoom
pela quebra do specular, sem linha colorida.

## Blush/saliva
Blush maior (38x22 mm) e alpha 0,52, encostado na bochecha.
Variante maior (50x30) virou nuvem vermelha fora do rosto e foi
rejeitada no print. Saliva alpha 0,44, emissao 0,22, fio/ponte
mais finos (2,2 mm, sem colher), gota menor, brilho molhado
afastado da boca ao longo da haste.

## Boca/labio superior
Tubo superior mais cheio, labio superior menos palido, anel
acompanhando a haste (0,98x, teto 62 mm), centro mais no eixo,
projecao so na retirada -10 mm / mergulho +5 mm (succao).
Arco rosa do labio le na fase rasa; no mergulho a glande ainda
cobre o labio superior (residual).

## Camera/pernas
Palco recuado de leve (cabeca e peitos no quadro). Variante
frontal perto piorou (perna gigante, cabeca cortada) e foi
rejeitada. Perna dele ainda domina a esquerda com corpo ON.

## Medidas/testes
32 renders finais ON/OFF no Godot real, 0 SCRIPT ERROR, folha
lida antes de entregar. Canal sem regressao: profundidade
17,8-23,6 mm, lateral 7,3-20,9 mm. PASS: blow_grossa_xray
14/14, v4_contact_limit, internal_anatomy, teste_controles_02,
male_body_toggle. erection_model_test: 2 falhas pre-existentes
(blow dura do quadro), nao afrouxadas. Sem S25; 0.1 aberto.
