# v47 squeeze guarda: snapshot NOVO único BLOQUEADO exit2 (trio sem fechamento, barriga v21 só sem folha, barriga v22/v23 mais novas surgidas durante os sintéticos, fila 4 Godot) — guarda endurecida versão-mais-nova-no-scratch/GLB-área-matrix-quat-node-repetido-float-NaN-sparse-stride-alinhamento-índices-imagem-asset/folha-duplicata-pixels-normalizados-RGBA/entrega-ext-dirs-listado/relatório-intra/mtime-futuro provada 142/142 offline com 33 furos da v46 demonstrados e proj/renders/scripts/testes/raiz-ref/prints-listado/GLB-completo-válido avaliados fora sem falso positivo (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, cap/bico tL rejeitado fora/pré-tL preservado, vestido ok.
Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v47-2026-12-14`,
`--tipo corpo`, `--raiz ~/workspace/scratch`, `--validar --estrito`
ok antes e depois de editar as etapas, `plan`/`run`/`mark` com etapa
manual declarada; checkpoint/DONE nunca editados à mão, biblioteca
única não copiada/forkada). **Sem avanço visual** — frente de guarda
offline, scratch, não integrada; nenhum GLB vivo empilhado.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `33a52c97357339a1cb7c94d497019c458a868d39f89e5ee4d9ec686ae6c64451`,
capturado em 2026-12-14T20:28:23.760422+00:00, leitura dupla
consistente, próprios ok, fila lida 3× (4/4/4, scripts
`res://render_v20.gd`, `res://render_v3.gd`,
`res://tools_proto/proto_harness.gd`,
`res://tools_proto17/harness.gd`). Dependências mais novas no
nascimento: braços v7/mãos v16/unificado v11 + **barriga-umbigo v21**
(uma versão mais nova que a v20 da v46); squeeze v46 fechada conferida
por hash na etapa 01. Estado no snapshot: braços v7 e unificado v11
com checkpoint `running`, sem DONE/MANIFESTO/RELATORIO/folha fechada,
unificado ainda com **0 linha `.glb`**; mãos v16 sem
checkpoint/DONE/MANIFESTO/RELATORIO/folha fechada (6 folhas em
`sheets/` fora de manifesto, nomeadas pela varredura); **barriga v21
com `MANIFESTO.json` (11 entradas, formato json, 0 erros) e
`RELATORIO.md` aceitos, checkpoint `done` real com DONE conferindo —
falta só a folha fechada no manifesto**, igual à v20 na v46 e **sem
falso positivo das amarrações novas** (checkpoint×front.json, mtime,
pixels normalizados). **Prova real do furo novo nº 1: durante os
sintéticos nasceram `barriga-umbigo-v22` e `barriga-umbigo-v23` no
scratch — a guarda v47 nomeou as duas como versão mais nova não
avaliada e bloqueou; a v46, com versões hardcoded, teria ignorado.**
Sem polling e sem re-checagem após o offline: se fechar depois, este
snapshot **não** autoriza; exige snapshot novo em frente nova (que já
nasce mirando a barriga mais nova então vigente). Nenhum Godot nesta
frente, nada compilado/renderizado/adotado.

## O que a v47 entregou (offline novo, não repete a v46)
A v46 provou checkpoint-amarrado/GLB-triângulos-índices-POSITION/
folha-pixels-crus/entrega-.gltf-.jpg-dirs (106/106), mas versões
hardcoded não viam frente mais nova, o GLB podia ser área-zero/
matrix-singular/quat-quebrado/ciclo/NaN-fora-do-POSITION/sparse/
stride-errado/desalinhado/índice-fora/imagem-lixo, a folha duplicava
mudando formato/interlace e a entrega escapava por extensão/dir/
listado. `scripts/guarda_snapshot_v47.py`
(`c22fba7f31ad90324c7d63d03b9c447aacbeafaff8b2814430b717d295400940`)
fecha esses furos, **provados importando a guarda v46 sobre o mesmo
sintético** (v46 libera, v47 bloqueia exit2):
1. **Versão mais nova no scratch bloqueia**: varredura das famílias
   braços/mãos/unificado/barriga/squeeze por (versão, data) acima do
   hardcoded, nomeada nos motivos e vinculada ao digest — frente
   velha não libera mais sobre sucessora já nascida (provado no
   sintético e, sem querer, no snapshot real com barriga v22/v23).
2. **GLB superfície/transformação de verdade**: área total dos
   triângulos referenciados > 0 (índices repetidos/colineares com
   bbox válido liberavam), node `matrix` não-singular (determinante
   normalizado) e sem TRS coexistente, `rotation` quat unitário,
   `translation`/`weights` finitos, node repetido/ciclo na
   hierarquia bloqueia (anti-ciclo liberava), float finito em **todo**
   acessor (NORMAL/morph NaN liberavam), `sparse` em acessor de
   primitiva bloqueia (override ignorado na decodificação),
   `byteStride` ≥ elemento e ausente em índices, `byteOffset`
   alinhado ao tipo, índices material/skin/camera/textura/atributo/
   morph/joints dentro do intervalo, `asset.version` exatamente
   `2.0` (`2.9` liberava) e imagem embutida com magic PNG/JPEG
   conferindo com o mime (data-URI e bufferView; lixo liberava).
