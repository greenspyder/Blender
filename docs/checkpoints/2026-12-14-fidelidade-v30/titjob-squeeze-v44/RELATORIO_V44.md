# v44 squeeze guarda: snapshot NOVO único BLOQUEADO exit2 (trio sem fechamento, barriga v19 só sem folha, fila 3 Godot) — guarda endurecida GLB-com-mesh/data-URI/extra-fora-manifesto/DONE-exato/JSON-finito/completed provada 65/65 offline com 8 furos da v43 demonstrados (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, tL fora/pré-tL preservado, vestido ok. Nascimento pelo kit
v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v44-2026-12-14`,
`--tipo corpo`, `--raiz ~/workspace/scratch`, `--validar --estrito`
ok antes e depois de editar as etapas, `plan`/`run`/`mark` com etapa
manual declarada; checkpoint/DONE nunca editados à mão, biblioteca
única não copiada/forkada). **Sem avanço visual** — frente de guarda
offline, scratch, não integrada; nenhum GLB vivo empilhado.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `5011607aa9ee4c490a1b35bb74e7b18fb11ac82f68acab64ffccd3992b1b598c`,
capturado em 2026-12-14T20:00:06.448740+00:00, leitura dupla
consistente, próprios ok, fila lida 3× (3/3/3). Dependências mais
novas no nascimento: braços v7/mãos v16/unificado v11 +
**barriga-umbigo v19** (v18/v19 surgiram depois da v43; v19 é a mais
nova); squeeze v43 fechada conferida por hash na etapa 01. Estado no
snapshot: braços v7 e unificado v11 com checkpoint `running`, sem
DONE/MANIFESTO/RELATORIO/folha fechada, unificado ainda com **0 linha
`.glb`**; mãos v16 sem checkpoint/DONE/MANIFESTO/RELATORIO/folha
fechada (6 folhas em `sheets/` fora de manifesto, agora nomeadas pela
varredura nova); **barriga v19 com `MANIFESTO.json` (11 entradas,
formato json, 0 erros,
`e458af648059d95dbc22d95ea3e1d2b31e901bf808898109c8bb201ba26534fd`) e
`RELATORIO.md` (9238B,
`2ebc8c1dfce32daefa7370021b43835ca4c9bd3aad8e851fd8f709c89cba1bbe`)
aceitos e conferidos, checkpoint `done` real
(`b1f860a661fd838cbbe7be67a6a2f9b702d9105492a3192a496b5eeae3442543`)
com DONE conferindo — falta só a folha fechada no manifesto**, igual à
v17 na v43. Fila: 3 processos Godot em `/proc`
(`res://render_v11.gd`, `res://render_v19.gd`,
`res://tools_proto16/harness.gd`). Sem polling e sem re-checagem após
o offline: se fechar depois, este snapshot **não** autoriza; exige
snapshot novo em frente nova. Nenhum Godot nesta frente, nada
compilado/renderizado/adotado.

## O que a v44 entregou (offline novo, não repete a v43)
A v43 provou formato JSON+`RELATORIO.md`/fila-3×/checkpoint-real/
GLB-autocontido (57/57), mas liberava com GLB vazio sem mesh,
data-URI não conferido, GLB/folha extra fora do manifesto, DONE em
maiúsculas, JSON com NaN e checkpoint `completed` nulo.
`scripts/guarda_snapshot_v44.py`
(`3281ab4b2f304532cbdb69b953b1066efc26621efc5a51f17c1a0f3aefada7ea`)
fecha esses furos, **provados importando a guarda v43 sobre o mesmo
sintético** (v43 libera, v44 bloqueia exit2):
1. **GLB com conteúdo**: exige `meshes` com primitive `POSITION`
   (accessor VEC3), `accessors`/`bufferViews` dentro dos buffers
   (componentType/type/count conferidos); GLB `{asset,scene}` vazio
   passava como "GLB único válido" na v43.
2. **data-URI conferido**: buffers/images `data:...;base64,` são
   decodificados (validate) e o comprimento tem de igualar
   `buffers.byteLength`; base64 inválido e comprimento divergente
   passavam.
