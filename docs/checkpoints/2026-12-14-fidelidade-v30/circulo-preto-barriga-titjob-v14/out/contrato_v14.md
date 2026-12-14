# Contrato v14 — circulo preto barriga titjob: trio mais novo + origem do GLB + canonico (offline)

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

## decidir_v14 (scripts/decisao_v14.py, out/decisao_v14.json)
Furo G da v13: trio v1 fechado consistente (hashes distintos, conferencia
canonica, snapshot declarado) decidia com frentes mais novas abertas, e
glb_unico.path relativo solto/de outra frente nao provava origem. v14:
`decidir_v14(m, sha_glb, sha_folha, sha_guarda, versoes_mais_novas)` exige
trio.dir == versao mais nova declarada do snapshot e path prefixado pelo
dir corpo-unificado mais novo.
Furo H da v13: hide so prefixo ("dress_001 ", "dress_001evil",
"panties_001\n", duplicado) e frame "V30 f_0"/"f_80"/"f_0080" passavam.
v14: hide unico canonico ^(dress_001|panties_001)([._-][A-Za-z0-9]+)*$ e
frame ^V30 f_(\d3|[1-9]\d(3,))$ (padding observado f_080/f_083).
Furo I da v13: REJEITAR sem aplicacao (dose da variante nao provada
fill10+flat0,5) e px>0 com max_local==0 decidiam. v14: REJEITAR exige
aplicacao amarrada validada (NENHUMA segue sem dose); px>0+max_local==0
bloqueia inconsistente. Grade valida 768 = distribuicao v13 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360};
fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 / conferencia
2/2 inclusivas; casos 19/19.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
guarda.json do snapshot com sha declarado + versoes_mais_novas; reimport/
mtime; hide so `dress_001*`+`panties_001*` canonicos unicos, nunca
`body_010*`; centro re-medido; variantes antes/fill10/fill10+flat0,5;
frontal/zoom/perfil; V30 lado a lado ou sem equivalente declarado;
metricas schema exato com hide_lista+glb_sha256+folha_sha256+
guarda_evidencia(guarda_sha256+trio=versoes mais novas+glb_unico path com
dir de origem)+v30_evidencia(frame canonico)+aplicacao(sigma+alvo exato,
obrigatoria p/ FILL e REJEITAR); `decidir_v14()` num passo so; OLHAR
folha; Lucas/PC/S25.