3. **Folha duplicata por pixels exibidos normalizados RGBA**:
   desinterlaça e hasheia RGBA exibido (≤4MP) intra e entre frentes;
   RGB×RGBA255, cinza×RGB e interlace×normal liberavam com hash cru
   diferente.
4. **Entrega sem evasão de extensão/dir/listado**: `.bmp/.gif/.tif/
   .avif/.exr/.hdr` e modelo `.obj/.fbx/.blend/.dae/.stl/.ply/.usdz/
   .usd/.3ds` extra em diretório de entrega, dirs `sheet/folha/
   print(s)/screenshot(s)/captura(s)`, e imagem/modelo não-PNG/GLB
   **listado** em diretório de entrega liberavam; a v47 varre/bloqueia.
5. **Relatório duplicado intra-frente e mtime futuro**: dois
   candidatos `RELATORIO*` idênticos listados e mtime >agora+300 em
   DONE/checkpoint/front/manifesto/relatório/folha/GLB liberavam.
6. **Avaliados e mantidos fora, sem falso positivo**:
   proj/renders/scripts/testes, jpg/obj de referência/trabalho na
   raiz, folha em `prints/` **listada** no manifesto e GLB completo
   válido (quat unitário/material/imagem PNG embutida/textura)
   liberam nas duas guardas — provados por sintético.

Herda da v46/v45: checkpoint amarrado ao `front.json`, GLB
triângulos/índices/POSITION nos dados, folha duplicata por pixels
crus, entrega `.gltf`/`.jpg`/dirs, extra recursivo `out/**`+
`sheets/**`, POSITION float/count/min-max, mesh referenciada via
children, byteStride, completed outputs/finished, GLB com
mesh/data-URI conferido, JSON finito, leitura `O_NOFOLLOW`, formato
`MANIFESTO.json` conferível + `RELATORIO.md` em diretório versionado,
fila 3×, GLB único autocontido no unificado (máx 1 nas demais),
folha ≥320×240 PNG spec estrito alfa-correto tRNS + alfa255≥0,5,
estatísticas exatas ≤4MP, tetos pré-leitura, manifesto canônico
conjuntos idênticos, anti-symlink/hardlink/alias, duplicata
intra+entre frentes, leitura única+dupla, digest vinculado ao código
da guarda e às versões mais novas, bloqueado não autoriza depois,
liberado só com `verificar(digest)` idêntico antes de cada Godot,
exit 0/2. Pré-checagem sintética **antes** do snapshot único.

**Testes sintéticos 142/142** (`scripts/preparo_v47.py`
`45d14c3fd79d9516a53b70087e29cbc19c7889a73a6feada8aa0ac594125582d`,
trio+barriga falsos kit-consistentes em tmp, reais intocados):
liberado txt, determinismo, digest vinculado; formato JSON
lista/dict/misto-barriga libera v46+v47; 15 riscos JSON/relatório
bloqueiam; **furos v46 provados (33)**: versão mais nova
braços-v8/barriga-v22, GLB área-zero índices-repetidos/colinear,
matrix singular/+TRS, quat zero/não-unitário, node repetido/ciclo,
NORMAL/morph NaN, sparse POSITION, stride menor/em-índices,
byteOffset desalinhado, material/skin fora, asset 2.9, imagem
data-URI/bufferView magic lixo, folha RGB×RGBA255/cinza×RGB/
interlace×normal entre frentes, `.bmp`/`.obj` extra, dirs
`prints/`/`sheet/`, `.jpg`/`.obj` listado em entrega, relatório
duplicado intra, mtime futuro DONE/folha; **avaliados (5)**:
proj/renders/scripts/testes/raiz-ref, mesh em filho, GLB completo
válido, prints listado, raiz referência/trabalho liberam nas duas;
**regressão v46/v45/v44/v43**: furos v45 (checkpoint inventado,
mode/índices/POSITION, folha recodificada, `.gltf`/`.jpg`/dirs),
furos v44/v43, fila surge depois, DONE embutido, checkpoint
mínimo/chave duplicada, GLB uri externa/buffers>BIN/asset 2.x,
relatório gigante, manifesto extra divergente, `RELATORIO.md`
extra, folha alfa128, folha duplicada intra, alias symlink,
sem/dois GLB, thumbnail, status/front_id, folha idêntica entre
frentes, hardlink, diretório symlink, barriga aberta, folha
branca/paleta-tRNS, duplicata, DONE substring, folha fora do
manifesto, mutação, fila ocupada, leitura rasgada, snapshot velho,
IHDR gigante, PNG trailing/texto. Uma falha de sintético na primeira
rodada (stride-menor com min/max incoerente ao decodificado) foi
corrigida **antes** de qualquer snapshot — o snapshot único não foi
queimado.

