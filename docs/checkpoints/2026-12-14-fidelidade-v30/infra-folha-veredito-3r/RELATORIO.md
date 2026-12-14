# Relatório — infra 3r: guarda snapshot, recusa dois eixos (load rebotou), adoção delta vs 3q

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3q conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`d533d0ef60c29146807dbe989cb5ad835607206d202be9278f9594239ac35af6`, front
`a45ff1e802ef740f8fec400a750e552ff7bf72bdaba30e7d7e53ef8d0b51ac4d`,
checkpoint
`63d3a29d2e2aa908ecdb6c0a8689f29f24bfa2c2704fc2e97aa1fce86c4d146b`, DONE
`9e4677412c3cf85449735a5654b87134e6f0a6f26658f393f751f34b2a23de86`,
RELATORIO
`0fc46e059f5986d32e13fc26cf9a4c272a52210cb94808ee8151ba55425d5e1b`,
MANIFESTO
`0faf8c6de07fc048acb7777825c749cb40a2557cf1cee4f7a18fe77511e08f02`, README
`2f9098df6ee1c10044c40ac95b543edca9c3dc1d7d6ee8d374545daf4b61adec`, receita
`6522732f27bdb24d8d13ffbaa7ee2fc9648c0692d0d5543ad23f98faf3e9c12b`
(`out/fontes.json`), e o manifesto 3q está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3q: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3r, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:54:42 BRT): **3 Godot vivos**
(3 cwds únicos, os mesmos da 3q: boca-blow-v19, nadegas-domo-entradas-v1,
peca-pelve-v16), loadavg 14,71/10,41/12,11 em 4 CPUs. Vs 3q (16:52:18 BRT,
3 Godot, loadavg 1,40/9,30/12,23): em 2 min 24 s os mesmos 3 renders
prioritários seguiram vivos e o load1 rebotou 1,40→14,71 (~10,5×) — o eixo
load liberado da 3q era intervalo entre rajadas de CPU dos renders vivos,
não janela, e a leitura seguinte o prova. Janela **não livre** pelo
critério congelado (0 Godot **e** load1 ≤ ncpu): fecham os dois eixos.
Oitava configuração seguida sem janela (3k dois eixos, 3l só Godot, 3m
dois eixos, 3n dois eixos mais fechados, 3o dois eixos com load aliviando,
3p dois eixos com Godot caindo, 3q só Godot com load liberado, 3r dois
eixos com load rebotando). Decisão executada: não rodar os 180 jobs nem o
passe de ID; auditoria/preparo offline. A guarda não espera nem disputa —
quem chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3q (03, somente leitura)

Mesmo método limitado da 3c–3q, nice 19, nada tocado:
**965 dirs** (+5 vs 3q), 207 com `front.json` (+5), 66 manifestos
encontrados (delta 0), folhas estrito-ok **1** (o mesmo demo da infra3,
delta 0), recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/
titjob) com folha ok **0** e com marcador **0** — e o detalhe completo de
folhas/marcadores não traz nenhuma frente de boca/nádegas tampouco.
Leitura: **adoção continua 0 nas prioritárias** dentro do método; o
crescimento segue sendo de frentes novas com checkpoint (+5 dirs/fronts,
0 manifestos novos). Nenhuma prioritária montou folha/marcador desde a 3q,
então não há adoção nova a auditar. Limite declarado: manifesto com outro
nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3q íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (3 Godot,
load1 14,71; nesta rodada o ramo real é dois-eixos), nunca por invocação
desguardada — se a janela abrisse entre o snapshot e o teste, a invocação
real rodaria o confirmatório competindo com as prioritárias. Recusa C2 só
por Godot e só por load e passe de ID só por Godot e só por load, todas
exit 3 sem criar saída — matriz completa re-provada com os valores do dia,
sem eixo novo inventado. Checklist do passe de ID libera com janela
simulada livre (hide `dress_001*`+`panties_001*`, nunca `body_010*` no
texto). Stub isolado 3+3 jobs com retomada sem duplicar (6 prontos,
`evidencia_c2: false`), estrutura do plano 180/6 estratos×30/18 células×10
conferida, stub recusa diretório confirmatório, nenhum diretório
confirmatório criado (3r nem 3d). Nenhum job confirmatório, comparador
real ou Godot foi executado; nenhuma evidência confirmatória falsa foi
criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3r não finge ganho novo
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
- Aprendizado da rodada: em oito frentes seguidas (~36 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot 5→7→4→5→7→4→3→3,
  load1 6,85→2,99→12,64→27,34→10,67→20,72→1,40→14,71). A 3q liberou o eixo
  load (1,40) com 3 Godot vivos e declarou que era intervalo entre
  rajadas; 2 min 24 s depois, com os mesmos 3 Godot, o load1 rebotou para
  14,71 — a predição se confirmou na leitura seguinte. Load baixo com
  render vivo nunca é janela, nem por um instante; só o snapshot de dois
  eixos no mesmo instante decide, e recusa continua sendo o padrão.
