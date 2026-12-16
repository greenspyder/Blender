# Blow específica para a grossura + botão de raio-X (2026-12-16)

Ordem do Lucas: criar pose blow específica para a grossura da haste
(80–122 mm de diâmetro medido contra boca autorada de 70 mm), sem
encolher a peça; e botão ativar/desativar o raio-X da garganta que
aparecia na pose existente.

## O que entrou

- Nova pose de menu **`blow_grossa`** ("Blow (grossura)"), ao lado da
  `blow` herdada (preservada para comparação):
  `DynamicInteraction/game/poses/hibana_blow_grossa.gd` estende a
  `blow` e autora por cima cabeça/pescoço mais erguidos (rosto legível
  em perfil, referência `d9988248` e V30 ato 3), abertura labial alvo
  de **112 mm**, mandíbula/queixo acompanhando, bochecha/mandíbula
  abrindo caminho lateralmente, língua sob a haste com ponta junto ao
  lábio inferior na fase rasa, câmera de palco em perfil 3/4.
  Vaivém/sucção/ritmo herdados: ciclo de 18 frames a 19,8 fps =
  **1,10 Hz** (referência 1,0–1,2 Hz). Peça no tamanho normal duro,
  sem encolher; dobra só inserida, garganta dentro de cabeça/pescoço.
- Cabelo: só a mecha frontal recolhe nesta pose; a cortina de trás
  fica (esconder tudo lia calota careca rosa na `blow`).
- Mão dele: a do lado da câmera desce para a própria coxa (fora do
  rosto); a de trás mira a nuca. Erro IK medido de 48 mm na coxa;
  alvo baixo/joelho era inalcançável (349–433 mm) e foi descartado.
- Palco reconhece as duas poses orais (`_is_blow_pose()`): mira,
  selo, engasgo, cama, fluido (reusa o bakado da `blow`), canal
  garganta, ereção, affordances, roupa.
- **Botão `Raio-X: OFF/ON`** no palco, abaixo de Velocidade.
  Padrão **desligado**: superfície `canal.garganta` invisível.
  Ligado: tubo magenta sem teste de profundidade. Estado preservado
  entre poses e sessões (static + `ConfigFile` em
  `user://menu_v2_stage.cfg`, chave `palco/raio_x`). Só a garganta;
  o canal vaginal mantém o material autorado.

## Medidas (triângulo×triângulo, mesmos bins/fases)

Antes = `blow` em `4fc90c3`; depois = `blow_grossa`. Cruzamentos /
pior mm, peça × lábio, rosto e canal:

| fase | lábio antes → depois | rosto antes → depois | canal antes → depois |
|---|---|---|---|
| t00 | 0/0 → 0/0 | 232/11,7 → 253/12,5 | 0/0 → 10/9,6 |
| t25 | 75/6,6 → 20/4,3 | 267/13,0 → 343/14,8 | 284/11,5 → 419/13,7 |
| t50 | 0/0 → 0/0 | 281/17,2 → 308/13,4 | 0/0 → 0/0 |
| t75 | 0/0 → 0/0 | 244/17,3 → 258/14,7 | 0/0 → 0/0 |
| c00 | 4/5,6 → 0/0 | 232/11,7 → 253/10,9 | 126/14,5 → 176/15,0 |
| c25 | 103/7,4 → 0/0 | 262/14,1 → 291/13,6 | 0/0 → 0/0 |
| c50 | 136/13,3 → 0/0 | 268/13,3 → 356/13,5 | 126/7,1 → 0/0 |
| c75 | 0/0 → 0/0 | 291/13,2 → 308/13,6 | 0/0 → 0/0 |

- Lábio: zero em 7 de 8 fases (antes 4 de 8); pico aberto c50
  136/13,3 → **0/0**. Selo no diâmetro local funciona com a boca
  autorada para a grossura.
- Canal: zero em 5 de 8 fases; t25/c00 pioraram (transição de
  entrada com a cabeça erguida).
- Rosto: **fundação nomeada** — a haste dentro da malha fechada do
  rosto cruza o interior da cavidade bucal ~11–15 mm em toda fase,
  nas duas poses. Empurrar vértices da face ao anel além da bochecha
  foi testado e piorou a contagem (triângulos esticados cruzam em
  outro lugar). Fechar isso pede cavidade bucal autorada na malha
  fonte (Blender), não mais pinagem no palco.
- Glande: profundidade 54,5–90,1 mm, lateral 5,2 mm, dobra 5,2°
  (igual à `blow`; a mira não regrediu).
- Língua ponta→lábio: c25 40,0 → 17,8 mm; c75 13,3 mm; fase rasa
  ainda longe (t75 ~58 mm) — ponta visível da referência não fecha.

## Leitura visual (prints nossos, sem roupa)

Melhorou: rosto em perfil legível com olho e cabelo de trás, boca
cheia ao redor da haste, sem calota careca, sem mão cobrindo a boca,
toggle de raio-X claro nos dois estados.
Não fechou: selo labial ainda não lê como anel (haste funde na
bochecha), espinho de queixo no zoom da boca, punho dele flutuando
em garra no alto do quadro, perna dele em diagonal dominando o
primeiro plano, língua não visível. Comparado à referência
`d9988248`, ainda distante — é avanço de fundação, não fechamento.

## Testes

- Novo `tests/blow_grossa_xray_test.gd`: 14/14 PASS (pose, boca
  112 mm, canal, ereção, menu, profundidade 88 mm, raio-X padrão
  OFF, liga/desliga, estado preservado entre poses).
- `internal_anatomy_test` PASS; `teste_controles_02` PASS 20/20.
- `erection_model_test` FAIL pré-existente de `d6b9831` (espera
  blow murcho→duro; blow nasce duro) — não afrouxado.
- Renders com 0 `SCRIPT ERROR`. Sem prova no S25; 0.1 segue aberto.