## Limites honestos
`proj/`/`renders/`/`scripts/`/`testes/` e modelo/imagem de
referência na raiz continuam fora da varredura por decisão provada
(item 6): entrega escondida lá não é nomeada — a ambiguidade só
fecha se as frentes adotarem `out/`/`sheets/` como única entrega
(decisão de adoção pendente, não presumida). Folha >4MP não ganha
hash normalizado (só o cru herdado); área quase-zero (sliver) passa;
`extensionsRequired` não conferido; checkpoint kit-consistente
continua forjável por quem escreve todos os campos certos a partir
do `front.json` (hash não prova autoria nem frescor); inputs fora da
frente (`../`) são hasheados como o kit faz. GLB com
área/matrix/quat conferidos não prova malha/pose certa; folha variada
≥320×240 de outra pose passa — só o julgamento visual (manual,
Lucas) pega. Limiares pendentes de adoção. >4MP volta à amostra
passo fixo. Leitura dupla não vê ABA; fila `/proc` é fotografia (exe
renomeado escapa, sem lock do projeto). Endurecer a guarda não
aproxima o render: o gargalo é braços/mãos/unificado fecharem com GLB
único com mesh + folha, a barriga (já v23 no snapshot) fechar a
folha no manifesto, e a fila liberar.

## Base e contrato
Original v46 relido e conferido por hash integral antes de
reutilizar: RELATORIO
`8e8f488907944adf3bf519682adeb118064ee0778ecfb9d35800a29c23805a6e`,
MANIFESTO `506b4ab8ede09a43f8ddb3aa52b2143db0fd04b938cc2e848fcebc1fb6092961`
íntegro 17/17, contrato
`38ace164410c2f5a5a02ba23113866279e3da7fe01c159c457b27a945ee385ff`,
checkpoint `b1febcda858001667fab453402fa112c6915af7e9790a79c2c1022804fdd302b`,
DONE `627de446ee8f930b0a1eaa094f6abaa620839dc1970c09fcd47c62408b1933da`,
guarda v46 `f4047bc1eeb7753fedb9eb98706a2407b861fe3a96957927d09a29f2e8ac9e7d`,
snapshot v46 bloqueado exit2 digest
`5f362f54ad9afe2e7f5aa9fe4878c096553d4fb609c894b884e4351be5cc7194` fila4,
testes 106/106, dose não presumida; v45 RELATORIO
`98ea3e4d675c25d0747ed6cf931c20d291c749cbf413c5868b6550ee2f2a4527`,
MANIFESTO `19338004ffe55fbc9ea128195fcb09e597a547c7931a1558cddb3826404361b5`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v47 e receita byte-idênticos aos da v46/v45/v44 (original
`d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06`,
blend `939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d`,
quintico `b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90`,
centroplano `d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551`,
receita `9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b`).
`contrato_v47.json`
(`1ab154ddf6bd93430d432281656af943f754c861ad4237f847de37a8b9fe1f8c`):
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
`865d547fe368e86c63bea86d3adffb03b5a8bdc7e1b26561fee4aa2b8621cbec`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v47
(versão-mais-nova, GLB área/matrix/quat/node/float/sparse/stride/
alinhamento/índices/imagem/asset, folha pixels normalizados, entrega
ext/dirs/listado, relatório intra, mtime futuro) como padrão das
próximas frentes squeeze (recomendado: sim, substitui a v46 —
frentes fechadas pelo kit já satisfazem, como a barriga v21 provou
no snapshot real; e a varredura de versão mais nova já pegou
barriga v22/v23 ao vivo); trio fechar com GLB único com mesh e folha
PNG completa não-branca ≥320×240 dentro do diretório e no manifesto
(txt ou JSON), barriga mais nova fechar a folha. Próxima frente:
capturar snapshot novo mirando trio+barriga mais novas então
vigentes; se liberado, executar o contrato e entregar folha V30 lado
a lado sem roupa com zoom x=0/±h/2, `max_local` remedido e julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados,
sem passar ao 0.2.

## Aprendizado
1. Versão hardcoded sem varrer o scratch envelhece em minutos: a
   barriga pulou v21→v23 durante os sintéticos; snapshot sobre
   versão velha é autorização sobre o passado.
2. Bbox não-degenerado não é superfície: índices repetidos e
   colineares têm bbox válido e área zero — só a área dos triângulos
   referenciados decide.
3. Hash de pixels crus confunde formato com imagem: RGB, RGBA255,
   cinza e interlace são a mesma folha exibida; normalizar para
   RGBA desinterlaçado fecha a duplicata sem falso positivo de
   paleta (PLTE/tRNS já entram no exibido).
4. NaN fora do POSITION (NORMAL/morph) e sparse ignorado são o
   mesmo furo: dado não decodificado não é dado conferido.
5. O gargalo continua fora da guarda: trio aberto + folha da barriga
   + fila ocupada (4 Godot) bloqueiam igual com guarda fraca ou
   forte — snapshot novo, sem polling, quando fechar.
