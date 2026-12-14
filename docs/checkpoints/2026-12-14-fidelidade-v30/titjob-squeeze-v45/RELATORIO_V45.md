# v45 squeeze guarda: snapshot NOVO único BLOQUEADO exit2 (trio sem fechamento, barriga v19 só sem folha, fila 3 Godot) — guarda endurecida extra-recursivo-entrega/POSITION-float-count-minmax/mesh-referenciada/byteStride/completed-outputs-finished provada 76/76 offline com 10 furos da v44 demonstrados e proj/renders avaliados fora sem falso positivo (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, cap/bico tL rejeitado fora/pré-tL preservado, vestido ok.
Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v45-2026-12-14`,
`--tipo corpo`, `--raiz ~/workspace/scratch`, `--validar --estrito`
ok antes e depois de editar as etapas, `plan`/`run`/`mark` com etapa
manual declarada; checkpoint/DONE nunca editados à mão, biblioteca
única não copiada/forkada). **Sem avanço visual** — frente de guarda
offline, scratch, não integrada; nenhum GLB vivo empilhado.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `3c15498807ad5b89922463a9b013f374afb96867ab1a919387eab8ba90970002`,
capturado em 2026-12-14T20:06:17.638763+00:00, leitura dupla
consistente, próprios ok, fila lida 3× (3/3/2, scripts
`res://render_perna.gd`, `res://render_v11.gd`,
`res://render_v19.gd`). Dependências mais novas no nascimento:
braços v7/mãos v16/unificado v11 + **barriga-umbigo v19** (nenhuma
versão mais nova desde a v44); squeeze v44 fechada conferida por
hash na etapa 01. Estado no snapshot, igual ao da v44: braços v7 e
unificado v11 com checkpoint `running`, sem
DONE/MANIFESTO/RELATORIO/folha fechada, unificado ainda com **0 linha
`.glb`**; mãos v16 sem checkpoint/DONE/MANIFESTO/RELATORIO/folha
fechada (6 folhas em `sheets/` fora de manifesto, nomeadas pela
varredura); **barriga v19 com `MANIFESTO.json` (11 entradas, formato
json, 0 erros) e `RELATORIO.md` aceitos, checkpoint `done` real com
DONE conferindo — falta só a folha fechada no manifesto**. Sem
polling e sem re-checagem após o offline: se fechar depois, este
snapshot **não** autoriza; exige snapshot novo em frente nova.
Nenhum Godot nesta frente, nada compilado/renderizado/adotado.

## O que a v45 entregou (offline novo, não repete a v44)
A v44 provou GLB-com-mesh/data-URI/extra-fora-manifesto/DONE-exato/
JSON-finito/completed (65/65), mas a varredura de extras era só o
nível superior de raiz/`out/`/`sheets/`, o POSITION podia ser
qualquer coisa VEC3, a mesh podia ser órfã, o `byteStride` era
ignorado e o `completed` aceitava `outputs={}`/futuro.
`scripts/guarda_snapshot_v45.py`
(`40d410172f189498c9fe5b3eac93ef0ee06487ca4f07971bf549ace11f9f718a`)
fecha esses furos, **provados importando a guarda v44 sobre o mesmo
sintético** (v44 libera, v45 bloqueia exit2):
1. **Extra recursivo de entrega**: `out/**` e `sheets/**` recursivo,
   qualquer `.glb`/`.png` fora do manifesto bloqueia (GLB em
   `out/sub/`, folha em `sheets/sub/` e PNG `out/render_extra.png`
   sem "folha" no nome liberavam); raiz segue nível superior
   (`.glb` qualquer, `.png` só `folha*`); diretório/subdiretório de
   entrega symlink também bloqueia.
2. **proj/renders avaliados e mantidos fora, sem falso positivo**:
   nas frentes reais são trabalho — mãos v16 `proj/` 11 GLB/45 PNG
   e `renders/` 182 PNG, braços v7 `proj/` 4/13 e `renders/` 29,
   unificado v11 `proj/` 2/13 e `renders/` 47, e a raiz tem PNG de
   referência (`v30_f080.png`). Varrer `proj/`/`renders/` ou todo
   PNG da raiz bloquearia fechamento legítimo para sempre; o limite
   é declarado e provado por sintético que libera nas duas guardas
   (`avaliado_proj_renders_raiz_ref_fora_sem_falso_positivo`). O que
   dá para fechar sem falso positivo é o item 1: entrega é
   `out/`/`sheets/`/raiz, trabalho é `proj/`/`renders/`.
