# v35 squeeze RECUPERAÇÃO: continuidade de derivada/normal do blend — salto de gradiente x=0 cai 2,5479→~0,228 em todo peso; quíntico C2 ganha na borda e perde no centro (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/largura/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Recuperação pós restart-drain pelo checkpoint kit v3
(`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
plan/run/mark; nunca checkpoint/DONE editados à mão, biblioteca nunca
copiada/forkada): parcial tinha shaders + `01_fontes` fechada (skip,
hash confere) e `02_preparo_offline` com 3 starts órfãos sem end/outputs
— re-executada via `run` (48s), válida. H16 perfeito/fechado não iterado
(disp0; aperto deliberado com as mãos dele, não despremer o estático),
tL rejeitado, vestido ok, protegidos intocados. Guarda sem competir com
as prioridades perna/braços/mãos/rosto/círculo.

## Pergunta e resposta
A guarda v32 libera compilar/renderizar contrato+blend dose0/0,5/1
h=0,01/0,02 zoom x=0? **Não — exit 2 na recuperação (5 Godot em `/proc`)
e de novo após o offline (6)**: trio braços v7/mãos v16/unificado v11
sem RELATORIO da versão, sem DONE, sem MANIFESTO (logo sem hash+folha
fechados), fila ocupada (import/render_perna/render_v17/harness
costura/proto15). Sem polling, sem Godot nesta frente.

## O que a v35 entregou (offline novo, não repete v34)
A v34 zerou o salto de **valor** em x=0 (1,1731→0,00025–0,00041mm) com
smoothstep cúbico; a v35 mede o que sobra de **derivada/normal**:
salto unilateral d(disp)/dx (d=0,5mm) em x=0 e nas bordas x=±h e
|Δgx| de diferença finita e=4mm (o gx da normal do shader) entre
x=∓2mm, pesos linear/cosseno/cúbico/quíntico em h=10/20mm, dose1,
grade faixa 86.247 pontos (`scripts/preparo_v35.py` →
`out/metricas_v35.json`). Variante `squeeze_v35_quintico.gdshader`
(`b957797c...`, smootherstep C2) preparada e **não adotada**; original
`d9a60262...` e blend cúbico `939b4b7d...` byte-idênticos aos da v34.
1. **Original reproduz a v34 exato**: max|disp| 22,557mm em
   (-0,072; 0,71; 0,32). O salto de valor vira salto de gradiente
   2,5479 em x=0 e |Δgx| 0,4009 — é esse o vinco de normal candidato.
2. **x=0: todo peso igual.** Salto de gradiente 2,5479 → 0,2281–0,2289
   em linear/cosseno/cúbico/quíntico, h=10 e 20mm. O resíduo ~0,228 é
   comum a todos: curvatura intrínseca do campo dos dois lados, não
   artefato do peso — trocar de peso não o remove.
3. **Bordas x=±h: linear é o único ruim** (0,087–0,149; w' salta).
   Cosseno/cúbico (C1) 0,0045–0,0115; quíntico (C2) 0,0025–0,0045 —
   ganho real, mas sobre valores já ~20–50× menores que o resíduo de x=0.
4. **Centro: quíntico paga o C2.** |Δgx| e=4mm: h=10mm linear 0,1312 <
   cúbico 0,1524 < cosseno 0,1557 < quíntico 0,1711; h=20mm 0,1178 <
   0,1234 < 0,1244 < 0,1294 (original 0,4009). Causa: dw/dx máximo
   0,9375/h (quíntico) vs 0,75/h (cúbico) vs 0,5/h (linear).
5. **Desvio vs original**: mínimo 0,5866mm em h=10mm (pesos simétricos,
   em x=0 — metade do salto, como na v34); h=20mm quíntico 0,6205 <
   cosseno 0,6556 < cúbico 0,668 < linear 0,8025mm. **Ápices H16
   intactos** (0,0mm todo peso/h), **dose0 identidade** e
   **linearidade de dose exatas**. Não é o `max_local` da malha
   (provisório herdado dose1 9,69/dose0,5 4,85).

**Leitura para o render**: o cúbico da v34 já entrega quase tudo —
quíntico só se justifica se o zoom x=±h mostrar vinco de borda no
cúbico, e mesmo assim custa Δgx central. Peso/largura **não decididos
no CPU**; nenhuma variante adotada.

## Base e contrato
Base v34 conferida por hash (RELATORIO `4973a46e...`, MANIFESTO
`c7a70245...` íntegro 13/13, contrato `161ad02a...`, checkpoint
`60a31721...`, DONE `766080b2...`, blend `939b4b7d...`): salto
1,1731→0,00025–0,00041mm, h10 desvio 0,5866, h20 0,668, Jacobiano
0,4006, ápices 0, dose/Q18/tdose abertos. `contrato_v35.json`
(`03fa2656...`): compilar/renderizar só com guarda **v32** exit 0
(trio fechado hash+folha + fila livre) **re-checada antes de cada
Godot** (anti-TOCTOU), indent real H16, um Godot/projeto via `/proc`
nunca pkill amplo, shader só `body.011`/`titjob_OH`, reimport/mtime,
compilar original+cúbico+quíntico dose 0/0,5/1,0 h=0,01/0,02 com grep
de erro, render sem roupa hide só `dress_001*`+`panties_001*`
(`body_010*` mantido, nunca normativo), frontal V30 + perfil + zoom
x=0, folha lado a lado ou sem equivalente direto, julgamento manual,
`max_local` remedido com e sem blend.

## Referências
- Contato macio limitado/máscara regional: https://arxiv.org/html/2611.09693
- Corretivos com máscara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / próximo passo
Continuidade de derivada medida: o blend (qualquer peso suave) derruba
o salto de gradiente x=0 de 2,5479 para o resíduo intrínseco ~0,228 e
o |Δgx| da normal de 0,4009 para 0,12–0,17; a escolha cúbico ×
quíntico é troca borda × centro, decidível só no zoom. Compilação/
render/adoção **bloqueados por condição** (trio + fila). Próxima
frente: rodar a guarda v32; se exit 0, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0 (e x=±h) e julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados.

## Aprendizado
1. Salto de valor zerado ≠ normal lisa: medir gradiente/Δgx separou o
   vinco removível (2,5479→0,228) do resíduo intrínseco do campo —
   sem isso, trocar de peso pareceria promessa de zerar o vinco.
2. C2 na borda não é grátis: o quíntico melhora a borda ~3× sobre
   valores já pequenos e piora o centro pelo dw/dx máximo maior;
   ordem de continuidade maior ≠ campo mais liso onde importa.
3. Recuperação por checkpoint funcionou como desenhado: plan distinguiu
   etapa válida (01, skip por hash) de starts órfãos do restart (02,
   re-executada) sem tocar checkpoint/DONE à mão.
