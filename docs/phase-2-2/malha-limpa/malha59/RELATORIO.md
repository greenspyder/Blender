# malha59 — mãos opening suaves, entrada pálida, olho/franja/blush; mancha da coxa sondada

Base: `80562386` (malha58). Prints guardados pro pacote final (ordem de
Lucas); folha ref/base/final em
`~/workspace/scratch/malha59-2026-12-18/folha_ref_base_final.jpg`
(ref `folha_opening` b1/81 × base × final; opening aberta, base
frontal, blow funda/rasa, mesma câmera).

## Pesquisa

Corrective morph: normal do morph precisa acompanhar a forma; delta
sem forma correspondente vira shading errado (interactiveprimer.com/
concepts/computer-science/computer-animation/rigging/blend-shapes-and-
morph-targets; renderfabrik.com/glossario/blend-shapes-how-they-work).
Smooth skinning: pesos suaves entre ossos leem melhor que curl forte
na junta (cosmiclearn.com/godot/skeleton-skeletal-anim.php).

## Sondas/causas medidas (mancha escura coxa interna opening)

- Presente em t0 e t2,0; persiste com dose do campo do sulco = 0,
  sem `Outline` (222 px), sem `RealtimeLineart`, cor de vértice
  forçada branca no sulco, e some só sem `body_011`: é a pele.
- `COLOR_0` da coxa ~branco (VEC3 empacotado, accessor VEC4), pele
  sem textura, palco sem shadow: não é cor/textura/sombra.
- Delta de normal do morph opening é só-X (parede do sulco) com
  cauda até y=0,79: fade abaixo da dobra (A, e A2 forte y0,86–0,98)
  não moveu a mancha — não é o morph.
- Blend da normal base p/ posterior na dobra (C/C2 extrema/C3 sem
  gate de z) também não moveu: não é a normal base na faixa medida.
- Laplaciano de posições na dobra (C4) criou losangos brancos pela
  coxa e a mancha ficou — **rejeitada, cuidado com o feio**.
- Conclusão honesta: vale de forma da dobra coxa/nádega no shading
  do palco; residual nomeado. Envs experimentais `THIGH_NZ`/
  `THIGH_POS` ficam no bake default off com o motivo registrado.
- Mãos: boas e planas no t0, fragmentavam no aberto — era o
  puxão/curl da animação, não a forma da mão.

## Variantes (Godot real, opening t0/t2,0 + base + blow funda/rasa)

- A fade do delta de normal do morph abaixo da dobra (y0,80–0,90):
  sulco mais suave, sem dano; corrective mantido.
- B mãos suaves (puxão mão −0,18→−0,10, antebraço 0,18→0,12, curl
  0,13/0,15/0,10→0,07/0,08/0,05, polegar 0,30→0,18): dedos
  agrupados descendo sobre a banda no aberto, menos garra/caco —
  ganho claro (diff opening aberta 24.888 px, t0 0 px).
- C/C2/C3 normal da coxa: mancha igual — rejeitadas como conserto.
- C4 laplaciano de posição: losangos brancos — rejeitada.
- D entrada mais estreita/pálida (monte 11,5→10,5 mm, interior
  6,2→5,5 mm, lineart pálida) + olho maior (EYE_Y 1,62, íris 1,36)
  + franja borda sobe/gaps (DROP −0,016, NOTCH 0,026) + blush mais
  largo/macio (X1,75/A0,24): badge enfraquece, olho semicerrado
  mais visível, blush rosa largo — ganho modesto e limpo.
- **F final** = A + B + D. Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação

Defaults do `bake_rosto_glb.py` = malha59; base malha58 reproduzida
por md5 (`e422a594...`) antes de mexer e GLB final sem envs reproduz
por md5 `81e54b22...`.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. Diff final×base >10: opening fechada 301 px, aberta
31.064 px, base 1.878 px, blow funda 7.730 px, rasa 7.726 px.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR` no
render final.

## Residual honesto

Mancha escura na coxa interna (vale de forma da dobra — sondas
acima), mãos ainda pálidas/fragmentadas no zoom máximo, entrada
ainda badge procedural menor, cunha vermelha ao lado da entrada,
franja domo alto, olho planar na malha, blush ainda localizado.
Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem
parar. Sem prova no S25, 0.1 aberto.
