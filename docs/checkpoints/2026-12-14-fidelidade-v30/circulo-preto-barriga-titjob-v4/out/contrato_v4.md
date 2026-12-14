# Contrato v4 — circulo preto barriga titjob: recentrar mask base final (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2.
Guarda sem polling: so re-medir/renderizar com trio unificado/barriga/squeeze
fechado por hash + fila Godot livre + GLB final unico (out/guarda.json).

## O que a v4 acrescenta a v3
- Orcamento de tolerancia: sem recentrar, mask no dent cai a 0,8 com ~20mm
  (x) / ~24mm (y), a 0,5 com 35/42mm, a 0,37 com 42/50mm (out/recentrar_mask.json).
- Snippet `out/navel_mask_uniforms.gdshaderinc`: centro/sigma por uniform,
  gate superior relativo ao centro com teto absoluto 0,50/0,54 (H16 disp 0
  mesmo recentrado), p/ compor dentro do shader final — nao override.
- Criterio de aceite: centro re-medido com erro <=10mm/eixo (mask>=0,908);
  deslocamento <=10mm mantem centro v2; cy>0,455 re-audita squeeze junto.

## Gatilho e re-medicao (inalterados da v3, contrato 8a36d00e)
Trio fechado por hash + fila livre + GLB unico; reimport/mtime; hide
`dress_001*`+`panties_001*` nunca `body_010*` normativo (DIAG rotulado);
centro posado re-medido por skinning CPU + ancora triangulo/baricentricas;
variantes antes/antes_material/fill10/fill10+flat0,5; frontal/zoom/perfil
com V30 mesma pose ou sem equivalente; max_local gate 0,30; peito disp ~0;
OLHAR a folha (etapa manual).

## Decisao (Lucas, nao presumida)
Antes 0px e barriga lisa => nenhuma dose. Circulo reaparece medido =>
fill10+flat0,5 recentrado, composto no shader final. flat0,7 sem ganho;
patch barriga = decisao das donas.
