# v39 squeeze guarda: snapshot NOVO único anti-TOCTOU BLOQUEADO exit2 (trio sem fechamento hash+folha, fila 3 Godot) — guarda endurecida PNG-completa-decodificável provada 18/18 offline (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto. H16 perfeito disp0 não iterado, tL fora, vestido ok.
Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v39-2026-12-14`,
`--validar --estrito` ok antes e depois de editar as etapas,
`plan`/`run`/`mark` com etapa manual declarada; checkpoint/DONE
nunca editados à mão, biblioteca única não copiada/forkada).

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `72a80581afe5a6339c7cd204fec7983b6b385036cd38d66b8e8c374bdebfdfd6`,
capturado em 2026-12-14T19:16:10.670638+00:00, leitura dupla
consistente, próprios ok. Trio braços v7/mãos v16/unificado v11, os
três: sem RELATORIO da versão, sem DONE, sem MANIFESTO e sem folha
.png PNG-completa fechada no manifesto. Fila: 3 processos Godot em
`/proc` (`res://render_v18.gd`, `res://tools_costura/harness.gd`,
`res://tools_proto16/harness.gd`). Sem polling e sem re-checagem
após o offline: se o trio fechar depois, este snapshot **não**
autoriza; exige snapshot novo em frente nova. Nenhum Godot nesta
frente, nada compilado/renderizado/adotado.

## O que a v39 entregou (offline novo, não repete a v38)
A v38 provou folha PNG de verdade (assinatura/IHDR/CRC/dimensões,
anti-symlink, anti-duplicata, DONE-token, 12/12), mas declarou o
limite: "IHDR é checado, IDAT não é decodificado (PNG truncada após
o IHDR passaria)". `scripts/guarda_snapshot_v39.py` fecha esse
limite — folha só fecha se for **PNG completa decodificável**:
1. **Todos os chunks** com CRC conferindo; IHDR primeiro e válido
   (bit_depth×color_type, compressão/filtro 0, interlace 0/1);
   PLTE antes do IDAT se color_type 3.
2. **IDAT descomprime exatamente** para as scanlines esperadas
   (largura/altura/bit_depth/color_type; passes Adam7 se
   interlace=1), com byte de filtro 0–4 em cada linha;
   descompressão limitada ao esperado+1 (anti-bomba zlib).
3. **IEND presente e nenhum byte após o IEND** (trailing bloqueia).
Dimensões, bit_depth, color_type, interlace, chunks e tamanhos
IDAT/raw entram no digest. Herda da v38/v37: leitura dupla
(rasgada invalida), digest canônico sem mtime/pid/relógio,
anti-symlink realpath, anti-duplicata, DONE-token, bloqueado não
autoriza depois, liberado só com `verificar(digest)` idêntico antes
de cada Godot, exit 0/2.

**Testes sintéticos 18/18** (`scripts/preparo_v39.py`, trio falso em
tmp, trio real intocado): liberado sintético, determinismo;
**novos v39 (6)**: truncada após IHDR bloqueia, CRC do IDAT errado
bloqueia, zlib corrompido com CRC do chunk recalculado bloqueia,
scanline curta (raw ≠ esperado) bloqueia, trailing após IEND
bloqueia, filtro de scanline inválido bloqueia; **regressão
v38/v37 (10)**: folha falsa, IHDR CRC errado, symlink escape,
duplicata, DONE substring-não-token, mutação de RELATORIO, fila
ocupada exit2, leitura rasgada, folha fora do manifesto, snapshot
velho não autoriza após fechar.

## Limites honestos
PNG completa prova formato/integridade, não conteúdo: folha PNG
real de outra pose/errada passa — só o julgamento visual da folha
(manual, Lucas) pega isso. Filtros são validados como byte 0–4,
não aplicados (pixel não é reconstruído; um raw com filtros válidos
mas pixels errados passa). Hash prova integridade, não autoria
(trio falso auto-consistente passa). Leitura dupla não vê ABA; fila
`/proc` é fotografia (janela residual sem lock do projeto). O
critério mais duro pode bloquear trio que a v38 liberaria se a
folha tiver trailing bytes ou IDAT não-canônico — intencional, mas
as frentes do trio devem fechar com folha PNG limpa dentro do
diretório e no manifesto. Endurecer a guarda não aproxima o render:
o gargalo continua sendo o trio fechar e a fila liberar.

## Base e contrato
Originais v38/v37 relidos e conferidos por hash integral antes de
reutilizar: v38 RELATORIO
`8207a8cb9267022e3f30f5dc5c46451873711c5e06cce065d396e5d2a1547893`,
MANIFESTO `96a079f6d3e77621030632de7a52a6c8a2b6aedd4044016b07901aa296753f33`
íntegro 17/17, checkpoint
`d7bd8da3f3f0698406be8c3ce820cff882349ae2beb171d2a22d1e3cdc791349`,
snapshot v38 bloqueado
`336d52c0f8312fad5d99c0ef9b10507e19f5bdd2577115e241c5e373f71c2cab`
(trio sem fechamento, fila 1 Godot perna, testes 12/12); v37
RELATORIO `4244d46a1431d597c4dad51090beec58331b0961b2d9df40b0aec88987c6b3dc`,
MANIFESTO `22e278abd0449052ae57826090a63b54e1e09760202bd92e55ed7fb0d89b0c4b`
íntegro 17/17 — resíduo de gradiente x=0 0,2279 intrínseco
(dw/dx=0), `max_local` provisório dose1 9,69 / dose0,5 4,85,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo. Shaders v39 e receita byte-idênticos aos da v38
(original `d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`,
centroplano `d723a640…`, receita `9f10982e…`; hashes integrais no
manifesto). `contrato_v39.json`
(`b2b2b3be009d32b790bbba60a4ec66201963645987f04b43b31913f79d458ec4`):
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
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v39
como padrão das próximas frentes squeeze (recomendado: sim,
substitui a v38 sem custo quando bloqueada); trio fechar com folha
PNG completa dentro do diretório e no manifesto. Próxima frente:
capturar snapshot novo; se liberado, executar o contrato e entregar
folha V30 lado a lado sem roupa com zoom x=0/±h/2, `max_local`
remedido e julgamento manual. Lucas/PC/S25 portão final; 0.1 só com
prints fiéis julgados, sem passar ao 0.2.

## Aprendizado
1. Limite declarado de uma guarda é a especificação da próxima:
   "IDAT não decodificado" virou critério executável (chunks/CRC,
   zlib, scanlines, IEND) com 6 testes que a v38 liberaria.
2. CRC de chunk não é integridade de conteúdo: zlib corrompido com
   CRC recalculado só cai decodificando — hash+CRC+decode são três
   camadas distintas.
3. O gargalo não é a guarda: trio sem fechamento + fila ocupada
   bloqueiam igual com guarda fraca ou forte — snapshot novo, sem
   polling, quando o trio fechar.
