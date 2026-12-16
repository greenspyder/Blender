# Loop 411e7fb — saliva, anel, lingua, bochecha, pernas

Data: 2026-12-16. Base: `411e7fb`. Referencia: `d9988248`
(saliva/brilho, anel selado, lingua sob a haste, bochecha cheia).
Folha nossa: `scratch/loop-411e7fb-2026-12-16/folha_ref_antes_depois.jpg`
(referencia em cima; antes/depois palco ON, zoom esquerdo e palco OFF;
sem equivalente exato de personagem/camera, corpo sem roupa, sem UI).

## Variantes lidas

- VarA rejeitada: fio de saliva virou fita longa ate o peito. Causa:
  esfera unitaria escalada pelo comprimento inteiro conta o diametro,
  ou seja, o fio tinha o dobro do comprimento autorado.
- VarB: comprimentos da saliva pela metade na escala (fio, gota,
  ponte e brilho), anel com tubo mais grosso embaixo/comissuras e
  mais a frente do punho, lingua moderada, bochecha 37 mm/lado e
  mandibula 16 mm/lado so por osso. Anel fechou no OFF.
- Final: saliva deslocada para o lado da camera (sinal medido contra
  a posicao da camera), fio mais grosso, lingua mais clara e camera
  do palco mais perto cortando as pernas dele a esquerda sem cortar
  cabeca/peitos dela.

## Medidas

32 renders finais ON/OFF no Godot real, 0 `SCRIPT ERROR`, folha lida
antes de entregar. Canal sem regressao nas quatro fases:
profundidade 18,9/22,7/23,5/17,7 mm e lateral
10,1/14,5/21,0/7,1 mm, iguais ao antes. Anel raio 59-63 mm
acompanhando a haste; rosto e olho integros, nenhum vertice do
rosto tocado nesta rodada.

## Testes

PASS: `blow_grossa_xray_test` 14/14, `v4_contact_limit_test`,
`internal_anatomy_test`, `teste_controles_02` 20/20,
`male_body_toggle_test` 9/9.

## Residuais honestos

Melhorou, nao fechou. Saliva ainda discreta no palco (brilho/fio
legiveis no zoom, nao dominam como na referencia); em perfil o anel
ainda le arco frontal sobre punho palido com corpo ON, embora feche
no OFF; lingua segue aba pequena sob a haste; bochecha menos cheia
que a referencia; pernas/massa dele a esquerda ainda estranhas com
corpo ON (OFF resolve a leitura). Sem prova no S25; 0.1 segue
aberto para julgamento do Lucas.
