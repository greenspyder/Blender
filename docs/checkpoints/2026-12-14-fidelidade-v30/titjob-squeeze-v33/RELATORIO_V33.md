# v33 squeeze: espelho numerico CPU do campo — salto 1,17 mm na linha media x=0 (sem compilar/renderizar, sem integracao/commit/push, dose/Q18/tdose NAO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem v3,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
`--validar --estrito` ok sem avisos, plan/run, etapa manual
`04_julgamento_visual` presente mesmo offline; nunca checkpoint/DONE
editados a mao, biblioteca nunca copiada/forkada). H16 perfeito/fechado
nao iterado (disp0), tL rejeitado, vestido ok, protegidos intocados.

## Pergunta e resposta
A guarda v32 libera compilar/renderizar? **Nao — exit 2 no inicio
(7 Godot em `/proc`) e de novo apos o trabalho offline (11)**: trio
bracos v7/maos v16/unificado v11 sem RELATORIO da versao, sem DONE, sem
MANIFESTO, fila ocupada (import/render/render_perna/render_rosto_v2/
render_v11/render_v17/harness/probe). Sem polling, sem competir com as
prioridades perna/bracos/maos/rosto/circulo.

## O que a v33 entregou (offline novo, nao repete v32)
Espelho numerico CPU das formulas do shader (`scripts/preparo_v33.py` ->
`out/metricas_v33.json`), copia byte-identica `squeeze_v33.gdshader`
(`d9a60262...`) e `receita_base_v30.json` (`9f10982e...`):
1. **Grade densa dose1** (414.807 pontos, x -0,20..0,20 / y 0,40..0,95 /
   z 0..0,36): max|disp| **22,56 mm** em (-0,072; 0,71; 0,32) — e o
   pillow/extra somado ao indent, nao o indent sozinho; 25,3% dos pontos
   acima de 5 mm; strip max 0,6 (teto da receita, sem estouro).
2. **Jacobiano** (diferenca finita e=4 mm, igual a normal do shader):
   Frobenius max **0,40** em (0,084; 0,60; 0,32) — o campo em si nao
   dobra localmente (gradiente < 1); **nao** e o `max_local` da malha.
3. **ACHADO: descontinuidade na linha media** — salto de **1,17 mm**
   dose1 entre x=-1e-6 e x=+1e-6, maximo em y0,63/z0,29 (1,20 mm entre
   ±1 mm). Causa: `sgn`/apice troca em x=0 e os apices H16 sao
   assimetricos (y 647,8 vs 655,3), logo mask/mask_b/centros saltam.
   Vertices vizinhos cruzando x=0 podem ler vinco medial justamente onde
   a peca/strip vivem. **Nao corrigido aqui** (sem render para julgar,
   dose aberta): entra no contrato como item de inspecao do render; se
   ler vinco, blend do apice por smoothstep(x) + re-medir `max_local`.
4. **Dose0 = identidade numerica exata** (erro 0,0 mm na amostra) e
   **linearidade de dose exata** (dose0,5 = metade de dose1, erro 0,0):
   o campo escala linear com a dose — comparar doses no render e
   comparar amplitudes, sem surpresa de forma.
5. Disp no ponto do apice-uniforme difere do `apice_body011_disp` da
   receita (L diff max 1,44 mm; R 6,5 mm) — esperado: a receita mediu o
   **vertice** body.011 do apice (campo_v29/v30), nao o ponto uniforme;
   nao e divergencia do espelho, e os dois numeros nao se substituem.

## Base e contrato
Base v32 conferida por hash (RELATORIO `45b8f8c3...`, MANIFESTO
`653a0019...` integro 17/17, contrato `74efa489...`, checkpoint
`48028120...`, DONE `580b615d...`). Equivalencia herdada diff
0,00038 mm; `max_local` 9,69/4,85 **provisorio**. `contrato_v33.json`:
compilar/renderizar so com guarda **v32** exit 0 **re-checada antes de
cada Godot** (anti-TOCTOU), indent real H16, um Godot/projeto via
`/proc` nunca pkill amplo, shader so `body.011`/`titjob_OH`,
reimport/mtime, compilar dose 0/0,5/1,0 com grep de erro, render sem
roupa hide so `dress_001*`+`panties_001*` (nunca `body_010*` normativo),
frontal V30 + perfil, folha lado a lado ou sem equivalente direto,
inspecao da linha media x=0, julgamento manual, `max_local` remedido.

## Referencias
- Contato macio limitado/mascara regional: https://arxiv.org/html/2611.09693
- Corretivos com mascara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mutuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / proximo passo
Preparo offline fechado com um defeito potencial novo nomeado (salto
x=0). Compilacao/render **bloqueados por condicao** (trio + fila).
Proxima frente: rodar a guarda v32; se exit 0, executar o contrato e
entregar folha V30 lado a lado sem roupa com julgamento manual,
incluindo o zoom da linha media. Lucas/PC/S25 portao final; 0.1 so com
prints fieis julgados.

## Aprendizado
1. Campo por lado com apice assimetrico salta na linha media por
   construcao — continuidade x=0 e teste offline barato que nenhuma
   auditoria estatica pega.
2. Jacobiano < 1 nao absolve descontinuidade: gradiente e salto sao
   defeitos diferentes; medir os dois.
3. Numero de receita tem ponto de medicao (vertice vs uniforme);
   comparar sem o ponto gera falso alarme.
