# Círculo preto barriga titjob v9 — guarda snapshot: trio aberto/fila ocupada/sem GLB único, `decidir_v9` dispensa exige hide/V30 + aplicação travada (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida, sem render)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v9-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapas manuais de julgamento/relatório marcadas só após olhar; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork). Pipeline-iteracao relido (`RELATORIO_VERIFICACAO.md`: checkpoint já, fila só após ponte+watchdog).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v8 reconferida por hash: RELATORIO `b5c429cf…`, MANIFESTO `d1df16bd…` 14/14, checkpoint `4ea0dc81…`, DONE `fa257924…`, guarda `bc4d55ca…`, decisão `139275a8…`, contrato `49eb85d0…`, snippet `5caf288d…`, folha `b3b32257…` — todos ok.

Trio final **não fechado** nas versões mais novas do snapshot único (sem polling): corpo-unificado-v11, barriga-umbigo-v9 e titjob-squeeze-v35, os três sem RELATORIO/MANIFESTO/DONE (barriga-v9 com 3 folhas em sheets/ — folha sozinha não fecha). Fila Godot ocupada: 27 processos `--script`. Corpo-unificado com 2 GLBs — sem GLB único candidato. Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = decisão v9. **Offline declarado, sem render novo.**

## Avanço v9: `decidir_v9` + `validar_aplicacao_v9` (out/decisao_v9.json, out/contrato_v9.md)

Snippet cópia byte-idêntica `5caf288d…`, defaults parseados fill/flat=0, centro (0; 0,415; 0,093), sigma (0,042; 0,050), doses nascem 0:

- **Furo provado na v8 e fechado:** `decidir_v8` devolvia `NENHUMA_DOSE` (dispensa) antes de conferir `hide_ok_v30_ok` — na grade 768, **12 dos 24** `NENHUMA_DOSE` saíam sem hide/V30 conferidos, mas o "antes liso 0px" só vale medido sem roupa com folha V30 lado a lado. `decidir_v9` confere hide/V30 antes de dispensa e dose; invariante nova asseverada na grade: `NENHUMA_DOSE` só com trio+fila+GLB+hide+liso 0px (12 casos). Casos v8 8/8 e fronteiras inclusivas (`max_local`==0,30 / |peito|==0,5 mm passam; acima rejeita) preservados; fail-closed NaN/ausente/inconsistente da v8 mantido. Distribuição v9: NENHUMA 12, FILL 6, REJEITAR 6, INCONSISTENTE 384, GUARDA 360.
- **`validar_aplicacao_v9` trava o que a v8 não validava:** o rótulo `FILL10_FLAT05` não impedia aplicar flat0,7/fill20/centro errado/NaN. Agora fill==0,010 m e flat==0,5 exatos, sigma igual ao snippet, centro dentro da elipse do orçamento v8 mask≥0,90 ((dx/13,63 mm)²+(dy/16,23 mm)²≤1 do centro re-medido; 10 mm em x e 16 mm em y passam, 14 mm em x rejeita) e gate sem alcançar o ápice H16.

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `f58b08e2d550aca536fad99fe9cd75d2ab0bcd572db82200011ed374b9d59be8`; `front.json` `630ad2dd9ea5e53bf04de4c9a0efdd57d63e22e0445de67588f7d88fa1b067ae`; `out/guarda.json` `950041801eb0155d0adba27b9acefa1fc0ccc2e9bb85f99c00cf50e894c4eb4c`; `out/decisao_v9.json` `ebd5954b90d9e0b0b5f8cae381b8c9b9ac75695601bab64e1bf36b1fbb72017a`; `out/contrato_v9.md` `ce37bf02a874db1a100e465a90d1167aa298da4e712342652fe72e9c19fc01e8`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada, sem GLB único); grade/casos analíticos sobre o snippet, casos sintéticos (não métricas finais); 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim (antes liso, com hide/V30 conferidos); fill10+flat0,5 seguro (recentrado por uniform, composto no shader final, aplicação validada) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: portão fail-closed também precisa da ordem certa — a v8 validava a entrada mas dispensava a dose antes de conferir a condição que dá validade à medição (hide/V30); e decidir o rótulo sem travar os valores aplicados deixa a dose testada virar outra na aplicação.
