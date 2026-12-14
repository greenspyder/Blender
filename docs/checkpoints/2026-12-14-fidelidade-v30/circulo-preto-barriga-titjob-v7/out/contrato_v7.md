# Contrato v7 — circulo preto barriga titjob: decisao executavel (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## Decisao executavel (scripts/decisao.py, out/decisao.json)
`decidir(metricas)` testado 6/6 casos sinteticos:
liso 0px -> NENHUMA_DOSE; reaparece medido -> FILL10_FLAT05 (recentrado,
composto DENTRO do shader final, nunca override); max_local>0,30 ou peito
disp>0,5mm -> REJEITAR_DOSE; guarda/hide/V30 nao conferidos -> BLOQUEADO.
Snippet `5caf288d…` copia byte-identica, doses nascem 0; flat0,7 sem ganho.

## Robustez deterministica (grade 1mm)
Erro centro disco10mm: mask min 0.9449, mediana 0.9763,
frac>=0,9 1.0; quadrado10mm/eixo min 0.9078
(=dx10+dy10 v6 0,9078); disco20mm min 0.7971.
Pegada mask>=0,8: raio x 19.84mm / y 23.62mm;
area ponderada 6581.8mm2. Gate 0,50/0,54:
mask y=0,54 0.0, apice H16 y~0,65 = 0 (peito disp ~0).

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; `max_local` 0,30; peito disp ~0; `decidir()`; OLHAR folha.
