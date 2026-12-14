# Contrato v13 — circulo preto barriga titjob: schema estrito + snapshot da guarda (offline)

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

## decidir_v13 / validar_aplicacao_v13 (scripts/decisao_v13.py, out/decisao_v13.json)
Furo E da v12: sigma ausente/None/vazio virava o sigma do snippet em silencio
(`ap.get("sigma") or (SX, SY)`) e chaves extras eram ignoradas em todo nivel
(aplicacao.override=True com alvo.override=False, alvo.shader_override,
metricas/guarda/v30 contrabandeados decidiam igual). v13: schema exato em
metricas/guarda/trio/glb_unico/v30/aplicacao/alvo, sigma obrigatorio sem
default, aplicacao presente sempre validada.
Furo F da v12: identidade repetida/inventada — hashes iguais entre frentes e
campos (o fixture v12 usa '1'*64/'2'*64/'3'*64 p/ todas), trio hash == GLB,
conferencia 1/1 e 01/01, dir v0, glb path absoluto ou ../ — e evidencia sem
amarra a snapshot nenhum da guarda decidiam igual. v13:
`decidir_v13(m, sha_glb, sha_folha, sha_guarda)` exige
guarda_evidencia.guarda_sha256 == snapshot declarado; 9 hashes do trio +
guarda/GLB/folha/snippet todos distintos; conferencia canonica n/n com n>=2;
dir versao canonica >=1; path do GLB relativo limpo. Na grade 768 as
variantes ruins nao dispensam/doseiam/rejeitam. Grade valida = distribuicao
v12 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360}; fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 /
conferencia 2/2 inclusivas.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado; reimport/mtime; hide so
`dress_001*`+`panties_001*`, nunca `body_010*`; centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente declarado; metricas schema exato com
hide_lista+glb_sha256+folha_sha256+guarda_evidencia(guarda_sha256+trio
distinto+glb_unico)+v30_evidencia+aplicacao(sigma+alvo exato);
`decidir_v13()` num passo so; OLHAR folha; Lucas/PC/S25.
