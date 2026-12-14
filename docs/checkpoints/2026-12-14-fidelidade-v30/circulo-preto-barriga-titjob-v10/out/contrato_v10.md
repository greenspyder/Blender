# Contrato v10 — circulo preto barriga titjob: identidade GLB + hide normativo + centro absoluto (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze fechado RELATORIO/MANIFESTO/DONE hash integral
+ fila livre + GLB unico; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v10 / validar_aplicacao_v10 (scripts/decisao_v10.py, out/decisao_v10.json)
Furo A da v9: aplicacao so relativa — centro=remedido no apice H16
(0; 0,65; 0,093), centro (0,20; 0,415; 5,0) e dz+100mm passavam. v10: caixa
absoluta do snippet (y<=0,50 teto g0, |x|<=0,042 sigma_x, z em [0,03; 0,135])
p/ centro e remedido + elipsoide dx/dy/dz mask>=0,90; fill10/flat0,5/sigma
exatos da v9 mantidos.
Furo B da v9: bool hide solto + metrica de qualquer GLB. v10 exige
`hide_lista` normativa (dress_001* E panties_001*, nenhum body_010*/outro,
consistente com o bool) e `glb_sha256` identico ao candidato unico; na grade
768 com hide body_010 ou GLB velho (1536 variantes) nada dispensa/doseia/
rejeita — tudo BLOQUEADO. Grade valida = distribuicao v9 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360};
fronteiras max_local==0,30 / |peito|==0,5mm inclusivas preservadas.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+fila livre+GLB unico (sha declarado); reimport/
mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente; metricas com hide_lista+glb_sha256;
`decidir_v10()`; se FILL, `validar_aplicacao_v10()`; OLHAR folha; Lucas/PC/S25.
