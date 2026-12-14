# Círculo preto barriga titjob v11 — guarda snapshot: trio aberto/fila ocupada/sem GLB único, `decidir_v11` amarra evidência da guarda/V30 + identidade da folha e aplicação ganha piso y (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida, sem render)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v11-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapas manuais de julgamento/relatório marcadas só após olhar; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v10 reconferida por hash integral: RELATORIO `655fffed4cb439ef7f4ffec82092777deb59a6bbc04b6a60222637b996ae639c`, MANIFESTO `0546905b29318820aa5e5fb014db6ea2570210fb1b64372dcdfff8acb06761b4` 14/14, guarda `64aba3f641ae9485805d6b21dfd91ebd2f6c8c8741328f6cb6582b793b36e729`, decisão `cd9fa8d49f968650b92a57b5dec5c070a2ef8c18cf0196202df84edd88282a67`, contrato `4024d582d57a5bb101d97b32602fcb4d71c74c81525197a9689d508866f32013`, checkpoint/DONE/snippet/folha idem — todos ok.

Trio final **não fechado** nas versões mais novas do snapshot único (sem polling): corpo-unificado-v11 sem RELATORIO/MANIFESTO/DONE, sem folhas e com 2 GLBs (`proj/penis_G.glb`, `proj/v11_unificado.glb` — sem GLB único candidato); barriga-umbigo-v9 com RELATORIO e 3 folhas mas sem MANIFESTO/DONE — folha/relatório sozinhos não fecham por hash integral; titjob-squeeze-v36 (nova desde a v10) sem RELATORIO/MANIFESTO/DONE/folhas/checkpoint. Fila Godot ocupada: 6 processos `--script` no snapshot. Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = decisão v11. **Offline declarado, sem render novo.**

## Avanço v11: `decidir_v11` + `validar_aplicacao_v11` (out/decisao_v11.json, out/contrato_v11.md)

Snippet cópia byte-idêntica `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`, defaults parseados fill/flat=0, centro (0; 0,415; 0,093), sigma (0,042; 0,050), doses nascem 0. Dois furos provados na v10 e fechados:

- **Furo A — caixa sem piso:** `validar_aplicacao_v10` exigia y≤0,50 mas nenhum piso; centro=remedido em y=0,10 (pelve), y=−1,0 e y=0,329 **passava** (pico da máscara fora da barriga). `validar_aplicacao_v11` exige caixa y∈[0,330; 0,500] (cy±0,085, mesmo offset do gate g0) para centro **e** remedido; os três casos v10-aceitos agora rejeitam, fronteiras y=0,330/y=0,50 passam, casos v10 (exata/10 mm x/16 mm y/flat0,7/14 mm x/ápice H16) preservados.
- **Furo B — bools soltos restantes:** a v10 amarrou hide_lista+sha do GLB, mas trio/fila/glb_unico/hide_ok_v30_ok (parte V30) seguiam bools soltos e a métrica não se amarrava à folha — bool True com fila ocupada (godot_n=12), 2 GLBs, trio aberto na evidência, print isolado sem V30 ou folha velha decidia FILL/NENHUMA igual. `decidir_v11(m, sha_glb, sha_folha)` exige `guarda_evidencia` consistente com os bools (trio/godot_rodando_n/glbs_n), `v30_evidencia` (lado a lado, pose titjob, equivalente direto com frame_ref XOR sem equivalente declarado) e `folha_sha256` idêntico à folha declarada. Na grade 768, as 3840 variantes com evidência ruim não dispensam/doseiam/rejeitam (tudo BLOQUEADO); grade válida = distribuição v10 (NENHUMA 12, FILL 6, REJEITAR 6, INCONSISTENTE 384, GUARDA 360), casos 18/18 e fronteiras inclusivas (`max_local`==0,30 / |peito|==0,5 mm) preservados.

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado; coluna `diag_sem_body010` é diagnóstico rotulado, não validação normativa. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `119d7a981f52519cc561e8100fb106debc6865122740e0459a057fc5abd1b33a`; `front.json` `a2d5cb91712c189fb53d2b594c4dabe4acd4cd31a6c3ed5af1cd09fa331b818a`; `out/guarda.json` `8e48b0f0e6d49c5b2e8f0e9b2a2c055cd478b1538da3d0dbaccf144a42127bc3`; `out/decisao_v11.json` `295499f70783c96818df7adb29d9e24781bed7774b09577dcd0bd28625eea195`; `out/contrato_v11.md` `ea982969f39346508e342390afa46086cf4c1da675d3091552407a49c81cc3d6`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; `out/julgamento.md` `4b3f2d8bfb3294b8852e9825b9b666578ac0920e473ab5fd240628d19152f4a7`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada, sem GLB único); grade/casos analíticos sobre o snippet, casos sintéticos (não métricas finais); piso y é sanidade de âncora derivada do snippet (cy−0,085), não dose nova; evidência estruturada ainda é declaração conferível contra guarda/folha, não prova automática da folha; 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim (antes liso, com hide/V30 conferidos); fill10+flat0,5 seguro (recentrado por uniform, composto no shader final, aplicação validada) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: caixa absoluta só com teto deixa o pico cair na pelve; e cada bool que resta solto (trio/fila/GLB/V30) é uma dispensa/dose presumível — portão fail-closed precisa de evidência consistente e identidade de tudo que a métrica cita (GLB e folha).
