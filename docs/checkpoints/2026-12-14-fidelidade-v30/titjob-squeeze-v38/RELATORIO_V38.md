# v38 squeeze guarda: snapshot NOVO único anti-TOCTOU BLOQUEADO exit2 (trio sem fechamento hash+folha, fila 1 Godot perna) — guarda endurecida PNG-válida/anti-symlink provada 12/12 offline (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto (a fila estava ocupada justamente pelo render da perna).
H16 perfeito disp0 não iterado, tL fora, vestido ok. Nascimento pelo
kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v38-2026-12-14`,
`--validar --estrito` ok antes e depois de editar as etapas,
`plan`/`run`/`mark` com etapa manual declarada; checkpoint/DONE
nunca editados à mão, biblioteca única não copiada/forkada).

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `336d52c0f8312fad5d99c0ef9b10507e19f5bdd2577115e241c5e373f71c2cab`,
capturado em 2026-12-14T19:13:16.377935+00:00, leitura dupla
consistente, próprios ok. Trio braços v7/mãos v16/unificado v11, os
três: sem RELATORIO da versão, sem DONE, sem MANIFESTO e sem folha
.png fechada no manifesto. Fila: 1 processo Godot em `/proc`
(`res://render_perna.gd`). Sem polling e sem re-checagem após o
offline: se o trio fechar depois, este snapshot **não** autoriza;
exige snapshot novo em frente nova. Nenhum Godot nesta frente, nada
compilado/renderizado/adotado.

## O que a v38 entregou (offline novo, não repete a v37)
A v37 fechou a semântica anti-TOCTOU (snapshot único, digest de
conteúdo, decisão vinculada, 11/11), mas o critério "hash+folha"
aceitava **qualquer arquivo não-vazio chamado folha*.png** com hash
conferindo, e o anti-escape só barrava `..`/absoluto.
`scripts/guarda_snapshot_v38.py` endurece o fechamento do trio:
1. **Folha PNG de verdade**: assinatura de 8 bytes, primeiro chunk
   IHDR (len 13) com CRC conferindo e largura/altura > 0; dimensões
   entram no digest. Texto renomeado `.png` bloqueia.
2. **Anti-symlink**: todo alvo de manifesto e
   RELATORIO/DONE/checkpoint/MANIFESTO do trio (e os próprios
   shaders/receita) têm de resolver para dentro do diretório da
   frente — symlink interno apontando para fora, que na v37 passava
   com hash conferindo, agora bloqueia.
3. **Anti-duplicata**: path repetido no manifesto bloqueia (duas
   linhas para o mesmo path não se cobrem).
4. **DONE-token**: o sha256 do checkpoint tem de ser token isolado
   no DONE, não substring de um hex mais longo.
Herda da v37: leitura dupla (rasgada invalida), digest canônico sem
mtime/pid/relógio, bloqueado não autoriza depois, liberado só com
`verificar(digest)` idêntico antes de cada Godot, exit 0/2.

**Testes sintéticos 12/12** (`scripts/preparo_v38.py`, trio falso em
tmp com PNG mínima real gerada por zlib/struct, trio real intocado):
liberado sintético com dimensões no digest; determinismo; **novos**:
folha PNG falsa bloqueia, IHDR com CRC errado bloqueia, folha
symlink para fora bloqueia, duplicata no manifesto bloqueia, DONE
substring-não-token bloqueia; **regressão v37**: mutação de
RELATORIO rejeitada, fila ocupada exit2, leitura rasgada, folha fora
do manifesto, snapshot velho não autoriza após fechar.

## Limites honestos
PNG-válida prova formato, não conteúdo: uma folha PNG real de outra
pose/errada passa — só o julgamento visual da folha (manual, Lucas)
pega isso. IHDR é checado, IDAT não é decodificado (PNG truncada
após o IHDR passaria). Hash prova integridade, não autoria (trio
falso auto-consistente passa). Leitura dupla não vê ABA; fila
`/proc` é fotografia (janela residual sem lock do projeto). O
critério mais duro pode bloquear trio que a v37 liberaria se a folha
for symlink legítimo para fora ou PNG gerada por ferramenta com
chunk extra antes do IHDR (fora do padrão PNG) — intencional, mas as
frentes do trio devem fechar com folha PNG real dentro do diretório
e no manifesto.

## Base e contrato
Originais v37/v36 relidos e conferidos por hash integral antes de
reutilizar: v37 RELATORIO
`4244d46a1431d597c4dad51090beec58331b0961b2d9df40b0aec88987c6b3dc`,
MANIFESTO `22e278abd0449052ae57826090a63b54e1e09760202bd92e55ed7fb0d89b0c4b`
íntegro 17/17, checkpoint
`4b13e1207fcd11d12c13f26c1ba0378c18274b5c43b0eefc6dc0376134c406a0`,
snapshot v37 bloqueado
`a92e07876bc2f08658190299737ef636b868ce7ab0994f6bf61b493168f14f6b`
(trio sem fechamento, fila 5 Godot, testes 11/11); v36 RELATORIO
`1521dee8f810ddabaf9a6885db439bf3894c98764f18381a221af39c5c3c4751`,
MANIFESTO `8512f72dd42e8aab758162dfe5dcdae48b38ed9fdb705f5ad79d5ace032894c7`
íntegro 15/15 — resíduo de gradiente x=0 0,2279 intrínseco
(dw/dx=0), `max_local` provisório dose1 9,69 / dose0,5 4,85,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo. Shaders v38 e receita byte-idênticos aos da v37
(original `d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`,
centroplano `d723a640…`, receita `9f10982e…`; hashes integrais no
manifesto). `contrato_v38.json`
(`c0ad50feba3b6919a919a1ec8349421eb77619bb261099b3180c67dc613ffeea`):
executar dose0/0,5/1 h=0,01/0,02 zoom x=0/±h/2 somente com
snapshot futuro liberado + `verificar(digest)` idêntico antes de
cada Godot, indent real H16, um Godot/projeto via `/proc` nunca
pkill amplo, shader só `body.011`/`titjob_OH`, hide somente
`dress_001*`+`panties_001*` (nunca `body_010*`), reimportar, mtime
render×GLB×`.scn`, folha V30 lado a lado sem roupa ou sem
equivalente direto, olhar a folha, `max_local` remedido. Etapa
manual de julgamento visual declarada: **sem render/sem julgamento
novo** (`out/julgamento.md`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v38
como padrão das próximas frentes squeeze (recomendado: sim,
substitui a v37 sem custo quando bloqueada); trio fechar com folha
PNG real dentro do diretório e no manifesto. Próxima frente:
capturar snapshot novo; se liberado, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0/±h/2, `max_local`
remedido e julgamento manual. Lucas/PC/S25 portão final; 0.1 só com
prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. "Hash+folha" com folha = qualquer bytes é fechamento de papel:
   formato (PNG/IHDR/CRC) e contenção (realpath dentro da frente)
   são parte do critério, não detalhe.
2. Anti-escape por string (`..`/absoluto) não é anti-escape:
   symlink interno é o escape que sobra, e só realpath pega.
3. Endurecer a guarda é trabalho offline legítimo quando bloqueado,
   mas não aproxima o render: o gargalo continua sendo o trio
   fechar e a fila liberar — snapshot novo, sem polling.
