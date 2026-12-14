# v43 squeeze guarda: decisão de formato ACEITAR `MANIFESTO.json` + `RELATORIO.md` provada, snapshot NOVO único BLOQUEADO exit2 (trio sem fechamento, barriga v17 só sem folha, fila 3 Godot) — guarda endurecida fila-3×/checkpoint-real-kit/GLB-autocontido provada 57/57 offline com furos da v42 demonstrados (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, tL fora/pré-tL preservado, vestido ok. Nascimento pelo kit
v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v43-2026-12-14`,
`--tipo corpo`, `--raiz ~/workspace/scratch`, `--validar --estrito`
ok antes e depois de editar as etapas, `plan`/`run`/`mark` com etapa
manual declarada; checkpoint/DONE nunca editados à mão, biblioteca
única não copiada/forkada). **Sem avanço visual** — frente de guarda
offline, scratch, não integrada; nenhum GLB vivo empilhado.

## Decisão de formato (explícita, antes do snapshot)
**Aceitar** `MANIFESTO.json` conferível + `RELATORIO.md` exato sem
versão dentro de diretório já versionado (`-vN-` no nome), **sem
afrouxar nenhum cheque de conteúdo da v42**. Formas aceitas, estritas:
`arquivos` lista de `{path,sha256,bytes}` (barriga) ou dict
`path->{sha256,bytes}` (kit); path canônico, sha256 hex64 minúsculo,
bytes inteiro (bool/float/str inválida) conferidos sobre os **mesmos
bytes** do hash, sem duplicata, sem chave JSON duplicada em nenhum
nível, sem symlink/hardlink/alias, `total_arquivos`/`frente`/`scratch`
conferindo quando presentes, manifesto não lista a si mesmo, chave
extra/faltante na entrada invalida. `RELATORIO.md` só vale ≥200B,
listado no manifesto com hash conferindo, e **todo** relatório
candidato (versionado ou `.md` exato) tem de estar fechado no
manifesto. Prova sintética **antes** do snapshot único: json
lista/dict/misto-barriga + `RELATORIO.md` libera a v43 e bloqueia a
v42 por formato (não conteúdo); 15 riscos JSON/relatório bloqueiam a
v43 (chave duplicada, duplicata, bytes bool/errado, sha maiúsculo,
hash errado, traversal, não-canônico, chave extra, total/scratch
divergentes, listar a si mesmo, folha branca, GLB falso, symlink,
relatório curto, relatório em diretório sem versão). Rejeitar não se
justificava: o conteúdo é conferível byte a byte igual ao txt; o
risco novo (JSON ambíguo) está fechado pelos cheques acima.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `b4328cef2807500ca37c270250067d6b7cdf03a5aa458d75f1012a44efb08d60`,
capturado em 2026-12-14T19:56:06.443737+00:00, leitura dupla
consistente, próprios ok, fila lida 3× (3/3/3). Dependências mais
novas no nascimento: braços v7/mãos v16/unificado v11 +
**barriga-umbigo v17**; squeeze v42 fechada conferida por hash na
etapa 01. Estado no snapshot: braços v7 e unificado v11 com
checkpoint `running`, sem DONE/MANIFESTO/RELATORIO/folha fechada,
unificado ainda com **0 linha `.glb`**; mãos v16 sem
checkpoint/DONE/MANIFESTO/RELATORIO/folha; **barriga v17 com
`MANIFESTO.json` (11 entradas, formato json, 0 erros,
`c9e543690343bd42ff8a2ba93e11a36fb8865bec35d5daca5564ef48d76bdfe4`) e
`RELATORIO.md` (8943B,
`dcd29fbd1a9248db8983e3cc040dd3be3c86cac1b8eadd90176a5adb879fc684`)
aceitos e conferidos, checkpoint `done` real
(`e19010cc7d5e4123c2a4836f81bffb1a03871baae65e338a84e207c2ff8cc614`)
com DONE conferindo — falta só a folha fechada no manifesto**. Ou
seja: a decisão de formato removeu o bloqueio falso da barriga; o
que resta é conteúdo (folha) + trio aberto. Fila: 3 processos Godot
em `/proc` (`res://render_v11.gd`, `res://render_v19.gd`,
`res://tools_proto16/harness.gd`). Sem polling e sem re-checagem
após o offline: se fechar depois, este snapshot **não** autoriza;
exige snapshot novo em frente nova. Nenhum Godot nesta frente, nada
compilado/renderizado/adotado.