3. **POSITION de verdade**: `componentType` FLOAT (5126),
   `count>=3` e `min`/`max` de 3 finitos com `min<=max` (exigência
   da spec glTF); ubyte, count=1 e sem min/max liberavam.
4. **Mesh referenciada**: `scene` válida → `scenes[].nodes` →
   `nodes[].mesh`; mesh órfã sem scene/nodes (nada renderiza)
   liberava.
5. **byteStride conferido**: 4..252 múltiplo de 4 e extent
   `ao+(count-1)*stride+elem` dentro do bufferView; stride 100
   estourando um bufferView de 36B passava no cálculo tight.
6. **Checkpoint `completed` com saída e tempo reais**: `outputs`
   não-vazio e `0<finished_at<=updated_at+300`; `outputs={}` e
   `finished_at` 100000s no futuro liberavam. Kit real e barriga
   v19 `done` satisfazem (outputs>=1, finished<=updated).

Herda da v44/v43: GLB com mesh, data-URI conferido, DONE exato,
JSON finito, `completed` real, leitura `O_NOFOLLOW`, formato
`MANIFESTO.json` conferível + `RELATORIO.md` em diretório
versionado, fila 3×, GLB único autocontido no unificado (máx 1 nas
demais), folha ≥320×240 PNG spec estrito alfa-correto tRNS +
alfa255≥0,5, estatísticas exatas ≤4MP, tetos pré-leitura, manifesto
canônico conjuntos idênticos, anti-symlink/hardlink/alias,
duplicata intra+entre frentes, leitura única+dupla, digest vinculado
ao código da guarda, bloqueado não autoriza depois, liberado só com
`verificar(digest)` idêntico antes de cada Godot, exit 0/2.
Pré-checagem sintética **antes** do snapshot único.

**Testes sintéticos 76/76** (`scripts/preparo_v45.py`
`83055ca54fc3f1a7f7521881392486bd481b49e1e58e49e26327c2efcd1bf2a8`,
trio+barriga falsos em tmp, reais intocados): liberado txt,
determinismo, digest vinculado; formato JSON lista/dict/misto-barriga
libera v44+v45; 15 riscos JSON/relatório bloqueiam; **furos v44
provados (10)**: GLB extra `out/sub/`, folha extra `sheets/sub/`,
PNG extra `out/` sem folha no nome, POSITION ubyte, POSITION
count=1, POSITION sem min/max, mesh órfã sem scene, byteStride
estourando bufferView, checkpoint `outputs={}`, checkpoint
`finished_at` futuro; **avaliado (1)**: proj/renders/raiz-referência
liberam nas duas; **regressão v44/v43**: 8 furos v43, fila surge
depois, DONE embutido, checkpoint mínimo/chave duplicada, GLB uri
externa/buffers>BIN/asset 2.x, relatório gigante, manifesto extra
divergente, `RELATORIO.md` extra, folha alfa128, folha duplicada
intra, alias symlink, sem/dois GLB, thumbnail, status/front_id,
folha idêntica entre frentes, hardlink, diretório symlink, barriga
aberta, folha branca/paleta-tRNS, duplicata, DONE substring, folha
fora do manifesto, mutação, fila ocupada, leitura rasgada, snapshot
velho, IHDR gigante, PNG trailing/texto.

## Limites honestos
`proj/`/`renders/` continuam fora da varredura por decisão provada
(item 2): um GLB/folha de entrega escondido lá não é nomeado — a
ambiguidade só fecha se as frentes adotarem `out/`/`sheets/` como
única entrega (decisão de adoção pendente, não presumida). GLB com
POSITION float referenciado não prova malha/pose certa (1 triângulo
passa) — só o julgamento visual (manual, Lucas) pega. A varredura
recursiva pode exigir listar PNGs auxiliares em `out/`/`sheets/` ao
fechar ou movê-los para `proj/`/`renders/`. `completed` completo é
forjável por quem escreve os campos certos; hash não prova autoria
nem frescor. Folha variada ≥320×240 de outra pose passa. Limiares
pendentes de adoção. >4MP volta à amostra passo fixo. Leitura dupla
não vê ABA; fila `/proc` é fotografia (exe renomeado escapa, sem
lock do projeto). Endurecer a guarda não aproxima o render: o
gargalo é braços/mãos/unificado fecharem com GLB único com mesh +
folha, a barriga fechar a folha no manifesto, e a fila liberar.

