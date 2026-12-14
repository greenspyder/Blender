# Círculo preto barriga titjob v5 — guarda snapshot: trio aberto/fila ocupada, snippet validado estaticamente + contrato centro/âncora offline (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-v5-2026-12-14/`, sem integração/commit/push; protegidos intocados, H16 perfeito não iterado, tL rejeitado, vestido ok, prioridades perna/braços/mãos/rosto não disputadas (nenhum Godot lançado/compilado). Nascimento kit v3 (`gerar_frente_v3.py --validar --estrito` ok, plan/run, etapa manual de julgamento visual; checkpoint.json/DONE nunca editados à mão; biblioteca via PYTHONPATH, sem fork).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Guarda (out/guarda.json) — por que não renderizou

Base v4 reconferida por hash: RELATORIO `7758ff20…`, MANIFESTO `93f9ead2…` 14/14, checkpoint `266ec429…`, DONE `41bb8744…`, recentrar `db87d3c4…`, snippet `5caf288d…`, contrato `66b72597…` — todos ok.

Trio final **não fechado** nas versões mais novas (corpo-unificado-v11, barriga-umbigo-v9, titjob-squeeze-v34: sem RELATORIO, sem folha, sem MANIFESTO, sem DONE) e fila Godot ocupada no snapshot único da guarda (12 processos `--script`; sem polling). Logo nenhum GLB empilhado, nenhuma re-medição/render/compilação; entrega offline útil = validar snippet estaticamente + contrato centro/âncora, como manda a tarefa.

## Avanço v5: validação estática do snippet + contrato centro/âncora

`out/validacao_snippet.json` + cópia byte-idêntica `out/navel_mask_uniforms.gdshaderinc` (`5caf288d…`) + `out/contrato_v5.md`:

- **Checks estáticos todos true:** hash v4 esperado, doses `navel_fill/navel_flat` nascem 0, sigma (42/50 mm) > 0, centro v2 (0; 0,415; 0,093), sem `shader_type`/override (compor **dentro** do shader final squeeze, nunca paralelo), gate teto literal `min(cy+0,085,0,50)/min(cy+0,125,0,54)`, smoothstep z bem-formado, clamp flat 0,92.
- **Varredura cy 0,30–0,60 (passo 5 mm):** gate nunca passa de 0,50/0,54 e mask no ápice H16 (y~0,65) = 0 em toda a varredura — peito disp 0 analítico mesmo recentrando; mask no dent = 1,0, erro 10+10 mm → 0,9078, 20 mm x → 0,7971 (tolerância útil ~20 mm mask≥0,8, v4).
- **Contrato centro/âncora:** âncora em coordenadas de superfície (GLB sha256 único do trio fechado + triângulo + baricêntricas em `body_011*`, schema no JSON); xyz posado derivado por skinning CPU pose titjob final + morphs finais, nunca hardcoded. Orçamento de erro alocado: skinning 2 + morph 3 + âncora 2 + projeção 3 mm → RSS 5,1 mm / pior caso 10,0 mm, dentro do critério erro ≤10 mm/eixo (mask≥0,908); deslocamento ≤10 mm mantém centro v2, >10 mm seta uniforms, cy>0,455 re-audita squeeze junto.
- Dose inalterada: flat0,5 seguro-não-indicado (antes 0 px, `max_local` 0,0185, gate 0,30); validar/contratar é preparação, não aplicação. Compilar o snippet é etapa da base final (trio fechado + fila livre + GLB único; reimport/mtime; hide `dress_001*`+`panties_001*` nunca `body_010*` normativo DIAG; frontal/zoom/perfil V30 ou sem equivalente; `max_local` 0,30; peito disp ~0; olhar folha).

## Folha olhada

Folha v2 olhada de novo (`sheets/folha_v2_referencia.png`, cópia byte-idêntica `b3b32257…`): zoom antes liso sem círculo, variantes indistinguíveis, frontal/perfil intactos, V30 f_080/f_083 parcial forte lado a lado, zoom/perfil sem equivalente direto declarado. Julgamento em `out/julgamento.md`.

## Hashes

`BRIEF.json` `8c7ea6e3bc505b3b8af88015fa863231cd8b342ebcfa3c4033d3305a499f9633`; `front.json` `d9403f67b932543dc75828bb0236b033425adf96b6b6fdec609a3d0cb8e86e21`; `out/guarda.json` `3fd7f12f2ddfe96f6db4b739217e3d7d0e51c1fcf60a3c343fb4c3dd62036b4a`; `out/validacao_snippet.json` `ce9321339b9c509a0588ee3c17d4c00c88c77325630e9dccd451bdd1f1ded8fb`; `out/navel_mask_uniforms.gdshaderinc` `5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855`; `out/contrato_v5.md` `2e2f0b5588cbdc351108b68a8737363c8a8e627418bae96f18b479334a20b7bb`; `out/julgamento.md` `bfb079ecb88f927952289c3f1e567f7cbca01e08d5db6dfb6989378ed938c317`; folha `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`. Manifesto completo em `MANIFESTO.sha256`.

Limites: nada medido/compilado em condições finais (trio aberto, fila ocupada); validação estática/analítica sobre o snippet v4, orçamento de erro é alocação (não medição); 0.1 não fecha por isto. Decisão exata do Lucas inalterada: nenhuma dose se fechar assim; flat0,5 seguro (recentrado por uniform, snippet validado) se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas.

Aprendizado: varredura de cy prova o teto anti-H16 para qualquer recentralização plausível sem compilar — o risco residual não é o gate, é compor fora do shader final (override) ou centro medido fora do orçamento; ambos agora têm check/schema explícitos antes da base final.
