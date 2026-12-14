# Contrato v11 — circulo preto barriga titjob: evidencia guarda/V30 + folha + piso y (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze fechado RELATORIO/MANIFESTO/DONE hash integral
+ folha + fila livre + GLB unico; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v11 / validar_aplicacao_v11 (scripts/decisao_v11.py, out/decisao_v11.json)
Furo A da v10: caixa absoluta so com teto — centro=remedido y=0,10 (pelve),
y=-1,0 e y=0,329 passavam. v11: caixa y em [0,330; 0,500] (cy+-0,085) p/
centro e remedido; fronteiras inclusivas; fill10/flat0,5/sigma exatos mantidos.
Furo B da v10: trio/fila/glb/hide_ok_v30_ok bools soltos + metrica sem folha —
bool True com fila ocupada, 2 GLBs, print isolado ou folha velha decidia.
v11 exige `guarda_evidencia` consistente (trio/godot_rodando_n/glbs_n),
`v30_evidencia` (lado a lado, pose titjob, equivalente+frame_ref XOR sem
equivalente declarado) e `folha_sha256` == folha declarada; na grade 768 as
3840 variantes com evidencia ruim nao dispensam/doseiam/rejeitam — tudo
BLOQUEADO. Grade valida = distribuicao v10 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360};
fronteiras max_local==0,30 / |peito|==0,5mm inclusivas preservadas.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
reimport/mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente declarado; metricas com
hide_lista+glb_sha256+folha_sha256+guarda/v30_evidencia; `decidir_v11()`;
se FILL, `validar_aplicacao_v11()`; OLHAR folha; Lucas/PC/S25.