## O que a v43 entregou (offline novo, não repete a v42)
A v42 provou GLB-único/checkpoint/folha-mínima (49/49), mas liberava
com fila Godot surgindo após a leitura do meio, DONE token embutido
em palavra, checkpoint mínimo forjado ou com chave duplicada, GLB
com dependência externa fora do hash, arquivo gigante lido inteiro
para memória, manifesto/relatório extra divergentes ignorados, folha
semitransparente contando opaca, folha duplicada intra-frente e
alias symlink interno — e bloqueava por formato a barriga fechada em
JSON. `scripts/guarda_snapshot_v43.py` fecha esses furos, **provados
importando a guarda v42 sobre o mesmo sintético** (v42 libera, v43
bloqueia exit2):
1. **Fila 3×**: lida antes/entre/depois das passas; qualquer leitura
   ocupada bloqueia (sequência sintética livre→ocupada).
2. **DONE token isolado de verdade**: fronteira não-alfanumérica
   (`g<hash>z` passava na v42).
3. **Checkpoint real do kit**: schema `ckpt-frentes/1`,
   `steps_declared`==`completed`, current/next `None`, seq/spec_hash/
   updated_at válidos, sem chave JSON duplicada (mínimo
   `{front_id,status}` e `status` duplicado running+done passavam).
4. **GLB autocontido**: uri externa em buffers/images (dependência
   fora do manifesto/hash), `buffers.byteLength`>BIN e
   `asset.version` fora de `2.\d+` invalidam; chave duplicada no
   JSON do GLB invalida.
5. **Teto pré-leitura por stat** (relatório/manifesto/checkpoint/
   DONE 16MB, folha 128MB, GLB 512MB): a v42 lia o arquivo gigante
   inteiro antes do teto.
6. **Sem ignorar divergente**: manifestos múltiplos exigem conjuntos
   path/sha256/bytes idênticos; todo `RELATORIO` candidato fechado
   no manifesto (extra fora invalidava nada na v42).
7. **Alfa estrito**: folha exige fração alfa==255 ≥0,5 além de
   opacos alfa≥128 (alfa=128 semitransparente liberava).
8. **Duplicata intra-frente** folha/GLB (mesmo hash, paths distintos)
   e **componente symlink intermediário** (alias para dentro)
   invalidam.

Herda da v42/v41: GLB único válido no unificado (máx 1 nas demais),
folha ≥320×240, PNG spec estrito alfa-correto tRNS, estatísticas
exatas ≤4MP, tetos anti-bomba, manifesto canônico, anti-symlink/
hardlink, duplicata entre frentes, leitura única+dupla, digest
vinculado ao código da guarda
(`1c141fc141f715bfbf5d1b15f86a1f36df8827340527cc8c38fef01e1a282337`),
bloqueado não autoriza depois, liberado só com `verificar(digest)`
idêntico antes de cada Godot, exit 0/2. Pré-checagem sintética
**antes** do snapshot único.

**Testes sintéticos 57/57** (`scripts/preparo_v43.py`, trio+barriga
falsos em tmp nas duas versões de barriga, reais intocados):
liberado txt, determinismo, digest vinculado; **decisão de formato
(3 libera v43/bloqueia v42 + 15 riscos bloqueiam v43)**; **furos v42
provados (12)**: fila surge depois, DONE embutido, checkpoint
mínimo, checkpoint chave duplicada, GLB uri externa, GLB
buffers>BIN, GLB asset 2.x, relatório gigante, manifesto extra
divergente, `RELATORIO.md` extra, folha alfa128, folha duplicada
intra, alias symlink (13 casos contando os dois de checkpoint/GLB
separados); **regressão v42**: sem/dois GLB, thumbnail, status/
front_id, folha idêntica entre frentes, hardlink, diretório symlink,
barriga aberta, folha branca/paleta-tRNS, duplicata, DONE substring,
folha fora do manifesto, mutação, fila ocupada, leitura rasgada,
snapshot velho, IHDR gigante, PNG trailing/texto.

## Limites honestos
Aceitar JSON não prova autoria nem frescor: manifesto JSON
auto-consistente forjado passa igual ao txt (hash não prova autoria,
declarado desde a v37). Checkpoint real do kit ainda é forjável por
quem escreve os campos certos — o ganho é ambiguidade/duplicidade
fechadas, não confiança. GLB autocontido estrutural não prova
malha/pose; folha variada ≥320×240 de outra pose passa — só o
julgamento visual (manual, Lucas) pega. Limiares (alfa255≥0,5,
tetos, tamanho mínimo) são decisão pendente de adoção; folha
legítima semitransparente bloquearia (prints Godot são opacos, risco
baixo declarado). >4MP volta à amostra passo fixo. Leitura dupla não
ve ABA; fila `/proc` é fotografia (exe renomeado escapa, sem lock do
projeto). Endurecer a guarda não aproxima o render: o gargalo é
braços/mãos/unificado fecharem com GLB único + folha, a barriga
fechar a folha no manifesto, e a fila liberar.

