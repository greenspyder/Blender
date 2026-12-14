# v41 squeeze guarda: snapshot NOVO único anti-TOCTOU BLOQUEADO exit2 (trio sem fechamento hash+folha, fila 5 Godot) — guarda endurecida alfa-correto (tRNS + estatísticas só sobre opacos) provada 43/43 offline (sem compilar/renderizar/adotar, sem integração/commit/push, dose/Q18/tdose/h/peso NÃO presumidos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Guarda Fidelidade V30 sem competir com perna/braços/mãos/rosto/círculo
preto (baixa prioridade, `nice`). H16 perfeito disp0 não iterado, tL
fora, vestido ok. Nascimento pelo kit v3 (gerador
`gerar_frente_v3.py`,
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
destino `~/workspace/scratch/titjob-squeeze-v41-2026-12-14`,
`--raiz ~/workspace/scratch`, `--validar --estrito` ok antes e depois
de editar as etapas, `plan`/`run`/`mark` com etapa manual declarada;
checkpoint/DONE nunca editados à mão, biblioteca única não
copiada/forkada).

## Pergunta e resposta
O snapshot novo libera executar o contrato dose0/0,5/1
h=0,01/0,02 zoom x=0/±h/2? **Não — bloqueado, exit2 da guarda**:
digest `a99d1dfa33c6af4e338f9db25570d0b93e008894eb02d3f13224c7df58ee62de`,
capturado em 2026-12-14T19:29:02.742051+00:00, leitura dupla
consistente, próprios ok. Trio braços v7/mãos v16/unificado v11, os
três: sem RELATORIO da versão, sem DONE, sem MANIFESTO e sem folha
.png PNG-completa não-branca fechada no manifesto. Fila: 5 processos
Godot em `/proc` (`--import`, `res://render_perna.gd`,
`res://render_rosto_v4.gd`, `res://tools_proto/proto_harness.gd`,
`res://tools_proto16/harness.gd`). Sem polling e sem re-checagem
após o offline: se o trio fechar depois, este snapshot **não**
autoriza; exige snapshot novo em frente nova. Nenhum Godot nesta
frente, nada compilado/renderizado/adotado.

## O que a v41 entregou (offline novo, não repete a v40)
A v40 provou folha não-branca com pixels reconstruídos (28/28), mas
declarou "`tRNS` é ignorado (transparência via tRNS não entra nos
opacos)" — e as estatísticas (cores/dominante/desvio) eram sobre
todos os pixels amostrados, então 51% opaco sólido + 49%
transparente variado inflava cores/desvio e liberava uma folha cuja
parte opaca é branca. `scripts/guarda_snapshot_v41.py` fecha os dois
limites de alfa — folha só fecha **alfa-correta**:
1. **tRNS aplicado**: paleta = alfa por índice; cinza/RGB = cor
   transparente comparada na amostra **crua** (16-bit inteiro, não o
   byte alto; <8-bit desembrulhado). tRNS malformado invalida a
   folha: duplicado, após IDAT, antes da PLTE, comprimento errado
   para o color_type, mais longo que a paleta, valor fora da faixa
   do bit_depth, ou em color_type 4/6 (que já tem alfa).
2. **Estatísticas só sobre opacos** (alfa≥128): cores/dominante/
   desvio contam só pixels opacos amostrados; `opacos_frac` segue
   sobre o total e `trns` entra nas estatísticas/digest. Limiares
   inalterados (≥16 cores opacas, dominante opaca ≤98%, desvio
   opaco ≥2,0, opacos ≥50%). Herda da v40/v39/v38/v37: unfilter
   aplicado, Adam7, PLTE, leitura dupla, digest canônico,
   anti-symlink, anti-duplicata, DONE-token, bloqueado não autoriza
   depois, liberado só com `verificar(digest)` idêntico antes de
   cada Godot, exit 0/2.

**Testes sintéticos 43/43** (`scripts/preparo_v41.py`, trio falso em
tmp, trio real intocado; pré-checagem sintética antes do snapshot
único para não queimá-lo com bug): liberado sintético, determinismo;
**novos v41 (15)**: paleta tRNS alfa0 bloqueia e alfa255 libera,
RGB tRNS 60% transparente bloqueia e cor ausente libera, cinza tRNS
60% bloqueia, cinza16 tRNS compara amostra crua (0x1234 opacos=0,
0x1235 mesmo byte alto opacos=1), opaco sólido+transparente
gradiente bloqueia (cores_opacas=1) e opaco gradiente+transparente
sólido libera, tRNS em color_type 6 / comprimento errado / após
IDAT / duplicado / antes da PLTE / maior que a paleta / valor fora
da faixa bloqueiam; **regressão v40 (10)** não-branca
(sólida/quase-branca/transparente/Sub/Up/Average/Paeth/Adam7/paleta/
16-bit), **v39 (6)** PNG completa, **v38/v37 (10)**.

