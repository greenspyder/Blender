# Relatório — infra 3q: guarda snapshot, recusa só por Godot, adoção delta vs 3p

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3p conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`3b45f729543d2c108f814704d79c5f574bbce349714fcadf039703e5dacf05ca`, front
`7b87090204b0b65a7f96f4f474a38b89d9b37ca8488bc69c27c7e5a40f208add`,
checkpoint
`1bb26269bd5723c03d50eb5bbc741922cddb7664215e9ea40dac130885b27c58`, DONE
`346cc7e01be5a3a4f542d7c45845f7314eaa9c1b271964b72341d00fdae7ff71`,
RELATORIO
`716972beac51163d490b7e94b2efbd91d89a169b897c04ff2452c15e63a26926`,
MANIFESTO
`cbab8b579ed56132fb05bf291247f324286d031aa0a6ebc9d5cebd79e35e076f`, README
`c3264b2ef7915dd4140b22bdd89823189a6c9492b674ebeda62c79d8f761a9e6`, receita
`eea0ebd32af0d154a43dd86e2da6a7dfe31a312a5e0e8894296279d859b7cd4d`
(`out/fontes.json`), e o manifesto 3p está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3p: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3q, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:52:18 BRT): **3 Godot vivos**
(3 cwds únicos: boca-blow-v19, nadegas-domo-entradas-v1, peca-pelve-v16),
loadavg 1,40/9,30/12,23 em 4 CPUs. Vs 3p (16:48:49 BRT, 4 Godot, loadavg
20,72/17,09/14,86): em ~3,5 min o load1 despencou (20,72→1,40, eixo load
liberado) e o Godot caiu 4→3 (saiu perna-titjob-aplicacao-v5), mas 3
renders prioritários seguem vivos — janela **não livre** pelo critério
congelado (0 Godot **e** load1 ≤ ncpu): fecha só o eixo Godot. Sétima
configuração seguida sem janela (3k dois eixos, 3l só Godot, 3m dois
eixos, 3n dois eixos mais fechados, 3o dois eixos com load aliviando, 3p
dois eixos com Godot caindo, 3q só Godot com load liberado). Decisão
executada: não rodar os 180 jobs nem o passe de ID; auditoria/preparo
offline. A guarda não espera nem disputa — quem chama decide a hora, o
executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3p (03, somente leitura)

Mesmo método limitado da 3c–3p, nice 19, nada tocado:
**960 dirs** (+3 vs 3p), 202 com `front.json` (+3), 66 manifestos
encontrados (+1), folhas estrito-ok **1** (o mesmo demo da infra3,
delta 0), recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/
titjob) com folha ok **0** e com marcador **0** — e o detalhe completo de
folhas/marcadores não traz nenhuma frente de boca/nádegas tampouco.
Leitura: **adoção continua 0 nas prioritárias** dentro do método; o
manifesto novo não é folha (sem vistas/variantes), o crescimento segue
sendo de frentes novas com checkpoint. Nenhuma prioritária montou
folha/marcador desde a 3p, então não há adoção nova a auditar. Limite
declarado: manifesto com outro nome/caminho não é visto; prioridade por
nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3p íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (3 Godot,
load1 1,40; nesta rodada o ramo real é só-por-Godot, load liberado),
nunca por invocação desguardada — se a janela abrisse entre o snapshot e o
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Recusa C2 só por Godot e só por load e passe de ID só por
Godot e só por load, todas exit 3 sem criar saída — matriz completa
re-provada com os valores do dia, sem eixo novo inventado. Checklist do
passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3q nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3q não finge ganho novo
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
- Aprendizado da rodada: em sete frentes seguidas (~33 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot 5→7→4→5→7→4→3,
  load1 6,85→2,99→12,64→27,34→10,67→20,72→1,40). Nesta rodada o load1
  caiu ~93% em 3,5 min e liberou o eixo, mas 3 Godot prioritários
  (boca, nádegas, peça/pelve) seguiram vivos: load baixo com render vivo
  é só render entre rajadas de CPU, não janela. Queda de um eixo não
  anuncia janela — nos dois sentidos. Só o snapshot de dois eixos no
  mesmo instante decide, e recusa continua sendo o padrão.
