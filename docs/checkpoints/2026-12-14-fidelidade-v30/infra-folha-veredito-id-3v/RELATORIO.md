# Relatório — infra 3v: guarda snapshot, recusa dois eixos (Godot estável 3, load1 desabando), adoção delta vs 3u

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline — **sem avanço visual nesta
frente**. Etapa manual/sem julgamento visual quando offline — nada foi
olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3u conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`8a4147794991e5a33b180243fcf8e8b7ee22b3f9b4daa47c7e1ead56284b697e`, front
`380f0aa1862042b0101bd6633812aea16b81d1dfa7f098f03111296112bd75db`,
checkpoint
`15fa67cb437e8b90994d44a2df099c7aafc391f8f96d70236a0fe55521ee95e7`, DONE
`8e60336bca621dab50bd194433114fe9a84c307897b82c66cb884d1ea5c7d25f`,
RELATORIO
`4dfbfe45fb726904e11d5cce7755a0df169ddc94d918bdc888f06d69f200fcb1`,
MANIFESTO
`4d2186b7577176f6d0392dead335a64b609178aa9f3bcabaa3a4928e125dff18`, README
`8dc2fc71bfa4d49e9e76dcf36a7ef9cf351d40779317d87608b2c97c29cb6ef7`, receita
`45f019cae71d0abc87a3df1ae4c20d4b1b79ac5c13b7d3db3f155b7095a410ba`
(`out/fontes.json`), e o manifesto 3u está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3u: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3v, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 17:25:40 BRT): **3 Godot vivos**
(3 cwds únicos: boca-blow-v20, peca-pelve-v17, pelve-v16), loadavg
4,69/9,78/10,30 em 4 CPUs. Vs 3u (17:12:46 BRT, 3 Godot, loadavg
19,76/12,84/11,50): 12 min 54 s depois o eixo Godot está igual (3 vivos,
frentes diferentes na amostra) e o load1 desabou (19,76→4,69, perto do
teto de 4) — alívio forte no eixo load, nenhum no eixo Godot. Janela
**não livre** pelo critério congelado (0 Godot **e** load1 ≤ ncpu): fecham
os dois eixos, o load por margem estreita (4,69 > 4). Margem estreita não
é quase-janela: a conjunção exige os dois, e 3 Godot vivos fecham
sozinhos. Décima segunda configuração seguida sem janela (3k dois eixos,
3l só Godot, 3m dois eixos, 3n dois eixos mais fechados, 3o dois eixos com
load aliviando, 3p dois eixos com Godot caindo, 3q só Godot com load
liberado, 3r dois eixos com load rebotando, 3s dois eixos no mesmo platô,
3t dois eixos com Godot 3→2 no mesmo platô, 3u dois eixos com Godot 2→3 e
load1 rebatando, 3v dois eixos com Godot estável em 3 e load1 desabando).
Decisão executada: não rodar os 180 jobs nem o passe de ID; auditoria/
preparo offline, sem competir com as prioritárias — especialmente nádegas
urgente do Lucas (sem roupa, `body_010` oculto, trás afastado + perfil
ass/base/ride; exceção de julgamento declarada, não altera o hide
normativo). A guarda não espera nem disputa — quem chama decide a hora, o
executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3u (03, somente leitura)

Mesmo método limitado da 3c–3u, nice 19, nada tocado:
**1004 dirs** (+15 vs 3u), 246 com `front.json` (+15), 70 manifestos
encontrados (+0; folhas estrito-ok seguem **1**, o mesmo demo da infra3,
delta 0), recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/
titjob) com folha ok **0** e com marcador **0** — e o detalhe completo de
folhas/marcadores não traz nenhuma frente de boca/nádegas tampouco.
Leitura: **adoção continua 0 nas prioritárias** dentro do método; o
crescimento segue sendo de frentes novas com checkpoint (+15 dirs/fronts,
+0 manifestos). Nenhuma prioritária montou folha/marcador desde a 3u, então
não há adoção nova a auditar. Limite declarado: manifesto com outro
nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3u íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (3 Godot,
load1 4,69; nesta rodada o ramo real é dois-eixos), nunca por invocação
desguardada — se a janela abrisse entre snapshot e teste, a invocação
real rodaria o confirmatório competindo com as prioritárias. Recusa C2 só
por Godot e só por load e passe de ID só por Godot e só por load, todas
exit 3 sem criar saída — matriz completa re-provada com os valores do dia,
sem eixo novo inventado. Checklist do passe de ID libera com janela
simulada livre (hide `dress_001*`+`panties_001*`, nunca `body_010*` no
texto normativo; a exceção nádegas do julgamento do Lucas é declarada à
parte e não entra no checklist). Stub isolado 3+3 jobs com retomada sem
duplicar (6 prontos, `evidencia_c2: false`), estrutura do plano 180/6
estratos×30/18 células×10 conferida, stub recusa diretório confirmatório,
nenhum diretório confirmatório criado (3v nem 3d). Nenhum job
confirmatório, comparador real ou Godot foi executado; nenhuma evidência
confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3v não finge ganho novo
  de guarda — o ganho possível era a janela, e sem ela o resultado é
  delta de adoção (0 nas prioritárias) + re-prova determinística. Frente
  seguinte sem janela só tem auditoria delta a oferecer — o próximo ganho
  real é a janela, ou adoção quando uma prioritária montar a folha.
- Passe de ID real continua não executado; checklist liberável ≠ passe
  feito. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
- Adoção 0 não é falha das prioritárias: elas estão em render; adoção é
  copiar o snippet quando montarem a folha. Cobrar adoção agora competiria
  com perna/braços/mãos/rosto/círculo/boca/nádegas.
- Armadilha mantida: testar recusa invocando o executor de verdade é uma
  corrida — a janela pode abrir no meio e o teste vira execução
  confirmatória competindo. Injeção dos valores do snapshot prova a mesma
  decisão sem o risco.
- Aprendizado da rodada: em doze frentes seguidas (~67 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot
  5→7→4→5→7→4→3→3→3→2→3→3, load1
  6,85→2,99→12,64→27,34→10,67→20,72→1,40→14,71→13,49→13,05→19,76→4,69).
  O load1 pode desabar para perto do teto com 3 Godot vivos — os eixos são
  independentes o bastante para um aliviar sem o outro abrir, e é por isso
  que o snapshot lê os dois no mesmo instante e a recusa continua sendo o
  padrão enquanto render prioritário estiver vivo.
