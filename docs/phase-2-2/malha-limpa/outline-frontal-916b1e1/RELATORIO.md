# Outline frontal + patch recolhido (Lucas, 2026-12-17)

Base: 916b1e1. Lucas: outline igual ao da vagina onde for
interessante; pontas rosa do patch e bowtie da base continuavam;
entrada ainda procedural no zoom maximo.

## Correcao
- Outline frontal desenhado (pose_stage_core.gd,
  _update_front_outline): fitas unshaded marrom-rosadas ancoradas
  nos ossos/frame do tronco e da cabeca.
  - Boca: linha dos labios 48 mm + arco inferior (fora do blow,
    onde o selo ja desenha a boca ocupada).
  - Clavicula/saboneteira: arco centro do pescoco -> ombro com
    cova no meio, z acompanhando a superficie.
  - Peitos: curva inferior desenhada (meia elipse 134x108 mm
    ancorada em breast.*.004) + contorno da areola 56x52 mm.
    Forma H16 intocada, so desenho.
  - Dedos: linha curta no dorso do primeiro segmento de cada
    dedo (separacao), dorso p/ tras nas poses de costas.
  - Clavicula/peitos so sem roupa; boca sempre.
- Patch recolhido (hibana.glb, prim patch.mesh.anatomica):
  regiao posterior-baixa encolhida p/ o centro (x -90% no peso
  maximo), subida 30 mm e recolhida 90 mm p/ dentro, peso suave
  em y (0,985) e z. 3250 verts w>0,5. Pontas rosa da opening e
  bowtie da base viram filetes finos junto da entrada.
  IMPORTANTE: editar GLB exige --import antes de renderizar;
  variantes alpha anteriores nao mudavam por cache de import.

## Variantes renderizadas/lidas (Godot real)
- A outline v1: arcos do peito na cintura (ancora breast.002
  errada), dedos em X gigante. Rejeitada.
- B ancora breast.004: peitos/clavicula leem, arco largo,
  areola enterrada, dedos riscando a coxa. Rejeitada.
- C arco menor + areola maior + dedos curtos: frontal desenhado
  igual ref. Ficou.
- D patch shrink fraco / sem reimport: sem mudanca. Rejeitada.
- E patch forte + import: bowtie/pontas filetes. Ficou.
- F patch mais forte + dedos mais curtos: final.

## Medidas/testes
- Boca 48 mm de linha; clavicula ~106 mm/lado; curva do peito
  134 mm de largura; areola 56 mm. Patch: 3250 verts w>0,5,
  deslocamento maximo 90 mm p/ dentro.
- PASS: internal_anatomy, teste_controles_02, blow_grossa_xray,
  male_body_toggle, v4_contact_limit, pose_registry_contract.
  Render final 0 SCRIPT ERROR. Sem prova no S25; 0.1 aberto.

## Residual honesto
- Pontinhos amarelos de colar na base do pescoco continuam
  (geometria/material, nao outline); clavicula no blow le como
  dois tracinhos no peito alto; entrada ainda procedural no
  zoom maximo; filete rosa fino ainda visivel junto da entrada.
