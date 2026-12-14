# v34 squeeze: variante blend do apice smoothstep(x) medida em CPU — salto x=0 zerado, desvio minimo em h=5-10mm (sem compilar/renderizar/adotar, sem integracao/commit/push, dose/Q18/tdose/largura NAO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem v3,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
`--validar --estrito` ok sem avisos, plan/run, etapa manual
`04_julgamento_visual` presente mesmo offline; nunca checkpoint/DONE
editados a mao, biblioteca nunca copiada/forkada). H16 perfeito/fechado
nao iterado (disp0), tL rejeitado, vestido ok, protegidos intocados.

## Pergunta e resposta
A guarda v32 libera compilar/renderizar? **Nao — exit 2 no inicio
(9 Godot em `/proc`) e de novo apos o trabalho offline (10)**: trio
bracos v7/maos v16/unificado v11 sem RELATORIO da versao, sem DONE, sem
MANIFESTO, fila ocupada (import/render/render_v11/render_v12/render_v17/
harness). Sem polling, sem competir com as prioridades
perna/bracos/maos/rosto/circulo.

## O que a v34 entregou (offline novo, nao repete v33)
Variante `squeeze_v34_blend.gdshader` (`939b4b7d...`): indent avaliado nos
dois lados (apice L e R, funcao `indent_lado`) e misturado por
`w=smoothstep(-h,+h,x)`, `h=blend_meia_largura` (default 0,020 = candidata,
nao decisao). Fora de `|x|<h` o campo e exatamente o original
(`squeeze_v34.gdshader`, copia byte-identica `d9a60262...`; receita
`9f10982e...`). Espelho CPU `scripts/preparo_v34.py` ->
`out/metricas_v34.json`, grade densa da v33 (414.807 pontos) + Jacobiano
e=4mm, dose1 salvo nota:
1. **Original reproduz a v33 exato**: max|disp| 22,557mm em
   (-0,072; 0,71; 0,32), Jacobiano Frobenius max 0,4006 — o espelho novo
   nao divergiu do anterior.
2. **Salto x=0 zerado em toda h**: 1,1731mm (original) -> 0,00025-0,00041mm
   entre x=±1e-6 (residuo = gradiente x 2e-6, continuidade real); entre
   ±1mm, 1,1961mm -> 0,250-0,402mm (variacao legitima do campo em 2mm).
3. **Desvio vs original cresce com h**: h=5/10mm 0,5866mm (minimo = metade
   do salto, em x=0/y0,63/z0,29); h=20mm 0,668mm; h=30mm 0,8152mm;
   h=45mm 1,0629mm. Blend largo mistura o lado distante longe da linha
   media — custa mais do que ganha em suavidade (salto ±1mm quase nao
   melhora depois de h=10mm: 0,273 -> 0,250mm em h=45mm).
4. **Jacobiano max inalterado 0,4006 em toda h** (argmax fora da faixa,
   em (0,084; 0,60; 0,32)): o termo dw/dx (max 0,75/h por metro; 150/m em
   h=5mm) nao cria dobra nova do campo. Nao e o `max_local` da malha.
5. **Apices H16 intactos**: desvio blend-vs-original 0,0mm em L e R para
   toda h<=45mm (|x| do apice ~90mm). **Dose0 = identidade exata** e
   **linearidade de dose exata** em toda h (peso do blend nao depende da
   dose). Strip inalterado (funcao de |x|, ja continuo).
6. Custo declarado no shader: indent 2x por `disp_of` (4 chamadas no
   vertex p/ normal => indent 8x). Perf so se julga compilado/renderizado.

**Candidatas para o render: h=10mm e h=20mm** (desvio minimo x margem de
suavidade). Largura NAO decidida no CPU; variante NAO adotada.

## Base e contrato
Base v33 conferida por hash (RELATORIO `65583dd8...`, MANIFESTO
`ac1e8090...` integro 12/12, contrato `b935a649...`, checkpoint
`4bf8a4dd...`, DONE `874cd198...`). Equivalencia herdada diff
0,00038mm; `max_local` 9,69/4,85 **provisorio**. `contrato_v34.json`:
compilar/renderizar so com guarda **v32** exit 0 **re-checada antes de
cada Godot** (anti-TOCTOU), indent real H16, um Godot/projeto via
`/proc` nunca pkill amplo, shader so `body.011`/`titjob_OH`,
reimport/mtime, compilar original+blend dose 0/0,5/1,0 h=0,01/0,02 com
grep de erro, render sem roupa hide so `dress_001*`+`panties_001*`
(nunca `body_010*` normativo), frontal V30 + perfil + zoom x=0
original vs blend, folha lado a lado ou sem equivalente direto,
adocao so se o zoom mostrar vinco no original e ausencia no blend,
julgamento manual, `max_local` remedido com e sem blend.

## Referencias
- Contato macio limitado/mascara regional: https://arxiv.org/html/2611.09693
- Corretivos com mascara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mutuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / proximo passo
Variante preparada e medida: o blend resolve a descontinuidade por
construcao com desvio sub-milimetrico e sem tocar apices/max/Jacobiano.
Compilacao/render/adocao **bloqueados por condicao** (trio + fila).
Proxima frente: rodar a guarda v32; se exit 0, executar o contrato e
entregar folha V30 lado a lado sem roupa com zoom x=0 e julgamento
manual. Lucas/PC/S25 portao final; 0.1 so com prints fieis julgados.

## Aprendizado
1. Blend de lados com peso smoothstep(x) e exato fora da faixa: a
   correcao de continuidade nao precisa tocar o resto do campo — desvio
   confinado a |x|<h e medivel antes de qualquer render.
2. Mais largo nao e mais suave de graca: desvio vs original quase dobra
   de h=10mm para h=45mm enquanto o salto residual mal muda; a largura
   otima e a menor que o zoom do render aprovar.
3. Reproduzir os numeros da frente anterior no espelho novo (22,557 /
   0,4006) e o teste de regressao barato que valida a refatoracao
   indent_lado antes de medir a variante.