3. **Extra fora do manifesto**: varredura de raiz/`out/`/`sheets/`
   (diretórios de entrega) — GLB ou folha ali fora do manifesto
   invalida; "GLB único" era só contagem de linhas do manifesto.
   `proj/`/`renders/` de trabalho ficam fora da varredura (limite
   declarado; as frentes reais têm GLBs/PNGs de trabalho lá).
4. **DONE exato**: token sha256 minúsculo, sem `IGNORECASE`
   (maiúsculas passavam).
5. **JSON finito**: `NaN`/`Infinity`/`-Infinity` rejeitados em todo
   JSON estrito (manifesto/checkpoint/GLB); `updated_at=NaN` fechava.
6. **Checkpoint `completed` real**: por etapa, `key` hex64,
   `inputs`/`outputs` dict str→hex64, `finished_at`/`duration_s`
   finitos ≥0; valores `null` passavam (só as chaves conferiam).
7. **Leitura sem janela**: `ler_regular` abre `O_NOFOLLOW`, confere
   `fstat` no fd (dev/ino vs lstat) e lê no máximo teto+1
   (troca symlink/crescimento pós-stat acima do teto).

Herda da v43/v42: formato `MANIFESTO.json` conferível +
`RELATORIO.md` em diretório versionado, fila 3×, GLB único
autocontido no unificado (máx 1 nas demais), folha ≥320×240 PNG spec
estrito alfa-correto tRNS + alfa255≥0,5, estatísticas exatas ≤4MP,
tetos pré-leitura, manifesto canônico conjuntos idênticos,
anti-symlink/hardlink/alias, duplicata intra+entre frentes, leitura
única+dupla, digest vinculado ao código da guarda, bloqueado não
autoriza depois, liberado só com `verificar(digest)` idêntico antes
de cada Godot, exit 0/2. Pré-checagem sintética **antes** do snapshot
único. O GLB sintético válido virou mesh real mínima (1 triângulo
POSITION no BIN) e o checkpoint sintético ganhou `completed`
completo — as duas guardas liberam o sintético íntegro.

**Testes sintéticos 65/65** (`scripts/preparo_v44.py`
`e924dace0353367f03f456c9ee578fcad744d2fb79039ce806dbeada972c9533`,
trio+barriga falsos em tmp nas versões v17/v19, reais intocados):
liberado txt, determinismo, digest vinculado; formato JSON
lista/dict/misto-barriga libera v43+v44; 15 riscos JSON/relatório
bloqueiam; **furos v43 provados (8)**: GLB vazio sem mesh, data-URI
base64 inválido, data-URI comprimento divergente, GLB extra em
`out/` fora do manifesto, folha extra em `sheets/` fora do
manifesto, DONE maiúsculo, checkpoint `updated_at=NaN`, checkpoint
`completed` null; **regressão v43**: fila surge depois, DONE
embutido, checkpoint mínimo/chave duplicada, GLB uri externa/
buffers>BIN/asset 2.x, relatório gigante, manifesto extra
divergente, `RELATORIO.md` extra, folha alfa128, folha duplicada
intra, alias symlink, sem/dois GLB, thumbnail, status/front_id,
folha idêntica entre frentes, hardlink, diretório symlink, barriga
aberta, folha branca/paleta-tRNS, duplicata, DONE substring, folha
fora do manifesto, mutação, fila ocupada, leitura rasgada, snapshot
velho, IHDR gigante, PNG trailing/texto.

## Limites honestos
GLB com mesh estrutural não prova malha/pose certa (1 triângulo
passa) — só o julgamento visual (manual, Lucas) pega. A varredura de
extras pode exigir listar folhas DIAG/auxiliares em `sheets/` ao
fechar (mãos v16 já tem 6 nomeadas) ou movê-las para fora dos
diretórios de entrega — decisão pendente de adoção, declarada.
`completed` completo é forjável por quem escreve os campos certos;
hash não prova autoria nem frescor. Folha variada ≥320×240 de outra
pose passa. Limiares pendentes de adoção. >4MP volta à amostra passo
fixo. Leitura dupla não vê ABA; fila `/proc` é fotografia (exe
renomeado escapa, sem lock do projeto). Endurecer a guarda não
aproxima o render: o gargalo é braços/mãos/unificado fecharem com
GLB único com mesh + folha, a barriga fechar a folha no manifesto, e
a fila liberar.

