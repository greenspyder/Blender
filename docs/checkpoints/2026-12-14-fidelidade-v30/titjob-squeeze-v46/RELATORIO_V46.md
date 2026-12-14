# v46 squeeze guarda: snapshot NOVO único BLOQUEADO exit2 (trio sem fechamento, barriga v20 só sem folha, fila 4 Godot) — guarda endurecida checkpoint-amarrado-ao-front.json/GLB-triângulos-índices-POSITION-nos-dados/folha-duplicata-por-pixels/entrega-.gltf-.jpg-dirs provada 106/106 offline com 29 furos da v45 demonstrados e proj/renders/scripts/testes avaliados fora sem falso positivo (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, cap/bico tL rejeitado fora/pré-tL preservado, vestido ok.
Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v46-2026-12-14`,
`--tipo corpo`, `--raiz ~/workspace/scratch`, `--validar --estrito`
ok antes e depois de editar as etapas, `plan`/`run`/`mark` com etapa
manual declarada; checkpoint/DONE nunca editados à mão, biblioteca
única não copiada/forkada). **Sem avanço visual** — frente de guarda
offline, scratch, não integrada; nenhum GLB vivo empilhado.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `5f362f54ad9afe2e7f5aa9fe4878c096553d4fb609c894b884e4351be5cc7194`,
capturado em 2026-12-14T20:14:24.865267+00:00, leitura dupla
consistente, próprios ok, fila lida 3× (4/4/4, scripts
`res://render_perna.gd`, `res://render_v11.gd`, `res://render_v19.gd`,
`res://tools_proto17/harness.gd`). Dependências mais novas no
nascimento: braços v7/mãos v16/unificado v11 + **barriga-umbigo v20**
(uma versão mais nova que a v19 da v45); squeeze v45 fechada conferida
por hash na etapa 01. Estado no snapshot: braços v7 e unificado v11
com checkpoint `running`, sem DONE/MANIFESTO/RELATORIO/folha fechada,
unificado ainda com **0 linha `.glb`**; mãos v16 sem
checkpoint/DONE/MANIFESTO/RELATORIO/folha fechada (6 folhas em
`sheets/` fora de manifesto, nomeadas pela varredura); **barriga v20
com `MANIFESTO.json` (11 entradas, formato json, 0 erros) e
`RELATORIO.md` aceitos, checkpoint `done` real com DONE conferindo —
falta só a folha fechada no manifesto**, igual à v19 na v45 e **sem
falso positivo da amarração nova** (spec_hash/step_key/inputs/outputs
da barriga v20 conferem contra o `front.json` dela). Sem polling e
sem re-checagem após o offline: se fechar depois, este snapshot
**não** autoriza; exige snapshot novo em frente nova. Nenhum Godot
nesta frente, nada compilado/renderizado/adotado.

## O que a v46 entregou (offline novo, não repete a v45)
A v45 provou extra-recursivo/POSITION-float/mesh-referenciada/
byteStride/completed-outputs-finished (76/76), mas o checkpoint não
era amarrado ao `front.json`, o GLB podia ser POINTS/índices
inválidos/POSITION mentindo nos dados, a folha re-codificada
duplicava e a entrega escapava por extensão/diretório.
`scripts/guarda_snapshot_v46.py`
(`f4047bc1eeb7753fedb9eb98706a2407b861fe3a96957927d09a29f2e8ac9e7d`)
fecha esses furos, **provados importando a guarda v45 sobre o mesmo
sintético** (v45 libera, v46 bloqueia exit2):
1. **Checkpoint amarrado ao front.json como o kit**
   (`_done_ok`/`_verify`): `front.json` estrito com
   `front_id`=diretório, `spec_hash=sha256(canon(spec))`,
   `steps_declared`=[nomes do front.json], `params` iguais,
   `completed` inputs/outputs exatamente os declarados com hash dos
   arquivos reais, `key=step_key` recomputada, DONE `strip` ==
   sha256 do checkpoint exato (token isolado com lixo/prefixo
   liberava) e `updated_at`/`finished_at` não-futuros (>agora+300;
   ambos futuros coerentes passavam). Spec_hash/steps/key/inputs/
   outputs inventados e frente sem `front.json` liberavam.
2. **GLB superfície de verdade**: primitiva da mesh referenciada
   `mode` TRIANGLES (4/ausente; POINTS/LINES liberavam), índices
   SCALAR 5121/5123/5125 com valores < count do POSITION e count
   múltiplo de 3 (fora/float/não-múltiplo liberavam; sem índices,
   POSITION count%3==0), POSITION decodificado do BIN/data-URI:
   finito (NaN nos dados liberava), `min`/`max` conferindo com os
   dados (mentir liberava), não-degenerado (min==max nos 3 eixos
   liberava), não-`normalized`; node com `scale` zero bloqueia.
   **Correção de falso-negativo** (não afrouxar): mesh referenciada
   via `children` da cena (Armature/Blender) bloqueava na v45;
   a v46 percorre a hierarquia com anti-ciclo — provado por
   sintético que bloqueia na v45 e libera na v46
   (`avaliado_mesh_em_filho_libera_v46`).
