# malha58 — mãos/entrada opening, blush curvo, franja/olho, umbigo fenda

Base: `c1375baf` (malha57). Prints guardados pro pacote final (ordem de
Lucas); folha ref/base/final em
`~/workspace/scratch/malha58-2026-12-18/folha_ref_base_final.jpg`
(ref `folha_opening` b1/81 × base × final; opening aberta, base frontal,
blow funda, mesma câmera).

## Pesquisa

Skinning de mão/dedo: LBS perde volume na junta; pesos limpos com queda
em 2–3 loops, sem influências distantes, leem melhor que curl forte
(eshraqism.com/blog/fix-collapsing-joints-with-corrective-bones-in-rigify;
jessyleite.dev/posts/blender-candy-wrap-twist-deformation). Morph glTF:
deltas de posição/normal — normal do morph precisa acompanhar a forma
(pub.dev/documentation/flutter3d/0.8.3/flutter3d/MorphTarget-class.html).

## Sondas/causas medidas

- Blush: primitiva plana em z=0,168 com X2,6 chegava a |x|=147 mm, além
  da mandíbula estreitada — disco escuro flutuando ao lado do rosto na
  base e círculo enorme na blow. Forma da fonte, não alpha.
- Umbigo: retângulo de 8 vértices, 19×32 mm, material escuro — badge
  cinza na base. Fonte.
- Mancha escura na coxa interna: persiste sem `PatchLineartEntrada`
  (3.523 px opening), sem `Outline` (222 px), sem dress/body_010 (0 px);
  palco sem shadow; `COLOR_0` da coxa ~branco. É shading da dobra/
  geometria. Suavizar normal da fonte (0,35 e 0,70) e o campo do sulco
  quase não moveram a mancha (diff opening 93 px na variante B) —
  residual nomeado, próxima rota é forma da dobra/morph.
- Mãos: escala 1,16 + leque lia garra longa; assento muito lateral
  (variante C) afundou a palma e deixou dedos em cacos — rejeitada.

## Variantes (Godot real, opening t0/t2,0 + base + blow funda/rasa)

- B fonte: blush X1,55/Y1,25/A0,27/POW1,05 + curva p/ trás nas bordas +
  fade lateral |x|>135 mm; franja borda sobe (DROP −0,011, TIP 0,006,
  NOTCH 0,022); umbigo encolhido p/ fenda e clareado; normal da coxa e
  pesos da mão suavizados na topologia. Discos de blush fora da bochecha
  somem na base, olho mais visível sob a franja, umbigo menor — ganho
  claro. Opening quase igual (93 px): mancha/mão não eram só fonte.
- C combo forte (mão 1,04, assento x0,138/wrap 0,092, entrada estreita):
  entrada exposta, mas palma esquerda afundou e dedos viraram cacos
  brancos — **rejeitada, cuidado com o feio**.
- D mãos moderadas (escala 1,08, adução maior, curl 0,13/0,15/0,10,
  assento x0,132/wrap 0,084) + entrada gota estreita/alta (monte
  11,5×34 mm, interior 6,2×24 mm, lineart fina) + ânus menor/pálido sem
  alvo + abertura menor: mãos agrupadas sobre as bandas sem cobrir a
  entrada, badge/alvo enfraquecem — ganho claro.
- E sombra de contato 0,13→0,03: mancha da coxa igual, pressão da mão
  some — rejeitada; final fica 0,08.
- **F final** = B + D + normal da coxa 0,70/máscara larga + contato 0,08
  + dobra do sulco mais suave na opening.

## Refatoração/documentação

Defaults do `bake_rosto_glb.py` = malha58 (blush curvo/fade, franja,
umbigo, `THIGH_NORM`/`HAND_WSMOOTH`); base malha57 reproduzida por md5
antes de mexer e GLB final sem envs reproduz por md5 `e422a594...`.

## Medidas/testes

Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. Diff final×base >10: opening fechada 31.339 px, aberta
26.403 px, base 10.001 px, blow funda 18.109 px, rasa 19.229 px.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto

Mãos ainda pálidas/fragmentadas no zoom (forma/skinning), entrada ainda
badge procedural menor, mancha escura na coxa interna (dobra/geometria),
blush ainda localizado, franja domo alto, olho planar na malha. Diferença
ref×jogo ainda reconhecível — cadeia da noite segue sem parar. Sem prova
no S25, 0.1 aberto.
