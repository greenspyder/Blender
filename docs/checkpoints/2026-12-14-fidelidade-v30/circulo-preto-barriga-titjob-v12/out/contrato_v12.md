# Contrato v12 — circulo preto barriga titjob: identidade guarda/V30 + aplicacao num passo so (offline)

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

## decidir_v12 / validar_aplicacao_v12 (scripts/decisao_v12.py, out/decisao_v12.json)
Furo C da v11: FILL saia sem centro (validar_aplicacao separado, pulavel) e
centro=remedido x=0,042=sigma_x passava — pico no flanco, mascara na linha
media 0,37. v12: FILL so com `aplicacao` validada na mesma chamada,
|x|<=0,01363 (linha media, mascara>=0,90), alvo GLB/folha/snippet amarrados,
composicao `shader_final` sem override. Piso/teto y [0,330;0,500] mantidos.
Furo D da v11: guarda_evidencia sem identidade — evidencia velha, GLB unico
!= candidato, frame_ref qualquer, V30 sem folha, glb==folha decidiam igual.
v12 exige trio com dir+hashes RELATORIO/MANIFESTO/DONE+conferencia n/n+folhas,
`glb_unico.sha256` == candidato, `v30_evidencia.folha_sha256` == folha
declarada, frame_ref `V30 f_<n>` (ausente se sem equivalente). Na grade 768
as variantes com identidade ruim nao dispensam/doseiam/rejeitam e aplicacao
ruim nunca doseia. Grade valida = distribuicao v11 {'NENHUMA_DOSE': 12, 'FILL10_FLAT05': 6, 'REJEITAR_DOSE': 6, 'BLOQUEADO_INCONSISTENTE': 384, 'BLOQUEADO_GUARDA': 360};
fronteiras max_local==0,30 / |peito|==0,5mm / |x|==0,01363 inclusivas.
Snippet `5caf288d…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
reimport/mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente declarado; metricas com
hide_lista+glb_sha256+folha_sha256+guarda_evidencia(identidade trio+glb_unico)
+v30_evidencia(folha_sha256+frame_ref)+aplicacao(alvo); `decidir_v12()` num
passo so; OLHAR folha; Lucas/PC/S25.
