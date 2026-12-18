# malha60 — cunha vermelha da opening morta, mãos planas, entrada estreita, franja/olho/blush

Base: `6665c421` (malha59). Prints guardados pro pacote final; folha
base/final em `~/workspace/scratch/malha60-2026-12-18/folha_ref_base_final.jpg`
(opening aberta, base frontal, blow funda/rasa, mesma câmera).

## Sondas/causas

- Cunha vermelha ao lado da entrada (residual malha59): persiste sem
  `PatchLineartEntrada` e sem nó `canal`; é a primitiva
  `canal.vaginal` do GLB (material 0,56/0,28/0,30) exposta entre as
  coxas na opening — alpha 0 só existia na base (malha57). Canal de
  contato é runtime (`canal_wall.gd` extrai a superfície); na opening
  sem peça o tubo autorado não deve ler.
- Mancha escura da coxa: `THIGH_LIFT` (COLOR_0 >1 multiplicando o
  albedo, forum.godotengine.org vertex color use as albedo) deu diff
  0 px — COLOR_0 >1 é clampado no import. Env fica experimental
  default off com o motivo; mancha segue vale de forma residual.

## Variantes (Godot real, opening t0/t2,0 + base + blow funda/rasa)

- A `canal.vaginal` alpha 0 também na opening + ânus menor/pálido:
  cunha vermelha sumiu, alvo enfraqueceu — ganho claro.
- B mãos planas (curl 0,04/0,05/0,03, escala 1,08→1,02) + entrada
  estreita (monte 10,5→9,5 mm, interior 5,5→4,8 mm): menos garra,
  badge menor — ganho modesto e limpo.
- C franja borda sobe/gaps (DROP −0,022, NOTCH 0,030) + olho maior
  (EYE_Y 1,68) + blush mais largo/macio (X1,9/A0,22): olho
  semicerrado mais visível, blush rosa largo — ganho modesto.
- **F final** = A+B+C, defaults do bake = malha60, GLB sem envs
  reproduz por md5 `7061c0ba...`. Nenhuma variante feia entrou.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. Diff final×base >10: opening fechada 9.142 px, aberta
9.034 px, base 1.337 px, blow funda 7.321 px, rasa 7.294 px.
PASS: `blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`. 0 `SCRIPT ERROR` no render final.

## Residual honesto

Mancha escura na coxa interna (vale de forma; COLOR_0>1 clampado),
mãos ainda pálidas/fragmentadas no zoom máximo, entrada badge
procedural menor, franja domo alto, olho planar na malha, blush
ainda localizado. Diferença ref×jogo ainda reconhecível — cadeia da
noite segue sem parar. Sem prova no S25, 0.1 aberto.
