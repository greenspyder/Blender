# Relatório — infra 3w: guarda snapshot (4 Godot c/ nádegas urgente, load rebotando), correção Lucas 17:25 das vistas, adoção delta vs 3v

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

## Correção Lucas 2026-12-14 17:25 — vistas de julgamento legíveis

Incorporada como regra de folha/julgamento (params `front.json`, README,
receita, `out/implementacao.md`, check determinístico na 04): vistas de
julgamento **legíveis**, sem roupa, **casaco oculto**, **câmera afastada
mostrando a parte julgada**, **ângulos da referência** ou declarar **sem
equivalente direto**; **render que não mostra a parte não conta** como
evidência/julgamento daquela parte — vista inválida para aquele julgamento,
refazer afastada/no ângulo certo antes de qualquer veredito sobre a parte
(não é defeito do corpo nem aprovação). Hide normativo inalterado: somente
`dress_001*` + `panties_001*`, nunca `body_010*`; casaco/`body_010` oculto
só como **exceção Lucas rotulada** nas vistas de julgamento, rotulada na
folha sempre que usada, sem virar regra normativa do passe de ID.

## Base 3v conferida (01_fontes)

Sha256 integral confere com o arquivo no disco: BRIEF
`ba32cbabe8364d9f1c038cbfa435b74ce714defdb8910c28954a83a35e9e4c47`, front
`18f503098aa7bfb6d52c9fbfac1db55903c9e9425eaeaed3b3ea4a2ec300694c`,
checkpoint
`b37a0b3788991129880b68b6a2420ced78e339ed650c778b4855aa26a72c92ca`, DONE
`d6950ad85a7ad6f38081d623d390581147cabfad63f9e5ff71486cdf623d4551`,
RELATORIO
`08505d430741f148ecc2aa63c0a2d69f382b9f7fc9511079420b73336068ea2c`,
MANIFESTO
`e36364dfb58a3c55098e3c98fd21b349aa30e9512b3e5f2f63d0e3dfb57637a4`, README
`ce7e3133943681fae35b9493cb7fb8338d650ece5056308e3eaea4f5c73f0851`, receita
`b911b7605f6696a183e62b2b566365f2cd15995cf089f79338eb77b6aa15e08b`
(`out/fontes.json`), e o manifesto 3v está íntegro arquivo a arquivo
(21/21). Scripts herdados da 3v: hashes integrais conferidos na 01 e
**não executados** — método adaptado em scripts próprios 3w, reutilização
registrada em `out/fontes.json`. Executor guardado 3d reusado como está
(sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`).
Herdado sem mudança: desenho C2 pré-registrado 3c (larguras 2/2,828/4 ×
categoria × d_vis, n=30 por estrato, 180 jobs, herdado ≥29/30, forte90
30/30), adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva, matriz de recusa completa na 3n. Nenhum critério de janela/C2
foi mudado nesta frente; a mudança é a correção de vistas acima.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling, dois eixos no mesmo instante
(`out/snapshot_guarda.json`, 2026-12-14 17:30:29 BRT): **4 Godot vivos**
(4 cwds únicos: boca-blow-v20, nadegas-domo-entradas-v3, peca-pelve-v17,
pelve-v16), loadavg 19,46/14,66/12,02 em 4 CPUs. Vs 3v (17:25:40 BRT,
3 Godot, loadavg 4,69/9,78/10,30): 4 min 49 s depois o Godot subiu 3→4 —
entrou a frente urgente de nádegas — e o load1 rebotou 4,69→19,46; o
alívio de load da 3v era transitório. Janela **não livre** pelo critério
congelado (0 Godot **e** load1 ≤ ncpu): fecham os dois eixos, com folga.
Décima terceira configuração seguida sem janela (série 3k–3v no relatório
3v; 3w dois eixos com nádegas urgente viva). Decisão executada: não rodar
os 180 jobs nem o passe de ID; auditoria/preparo offline, sem competir com
as prioritárias (nádegas urgente, perna, braços, mãos, rosto, círculo). A
guarda não espera nem disputa — quem chama decide a hora, o executor
confere uma vez.

## Preparo offline (02, manual/sem julgamento visual)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como está,
biblioteca checkpoint única via PYTHONPATH, desenho/critérios C2 intocados,
correção 17:25 registrada (`out/implementacao.md`).

## Auditoria de adoção delta vs 3v (03, somente leitura)

Mesmo método limitado da 3c–3v, nice 19, nada tocado:
**1007 dirs** (+3 vs 3v), 249 com `front.json` (+3), 71 manifestos
encontrados (+1, a própria 3v entrando na contagem; folhas estrito-ok
seguem **1**, o mesmo demo da infra3, delta 0), recusas 0, prioritárias por
nome (perna/braço/mão/rosto/círculo/titjob) com folha ok **0** e com
marcador **0**. Leitura: **adoção continua 0 nas prioritárias** dentro do
método. Limite declarado: manifesto com outro nome/caminho não é visto;
prioridade por nome é heurística.

## Testes (04): 17/17

Os 16 da série (decisão do snapshot consistente, manifesto 3v íntegro
21/21, executor sem `sleep(`, C2/passe de ID recusam exit 3 sem criar saída
por injeção determinística dos valores reais do snapshot — 4 Godot, load1
19,46 — e só-por-Godot e só-por-load isoladas, checklist libera com janela
simulada livre com hide `dress_001*`+`panties_001*` nunca `body_010*` no
texto normativo, stub isolado 3+3 sem duplicar `evidencia_c2: false`,
estrutura 180/6×30/18×10, stub recusa diretório confirmatório, nenhum
confirmatório criado) **mais** o check novo
`correcao_lucas_1725_vistas_julgamento`: front/BRIEF carregam 17:25,
legíveis, casaco oculto, câmera afastada, parte julgada, sem equivalente
direto, render sem parte não conta, exceção Lucas rotulada e hide normativo
intacto. Nunca invocação desguardada do confirmatório. Nenhum job
confirmatório, comparador real ou Godot foi executado; nenhuma evidência
confirmatória falsa foi criada.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  Sem janela, frente seguinte só tem auditoria delta + re-prova a oferecer;
  o ganho real é a janela, ou adoção quando uma prioritária montar a folha
  — já sob a correção 17:25 (vista que não mostra a parte não conta).
- Passe de ID real continua não executado; checklist liberável ≠ passe
  feito. Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
- Adoção 0 não é falha das prioritárias: elas estão em render (nádegas
  urgente viva no próprio snapshot); cobrar adoção agora competiria com
  nádegas/perna/braços/mãos/rosto/círculo.
- Aprendizado da rodada: o load1 perto do teto na 3v (4,69) rebotou para
  19,46 em menos de 5 min com a entrada da frente urgente — margem estreita
  de um eixo não é quase-janela nem tendência; a conjunção dos dois eixos
  no mesmo instante é o que protege as prioritárias, e a recusa continua o
  padrão enquanto render prioritário estiver vivo. E a correção 17:25 fecha
  o outro furo simétrico: assim como número sem vista não aprova, vista que
  não mostra a parte não julga — legibilidade/afastamento/ângulo são
  pré-condição do veredito, não cosmética da folha.
