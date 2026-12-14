# Relatório — infra 3g: guarda snapshot, recusa provada, adoção delta vs 3f

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), não reaberto; vestido
ok. Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito`
ok, checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3f conferida (01_fontes)

Sha256 integral confere com o relatado: RELATORIO
`576008b20acf327b619af06fe90b269f3be08dd19ba68f5bc02932cca9163689`,
MANIFESTO
`763798ff041944703342cc06e1086a9ecd9774fe070d2e619748ec8fe4fa1c41`,
checkpoint
`c295fbd1abf844d297e1861e898e51126e481b4b7199a0de3b4ec2998fc186af`,
DONE `cb0ef96157ff7212e05bef2b7c2db90bec9ab103c002400967383c43d9783a1b`,
receita idem (`out/fontes.json`), e o manifesto 3f está íntegro arquivo a
arquivo (21/21). Scripts herdados da 3f: hashes integrais conferidos na 01
e **não executados** — método adaptado em scripts próprios 3g, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling (`out/snapshot_guarda.json`, 2026-12-14 16:01:11
BRT): **5 Godot vivos** (boca-blow-v18, perna-titjob-aplicacao-v3,
perna-titjob-v3, rosto-prioridade-v3, saia-v6), loadavg 3,05/10,46/7,79 em
4 CPUs. Novidade vs 3f: o load1 (3,05) já está abaixo de ncpu — a máquina
esvaziou de CPU, mas o critério congelado de janela livre = 0 Godot **e**
load1 ≤ ncpu → **não livre** (5 Godot, incluindo perna e rosto
prioritários). Decisão executada: não rodar os 180 jobs nem o passe de ID;
auditoria/preparo offline. A guarda não espera nem disputa — quem chama
decide a hora, o executor confere uma vez. Não relaxar o critério por o
load ter caído: Godot prioritário vivo é exatamente a competição que a
guarda existe para evitar.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3f (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f, nice 19, nada tocado: **888 dirs**
(+6 vs 3f), 130 com `front.json` (+6), 54 manifestos encontrados (delta 0),
folhas estrito-ok **1** (o mesmo demo da infra3, delta 0), recusas 0,
prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com folha ok
**0** e com marcador **0**. Leitura: **adoção continua 0 nas prioritárias**
dentro do método; crescimento é só de frentes novas com checkpoint, nenhum
manifesto de folha novo. Limite declarado: manifesto com outro nome/caminho
não é visto; prioridade por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3f íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (5 Godot,
load1 3,05), nunca por invocação desguardada: se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo com
as prioritárias. Novo na 3g: recusa **só por load** (0 Godot injetado,
load1 = ncpu+1) também exit 3 — o critério congelado inteiro está provado
nos dois eixos, não só no eixo Godot que o snapshot real exercita.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3g nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3g é a guarda provada na condição nova de hoje (load já livre,
  Godot prioritário ainda vivo) sem risco de disparar os 180 por leitura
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
  decisão sem o risco; eixo não exercitado pelo snapshot (load) entra por
  injeção sintética declarada, não por espera de condição real.
- Aprendizado da rodada: load1 abaixo de ncpu com Godot vivo é o estado
  mais tentador para relaxar a guarda — e é justamente quando as
  prioritárias estão renderizando com folga de CPU para o trabalho delas.
  Critério congelado existe para essa hora; mudá-lo seria decisão nova
  registrada, não leitura do snapshot.
