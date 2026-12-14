# v42 squeeze guarda: snapshot NOVO único anti-TOCTOU BLOQUEADO exit2 (trio+barriga sem fechamento hash+folha+GLB, fila 3 Godot) — guarda endurecida GLB-único/checkpoint-real/folha-mínima provada 49/49 offline com furos da v41 demonstrados (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto/nádegas domo (baixa prioridade, `nice`). H16 perfeito disp0 não
iterado, tL rejeitado/pré-tL preservado, vestido ok. Nascimento pelo
kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v42-2026-12-14`,
`--raiz ~/workspace/scratch`, `--validar --estrito` ok antes e depois
de editar as etapas, `plan`/`run`/`mark` com etapa manual declarada;
checkpoint/DONE nunca editados à mão, biblioteca única não
copiada/forkada). **Sem avanço visual** — frente de guarda offline,
scratch, não integrada; nenhum GLB vivo empilhado.

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `9af45d1b9d6333e4faabb0027400e90db4baad04a7d863ee7ae00d9c1b18304a`,
capturado em 2026-12-14T19:45:27.893959+00:00, leitura dupla
consistente, próprios ok. Interpretação do trio da tarefa ("trio
unificado/barriga/squeeze"): braços v7/mãos v16/unificado v11 (trio
histórico do squeeze, indent real) **+ barriga-umbigo v15** como
dependência obrigatória; squeeze v41 fechada conferida por hash na
etapa 01. Estado no snapshot: braços v7 e unificado v11 com
checkpoint `running`, sem DONE/MANIFESTO/RELATORIO da versão/folha
fechada, unificado ainda com **0 linha `.glb`** (GLB único não
fechado); mãos v16 sem checkpoint/DONE/MANIFESTO/RELATORIO/folha;
barriga v15 com `MANIFESTO.json` em formato JSON (não o txt
sha256sum que a guarda lê) e `RELATORIO.md` sem versão no nome, sem
folha fechada no formato da guarda. Fila: 3 processos Godot em
`/proc` (`res://render_perna.gd`, `res://render_v11.gd`,
`res://render_v7.gd`). Sem polling e sem re-checagem após o offline:
se fechar depois, este snapshot **não** autoriza; exige snapshot
novo em frente nova. Nenhum Godot nesta frente, nada
compilado/renderizado/adotado.

## O que a v42 entregou (offline novo, não repete a v41)
A v41 provou alfa-correto (tRNS + estatísticas só sobre opacos,
43/43), mas fechava o trio **sem nenhum GLB**, com GLB falso ou
vários, folha thumbnail 64×48, sem `checkpoint.json` (DONE qualquer
não-vazio) ou checkpoint arbitrário, mesma folha copiada nas três
frentes, manifesto com path não-canônico duplicando o arquivo,
folha hardlink de fora e diretório do trio symlink.
`scripts/guarda_snapshot_v42.py` fecha esses furos, **provados
importando a guarda v41 sobre o mesmo sintético** (v41 libera, v42
bloqueia exit2):
1. **GLB único válido**: unificado exige exatamente 1 linha `.glb`
   no manifesto, GLB estruturalmente válido sobre os mesmos bytes do
   hash (magic `glTF`, versão 2, length==bytes, chunks até EOF, 1º
   chunk JSON com `asset.version` 2.x, no máximo 1 BIN); demais
   frentes no máximo 1 (ambiguidade bloqueia; 0 libera — só o
   unificado exige).
2. **Folha mínima ≥320×240** (thumbnail variada não fecha).
3. **Checkpoint real**: `checkpoint.json` obrigatório, JSON com
   `status=done` e `front_id`==diretório, DONE token==sha256 dele.
4. **PNG spec estrito**: PLTE proibida em color_type 0/4, PLTE
   ≤2^bit_depth entradas no tipo 3, chunk crítico desconhecido
   invalida, tipo de chunk só letras com bit reservado maiúsculo,
   IDATs consecutivos, ancillary singleton não duplica.
5. **Manifesto canônico**: path `./`/`//`/`/./`/backslash invalida
   (mesmo arquivo 2× sob grafias distintas não passa).
6. **Arquivo regular de verdade**: symlink (mesmo para dentro),
   hardlink (`nlink>1`) e diretório da frente symlink invalidam.
