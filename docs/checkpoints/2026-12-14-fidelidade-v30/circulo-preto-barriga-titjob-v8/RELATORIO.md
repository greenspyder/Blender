# Círculo preto barriga titjob v8 — guarda snapshot: trio aberto/fila ocupada/sem GLB único, `decidir_v8` fail-closed + orçamento de erro invertido (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida, sem render)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v8-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapas manuais de julgamento/relatório marcadas só após olhar; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork). Pipeline-iteracao relido (`RELATORIO_VERIFICACAO.md`: checkpoint já, fila só após ponte+watchdog).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v7 reconferida por hash: RELATORIO `1d347544…`, MANIFESTO `295466cd…` 14/14, checkpoint `040fe94c…`, DONE `3c0cf42a…`, guarda `9a8cfb53…`, decisão `85b0131b…`, contrato `c736b512…`, snippet `5caf288d…`, folha `b3b32257…` — todos ok.

Trio final **não fechado** nas versões mais novas do snapshot único (sem polling): corpo-unificado-v11, barriga-umbigo-v9 e titjob-squeeze-v35, os três sem RELATORIO/MANIFESTO/DONE (barriga-v9 já tem 3 folhas em sheets/ — folha sozinha não fecha). Fila Godot ocupada: 18 processos `--script`. Corpo-unificado com 2 GLBs (`proj/penis_G.glb`, `proj/v11_unificado.glb`) — sem GLB único candidato. Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = decisão fail-closed + orçamento de erro. **Offline declarado, sem render novo.**

## Avanço v8: `decidir_v8` fail-closed + orçamento invertido (out/decisao_v8.json, out/contrato_v8.md)

Snippet cópia byte-idêntica `5caf288d…`, doses nascem 0, gate 0,50/0,54, centro (0; 0,415; 0,093):

- **Buraco provado na v7 e fechado:** `decidir()` v7 com `max_local=NaN` ou `peito_disp=NaN` saía `FILL10_FLAT05` (comparação com NaN é False — métrica quebrada virava dose); chave ausente levantava `KeyError`; antes inconsistente (0px mas não-liso, ou 120px mas liso) também caía em dose sem re-medição. `decidir_v8` em `scripts/decisao_v8.py` valida tipo/finitude/faixa e consistência px×liso antes de qualquer dose (`BLOQUEADO_ENTRADA`/`BLOQUEADO_INCONSISTENTE`), 6/6 buracos fechados, 6/6 casos v7 preservados (liso 0px → `NENHUMA_DOSE`; reaparece → `FILL10_FLAT05` recentrado/composto, nunca override; `max_local`>0,30 ou peito disp>0,5 mm → `REJEITAR_DOSE`; guarda/hide/V30 → `BLOQUEADO_GUARDA`).
- **Fronteiras inclusivas provadas:** `max_local`==0,30 passa, 0,300001 rejeita; peito ±0,5 mm passa, 0,500001 rejeita.
- **Grade exaustiva 768 combinações** (guarda×hide×antes×max_local×peito) com invariantes asseveradas: FILL só com trio+fila+GLB+hide+reaparece+`max_local`≤0,30+|peito|≤0,5 (6 casos); NENHUMA só liso 0px com guarda liberada (24); distribuição completa no JSON.
- **Orçamento de erro de centro invertido** (mask analítica, pior direção): mask≥0,90 até 13,63 mm (eixo x; y 16,23 mm), ≥0,85 até 16,93 mm, ≥0,80 até 19,84 mm — o critério ≤10 mm/eixo fica dentro do orçamento 0,90 em qualquer direção. Centro y ±50 mm: teto do gate 0,50/0,54 mantém mask no ápice H16 (y~0,65) = 0 nos três casos.

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `c41ee45c1ad69fb7fcb8bdae381ab102d52a4a3dec013e794ce1e3b257ce622d`; `front.json` `0eb79b205e198784ef225a2552bbfccd06c5d81e836b451fc2bc8c5928d53c1e`; `out/guarda.json` `bc4d55ca19b2616bc43a2f7950c8dad45d170ce8b1fd8abb9ed3c1f93b3597fa`; `out/decisao_v8.json` `139275a855d168d805026ab52565c1c57244fe00ee7d22d572cbce0722ab4ebd`; `out/contrato_v8.md` `49eb85d0a7d0e9a34e41920bb0cf05ab704fdb4b3d30e96e66b14ab3f86ab1a3`; `out/julgamento.md` `2117a4d3d5f86fa1508aba7351d1f918eff66778b81263d9ad166d89e37be32d`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada, sem GLB único); grade/orçamento analíticos sobre o snippet, casos sintéticos (não métricas finais); 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim (antes liso); fill10+flat0,5 seguro (recentrado por uniform, composto no shader final) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: função de decisão testada só nos casos felizes não é portão — NaN atravessava a v7 e virava dose; portão de verdade valida a entrada antes da regra (fail-closed) e prova fronteira. E barriga-v9 ganhar folhas sem relatório/DONE confirma de novo: artefato parcial não é fechamento; hash+folha+DONE continua o portão.
