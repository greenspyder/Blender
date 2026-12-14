# Relatório — infra 3u: guarda snapshot, recusa dois eixos (Godot 2→3, load1 rebatando), adoção delta vs 3t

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

## Base 3t conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`580eba029c79af0fce7d5723bf7b4dc649929bab81244908880cd4294d3870c0`, front
`2cf76d266a6647950f45bc816cb984e55ae95e5a37bf8d94eba037a6810759d1`,
checkpoint
`da612674bb94ad449c90765a1c953e487bd7c9c67cfd2b4395e3e2563c934262`, DONE
`f15088c8993596dd6828147e8cb4e8b44f5274da24ee6d49135326e62f8b4c34`,
RELATORIO
`7d1894f50c5e92c14218c2fed8a157c86639c9763dc4239175ee093b9aa638d6`,
MANIFESTO
`ea642ea5802e4d0981e8aceb21cebc0b768f520ca60413bc538c3bc076c60953`, README
`014276beb912ab294d15f17ed53ef1168112861ce1b661d48ef726860c2a2323`, receita
`6a20be2f3802c9e8f338e2f18980c3e0a4d2fc9e0917f23ed145100dbcdac803`
(`out/fontes.json`), e o manifesto 3t está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3t: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3u, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 17:12:46 BRT): **3 Godot vivos**
(3 cwds únicos: boca-blow-v19, nadegas-domo-entradas-v1,
perna-titjob-aplicacao-v6), loadavg 19,76/12,84/11,50 em 4 CPUs. Vs 3t
(17:06:20 BRT, 2 Godot, loadavg 13,05/11,98/11,64): 6 min 26 s depois um
Godot a mais entrou na amostra (perna-titjob-aplicacao-v6, prioritária
perna) e o load1 rebatou forte (13,05→19,76, ~4,9× o teto de 4) — a
configuração piorou nos dois eixos, longe de janela. Janela **não livre**
pelo critério congelado (0 Godot **e** load1 ≤ ncpu): fecham os dois
eixos. Décima primeira configuração seguida sem janela (3k dois eixos, 3l
só Godot, 3m dois eixos, 3n dois eixos mais fechados, 3o dois eixos com
load aliviando, 3p dois eixos com Godot caindo, 3q só Godot com load
liberado, 3r dois eixos com load rebotando, 3s dois eixos no mesmo platô,
3t dois eixos com Godot 3→2 no mesmo platô, 3u dois eixos com Godot 2→3 e
load1 rebatando). Decisão executada: não rodar os 180 jobs nem o passe de
ID; auditoria/preparo offline. A guarda não espera nem disputa — quem
chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3t (03, somente leitura)

Mesmo método limitado da 3c–3t, nice 19, nada tocado:
**989 dirs** (+7 vs 3t), 231 com `front.json` (+7), 70 manifestos
encontrados (+3; folhas estrito-ok seguem **1**, o mesmo demo da infra3,
delta 0 — os manifestos novos não são folha estrito-ok dentro do método),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob)
com folha ok **0** e com marcador **0** — e o detalhe completo de
folhas/marcadores não traz nenhuma frente de boca/nádegas tampouco.
Leitura: **adoção continua 0 nas prioritárias** dentro do método; o
crescimento segue sendo de frentes novas com checkpoint (+7 dirs/fronts,
+3 manifestos não-folha). Nenhuma prioritária montou folha/marcador desde a
3t, então não há adoção nova a auditar. Limite declarado: manifesto com
outro nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3t íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (3 Godot,
load1 19,76; nesta rodada o ramo real é dois-eixos), nunca por invocação
desguardada — se a janela abrisse entre o snapshot e o teste, a invocação
real rodaria o confirmatório competindo com as prioritárias. Recusa C2 só
por Godot e só por load e passe de ID só por Godot e só por load, todas
exit 3 sem criar saída — matriz completa re-provada com os valores do dia,
sem eixo novo inventado. Checklist do passe de ID libera com janela
simulada livre (hide `dress_001*`+`panties_001*`, nunca `body_010*` no
texto). Stub isolado 3+3 jobs com retomada sem duplicar (6 prontos,
`evidencia_c2: false`), estrutura do plano 180/6 estratos×30/18 células×10
conferida, stub recusa diretório confirmatório, nenhum diretório
confirmatório criado (3u nem 3d). Nenhum job confirmatório, comparador
real ou Godot foi executado; nenhuma evidência confirmatória falsa foi
criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3u não finge ganho novo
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
- Aprendizado da rodada: em onze frentes seguidas (~54 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot
  5→7→4→5→7→4→3→3→3→2→3, load1
  6,85→2,99→12,64→27,34→10,67→20,72→1,40→14,71→13,49→13,05→19,76). A
  volta de um Godot prioritário (perna) com rebote do load1 mostra que a
  contenção é o estado normal enquanto as prioritárias renderizam — não
  há tendência de abertura a esperar, e polling só competiria. Só o
  snapshot de dois eixos no mesmo instante decide, e recusa continua
  sendo o padrão.
