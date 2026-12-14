# v36 squeeze guarda: centro-plano (dw/dx=0 em x=0) NÃO remove o resíduo 0,228 — intrínseco provado; cp50 melhora Δgx central e desloca o vinco para −h/2 (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/largura/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo.
H16 perfeito disp0 não iterado, tL rejeitado, vestido ok. Kit v3
(`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
init/plan/run/mark; checkpoint/DONE nunca editados à mão).

## Pergunta e resposta
A guarda libera compilar/renderizar contrato+blend dose0/0,5/1
h=0,01/0,02 zoom x=0? **Não — exit 2 no início e após o offline**:
trio braços v7/mãos v16/unificado v11 sem RELATORIO da versão, sem
DONE, sem MANIFESTO (sem hash+folha fechados) e fila Godot ocupada
(4–5 processos em `/proc`: import/costura/proto15/render). Sem polling,
sem Godot nesta frente.

## O que a v36 entregou (offline novo, não repete v35)
A v35 deixou o resíduo de gradiente x=0 ~0,228 igual em todo peso,
lido como intrínseco — mas todos aqueles pesos têm dw/dx máximo **no
centro**. A v36 faz o teste decisivo: família centro-plano
`w=mix(cúbico, t−sin(4πt)/(4π), a)`, a=0/0,5/1 (+quintico ref),
h=10/20mm, dose1, grade 86.247 pontos igual à v35
(`scripts/preparo_v36.py` → `out/metricas_v36.json`). Variante
`squeeze_v36_centroplano.gdshader` (`blend_cp_mix`, default 0=cúbico)
preparada e **não adotada**; original/cúbico/quintico byte-idênticos
aos da v35. Original reproduz a v35 exato (salto gradiente 2,5479,
|Δgx| 0,4009).
1. **Resíduo é intrínseco, provado**: com dw/dx=0 em x=0
   (centro-plano puro), salto de gradiente x=0 = **0,2279** nos dois h
   — igual aos 0,2281–0,2289 de todo peso da v35. Nenhum peso de blend
   remove; só campo dos dois lados mais parecido (indent real do trio)
   pode. Não perseguir peso para zerar o vinco central.
2. **Δgx central melhora, vinco desloca**: h=10mm |Δgx| centro cúbico
   0,1524 → cp50 **0,1278** → centro-plano 0,1335 (quintico 0,1711);
   h=20mm 0,1234 → 0,1153 → **0,1122**. Mas em x=−h/2 (pico dw/dx,
   lado assimétrico pior): h=10mm cúbico 0,0873 → cp50 0,1376 →
   centro-plano **0,2008**; h=20mm 0,0470 → 0,0788 → 0,1137. O
   centro-plano puro troca um vinco central por um pior fora do centro.
3. **Desvio vs original cresce com a**: h=10mm 0,5866 (a=0) → 0,6311
   (cp50) → 0,7255mm (a=1); h=20mm 0,668 → 0,8074 → 0,9717mm.
   Bordas x=±h seguem boas (0,0029–0,0115; centro-plano melhor na
   borda h=10mm), salto em ±h/2 pequeno (≤0,0224). **Ápices H16 0,0mm**
   todo a/h, **dose0 e linearidade exatas**. Não é o `max_local`
   (provisório herdado dose1 9,69/dose0,5 4,85).

**Leitura para o render**: cúbico continua candidato padrão; cp50 só
se justifica se o zoom mostrar vinco central no cúbico **e** x=−h/2
limpo no cp50 — por isso o contrato v36 acrescenta zoom x=±h/2 ao
zoom x=0. Peso/largura **não decididos no CPU**; nada adotado.

## Base e contrato
Base v35 conferida por hash (RELATORIO
`57fc1bffc7cf9659aa05ad8b87b28f06866144c078b8e0fcb3641d357fe4b7c0`,
MANIFESTO
`3817558cdf429c1d6b5891fba66367ab547e9e15c6b6f1fbd05ccc69b3ada309`
íntegro 14/14, contrato `03fa2656...`): guarda exit2 trio/fila; salto
gradiente x=0 2,5479→~0,228 todo peso, quintico C2 ganha borda perde
centro, ápices0, dose/Q18/tdose/h/peso abertos não adotar.
`contrato_v36.json` (`b0402e64...`): compilar/renderizar só com guarda
v32 exit 0 (trio fechado hash+folha + fila livre) **re-checada antes de
cada Godot** (anti-TOCTOU), indent real H16, um Godot/projeto via
`/proc` nunca pkill amplo, shader só `body.011`/`titjob_OH`,
reimport/mtime, compilar original+cúbico+quintico+centroplano a=0/0,5/1
dose 0/0,5/1,0 h=0,01/0,02 com grep de erro, render sem roupa hide só
`dress_001*`+`panties_001*` (`body_010*` mantido, nunca normativo),
frontal V30 + perfil + zoom x=0 e x=±h/2, folha lado a lado ou sem
equivalente direto, julgamento manual, `max_local` remedido com e sem
blend.

## Referências
- Contato macio limitado/máscara regional: https://arxiv.org/html/2611.09693
- Corretivos com máscara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / próximo passo
O resíduo 0,228 é do campo, não do peso — frente de peso encerrada
como explicação; resta escolha visual cúbico × cp50 × quintico no zoom
x=0/±h/2 quando a guarda liberar. Compilação/render/adoção
**bloqueados por condição** (trio + fila). Próxima frente: rodar a
guarda v32; se exit 0, executar o contrato e entregar folha V30 lado a
lado sem roupa com zoom x=0 e x=±h/2 e julgamento manual. Lucas/PC/S25
portão final; 0.1 só com prints fiéis julgados.

## Aprendizado
1. dw/dx=0 no centro era o teste que faltava: resíduo idêntico prova
   intrínseco sem margem para "peso certo zera o vinco".
2. Achatar o centro desloca dw/dx para ±h/2 e o lado −h/2 (assimetria
   dos ápices) vira o pior Δgx — medir só o centro teria vendido o
   centro-plano como ganho limpo.
3. cp50 é o compromisso real (centro −16% h=10mm, desvio +0,045mm),
   mas só o zoom decide; CPU não adota peso.
