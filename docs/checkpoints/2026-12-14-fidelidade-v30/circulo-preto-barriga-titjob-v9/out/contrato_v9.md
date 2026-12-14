# Contrato v9 — circulo preto barriga titjob: dispensa exige hide/V30 + aplicacao travada (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## decidir_v9 (scripts/decisao_v9.py, out/decisao_v9.json)
Furo provado na v8: NENHUMA_DOSE saia antes de conferir hide/V30 — 12 dos
24 NENHUMA_DOSE da grade 768 sem hide conferido; 'antes liso' sem
hide dress_001*+panties_001*/body_010* e folha V30 nao dispensa nada. v9 confere
hide/V30 antes de dispensa e dose; grade 768 distribuicao {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360};
invariante nova: NENHUMA so com trio+fila+GLB+hide+liso 0px. Casos v8 e
fronteiras inclusivas max_local==0,30 / |peito|==0,5mm preservados.
validar_aplicacao_v9 trava o que a v8 nao validava: fill==0,010m e flat==0,5
exatos (flat0,7/fill20/NaN rejeitados), sigma do snippet, centro na elipse
mask>=0,90 da v8 ((dx/13,63mm)^2+(dy/16,23mm)^2<=1 do centro re-medido),
gate sem alcancar apice H16. Snippet `5caf288d…` copia byte-identica,
defaults parseados fill/flat=0, centro/sigma conferem; doses nascem 0.

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; metricas finitas e consistentes; `decidir_v9()`; se FILL,
`validar_aplicacao_v9()`; OLHAR folha; Lucas/PC/S25.
