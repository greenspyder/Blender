# Círculo preto barriga titjob v4 — guarda sem polling: trio aberto, recentrar mask na base final offline (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v4-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapa manual de julgamento visual; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v3 reconferida por hash: RELATORIO `a49bcc70…`, MANIFESTO `9b5998af…` 13/13, checkpoint `0bbe2813…`, DONE `1e2be72d…`, contrato `8a36d00e…`, auditoria `088a9daf…`, guarda `7b6a8d9b…` — todos ok.

Trio final **não fechado** nas versões mais novas (corpo-unificado-v11, barriga-umbigo-v9, titjob-squeeze-v33: sem RELATORIO, sem folha, sem MANIFESTO, sem DONE) e fila Godot ocupada no snapshot único da guarda (18 processos `--script`; sem polling). Logo nenhum GLB empilhado, nenhuma re-medição/render; entrega offline útil = recentrar a mask, como manda a tarefa.

## Avanço v4: recentrar a mask (out/recentrar_mask.json + snippet)

A receita v2 tem centro/gate hardcoded posado (0; 0,415; 0,093 / gate y 0,50–0,54). A v3 apontou o risco (42/50 mm → mask 0,37, no-op silencioso); a v4 quantifica e prepara a correção:

- **Tolerância sem recentrar:** mask no dent ≥0,9 só até 13,6 mm (x) / 16,2 mm (y); ≥0,8 até 19,8/23,6 mm; 0,5 em 35,0/41,6 mm; dx10+dy10 mm → 0,908; dx20+dy20 → 0,679. Ou seja, a tolerância útil é ~20 mm, não 42/50.
- **Snippet `out/navel_mask_uniforms.gdshaderinc`:** centro/sigma por uniform, gate superior relativo ao centro (`cy+0,085…cy+0,125`) com **teto absoluto 0,50/0,54** — recentrar para cima nunca alcança o peito/H16 (mask no ápice = 0 mesmo com cy=0,455; peito disp 0 analítico). Para compor **dentro** do shader final (squeeze), nunca override paralelo (custo de material v2 `max_local` 0,062 > dose 0,019). Doses no snippet nascem 0.
- **Critério de aceite:** centro posado re-medido na base final (skinning CPU + âncora triângulo/baricêntricas) com erro ≤10 mm/eixo ⇒ mask ≥0,908; deslocamento ≤10 mm mantém o centro v2 sem tocar shader; cy>0,455 re-audita o squeeze junto. Protocolo completo em `out/contrato_v4.md`.
- Dose inalterada: flat0,5 seguro-não-indicado (antes 0 px, `max_local` 0,0185, gate 0,30; squeeze não alcança o umbigo); recentrar é preparação, não aplicação.

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `ae43ca145369c7ecf49fb875d6a2ef1f2e6fd374556eb6eeed335821581b18ac`; `front.json` `7c7ede248e972d6887324642846b5a7ecfcb374e18be6010bcc434fe09591e74`; `out/guarda.json` `23e2c89d342731e5fb7cb0aa8321cdbf92801825eed03809c798dc0a864fdb7c`; `out/recentrar_mask.json` `db87d3c451c3315d1baa1c064d98b08d90dd7793801e57341e4db297d6e8f2a2`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; `out/contrato_v4.md` `66b725972cd7eb6592ee72ee16a6a4d0b537604343bf9c4d965175dc21ff14ef`; `out/julgamento.md` `e2a76bbe8875c43782631c7fa6b577e6a8e9af32ffb4af79c277d9ecabebf107`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido em condições finais (trio aberto); tolerância analítica sobre a mask v2, snippet não compilado em Godot (fila/prioridades) nem composto no squeeze; 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim; flat0,5 seguro (agora recentrado por uniform) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: gate relativo sem teto transformaria recentralização em risco novo para o H16 — o teto absoluto 0,50/0,54 é o que torna o uniform seguro; e tolerância útil (~20 mm) é metade do sigma, não o sigma inteiro.
