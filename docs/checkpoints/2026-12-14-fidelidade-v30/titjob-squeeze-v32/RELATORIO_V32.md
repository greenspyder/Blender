# v32 squeeze: guarda endurecida contra falso exit0 + auditoria estática/indent offline (sem compilar/renderizar, sem integração/commit/push, dose/Q18/tdose NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem v3,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
`--validar --estrito` ok sem avisos, plan/run, etapa manual
`04_julgamento_visual` presente mesmo offline; nunca
checkpoint/DONE editados à mão, biblioteca nunca copiada/forkada).
H16 perfeito/fechado não iterado (disp0), tL rejeitado, vestido ok,
proj-hibana/protegidos intocados.

## Pergunta e resposta
A guarda v31 libera compilar/renderizar? **Não — exit 2 no início
(9 Godot em `/proc`) e de novo após o trabalho offline (9; guarda v32
logo depois contou 8)**: trio braços v7/mãos v16/unificado v11 sem
RELATORIO da versão, sem DONE, sem MANIFESTO, e fila ocupada
(render/render_v11/render_v17/render_rosto_v2/harness/--import).
Sem polling. Em vez de repetir o preparo v31, a v32 fechou os buracos
que fariam a próxima liberação ser um **falso exit0**.

## O que a v32 entregou (offline, destrava a compilação futura)
1. **Guarda endurecida** `scripts/checar_liberacao_v32.py`
   (`9c58fd29…`): a v31 só conferia existência — RELATORIO/DONE/
   MANIFESTO vazios ou manifesto com hash errado liberariam. A v32
   exige relatório ≥200 B, DONE não-vazio contendo
   sha256(checkpoint.json) quando ele existe, manifesto verificado
   **linha a linha** (formato, sem escape `../`/absoluto, hash
   confere, inclui o relatório da versão), Godot case-insensitive
   (v31 perdia `godot` minúsculo) e shader/receita com hash esperado.
   Saída JSON com `motivos_bloqueio` nomeados.
2. **Teste de fixtures** `scripts/teste_guarda_v32.py` →
   `out/teste_guarda_v32.json` (`6bbf23a3…`): 7 casos, todos como
   esperado — vazio/hash-errado/sem-relatório-no-manifesto/escape/
   DONE≠checkpoint/linha-malformada bloqueiam; consistente fecha.
   **Limite declarado**: trio falso auto-consistente fecha (hash =
   integridade, não autoria); a proteção é o coordenador conferir os
   hashes publicados, como fez na v31.
3. **Auditoria estática além do lint v31** `scripts/auditoria_v32.py`
   → `out/auditoria_estatica_v32.json` (`9a389ac6…`), 0 erros/0
   avisos: 12 uniforms únicos e todos usados; funções/grafo sem
   recursão; edges de todo `smoothstep` crescentes (literais e
   simbólicos `ap.y±`); `clamp` não-invertido; sem divisão por literal
   zero e `dot(ab,ab)>0` (axis_a≠axis_b); varyings escritos no vertex
   e lidos no fragment; sem discard/render_mode/DEPTH/EMISSION.
   **Não é compilação Godot** — sintaxe continua devendo.
4. **Auditoria indent offline**: centros palma L (104,3; 577,8; 265,0)
   / dedos L (72,3; 597,8; 280,0) / palma R (−99,0; 585,3; 267,0) /
   dedos R (−67,0; 605,3; 282,0) mm, espelhamento por lado e
   assimetria do ápice H16 preservados; **dose0 = identidade por
   construção** (depth∝dose, guarda do extra, strip∝dose ⇒ disp0,
   H16 intacto); limites triangulares frouxos dose1 (indent 22,95 mm,
   extra ≈24,6 mm) declarados como **não**-`max_local`; tint/AO do
   strip sem fator negativo nas doses de comparação 0/0,5/1,0
   (v_ao máx 0,6 ⇒ AO mín 0,67) — dose não decidida.

## Base e contrato
Base v31 conferida por hash (RELATORIO `c1cf5dc0…`, MANIFESTO
`09bea2af…` íntegro 13/13, contrato `96060730…`, métricas
`ea1bf88a…`, checkpoint `7d00a0ff…`, DONE `3b8c2977…`); cópias v32
byte-idênticas: `squeeze_v32.gdshader` (`d9a60262…`) e
`receita_base_v30.json` (`9f10982e…`). Equivalência **herdada** diff
0,00038 mm; `max_local` 9,69/4,85 **provisório**. `contrato_v32.json`
(`74efa489…`): compilar/renderizar só com guarda **v32** exit 0,
**re-checada imediatamente antes de cada chamada Godot**
(anti-TOCTOU: exit0 velho não autoriza), re-medir indent contra
palma/dedos reais no frame H16, um Godot/projeto via `/proc` nunca
pkill amplo, shader só `body.011`/`titjob_OH`, reimport/mtime,
compilar dose 0/0,5/1,0 com grep de erro, render sem roupa hide só
`dress_001*`+`panties_001*` (nunca `body_010*` normativo; DIAG
rotulado), frontal mesma pose V30 + perfil, folha lado a lado ou sem
equivalente direto declarado, julgamento manual, `max_local` remedido.

## Referências
- Contato macio limitado/máscara regional: https://arxiv.org/html/2611.09693
- Corretivos com máscara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / próximo passo
Preparo fechado offline; compilação/render **bloqueados por condição**
(trio + fila), agora com guarda que não libera por arquivo vazio.
Próxima frente: rodar `checar_liberacao_v32.py`; se exit 0, executar
o contrato e entregar folha V30 lado a lado sem roupa com julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados.

## Aprendizado
1. Guarda por existência é falso exit0 esperando acontecer; conteúdo
   (hash linha a linha, DONE×checkpoint, tamanho mínimo) é o critério.
2. Hash prova integridade, não autoria — declarar o limite evita a
   guarda virar teatro; hashes publicados + coordenador fecham o ciclo.
3. Exit0 tem prazo de validade zero: re-checar antes de cada Godot
   (TOCTOU) entra no contrato, não na boa vontade da próxima frente.
