# Relatório — infra 3l: guarda snapshot, recusa só-por-Godot real, adoção delta vs 3k

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3k conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`bbf793521185c8c508c36fe020cc5922e819a75cff46cf475cd70efef9cdc9d2`, front
`0f7b4a9bb88a9e5a12f2603a1f3f5c3bd3bb6b5581de98c9329ddae9eee139bc`,
checkpoint
`88bd33f90d8b9b79ef229437e4816110714c5deffe9173767855516afad0e73b`, DONE
`1fb451642545a18af6623f35c5b1e1e3cd3e605a10be28f6007b08b54b5829e1`,
RELATORIO
`9efc8ff70f81e4677fa00aa49d736132d3f8fbb8be8f02b06a617509bab24042`,
MANIFESTO
`f81182e597ed009b87752206c6e026cc7fd25c1dfc30862cc6e457b60abde5fe`, README
`97b6cdc0804f0f3fb58ca3b515e77585d58242c91d098fc13dd3fb61491ce452`, receita
`ab6ea96b294b220cff27c282fb7c10bccc7fac38bc4dda874655d91658a3b6aa`
(`out/fontes.json`), e o manifesto 3k está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3k: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3l, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:26:55 BRT): **7 Godot vivos**
(6 cwds únicos: boca-blow-v18, peca-pelve-v16, pelve-v15, perna-titjob-v4,
rosto-prioridade-v4, saia-v7), loadavg 2,99/10,88/11,06 em 4 CPUs. Vs 3k
(16:20:20 BRT, 5 Godot, loadavg 6,85/7,87/9,09): em ~6,6 min os eixos
trocaram de papel — o load1 caiu abaixo de ncpu (6,85→2,99, eixo load
agora **passa**) enquanto o nº de Godot subiu 5→7 e o conjunto trocou
(saiu perna-titjob-aplicacao-v4; entraram boca-blow-v18 e saia-v7) — janela
**não livre** pelo critério congelado (0 Godot **e** load1 ≤ ncpu): fecha
só pelo eixo Godot. Decisão executada: não rodar os 180 jobs nem o passe
de ID; auditoria/preparo offline. A guarda não espera nem disputa — quem
chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3k (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f/3g/3h/3i/3j/3k, nice 19, nada tocado:
**928 dirs** (+8 vs 3k), 170 com `front.json` (+8), 62 manifestos
encontrados (+1), folhas estrito-ok **1** (o mesmo demo da infra3, delta 0),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com
folha ok **0** e com marcador **0**. Leitura: **adoção continua 0 nas
prioritárias** dentro do método; crescimento é de frentes novas com
checkpoint e 1 manifesto novo que não é folha estrito-ok, nenhum
manifesto de folha novo. Limite declarado: manifesto com outro nome/caminho
não é visto; prioridade por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3k íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (7 Godot,
load1 2,99): como o load1 real está abaixo de ncpu, a recusa injetada é
**só pelo eixo Godot com valores reais**, sem precisar de sintético nesse
eixo; nunca por invocação desguardada — se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo
com as prioritárias. Recusa **só por load** (0 Godot injetado,
load1 = ncpu+1) também exit 3 — critério congelado inteiro provado nos
dois eixos, um deles com o snapshot real desta frente.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3l nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3l é a guarda provada também na condição inversa à da 3k
  (load livre, Godot fechando) sem risco de disparar os 180 por leitura
  parcial do critério.
- Passe de ID real continua não executado; checklist liberável ≠ passe
  feito. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
  pose/enquadramento do vídeo ou declarar sem equivalente direto; print
  isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
- Adoção 0 não é falha das prioritárias: elas estão em render; adoção é
  copiar o snippet quando montarem a folha. Cobrar adoção agora competiria
  com perna/braços/mãos/rosto/círculo.
- Armadilha mantida: testar recusa invocando o executor de verdade é uma
  corrida — a janela pode abrir no meio e o teste vira execução
  confirmatória competindo. Injeção dos valores do snapshot prova a mesma
  decisão sem o risco; eixo não exercitado pelo snapshot entra por injeção
  sintética declarada, não por espera de condição real.
- Aprendizado da rodada: em duas frentes seguidas (~13 min de relógio) os
  eixos inverteram duas vezes — 3j→3k load caindo com Godot subindo,
  3k→3l load abaixo de ncpu com Godot subindo de novo (5→7). Load1 baixo
  não é sinal de janela: com 7 Godot vivos o load1 leu 2,99 porque load é
  média de fila, não contagem de render; só o snapshot de dois eixos no
  mesmo instante decide, e recusa continua sendo o padrão.