## Base e contrato
Original v44 relido e conferido por hash integral antes de
reutilizar: RELATORIO
`4e8a28e9f20c9f3533da2916bba509c1257f748ae2c92752206fd646cac004d5`,
MANIFESTO `5f449ef4a9f045378f3f0956e89bb4d465ad1d1227bd5a64066ae03f5b60660b`
íntegro 17/17, contrato
`2dad4096238284c038897a3ce2136634f624263e9a1399f15bc0d3833e83b002`,
checkpoint `a40c91e38062f029ff0ded3eae13a2e0fc2e3aab095bde46e219916d99215a8a`,
DONE `3204ca1bd2134d2e02cf15d89d132c76ea8b9b7f4fd37c13aab5a08da8c79b33`,
guarda v44 `3281ab4b2f304532cbdb69b953b1066efc26621efc5a51f17c1a0f3aefada7ea`,
snapshot v44 bloqueado exit2 digest
`5011607aa9ee4c490a1b35bb74e7b18fb11ac82f68acab64ffccd3992b1b598c` fila3,
testes 65/65, dose não presumida; v43 RELATORIO
`eb04764edfe94ea3f7456a5a78bccf1f9ed09549f83fb263e2cda85405981fb6`,
MANIFESTO `997cb5a1451b5c96ceaeff00aadc753665f81851c3f2637ae75e12e1c102a656`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v45 e receita byte-idênticos aos da v44/v43 (original
`d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06`,
blend `939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d`,
quintico `b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90`,
centroplano `d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551`,
receita `9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b`).
`contrato_v45.json`
(`8cf98ed2a66f095c262091cf507d969db251d66dc8144c92982d8c5b34b97c7a`):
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
`d925b44b828b841d4e2bdf5786583adc3e562044c51341a638851ecdfa1fa0c5`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v45
(extra recursivo `out/**`+`sheets/**`, POSITION float/count/min-max,
mesh referenciada, byteStride, completed outputs/finished) como
padrão das próximas frentes squeeze (recomendado: sim, substitui a
v44 — com o cuidado de que fechar frente com PNG auxiliar em
`out/`/`sheets/` passa a exigir listá-lo no manifesto ou movê-lo
para `proj/`/`renders/`, que seguem fora por falso positivo
provado); trio fechar com GLB único com mesh e folha PNG completa
não-branca ≥320×240 dentro do diretório e no manifesto (txt ou
JSON), barriga v19 fechar a folha. Próxima frente: capturar snapshot
novo; se liberado, executar o contrato e entregar folha V30 lado a
lado sem roupa com zoom x=0/±h/2, `max_local` remedido e julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados,
sem passar ao 0.2.

## Aprendizado
1. Varredura de entrega só no nível superior é convite a subpasta:
   `out/sub/modelo_extra.glb` liberava com "GLB único" no manifesto.
2. Nem todo limite se fecha varrendo mais: `proj/`/`renders/` têm
   centenas de arquivos de trabalho reais (mãos: 182 PNG em
   `renders/`); varrer tudo trocaria ambiguidade por falso positivo
   permanente — o fechamento certo é recursivo só onde é entrega.
3. Mesh sem scene/nodes e POSITION ubyte/count=1/sem min-max eram
   "GLB com mesh" só no envelope: conteúdo mínimo conferível inclui
   ser referenciado e ter a forma que a spec exige.
4. `byteStride` ignorado subestima o extent do accessor: o cálculo
   tight liberava leitura fora do bufferView.
5. O gargalo continua fora da guarda: trio aberto + folha da barriga
   v19 + fila ocupada bloqueiam igual com guarda fraca ou forte —
   snapshot novo, sem polling, quando fechar.
