# Relatório — infra 3j: guarda snapshot, recusa provada, adoção delta vs 3i

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3i conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`a7b17fa71b9ae9d27a2912ed3bad839a2d5bdf89abb53f4f3b866a8195a8fc5d`, front
`57b7d89169ae9bd6e9312d23db7d72655bb626bcf9d8e563759964d957686791`,
checkpoint
`7ff095c1e1ada5624d2f1cb7a90ffbb6c4934fedf3cd31461cd397c6859ca8bf`, DONE
`902b07c08e059e2d58eb1d3728e134fb15b70b1d5f2cd3141365f2d0229f192f`,
RELATORIO
`33c1872cae5cc71fb62d6de3dc9c0a2dd56665f4e58b7abc66e2af01652b7dc5`,
MANIFESTO
`dc45407090934d71d5275550e6203fdd90ebc3a1c28a79a076984eb036846208`,
README
`b577e41791ad06a299867d4ae72f580a1b981caf21ab64a54a5be51beb26d4c4`, receita
`fc48a618ddb80e7b3dafea6f243cf24c31b8c908a3c475ff7ae214e24412ede3`
(`out/fontes.json`), e o manifesto 3i está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3i: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3j, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:13:45 BRT): **3 Godot vivos**
(nadegas-costura-v16, peca-pelve-v16, perna-titjob-aplicacao-v4), loadavg
15,11/11,21/9,77 em 4 CPUs. Vs 3i (16:07:58 BRT, 5 Godot, loadavg
16,29/15,51/10,69): em ~5,8 min o nº de Godot caiu 5→3 e o conjunto trocou
(saíram boca-blow-v18, rosto-prioridade-v3, saia-v6; entrou
perna-titjob-aplicacao-v4), o load1 caiu pouco (16,29→15,11) e segue bem
acima de ncpu — janela **não livre** nos dois eixos do critério congelado
(0 Godot **e** load1 ≤ ncpu). Decisão executada: não rodar os 180 jobs nem
o passe de ID; auditoria/preparo offline. A guarda não espera nem disputa —
quem chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3i (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f/3g/3h/3i, nice 19, nada tocado: **908
dirs** (+9 vs 3i), 150 com `front.json` (+9), 58 manifestos encontrados
(+1), folhas estrito-ok **1** (o mesmo demo da infra3, delta 0), recusas 0,
prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com folha ok
**0** e com marcador **0**. Leitura: **adoção continua 0 nas prioritárias**
dentro do método; crescimento é de frentes novas com checkpoint e 1
manifesto novo que não é folha estrito-ok, nenhum manifesto de folha novo.
Limite declarado: manifesto com outro nome/caminho não é visto; prioridade
por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3i íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (3 Godot,
load1 15,11), nunca por invocação desguardada: se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo com
as prioritárias. Recusa **só por load** (0 Godot injetado, load1 = ncpu+1)
também exit 3 — critério congelado inteiro provado nos dois eixos.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3j nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3j é a guarda provada também na condição de hoje (dois eixos
  fechados, nº de Godot caindo sem liberar) sem risco de disparar os 180
  por leitura parcial do critério.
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
- Aprendizado da rodada: queda parcial não é janela — Godot 5→3 e load1
  16,29→15,11 em ~5,8 min leem como "melhorando", mas os dois eixos seguem
  fechados e o conjunto de Godot trocou de novo (entrou uma frente de
  perna). Guarda de snapshot único só é honesta porque recusa é o padrão e
  liberação exige os dois eixos no mesmo instante — nunca compor "quase
  livre" de tendência entre snapshots.