3. **Folha duplicata por pixels**: hash dos pixels reconstruídos
   (linhas+dims+bitdepth+colortype+PLTE/tRNS) intra e entre frentes;
   re-codificada (tEXt/compressão, mesmos pixels, bytes diferentes)
   liberava. PLTE/tRNS entram no hash — índices iguais com paleta
   diferente não são a mesma folha (falso positivo provado e
   corrigido no sintético de paleta tRNS alfa255).
4. **Entrega sem evasão de extensão/diretório**: `.gltf` extra
   (raiz/out/sheets), `.jpg/.jpeg/.webp` extra em diretório de
   entrega, diretório de entrega com caixa/nome variante (`OUT/`,
   `Sheets/`, `entrega/`, `folhas/`, `output(s)/`, `delivery/`)
   liberavam; PNG quebrado listado no manifesto fora de
   folha/sheets e `.gltf` listado também. A v46 varre/bloqueia.
5. **proj/renders/scripts/testes avaliados e mantidos fora, sem
   falso positivo**: trabalho/fixtures reais; varrer bloquearia
   fechamento legítimo. Limite declarado e provado por sintético
   que libera nas duas guardas
   (`avaliado_proj_renders_raiz_ref_fora_sem_falso_positivo`, agora
   também com `scripts/fixture.png` e `testes/modelo_fixture.glb`).

Herda da v45/v44: extra recursivo `out/**`+`sheets/**`, POSITION
float/count/min-max, mesh referenciada, byteStride, completed
outputs/finished, GLB com mesh/data-URI conferido, JSON finito,
leitura `O_NOFOLLOW`, formato `MANIFESTO.json` conferível +
`RELATORIO.md` em diretório versionado, fila 3×, GLB único
autocontido no unificado (máx 1 nas demais), folha ≥320×240 PNG spec
estrito alfa-correto tRNS + alfa255≥0,5, estatísticas exatas ≤4MP,
tetos pré-leitura, manifesto canônico conjuntos idênticos,
anti-symlink/hardlink/alias, duplicata intra+entre frentes, leitura
única+dupla, digest vinculado ao código da guarda, bloqueado não
autoriza depois, liberado só com `verificar(digest)` idêntico antes
de cada Godot, exit 0/2. Pré-checagem sintética **antes** do
snapshot único.

**Testes sintéticos 106/106** (`scripts/preparo_v46.py`
`5d9ae7ba4c3331534c041f00dfa4b989d402d44650e5231ad695f5d53e218275`,
trio+barriga falsos kit-consistentes em tmp, reais intocados):
liberado txt, determinismo, digest vinculado; formato JSON
lista/dict/misto-barriga libera v45+v46; 15 riscos JSON/relatório
bloqueiam; **furos v45 provados (29)**: checkpoint spec_hash/steps/
output/key/input inventados, futuro coerente, sem front.json, params
divergente, DONE lixo/prefixo, GLB mode points/lines, índices
fora/float/não-múltiplo-3, POSITION NaN/minmax-mentindo/degenerado/
normalized, scale zero, count4 sem índices, folha re-codificada
entre/intra, `.gltf`/`.jpg` extra, dir `OUT/`/`entrega/`, PNG
quebrado e `.gltf` no manifesto; **avaliados (2)**: proj/renders/
scripts/testes/raiz-referência liberam nas duas, mesh em filho
libera só na v46; **regressão v45/v44**: furos v44 (extra subpasta,
POSITION ubyte/count1/sem-minmax, mesh órfã, byteStride, completed
vazio/futuro), furos v43, fila surge depois, DONE embutido,
checkpoint mínimo/chave duplicada, GLB uri externa/buffers>BIN/
asset 2.x, relatório gigante, manifesto extra divergente,
`RELATORIO.md` extra, folha alfa128, folha duplicada intra, alias
symlink, sem/dois GLB, thumbnail, status/front_id, folha idêntica
entre frentes, hardlink, diretório symlink, barriga aberta, folha
branca/paleta-tRNS, duplicata, DONE substring, folha fora do
manifesto, mutação, fila ocupada, leitura rasgada, snapshot velho,
IHDR gigante, PNG trailing/texto.