## Base e contrato
Original v43 relido e conferido por hash integral antes de
reutilizar: RELATORIO
`eb04764edfe94ea3f7456a5a78bccf1f9ed09549f83fb263e2cda85405981fb6`,
MANIFESTO `997cb5a1451b5c96ceaeff00aadc753665f81851c3f2637ae75e12e1c102a656`
íntegro 17/17, contrato
`68df25458c6dd3d2eb73e38cfce90704fb63b0914ec2773c506f994e510dfc72`,
checkpoint `631e2b43d8dafa19ec82e003689ae2b1eedc5da5fb9d60b9871374524653ccef`,
DONE `e6d529f8f291705b5d7db234ea4bfa0f54f872a80355c659d0e687dd05f5b1dd`,
guarda v43 `1c141fc141f715bfbf5d1b15f86a1f36df8827340527cc8c38fef01e1a282337`,
snapshot v43 bloqueado exit2 digest
`b4328cef2807500ca37c270250067d6b7cdf03a5aa458d75f1012a44efb08d60`,
testes 57/57, dose não presumida; v42 RELATORIO
`684aab734676af9db251abf1af9c461114870fe1a030c71360c1151fe13cde34`,
MANIFESTO `664b754e1d728eea21f85e749c295348454a9eb2094442ff5f616eeb25f56492`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v44 e receita byte-idênticos aos da v43 (original
`d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06`,
blend `939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d`,
quintico `b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90`,
centroplano `d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551`,
receita `9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b`).
`contrato_v44.json`
(`2dad4096238284c038897a3ce2136634f624263e9a1399f15bc0d3833e83b002`):
executar dose0/0,5/1 h=0,01/0,02 zoom x=0/±h/2 somente com snapshot
futuro liberado + `verificar(digest)` idêntico antes de cada Godot,
indent real H16, GLB único autocontido com mesh do unificado por
hash integral, um Godot/projeto via `/proc` nunca pkill amplo,
shader só `body.011`/`titjob_OH`, hide somente `dress_001*`+
`panties_001*` (nunca `body_010*` normativo, DIAG rotulado),
reimportar, mtime render×GLB×`.scn`, folha V30 lado a lado sem roupa
ou sem equivalente direto, olhar a folha, `max_local` remedido.
Etapa manual de julgamento visual declarada: **sem render/sem
julgamento novo** (`out/julgamento.md`
`2fc4a9ed5086a2bce65c6430b5ce4c8b79259195ecbde9b8c032a7ddcd306627`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v44
(GLB-com-mesh, data-URI conferido, extra-fora-manifesto em
raiz/`out/`/`sheets/`, DONE exato, JSON finito, `completed` real,
leitura `O_NOFOLLOW`) como padrão das próximas frentes squeeze
(recomendado: sim, substitui a v43 — com o cuidado de que fechar
frente com folhas auxiliares em `sheets/` passa a exigir listá-las
no manifesto ou movê-las); trio fechar com GLB único com mesh e
folha PNG completa não-branca ≥320×240 dentro do diretório e no
manifesto (txt ou JSON), barriga v19 fechar a folha. Próxima frente:
capturar snapshot novo; se liberado, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0/±h/2, `max_local`
remedido e julgamento manual. Lucas/PC/S25 portão final; 0.1 só com
prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. "GLB único válido" sem exigir mesh era validade de envelope: o
   GLB vazio `{asset,scene}` liberava — conteúdo mínimo
   (POSITION/accessor/bufferView dentro dos buffers) é conferível.
2. data-URI é dependência embutida, não autocontenção automática:
   sem decodificar e conferir comprimento, é uri externa disfarçada.
3. Contar linhas do manifesto não é contar entregas: GLB/folha
   extra nos diretórios de entrega criava ambiguidade silenciosa —
   a varredura já nomeou 6 folhas reais das mãos fora de manifesto.
4. Parser JSON padrão aceita NaN/Infinity (não é JSON válido):
   checkpoint "done" com `updated_at=NaN` fechava na v43.
5. O gargalo continua fora da guarda: trio aberto + folha da barriga
   v19 + fila ocupada bloqueiam igual com guarda fraca ou forte —
   snapshot novo, sem polling, quando fechar.
