# Relatório — infra 3h: guarda snapshot, recusa provada, adoção delta vs 3g

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3g conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`7a3b230eee82603721d90e467422fb4a63d094dc4be7b9395e4d4a5073e8e767`, front
`07f3d4734beac408af070465d7ad1e0293cd1c6bec53f618a62f7e5aff4f3d04`,
checkpoint
`816f31e7626d50ec97290a1979224c4f69ad974f218aa7d19de5f81cfe78f469`, DONE
`a2f6b492e24773f1cfe96852628eb41cdb653d0f6cb51eff5dc65e5a189bbcdb`,
RELATORIO
`ca86dab9686d1b6dd141be98f3892d891260c9847b66a515bac335762beda77f`,
MANIFESTO
`34385793c9dc9239df327fb4b5e2f98c46877a98855feab9a9be46dc05b14c77`
(grafia do handoff da 3g estava errada; vale o arquivo — conferido contra
o disco, nunca contra canônico próprio), README
`df0d532b1489d6af7cf2f7ff31bf8697edb3a7e4034e303b2b491e81e1adcd27`, receita
`08c7777278ab56393ef7276812db5c95dec5e1f3a73a9f2fab44e10a64e47dd5`
(`out/fontes.json`), e o manifesto 3g está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3g: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3h, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling (`out/snapshot_guarda.json`, 2026-12-14 16:04:37
BRT): **5 Godot vivos** (boca-blow-v18, peca-pelve-v16, perna-titjob-v3,
rosto-prioridade-v3, saia-v6), loadavg 16,56/10,44/8,07 em 4 CPUs. Vs 3g
(16:01:11 BRT, load1 3,05): o load1 voltou a subir bem acima de ncpu em
~3,5 min e o conjunto de Godot vivos trocou (saíram
perna-titjob-aplicacao-v3, entrou peca-pelve-v16) — janela **não livre**
nos dois eixos do critério congelado (0 Godot **e** load1 ≤ ncpu).
Decisão executada: não rodar os 180 jobs nem o passe de ID; auditoria/
preparo offline. A guarda não espera nem disputa — quem chama decide a
hora, o executor confere uma vez. A oscilação do load1 entre snapshots
vizinhos (3,05 → 16,56) é exatamente por que um snapshot "quase livre"
não autoriza relaxar: a condição é instantânea, o critério é congelado.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3g (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f/3g, nice 19, nada tocado: **894 dirs**
(+6 vs 3g), 136 com `front.json` (+6), 57 manifestos encontrados (+3),
folhas estrito-ok **1** (o mesmo demo da infra3, delta 0), recusas 0,
prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com folha ok
**0** e com marcador **0**. Leitura: **adoção continua 0 nas prioritárias**
dentro do método; crescimento é de frentes novas com checkpoint e 3
manifestos novos que não são folha estrito-ok, nenhum manifesto de folha
novo. Limite declarado: manifesto com outro nome/caminho não é visto;
prioridade por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3g íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (5 Godot,
load1 16,56), nunca por invocação desguardada: se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo com
as prioritárias. Recusa **só por load** (0 Godot injetado, load1 = ncpu+1)
também exit 3 — critério congelado inteiro provado nos dois eixos.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3h nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3h é a guarda provada também na condição de hoje (dois eixos
  fechados, load oscilando rápido) sem risco de disparar os 180 por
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
- Aprendizado da rodada: load1 é leitura instantânea e oscila forte entre
  snapshots a minutos de distância (3,05 na 3g → 16,56 na 3h, mesmo nº de
  Godot vivos). Guarda de snapshot único só é honesta porque recusa é o
  padrão e liberação exige os dois eixos no mesmo instante — nunca
  compor "load livre" de um snapshot com "Godot livre" de outro.
