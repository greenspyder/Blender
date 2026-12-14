# Círculo preto barriga titjob v7 — guarda snapshot: trio aberto/fila ocupada/sem GLB único, decisão de dose executável + robustez (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida, sem render)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v7-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapas manuais de julgamento/relatório marcadas só após olhar; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork). Pipeline-iteracao relido (`RELATORIO_VERIFICACAO.md`: checkpoint já, fila só após ponte+watchdog).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v6 reconferida por hash: RELATORIO `0c84b77a…`, MANIFESTO `73579e68…` 14/14, checkpoint `bdae67ad…`, DONE `4a58bf6b…`, guarda `30d8f311…`, sensibilidade `e37f1c51…`, contrato `8bfe24d6…`, snippet `5caf288d…`, folha `b3b32257…` — todos ok.

Trio final **não fechado** nas versões mais novas do snapshot único (sem polling): corpo-unificado-v11, barriga-umbigo-v9 e titjob-squeeze-v35 (avançou de v34) os três sem RELATORIO/MANIFESTO/folha em sheets//DONE. Fila Godot ocupada: 24 processos `--script`. Corpo-unificado com 2 GLBs (`proj/penis_G.glb`, `proj/v11_unificado.glb`) — sem GLB único candidato. Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = validador executável de decisão + robustez determinística. **Offline declarado, sem render novo.**

## Avanço v7: decisão executável + robustez (out/decisao.json, out/contrato_v7.md)

Snippet cópia byte-idêntica `5caf288d…`, doses nascem 0, gate 0,50/0,54, centro (0; 0,415; 0,093):

- **`decidir(metricas)` em `scripts/decisao.py`, testado 6/6 casos sintéticos:** liso 0px → `NENHUMA_DOSE`; círculo reaparece medido → `FILL10_FLAT05` (recentrado, composto dentro do shader final, nunca override); `max_local`>0,30 ou peito disp>0,5 mm → `REJEITAR_DOSE`; guarda/hide/V30 não conferidos → `BLOQUEADO_GUARDA`. A decisão do Lucas deixa de ser texto de preflight e vira função que a base final chama com as métricas medidas.
- **Robustez determinística (grade 1 mm, sem RNG):** erro de centro em disco de 10 mm → mask no dent min 0,9449, mediana 0,9763, 100% ≥0,9; quadrado 10 mm/eixo min 0,9078 (= dx10+dy10 da v6), 100% ≥0,9; disco 20 mm min 0,7971, 99,84% ≥0,8. Sigma ±10% no pior canto (10,10): 0,8875–0,9232.
- **Pegada/vazamento:** mask≥0,8 raio x 19,84 mm / y 23,62 mm; mask≥0,5 raio x 34,97 / y 41,63 mm; área ponderada 6581,8 mm². Mask y=0,50 = 0,0556, y=0,54 = 0, ápice H16 (y~0,65) = 0 — peito disp ~0 analítico. Medido v2 segue valendo: antes 0 px, fill10+flat0,5 `max_local` 0,0185 (gate 0,30).

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `62c727c85a724b1bd9859fde53962785818aa48c2641227aba4b6c89f1ff1822`; `front.json` `2917466939f0eef042ff1cf781d5328a789bff3e86ed1c86937c419691e79f21`; `out/guarda.json` `9a8cfb537e36f7b411d8625da0145846d2336eab9fdd1bd96766f07b721a287b`; `out/decisao.json` `85b0131b3539f19692429c404597e7e7d48c739d1ea1310e68e47761b51cea17`; `out/contrato_v7.md` `c736b512828e4211cf23e97c150528eab5ccbc93a6ccff345462286d0b5a221a`; `out/julgamento.md` `d672b59284e764b230ca5ad66b2569ab92aa3903021be8198983a3db7232e0d3`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada, sem GLB único); robustez analítica sobre o snippet, casos de decisão sintéticos (não métricas finais); 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim (antes liso); flat0,5 seguro (recentrado por uniform, composto no shader final) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: squeeze avançou v34→v35 e mesmo assim o trio segue aberto nos três membros — versão nova não é fechamento; folha+hash continua o portão. E o critério ≤10 mm/eixo é conservador de verdade: mesmo no canto do quadrado a mask fica ≥0,9078, então a re-medição do centro na base final tem margem larga antes de a dose (se um dia indicada) perder efeito.
