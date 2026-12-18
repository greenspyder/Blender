# malha81 — titjob oclusao (camera frontal), franja fecha escalpo

Base: `0bcc10c5` (malha80). Retrato 720x1280, Godot real, folha
base/final lida inteira (titjob/blow funda/amazon/ride).

## Pesquisa

Staging de dois personagens = zonas de tela/silhuetas distintas, limite
de oclusao e negative space; forma secundaria nao cobre zona primaria
(rosto/seios) — magicboat.net, bouncingballacademy.net. Franja em
clumps desiguais com gaps sobre os olhos mantem a expressao e a raiz
fica escondida sob clumps sobrepostos — cv.cm/en/reference/m-bangs.
Encenacao/forma assada, sem remendo novo; contato segue runtime, sem
aperto inicial na titjob.

## Variantes (renderizadas/lidas no Godot real)

- A bake: franja fecha as falhas palidas de escalpo no topo que a
  malha80 abriu ao baixar demais (`FRINGE_H` 0,052->0,056,
  `LAYER_HM` 2,50->2,70, `NOTCH` 0,007->0,009), olho um passo a
  frente (`EYE_Y` 1,13), blush `EDGE` 0,050/`CURVE` 0,130. Faixa
  palida no topo quase some, olho semicerrado visivel — ganho claro.
- B A + runtime: titjob tronco dela inclina 0,16->0,19x3, corpo dele
  afasta +0,14/+0,11 (peca fixa na mira, cadeira acompanha), perna
  dele yaw +-0,52/canela -0,44; amazon curl 2,50/2,65/2,35. Rosto/
  olho dela mais legiveis — ganho modesto e limpo.
- C B + camera titjob frontal (-1,62/1,66/1,58, mira 1,08): rosto
  dela frontal com os dois olhos, seios frontais e a ponta rosa da
  peca legivel entre eles, mesa menos dominante — ganho claro.
- D final = C. Nenhuma variante feia/engracada entrou.

## Refatoracao/documentacao

Defaults do `bake_rosto_glb.py` = malha81; GLB sem envs reproduz o
final por md5 `59af246c...`. Quota de disco estourou no bake —
limpei GLBs candidatos regeneraveis e worktrees velhas nao-ponta,
folhas/relatorios preservados. Renders/variantes/folha em
`~/workspace/scratch/malha81-2026-12-18/`
(`base_0bcc10c5`, `candA_bake`, `candB_runtime`, `candC_camera`,
`candD_final`, `cmpA/B/C`, `pos_push`, folha).

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6;
ride 92,4-92,5 mm / lateral 9,4 mm inalteradas. Diff final x base
>10: titjob 246.188 px (posicao/camera), blow funda 11.624 / rasa
13.305, amazon 11.677, ride 296, base 842, opening 0.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto

Titjob peca entre os seios le a ponta, mas o tronco/perna dele ainda
fecham o centro; amazon indicador ainda apontando (curl saturou) e
massa dele embaixo; ride ele sem rosto/braco legivel, peca nao le no
contato e resta oval tenue de blush; franja domo alto com crescente
palido pequeno no topo, olho desenho planar na malha, blush
localizado, mancha da coxa na opening. Diferenca ref x jogo ainda
reconhecivel — cadeia da noite segue sem parar, proximo agente na
oclusao central da titjob (tronco/perna dele x peca) por rota nova
ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
