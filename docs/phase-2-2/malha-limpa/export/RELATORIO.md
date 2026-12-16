# Export limpo v0 Hibana — 2026-12-15

Scratch apenas. Nada commitado/empurrado, nenhum Godot rodado.
Fonte `hibana_base.blend` somente leitura, sha conferido antes/depois:
`7ae57bdd61579862cd0f38699d1f31a25f70d48f3c721ed3c7b087955ffb99aa`.
Blender local 4.0.2.

## Entrega

- `hibana_limpa.glb` — 8.896.256 bytes,
  sha256 `65dcf9e8287e6d86d6880f2a606246b200791c5c5a0ee6c841bfe08e486cb93e`
  (determinístico: duas execuções, mesmo sha).
- `export_limpo.py` — reproduzível:
  `blender -b hibana_base.blend --python export_limpo.py -- --out hibana_limpa.glb --reference <hibana.glb atual sha 799d8380…> --validacao validacao_export.json`
- `validar.py` + `validacao_export.json` — validação independente (parse
  Python dos dois GLBs).

## O que é limpo / o que é herdado

- **Malha, pesos, materiais: fonte pura.** Sem `COLOR_0`, sem corretivos,
  sem patch H16, sem esculturas da era patch. Objetos (coleção
  `chars/hibana`): `body.006/009/010/011`, `dress.001`,
  `hair.front.004/005`, `head.002/003` — mesmos nomes de nó do GLB atual.
  Fora, como no GLB atual: `decal.001`, `dress` (oculto),
  `hair.front.002` (vazio), widgets, outros personagens.
- **Forma autorada por objeto (medida, não chutada):** posições reais dos
  vértices do GLB atual mostram `body.010/011` + `dress.001` avaliados em
  `pose_position=REST`, e `body.006/009` + cabelo frontal + `head.002/003`
  avaliados na pose `kat.001` frame 2. Faz sentido na fonte: proporções de
  cabeça/cabelo vivem na pose (escala do osso `head` ≈1,9 + Lattice; em
  REST a cabeça tem metade da largura, x±0,074 contra ±0,128) e
  sapatos/colarinha só encaixam na pose. Reproduzido exatamente assim.
  Modificadores de viewport aplicados (Mirror, Subdiv nível viewport —
  cabelo nível 2, não o 3 de render; tris conferem —, Lattice, Solidify);
  `show_viewport=False` fora (Smooth/Mask/subdiv extra do dress).
- **Juntas/rest: herdados do GLB atual, validados contra a fonte.** As 927
  juntas do GLB atual estão na pose `kat.001` frame 2 (posições conferem
  <1e-6 m contra `rig.002` da fonte; hierarquia = pais dos ossos;
  conjunto = 927 ossos). Os dicts de pose assumem esse rest. Reconstruir a
  conversão do exportador histórico por decomposição difere até 9,9° nos
  helpers com shear (`DEF/ORG-pelvis`, `breast.*`, escala não-uniforme dos
  pais), então nome/ordem/hierarquia/TRS/inverse-binds foram herdados do
  GLB de referência e conferidos no script. Sem `--reference` o script usa
  decomposição da pose (desvio registrado). Escala de junta `[1,1,1]` em
  927/927; IBM×global = I (erro máx 1,0e-7). Ordem dos nós difere do GLB
  atual (juntas 0–926 na ordem da skin, meshes depois, `ArmatureHibana`
  por último); nomes e ordem das juntas idênticos.
- **Pesos:** grupos da fonte que são ossos, top-4 renormalizados (grupos
  não-osso `1`, `butt.l`, `flat` etc. descartados, como no exportador).
  Cabelo frontal não tem peso do `rig.002` (rig próprio `hair_rig.001`,
  fora das 927): pesos transferidos do vértice mais próximo da `head.002`
  avaliada — mesmo regime `DEF-spine.005/.006` do GLB atual.
- **Materiais:** bake de textura inviável (ShaderToRGB é Eevee, que não
  baka; Cycles não suporta; UVs fora de [0,1] e degeneradas no cabelo;
  `eye.webp` vazia). Cor plana medida do primeiro nó RGB de cada material
  usado — idêntica ao `baseColorFactor` do GLB atual em 18/23; exceções:
  `skin.nipple.005` volta à cor da fonte (0,884/0,550/0,616 contra
  0,86/0,30/0,40 do patch H16) e os 4 materiais que no GLB atual têm
  textura de rosto (`eye.white.002`, `eyelashes.002`, `skin.face.002`,
  `eyes.002`) vão planos (íris 0,105/0,363/0,444; cílios quase pretos;
  branco do olho; pele). Olhos/cílios/boca/dentes/língua/lábios são prims
  próprias conferidas; desenho da íris/blush não existe nesta v0 — é a
  camada rosto seguinte. Roughness 0,72, metallic 0, doubleSided,
  specular 0,8 como no GLB atual. 0 imagens, 0 animações, 0 morphs.

## Validação contra o GLB atual (`799d8380…`)

- Juntas: 927, nomes+ordem iguais, globais idênticas (diff 0,0).
- Tris por mesh idênticos, exceto `body.011`: 52.604 contra 53.369
  (diferença = patch H16 + bico autorado que saíram).
- AABB idêntica (diff 0,0000) em `body.006/009`, cabelo frontal,
  `head.002/003`. Difere onde a era patch esculpiu: profundidade de
  `body.011` z −0,117…0,158 (atual −0,161…0,228), `body.010` z mín −0,203
  (atual −0,236), `dress.001` x±0,205/z mín −0,158 (atual ±0,213/−0,225).
  Altura da pele 1,562 m, largura x±0,6157 — iguais.
- Vértices por prim próximos (split de normais/UV difere <4%; cílios
  2.496 contra 1.544). Soma de pesos = 1 (erro <1,2e-7), normais unitárias.
- Achado: min/max dos accessors do GLB atual estão obsoletos (edições por
  script não atualizaram); posições reais foram a referência.

## Ausente na fonte base (não inventado, não copiado do GLB velho)

- `hair.back.001` e `panties.001` não existem em `hibana_base.blend`
  (criados depois, na era patch; `hair.back` é cópia transformada do
  `hair.front.004`). Folha base vai mostrar cabelo só na frente e sem
  calcinha — decisão da camada seguinte do pai.
- Morphs de roupa (`body.010` ×1, `panties` ×4 no GLB atual): fonte não
  tem shape keys.
- Forma H16 dos seios e cor do bico do patch: fora desta v0 por desenho.
