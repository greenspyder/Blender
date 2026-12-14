# Relatório — infra 3i: guarda snapshot, recusa provada, adoção delta vs 3h

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados, não é 0.2. Baixa prioridade: nenhum
render executado nem travado, nenhum polling esperando janela, nenhuma
evolução visual anunciada por trabalho offline. Etapa manual/sem julgamento
visual quando offline — nada foi olhado, nenhum julgamento visual marcado.
Peito H16 perfeito/fechado por Lucas em 2026-12-14 13:08, não iterado;
cap/bico tL rejeitado às 13:29 (voltar ao anterior), fora; vestido ok.
Nasceu pelo gerador kit v3 (`gerar_frente/3`), `--validar . --estrito` ok,
checkpoint único via PYTHONPATH sem copiar/forkar biblioteca (plan/run).

## Base 3h conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`1a0c40965c3d9f0b65f9468bbbc370343d6eb9f8f8f8f345709b34b9ec3931bd`, front
`d31b5649bc168bd04e2ec6a5f9f54169b205bd7b7537eaf66645aa88a81c4101`,
checkpoint
`3be1d271475d7eecbde2f456c4cdf64e80712930abb9e1baf3b704c424eceede`, DONE
`9c527a131bc1d1b09cde330d45ea619ca2f0e1f923decbd069a9e709eea4460a`,
RELATORIO
`ffdf92e50a43d1d27ea8f236f4260e08557588ac18ed3c26b0d405f022230fd5`,
MANIFESTO
`b2a4d2c84da801a73885a7106a3f2322b1bbd536f0951459942635e9ce403df1`,
README
`6e094d0611ec05a8dfb370d376ea11d5ba133d741569d7a24a784be8f577a464`, receita
`adc27c31f359e961a806cb860ed9ee6f44c8632692275b22c302cf3efb20ce95`
(`out/fontes.json`), e o manifesto 3h está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3h: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3i, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 16:07:58 BRT): **5 Godot vivos**
(boca-blow-v18, nadegas-costura-v16, peca-pelve-v16, rosto-prioridade-v3,
saia-v6), loadavg 16,29/15,51/10,69 em 4 CPUs. Vs 3h (16:04:37 BRT,
5 Godot, loadavg 16,56/10,44/8,07): em ~3,4 min o conjunto de Godot vivos
trocou (saiu perna-titjob-v3, entrou nadegas-costura-v16), o load1 segue
bem acima de ncpu e load5/load15 subiram — janela **não livre** nos dois
eixos do critério congelado (0 Godot **e** load1 ≤ ncpu). Decisão
executada: não rodar os 180 jobs nem o passe de ID; auditoria/preparo
offline. A guarda não espera nem disputa — quem chama decide a hora, o
executor confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados
(`out/implementacao.md`).

## Auditoria de adoção delta vs 3h (03, somente leitura)

Mesmo método limitado da 3c/3d/3e/3f/3g/3h, nice 19, nada tocado: **899
dirs** (+5 vs 3h), 141 com `front.json` (+5), 57 manifestos encontrados
(delta 0), folhas estrito-ok **1** (o mesmo demo da infra3, delta 0),
recusas 0, prioritárias por nome (perna/braço/mão/rosto/círculo/titjob)
com folha ok **0** e com marcador **0**. Leitura: **adoção continua 0 nas
prioritárias** dentro do método; crescimento é só de frentes novas com
checkpoint, nenhum manifesto de folha novo. Limite declarado: manifesto
com outro nome/caminho não é visto; prioridade por nome é heurística.

## Testes (04): 13/13

Decisão do snapshot consistente, manifesto 3h íntegro 21/21, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída, passe de ID recusa exit 3 —
ambos por injeção determinística dos valores reais do snapshot (5 Godot,
load1 16,29), nunca por invocação desguardada: se a janela abrisse entre o
snapshot e o teste, a invocação real rodaria o confirmatório competindo com
as prioritárias. Recusa **só por load** (0 Godot injetado, load1 = ncpu+1)
também exit 3 — critério congelado inteiro provado nos dois eixos.
Checklist do passe de ID libera com janela simulada livre (hide
`dress_001*`+`panties_001*`, nunca `body_010*` no texto). Stub isolado
3+3 jobs com retomada sem duplicar (6 prontos, `evidencia_c2: false`),
estrutura do plano 180/6 estratos×30/18 células×10 conferida, stub recusa
diretório confirmatório, nenhum diretório confirmatório criado (3i nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado; nenhuma
evidência confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3i é a guarda provada também na condição de hoje (dois eixos
  fechados, conjunto de Godot trocando entre snapshots vizinhos) sem risco
  de disparar os 180 por leitura parcial do critério.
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
- Aprendizado da rodada: entre snapshots a ~3,4 min, o nº de Godot pode
  ficar igual (5) com o conjunto trocado e load5/load15 subindo mesmo com
  load1 estável — contar Godot sem olhar quais são, ou olhar só o load1,
  subestima a ocupação. Guarda de snapshot único só é honesta porque
  recusa é o padrão e liberação exige os dois eixos no mesmo instante —
  nunca compor "load livre" de um snapshot com "Godot livre" de outro.
