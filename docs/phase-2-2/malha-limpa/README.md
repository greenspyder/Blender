# Malha limpa v2 integrada (2026-12-15)

Lucas autorizou processar/integrar em 2026-12-15 21:38 BRT, apos julgar a
folha v2 bem melhor. Esta pasta existe para o Grok (50% do semanal) puxar a
ponta nova e trabalhar sobre a malha limpa ja no jogo, sem depender do
scratch local da Muse.

## Estado integrado

- GLB do jogo: `DynamicInteraction/game/assets/hibana.glb`
  sha256 `4cb1194ba3080a8dfdad3eecacbce284133b2aff63b703359eb90caa8b443b54`
  (11.282.916 bytes), reconstruido da fonte Blender limpa, H16/rosto/cabelo
  assentados, reparo de pesos da dobra aplicado. Detalhes em `RELATORIO.md`
  e nos relatorios de `export/`, `camada1/`, `dobra/`.
- Cinco corretivos velhos desligados em `pose_stage.gd` (marcador
  `LIMPA-OFF`): amazon buttock, buttock clothes, hair front, roundness,
  flexion. Nao religar sobre a casca limpa.
- Guarda em `_apply_wardrobe_v30`: a fonte limpa nao traz calcinha nem
  morphs de roupa; sem blendshape, nao chama `set_blend_shape_value`
  (antes: erro `p_blend_shape` por pose; depois: 0 nos logs jogo/forma).
- Prints de forma de referencia: `../reference_frames/blender_hibana/`
  (Eevee sem roupa, luz diferente do jogo, camera nao equivalente nas poses
  flexionadas). Aprendizado: `../APRENDIZADO_CASCA_VELHA.md`.

## Scripts

Proveniencia da reconstrucao (export -> camada1 -> dobra -> harness).
Alguns caminhos absolutos de scratch da maquina da Muse permanecem nos
scripts de validacao; ajustar ao reproduzir. O trabalho seguinte nao precisa
reconstruir a v2: ela ja e o GLB do jogo nesta ponta.

## Defeitos nomeados na folha integrada (8 poses, sem roupa, jogo+forma)

- base/amazon/ass/titjob: saia derretida sumiu, duas massas lisas com sulco.
- Volume ainda menor/mais magro que Blender/V30; faixa de sombreamento na
  cintura. Proxima camada medida: volume quadril/nadega.
- ride/boner: babado lateral pontudo na dobra nadega x coxa persiste
  (pesos melhoraram 588->40 degraus, imagem nao fechou; suspeito borda da
  mascara/sulco).
- blow: farpas/halo de cabelo no posterior/perfil; zpost cortado pela camera.
- cum: corpo ponte, touca de cabelo. amazon/titjob: panturrilhas palidas.
- Calcinha/morphs de roupa ausentes na fonte (frente de roupa separada).
- S25 nao provado; 0.1 aberto, julgamento de Lucas na folha.

## Proximo passo (Grok)

Volume ate os prints Blender/V30 + babado ride/boner, sobre esta malha,
sem voltar a casca velha e sem empilhar corretivo que derreta. Folha
8 poses sem roupa lado a lado com os prints, defeitos nomeados, commits
pequenos com render antes do push.