7. **Duplicata entre frentes**: folha/GLB/relatório byte-idênticos
   em 2+ frentes invalidam.
8. **Leitura única por arquivo**: hash e parse PNG/GLB sobre os
   mesmos bytes (a v41 relia para `png_info` depois de hashear).
9. **Digest vinculado ao código da guarda**: sha256 de
   `guarda_snapshot_v42.py`
   (`44ce95cb4628a1585bd4bf6bce92ba9b1525f8c05516a65fef01acdfa4866755`)
   entra no próprio/material — verificar com guarda editada muda o
   digest.
10. **Estatísticas exatas até 4MP** (a v41 amostava passo fixo
    >262144px: folha 1024×512 metade branca/metade gradiente
    alinhada ao passo lia cores=1 e bloqueava folha boa; a v42 lê
    exata, cores=65537, dominante=0,5) e **tetos anti-bomba** antes
    de descomprimir (dimensão/pixels/raw; IHDR 100000×100000
    invalida em ~0s — a v41 alocaria `h` linhas em
    `_linhas_esperadas`, não executada nesse caso).

Herda da v41/v40/v39/v38/v37: alfa-correto tRNS, estatísticas só
sobre opacos, unfilter, Adam7, PLTE, leitura dupla, digest canônico,
anti-symlink, anti-duplicata intra-manifesto, DONE-token, bloqueado
não autoriza depois, liberado só com `verificar(digest)` idêntico
antes de cada Godot, exit 0/2. Pré-checagem sintética **antes** do
snapshot único (bug de teste não queima a captura — a v41 capturava
antes dos testes).

**Testes sintéticos 49/49** (`scripts/preparo_v42.py`, trio+barriga
falsos em tmp, reais intocados): liberado sintético GLB-único
320×240, determinismo, digest vinculado à guarda; **furos v41
provados (16)**: sem GLB/GLB falso/dois GLB no unificado, thumbnail
64×48, sem checkpoint, status `running`, `front_id` errado, folha
idêntica entre frentes, manifesto não-canônico, hardlink, diretório
symlink, barriga aberta com trio v41 fechado, PLTE em cinza, chunk
crítico desconhecido, IDAT não-consecutivo, amostragem periódica;
**novos v42**: GLB válido/inválido direto, teto anti-bomba, braços
sem GLB libera/dois GLB ambíguo bloqueia; **regressão alfa-correto
v41**: sólida branca/transparente/paleta-tRNS-alfa0/RGB-tRNS-60%/
opaco-sólido+transparente-gradiente bloqueiam, paleta-tRNS-255/
opaco-gradiente+transparente-sólido/Adam7/paleta liberam, filtros
Sub/Up/Average/Paeth, tRNS malformado, PNG completa
(truncada/trailing/texto/CRC), cinza16 tRNS amostra crua, symlink,
duplicata, DONE substring, mutação, fila ocupada, leitura rasgada,
folha fora do manifesto, snapshot velho não autoriza.

## Limites honestos
**Formato de fechamento divergente bloqueia por formato, não por
conteúdo**: a barriga v15 tem `MANIFESTO.json` (JSON path/sha256/
bytes, conferível em princípio) e `RELATORIO.md` sem versão — a
guarda só lê manifesto txt sha256sum e `RELATORIO*<versão>*.md`, logo
não fecha mesmo se o conteúdo estiver íntegro. Aceitar
`MANIFESTO.json` + relatório sem versão dentro de diretório já
versionado é decisão da próxima frente (não presumida aqui, e trocar
a guarda agora queimaria o snapshot único). GLB estrutural válido
não prova malha/pose certa; folha variada ≥320×240 de outra pose
passa — só o julgamento visual (manual, Lucas) pega. Limiares
(tamanho mínimo, não-branca, tetos, GLB só no unificado) são decisão
pendente de adoção. >4MP volta à amostra passo fixo. Hash não prova
autoria (trio falso auto-consistente passa). Leitura dupla não vê
ABA; fila `/proc` é fotografia (exe renomeado escapa, sem lock do
projeto). Endurecer a guarda não aproxima o render: o gargalo é o
trio+barriga fechar no formato conferível e a fila liberar.

