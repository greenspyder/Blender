# Relatório — infra 3o: guarda snapshot, recusa nos dois eixos, adoção delta vs 3n

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3n conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`4b156047764452a1c0437e0cd502554ecf6c2ec64b402d9a8607c2e4f80f2034`, front
`513481f1529dd76b2e9a1222e4dd3bb517f360e7e0707a2617e0b3ae0abfaab4`,
checkpoint
`d4ecab4d7e381859fb089d524ea762b1ccaaeb72d7d156b06d01fb0640ff368c`, DONE
`9d51a5f84a6024f839abaf5e59bd2bd2b15580adfdc1494020276e4827208479`,
RELATORIO
`d56549eed8147fc4b25afe3c2cab209e20ff538731d2261d18676ac39a2a742d`,
MANIFESTO
`3807bd602c6e3a29cc697fea3909bf4edaef9eeb854db3dce254cc763bee37a7`, README
`1bdbd0573ea0035b77de5f44dc9f9db56bf4276e3fe115bf777f9feb0a24bc20`, receita
`885bef6013c7fe8a7b06786c14d2f68291998d921700433430c8f8a47f6bce06`
(`out/fontes.json`), e o manifesto 3n está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3n: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3o, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério foi mudado
nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:42:40 BRT): **7 Godot vivos**
(7 cwds únicos: boca-blow-v18, nadegas-costura-v17,
nadegas-domo-entradas-v1, peca-pelve-v16, perna-titjob-aplicacao-v5,
perna-titjob-v5, saia-v7), loadavg 10,67/16,53/14,54 em 4 CPUs.
Vs 3n (16:39:06 BRT, 5 Godot, loadavg 27,34/16,76/13,77): em ~3,6 min os
eixos andaram em sentidos opostos (Godot 5→7, load1 27,34→10,67) — janela
**não livre** pelo critério congelado (0 Godot **e** load1 ≤ ncpu): fecham
os dois eixos. Quinta configuração seguida sem janela (3k dois eixos, 3l
só Godot, 3m dois eixos, 3n dois eixos mais fechados, 3o dois eixos com
load aliviando) e o conjunto trocou de novo (voltaram nadegas-costura-v17
e perna-titjob-v5). Decisão executada: não rodar os 180 jobs nem o passe
de ID; auditoria/preparo offline. A guarda não espera nem disputa — quem
chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3n (03, somente leitura)

Mesmo método limitado da 3c–3n, nice 19, nada tocado:
**951 dirs** (+6 vs 3n), 193 com `front.json` (+6), 63 manifestos
encontrados (delta 0), folhas estrito-ok **1** (o mesmo demo da infra3,
delta 0), recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/
titjob) com folha ok **0** e com marcador **0**. Leitura: **adoção continua
0 nas prioritárias** dentro do método; o crescimento é de frentes novas
com checkpoint, sem manifesto novo. Limite declarado: manifesto com outro
nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 16/16

Decisão do snapshot consistente, manifesto 3n íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
por injeção determinística dos valores reais do snapshot (7 Godot,
load1 10,67; os dois eixos fechando), nunca por invocação desguardada —
se a janela abrisse entre o snapshot e o teste, a invocação real rodaria o
confirmatório competindo com as prioritárias. Recusa C2 só por Godot e só
por load e passe de ID só por Godot e só por load, todas exit 3 sem criar
saída — matriz completa re-provada com os valores do dia, sem eixo novo
inventado. Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3o nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  A matriz de recusa já estava completa na 3n; a 3o não finge ganho novo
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
- Aprendizado da rodada: em cinco frentes seguidas (~23 min de relógio) a
  configuração dos eixos girou sem nunca abrir (Godot 5→7→4→5→7, load1
  6,85→2,99→12,64→27,34→10,67). Nesta rodada o load1 caiu ~61% em 3,6 min
  enquanto o Godot subiu 2: alívio de um eixo não anuncia janela e pode
  coincidir com o outro fechando mais. Só o snapshot de dois eixos no
  mesmo instante decide, e recusa continua sendo o padrão.
