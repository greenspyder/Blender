# Relatório — infra 3t: guarda snapshot, recusa dois eixos (Godot 3→2, mesmo platô), adoção delta vs 3s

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

## Base 3s conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`80cc92f52c913c6037258df578d0dad7e9b271db7bb4b2a15229ac09ac88778c`, front
`02412e375971a1214c99d21cbd5a70cc8c5749f798bc038902d06bad64be8b42`,
checkpoint
`afded863b815f2cc2e454128a0e74c40a29b56f7506606c32234061832fcbdb3`, DONE
`5127738d5b4f88c24d70f4d816fcfbb3cf1e9afdced503273dc853aa5e65c164`,
RELATORIO
`982f88ccf8e1db36d7e0495f73c58d9b32a7f69fdeb2ef1cddf60c757265d62b`,
MANIFESTO
`1c03a31d172dc817d1f5a705041f88f45b57a7ef4fb27f62f462eb87235efb20`, README
`97b6de23f5051286fc99a40a6619c8259bbb6b74b9b217ad8b3babc0ae62b7cf`, receita
`d96110741b9fd22e6c5d01101d7eb46fd912736d5b5e32c3157c18fbf4f8b53e`
(`out/fontes.json`), e o manifesto 3s está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3s: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3t, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 17:06:20 BRT): **2 Godot vivos**
(2 cwds únicos: boca-blow-v19, nadegas-domo-entradas-v1), loadavg
13,05/11,98/11,64 em 4 CPUs. Vs 3s (16:57:53 BRT, 3 Godot, loadavg
13,49/12,71/12,74): 8 min 27 s depois um Godot saiu (peca-pelve-v16 fora
da amostra) mas o load1 mal aliviou (13,49→13,05, ainda ~3,3× o teto de
4) — mesmo platô de contenção com um render a menos, não aproximação de
janela. Janela **não livre** pelo critério congelado (0 Godot **e**
load1 ≤ ncpu): fecham os dois eixos. Décima configuração seguida sem
janela (3k dois eixos, 3l só Godot, 3m dois eixos, 3n dois eixos mais
fechados, 3o dois eixos com load aliviando, 3p dois eixos com Godot
caindo, 3q só Godot com load liberado, 3r dois eixos com load rebotando,
3s dois eixos no mesmo platô, 3t dois eixos com Godot 3→2 no mesmo platô).
Decisão executada: não rodar os 180 jobs nem o passe de ID; auditoria/
preparo offline. A guarda não espera nem disputa — quem chama decide a
hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3s (03, somente leitura)

Mesmo método limitado da 3c–3s, nice 19, nada tocado:
**982 dirs** (+10 vs 3s), 224 com `front.json` (+10), 67 manifestos
encontrados (+1; folhas estrito-ok seguem **1**, o mesmo demo da infra3,
delta 0 — o manifesto novo não é folha estrito-ok dentro do método),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob)
com folha ok **0** e com marcador **0** — e o detalhe completo de
folhas/marcadores não traz nenhuma frente de boca/nádegas tampouco.
Leitura: **adoção continua 0 nas prioritárias** dentro do método; o
crescimento segue sendo de frentes novas com checkpoint (+10 dirs/fronts,
+1 manifesto não-folha). Nenhuma prioritária montou folha/marcador desde a
3s, então não há adoção nova a auditar. Limite declarado: manifesto com
outro nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3s íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (2 Godot,
load1 13,05; nesta rodada o ramo real é dois-eixos), nunca por invocação
desguardada — se a janela abrisse entre o snapshot e o teste, a invocação
real rodaria o confirmatório competindo com as prioritárias. Recusa C2 só
por Godot e só por load e passe de ID só por Godot e só por load, todas
exit 3 sem criar saída — matriz completa re-provada com os valores do dia,
sem eixo novo inventado. Checklist do passe de ID libera com janela
simulada livre (hide `dress_001*`+`panties_001*`, nunca `body_010*` no
texto). Stub isolado 3+3 jobs com retomada sem duplicar (6 prontos,
`evidencia_c2: false`), estrutura do plano 180/6 estratos×30/18 células×10
conferida, stub recusa diretório confirmatório, nenhum diretório
confirmatório criado (3t nem 3d). Nenhum job confirmatório, comparador
real ou Godot foi executado; nenhuma evidência confirmatória falsa foi
criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3t não finge ganho novo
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
- Aprendizado da rodada: em dez frentes seguidas (~48 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot 5→7→4→5→7→4→3→3→3→2,
  load1 6,85→2,99→12,64→27,34→10,67→20,72→1,40→14,71→13,49→13,05). A
  saída de um Godot (3→2) sem alívio proporcional do load1 mostra que
  contagem de Godot sozinha não mede contenção — o platô é de CPU total,
  não de um render. Só o snapshot de dois eixos no mesmo instante decide,
  e recusa continua sendo o padrão.