## Base e contrato
Originais v41/v40 relidos e conferidos por hash integral antes de
reutilizar: v41 RELATORIO
`9a3132ade1e8c07f169e22f873bad712f8a392ff6a68d227f64d8177bcf037e9`,
MANIFESTO `0792e40d5779a62f6d0308ce22ca18a1d17d47372675fe433d26055f7d482264`
íntegro 17/17 (17 ok/0 bad/0 miss), checkpoint
`c309dabd49e8243af402d0da02672458c4caffe5b40eafa376165241a70c9f6a`,
contrato `389cbed0f992c50ddd7068e31c333cdf5f9f844c14e3aab1496c4126a5fa6945`,
guarda v41 `9250758f65daf4eb45176f350da904dc629563597237f0b22ae7210f801c39bd`,
snapshot v41 bloqueado exit2, alfa-correta 43/43, dose não presumida;
v40 RELATORIO
`fd6e4e34869a6e30ae70511121e3cfa1e619449aa70efed2e16290d1f0b06eb3`,
MANIFESTO `040697886e06eaea2d9c63b577ac0f35cba713d40ba5363ba8426267206651b9`
íntegro 17/17. Histórico: squeeze não drop-in sobre H16/unificado,
centros re-autorados, `max_local` provisório dose0,5/1 4,85/9,69,
blend smoothstep reduz salto x=0, resíduo x=0 0,2279 intrínseco,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo, h=0,01/0,02/peso/Q18/tdose abertos, nada adotado.
Shaders v42 e receita byte-idênticos aos da v41 (original
`d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`, centroplano
`d723a640…`, receita `9f10982e…`; hashes integrais no manifesto).
`contrato_v42.json`
(`91e3a3c2abf52193ccc40ee90e09de3042b024562466fc85ad8ef19788847eda`):
executar dose0/0,5/1 h=0,01/0,02 zoom x=0/±h/2 somente com snapshot
futuro liberado + `verificar(digest)` idêntico antes de cada Godot,
indent real H16, GLB único do unificado por hash integral, um
Godot/projeto via `/proc` nunca pkill amplo, shader só
`body.011`/`titjob_OH`, hide somente `dress_001*`+`panties_001*`
(nunca `body_010*` normativo, DIAG rotulado), reimportar, mtime
render×GLB×`.scn`, folha V30 lado a lado sem roupa ou sem
equivalente direto, olhar a folha, `max_local` remedido. Etapa
manual de julgamento visual declarada: **sem render/sem julgamento
novo** (`out/julgamento.md`).

## Decisão pendente / próximo passo
Pendente, não presumido: dose/Q18/tdose/h/peso (cúbico × cp50 ×
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v42
(GLB-único/checkpoint-real/folha-mínima/spec-estrito) e dos limiares
como padrão das próximas frentes squeeze (recomendado: sim,
substitui a v41 sem custo quando bloqueada); **formato de
fechamento**: aceitar `MANIFESTO.json` + `RELATORIO.md` sem versão
(barriga v15) ou exigir manifesto txt + relatório versionado de
todas as frentes — decidir antes do próximo snapshot, senão frente
fechada em formato divergente bloqueia para sempre; trio+barriga
fechar com GLB único válido e folha PNG completa não-branca
≥320×240 dentro do diretório e no manifesto. Próxima frente:
capturar snapshot novo; se liberado, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0/±h/2, `max_local`
remedido e julgamento manual. Lucas/PC/S25 portão final; 0.1 só com
prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. Furo provado vale mais que furo declarado: importar a guarda
   anterior sobre o mesmo sintético (v41 libera × v42 bloqueia)
   transforma "endureci" em evidência executável — 16 casos.
2. A condição da tarefa ("GLB único/hash integral") não estava na
   guarda: o trio fechava sem GLB nenhum. Critério de liberação tem
   de ser código, não prosa do contrato.
3. Guarda estrita demais no formato vira bloqueio falso: manifesto
   JSON conferível e relatório sem versão em diretório versionado
   (barriga v15) não fecham — formato aceito é decisão explícita da
   próxima frente, não acidente da regex.
4. Pré-checar sintéticos antes do snapshot único protege a decisão:
   bug de teste não queima a captura real (a v41 capturava antes).
5. O gargalo não é a guarda: trio+barriga sem fechamento no formato
   conferível + fila ocupada (3 Godot) bloqueiam igual com guarda
   fraca ou forte — snapshot novo, sem polling, quando fechar.
