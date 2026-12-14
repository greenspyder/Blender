# Relatório — infra 3k: guarda snapshot, recusa provada, adoção delta vs 3j

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3j conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`bbcc221c92c97aab36011a714304f1710499a61ead9e2b935e5fff04dd7d0a72`, front
`4fb8ba8d0bf91b41bfe319e02869c3e9e2f43acc1f39548733101d36537617fe`,
checkpoint
`cc4beedbca09214210f4b08824731381b765f032ed550d21cacc1c43026644ee`, DONE
`6315d6ad6bad7ad8b26f67ea8844a463413e25909d297ea982ae40f13dde51c5`,
RELATORIO
`959e46638c52377f155cd0152abfd5be25a45f3df8f080a5a734da1eeef42b3f`,
MANIFESTO
`af01c18827483e3ac91d3bc22613381f1d6242938325a131a550cbf6fd7ecc3e`, README
`70027dc2983212556c0108d6fe8ebccfd7ffa0064299a3a260ebf3c05d83be23`, receita
`39dd83174bdbd974b2d23b217105e7572f1d9be0df6f4d3d66cd72c4b70a29ba`
(`out/fontes.json`), e o manifesto 3j está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3j: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3k, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:20:20 BRT): **5 Godot vivos**
(peca-pelve-v16, pelve-v15, perna-titjob-aplicacao-v4, perna-titjob-v4,
rosto-prioridade-v4), loadavg 6,85/7,87/9,09 em 4 CPUs. Vs 3j (16:13:45
BRT, 3 Godot, loadavg 15,11/11,21/9,77): em ~6,6 min os eixos andaram em
sentidos opostos — Godot subiu 3→5 e o conjunto trocou (saiu
nadegas-costura-v16; entraram pelve-v15, perna-titjob-v4,
rosto-prioridade-v4), o load1 caiu forte (15,11→6,85) mas segue acima de
ncpu — janela **não livre** nos dois eixos do critério congelado (0 Godot
**e** load1 ≤ ncpu). Decisão executada: não rodar os 180 jobs nem o passe
de ID; auditoria/preparo offline. A guarda não espera nem disputa — quem
chama decide a hora, o executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3j (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f/3g/3h/3i/3j, nice 19, nada tocado:
**920 dirs** (+12 vs 3j), 162 com `front.json` (+12), 61 manifestos
encontrados (+3), folhas estrito-ok **1** (o mesmo demo da infra3, delta 0),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com
folha ok **0** e com marcador **0**. Leitura: **adoção continua 0 nas
prioritárias** dentro do método; crescimento é de frentes novas com
checkpoint e 3 manifestos novos que não são folha estrito-ok, nenhum
manifesto de folha novo. Limite declarado: manifesto com outro nome/caminho
não é visto; prioridade por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3j íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (5 Godot,
load1 6,85), nunca por invocação desguardada: se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo com
as prioritárias. Recusa **só por load** (0 Godot injetado, load1 = ncpu+1)
também exit 3 — critério congelado inteiro provado nos dois eixos.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3k nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3k é a guarda provada também na condição de hoje (dois eixos
  fechados andando em sentidos opostos) sem risco de disparar os 180 por
  leitura parcial do critério.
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
- Aprendizado da rodada: os eixos desacoplam — load1 despencou
  15,11→6,85 enquanto Godot subiu 3→5 em ~6,6 min; quem olhasse só o load
  leria "quase liberando" justamente quando mais frentes prioritárias
  entraram em render. Guarda de snapshot único só é honesta porque recusa
  é o padrão e liberação exige os dois eixos no mesmo instante — nunca
  compor "quase livre" de tendência de um eixo só.
