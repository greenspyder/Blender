# v40 squeeze guarda: snapshot NOVO único anti-TOCTOU BLOQUEADO exit2 (trio sem fechamento hash+folha, fila 6 Godot) — guarda endurecida folha-não-branca pixels-reconstruídos provada 28/28 offline (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto. H16 perfeito disp0 não iterado, tL fora, vestido ok.
Nascimento pelo kit v3 (gerador `gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v40-2026-12-14`,
`--validar --estrito` ok antes e depois de editar as etapas,
`plan`/`run`/`mark` com etapa manual declarada; checkpoint/DONE
nunca editados à mão, biblioteca única não copiada/forkada).

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `46aecf001895634fedc57819f7350b6c5ab27493930f00c8395ea5c2302902e1`,
capturado em 2026-12-14T19:21:00.869405+00:00, leitura dupla
consistente, próprios ok. Trio braços v7/mãos v16/unificado v11, os
três: sem RELATORIO da versão, sem DONE, sem MANIFESTO e sem folha
.png PNG-completa não-branca fechada no manifesto. Fila: 6 processos
Godot em `/proc` (`--import`, `res://render_perna.gd`,
`res://render_rosto_v4.gd`, `res://render_v18.gd`,
`res://tools_proto/proto_harness.gd`,
`res://tools_proto16/probe_skin.gd`). Sem polling e sem re-checagem
após o offline: se o trio fechar depois, este snapshot **não**
autoriza; exige snapshot novo em frente nova. Nenhum Godot nesta
frente, nada compilado/renderizado/adotado.

## O que a v40 entregou (offline novo, não repete a v39)
A v39 provou PNG completa decodificável (chunks/CRC/IDAT/scanlines/
IEND, 18/18), mas declarou o limite: "filtros são validados como
byte 0–4, não aplicados (pixel não é reconstruído)" e "PNG completa
prova formato/integridade, não conteúdo" — uma folha sólida em
branco/preta, quase vazia ou totalmente transparente (render
falhado, placeholder) passava. `scripts/guarda_snapshot_v40.py`
fecha esse limite — folha só fecha se for **PNG completa
não-branca, com pixels reconstruídos**:
1. **Unfilter aplicado** (None/Sub/Up/Average/Paeth, `prev` zerado
   a cada passe Adam7, bpp pela spec), PLTE mapeada (índice fora da
   paleta bloqueia), bit_depth 1/2/4/8/16 (16-bit pelo byte alto,
   <8-bit desembrulhado MSB).
2. **Estatísticas** sobre amostra determinística de até 262144
   pixels reconstruídos entram no digest: cores únicas, fração da
   cor dominante, desvio-padrão de luminância, fração de opacos.
3. **Limiares não-branca**: ≥16 cores únicas, dominante ≤98%,
   desvio de luminância ≥2,0 (0–255), ≥50% pixels opacos
   (alfa≥128; sem alfa = opaco). Herda da v39/v38/v37: leitura
   dupla (rasgada invalida), digest canônico sem mtime/pid/relógio,
   anti-symlink realpath, anti-duplicata, DONE-token, bloqueado não
   autoriza depois, liberado só com `verificar(digest)` idêntico
   antes de cada Godot, exit 0/2.

**Testes sintéticos 28/28** (`scripts/preparo_v40.py`, trio falso em
tmp, trio real intocado): liberado sintético não-branca (gradiente
64×48), determinismo; **novos v40 (10)**: sólida branca bloqueia,
quase-branca de 1 pixel bloqueia (cores=2, dominante=0,999674),
transparente com RGB variado bloqueia (opacos=0), gradiente
codificado Sub libera (sem unfilter o raw teria <16 cores — prova
que o filtro é aplicado), Up/Average/Paeth liberam, Adam7 gradiente
libera e Adam7 sólida bloqueia, paleta gradiente libera e paleta
sólida bloqueia, 16-bit gradiente libera; **regressão v39 (6)**:
truncada após IHDR, CRC do IDAT, zlib corrompido com CRC
recalculado, scanline curta, trailing após IEND, filtro inválido;
**regressão v38/v37 (10)**: folha falsa, IHDR CRC errado, symlink
escape, duplicata, DONE substring-não-token, mutação de RELATORIO,
fila ocupada exit2, leitura rasgada, folha fora do manifesto,
snapshot velho não autoriza após fechar.