## Limites honestos
Alfa correto prova opacidade/variação, não conteúdo: folha variada
de outra pose/errada passa — só o julgamento visual da folha
(manual, Lucas) pega isso. Folha legítima quase monocromática
bloquearia (limiares = decisão pendente de adoção, não presumidos).
Amostra de até 262144 pixels estima dominante/desvio (determinística,
passo fixo — padrão periódico alinhado ao passo pode enviesar);
custo O(bytes da folha) por passa em Python puro. Hash prova
integridade, não autoria (trio falso auto-consistente passa).
Leitura dupla não vê ABA; fila `/proc` é fotografia (janela residual
sem lock do projeto). Endurecer a guarda não aproxima o render: o
gargalo continua sendo o trio fechar e a fila liberar.

## Base e contrato
Originais v40/v39 relidos e conferidos por hash integral antes de
reutilizar: v40 RELATORIO
`fd6e4e34869a6e30ae70511121e3cfa1e619449aa70efed2e16290d1f0b06eb3`,
MANIFESTO `040697886e06eaea2d9c63b577ac0f35cba713d40ba5363ba8426267206651b9`
íntegro 17/17, checkpoint
`633ba1b9d45c27803d1b11ee29d6b71ca80f87fc3111d1e2192f0cf6c79fe6c3`,
contrato `8d34cd95ba6b54663bd2052b3b73548c776245a22eb0bb63ced146cb802d8545`,
snapshot v40 bloqueado (trio sem fechamento, fila 6 Godot, testes
28/28); v39 RELATORIO
`74d910ffeebaf048242d5b3eb3032887c9986295a60ef3019aa377543ec0ab4a`,
MANIFESTO `d45fb9844145e7b04293cedffde4dc64c038655fb0096c645966ebf3a47bdecb`
íntegro 17/17 — resíduo de gradiente x=0 0,2279 intrínseco
(dw/dx=0), `max_local` provisório dose1 9,69 / dose0,5 4,85,
ápices0, cúbico padrão, cp50 só se zoom x=0 mostrar vinco e
x=−h/2 limpo. Shaders v41 e receita byte-idênticos aos da v40
(original `d9a60262…`, blend `939b4b7d…`, quintico `b957797c…`,
centroplano `d723a640…`, receita `9f10982e…`; hashes integrais no
manifesto). `contrato_v41.json`
(`389cbed0f992c50ddd7068e31c333cdf5f9f844c14e3aab1496c4126a5fa6945`):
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
quintico só no zoom x=0/±h/2 com indent real); adoção da guarda v41
(alfa-correto) e dos limiares não-branca como padrão das próximas
frentes squeeze (recomendado: sim, substitui a v40 sem custo quando
bloqueada); trio fechar com folha PNG completa não-branca dentro do
diretório e no manifesto. Próxima frente: capturar snapshot novo;
se liberado, executar o contrato e entregar folha V30 lado a lado
sem roupa com zoom x=0/±h/2, `max_local` remedido e julgamento
manual. Lucas/PC/S25 portão final; 0.1 só com prints fiéis
julgados, sem passar ao 0.2.

## Aprendizado
1. Limite declarado de uma guarda é a especificação da próxima:
   "tRNS ignorado" virou critério executável (alfa por índice/cor
   transparente na amostra crua + malformado invalida), com 15
   testes que a v40 liberaria ou não distinguia.
2. Estatística sobre todos os pixels deixa o transparente votar:
   cores/desvio têm de ser da parte que se vê (opacos), senão
   gradiente invisível aprova folha opaca em branco.
3. Pré-checar os sintéticos antes do snapshot único protege a
   decisão da frente: bug de teste não queima a captura real.
4. O gargalo não é a guarda: trio sem fechamento + fila ocupada
   (5 Godot) bloqueiam igual com guarda fraca ou forte — snapshot
   novo, sem polling, quando o trio fechar.
