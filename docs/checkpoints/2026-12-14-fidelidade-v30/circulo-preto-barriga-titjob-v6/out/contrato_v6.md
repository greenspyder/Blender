# Contrato v6 — circulo preto barriga titjob: sensibilidade + preflight (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado por hash + fila livre + GLB unico; senao
offline declarar sem render.

## Sensibilidade (out/sensibilidade.json, snippet `5caf288d…` doses 0)
Grade erro centro: dx10+dy10mm mask=0.9078, dx20 mask=0.7971,
dy20 mask=0.8521; raio util x mask>=0,908 = 13.05mm,
mask>=0,8 = 19.84mm (tolerancia ~20mm v4/v5 confirmada em grade).
Gate 0,50/0,54: mask apice H16 y~0,65 = 0 (peito disp ~0 analitico).
Ancora triangulo+baricentricas, erro RSS 5,1/pior 10mm (v5) dentro do criterio.

## Preflight base final (executavel, no JSON)
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; `max_local` 0,30; peito disp ~0; OLHAR folha.

## Decisao (Lucas, nao presumida)
Antes 0px e barriga lisa => nenhuma dose. Reaparece medido => fill10+flat0,5
recentrado, composto DENTRO do shader final squeeze (nunca override).
flat0,7 sem ganho; patch barriga = decisao das donas.
