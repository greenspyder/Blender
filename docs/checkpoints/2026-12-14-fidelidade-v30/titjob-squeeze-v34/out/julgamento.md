# Julgamento v34 (offline, SEM render)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda v32 exit 2 no inicio (9 Godot) e apos o trabalho offline (10 Godot):
trio bracos v7/maos v16/unificado v11 sem RELATORIO/DONE/MANIFESTO.
**Nao houve compilacao, render, folha nem julgamento visual** — etapa manual
declarada e marcada so sobre metricas/contrato olhados. Print isolado nao
basta e nenhum foi produzido.

Olhado: out/metricas_v34.json (espelho CPU original vs blend), contrato_v34.json,
hashes da base v33 (manifesto 12/12). Original reproduz a v33 exato
(max 22,557mm, Jacobiano 0,4006). Blend smoothstep(x) zera o salto x=0
(1,1731mm -> ~0,0003mm em eps=1e-6, dose1) em todas as h; desvio vs original
minimo em h=5-10mm (0,5866mm = metade do salto, em x=0) e cresce com h
(45mm: 1,0629mm); Jacobiano max inalterado 0,4006; apices H16 intactos
(desvio 0,0); dose0 identidade e linearidade exatas. Candidatas p/ render:
h=10mm e h=20mm — largura NAO decidida no CPU. Lucas/PC/S25 portao final.
