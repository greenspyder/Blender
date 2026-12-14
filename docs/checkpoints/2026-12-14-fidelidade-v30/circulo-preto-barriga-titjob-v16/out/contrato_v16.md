# Contrato v16 — circulo preto barriga titjob: nenhuma roupa fora do hide + identidade nos/folha (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL fora, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze versoes mais novas fechado
RELATORIO/MANIFESTO/DONE hash integral + folha + fila livre + GLB unico
origem + hide exato nomes reais GLB; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v16 (scripts/decisao_v16.py, out/decisao_v16.json)
Furo M da v15: hide exato ignorava o resto dos nos — dress_002, Dress_001,
skirt_001, vestido_001 ou homoglifo visiveis, e lista sem body_010* decidia.
v16: nos reais ASCII canonicos, body_010 canonico presente (nunca oculto),
token de roupa fora do hide bloqueia (roupa extra sem hide normativo).
Furo N da v15: nos_reais/folha_path soltos (nos de GLB velho, folha_path p/
outro arquivo). v16: `nos_glb_sha256` == GLB candidato e
`folha_arquivo_sha256` == folha declarada.
Furo O da v15: folha_path v15 e copia da referencia v2 renomeada decidiam.
v16: folha_path v>=16 e sha da folha != sha conhecido da folha v2.
Grade valida 768 = distribuicao v15 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v16 inclusivas; casos 19/19.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha lido);
hide so `dress_001*`+`panties_001*` canonicos == nos de roupa reais, nenhuma
roupa extra visivel, `body_010*` presente nunca oculto; centro re-medido;
variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado
ou sem equivalente declarado; folha nova em v>=16/sheets/
(folha_arquivo_sha256 = sha do arquivo); metricas schema exato + aplicacao
(sigma+alvo exato, obrigatoria p/ FILL e REJEITAR); `decidir_v16()` num
passo so; OLHAR folha; Lucas/PC/S25.
