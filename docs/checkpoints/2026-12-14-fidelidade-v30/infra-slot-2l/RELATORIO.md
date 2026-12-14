# Infraestrutura 2l — roster/capacidade/adoção atualizados + deriva janela/tipos/quorum/rollback (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2k conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`191029bd7398e1e0bd8c788b625554950be321f9d519cf14dac394157d3cf52d`,
PACOTE_RODADA_ACK
`88507d67e8152c5b3c6af43ae56c0d78ef068b868ff68b42dc728dccad4e6497`,
MANIFESTO `99284c8d93b79f772fa828d1256411e08cdc2a1a375d7ab2acf178977d52a9c2`,
auditoria 2k `eb7410a7d292ec7b749fa98305067b858a4f174b058d51ab920ff9e4013d73cf`,
gate 2g `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`,
gate 2e `13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`.
Herdado da 2k: front_id canônico, números finitos/teto, testes 58/58,
deriva 60, estresse/fuzz; auditoria 14 vivas capacidade 8+6 adoção 0/14
cordão NO-GO. **Não executado:** Godot, cordão real, steers reais,
medição/partida, espera passiva, toque em frente viva/processo,
integração/commit/push/fetch/clone. Bases anteriores fechadas não
editadas. **Fila NÃO declarada único caminho** — gate é o contrato. **Ack
real NÃO declarado** — pacote pronto para o coordenador executar quando
decidir. H16 perfeito/bico rejeitado/vestido ok herdados, não reabertos.

## O que foi construído (cópia scratch própria, biblioteca checkpoint única)
- `ack_gate.py` endurecido anti-deriva de janela/tipos. Achados provados
  na cópia 2k antes do patch: **`janela_s=1e15` com ack em t=99999
  virava GO** (teto de 120s só existia no texto do pacote, não no
  avaliador — alargar a janela ressuscitava ack tardio); **subclasses de
  str/dict quebravam o avaliador/parser** (`__hash__`/`__len__`/`get`
  que levantam; `isinstance` aceita subclasse — tipo confundido na
  fronteira). Correções: janela válida só `0<janela<=120`; tipos
  **exatos** na fronteira (`type(x) is str/dict/list/tuple/int/float`)
  em roster/ack/dono/exceções/texto/números — subclasse = NO-GO/inválido
  sem exceção (entrada legítima é JSON puro). Ambiguidade rejeitada,
  nunca normalizada.
- `auditoria_capacidade.py`/`ensaio_ack.py` idênticos à 2k (comparável);
  auditoria com `deriva_vs_2k`, somente leitura.
- `ensaio_deriva.py`: +6 casos janela/tipos no quorum (janela 1e15,
  janela 120.1, front_id subclasse-str, ack subclasse-dict, t
  subclasse-float, roster subclasse-list) sobre parser 23 + quorum 29 +
  rollback 8 da 2k.
- `PACOTE_RODADA_ACK.md` atualizado: roster do snapshot 2l, teto de
  janela/tipos exatos como regra, formato byte-exato, avaliador/aviso 2l.

## Números medidos (offline)
- Testes `testes_ack.py` **64/64 PASS** (58 da 2k + 6 novos 2l).
- Ensaio 14 cenários repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisões e mesmo sha256 canônico da 2k
  `c5918efd18e2ba528108036cdd1e0fac94fcbc8e7c78ae17e4a56a0854866d25`;
  nenhum cenário válido mudou).
- Ensaio de deriva **66 casos** (23 parser + 35 quorum/janela/tipos +
  8 rollback), steers reais 0, cordão nunca ligado, store real intocado,
  mortos 0; sha256 canônico
  `5bd11461bce1a4fb42ae4921c5b79e1bfffec355e9de303a285aa06ba86835ac`
  (determinístico, conferido no teste).
- Estresse semeado (seed 20261214, agora também com janela 1e15/120.1 no
  sorteio): 5000 rodadas (2015 GO/condicional, 2985 NO-GO), **0
  violações** do invariante "GO só com roster inteiro contado, sem
  motivos e dono válido no roster"; fuzz do parser 20000 entradas sem
  exceção e sem ack-gate espúrio.
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T17:48:04.275817+00:00, `resultados/auditoria.json`): 811
  dirs (excl. kit/ensaio); **17 vivas declaradas** (15 running + 2
  aguardando_manual), 34 done, 760 sem checkpoint (22 indeterminadas
  mtime<2h); capacidade **11 provável + 6 possível + 0 sem_evidência**;
  adoção gate 2g **0/17** (nenhuma evidência genérica/2e também); store
  real inexistente; 15 processos Godot via /proc (não tocados).
  **Deriva vs 2k em ~4,6min: 14→17 vivas** (entradas:
  panties-pele-v12, peca-pelve-v14, titjob-bracos-v7,
  titjob-squeeze-v28; saída: decisoes-lucas-v17; mudança de status:
  perna-titjob-prioridade running→aguardando_manual) — roster de pacote
  anterior não vale; congelar na hora e NO-GO se divergir na coleta.
  Roster nominal no pacote. **Cordão real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Tipo exato na fronteira: validar o tipo especificado antes de usar —
  tipo errado/confundido causa crash, bypass ou comportamento
  imprevisível; testar tipos inesperados (CWE-1287):
  http://askarlabs.com/cwe/cwe-1287/ e
  https://nhimg.org/faq/how-do-developers-prevent-insufficient-type-distinction/
- Janela/lease como entrada limitada: tempo é entrada adversarial
  limitada; timeout sozinho não garante segurança, fencing/época sim —
  aqui o teto de 120s é parte do contrato, não parâmetro livre:
  https://atozofsoftwareengineering.blog/2026/12/10/designing-leader-lease-failover/
  e https://www.cruxly.in/learn/sdf-time
- Parsing defensivo herdado: teto antes de parsear, gramática exata,
  default reject (fail-closed): https://cmagic.dev/lessons/safe-parsing
- Fontes 2d–2k (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliação, membership/quorum,
  parser/identidade differential) herdadas.

## Limites / não provado
Ensaio com frentes simuladas e store temporário: não prova ack real,
obediência real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (falso-
positivo/negativo de capacidade possíveis; silêncio=NO-GO mitiga o
negativo); roster final é do coordenador, conferido contra agentes
steeráveis, re-auditado na hora — a deriva medida (14→17 em ~4,6min)
mostra que snapshot anterior não serve como roster. Ack declara o sha
adotado, não prova uso em runtime (só o primeiro cordão prova). Residual
TOCTOU do 2g herdado sem mudança. Checkpoint kit v3 do nascimento
(gerador `gerar_frente_v3.py`, validação estrita ok, plan/run);
biblioteca única. Hashes em MANIFESTO.json.
