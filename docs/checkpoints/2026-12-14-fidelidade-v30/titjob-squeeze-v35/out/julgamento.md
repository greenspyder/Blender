# Julgamento v35 (offline, SEM render — recuperação pós restart-drain)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda v32 exit 2 na recuperação (5 Godot em `/proc`) e de novo após o
trabalho offline (6): trio braços v7/mãos v16/unificado v11 sem RELATORIO
da versão, sem DONE, sem MANIFESTO, fila ocupada. **Não houve compilação,
render, folha nem julgamento visual** — etapa manual declarada e marcada
só sobre métricas/contrato olhados. Print isolado não basta e nenhum foi
produzido; sem folha, não há comparação V30 lado a lado nesta frente.

Olhado: `out/metricas_v35.json` (espelho CPU, dose1), `contrato_v35.json`,
hashes da base v34 (manifesto 13/13). Original reproduz a v34 exato
(max|disp| 22,557mm) e o salto de valor da v34 (1,1731mm) lido como
gradiente dá salto d(disp)/dx em x=0 de 2,5479 e |Δgx| e=4mm de 0,4009.
Todo blend (linear/cosseno/cúbico/quíntico, h=10/20mm) derruba o salto
de gradiente em x=0 para ~0,228 — resíduo comum a todos os pesos, ou
seja curvatura intrínseca do campo, não do peso. Nas bordas x=±h o
linear é o pior (0,087–0,149, w' salta), cosseno/cúbico ficam em
0,005–0,012 e o quíntico (C2) em 0,0025–0,0045; em troca o quíntico
piora o |Δgx| central (h=10: 0,1711 vs 0,1524 do cúbico; h=20: 0,1294
vs 0,1234) pelo dw/dx máximo maior (0,9375/h vs 0,75/h). Desvio vs
original mínimo 0,5866mm em h=10mm para os pesos simétricos; em h=20mm
quíntico 0,6205 < cosseno 0,6556 < cúbico 0,668 < linear 0,8025mm.
Ápices H16 intactos (0,0mm), dose0 identidade e linearidade exatas.
Nenhuma variante adotada; dose/Q18/tdose/largura/peso abertos.
Lucas/PC/S25 portão final.