## Base e contrato
Original v42 relido e conferido por hash integral antes de
reutilizar: RELATORIO
`684aab734676af9db251abf1af9c461114870fe1a030c71360c1151fe13cde34`,
MANIFESTO `664b754e1d728eea21f85e749c295348454a9eb2094442ff5f616eeb25f56492`
íntegro 17/17, checkpoint
`8aa9fd61f628fbe6b64a1fd831865688e68b96d239c259bd3a7fa535ec07b8b6`,
DONE `70d139f33471b3ed58c4cf16a9cb97dc8a9c78a2bd6cec738f1520dc8f12b4fc`,
contrato `91e3a3c2abf52193ccc40ee90e09de3042b024562466fc85ad8ef19788847eda`,
guarda v42 `44ce95cb4628a1585bd4bf6bce92ba9b1525f8c05516a65fef01acdfa4866755`,
snapshot v42 bloqueado exit2 digest
`9af45d1b9d6333e4faabb0027400e90db4baad04a7d863ee7ae00d9c1b18304a`,
testes 49/49, dose não presumida; v41 RELATORIO
`9a3132ade1e8c07f169e22f873bad712f8a392ff6a68d227f64d8177bcf037e9`,
MANIFESTO `0792e40d5779a62f6d0308ce22ca18a1d17d47372675fe433d26055f7d482264`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v43 e receita byte-idênticos aos da v42 (original
`d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`, centroplano
`d723a640…`, receita `9f10982e…`; hashes integrais no manifesto).
`contrato_v43.json`
(`68df25458c6dd3d2eb73e38cfce90704fb63b0914ec2773c506f994e510dfc72`):
executar dose0/0,5/1 h=0,01/0,02 zoom x=0/±h/2 somente com snapshot
futuro liberado + `verificar(digest)` idêntico antes de cada Godot,
indent real H16, GLB único autocontido do unificado por hash
integral, um Godot/projeto via `/proc` nunca pkill amplo, shader só
`body.011`/`titjob_OH`, hide somente `dress_001*`+`panties_001*`
(nunca `body_010*` normativo, DIAG rotulado), reimportar, mtime
render×GLB×`.scn`, folha V30 lado a lado sem roupa ou sem
equivalente direto, olhar a folha, `max_local` remedido. Etapa
manual de julgamento visual declarada: **sem render/sem julgamento
novo** (`out/julgamento.md`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v43
(formato JSON+`RELATORIO.md`, fila-3×, checkpoint-real-kit,
GLB-autocontido, alfa255, tetos pré-leitura) como padrão das
próximas frentes squeeze (recomendado: sim, substitui a v42 sem
custo quando bloqueada e remove o bloqueio falso de formato — a
barriga v17 já só falta folha); trio fechar com GLB único
autocontido e folha PNG completa não-branca ≥320×240 dentro do
diretório e no manifesto (txt ou JSON), barriga fechar a folha.
Próxima frente: capturar snapshot novo; se liberado, executar o
contrato e entregar folha V30 lado a lado sem roupa com zoom
x=0/±h/2, `max_local` remedido e julgamento manual. Lucas/PC/S25
portão final; 0.1 só com prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. Decisão de formato explícita + sintético antes do snapshot
   resolveu o bloqueio falso sem afrouxar conteúdo: a barriga v17
   passou de dezenas de erros de parse para um único motivo real
   (sem folha) — o snapshot ficou legível.
2. JSON conferível exige fechar ambiguidade, não só parsear: chave
   duplicada, bytes bool e `total_arquivos` divergente são os
   equivalentes JSON dos furos que o txt já tinha fechados.
3. Fila lida uma vez no meio da captura é TOCTOU dentro da própria
   guarda: ler antes/entre/depois custa nada e fecha a janela.
4. "Checkpoint real" com 2 campos era prosa: schema/steps do kit são
   o conteúdo conferível; mínimo forjado e chave duplicada provam.
5. O gargalo continua fora da guarda: trio aberto + folha da barriga
   + fila ocupada bloqueiam igual com guarda fraca ou forte —
   snapshot novo, sem polling, quando fechar.
