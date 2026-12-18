# malha61 — câmera retrato ass/titjob/amazon, blush/olho/franja, entrada menor

Base: `3fd363c0` (malha60). Prints guardados pro pacote final; folha
base/final em `~/workspace/scratch/malha61-2026-12-18/folha_ref_base_final.jpg`
(opening aberta, base frontal, blow funda/rasa, mesma câmera) e
`cmpA.jpg` (ass/titjob/amazon/ride base×final).

## Giro de poses (leitura do quadro inteiro, retrato 720×1280)

Renderizadas opening/base/blow + ride/ass/titjob/amazon na base.
Defeitos nomeados: ass/titjob/amazon com o par na metade inferior e
topo vazio (câmera de paisagem no retrato do celular); ride com a
massa marrom dele cobrindo a bunda dela; base com discos de blush ao
lado da mandíbula; opening mãos pálidas de dedos longos, entrada
badge, mancha escura na coxa interna; blow franja domo em clumps,
olho semicerrado visível, blush largo.

Pesquisa: mão estilizada fecha por taper/silhueta e pesos limpos,
não curl forte (skillsync.com/birdwell/blender-character-hands;
github.com/ClonedPuppy/Blender_OpenXR_Hand_Rigging) — confirma a rota
das malha57–60 (mão plana), sem remendo novo nesta rodada.

## Variantes (Godot real, 9 vistas, mesma câmera)

- A câmera retrato ass/titjob/amazon: pull 0,70/0,76/0,76 na mesma
  linha de mira só quando aspecto < 1 (paisagem intacta). Par maior,
  cabeça inteira, topo vazio some — ganho claro. Pull ass 0,66
  cortava o pé, moderado pra 0,70.
- B bake blush/olho/franja (`BLUSH_EDGE` 0,135→0,118, `BLUSH_X`
  1,9→1,75, `BLUSH_A` 0,22→0,26, `EYE_X` 1,50→1,56, `FRINGE_DROP`
  −0,022→−0,026, `NOTCH` 0,030→0,034): disco fora da mandíbula
  menor na base, olho mais largo semicerrado, gaps da franja —
  ganho modesto e limpo.
- **C final** = A+B + entrada menor/pálida (escala do desenho
  0,76→0,70, interior 0,85/0,62/0,60→0,88/0,68/0,65): badge
  enfraquece na opening. Defaults do bake = malha61, GLB sem envs
  reproduz por md5 `12ae3c76...`. Nenhuma variante feia entrou;
  contato segue runtime, sem remendo novo de forma.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. Diff final×base >10: opening aberta 1.827 px, base
2.348 px, blow funda 6.633 px, rasa 6.579 px, ass 257.247 px,
titjob 366.917 px, amazon 278.582 px (câmera move o quadro), ride
11 px. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto

Mancha escura na coxa interna (vale de forma), mãos ainda pálidas/
fragmentadas no zoom máximo, entrada badge procedural menor, franja
domo alto, olho planar na malha, blush ainda localizado, ride com a
massa dele cobrindo a bunda dela, titjob/amazon com ele fundido.
Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem
parar. Sem prova no S25, 0.1 aberto.
