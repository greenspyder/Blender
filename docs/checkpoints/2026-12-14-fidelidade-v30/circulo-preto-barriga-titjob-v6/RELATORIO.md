# Círculo preto barriga titjob v6 — guarda snapshot: trio aberto/fila ocupada, sensibilidade em grade + preflight offline (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida, sem render)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v6-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapas manuais de julgamento/relatório; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork). Pipeline-iteracao relido (`RELATORIO_VERIFICACAO.md`: checkpoint já, fila só após ponte+watchdog).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v5 reconferida por hash: RELATORIO `f012be5b…`, MANIFESTO `de008e73…` 14/14, checkpoint `5030e17e…`, DONE `5751421f…`, validação `ce932133…`, contrato `2e2f0b55…`, snippet `5caf288d…` — todos ok.

Trio final **não fechado** nas versões mais novas do snapshot único (sem polling): corpo-unificado-v11 e barriga-umbigo-v9 sem RELATORIO/MANIFESTO/folha/DONE; titjob-squeeze-v34 avançou (RELATORIO_V34/MANIFESTO_V34/DONE) mas **sem folha em sheets/**, logo não fecha pelo critério hash+folha. Fila Godot ocupada: 21 processos `--script`. Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = sensibilidade em grade + preflight executável, como manda a tarefa. **Offline declarado, sem render novo.**

## Avanço v6: sensibilidade em grade + preflight (out/sensibilidade.json, out/contrato_v6.md)

Snippet cópia byte-idêntica `5caf288d…`, doses nascem 0, gate 0,50/0,54, centro (0; 0,415; 0,093):

- **Grade erro centro 5×5 (dx,dy 0–20 mm):** mask no dent dx10+dy10 = 0,9078; dx20 = 0,7971; dy20 = 0,8521; dx15+dy15 = 0,8045. Raio útil em x: mask≥0,908 até 13,05 mm, mask≥0,8 até 19,84 mm — tolerância ~20 mm (v4/v5) confirmada em grade, não só em eixo isolado. Âncora triângulo+baricêntricas erro RSS 5,1/pior 10 mm (v5) fica dentro do critério ≤10 mm/eixo.
- **Z/sigma:** dz −20 mm mask ainda 1,0 (smoothstep z satura; só −30 mm cai a 0,9188); sigma_x ±20% move mask(10,10) só 0,879–0,924 — recentralização é o risco, não sigma.
- **Dose analítica (não presumida):** fill10 desloca no máx 10,0 mm×mask, flat0,5 mistura normal 0,5 (clamp 0,92); mask ápice H16 (y~0,65) = 0 e em y=0,54 = 0 — peito disp ~0 analítico. Medido v2 segue valendo: antes 0 px, fill10+flat0,5 `max_local` 0,0185 (gate 0,30).
- **Preflight executável da base final** (no JSON): trio fechado+fila livre+GLB único → reimport/mtime → hide `dress_001*`+`panties_001*`, `body_010*` mantido (DIAG rotulado) → centro re-medido/âncora → variantes antes/fill10/fill10+flat0,5 → frontal/zoom/perfil, V30 lado a lado ou sem equivalente → `max_local` 0,30, peito disp ~0 → olhar folha → Lucas/PC/S25.

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `6207aa78add827e29a85f0cbe01fbf5812a0b3eeaa80fdaadbf1f32d5c8c42b3`; `front.json` `ef7245de6bf86ab2463bb13d82dfda62e5ef20c91b91966eabc24f7d5571c90c`; `out/guarda.json` `30d8f311074891be0cb723e322fd11352c8b8fa06bbf982c5d6ade2608895cac`; `out/sensibilidade.json` `e37f1c5102585d401dfc33532ed9950a4bb360a8d377641a832bd28050d0be94`; `out/contrato_v6.md` `8bfe24d6bff26c16502ce4b2d5d305ffb5c7e81fe2a396dd71c4f5aa7302dc3c`; `out/julgamento.md` `cb9af99d3094ee72f0a7ba7a70b3876b95227a0ffd14355e0b615595d70e64e7`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada); sensibilidade analítica sobre o snippet v5, preflight é checklist (não execução); 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim (antes liso); flat0,5 seguro (recentrado por uniform, composto no shader final) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: a grade mostra que erro combinado dx+dy degrada mais rápido que eixo isolado (15+15 já ~0,80) — o critério ≤10 mm/eixo é o que protege, e sigma/z são quase irrelevantes; squeeze v34 fechar RELATORIO/DONE sem folha não fecha o trio — folha olhada continua sendo o portão, não o DONE.
