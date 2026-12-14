# Relatório — infra 3p: guarda snapshot, recusa nos dois eixos, adoção delta vs 3o

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3o conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`b8d8203d9669baf67cc39267c295cdaf983af6489bab9a5dfbbc05e3ad6b942b`, front
`0a5ebd2e6aec053d29f01eb360ad84dc9901a6cc82533a05dd5fa879f8e6906a`,
checkpoint
`13445ab9c80c57070b4f04d8c342b7068ce06a0cd8812f563e15eb84eab17280`, DONE
`e874fc690f40789273565151fa5801a6f6579cb09f1a1654c5c48d798b44c441`,
RELATORIO
`452965feb2da049dbba39260fb05c90ad7b412a44865618376de4ee0233a0374`,
MANIFESTO
`94d5a3b78e6ee2f7cd50dd8d86dd93765e0861fe9e3b6a5420c6b1db344cdfa4`, README
`3a47d6da934c6a60f94fbb5bca37ddf5d8a1b979257321a5d862dd8477565e2a`, receita
`8c432116e94f9f408e3c116350f04041620f72ad848524f2021afd599148efbf`
(`out/fontes.json`), e o manifesto 3o está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3o: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3p, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:48:49 BRT): **4 Godot vivos**
(4 cwds únicos: boca-blow-v19, nadegas-domo-entradas-v1, peca-pelve-v16,
perna-titjob-aplicacao-v5), loadavg 20,72/17,09/14,86 em 4 CPUs.
Vs 3o (16:42:40 BRT, 7 Godot, loadavg 10,67/16,53/14,54): em ~6,2 min os
eixos andaram em sentidos opostos, invertidos vs a rodada anterior (Godot
7→4, load1 10,67→20,72) — janela **não livre** pelo critério congelado
(0 Godot **e** load1 ≤ ncpu): fecham os dois eixos. Sexta configuração
seguida sem janela (3k dois eixos, 3l só Godot, 3m dois eixos, 3n dois
eixos mais fechados, 3o dois eixos com load aliviando, 3p dois eixos com
Godot caindo) e o conjunto trocou de novo (boca-blow-v18→v19; saíram
nadegas-costura-v17, perna-titjob-v5, saia-v7). Decisão executada: não
rodar os 180 jobs nem o passe de ID; auditoria/preparo offline. A guarda
não espera nem disputa — quem chama decide a hora, o executor confere uma
vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3o (03, somente leitura)

Mesmo método limitado da 3c–3o, nice 19, nada tocado:
**957 dirs** (+6 vs 3o), 199 com `front.json` (+6), 65 manifestos
encontrados (+2), folhas estrito-ok **1** (o mesmo demo da infra3,
delta 0), recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/
titjob) com folha ok **0** e com marcador **0**. Leitura: **adoção continua
0 nas prioritárias** dentro do método; os 2 manifestos novos não são
folha (sem vistas/variantes), o crescimento segue sendo de frentes novas
com checkpoint. Limite declarado: manifesto com outro nome/caminho não é
visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3o íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (4 Godot,
load1 20,72; os dois eixos fechando), nunca por invocação desguardada —
se a janela abrisse entre o snapshot e o teste, a invocação real rodaria o
confirmatório competindo com as prioritárias. Recusa C2 só por Godot e só
por load e passe de ID só por Godot e só por load, todas exit 3 sem criar
saída — matriz completa re-provada com os valores do dia, sem eixo novo
inventado. Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3p nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3p não finge ganho novo
  de guarda — o ganho possível era a janela, e sem ela o resultado é
  delta de adoção (0 nas prioritárias) + re-prova determinística. Frente
  seguinte sem janela só tem auditoria delta a oferecer — o próximo ganho
  real é a janela, ou adoção quando uma prioritária montar a folha.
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
  decisão sem o risco.
- Aprendizado da rodada: em seis frentes seguidas (~29 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot 5→7→4→5→7→4, load1
  6,85→2,99→12,64→27,34→10,67→20,72). Nesta rodada o Godot caiu 3 em
  6,2 min enquanto o load1 subiu ~94%: queda de um eixo não anuncia
  janela e pode coincidir com o outro fechando mais — foi o espelho
  exato da rodada anterior. Só o snapshot de dois eixos no mesmo
  instante decide, e recusa continua sendo o padrão.
