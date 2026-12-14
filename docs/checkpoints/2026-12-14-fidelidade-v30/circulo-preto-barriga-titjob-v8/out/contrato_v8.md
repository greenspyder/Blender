# Contrato v8 — circulo preto barriga titjob: decidir fail-closed (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## decidir_v8 (scripts/decisao_v8.py, out/decisao_v8.json)
Buraco provado na v7: max_local=NaN ou peito=NaN -> FILL10_FLAT05 (comparacao
com NaN e False); chave ausente -> KeyError; antes inconsistente sem re-medicao.
v8 bloqueia entrada nao-finita/ausente/nao-bool/negativa e inconsistencia
px x liso (BLOQUEADO_ENTRADA/INCONSISTENTE), preserva 6/6 casos v7 e fronteiras
inclusivas max_local==0,30 / |peito|==0,5mm (acima: REJEITAR_DOSE). Grade
exaustiva 768 combinacoes, distribuicao {'NENHUMA_DOSE': 24, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 12, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 342}, invariantes: FILL so com
guarda+hide+reaparece+max_local<=0,30+|peito|<=0,5; NENHUMA so liso 0px.
Snippet `5caf288d…` copia byte-identica, doses nascem 0; flat0,7 sem ganho.

## Orcamento de erro de centro (invertido, mask analitica)
mask>=0,90: pior direcao 13.63mm a 0.0 graus
(eixo x 13.63mm, y cima 16.23mm, y baixo 16.23mm);
mask>=0,80: pior direcao 19.84mm. Criterio <=10mm/eixo da v6/v7
fica dentro do orcamento 0,90 em qualquer direcao. Centro y +-50mm: teto do
gate 0,50/0,54 mantem mask no apice H16 (y~0,65) = 0 nos tres casos.

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; metricas finitas e consistentes; `decidir_v8()`; OLHAR folha.
