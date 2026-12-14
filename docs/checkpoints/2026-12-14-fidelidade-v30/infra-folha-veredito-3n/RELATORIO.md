# Relatório — infra 3n: guarda snapshot, recusa nos dois eixos, adoção delta vs 3m

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3m conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`585ebaac54976048b8a9c56fa766e89126b559b939c1a2fdd79737f35f422408`, front
`22263049ab9edbb6825a1004c420e370c44b681b131a6385f4f3ad3cba22d235`,
checkpoint
`ea5a70b72120d2d71e56b6ca517ab01994dba9b7362fe0094e8792fcb8d2ec0d`, DONE
`116b6ea29e8c4791da110349e5d9e6eedf0a51525b4e3c8bdbf14df9d007daae`,
RELATORIO
`55fad38c15ec1c2bca4881bd292f4dba35a3604159967826d3533abc3bd0d9ce`,
MANIFESTO
`2605c44543c4bdc2842ca9f350ab70e6589c0df4f1a79e31283b0d33eefe8947`, README
`677fccd701b6e5668240dffbf5f999b76278193f21c7089fcd273ee254ab800b`, receita
`e3723366db50974acb6be41ca207d3fb52905bc835469811c29db62f2909646b`
(`out/fontes.json`), e o manifesto 3m está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3m: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3n, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:39:06 BRT): **5 Godot vivos**
(5 cwds únicos: boca-blow-v18, nadegas-domo-entradas-v1, peca-pelve-v16,
perna-titjob-aplicacao-v5, saia-v7), loadavg 27,34/16,76/13,77 em 4 CPUs.
Vs 3m (16:33:24 BRT, 4 Godot, loadavg 12,64/16,00/13,35): em ~5,7 min os
dois eixos pioraram (Godot 4→5, load1 12,64→27,34) — janela **não livre**
pelo critério congelado (0 Godot **e** load1 ≤ ncpu): fecham os dois
eixos. Quarta configuração seguida sem janela (3k dois eixos, 3l só Godot,
3m dois eixos, 3n dois eixos mais fechados) e o conjunto trocou (saíram
nadegas-costura-v17 e pelve-v15; entraram nadegas-domo-entradas-v1,
perna-titjob-aplicacao-v5 e saia-v7 de volta). Decisão executada: não rodar
os 180 jobs nem o passe de ID; auditoria/preparo offline. A guarda não
espera nem disputa — quem chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3m (03, somente leitura)

Mesmo método limitado da 3c–3m, nice 19, nada tocado:
**945 dirs** (+6 vs 3m), 187 com `front.json` (+6), 63 manifestos
encontrados (+1), folhas estrito-ok **1** (o mesmo demo da infra3, delta 0),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com
folha ok **0** e com marcador **0**. Leitura: **adoção continua 0 nas
prioritárias** dentro do método; o manifesto a mais não é folha
estrito-ok nem de prioritária, e o crescimento é de frentes novas com
checkpoint. Limite declarado: manifesto com outro nome/caminho não é
visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3m íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (5 Godot,
load1 27,34; os dois eixos fechando), nunca por invocação desguardada —
se a janela abrisse entre o snapshot e o teste, a invocação real rodaria o
confirmatório competindo com as prioritárias. Recusa C2 só por Godot e só
por load (herdadas da 3m) e passe de ID só por load, todas exit 3 sem
criar saída. Novo nesta frente: recusa do passe de ID **só por Godot**
(5 injetado, load1 0,5), exit 3 — critério congelado inteiro provado eixo
a eixo nos **dois** comandos, sem depender da configuração do snapshot do
dia. Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3n nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3n é fechar a simetria da prova da guarda (passe de ID só por
  Godot era o último eixo isolado sem check), sem risco de disparar os 180
  por leitura parcial do critério. Com os dois comandos provados eixo a
  eixo, a matriz de recusa está completa; frente seguinte sem janela só
  tem auditoria delta a oferecer — o próximo ganho real é a janela.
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
- Aprendizado da rodada: em quatro frentes seguidas (~19 min de relógio) a
  configuração dos eixos girou sem nunca abrir (3k dois fechando → 3l só
  Godot → 3m dois fechando → 3n dois fechando mais forte, Godot 5→7→4→5,
  load1 6,85→2,99→12,64→27,34). O load1 mais que dobrou de novo no mesmo
  intervalo em que o Godot subiu só 1: os eixos não andam juntos e nenhum
  deles, sozinho, anuncia janela. Só o snapshot de dois eixos no mesmo
  instante decide, e recusa continua sendo o padrão.
