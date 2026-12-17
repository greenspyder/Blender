# Opening loop 2e1cc60 — anus circulo rosado + desenho abrindo (Lucas, 2026-12-17)

Base: 2e1cc60. Lucas: anus ainda nao aparecia / talvez pontinho, ref
e circulo coloridinho desenhado; vagina abrindo mas desenho fechado
e abertura ao lado estranha; outline igual vagina onde interessante.

## Correcao
- Anus (pose_stage_core.gd): circulo rosado desenhado — centro
  +50 mm local acima da entrada, anel 23,0x19,6 mm local
  (~17,5x14,9 mm no palco, escala 0,76), linha 2,6 mm local
  marrom-rosada, preenchimento rosa (0,93/0,62/0,58), crescente
  inferior e interior escuro 7,2x11,6 mm local. Visivel no palco,
  na base de tras e no zoom da opening.
- Desenho abrindo junto do morph opening, na mesma entrada:
  labios separam 3,5 -> 9,0 mm local/lado, montes/arcos alargam
  +35%, interior +160% em x (+15% y), fenda +300% em x.
  Outline dos labios 0,9 -> 1,6 mm local.
- Perfil/prateleira (hibana.glb, morph opening): delta y/z do
  morph suavizado -55% com fade na pelve posterior (286 verts
  prim skin w>0,5; dz medio -12,2 -> -6,5 mm). Separacao lateral
  (x) intacta.

## Variantes renderizadas/lidas (Godot real)
- A anus maior/outline: visivel palco/base/zoom. Base da final.
- B/C/D asas rosa via alpha do patch (3 regioes): sem mudanca
  visivel — fragmentos nao sao alpha do patch nessas regioes.
  Sondas verdes: patch prim3 = asas grandes mascaradas; canal
  prim5 = so topo central. GLB restaurado dessas variantes.
- E desenho abrindo junto: entrada abre de verdade, interior
  largo escuro, labios separados. Ficou.
- F E + morph perfil suavizado: perfil mais redondo. Ficou.
- Final F + anus circulo rosado: ficou.

## Medidas/testes
- Anus palco ~17,5x14,9 mm (antes ~14,4x10,3), centro 38 mm
  acima do centro da entrada no palco.
- Abertura desenho amt=1: separacao labios 13,7 mm palco,
  interior ~31 mm palco de largura.
- PASS: internal_anatomy, teste_controles_02, blow_grossa_xray,
  male_body_toggle, v4_contact_limit, pose_registry_contract.
  Render final 0 SCRIPT ERROR. Sem prova no S25; 0.1 aberto.

## Residual honesto
- Pontas rosa do patch ao lado da entrada e bowtie abaixo na
  base continuam (alpha nao fechou); entrada ainda procedural
  no zoom maximo; outline boca/clavicula/peitos/maos nao entrou
  nesta rodada (frente blow paralela; risco de arco flutuante).
