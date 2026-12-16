# Frente 3 — homem/mãos/peça (noite 2026-12-16, base `6c2bc29`)

Render pair fresco das 7 poses com homem (ela sem roupa de verdade, homem +
peça visíveis; três-quartos/perfil/frontal/câmera do jogo + fases do ciclo
em perfil), folha padrão ref V30 em cima × jogo embaixo por pose
(`folha_ref_jogo_<pose>.png` no scratch da frente; exemplo boner aqui),
antes × depois em `folha_antes_v2.png` e `folha_jogo_antes_v2.png`.

## Diagnóstico (FK medido, não impressão)

Em `amazon`/`boner`/`blow` o eixo do corpo dele (cabeça→pés) estava em X,
perpendicular ao eixo dela (Z): pernas longas esticadas para o lado
("aranha/centauro" na câmera do jogo), mãos "laterais" em Z, ele fundido
atrás dela. Em `ride` o tronco estava supino atrás da mesa. Mãos em garra
em `ass`/`cum`/`titjob` (dedos do dict enrolados 38°/48°/32° + curl do
palco). `titjob`: mãos penduradas na cadeira. `cum`: mãos nas coxas dela.

## Correção

- `amazon`/`boner` (+90°) e `blow` (−90°): rotação rígida em torno do Y
  vertical passando pela pelve dele — pelve no mesmo ponto (erro FK
  0,00 mm), barriga continua para cima, peça × pelve dele e engajamento
  intactos, `male_shift` intacto. Eixo dele alinhado ao dela, cabeça de
  frente para ela (amazon/boner) / longe dela (blow).
- Supino compacto: joelhos dobrados, pés plantados perto da pelve
  (±0,30, 0,035, −0,52), tronco levantado +28° (blow +24°), mãos
  espalmadas no quadril dela (±0,20, 0,60, 0,03), dedos em repouso.
- `ride`: tronco levantado sentado atrás dela (+52°+38° distribuídos),
  mãos de volta ao lado das coxas dele (sem mão na nádega, decisão do
  Lucas), dedos em repouso. Pelve/peça intactas.
- `cum`: mãos nas nádegas dela (±0,14, 0,44, 0,09), dedos em repouso.
- `titjob`: mãos nos joelhos dele, dedos em repouso — cadeira sem aperto
  inicial mantida.
- `ass`: mãos espalmadas no quadril dela, dedos em repouso (garra some
  na câmera do jogo).
- `blow`: mão L na cabeça dela, R na coxa dele, joelhos dobrados.

## Residuais (lidos nas folhas, não fechados)

1. Tronco dele ainda lê como massa larga/chata sob ela em
   `boner`/`amazon`/`ride` (cabeça escondida por decisão POV + ombros
   largos + membros finos): compactou e centralizou, não virou pessoa
   legível de perfil. Próximo passo é forma/pesos do tronco dele, não
   mais IK.
2. `blow`: coxa dele atravessa o quadro na câmera do jogo e o cabelo
   dela cobre boca/peça — boca selada no ciclo não é julgável nestes
   renders (precisa close frontal dela, sem cabelo na frente).
3. `titjob`: câmera do jogo nasce dentro da cadeira (quadro marrom) —
   defeito de câmera, não da pose; julgar por três-quartos/perfil.
4. `cum`: mãos nas nádegas ok, mas perna dela ainda cruza a canela dele
   (clipping residual) e ele segue ajoelhado/curvado atrás.
5. Peça: engajamento preservado por construção (pelve imóvel); leitura
   visual da peça inserida segue fraca nas vistas largas — julgar em
   zoom posterior/frontal dedicado.

Sem prova no S25. Quota de disco do workspace estourou durante a frente
(renders refeitos após limpeza de GLBs intermediários regeneráveis).
