# Contrato v17 — circulo preto barriga titjob: allowlist de nos + lista amarrada + folha v17 (offline)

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

## decidir_v17 (scripts/decisao_v17.py, out/decisao_v17.json)
Furo P da v16: denylist token exato — dressmesh/lingerie/bikini/outfit/
garment/blouse/pants/camisola/pijama e mesh/object/cube genericos visiveis
decidiam; body_010+body_010.001 (dois corpos) decidiam.
v17: allowlist nao-roupa fora do hide, haste de roupa bloqueia, desconhecido
bloqueia (fail-closed), exatamente um body_010, nenhum outro body*.
Furo Q da v16: lista de nos solta — sha do GLB certo com lista subset limpa
omitindo no real decidia. v17: `nos_lista_sha256` == sha canonico da lista.
Furo R da v16: folha v>=16 sem teto — v16 offline, v999 futura e
folha_v2_referencia.png renomeada decidiam. v17: folha exatamente v17,
basename != folha_v2_referencia.png.
Grade valida 768 = distribuicao v16 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360}; fronteiras
max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia 2/2 / hide
sufixo Blender exato / body sufixo / folha v17 / allowlist spine+breast
inclusivas; casos 19/19.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso condicoes finais com
hide/V30; fill10+flat0,5 recentrado seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; ler nomes reais dos nos do GLB unico (nos_glb_sha256 = sha lido;
nos_lista_sha256 = sha canonico da lista extraida); hide so
`dress_001*`+`panties_001*` canonicos == nos de roupa reais, todo no fora do
hide classificado nao-roupa, exatamente um `body_010*` presente nunca
oculto; centro re-medido; variantes antes/fill10/fill10+flat0,5;
frontal/zoom/perfil; V30 lado a lado ou sem equivalente declarado; folha
nova em v17/sheets/ (folha_arquivo_sha256 = sha do arquivo); metricas schema
exato + aplicacao (sigma+alvo exato, obrigatoria p/ FILL e REJEITAR);
`decidir_v17()` num passo so; OLHAR folha; Lucas/PC/S25.