## Limites honestos
Não-branca prova variação de pixels, não conteúdo: folha variada de
outra pose/errada passa — só o julgamento visual da folha (manual,
Lucas) pega isso. Folha legítima quase monocromática (<16 cores ou
dominante >98%) bloquearia — os limiares são decisão pendente de
adoção, não presumidos; folha real de renders+V30 tem milhares de
cores, mas isso é expectativa, não medição nesta frente. `tRNS` é
ignorado (transparência via tRNS não entra nos opacos). Amostra de
até 262144 pixels estima dominante/desvio (determinística, passo
fixo); custo O(bytes da folha) por passa em Python puro. Hash prova
integridade, não autoria (trio falso auto-consistente passa).
Leitura dupla não vê ABA; fila `/proc` é fotografia (janela residual
sem lock do projeto). Endurecer a guarda não aproxima o render: o
gargalo continua sendo o trio fechar e a fila liberar.

## Base e contrato
Originais v39/v38 relidos e conferidos por hash integral antes de
reutilizar: v39 RELATORIO
`74d910ffeebaf048242d5b3eb3032887c9986295a60ef3019aa377543ec0ab4a`,
MANIFESTO `d45fb9844145e7b04293cedffde4dc64c038655fb0096c645966ebf3a47bdecb`
íntegro 17/17, checkpoint
`c7cd082d7e0218d2840587afeb7147ed828c148c8864f7284a14006704e972bf`,
snapshot v39 bloqueado
`72a80581afe5a6339c7cd204fec7983b6b385036cd38d66b8e8c374bdebfdfd6`
(trio sem fechamento, fila 3 Godot, testes 18/18); v38 RELATORIO
`8207a8cb9267022e3f30f5dc5c46451873711c5e06cce065d396e5d2a1547893`,
MANIFESTO `96a079f6d3e77621030632de7a52a6c8a2b6aedd4044016b07901aa296753f33`
íntegro 17/17 — resíduo de gradiente x=0 0,2279 intrínseco
(dw/dx=0), `max_local` provisório dose1 9,69 / dose0,5 4,85,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo. Shaders v40 e receita byte-idênticos aos da v39
(original `d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`,
centroplano `d723a640…`, receita `9f10982e…`; hashes integrais no
manifesto). `contrato_v40.json`
(`8d34cd95ba6b54663bd2052b3b73548c776245a22eb0bb63ced146cb802d8545`):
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
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v40
e dos limiares não-branca como padrão das próximas frentes squeeze
(recomendado: sim, substitui a v39 sem custo quando bloqueada);
trio fechar com folha PNG completa não-branca dentro do diretório e
no manifesto. Próxima frente: capturar snapshot novo; se liberado,
executar o contrato e entregar folha V30 lado a lado sem roupa com
zoom x=0/±h/2, `max_local` remedido e julgamento manual.
Lucas/PC/S25 portão final; 0.1 só com prints fiéis julgados, sem
passar ao 0.2.

## Aprendizado
1. Limite declarado de uma guarda é a especificação da próxima:
   "pixel não reconstruído" virou critério executável (unfilter,
   Adam7, PLTE, estatísticas) com 10 testes que a v39 liberaria ou
   não distinguia.
2. Formato íntegro ≠ imagem presente: render falhado gera PNG
   perfeita e vazia — variação/opacidade dos pixels é uma camada
   distinta de CRC+decode, e o teste Sub prova a reconstrução
   (raw com <16 cores, reconstruído gradiente).
3. O gargalo não é a guarda: trio sem fechamento + fila ocupada
   (6 Godot) bloqueiam igual com guarda fraca ou forte — snapshot
   novo, sem polling, quando o trio fechar.
