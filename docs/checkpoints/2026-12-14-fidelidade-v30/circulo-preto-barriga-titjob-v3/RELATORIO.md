# Círculo preto barriga titjob v3 — guarda das condições finais: trio aberto, contrato offline + auditoria flat0,5 (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v3-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapa manual de julgamento visual; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v2 reconferida por hash: RELATORIO `02f8be35…`, folha `b3b32257…`, métricas `44f0273f…`, MANIFESTO `6d197c7f…` 101/101, checkpoint `1339f661…`, DONE `058280b9…` — todos ok.

Trio final **não fechado**: corpo-unificado-v11, barriga-umbigo-v9 e titjob-squeeze-v33 sem RELATORIO, sem folha em `sheets/`, sem MANIFESTO e sem DONE (squeeze v32 tem RELATORIO_V32/MANIFESTO_V32/DONE mas sem folha e não é a final — v33 viva). Fila Godot ocupada na guarda (19 processos Godot `--script` em `/proc`, várias frentes). Logo: nenhum GLB empilhado, nenhuma re-medição/render nesta v3; entrega é contrato offline + auditoria, como manda a tarefa.

## Auditoria da receita flat0,5 (out/auditoria_flat05.json)

Receita: fill10+flat0,5 (`navel_fill=0,010 m`, `navel_flat=0,5`, só `body_011*`, centro posado (0; 0,415; 0,093), sigma x42/y50 mm, gate z 30–70 mm e y<0,50–0,54; shader `8be03a82…`, squeeze v33 `d9a60262…`).

- **Peito/H16 disp 0 analítico:** mask nos ápices H16 (y≈0,65) = 0 (gate fecha em 0,54); confere metade superior `max_local` 0,0002 medido na v2. Não itera o H16.
- **Squeeze não alcança o umbigo:** em y0,415, extra_gate=0, strip_ao=0, indent_mask_y=0 (gate inferior ápice−0,22=0,428). Sobreposição real só em y0,50–0,54, onde mask navel ≤0,056 (flat blend ≤0,028, fill ≤0,56 mm): interação desprezível. Mas compor os dois campos num material só continua por fazer/provar na base final.
- **Risco principal não é a dose, é o centro fixo posado:** deslocar a superfície 42 mm em x ou 50 mm em y derruba a mask a 0,37 — receita vira no-op silencioso ou achata fora do dent. Re-medir o centro posado na base final é pré-requisito do contrato.
- **Custo de material > custo da dose:** o shader substitui o material inteiro de `body_011*`; antes_material vs antes `max_local` 0,062 na v2 contra 0,019 da receita. Na base final, compor dentro do shader final (squeeze), não override paralelo.
- Medido v2 fill10+flat0,5: 0 px escuros no zoom (antes também 0, vs 6438 no cage v1), `max_local` barriga 0,0185 / frontal 0,0119 / perfil 0,001, gate 0,30. Causa v2 mantida: unificado preencheu a barriga (z 89,3→100,1 mm, normal 16,4/27,6°→7,0/11,3°).

**Veredito:** flat0,5 é seguro como seguro (gate, peito disp 0, `max_local` 0,019≪0,30) e não é dose indicada na base atual — só aplicar se o círculo reaparecer medido nas condições finais; senão nenhuma dose. flat0,7 sem ganho; patch barriga v9 segue decisão das donas.

## Folha olhada e contrato

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

Contrato de re-medição final em `out/contrato_remedicao_final.md`: gatilho = trio unificado/barriga/squeeze fechado por hash + fila livre + GLB final único por sha256; reimport/mtime, hide `dress_001*`+`panties_001*` nunca `body_010*` normativo (DIAG rotulado), centro posado re-medido, variantes antes/antes_material/fill10/fill10+flat0,5, frontal/zoom/perfil com V30 mesma pose ou sem equivalente, `max_local`, peito disp ~0, olhar antes de afirmar.

## Hashes

`BRIEF.json` `1cabe3d936847147dd2fa7b6ffcff90ff529f94847c48998cdf42ce60ed833ef`; `front.json` `15dac47a45c46db8615f01f837bf948eb7d0619ad809bb9da7a0a568d8693717`; `out/guarda.json` `7b6a8d9b7780693fbb65b365ff898c6c6d84e729858e1f44a03cc0b7c5d1de33`; `out/auditoria_flat05.json` `088a9daf04531167352633a8597bddd62ca75339e9f53aa9a67ba192514bd5db`; `out/contrato_remedicao_final.md` `8a36d00e2ff7339763e486248f2c1d3a04563fae46525aac6a42659a108191f7`; `out/julgamento.md` `1f95f963b92fe22a47f8fa36ee2c02baed5fa71ce33871b23f43b453eacaaa85`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido em condições finais (trio aberto); auditoria analítica + números v2, não render novo; composição navel×squeeze num shader só não provada; 0.1 não fecha por isto. Decisão exata do Lucas inalterada da v2: nenhuma dose se fechar assim; flat0,5 seguro se reaparecer; flat0,7 sem ganho; patch v9 decisão das donas.

Aprendizado: receita em coordenadas posadas fixas envelhece em silêncio — o contrato de re-medição precisa recentrar a mask na base final antes de discutir dose; e guarda por hash+`/proc` evita render que competiria com as prioridades para re-provar um antes já medido 0 px.
