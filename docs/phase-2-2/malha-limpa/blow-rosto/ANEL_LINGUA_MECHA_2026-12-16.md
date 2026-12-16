# Blow_grossa — anel, lingua, mecha, bochecha (sobre f56ddae)

Regra do Lucas: nao deformar o rosto para inserir. So geometria do
anel/lingua, mecha, osso de bochecha/mandibula e camera.

- Anel labial: tubo do toro 0,055 -> 0,13 (~6 mm), raio 43-49 mm,
  17 mm a frente do punho labial, cor mais saturada. Le arco
  vermelho espesso ao redor da haste; ainda nao anel fechado inteiro
  em perfil (topo atras da haste/bochecha).
- Punho labial: banda da cavidade p/ labios along >= -15 mm (era
  -50) e seal_off 6 -> 3 mm; albedo dos labios em tom de pele, o
  toro vermelho marca o selo (ref d9988248).
- Lingua geometrica maior e mais fora/abaixo na fase rasa
  (16-20 x 6-8 x 18-27 mm), ponta visivel sob a haste em t00/t25.
- Mecha hair_front_005 recolhida na blow_grossa: era ela cobrindo
  bochecha/mandibula; franja e cortina de tras ficam.
- Bochecha cheia so por osso: CHEEK_OUT 14 -> 20 mm/lado,
  JAW_OUT 8 -> 12, CHIN_OUT 3 -> 5 (40/26 bufou em 064a970).
- Camera do palco mais perto, cortando pernas dele a esquerda
  como a referencia; variante mais perto cortava cabeca/peitos,
  revertida.

Medidas (Godot real, 32 renders, 0 SCRIPT ERROR): anel raio 43 mm,
haste 58-63 mm, canal garganta profundidade 18-23 mm e lateral
7-21 mm nas 4 fases (sem regressao da mira), rosto/olho integros
na folha ref x antes/depois lida antes da entrega.

Testes: blow_grossa_xray, v4_contact_limit, internal_anatomy,
teste_controles_02, male_body_toggle PASS.

Residuais: anel ainda arco, nao fechado; punho palido menor mas
presente; lingua le aba rosa; bochecha menos cheia que a ref;
pernas dele a esquerda ainda estranhas no ON (OFF resolve leitura).
Sem prova no S25; 0.1 aberto.
