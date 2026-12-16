# Sandbox boca v2 (Claude) — verificação e porte, 2026-12-16

Base: `6324e7c` (loop concorrente sobre `d5c89b7`). Referência de
semelhança: vídeo `d9988248` (anel labial selado acompanhando o
diâmetro local, língua por baixo pressionando com ponta visível na
fase rasa, bochecha cheia, rosto legível em perfil/3-4).

## Verificação do zip/relatório v2

- Uploads: `sandbox_boca_godot_v2_3_t4dt.zip`
  (sha256 `b9fe536c…20785`) e `RELATORIO_v2_2_j6z8.md`
  (sha256 `88b93095…7fc`).
- Renders lidos: lábio autorado lê anel a 8°; a 28° todas as rotas
  leem linha fina em perfil. C1 reduz o vinco diagonal da bochecha.
- Medidas reproduzidas nesta VM (`medir_v2.py --rapido`, saída 0):
  lábio idêntico ao JSON entregue; língua/mandíbula iguais a menos
  de ruído numérico; custo pior nesta CPU (solver C médio 0,31 ms,
  pior 3,83 ms contra 0,22/1,42 ms reportados — CPU diferente, não
  é o mesmo número). Lábio autorado só PASS a 8°; língua falha
  contato (1,22–3,99 mm), continuidade (salto 10,66 mm) e custo;
  mandíbula C1 41,0°→20,3° (limite 19,6°, FAIL por 0,7°).
- **Export Godot da v2 é byte-idêntico ao da v1** (`head_cavity.gltf`,
  `.bin`, `face_driver.gd`, SDFs): lábio autorado, corretivo C1 e
  língua nova NÃO foram exportados. Import no Godot 4.7.2 prova só a
  cavidade/driver v1, e o driver original ainda quebra no parse
  (`_set` colide com `Object._set`); renomeando na cópia de teste,
  roda com 0 `SCRIPT ERROR`.

## Porte manual para a blow_grossa

- Anel labial com geometria autorada variável (rota A/A2): tubo
  mais grosso na comissura e no lábio inferior evertido, mais fino
  em cima; raio pela haste real (54–60 mm), não mais capado dentro
  da haste. Eversão sem colisão cruzava o queixo no sandbox
  (48–74 pares); aqui o anel é geometria do palco, sem tocar a
  malha dela.
- Língua contínua: avanço/pressão por smoothstep da fase rasa, sem
  waypoint (o salto de 10,7 mm do sandbox vinha do waypoint que
  expirava); centro abaixo da superfície da haste, ponta visível
  na fase rasa como na referência.
- Bochecha: suavização laplaciana do campo de deslocamento só em
  `skin.face.003`, preservando pinados do selo/cavidade; nunca na
  garganta (lá o corretivo piorou para 12°).
- Câmera/postura do loop `6324e7c` mantidas (cabeça menos inclinada,
  corpo mais baixo/reto, palco mais perto).

## Medida e folha

- Profundidade na garganta 55/88/89/59 mm (t00/t25/t50/t75),
  lateral ~0 mm, 0 `SCRIPT ERROR` nos renders.
- Folha antes/depois lida (referência em cima, jogo embaixo):
  palco mais perto, anel visível na fase rasa e língua sob a haste
  no zoom. Residuais nomeados: perna dele ainda domina o palco e
  cobre parte do rosto no pico; anel lê arco, não anel fechado, e
  fragmenta no pico; língua rasa ainda lê aba; mancha escura na
  bochecha no zoom; rosto menor/menos cheio que a referência.
  Semelhança melhorou, não fechou. Sem prova S25; 0.1 aberto.

## Testes

`blow_grossa_xray_test` PASS (14/14), `internal_anatomy_test` PASS,
`teste_controles_02` PASS (20/20), `male_body_toggle_test` PASS.
