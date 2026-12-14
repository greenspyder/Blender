# v37 squeeze guarda: snapshot único anti-TOCTOU BLOQUEADO (trio sem fechamento hash+folha, fila 5 Godot) — decisão vinculada ao digest, sem polling; guarda nova provada 11/11 em testes sintéticos (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto (a fila estava ocupada justamente por renders dessas frentes).
H16 perfeito disp0 não iterado, cap/bico tL rejeitado fora, vestido
ok. Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
`--validar --estrito` ok, `plan`/`run`/`mark`;
checkpoint/DONE nunca editados à mão, biblioteca não copiada/forkada).

## Pergunta e resposta
O snapshot único libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — snapshot bloqueado**:
digest `a92e07876bc2f08658190299737ef636b868ce7ab0994f6bf61b493168f14f6b`,
capturado em 2026-12-14T19:08:13.777814+00:00, leitura dupla
consistente, próprios ok. Trio braços v7/mãos v16/unificado v11, os
três: sem RELATORIO da versão, sem DONE, sem MANIFESTO e sem folha
.png fechada no manifesto. Fila: 5 processos Godot em `/proc`
(`render_rosto_v3.gd`, `render_v18.gd`, `render_v6.gd`,
`tools_costura/harness.gd`, `tools_proto16/harness.gd`).
Sem polling e sem re-checagem após o offline: diferente da v36
(guarda no início e após), aqui a decisão é a do snapshot único —
se o trio fechar depois, este snapshot **não** autoriza; exige
snapshot novo em frente nova. Nenhum Godot nesta frente.

## O que a v37 entregou (offline novo, não repete a v36)
A v36 encerrou a frente de peso (resíduo de gradiente x=0 0,2279
intrínseco com dw/dx=0; centro-plano desloca o vinco para −h/2;
cúbico candidato padrão, cp50 só se o zoom x=0 mostrar vinco e
x=−h/2 limpo; ápices0, dose0/linearidade exatas). O gargalo que
restava era a própria guarda: checagem sequencial v32 re-rodada em
dois momentos, sem vínculo entre a checagem que libera e o estado
que o Godot realmente usa (TOCTOU clássico check-then-use).
`scripts/guarda_snapshot_v37.py` implementa o snapshot único:
1. **Captura em leitura dupla**: passa 1 (trio+próprios), fila
   `/proc`, passa 2 (trio+próprios). Passa1 ≠ passa2 ⇒ leitura
   rasgada, snapshot inválido/bloqueado — nunca libera com estado
   misto de dois instantes.
2. **Digest canônico de conteúdo**: sha256 do JSON ordenado com
   hashes/tamanhos de RELATORIO/DONE/checkpoint/manifestos, linhas
   e erros de manifesto, folhas fechadas, motivos, fila (n+scripts)
   e hashes dos 4 shaders+receita. Fora do digest: mtime, pid e
   `capturado_em` (auditoria ≠ identidade) — touch sem mudar
   conteúdo não invalida; qualquer mudança de conteúdo/fila muda.
3. **Critério trio = v32 endurecido + folha** (tarefa v37 "fechado
   hash+folha"): RELATORIO da versão ≥200B, DONE contendo sha256 do
   checkpoint, manifesto linha a linha sem escape incluindo o
   RELATORIO **e** ≥1 folha .png (`folha` no nome ou sob `sheets/`)
   não-vazia com hash conferindo.
4. **Semântica vinculada ao digest**: bloqueado não autoriza mesmo
   se fechar depois; liberado só autoriza Godot com
   `verificar(digest)` idêntico e ainda liberado imediatamente
   antes de **cada** chamada — divergiu, aborta sem nova
   autorização implícita.

**Testes sintéticos 11/11** (`scripts/preparo_v37.py`, trio falso em
tmp, trio real intocado): liberado sintético; determinismo do
digest; touch-only não invalida; mutação de RELATORIO, de folha e
de DONE após o snapshot rejeitadas por `verificar`; fila ocupada
bloqueia e muda o digest; leitura rasgada invalida; folha fora do
manifesto bloqueia; snapshot velho bloqueado **não** autoriza após
o trio fechar (estado novo liberado, digest velho rejeitado).
Um teste documenta limite, não ganho: mutação-e-restauração (ABA)
entre as passas não é detectada.

## Limites honestos
Hash prova integridade/consistência, não autoria (trio falso
auto-consistente passa, como na v32). Leitura dupla não vê ABA
dentro da janela. Fila é fotografia de `/proc`: um Godot pode
nascer entre `verificar()` e o exec — sem lock do projeto não há
exclusão mútua real, só janela mínima. Leitura dupla hasheia os
arquivos de manifesto do trio duas vezes (custo se houver GLB
grande no manifesto; correção > custo aqui). O critério novo de
folha pode bloquear um trio que a v32 liberaria se a folha ficar
fora do manifesto — é intencional ("hash+folha"), mas exige que as
frentes do trio incluam a folha no manifesto ao fechar.

## Base e contrato
Base v36 relida e conferida por hash integral antes de reutilizar:
RELATORIO `1521dee8f810ddabaf9a6885db439bf3894c98764f18381a221af39c5c3c4751`,
MANIFESTO `8512f72dd42e8aab758162dfe5dcdae48b38ed9fdb705f5ad79d5ace032894c7`
íntegro 15/15, checkpoint
`8dc1c5e16f3b731c1f10d68d46b1fa2d8cc531d3a82a5ebea7c71654a262d4a3`,
DONE `fc44fc23b2293e10979c2f21ed21d85a5a737c98696f2d6047f39c94289fabf9`
(contém o sha256 do checkpoint), contrato real
`contrato_v36.json` `b0402e64075cea2839b0b0b5f08295b47d2674948debd6b2c86497fdd207f0ec`.
Shaders v37 e receita byte-idênticos aos da v36 (original
`d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`, centroplano
`d723a640…`, receita `9f10982e…`; hashes integrais no manifesto).
`contrato_v37.json`
(`dd637a93438fee98551f2160519d596a5edc319a0cd35e7a3cf4ebcec7d9fefb`):
executar dose0/0,5/1 h=0,01/0,02 zoom x=0/±h/2 somente com
snapshot futuro liberado + `verificar(digest)` idêntico antes de
cada Godot, indent real H16, um Godot/projeto via `/proc` nunca
pkill amplo, shader só `body.011`/`titjob_OH`, hide somente
`dress_001*`+`panties_001*` (nunca `body_010*`), folha V30 lado a
lado sem roupa ou sem equivalente direto, `max_local` remedido com
e sem blend, mtime render×GLB×`.scn` conferido. Etapa manual de
julgamento visual declarada: **sem render/sem julgamento novo**
(`out/julgamento.md`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda
snapshot como padrão das próximas frentes squeeze (recomendado:
sim, ela substitui a dupla checagem v32 sem custo quando bloqueada);
trio incluir a folha no manifesto ao fechar. Próxima frente:
capturar snapshot novo; se liberado, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0/±h/2, `max_local`
remedido e julgamento manual. Lucas/PC/S25 portão final; 0.1 só com
prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. Checar duas vezes (início/fim) não é anti-TOCTOU: sem vínculo
   por digest entre checagem e uso, cada checagem autoriza um
   estado que pode já não existir. Snapshot único + `verificar`
   idêntico fecha esse vão sem polling.
2. Digest de conteúdo (sem mtime/pid/relógio) separa identidade de
   auditoria: touch não derruba autorização, mutação sempre derruba.
3. "Hash+folha" precisa ser critério explícito: folha solta no
   disco sem manifesto não prova que é a folha do fechamento.
