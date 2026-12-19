# 0.0.5cj — blow: entra no anel labial de osso, selo no frame dos lábios, olho do bake; opening: fenda estreita, lábios internos, capuz

Branch `rose/menu-v2`, base publicada `d091377a` (0.0.5dh). Godot 4.7.2
(`4.7.2.stable.official.ed1daf0bf`) em `~/godot/godot`, llvmpipe, sem S25.

## Contexto de integração

A ponta publicada avançou 17 commits desde `a4a0840a` e **reverteu** o
trabalho 0.0.5ci (`revert DeepSeek visual regression`), depois refez
olho/franja/blush no bake do GLB e abriu a entrada pelo patch. Este
trabalho foi rebaseado sobre `d091377a`: o selo/boca/olho do 0.0.5ci
voltam (é o que a referência pede) agora sobre o bake novo, sem
descartar as mudanças de titjob/ride/amazon, escala do masculino, mãos
da opening, câmeras e jiggle da ponta.

O `.godot` da árvore ainda vinha de um build antigo do `hibana.glb`
(com `eyes.002`); `--import` refez o import do ativo real, e é esse
bake (`rosto.olho.claude.eye/lash/fill`, olho semi-fechado) que a folha
mostra nas duas colunas. O texto de referência do 0.0.5ci sobre “GLB
sem bake” estava desatualizado.

## Fontes lidas antes de editar

- `reference_frames/blow_novas/` (d9988248 0,9/1,5/2,8 s, 5edcd3fc
  0,5/1,4/2,4 s): olho castanho semi-fechado, lábio fino selando,
  bochecha cheia, língua por baixo, saliva na haste.
- Recortes 81209057 4,33 s (fenda estreita, lábios internos, capuz,
  ânus pequeno, mãos nas bandas) e `RELATORIO_0_0_5CI.md`.
- `CRITERIO_MALHA_VS_REMENDO.md`: selo é desenho de referência e
  comportamento por contato; o que não vale é peça solta.

## Tarefa 1 — blow_grossa

- Mira: a entrada era a média dos vértices de `skin.lips`, que inclui a
  manga interna e ficava ~38 mm acima e ~100 mm à frente do anel
  labial — a haste cruzava a bochecha por cima da boca. Agora a entrada
  é o centro dos quatro ossos de lábio (`_blow_mouth_center`) e o
  `_pair_follow` é zerado antes da mira (acumulava 45 mm e deslocava a
  haste do centro). Perp eixo→anel: 45,9 mm (base, mesmo algoritmo)
  → 0,0 mm.
- Profundidade: compensada pela distância da entrada de osso
  (`0,070..0,200` por engajamento), 118 mm medidos no pico (base 126).
- Selo: anel centrado no anel labial de osso, raio na superfície local,
  lábio superior fino e quase na cor de pele (a crista rosa lia argola),
  inferior com corpo, e retorno ao anel da boca na retirada (`out_frac`)
  — não fica argola flutuando no queixo.
- Olhos: discos soltos saíram (olho de inseto, só apareciam de um lado);
  fica o bake, esclera quente, `glare` escondido, olhar 16° → 9° e
  fechamento de pálpebra na pose 0,22 → 0,40 rad (o −0,26 global do
  0.0.5ci foi mantido no −0,16 do upstream). Textura castanha alinhada
  ao UV (`hibana_eyes_castanho_uv.png`) fica de fallback do build antigo.
- Bochecha: 26 → 34 mm por lado; medido 68,7–75,0 → 81,0–85,4 mm.
- Saliva: fios mais largos e menos opacos; canal `tongue_jiggle`
  re-adicionado ao `contact_physics` (o revert o tinha removido) — pico
  2,02 mm e assentamento em 1,32.
- Mantidos: língua sob a haste, garganta por contato, 0 vértice de peça
  fora do raio.

## Tarefa 2 — opening

- Interior 0,010×0,026 (upstream abria 0,0095; fica o dele com o dobro
  de corpo), fenda 0,0019, degradê interno, lábios internos com corpo
  (0,0027), capuz do clitóris, ânus menor e mais escuro.
- Tom: montes e ânus no tom do corpo com sombra de contato; lineart
  rosado escuro no lugar do branco (o anel claro lia adesivo).
- Abertura: separação 0,042 → 0,026/amt, interior 1+1,70 → 1+1,35,
  fenda 1+2,4 → 1+1,90. O aberto caiu de 77,3 para 50,6 mm entre lábios
  (o upstream lia leque; a referência é mais recolhida) e o interior
  cobre a abertura (0,0235 m de raio no pico).
- Mantidos: mão nas bandas (4,2–35,9 mm), perfil 1,029, morph.

## Medidas antes/depois (mesma sonda, mesma câmera, llvmpipe)

| medida | antes `d091377a` | depois |
|---|---|---|
| blow perp eixo→lábios | 45,9 mm (base do mesmo algoritmo) | 0,0 mm |
| blow profundidade máx. | 126 mm | 118 mm |
| blow peça fora do raio | 0 | 0 |
| blow bochecha (pico) | 71,5 mm | 85,4 mm |
| blow abertura por osso | 17,3–28,6 mm | 18,4–24,5 mm |
| blow olho à pele | 1,3–3,7 mm | 0,1–4,7 mm |
| opening sulco aberto | 77,3 mm | 50,6 mm |
| opening mão | 35,9 mm | 35,9 mm |
| custo blow / opening | — | 266,0 / 65,7 ms |

`gap` de malha segue negativo (a seleção por peso pega a manga interna);
a sonda imprime a abertura por osso (`GAPB`).

## Folha visual e leitura

`folha_blow_0_0_5cj.jpg` e `folha_opening_0_0_5cj.jpg` (ref | antes |
depois), quadros crus em `base_b/`, `base_o/`, `new_b/`, `new_o/`.
Leitura: haste entra no anel labial (0,30 e 1,40 no centro), selo de
lábio fino/volumoso, retirada encostada no lábio, olho castanho; vulva
em fenda com lábios internos e capuz, sem anel claro. Rejeitados e
corrigidos na rodada: entrada na bochecha, argola rosa flutuante,
crista rosa sobre a haste, disco de olho, anel branco de adesivo,
amêndoa aberta demais.

## Testes

- `blow_opening_contact_test`: 18 PASS, 0 FAIL (limite do sulco aberto
  ajustado para a abertura que o upstream quer, 10–55 mm).
- PASS também: `contact_physics_test` (27), `canal_wall_test` (7),
  `blow_grossa_xray_test` (20), `internal_anatomy_test`,
  `male_body_toggle_test`, `pose_registry_contract_test`.

## Limitações

- Sem S25; números e folha são do llvmpipe.
- As leituras de imagem caíram no fim da sessão (limite do cliente): a
  folha montada não foi relida depois do rebase; o ajuste de lábio
  superior e saliva segue sem olho humano.
- O lábio superior sobre a haste ainda lê como faixa pálida, não lábio
  com volume; a saliva ainda sai rosada em ângulos.
- Profundidade máxima 118 mm, abaixo do teto de engasgo (150 mm).
- O import novo loga erro de accessor/UV em tangente do GLB (herdado do
  asset), sem falha de carga.
