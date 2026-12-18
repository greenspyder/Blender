# malha34 — remendo do rosto vira malha GLB + mandíbula estreita

Lucas 2026-12-17: "passar tudo remendo pra malha: olho franja mecha
blush nariz lábio forma GLB/textura bake, física contato fica runtime"
+ critério malha×remendo (`CRITERIO_MALHA_VS_REMENDO.md`, 92ee802e).

## O que era remendo e virou malha (hibana.glb)

- **Olho/sobrancelha/nariz desenhados** (`_build_face_draw`, só
  blow_grossa, ancorados em osso por frame): geometria exportada
  posada na funda, convertida p/ repouso
  (`rest = IBM^-1 * inv(head_global) * posed`, joint DEF-spine.006)
  e assada como primitivas skinned no `head.002`, materiais
  `rosto.*` unlit. Runtime removido (~450 linhas).
- **Franja/mechas** (folha gerada em `_shape_blow_hair_front`):
  fórmulas portadas p/ `bake_rosto_glb.py`, primitivas no
  `hair.front.004`; fonte colapsada no GLB (era colapso runtime).
  Franja recalibrada: largura 117→110 mm, borda +14 mm (sobrancelha
  visível), mechas cx 118→109 mm.
- **Blush** (elipsoides shader seguindo selo): simetrizado, achatado
  contra a bochecha, primitivas transparentes com alpha por vértice.
- **Cartas oculares** (eyes/eye.white/eyelashes/skin.face.002/glare):
  removidas do GLB (era remoção runtime só no blow).
- **Cabelo preto**: baseColorFactor do GLB (era override só-blow;
  base lia lilás/ciano da fonte). Lábio: cor no material GLB.
- **Mandíbula/bochecha estreitas na fonte**: x por faixa de altura
  (A=0,13: mandíbula −13%, bochecha −11%, têmpora −7%, topo −4%),
  cabeça + cabelo trás (×0,75) + remendos assados na mesma faixa.
  Cabeça 255→~228 mm na mandíbula.

## Fica runtime (contato, não remendo)

LipRing/selo, língua, saliva, SuckMark, garganta/canal abraçando a
peça, bochecha acompanhando a boca (campo), hair_back bob só no blow,
lineart frontal (boca/clavícula/peito/choker desenhados).

## Variantes renderizadas/lidas (Godot real, zoom rosto funda+rasa)

- A=0,10: blush bola assimétrico, cabelo roxo (fator linear), socket
  placa — corrigidos (simetria, disco achatado, fator linear baixo).
- B=0,16: estreito demais, blush fraco — rejeitada.
- C=0,13 + franja +8 mm: sobrancelha ainda escondida.
- D=0,13 + franja +14 mm + socket menor: **final** — mandíbula
  afunila, olho castanho semicerrado, sobrancelha visível, blush
  rosa nas duas bochechas, franja reta baixa preta.
- E: franja cinza chapada (albedo alto) — rejeitada, revertida p/ D.

## Medidas/testes

Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. 0 SCRIPT ERROR.

## Residual honesto

Franja ainda domo liso (relevo de mecha por vértice lê pouco no
escuro), cunha preta sob o olho, socket ainda lê banda pálida,
cabelo trás longo roxo-escuro fora do blow (bob é só pose),
base frontal com blush em mancha e boca linha branca (lineart
runtime), olho desenho planar agora na malha. Diferença ref×jogo
ainda reconhecível. Sem prova no S25; 0.1 aberto.