## Limites honestos
`proj/`/`renders/`/`scripts/`/`testes/` continuam fora da varredura
por decisão provada (item 5): um GLB/folha de entrega escondido lá
não é nomeado — a ambiguidade só fecha se as frentes adotarem
`out/`/`sheets/` como única entrega (decisão de adoção pendente, não
presumida). Checkpoint kit-consistente continua forjável por quem
escreve todos os campos certos a partir do `front.json` (hash não
prova autoria nem frescor); inputs fora da frente (`../`) são
hasheados como o kit faz — se a fonte mudar depois do fechamento, a
guarda bloqueia como o próprio kit bloquearia (refaz). GLB com
triângulos/POSITION conferido não prova malha/pose certa (1 triângulo
passa); `matrix` singular e `extensionsRequired` não conferidos;
folha variada ≥320×240 de outra pose e pixels iguais em outro
formato (RGB×RGBA255, interlace) passam — só o julgamento visual
(manual, Lucas) pega. Limiares pendentes de adoção. >4MP volta à
amostra passo fixo. Leitura dupla não vê ABA; fila `/proc` é
fotografia (exe renomeado escapa, sem lock do projeto). Endurecer a
guarda não aproxima o render: o gargalo é braços/mãos/unificado
fecharem com GLB único com mesh + folha, a barriga fechar a folha no
manifesto, e a fila liberar.

## Base e contrato
Original v45 relido e conferido por hash integral antes de
reutilizar: RELATORIO
`98ea3e4d675c25d0747ed6cf931c20d291c749cbf413c5868b6550ee2f2a4527`,
MANIFESTO `19338004ffe55fbc9ea128195fcb09e597a547c7931a1558cddb3826404361b5`
íntegro 17/17, contrato
`8cf98ed2a66f095c262091cf507d969db251d66dc8144c92982d8c5b34b97c7a`,
checkpoint `08c712b464f173ce562161e91ad5339a754aed9d478db9c4c9267187d54ec2f9`,
DONE `e952749d9fa14b13ebbd9b3a558b203918137cb4d0aaa9ee05c8f46c6fe60721`,
guarda v45 `40d410172f189498c9fe5b3eac93ef0ee06487ca4f07971bf549ace11f9f718a`,
snapshot v45 bloqueado exit2 digest
`3c15498807ad5b89922463a9b013f374afb96867ab1a919387eab8ba90970002` fila3,
testes 76/76, dose não presumida; v44 RELATORIO
`4e8a28e9f20c9f3533da2916bba509c1257f748ae2c92752206fd646cac004d5`,
MANIFESTO `5f449ef4a9f045378f3f0956e89bb4d465ad1d1227bd5a64066ae03f5b60660b`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v46 e receita byte-idênticos aos da v45/v44/v43 (original
`d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06`,
blend `939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d`,
quintico `b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90`,
centroplano `d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551`,
receita `9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b`).
`contrato_v46.json`
(`38ace164410c2f5a5a02ba23113866279e3da7fe01c159c457b27a945ee385ff`):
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
`4b72cc4981d94fa0c24afe16e3df614439c48ab1ad80a47287b7f04be9a32d1a`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v46
(checkpoint amarrado ao front.json, GLB triângulos/índices/POSITION
nos dados, folha duplicata por pixels, entrega .gltf/.jpg/dirs)
como padrão das próximas frentes squeeze (recomendado: sim, substitui
a v45 — frentes fechadas pelo kit já satisfazem, como a barriga v20
provou no snapshot real; fechamento manual sem `front.json` passa a
bloquear); trio fechar com GLB único com mesh e folha PNG completa
não-branca ≥320×240 dentro do diretório e no manifesto (txt ou
JSON), barriga v20 fechar a folha. Próxima frente: capturar snapshot
novo; se liberado, executar o contrato e entregar folha V30 lado a
lado sem roupa com zoom x=0/±h/2, `max_local` remedido e julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados,
sem passar ao 0.2.

## Aprendizado
1. Checkpoint "real" sem amarrar ao `front.json` é envelope:
   spec_hash/steps/key/outputs inventados liberavam com DONE
   conferindo — o kit já tinha a conferência (`_done_ok`), a guarda
   só não a repetia.
2. Mesh referenciada só na raiz da cena era falso-negativo contra
   GLB de Blender/Armature: endurecer sem corrigir isso bloquearia
   o unificado legítimo quando ele fechar.
3. Hash de pixels sem PLTE/tRNS confunde índices com imagem:
   paleta diferente com mesmos índices virou "duplicata" até o
   sintético de paleta provar o falso positivo.
4. POSITION com min/max no envelope não diz nada dos dados: NaN,
   min/max mentindo e ponto degenerado só aparecem decodificando
   o BIN — e índices/mode decidem se há superfície.
5. O gargalo continua fora da guarda: trio aberto + folha da barriga
   v20 + fila ocupada (4 Godot) bloqueiam igual com guarda fraca ou
   forte — snapshot novo, sem polling, quando fechar.
